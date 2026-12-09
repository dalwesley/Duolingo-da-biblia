#!/usr/bin/env node
/**
 * Preenche "Quem você trouxe" para convites atribuídos antes de 12/2026
 * (functions/referral.js passou a gravar isso na atribuição).
 *
 * Para cada `users/{convidado}/server/referral` sem `newAccount`:
 * conta nova = conta do Auth criada no máximo 7 dias antes da atribuição
 * (mesma regra de `isNewAccount` em functions/referral.js). `firstOpenDate`
 * não serve: só é gravado na 1ª cena, então uma conta antiga que joga a 1ª
 * cena depois do convite pareceria nova. Sem a data do Auth, o script para.
 * Conta nova vira `referralRewards/{quemConvidou}/people/{convidado}` e
 * soma `broughtCount` no resumo e em `users/{quemConvidou}` (medalha
 * Convite). Também grava `newAccount` na atribuição, então rodar de novo
 * não conta duas vezes.
 *
 *   node scripts/backfill_brought_people.mjs           # dry-run
 *   node scripts/backfill_brought_people.mjs --apply
 *
 * Usa a sessão do Firebase CLI (mesmo auth do seed).
 */
import { createRequire } from 'module';
import { FieldValue, Firestore } from '@google-cloud/firestore';
import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';

const require = createRequire(import.meta.url);
const { getGlobalDefaultAccount } = require('firebase-tools/lib/auth');
const { getCredentialPathAsync } = require('firebase-tools/lib/defaultCredentials');

const PROJECT_ID = process.env.PROJECT_ID || 'trilha-biblia';
const APPLY = process.argv.includes('--apply');
const NEW_ACCOUNT_MS = 7 * 24 * 3600 * 1000;
const CLOCK_SLACK_MS = 60 * 1000;

async function getDb() {
  const account = getGlobalDefaultAccount();
  if (!account?.tokens?.refresh_token) {
    throw new Error('Firebase CLI não logado. Rode: firebase login --reauth');
  }
  process.env.GOOGLE_APPLICATION_CREDENTIALS = await getCredentialPathAsync(account);
  return new Firestore({ projectId: PROJECT_ID });
}

function toMs(v) {
  if (!v) return NaN;
  if (typeof v.toMillis === 'function') return v.toMillis();
  if (typeof v === 'number') return v;
  return Date.parse(String(v));
}

/** Criação da conta no Auth por uid (lotes de 100). Falha = para tudo. */
async function authCreatedAt(uids) {
  const app = initializeApp({ credential: applicationDefault(), projectId: PROJECT_ID });
  const auth = getAuth(app);
  const out = new Map();
  const list = [...new Set(uids)];
  for (let i = 0; i < list.length; i += 100) {
    const { users } = await auth.getUsers(list.slice(i, i + 100).map((uid) => ({ uid })));
    for (const u of users) {
      const ms = Date.parse(u.metadata?.creationTime || '');
      if (Number.isFinite(ms)) out.set(u.uid, ms);
    }
  }
  return out;
}

function firstName(data) {
  const raw = (data && (data.userName || data.name || data.displayName)) || '';
  return String(raw).trim().split(/\s+/)[0].slice(0, 40);
}

async function main() {
  const db = await getDb();
  const snap = await db.collectionGroup('server').get();
  const marks = snap.docs.filter((d) => d.id === 'referral');
  console.log(
    `Quem você trouxe · ${PROJECT_ID} · ${APPLY ? 'APPLY' : 'DRY-RUN'} · ${marks.length} atribuições`,
  );

  const counts = new Map();
  const created = await authCreatedAt(
    marks.filter((m) => typeof m.get('newAccount') !== 'boolean').map((m) => m.ref.parent.parent.id),
  );
  let skipped = 0;
  let brought = 0;
  for (const mark of marks) {
    if (typeof mark.get('newAccount') === 'boolean') {
      skipped++;
      continue;
    }
    const inviteeUid = mark.ref.parent.parent.id;
    const inviterUid = mark.get('inviterUid');
    if (!inviterUid) continue;
    const invitee = await db.doc(`users/${inviteeUid}`).get();
    const data = invitee.exists ? invitee.data() : null;
    const atMs = toMs(mark.get('createdAt'));
    // Conta apagada no Auth (sem data): não conta como trazida.
    const createdMs = created.get(inviteeUid);
    const age = atMs - createdMs;
    const isNew =
      Number.isFinite(atMs) &&
      Number.isFinite(createdMs) &&
      age >= -CLOCK_SLACK_MS &&
      age <= NEW_ACCOUNT_MS;
    console.log(
      `  ${inviterUid} ← ${inviteeUid} (${mark.get('via')}) ${isNew ? 'NOVA' : 'antiga'}`,
    );
    if (!APPLY) {
      if (isNew) {
        brought++;
        counts.set(inviterUid, (counts.get(inviterUid) || 0) + 1);
      }
      continue;
    }
    // Uma transação por atribuição: a marca `newAccount` impede somar duas
    // vezes se o script cair no meio e rodar de novo.
    const counted = await db.runTransaction(async (tx) => {
      const fresh = await tx.get(mark.ref);
      if (typeof fresh.get('newAccount') === 'boolean') return false;
      tx.set(mark.ref, { newAccount: isNew }, { merge: true });
      if (!isNew) return false;
      tx.set(db.doc(`referralRewards/${inviterUid}/people/${inviteeUid}`), {
        name: firstName(data),
        via: String(mark.get('via') || ''),
        at: Number.isFinite(atMs) ? atMs : Date.now(),
        plus: Boolean(mark.get('rewardedAt')),
      });
      tx.set(
        db.doc(`referralRewards/${inviterUid}`),
        { broughtCount: FieldValue.increment(1), updatedAt: FieldValue.serverTimestamp() },
        { merge: true },
      );
      tx.set(
        db.doc(`users/${inviterUid}`),
        { broughtCount: FieldValue.increment(1) },
        { merge: true },
      );
      return true;
    });
    if (counted) {
      brought++;
      counts.set(inviterUid, (counts.get(inviterUid) || 0) + 1);
    }
  }

  console.log(`\nJá marcadas antes: ${skipped}. Contas novas: ${brought}.`);
  for (const [uid, n] of [...counts].sort((a, b) => b[1] - a[1])) {
    console.log(`  ${uid}: +${n}`);
  }
  if (!APPLY) console.log('Nada gravado. Rode de novo com --apply.');
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
