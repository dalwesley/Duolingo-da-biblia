'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const B = require('./caravan_boards');
const C = require('./caravan');

test.beforeEach(() => C.resetIndexCache());

/** Firestore de mentira: doc get/set/delete e where '=='/'array-contains'. */
function fakeDb(seed = {}) {
  const docs = new Map(Object.entries(seed));
  const snap = (path) => ({
    exists: docs.has(path),
    id: path.split('/').pop(),
    ref: { path, delete: async () => docs.delete(path) },
    data: () => docs.get(path),
    get: (field) => docs.get(path)?.[field],
  });
  const doc = (path) => ({
    path,
    get: async () => snap(path),
    set: async (data) => docs.set(path, data),
    delete: async () => docs.delete(path),
  });
  const collection = (path) => {
    const inside = () =>
      [...docs.keys()].filter(
        (p) => p.startsWith(`${path}/`) && !p.slice(path.length + 1).includes('/'),
      );
    return {
      get: async () => ({ docs: inside().map(snap) }),
      where: (field, op, value) => {
        const q = {
          // Projeção: o fake devolve o doc inteiro.
          select: () => q,
          get: async () => ({
            docs: inside()
              .filter((p) => {
                const v = docs.get(p)[field];
                return op === '==' ? v === value : Array.isArray(v) && v.includes(value);
              })
              .map(snap),
          }),
        };
        return q;
      },
    };
  };
  // Último argumento pode ser { fieldMask }: fica de fora.
  // Transação do fake: lê e grava direto.
  const runTransaction = async (fn) =>
    fn({
      get: async (ref) => snap(ref.path),
      set: (ref, data) => docs.set(ref.path, data),
    });
  const getAll = async (...refs) => refs.filter((r) => r && r.path).map((r) => snap(r.path));
  // Índice do catálogo (caravan.loadIndex) já pronto.
  if (!docs.has('content_meta/catalog')) docs.set('content_meta/catalog', { version: 1 });
  if (!docs.has('content_meta/scene_steps')) docs.set('content_meta/scene_steps', { version: 1, steps: {} });
  return { docs, doc, collection, getAll, runTransaction };
}
const FV = { serverTimestamp: () => 'ts' };
// "Agora" dos testes: janeiro de 2027 (placar ao vivo mexe em dez e jan).
const NOW = Date.parse('2027-01-10T12:00:00Z');

test('sceneDayList joins record and completedOn, skips Fornalha and review', () => {
  const days = C.sceneDayList(
    {
      'a@semente': { d: '2027-01-02', s: 10 },
      'fornalha:2027-01-03': { d: '2027-01-03', s: 30 },
      'review:2027-01-04:1': { d: '2027-01-04', c: 2, s: 20 },
      'b@semente': { d: '2027-01-05', s: 0, x: 'date' },
    },
    { c: '2027-01-06', old: '2026-12-31' },
    '2027-01',
  );
  assert.deepEqual(days, ['2027-01-02', '2027-01-06']);
});

test('changedReadMonths only flags months whose count or book changed', () => {
  assert.deepEqual(
    B.changedReadMonths({ 'gn:1': '2027-01-02' }, { 'gn:1': '2027-01-02', 'gn:2': '2027-01-03' }, NOW),
    ['2027-01'],
  );
  // Reler move o capítulo de mês: os dois meses mudam.
  assert.deepEqual(
    B.changedReadMonths({ 'gn:1': '2026-12-30' }, { 'gn:1': '2027-01-02' }, NOW),
    ['2026-12', '2027-01'],
  );
  assert.deepEqual(B.changedReadMonths({ 'gn:1': '2027-01-02' }, { 'gn:1': '2027-01-02' }, NOW), []);
});

