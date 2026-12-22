'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const M = require('./month_close');

function person(name, { record = {}, completedOn = {}, readOn = {}, bibleHidden = false } = {}) {
  return { name, record, completedOn, readOn, bibleHidden };
}

test('monthToSettle closes the previous month in Brasília time', () => {
  // 2027-01-02 00:05 BRT = 03:05 UTC
  assert.equal(M.monthToSettle(Date.parse('2027-01-02T03:05:00Z')), '2026-12');
  assert.equal(M.monthToSettle(Date.parse('2027-03-02T03:05:00Z')), '2027-02');
  assert.equal(M.previousMonth('2027-01'), '2026-12');
});

test('topOf: whoever has the most wins, ties all win, zero wins nothing', () => {
  assert.deepEqual(M.topOf([{ uid: 'a', value: 3 }, { uid: 'b', value: 5 }]), {
    value: 5,
    winners: [{ uid: 'b', value: 5 }],
  });
  assert.equal(M.topOf([{ uid: 'a', value: 1 }, { uid: 'b', value: 1 }]).winners.length, 2);
  assert.equal(M.topOf([{ uid: 'a', value: 0 }]), null);
  assert.equal(M.topOf([]), null);
});

test('podiumOf: top 3 places, ties share a place', () => {
  const p = M.podiumOf([
    { uid: 'a', name: 'A', steps: 100 },
    { uid: 'b', name: 'B', steps: 300 },
    { uid: 'c', name: 'C', steps: 300 },
    { uid: 'd', name: 'D', steps: 50 },
    { uid: 'e', name: 'E', steps: 0 },
  ]);
  assert.deepEqual(
    p.map((e) => [e.uid, e.place]),
    [['b', 1], ['c', 1], ['a', 3]],
  );
});

test('readingOf counts chapters of the month and the most read book', () => {
  const r = M.readingOf(
    { 'gn:1': '2026-12-01', 'gn:2': '2026-12-02', 'jo:3': '2026-12-03', 'sl:1': '2026-11-30' },
    '2026-12',
  );
  assert.deepEqual(r, { chapters: 3, book: 'gn' });
  assert.deepEqual(M.readingOf(undefined, '2026-12'), { chapters: 0, book: null });
});

test('challengesDone counts a Desafio only when both sides played it in its week', () => {
  const corners = [
    { status: 'settled', weekStart: '2026-11-30', challengerId: 'a', opponentId: 'b', challengerDoneAt: '2026-12-05T10:00:00', opponentDoneAt: '2026-12-06T09:00:00' },
    // Só um lado jogou: não é Desafio concluído.
    { status: 'active', weekStart: '2026-12-14', challengerId: 'a', opponentId: 'c', challengerDoneAt: '2026-12-20T10:00:00' },
    // Semana que vira o mês: vale no mês de cada lado.
    { status: 'settled', weekStart: '2026-11-23', challengerId: 'b', opponentId: 'a', challengerDoneAt: '2026-11-29T10:00:00', opponentDoneAt: '2026-11-30T10:00:00' },
    { status: 'settled', weekStart: '2026-12-28', challengerId: 'g', opponentId: 'h', challengerDoneAt: '2026-12-31T10:00:00', opponentDoneAt: '2027-01-02T10:00:00' },
    // Nunca aceito: não conta.
    { status: 'pending', kind: 'fornalha', fornalhaDay: '2026-12-10', challengerId: 'a', opponentId: 'd', challengerDoneAt: '2026-12-10T10:00:00', opponentDoneAt: '2026-12-10T11:00:00' },
    { status: 'declined', kind: 'fornalha', fornalhaDay: '2026-12-11', challengerId: 'a', opponentId: 'd', challengerDoneAt: '2026-12-11T10:00:00', opponentDoneAt: '2026-12-11T11:00:00' },
    // Relógio do aparelho fora da semana do desafio: o lado não vale.
    { status: 'settled', weekStart: '2026-12-07', challengerId: 'e', opponentId: 'f', challengerDoneAt: '2026-12-14T00:30:00', opponentDoneAt: '2026-12-13T23:30:00' },
    // Fornalha aceita vale no dia combinado, não no relógio.
    { status: 'settled', kind: 'fornalha', fornalhaDay: '2026-12-12', challengerId: 'd', opponentId: 'c', challengerDoneAt: '2027-03-01T10:00:00', opponentDoneAt: 'x' },
  ];
  const all = { scene: { has: () => true }, fornalha: { has: () => true } };
  assert.deepEqual(M.challengesDone(corners, '2026-12', () => all), { a: 1, b: 1, c: 1, d: 1 });
  // Semana que vira o mês: concluído no dia 2, conta em janeiro para os dois.
  assert.deepEqual(M.challengesDone(corners, '2027-01', () => all), { g: 1, h: 1 });
  // Sem jogo visto pelo servidor (ou sem dados), nada conta.
  const none = { scene: new Set(), fornalha: new Set() };
  assert.deepEqual(M.challengesDone(corners, '2026-12', () => none), {});
  assert.deepEqual(M.challengesDone(corners, '2026-12'), {});
});

