'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const C = require('./caravan');

test('scenesByMonth counts scenes per month and skips junk', () => {
  assert.deepEqual(
    C.scenesByMonth({
      a: '2026-11-18',
      b: '2026-11-13',
      c: '2026-10-30',
      d: 'ontem',
      e: null,
    }),
    { '2026-11': 2, '2026-10': 1 },
  );
  assert.deepEqual(C.scenesByMonth(undefined), {});
});

test('changedMonths lists only months whose count moved', () => {
  assert.deepEqual(
    C.changedMonths(
      { a: '2026-10-30', b: '2026-11-01' },
      { a: '2026-10-30', b: '2026-11-01', c: '2026-11-19' },
    ),
    ['2026-11'],
  );
  assert.deepEqual(C.changedMonths({ a: '2026-11-01' }, { a: '2026-11-01' }), []);
  assert.deepEqual(C.changedMonths(null, { a: '2026-11-01' }), ['2026-11']);
});

// ---- Passos recontados no servidor ------------------------------------------

// 2026-12-02 15:00 em Brasília.
const NOW = Date.parse('2026-12-02T18:00:00Z');
const INDEX = {
  steps: { 'amc-01': 60, 'rmc-08': 110 },
  multipliers: { semente: 1, caminhada: 1.5, profundezas: 2 },
};

test('brDay uses Brasília time', () => {
  assert.equal(C.brDay(Date.parse('2026-12-02T02:00:00Z')), '2026-12-01');
  assert.equal(C.brDay(Date.parse('2026-12-02T03:00:00Z')), '2026-12-02');
});

test('previousMonthStart wraps the year', () => {
  assert.equal(C.previousMonthStart('2026-12-02'), '2026-11-01');
  assert.equal(C.previousMonthStart('2027-01-15'), '2026-12-01');
});

test('maxSceneSteps mirrors computeLessonSteps with the lamp bonus', () => {
  // 110 × 2 = 220; perfeita: × 1,25 × 1,1 = 302,5 → 303.
  assert.equal(C.maxSceneSteps(110, 2, 10, 10), 303);
  // 60 × 1; metade: 30 × 1,1 = 33.
  assert.equal(C.maxSceneSteps(60, 1, 5, 10), 33);
  // Piso 10 e teto 2× a base escalada.
  assert.equal(C.maxSceneSteps(60, 1, 0, 10), 10);
  assert.equal(C.maxSceneSteps(60, 1, 0, 0), 60);
});

test('judgeEntry caps the claim by base, mode and accuracy', () => {
  const ctx = { today: '2026-12-02', index: INDEX, nowMs: NOW };
  const ok = C.judgeEntry('rmc-08@profundezas', { d: '2026-12-02', c: 10, t: 10, s: 9999 }, ctx);
  // Conta nova (10 perguntas, Interpretação ×2) passa da velha (303).
  assert.equal(ok.s, 500);
  assert.equal(ok.x, undefined);
  const honest = C.judgeEntry('amc-01@semente', { d: '2026-12-02', c: 5, t: 10, s: 30 }, ctx);
  assert.equal(honest.s, 30);
  // Sem modo: multiplicador 1; a conta nova (250) passa a velha (69).
  assert.equal(C.judgeEntry('x', { d: '2026-12-02', c: 10, t: 10, s: 999 }, ctx).s, 250);
});

test('judgeEntry refuses bad dates and shapes', () => {
  const ctx = { today: '2026-12-02', index: INDEX, nowMs: NOW };
  // Offline: cena de dias atrás conta no dia em que foi feita.
  const offline = C.judgeEntry('amc-01@semente', { d: '2026-11-01', c: 1, t: 1, s: 80 }, ctx);
  assert.deepEqual([offline.s, offline.x], [80, undefined]);
  const old = C.judgeEntry('amc-01@semente', { d: '2026-10-31', c: 1, t: 1, s: 80 }, ctx);
  assert.deepEqual([old.s, old.x], [0, 'date']);
  const future = C.judgeEntry('amc-01@semente', { d: '2026-12-04', c: 1, t: 1, s: 80 }, ctx);
  assert.equal(future.x, 'date');
  assert.equal(C.judgeEntry('a', { d: '2026-12-01', c: 1, t: 1, s: 80 }, ctx).x, undefined);
  assert.equal(C.judgeEntry('a', { d: '2026-12-03', c: 1, t: 1, s: 80 }, ctx).x, undefined);
  assert.equal(C.judgeEntry('a', { d: '2026-12-02', c: 5, t: 3, s: 80 }, ctx).x, 'shape');
  assert.equal(C.judgeEntry('a', { d: '2026-12-02', c: 1.5, t: 3, s: 80 }, ctx).x, 'shape');
  assert.equal(C.judgeEntry('a', null, ctx).x, 'date');
});

