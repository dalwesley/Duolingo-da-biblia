#!/usr/bin/env node
/**
 * Preenche "Quem você trouxe" para convites atribuídos antes de 12/2026
 * (functions/referral.js passou a gravar isso na atribuição).
 *
 * Para cada `users/{convidado}/server/referral` sem `newAccount`:
 * conta nova = `firstOpenDate` do convidado no máximo 7 dias antes da
 * atribuição (o Auth não está à mão aqui; o servidor usa a data do Auth).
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

const require = createRequire(import.meta.url);
const { getGlobalDefaultAccount } = require('firebase-tools/lib/auth');
const { getCredentialPathAsync } = require('firebase-tools/lib/defaultCredentials');

const PROJECT_ID = process.env.PROJECT_ID || 'trilha-biblia';
const APPLY = process.argv.includes('--apply');
const NEW_ACCOUNT_MS = 7 * 24 * 3600 * 1000;
const DAY_MS = 24 * 3600 * 1000;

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
    // firstOpenDate é dia (AAAA-MM-DD): conta o dia inteiro.
    const openedMs = toMs(data?.firstOpenDate);
    const isNew =
      Number.isFinite(atMs) &&
      Number.isFinite(openedMs) &&
      atMs - openedMs <= NEW_ACCOUNT_MS + DAY_MS;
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
