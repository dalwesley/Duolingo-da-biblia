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

// Índice do catálogo: o mapa antigo de cenas só conta cena que existe.
await caravan.loadIndex(db);
const writes = []; // { ref, data | null }
const sceneDaysBy = new Map();
const playedBy = new Map();
const users = await db.collection('users').listDocuments();
for (const user of users) {
  // Banido ou suspenso fica fora dos placares (como os gatilhos e o fechamento).
  if (await caravan.offBoards(db, user.id)) {
    for (const kind of ['walkers', 'readers', 'challengers']) {
      writes.push({ ref: db.doc(`caravanScenes/${month}/${kind}/${user.id}`), data: null });
    }
    continue;
  }
  const [priv, rec, readLog] = await Promise.all([
    user.collection('private').doc('data').get(),
    user.collection('server').doc('sceneSteps').get(),
    user.collection('server').doc('readLog').get(),
  ]);
  if (!priv.exists) continue;
  const p = priv.data();
  const record = rec.exists ? rec.data().scenes || {} : {};
  // Mapa antigo: só o que o servidor viu a tempo (caravan.acceptLegacy).
  const completedOn = caravan.trustedCompletedOn(rec.exists ? rec.data() : null, p.missionCompletedOn);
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
      completedOn,
      FieldValue,
    );
  }
  sceneDaysBy.set(user.id, caravan.sceneDayList(record, completedOn, month));
  playedBy.set(user.id, monthClose.playedAround(record, completedOn, month));
  // Leitura pelo registro do servidor (como o fechamento); sem registro, o mapa.
  const r = readLog.exists
    ? monthClose.readingFromLog(readLog.data().chapters, month)
    : monthClose.readingOf(p.bibleChapterReadOn, month);
  const readerRef = db.doc(`caravanScenes/${month}/readers/${user.id}`);
  if (r.chapters > 0) {
    writes.push({
      ref: readerRef,
      data: { chapters: r.chapters, book: r.book, updatedAt: FieldValue.serverTimestamp() },
    });
  } else if ((await readerRef.get()).exists) {
    writes.push({ ref: readerRef, data: null });
  }
}

// Dupla: só os dias dentro do período dela (entrada → fim), somando as
// Companhias da mesma dupla, como o gatilho e o fechamento.
const byPair = new Map();
for (const doc of (await db.collection('companies').get()).docs) {
  const c = doc.data();
  const a = c.hostId;
  const b = c.guestId;
  if (!a || !b || a === b || !monthClose.pairActiveIn(c, month)) continue;
  const key = boards.pairKey(a, b);
  if (!byPair.has(key)) byPair.set(key, { a, b, companies: [] });
  byPair.get(key).companies.push(c);
}
const pairRows = new Set();
for (const [key, { a, b, companies }] of byPair) {
  const days = monthClose.pairTogetherDays(companies, sceneDaysBy.get(a) || [], sceneDaysBy.get(b) || []);
  if (days > 0) {
    pairRows.add(key);
    writes.push({
      ref: db.doc(`caravanScenes/${month}/pairs/${key}`),
      data: { members: [a, b].sort(), days, updatedAt: FieldValue.serverTimestamp() },
    });
  }
}

// Mesma busca do fechamento (inclui a Fornalha do dia 1-2 criada no mês anterior).
const corners = await monthClose.loadCorners(db, month);
for (const ref of await db.collection(`caravanScenes/${month}/pairs`).listDocuments()) {
  if (!pairRows.has(ref.id)) writes.push({ ref, data: null });
}

const doneBy = monthClose.challengesDone(corners, month, (uid) => playedBy.get(uid) || null);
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