test('acceptLog keeps the first verdict and prunes old entries', () => {
  const record = {
    'amc-01@semente': { d: '2026-12-01', s: 40, at: 1 },
    'velha@semente': { d: '2026-08-01', s: 40, at: 1 },
  };
  const log = {
    'amc-01@semente': { d: '2026-12-02', c: 10, t: 10, s: 999 }, // já aceita
    'rmc-08@caminhada': { d: '2026-12-02', c: 10, t: 10, s: 227 },
  };
  const res = C.acceptLog(record, log, { nowMs: NOW, index: INDEX });
  assert.equal(res.record['amc-01@semente'].s, 40);
  assert.equal(res.record['rmc-08@caminhada'].s, 227);
  assert.equal(res.record['velha@semente'], undefined);
  assert.deepEqual(res.months, ['2026-12']);
});

test('monthTotals sums every accepted scene of the month', () => {
  const record = {
    a: { d: '2026-12-01', s: 100, at: 1 },
    b: { d: '2026-12-01', s: 100, at: 2 },
    c: { d: '2026-12-01', s: 100, at: 3 },
    d: { d: '2026-12-01', s: 300, at: 4 },
    e: { d: '2026-12-02', s: 50, at: 5 },
    f: { d: '2026-12-02', s: 0, at: 6, x: 'date' },
    g: { d: '2026-11-30', s: 70, at: 0 },
  };
  const completedOn = { old1: '2026-12-05', old2: '2026-11-03' };
  const dec = C.monthTotals(record, completedOn, '2026-12');
  assert.deepEqual([dec.steps, dec.days], [650, 3]);
  const nov = C.monthTotals(record, completedOn, '2026-11');
  assert.deepEqual([nov.steps, nov.days], [70, 2]);
});

test('monthTotals splits steps by mode', () => {
  const record = {
    'a@profundezas': { d: '2026-12-01', s: 300, at: 1 },
    'b@semente': { d: '2026-12-01', s: 80, at: 2 },
    'c@semente': { d: '2026-12-01', s: 80, at: 3 },
    'd@profundezas': { d: '2026-12-01', s: 300, at: 4 },
    e: { d: '2026-12-02', s: 60, at: 5 }, // sem modo: Observação
  };
  const t = C.monthTotals(record, {}, '2026-12');
  assert.deepEqual(t.modeSteps, { profundezas: 600, semente: 220 });
  assert.deepEqual(t.modeScenes, { profundezas: 2, semente: 3 });
  assert.equal(t.mainMode, 'semente');
});

test('monthTotals stops at the impossible-day lock', () => {
  const record = {};
  for (let i = 0; i < C.DAILY_SCENE_CAP + 5; i++) {
    record[`s${i}`] = { d: '2026-12-01', s: 10, at: i };
  }
  const t = C.monthTotals(record, {}, '2026-12');
  assert.equal(t.steps, C.DAILY_SCENE_CAP * 10);
});

test('mainModeOf breaks ties toward the harder mode', () => {
  assert.equal(C.mainModeOf({ semente: 4, profundezas: 4 }), 'profundezas');
  assert.equal(C.mainModeOf({ caminhada: 5, profundezas: 2 }), 'caminhada');
  assert.equal(C.mainModeOf({}), null);
});

test('stepsFromTrails reads xpReward and stepsReward', () => {
  const steps = C.stepsFromTrails([
    { modules: [{ missions: [{ slug: 'a', xpReward: 60 }, { slug: 'b', stepsReward: 110 }, { slug: 'c' }] }] },
    { modules: null },
  ]);
  assert.deepEqual(steps, { a: 60, b: 110, c: 50 });
});

test('newLogKeys lists keys added since the last save', () => {
  assert.deepEqual(C.newLogKeys({ a: {} }, { a: {}, b: {} }), ['b']);
  assert.deepEqual(C.newLogKeys(undefined, { a: {} }), ['a']);
  assert.deepEqual(C.newLogKeys({ a: {} }, undefined), []);
});

// ---- syncProgress com Firestore falso ----------------------------------------

function fakeDb(seed = {}) {
  const docs = new Map(Object.entries(seed));
  const snap = (path) => ({
    exists: docs.has(path),
    id: path.split('/').pop(),
    data: () => docs.get(path),
  });
  const doc = (path) => ({
    path,
    get: async () => snap(path),
    set: async (data) => docs.set(path, data),
  });
  const collection = (path) => {
    const list = async () => ({
      docs: [...docs.keys()]
        .filter((p) => p.startsWith(`${path}/`) && !p.slice(path.length + 1).includes('/'))
        .map(snap),
    });
    return { get: list, select: () => ({ get: list }) };
  };
  return {
    docs,
    doc,
    collection,
    runTransaction: async (fn) =>
      fn({
        get: (ref) => ref.get(),
        set: (ref, data) => docs.set(ref.path, data),
        delete: (ref) => docs.delete(ref.path),
      }),
  };
}
const FV = { serverTimestamp: () => 'ts' };

