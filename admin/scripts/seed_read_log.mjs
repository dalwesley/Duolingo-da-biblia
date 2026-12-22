#!/usr/bin/env node
/**
 * Registro de leitura do servidor (`users/{uid}/server/readLog`, ver
 * functions/month_close.js acceptReads): semeia com a leitura que cada um já
 * tem marcada no mês anterior e no atual, como chegada a tempo (`seed`).
 * Daí em diante o gatilho registra a hora em que cada capítulo chega.
 * Entrada que já existe no registro não muda.
 *
 *   node scripts/seed_read_log.mjs            # simulação
 *   node scripts/seed_read_log.mjs --apply
 *
 * Usa a sessão do Firebase CLI.
 */
import { createRequire } from 'module';
import { Firestore, FieldValue } from '@google-cloud/firestore';

const require = createRequire(import.meta.url);
const { getGlobalDefaultAccount } = require('firebase-tools/lib/auth');
const { getCredentialPathAsync } = require('firebase-tools/lib/defaultCredentials');
const caravan = require('../../functions/caravan.js');
const monthClose = require('../../functions/month_close.js');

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

let people = 0;
let added = 0;
for (const user of await db.collection('users').listDocuments()) {
  const priv = await user.collection('private').doc('data').get();
  const readOn = priv.exists ? priv.get('bibleChapterReadOn') : null;
  if (!readOn || typeof readOn !== 'object') continue;
  const seed = {};
  for (const [chapter, d] of Object.entries(readOn)) {
    if (!monthClose.chapterBook(chapter) || !caravan.isDay(d) || d < minDay || d > maxDay) continue;
    seed[monthClose.readLogKey(chapter, d.slice(0, 7))] = { d, at: nowMs, seed: true };
  }
  if (!Object.keys(seed).length) continue;
  const ref = user.collection('server').doc('readLog');
  const n = await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const chapters = snap.exists ? { ...(snap.data().chapters || {}) } : {};
    let fresh = 0;
    for (const [k, e] of Object.entries(seed)) {
      if (Object.prototype.hasOwnProperty.call(chapters, k)) continue;
      chapters[k] = e;
      fresh++;
    }
    if (fresh && APPLY) tx.set(ref, { chapters, updatedAt: FieldValue.serverTimestamp() });
    return fresh;
  });
  if (n) {
    people++;
    added += n;
  }
}
console.log(`${APPLY ? 'Gravado' : 'Simulação'}: ${added} capítulos em ${people} contas (de ${minDay} a ${maxDay}).`);