test('challengesDone: one per pair per week (scenes) and per day (Fornalha), only real play', () => {
  const s = (side, day) => ({ status: 'settled', weekStart: '2026-12-14', challengerId: 'a', opponentId: side, challengerDoneAt: `${day}T10:00:00`, opponentDoneAt: `${day}T11:00:00` });
  const f = (side, day) => ({ status: 'settled', kind: 'fornalha', fornalhaDay: day, challengerId: 'a', opponentId: side, challengerDoneAt: `${day}T10:00:00`, opponentDoneAt: `${day}T11:00:00` });
  const corners = [
    s('b', '2026-12-14'), s('b', '2026-12-15'), s('b', '2026-12-16'), // mesmo par, mesma semana
    s('c', '2026-12-15'), // outro par
    s('d', '2026-12-17'), // dia sem cena
    f('b', '2026-12-18'), f('b', '2026-12-18'), // mesmo par, mesmo dia
    f('c', '2026-12-18'), // outro par
    f('d', '2026-12-19'), // Fornalha não entregue
  ];
  const played = {
    scene: new Set(['2026-12-14', '2026-12-15', '2026-12-16']),
    fornalha: new Set(['2026-12-18']),
  };
  const everyday = { scene: { has: () => true }, fornalha: { has: () => true } };
  assert.deepEqual(M.challengesDone(corners, '2026-12', (u) => (u === 'a' ? played : everyday)), {
    a: 4,
    b: 2,
    c: 2,
  });
});

test('challengesDone: nothing counts before the Desafio existed (server create time)', () => {
  const all = { scene: { has: () => true }, fornalha: { has: () => true } };
  const created = Date.parse('2026-12-17T15:00:00Z');
  const base = { status: 'settled', challengerId: 'a', opponentId: 'b', createdMs: created };
  const corners = [
    // weekStart e DoneAt de semanas passadas: o aparelho mentiu.
    { ...base, weekStart: '2026-12-07', challengerDoneAt: '2026-12-08T10:00:00', opponentDoneAt: '2026-12-08T11:00:00' },
    { ...base, opponentId: 'c', weekStart: '2026-11-30', challengerDoneAt: '2026-12-01T10:00:00', opponentDoneAt: '2026-12-01T11:00:00' },
    // Na semana em que nasceu: vale.
    { ...base, opponentId: 'd', weekStart: '2026-12-14', challengerDoneAt: '2026-12-18T10:00:00', opponentDoneAt: '2026-12-19T11:00:00' },
    // Depois da semana em que nasceu: não vale.
    { ...base, opponentId: 'e', weekStart: '2026-12-28', challengerDoneAt: '2026-12-29T10:00:00', opponentDoneAt: '2026-12-29T11:00:00' },
  ];
  assert.deepEqual(M.challengesDone(corners, '2026-12', () => all), { a: 1, d: 1 });
});