test('syncReading writes chapters and book; re-read next month keeps last month', async () => {
  const db = fakeDb({
    'caravanScenes/2026-12/readers/u1': { chapters: 1, book: 'gn' },
    'users/u1/server/readLog': { chapters: { 'gn:1|2026-12': { d: '2026-12-30', at: 1 } } },
  });
  await B.syncReading(
    db,
    'u1',
    { 'gn:1': '2026-12-30' },
    { 'gn:1': '2027-01-09', 'êx:1': '2027-01-09', 'êx:2': '2027-01-10', 'zz:1': '2027-01-10', 'gn:51': '2027-01-10' },
    FV,
    NOW,
  );
  // Releitura em janeiro não tira o capítulo de dezembro (cada mês conta).
  assert.equal(db.docs.get('caravanScenes/2026-12/readers/u1').chapters, 1);
  assert.deepEqual(db.docs.get('caravanScenes/2027-01/readers/u1'), {
    chapters: 3,
    book: 'êx',
    updatedAt: 'ts',
  });
  const log = db.docs.get('users/u1/server/readLog').chapters;
  assert.deepEqual(log['gn:1|2026-12'], { d: '2026-12-30', at: 1 });
  assert.deepEqual(log['gn:1|2027-01'], { d: '2027-01-09', at: NOW });
});

test('reading marked days later does not count (Guardião needs reading on time)', async () => {
  const db = fakeDb({});
  // No fim do mês, a Bíblia "lida" em dias passados: chega atrasada.
  const forged = {};
  for (let i = 1; i <= 50; i++) forged[`sl:${i}`] = `2027-01-0${1 + (i % 5)}`;
  forged['gn:1'] = '2027-01-10';
  await B.syncReading(db, 'u1', {}, forged, FV, NOW);
  assert.equal(db.docs.get('caravanScenes/2027-01/readers/u1').chapters, 1);
  const log = db.docs.get('users/u1/server/readLog').chapters;
  assert.equal(log['sl:1|2027-01'].late, true);
  // Desmarcar e marcar de novo não apaga o atraso: chega de novo atrasado.
  await B.syncReading(db, 'u1', forged, { 'gn:1': '2027-01-10' }, FV, NOW);
  await B.syncReading(db, 'u1', { 'gn:1': '2027-01-10' }, forged, FV, NOW + 3600000);
  assert.equal(db.docs.get('caravanScenes/2027-01/readers/u1').chapters, 1);
});

test('syncPairs counts days both walked, per active company', async () => {
  const db = fakeDb({
    'companies/AAA': { hostId: 'u1', guestId: 'u2' },
    'companies/BBB': { hostId: 'u3', guestId: 'u1', endedAt: '2026-12-20T12:00:00Z' },
    'caravanScenes/2027-01/walkers/u1': { sceneDays: ['2027-01-01', '2027-01-02', '2027-01-03'] },
    'caravanScenes/2027-01/walkers/u2': { sceneDays: ['2027-01-02', '2027-01-03'] },
    'caravanScenes/2027-01/walkers/u3': { sceneDays: ['2027-01-01'] },
  });
  await B.syncPairs(db, 'u1', ['2027-01'], FV);
  assert.deepEqual(db.docs.get('caravanScenes/2027-01/pairs/u1|u2'), {
    members: ['u1', 'u2'],
    days: 2,
    updatedAt: 'ts',
  });
  // Dupla que acabou antes do mês não entra.
  assert.equal(db.docs.has('caravanScenes/2027-01/pairs/u1|u3'), false);
});

