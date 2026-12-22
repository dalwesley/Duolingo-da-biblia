#!/usr/bin/env node
/**
 * Registro do mapa antigo de cenas (`users/{uid}/server/sceneSteps.legacy`,
 * ver functions/caravan.js acceptLegacy): semeia com o que cada um já tem em
 * `missionCompletedOn` no mês anterior e no atual, como chegada a tempo
 * (`seed`). Daí em diante o gatilho registra a hora em que cada cena chega,
 * e cena marcada com dia de mais de LATE_DAYS atrás não conta.
 * Entrada que já existe no registro não muda.
 *
 * Rodar logo depois de publicar as functions: até a semente, quem salvar o
 * progresso fica só com as cenas que mudaram nesse meio-tempo.
 *
 *   node scripts/seed_legacy_log.mjs            # simulação
 *   node scripts/seed_legacy_log.mjs --apply
 *
 * Usa a sessão do Firebase CLI.
 */
import { createRequire } from 'module';
import { Firestore, FieldValue } from '@google-cloud/firestore';

const require = createRequire(import.meta.url);
const { getGlobalDefaultAccount } = require('firebase-tools/lib/auth');
const { getCredentialPathAsync } = require('firebase-tools/lib/defaultCredentials');
const caravan = require('../../functions/caravan.js');

const PROJECT_ID = process.env.PROJECT_ID || 'trilha-biblia';
const APPLY = process.argv.includes('--apply');

const account = getGlobalDefaultAccount();
if (!account?.tokens?.refresh_token) throw new Error('Sem sessão do Firebase CLI: rode `firebase login`.');
process.env.GOOGLE_APPLICATION_CREDENTIALS = await getCredentialPathAsync(account);
const db = new Firestore({ projectId: PROJECT_ID });

const nowMs = Date.now();
const today = caravan.brDay(nowMs);
const minDay = caravan.previousMonthStart(today);
const maxDay = caravan.addDays(today, caravan.DAYS_AHEAD);
// Só cena do catálogo (mesma porta do gatilho).
await caravan.loadIndex(db, nowMs);

let people = 0;
let added = 0;
let docs = 0;
for (const user of await db.collection('users').listDocuments()) {
  const priv = await user.collection('private').doc('data').get();
  const done = priv.exists ? priv.get('missionCompletedOn') : null;
  if (!done || typeof done !== 'object') continue;
  const seed = {};
  for (const [slug, d] of Object.entries(done)) {
    if (!caravan.isDay(d) || d < minDay || d > maxDay) continue;
    if (!caravan.catalogKnows(slug)) continue;
    seed[slug] = { d, at: nowMs, seed: true };
  }
  const ref = user.collection('server').doc('sceneSteps');
  const n = await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const legacy = snap.exists && snap.data().legacy ? { ...snap.data().legacy } : {};
    const had = snap.exists && snap.data().legacy != null;
    let fresh = 0;
    for (const [slug, e] of Object.entries(seed)) {
      if (Object.prototype.hasOwnProperty.call(legacy, slug)) continue;
      legacy[slug] = e;
      fresh++;
    }
    // Sem nada para semear, ainda grava `legacy: {}`: a partir daí o mapa
    // do app só conta o que o servidor viu.
    if ((fresh || !had) && APPLY) {
      tx.set(ref, { legacy, updatedAt: FieldValue.serverTimestamp() }, { merge: true });
    }
    return { fresh, wrote: fresh > 0 || !had };
  });
  if (n.wrote) docs++;
  if (n.fresh) {
    people++;
    added += n.fresh;
  }
}
console.log(
  `${APPLY ? 'aplicado' : 'simulação'}: ${added} cenas em ${people} contas; ${docs} docs ${APPLY ? 'gravados' : 'a gravar'}`,
);