test('challengesDone: a device ahead of Brasilia keeps the week it created the Desafio in', () => {
  const all = { scene: { has: () => true }, fornalha: { has: () => true } };
  // Lisboa, segunda 14/12 01:00 = domingo 13/12 22:00 em Brasília.
  const created = Date.parse('2026-12-14T01:00:00Z');
  const corner = {
    status: 'settled', challengerId: 'a', opponentId: 'b', createdMs: created,
    weekStart: '2026-12-14', challengerDoneAt: '2026-12-16T10:00:00', opponentDoneAt: '2026-12-16T11:00:00',
  };
  assert.deepEqual(M.challengesDone([corner], '2026-12', () => all), { a: 1, b: 1 });
});

test('cornerOf adds the server create time', () => {
  const c = M.cornerOf({ data: () => ({ status: 'active', createdMs: 1 }), createTime: { toMillis: () => 42 } });
  assert.deepEqual(c, { status: 'active', createdMs: 42 });
  assert.equal(M.cornerOf({ data: () => ({}) }).createdMs, null);
});

test('playedDays: scene days from record and old builds, Fornalha days from the server', () => {
  const p = M.playedDays(
    {
      'x@semente': { d: '2026-12-03', s: 50, at: Date.parse('2026-12-05T12:00:00Z'), late: true },
      'y@semente': { d: '2026-12-04', s: 0, x: 'slug', at: Date.parse('2026-12-04T12:00:00Z') },
      'fornalha:2026-12-06': { d: '2026-12-06', s: 0, at: 1 },
    },
    { old: '2026-12-01' },
    '2026-12',
  );
  assert.deepEqual([...p.scene].sort(), ['2026-12-01', '2026-12-03']);
  assert.deepEqual([...p.fornalha], ['2026-12-06']);
});

test('readingOf: only real chapters, capped per day', () => {
  const many = {};
  for (let i = 1; i <= 50; i++) many[`gn:${i}`] = '2026-12-01';
  many['sl:1'] = '2026-12-02';
  many['zz:1'] = '2026-12-02';
  many['sl:151'] = '2026-12-02';
  many['gn:1:3'] = '2026-12-02';
  const r = M.readingOf(many, '2026-12');
  assert.equal(r.chapters, M.READ_DAY_CAP + 1);
  assert.equal(r.book, 'gn');
  assert.equal(M.chapterBook('êx:40'), 'êx');
  assert.equal(M.chapterBook('êx:41'), null);
});

test('pairActiveIn: a pair that ended before the month does not count', () => {
  assert.equal(M.pairActiveIn({}, '2026-12'), true);
  assert.equal(M.pairActiveIn({ endedAt: '2026-11-20T12:00:00Z' }, '2026-12'), false);
  assert.equal(M.pairActiveIn({ endedAt: '2026-12-10T12:00:00Z' }, '2026-12'), true);
});

test('December: podium from the app board, capped by what scenes and Fornalha can pay', () => {
  const people = new Map([
    ['a', person('Ana', { completedOn: { s1: '2026-12-01', s2: '2026-12-02' } })],
    ['b', person('Bia', {
      completedOn: { s3: '2026-12-01' },
      record: { 'fornalha:2026-12-03': { d: '2026-12-03', s: 30 } },
    })],
  ]);
  const close = M.buildClose('2026-12', {
    people,
    leagueRows: [
      { uid: 'a', steps: 300 },
      // 1 cena (teto 400) + Fornalha 30: 99999 vira 430.
      { uid: 'b', steps: 99999 },
      { uid: 'ghost', steps: 500 },
    ],
  });
  assert.deepEqual(
    close.podium.all.map((e) => [e.uid, e.steps, e.place]),
    [['b', 430, 1], ['a', 300, 2]],
  );
});