test('syncChallenges counts Desafios both sides played, in the month', async () => {
  const done = {
    status: 'settled',
    challengerId: 'u1',
    opponentId: 'u2',
    participantIds: ['u1', 'u2'],
    challengerDoneAt: '2027-01-05T10:00:00',
    opponentDoneAt: '2027-01-06T10:00:00',
  };
  const scene = (d) => ({ d, s: 50, at: Date.parse(`${d}T12:00:00Z`) });
  const db = fakeDb({
    'corners/c1': done,
    // u3 nunca jogou a parte dele: não é Desafio concluído.
    'corners/c2': {
      status: 'active',
      challengerId: 'u1',
      opponentId: 'u3',
      participantIds: ['u1', 'u3'],
      challengerDoneAt: '2027-01-08T10:00:00',
    },
    // Mesmo par, mesma semana: não soma de novo.
    'corners/c3': { ...done, challengerDoneAt: '2027-01-07T10:00:00' },
    // u5 jogou, mas está banido: não conta.
    'corners/c4': {
      status: 'active',
      challengerId: 'u1',
      opponentId: 'u5',
      participantIds: ['u1', 'u5'],
      challengerDoneAt: '2027-01-08T10:00:00',
      opponentDoneAt: '2027-01-08T11:00:00',
    },
    // Semana que vira o mês: o lado de u6 é de dezembro.
    'corners/c5': {
      status: 'settled',
      weekStart: '2026-12-28',
      challengerId: 'u1',
      opponentId: 'u6',
      participantIds: ['u1', 'u6'],
      challengerDoneAt: '2027-01-02T10:00:00',
      opponentDoneAt: '2026-12-31T10:00:00',
    },
    'users/u1/server/sceneSteps': {
      scenes: {
        'a@semente': scene('2027-01-05'),
        'b@semente': scene('2027-01-07'),
        'c@semente': scene('2027-01-08'),
        'd@semente': scene('2027-01-02'),
      },
    },
    'users/u2/server/sceneSteps': { scenes: { 'a@semente': scene('2027-01-06') } },
    'users/u5/server/sceneSteps': { scenes: { 'a@semente': scene('2027-01-08') } },
    'moderation/u5': { state: 'banned' },
    'users/u6/server/sceneSteps': { scenes: { 'a@semente': scene('2026-12-31') } },
  });
  assert.equal(B.cornerChanged({ ...done, opponentDoneAt: null }, done), true);
  assert.equal(B.cornerChanged(done, { ...done, updatedAt: 'x' }), false);
  // Aceite (status muda) reconta: o lado já jogado passa a valer.
  assert.equal(B.cornerChanged({ ...done, status: 'pending' }, done), true);
  // Desafio Fornalha conferido reconta.
  assert.equal(B.cornerChanged(done, { ...done, verifiedAt: 'ts' }), true);
  await B.syncChallenges(db, { ...done, opponentDoneAt: null }, done, FV, NOW);
  assert.equal(db.docs.get('caravanScenes/2027-01/challengers/u1').done, 2);
  assert.equal(db.docs.get('caravanScenes/2027-01/challengers/u2').done, 1);
});

test('banned people stay off the live boards', async () => {
  const scene = (d) => ({ d, s: 50, at: Date.parse(`${d}T12:00:00Z`) });
  const corner = {
    status: 'settled',
    challengerId: 'u1',
    opponentId: 'u2',
    participantIds: ['u1', 'u2'],
    challengerDoneAt: '2027-01-05T10:00:00',
    opponentDoneAt: '2027-01-05T11:00:00',
  };
  const db = fakeDb({
    'moderation/u1': { state: 'suspended' },
    'corners/c1': corner,
    'users/u1/server/sceneSteps': { scenes: { 'a@semente': scene('2027-01-05') } },
    'users/u2/server/sceneSteps': { scenes: { 'a@semente': scene('2027-01-05') } },
    'caravanScenes/2027-01/challengers/u1': { done: 1 },
    'caravanScenes/2027-01/readers/u1': { chapters: 3 },
    'companies/AAA': { hostId: 'u1', guestId: 'u2' },
    'caravanScenes/2027-01/walkers/u1': { sceneDays: ['2027-01-05'] },
    'caravanScenes/2027-01/walkers/u2': { sceneDays: ['2027-01-05'] },
    'caravanScenes/2027-01/pairs/u1|u2': { members: ['u1', 'u2'], days: 1 },
  });
  await B.syncChallenges(db, null, corner, FV, NOW);
  assert.equal(db.docs.has('caravanScenes/2027-01/challengers/u1'), false);
  // O parceiro de quem foi suspenso também não ganha o Desafio por ele.
  assert.equal(db.docs.has('caravanScenes/2027-01/challengers/u2'), false);
  await B.syncReading(db, 'u1', {}, { 'gn:1': '2027-01-09', 'gn:2': '2027-01-09' }, FV, NOW);
  assert.equal(db.docs.has('caravanScenes/2027-01/readers/u1'), false);
  await B.syncPairs(db, 'u2', ['2027-01'], FV);
  assert.equal(db.docs.has('caravanScenes/2027-01/pairs/u1|u2'), false);
  assert.equal(await C.offBoards(db, 'u1'), true);
  assert.equal(await C.offBoards(db, 'u2'), false);
});

