#!/usr/bin/env node
/**
 * Tira os detalhes da assinatura do perfil público (dez/2026).
 *
 * `users/{uid}` é lido por qualquer conta. Plano, fim, teste grátis,
 * renovação, origem e cortesia passam para `plusState/{uid}` (só servidor e
 * painel), como functions/revenuecat.js `splitPlus` já grava. No público
 * ficam `plusActive` e `plusPioneer` (e `plusProductId` só do Pioneiro,
 * para o selo do app antigo).
 *
 * `plusState` que já existe (webhook depois do deploy) é mais novo: o
 * script só preenche o que falta nele.
 *
 *   node scripts/migrate_plus_private.mjs           # dry-run
 *   node scripts/migrate_plus_private.mjs --apply
 *
 * Usa a sessão do Firebase CLI.
 */
import { createRequire } from 'module';
import { FieldValue, Firestore } from '@google-cloud/firestore';

const require = createRequire(import.meta.url);
const { getGlobalDefaultAccount } = require('firebase-tools/lib/auth');
const { getCredentialPathAsync } = require('firebase-tools/lib/defaultCredentials');
const { PRIVATE_PLUS_FIELDS, PLUS_STATE, isPioneerProduct } = require('../../functions/revenuecat.js');

const PROJECT_ID = process.env.PROJECT_ID || 'trilha-biblia';
const APPLY = process.argv.includes('--apply');

const account = getGlobalDefaultAccount();
if (!account?.tokens?.refresh_token) throw new Error('Sem sessão do Firebase CLI: rode `firebase login`.');
process.env.GOOGLE_APPLICATION_CREDENTIALS = await getCredentialPathAsync(account);
const db = new Firestore({ projectId: PROJECT_ID });

const users = await db.collection('users').get();
let moved = 0;
let pioneers = 0;
const writes = [];
for (const doc of users.docs) {
  const u = doc.data();
  const present = PRIVATE_PLUS_FIELDS.filter((f) => f in u);
  const product = typeof u.plusProductId === 'string' ? u.plusProductId : null;
  const pioneer = Boolean(product && isPioneerProduct(product));
  const onlyPioneerId = present.length === 1 && present[0] === 'plusProductId' && pioneer;
  if (!present.length || (onlyPioneerId && u.plusPioneer === true)) continue;

  const stateRef = db.doc(`${PLUS_STATE}/${doc.id}`);
  const state = (await stateRef.get()).data() || {};
  const fill = {};
  for (const f of present) if (!(f in state)) fill[f] = u[f];

  const clean = { plusPioneer: pioneer };
  for (const f of present) {
    if (f === 'plusProductId' && pioneer) continue;
    clean[f] = FieldValue.delete();
  }
  writes.push({ stateRef, fill, userRef: doc.ref, clean });
  moved += 1;
  if (pioneer) pioneers += 1;
}

console.log(`${users.size} contas; ${moved} com detalhes do Plus no público (${pioneers} Pioneiros).`);
if (!APPLY) {
  for (const w of writes.slice(0, 5)) {
    console.log(`  ${w.userRef.id}: plusState ← ${Object.keys(w.fill).join(', ') || '(nada novo)'}; público tira ${Object.keys(w.clean).filter((k) => k !== 'plusPioneer').join(', ')}`);
  }
  console.log('Dry-run: nada gravado. Use --apply para gravar.');
  process.exit(0);
}
for (const w of writes) {
  if (Object.keys(w.fill).length) await w.stateRef.set(w.fill, { merge: true });
  await w.userRef.update(w.clean);
}
console.log(`Gravado: ${writes.length} contas.`);