test('January on: one podium per main mode, from the server record', () => {
  const people = new Map([
    ['a', person('Ana', { record: { 'x@semente': { d: '2027-01-02', s: 100 } } })],
    ['b', person('Bia', { record: { 'y@profundezas': { d: '2027-01-02', s: 250 } } })],
    ['c', person('Caio', { record: { 'z@profundezas': { d: '2027-01-03', s: 200 } } })],
  ]);
  const close = M.buildClose('2027-01', { people });
  assert.deepEqual(close.podium.semente.map((e) => e.uid), ['a']);
  assert.deepEqual(close.podium.caminhada, []);
  assert.deepEqual(close.podium.profundezas.map((e) => [e.uid, e.place]), [['b', 1], ['c', 2]]);
});

test('titles: Constante counts scene and Fornalha days; Guardião keeps the book and privacy', () => {
  const people = new Map([
    ['a', person('Ana', {
      completedOn: { s1: '2026-12-01' },
      record: { 'fornalha:2026-12-02': { d: '2026-12-02', s: 20 } },
    })],
    ['b', person('Bia', {
      completedOn: { s2: '2026-12-05' },
      readOn: { 'gn:1': '2026-12-05', 'gn:2': '2026-12-06' },
      bibleHidden: true,
    })],
  ]);
  const close = M.buildClose('2026-12', { people });
  assert.deepEqual(close.titles.constante, { value: 2, winners: [{ uid: 'a', name: 'Ana' }] });
  assert.deepEqual(close.titles.guardiao, {
    value: 2,
    winners: [{ uid: 'b', name: 'Bia', book: 'gn', hidden: true }],
  });
  assert.equal(close.walkers, 2);
});

test('Companheiro: days both did a scene; same pair twice counts once; ended pair out', () => {
  const people = new Map([
    ['a', person('Ana', { completedOn: { s1: '2026-12-01', s2: '2026-12-02', s3: '2026-12-03' } })],
    ['b', person('Bia', { completedOn: { s4: '2026-12-01', s5: '2026-12-03' } })],
    ['c', person('Caio', { completedOn: { s6: '2026-12-01' } })],
    ['d', person('Dani', { completedOn: { s7: '2026-12-01' } })],
  ]);
  const close = M.buildClose('2026-12', {
    people,
    companies: [
      { hostId: 'a', guestId: 'b' },
      { hostId: 'b', guestId: 'a' },
      { hostId: 'c', guestId: 'd', endedAt: '2026-11-01T12:00:00Z' },
    ],
  });
  assert.equal(close.titles.companheiro.value, 2);
  assert.deepEqual(close.titles.companheiro.pairs, [
    { members: [{ uid: 'a', name: 'Ana' }, { uid: 'b', name: 'Bia' }] },
  ]);
});

/** O Firestore recusa lista dentro de lista em qualquer ponto do doc. */
function hasNestedArray(v, inArray = false) {
  if (Array.isArray(v)) return inArray || v.some((x) => hasNestedArray(x, true));
  if (v && typeof v === 'object') return Object.values(v).some((x) => hasNestedArray(x, false));
  return false;
}

test('the close document has no array inside an array (Firestore refuses it)', () => {
  const people = new Map([
    ['a', person('Ana', { completedOn: { s1: '2026-12-01', s2: '2026-12-02' } })],
    ['b', person('Bia', { completedOn: { s3: '2026-12-01', s4: '2026-12-02' } })],
    ['c', person('Caio', { completedOn: { s5: '2026-12-01' }, readOn: { 'gn:1': '2026-12-01' } })],
  ]);
  const close = M.buildClose('2026-12', {
    people,
    leagueRows: [{ uid: 'a', steps: 10 }],
    companies: [{ hostId: 'a', guestId: 'b' }],
  });
  assert.ok(close.titles.companheiro);
  assert.equal(hasNestedArray(close), false);
  const awards = M.awardsByUid(close);
  assert.equal(awards.get('a').find((x) => x.t === 'companheiro').with, 'b');
  assert.equal(awards.get('b').find((x) => x.t === 'companheiro').with, 'a');
  for (const list of awards.values()) assert.equal(hasNestedArray(list), false);
});