test('pairKey is order independent', () => {
  assert.equal(B.pairKey('b', 'a'), B.pairKey('a', 'b'));
  assert.equal(B.togetherDays(['1', '2'], ['2', '3']), 1);
});

test('syncPairs drops the row of a pair that no longer exists', async () => {
  const db = fakeDb({
    // u2 saiu: a Companhia ficou só com u1.
    'companies/AAA': { hostId: 'u1', guestId: null },
    'caravanScenes/2027-01/walkers/u1': { sceneDays: ['2027-01-02'] },
    'caravanScenes/2027-01/walkers/u2': { sceneDays: ['2027-01-02'] },
    'caravanScenes/2027-01/pairs/u1|u2': { members: ['u1', 'u2'], days: 1 },
  });
  await B.syncPairs(db, 'u2', ['2027-01'], FV);
  assert.equal(db.docs.has('caravanScenes/2027-01/pairs/u1|u2'), false);
});

test('syncPairs counts only days inside the pair period', async () => {
  const db = fakeDb({
    // u2 entrou dia 03 (12h BRT) e saiu dia 05: dias 01, 02 e 06 não contam.
    'companies/AAA': {
      hostId: 'u1',
      guestId: 'u2',
      createdAt: '2027-01-01T12:00:00Z',
      guestJoinedAt: '2027-01-03T15:00:00Z',
      endedAt: '2027-01-05T15:00:00Z',
    },
    'caravanScenes/2027-01/walkers/u1': {
      sceneDays: ['2027-01-01', '2027-01-02', '2027-01-03', '2027-01-04', '2027-01-05', '2027-01-06'],
    },
    'caravanScenes/2027-01/walkers/u2': {
      sceneDays: ['2027-01-01', '2027-01-02', '2027-01-03', '2027-01-05', '2027-01-06'],
    },
  });
  await B.syncPairs(db, 'u1', ['2027-01'], FV);
  assert.equal(db.docs.get('caravanScenes/2027-01/pairs/u1|u2').days, 2);
});

test('companyMembersChanged: members and end only', () => {
  const c = { hostId: 'u1', guestId: 'u2', nudgeDay: '2027-01-01' };
  assert.deepEqual(B.companyMembersChanged(c, { ...c, nudgeDay: '2027-01-02' }), []);
  assert.deepEqual(B.companyMembersChanged(c, { ...c, guestId: null }).sort(), ['u1', 'u2']);
  assert.deepEqual(B.companyMembersChanged(c, { ...c, endedAt: 'x' }).sort(), ['u1', 'u2']);
  assert.deepEqual(B.companyMembersChanged(null, { hostId: 'u1' }), ['u1']);
  const ts = (ms) => ({ toMillis: () => ms });
  assert.deepEqual(
    B.companyMembersChanged({ ...c, endedAt: ts(5) }, { ...c, endedAt: ts(5) }),
    [],
  );
});

test('made-up far months never become board rows', () => {
  assert.deepEqual(B.changedReadMonths({}, { 'gn:1': '0001-12-01', 'gn:2': '9999-01-01', 'gn:3': '2027-01-02' }, NOW), ['2027-01']);
  assert.deepEqual([...B.cornerMonths({ challengerDoneAt: '9999-01-01T00:00', fornalhaDay: '2026-12-30' }, NOW)], ['2026-12']);
  assert.deepEqual(C.changedMonths({}, { a: '0001-01-01', b: '2026-11-30', c: '2027-01-02' }, NOW), ['2027-01']);
});
