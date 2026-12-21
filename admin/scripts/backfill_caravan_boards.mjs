#!/usr/bin/env node
/**
 * Placares ao vivo da Caravana (functions/caravan_boards.js) para um mês já
 * em andamento: regrava as linhas `walkers` (agora com `sceneDays`) e
 * preenche `readers`, `challengers` e `pairs` com a mesma conta das funções.
 *
 *   node scripts/backfill_caravan_boards.mjs 2026-12            # dry-run
 *   node scripts/backfill_caravan_boards.mjs 2026-12 --apply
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
const boards = require('../../functions/caravan_boards.js');

const PROJECT_ID = process.env.PROJECT_ID || 'trilha-biblia';
const APPLY = process.argv.includes('--apply');
const month = process.argv.find((a) => /^\d{4}-\d{2}$/.test(a));
if (!month) {
  console.error('Uso: node scripts/backfill_caravan_boards.mjs YYYY-MM [--apply]');
  process.exit(1);
}

const account = getGlobalDefaultAccount();
if (!account?.tokens?.refresh_token) throw new Error('Sem sessão do Firebase CLI: rode `firebase login`.');
process.env.GOOGLE_APPLICATION_CREDENTIALS = await getCredentialPathAsync(account);
const db = new Firestore({ projectId: PROJECT_ID });

const writes = []; // { ref, data | null }
const sceneDaysBy = new Map();
const users = await db.collection('users').listDocuments();
for (const user of users) {
  const [priv, rec] = await Promise.all([
    user.collection('private').doc('data').get(),
    user.collection('server').doc('sceneSteps').get(),
  ]);
  if (!priv.exists) continue;
  const p = priv.data();
  const record = rec.exists ? rec.data().scenes || {} : {};
  // Linha walkers: a mesma função da gravação (com sceneDays).
  const row = db.doc(`caravanScenes/${month}/walkers/${user.id}`);
  const existing = await row.get();
  if (existing.exists) {
    caravan.writeMonthRow(
      {
        set: (ref, data) => writes.push({ ref, data }),
        delete: (ref) => writes.push({ ref, data: null }),
      },
      db,
      user.id,
      month,
      record,
      p.missionCompletedOn,
      FieldValue,
    );
  }
  sceneDaysBy.set(user.id, caravan.sceneDayList(record, p.missionCompletedOn, month));
  const r = monthClose.readingOf(p.bibleChapterReadOn, month);
  if (r.chapters > 0) {
    writes.push({
      ref: db.doc(`caravanScenes/${month}/readers/${user.id}`),
      data: { chapters: r.chapters, book: r.book, updatedAt: FieldValue.serverTimestamp() },
    });
  }
}

const seen = new Set();
for (const doc of (await db.collection('companies').get()).docs) {
  const c = doc.data();
  const a = c.hostId;
  const b = c.guestId;
  if (!a || !b || a === b || !monthClose.pairActiveIn(c, month)) continue;
  const key = boards.pairKey(a, b);
  if (seen.has(key)) continue;
  seen.add(key);
  const days = boards.togetherDays(sceneDaysBy.get(a), sceneDaysBy.get(b));
  if (days > 0) {
    writes.push({
      ref: db.doc(`caravanScenes/${month}/pairs/${key}`),
      data: { members: [a, b].sort(), days, updatedAt: FieldValue.serverTimestamp() },
    });
  }
}

const from = caravan.addDays(`${month}-01`, -7);
const corners = (await db.collection('corners').where('weekStart', '>=', from).get()).docs.map((d) => d.data());
const doneBy = monthClose.challengesDone(corners, month);
for (const [uid, done] of Object.entries(doneBy)) {
  writes.push({
    ref: db.doc(`caravanScenes/${month}/challengers/${uid}`),
    data: { done, updatedAt: FieldValue.serverTimestamp() },
  });
}
// Quem caiu para 0 com a regra nova (só desafio aceito conta) sai do placar.
const oldChallengers = await db.collection(`caravanScenes/${month}/challengers`).listDocuments();
for (const ref of oldChallengers) {
  if (!(ref.id in doneBy)) writes.push({ ref, data: null });
}

const count = (kind) => writes.filter((w) => w.ref.path.includes(`/${kind}/`) && w.data).length;
const removed = writes.filter((w) => w.ref.path.includes('/challengers/') && !w.data).length;
console.log(
  `${month}: walkers ${count('walkers')}, readers ${count('readers')}, pairs ${count('pairs')}, challengers ${count('challengers')} (apagar ${removed})`,
);
if (!APPLY) {
  console.log('Dry-run: nada gravado. Use --apply para gravar.');
  process.exit(0);
}
for (const w of writes) {
  if (w.data) await w.ref.set(w.data);
  else await w.ref.delete();
}
console.log(`Gravados ${writes.length} docs.`);