test('impossible dates never crash the close and never count', () => {
  const people = new Map([
    ['a', person('Ana', {
      completedOn: { s1: '2026-12-00', s2: '2026-12-32', s3: '2026-12-05' },
      readOn: { 'gn:1': '2026-12-00', 'gn:2': '2026-12-39' },
    })],
    ['b', person('Bia', { completedOn: { s4: '2026-12-05' } })],
  ]);
  const corners = [
    { status: 'active', challengerId: 'a', opponentId: 'b', challengerDoneAt: '2026-12-00T10:00:00Z' },
    { status: 'active', challengerId: 'b', opponentId: 'a', weekStart: '2026-12-00', challengerDoneAt: '2026-12-05T10:00:00Z' },
    { status: 'active', kind: 'fornalha', fornalhaDay: '2026-12-32', challengerId: 'a', opponentId: 'b', challengerDoneAt: 'x' },
  ];
  const close = M.buildClose('2026-12', { people, corners });
  assert.equal(close.titles.constante.value, 1);
  assert.equal(close.titles.guardiao, undefined);
  assert.equal(close.titles.desafiante, undefined);
  assert.equal(M.mondayOfDay('2026-12-00'), null);
});

test('one broken person is left out; everybody else still closes', () => {
  const broken = person('Ana');
  Object.defineProperty(broken, 'record', { get() { throw new Error('boom'); } });
  const people = new Map([
    ['a', broken],
    ['b', person('Bia', { completedOn: { s1: '2026-12-01' } })],
  ]);
  const close = M.buildClose('2026-12', { people, leagueRows: [{ uid: 'a', steps: 9 }, { uid: 'b', steps: 5 }] });
  assert.deepEqual(close.skipped, ['a']);
  assert.deepEqual(close.titles.constante.winners.map((w) => w.uid), ['b']);
  assert.deepEqual(close.podium.all.map((e) => e.uid), ['b']);
  assert.equal(people.size, 2);
});

test('loadCorners also finds Fornalha of day 1-2 created the month before', async () => {
  const docs = {
    w: { id: 'w', data: () => ({ weekStart: '2026-11-30' }) },
    f: { id: 'f', data: () => ({ weekStart: '2026-11-23', kind: 'fornalha', fornalhaDay: '2026-12-01' }) },
    // Semana inventada lá na frente: não entra.
    far: { id: 'far', data: () => ({ weekStart: '2099-01-05' }) },
  };
  // Consulta com where/select encadeados; filtra os docs pelos where.
  const query = (filters) => ({
    where: (f, op, v) => query([...filters, [f, op, v]]),
    select: () => query(filters),
    get: async () => ({
      docs: Object.values(docs).filter((d) =>
        filters.every(([f, op, v]) => {
          const x = d.data()[f];
          if (x == null) return false;
          return op === '>=' ? x >= v : op === '<=' ? x <= v : x === v;
        }),
      ),
    }),
  });
  const db = { collection: () => query([]) };
  const list = await M.loadCorners(db, '2026-12');
  assert.equal(list.length, 2);
});

test('no activity: no titles, nobody on the podium', () => {
  const close = M.buildClose('2026-12', { people: new Map([['a', person('Ana')]]) });
  assert.deepEqual(close.titles, {});
  assert.deepEqual(close.podium.all, []);
  assert.deepEqual(close.winnerIds, []);
  assert.equal(close.walkers, 0);
});