test('syncProgress records server steps with the daily cap', async () => {
  C.resetIndexCache();
  const db = fakeDb({
    'content_meta/catalog': { version: 7 },
    'content_difficulties/profundezas': { xpMultiplier: 2 },
    'content_trails/amos-cap': {
      modules: [{ missions: [{ slug: 'amc-01', xpReward: 110 }] }],
    },
  });
  const after = {
    missionCompletedOn: { 'amc-01': '2026-12-02' },
    sceneLog: { 'amc-01@profundezas': { d: '2026-12-02', c: 10, t: 10, s: 5000 } },
  };
  const res = await C.syncProgress(db, 'u1', {}, after, FV, NOW);
  assert.deepEqual(res.months, ['2026-12']);
  const row = db.docs.get('caravanScenes/2026-12/walkers/u1');
  assert.deepEqual([row.scenes, row.steps, row.days], [1, 500, 1]);
  assert.equal(db.docs.get('content_meta/scene_steps').steps['amc-01'], 110);

  // Mesmo save de novo: nada novo, nada muda.
  const again = await C.syncProgress(db, 'u1', after, after, FV, NOW);
  assert.deepEqual(again.months, []);

  // Cliente tenta reescrever a cena já aceita com outra data: ignorado.
  // (A cena nova b chega com data de ontem, como quem jogou offline.)
  const tampered = {
    ...after,
    sceneLog: {
      'amc-01@profundezas': { d: '2026-12-01', c: 10, t: 10, s: 5000 },
      'b@profundezas': { d: '2026-12-01', c: 10, t: 10, s: 5000 },
    },
  };
  await C.syncProgress(db, 'u1', after, tampered, FV, NOW);
  const rec = db.docs.get('users/u1/server/sceneSteps').scenes;
  assert.equal(rec['amc-01@profundezas'].d, '2026-12-02');
  // b: teto da conta nova, 10 perguntas em Interpretação = 500.
  const row2 = db.docs.get('caravanScenes/2026-12/walkers/u1');
  assert.deepEqual([row2.steps, row2.days], [1000, 2]);
  assert.deepEqual(row2.modeSteps, { profundezas: 1000 });
  assert.equal(row2.mainMode, 'profundezas');
});

test('Fornalha steps join the total and the main-mode podium, and count days', () => {
  const record = {
    'a@caminhada': { d: '2026-12-01', s: 100, at: 1 },
    'fornalha:2026-12-01': { d: '2026-12-01', s: 50, at: 2 },
    'fornalha:2026-12-03': { d: '2026-12-03', s: 30, at: 3 },
  };
  const t = C.monthTotals(record, {}, '2026-12');
  assert.equal(t.steps, 180);
  assert.deepEqual(t.modeSteps, { caminhada: 180 });
  assert.deepEqual(t.modeScenes, { caminhada: 1 });
  assert.equal(t.days, 2); // Constante: dias com cena ou Fornalha
});

test('acceptLog ignores fornalha keys sent by the app', () => {
  const res = C.acceptLog({}, { 'fornalha:2026-12-02': { d: '2026-12-02', c: 5, t: 5, s: 999 } }, { nowMs: NOW, index: INDEX });
  assert.deepEqual(res.record, {});
});

test('monthScenes counts each mode of a scene once, never the first twice', () => {
  const record = {
    'gn-1@semente': { d: '2026-12-02', s: 50 },
    'gn-1@caminhada': { d: '2026-12-05', s: 60 },
    'gn-2@semente': { d: '2026-12-05', s: 0, x: 'date' },
    'fornalha:2026-12-05': { d: '2026-12-05', s: 30 },
    'gn-3@caminhada': { d: '2026-11-30', s: 60 },
  };
  const completedOn = {
    'gn-1': '2026-12-02',
    'gn-2': '2026-12-05',
    'gn-4': '2026-12-01',
    'gn-3': '2026-11-02',
  };
  // gn-1: 2 leituras; gn-2: só missionCompletedOn (registro recusado) = 1;
  // gn-4: build antigo = 1; gn-3 fora do mês.
  assert.equal(C.monthScenes(record, completedOn, '2026-12'), 4);
  assert.equal(C.monthScenes(undefined, undefined, '2026-12'), 0);
});

test('maxSceneStepsV2: new scene formula cap per mode', () => {
  assert.equal(C.maxSceneStepsV2('semente', 5, 5), 125);
  assert.equal(C.maxSceneStepsV2('caminhada', 5, 5), 188);
  assert.equal(C.maxSceneStepsV2('profundezas', 5, 5), 250);
  assert.equal(C.maxSceneStepsV2(null, 8, 8), 200);
  // Six-question scene: the cap follows the real question count (60 + 30 + 60).
  assert.equal(C.maxSceneStepsV2('semente', 6, 6), 150);
  assert.equal(C.maxSceneStepsV2('semente', 0, 5), 35);
});

test('judgeEntry: entrada v2 usa só o teto novo, mesmo com base grande', () => {
  const ctx = {
    today: '2026-12-02',
    index: { steps: { big: 100 }, multipliers: { semente: 1 } },
    nowMs: 0,
  };
  const v2 = C.judgeEntry('big@semente', { d: '2026-12-02', c: 5, t: 5, s: 9999, v: 2 }, ctx);
  assert.equal(v2.s, 125);
  const old = C.judgeEntry('big@semente', { d: '2026-12-02', c: 5, t: 5, s: 9999 }, ctx);
  assert.equal(old.s, 138);
});