test('awardsByUid gives each winner their entries; the pair knows the partner', () => {
  const people = new Map([
    ['a', person('Ana', { completedOn: { s1: '2026-12-01' } })],
    ['b', person('Bia', { completedOn: { s2: '2026-12-01' } })],
  ]);
  const close = M.buildClose('2026-12', {
    people,
    leagueRows: [{ uid: 'a', steps: 100 }],
    companies: [{ hostId: 'a', guestId: 'b' }],
    corners: [{ status: 'settled', challengerId: 'b', opponentId: 'a', challengerDoneAt: '2026-12-01T08:00:00', opponentDoneAt: '2026-12-01T09:00:00' }],
  });
  const awards = M.awardsByUid(close);
  assert.deepEqual(close.winnerIds, ['a', 'b']);
  assert.deepEqual(
    awards.get('a').map((x) => x.t).sort(),
    ['companheiro', 'constante', 'desafiante', 'podium'],
  );
  assert.deepEqual(awards.get('b').map((x) => x.t).sort(), ['companheiro', 'constante', 'desafiante']);
  assert.equal(awards.get('a').find((x) => x.t === 'companheiro').with, 'b');
  assert.ok(awards.get('a').every((x) => x.m === '2026-12'));
});

test('winnerCopy speaks the app language and names what was won', () => {
  const pt = M.winnerCopy('2026-12', [{ t: 'constante' }, { t: 'podium' }], 'pt');
  assert.equal(pt.title, 'A Caravana de dezembro fechou');
  assert.match(pt.body, /Constante · Pódio/);
  assert.match(M.winnerCopy('2026-12', [{ t: 'guardiao' }], 'en').title, /December/);
  assert.match(M.winnerCopy('2026-12', [{ t: 'guardiao' }], 'xx').title, /dezembro/);
});

test('sceneGoal: December uses walkers × 12, January on uses last month scenes + 10%', () => {
  assert.equal(M.sceneGoal('2026-12', { lastMonthWalkers: 24 }), 290);
  assert.equal(M.sceneGoal('2026-12', { lastMonthWalkers: 0 }), 60);
  assert.equal(M.sceneGoal('2027-01', { lastMonthScenes: 480 }), 530);
  assert.equal(M.sceneGoal('2027-01', { lastMonthScenes: 10 }), 60);
});

test('journey: scenes per day across people, goal day when the sum reaches the goal', () => {
  const people = new Map([
    ['a', person('A', {
      record: {
        'gn-1@semente': { d: '2027-01-01', s: 10 },
        'gn-2@semente': { d: '2027-01-03', s: 10 },
        'fornalha:2027-01-03': { d: '2027-01-03', s: 20 },
        'gn-3@semente': { d: '2027-01-03', s: 10, x: true },
        'gn-4@semente': { d: '2026-12-31', s: 10 },
      },
    })],
    ['b', person('B', { completedOn: { 'ex-1': '2027-01-03', 'gn-1': '2027-01-05' } })],
  ]);
  const j = M.journeyOf('2027-01', people, 3);
  assert.equal(j.daily.length, 31);
  assert.deepEqual(j.daily.slice(0, 5), [1, 0, 2, 0, 1]);
  assert.equal(j.scenes, 4);
  assert.equal(j.goal, 3);
  assert.equal(j.goalDay, 3);
  assert.equal(M.journeyOf('2027-01', people, 10).goalDay, null);
  assert.equal(M.journeyOf('2027-02', new Map(), 60).daily.length, 28);
  assert.deepEqual(M.buildClose('2027-01', { people, goal: 3 }).journey, j);
});

test('winners carry their face (photo or portrait style) next to the name', () => {
  const rec = { 'gn-1@semente': { d: '2027-01-02', s: 30 } };
  const people = new Map([
    ['a', { ...person('Ana', { record: rec }), photo: 'https://x/a.jpg' }],
    ['b', { ...person('Bia', { record: rec }), portrait: 'illustrated' }],
  ]);
  const close = M.buildClose('2027-01', { people });
  const podium = close.podium.semente;
  assert.equal(podium.find((e) => e.uid === 'a').photo, 'https://x/a.jpg');
  assert.equal(podium.find((e) => e.uid === 'b').portrait, 'illustrated');
  assert.equal(podium.find((e) => e.uid === 'b').photo, undefined);
  assert.equal(close.titles.constante.winners.find((w) => w.uid === 'a').photo, 'https://x/a.jpg');
});

test('pairWindow / pairTogetherDays: only days inside the pair period count', () => {
  const ts = (iso) => ({ toMillis: () => Date.parse(iso) });
  // Entrou dia 10 às 10h BRT, saiu dia 20 às 23h BRT (dia 21 em UTC).
  const c = { guestJoinedAt: ts('2026-12-10T13:00:00Z'), endedAt: ts('2026-12-21T02:00:00Z') };
  assert.deepEqual(M.pairWindow(c), { from: '2026-12-10', to: '2026-12-20' });
  // Sem guestJoinedAt: createdAt.
  assert.equal(M.pairWindow({ createdAt: '2026-12-05T12:00:00Z' }).from, '2026-12-05');
  assert.deepEqual(M.pairWindow({}), { from: null, to: null });

  const a = ['2026-12-02', '2026-12-10', '2026-12-15', '2026-12-20', '2026-12-21'];
  const b = new Set(a);
  assert.equal(M.pairTogetherDays([c], a, b), 3);
  assert.equal(M.pairTogetherDays([{}], a, b), 5);
  assert.equal(M.pairTogetherDays([], a, b), 0);
  // Refez a Companhia: soma os dois períodos.
  const again = { guestJoinedAt: ts('2026-12-21T12:00:00Z') };
  assert.equal(M.pairTogetherDays([c, again], a, b), 4);
});

test('Companheiro counts only the days of the pair period', () => {
  const ts = (iso) => ({ toMillis: () => Date.parse(iso) });
  const days = { s1: '2026-12-01', s2: '2026-12-02', s3: '2026-12-03', s4: '2026-12-04' };
  const people = new Map([
    ['a', person('Ana', { completedOn: days })],
    ['b', person('Bia', { completedOn: days })],
  ]);
  const close = M.buildClose('2026-12', {
    people,
    companies: [
      { hostId: 'a', guestId: 'b', guestJoinedAt: ts('2026-12-02T12:00:00Z'), endedAt: ts('2026-12-03T12:00:00Z') },
    ],
  });
  assert.equal(close.titles.companheiro.value, 2);
});

test('legacyCompleted: capped per day, odd slugs out', () => {
  const C = require('./caravan');
  const done = { 'Bad Slug!': '2026-12-01' };
  for (let i = 0; i < 20; i++) done[`s${String(i).padStart(2, '0')}`] = '2026-12-01';
  const out = C.legacyCompleted({}, done, '2026-12');
  assert.equal(out.length, C.LEGACY_DAY_CAP);
  assert.ok(out.every(([slug]) => slug !== 'Bad Slug!'));
});

test('acceptReads: a stale device dropping chapters does not make them late', () => {
  const day = (d) => Date.parse(`${d}T15:00:00Z`);
  let log = M.acceptReads({}, {}, { 'gn:1': '2026-12-05' }, day('2026-12-05')).log;
  // Outro aparelho regrava o mapa sem o capítulo; depois ele volta.
  log = M.acceptReads(log, { 'gn:1': '2026-12-05' }, {}, day('2026-12-20')).log;
  assert.deepEqual(M.readMapOf(log, '2026-12'), {});
  log = M.acceptReads(log, {}, { 'gn:1': '2026-12-05' }, day('2026-12-21')).log;
  assert.deepEqual(M.readMapOf(log, '2026-12'), { 'gn:1': '2026-12-05' });
  // Releitura no dia 1º: dezembro continua contando.
  log = M.acceptReads(log, { 'gn:1': '2026-12-05' }, { 'gn:1': '2027-01-01' }, day('2027-01-01')).log;
  assert.deepEqual(M.readMapOf(log, '2026-12'), { 'gn:1': '2026-12-05' });
  assert.deepEqual(M.readMapOf(log, '2027-01'), { 'gn:1': '2027-01-01' });
});
