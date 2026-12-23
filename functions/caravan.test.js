'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const C = require('./caravan');

// O índice do catálogo fica em memória no módulo: cada teste começa sem.
test.beforeEach(() => C.resetIndexCache());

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
  steps: { 'amc-01': 60, 'rmc-08': 110, x: 50, a: 50, b: 50 },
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
  const t = (iso, n) => Date.parse(`${iso}T15:00:00Z`) + n;
  const record = {
    a: { d: '2026-12-01', s: 100, at: t('2026-12-01', 1) },
    b: { d: '2026-12-01', s: 100, at: t('2026-12-01', 2) },
    c: { d: '2026-12-01', s: 100, at: t('2026-12-01', 3) },
    d: { d: '2026-12-01', s: 300, at: t('2026-12-01', 4) },
    e: { d: '2026-12-02', s: 50, at: t('2026-12-02', 5) },
    f: { d: '2026-12-02', s: 0, at: t('2026-12-02', 6), x: 'date' },
    g: { d: '2026-11-30', s: 70, at: t('2026-11-30', 0) },
  };
  // old2: build antigo, antes do 1º registro (30/11) = vale. old1: depois
  // do registro, sem entrada (dia da Caminhada ou cena ligada) = não vale.
  const completedOn = { old1: '2026-12-05', old2: '2026-11-03' };
  const dec = C.monthTotals(record, completedOn, '2026-12');
  assert.deepEqual([dec.steps, dec.days], [650, 2]);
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
      modules: [{ missions: [{ slug: 'amc-01', xpReward: 110 }, { slug: 'b', xpReward: 110 }] }],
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

test('syncProgress drops the record before a progress reset, once per mark', async () => {
  C.resetIndexCache();
  const before = Date.parse('2026-12-01T15:00:00Z');
  const resetAt = NOW - 60 * 1000;
  const db = fakeDb({
    'content_meta/catalog': { version: 7 },
    'content_trails/t': { modules: [{ missions: [{ slug: 'a', xpReward: 50 }, { slug: 'b', xpReward: 50 }] }] },
    'users/u1/server/sceneSteps': {
      scenes: {
        'a@semente': { d: '2026-12-01', s: 50, at: before },
        'fornalha:2026-12-01': { d: '2026-12-01', s: 30, at: before },
        'b@semente': { d: '2026-12-02', s: 50, at: NOW - 1000 }, // depois do reset
      },
      legacy: { a: { d: '2026-12-01', at: before } },
    },
    'caravanScenes/2026-12/walkers/u1': { scenes: 2, steps: 130, days: 2 },
    'caravanScenes/2026-11/walkers/u1': { scenes: 1, steps: 50, days: 1 },
  });
  const old = { missionCompletedOn: { a: '2026-12-01' }, sceneLog: { 'a@semente': { d: '2026-12-01' } } };
  const res = await C.syncProgress(db, 'u1', old, {}, FV, NOW, { epoch: resetAt });
  assert.deepEqual(res.months, ['2026-11', '2026-12']);
  const rec = db.docs.get('users/u1/server/sceneSteps');
  // O jogo de antes do reset fica só como "jogou no dia" (Desafio e
  // Companheiro de quem joga junto).
  assert.deepEqual(Object.keys(rec.scenes).sort(), [
    'b@semente',
    'reset:2026-12-01:a@semente',
    'reset:2026-12-01:fornalha:2026-12-01',
    'reset:2026-12-01:legacy:a',
  ]);
  assert.equal(rec.scenes['reset:2026-12-01:a@semente'].k, 'scene');
  assert.equal(rec.scenes['reset:2026-12-01:fornalha:2026-12-01'].k, 'fornalha');
  assert.deepEqual(rec.legacy, {});
  assert.equal(db.docs.get('users/u1/server/progressReset').epoch, resetAt);
  const row = db.docs.get('caravanScenes/2026-12/walkers/u1');
  assert.deepEqual([row.scenes, row.steps, row.days], [1, 50, 1]);
  assert.deepEqual(row.sceneDays, ['2026-12-01', '2026-12-02']);
  assert.equal(db.docs.has('caravanScenes/2026-11/walkers/u1'), false);

  // Mesma marca de novo: nada muda (a cena nova fica).
  const again = await C.syncProgress(db, 'u1', {}, {}, FV, NOW, { epoch: resetAt });
  assert.deepEqual(again.months, []);
  assert.equal(Object.keys(db.docs.get('users/u1/server/sceneSteps').scenes).length, 4);

  // Outro aparelho reenvia o log velho: a cena tirada não volta a contar.
  await C.syncProgress(db, 'u1', {}, {
    sceneLog: { 'a@semente': { d: '2026-12-01', c: 5, t: 5, s: 50, v: 2 } },
  }, FV, NOW, { epoch: resetAt });
  assert.equal(db.docs.get('users/u1/server/sceneSteps').scenes['a@semente'], undefined);
  assert.equal(db.docs.get('caravanScenes/2026-12/walkers/u1').scenes, 1);

  // Replay de verdade (terminou depois do corte, mesmo dia) conta.
  await C.syncProgress(db, 'u1', {}, {
    sceneLog: { 'a@semente': { d: '2026-12-01', c: 5, t: 5, s: 50, v: 2, o: NOW - 500 } },
  }, FV, NOW, { epoch: resetAt });
  assert.ok(db.docs.get('users/u1/server/sceneSteps').scenes['a@semente']);
});

test('reset: the played days stay for the partner and the opponent', () => {
  const record = {
    'reset:2026-12-01:a@semente': { d: '2026-12-01', at: 1, k: 'scene', r: 5 },
    'reset:2026-12-03:fornalha:2026-12-03': { d: '2026-12-03', at: 1, k: 'fornalha', r: 5 },
    'reset:2026-12-04:b@semente': { d: '2026-12-04', at: 1, k: 'scene', late: true, r: 5 },
  };
  assert.deepEqual(C.sceneDayList(record, {}, '2026-12'), ['2026-12-01']);
  const t = C.monthTotals(record, {}, '2026-12');
  assert.deepEqual([t.steps, t.days], [0, 0]);
  assert.equal(C.monthScenes(record, {}, '2026-12'), 0);
  const played = require('./month_close').playedAround(record, {}, '2026-12');
  assert.deepEqual([...played.scene].sort(), ['2026-12-01', '2026-12-04']);
  assert.deepEqual([...played.fornalha], ['2026-12-03']);
  // Chave "reset:" mandada pelo aparelho não entra.
  const { record: next } = C.acceptLog({}, { 'reset:2026-12-01:x@semente': { d: '2026-12-01', k: 'scene' } }, {
    nowMs: NOW, index: { steps: {}, multipliers: { semente: 1 } },
  });
  assert.deepEqual(next, {});
});

test('reset: a new mark applies even if smaller; closed month is left alone', async () => {
  C.resetIndexCache();
  const old = Date.parse('2026-11-20T15:00:00Z');
  const db = fakeDb({
    'content_meta/catalog': { version: 7 },
    'content_trails/t': { modules: [{ missions: [{ slug: 'a', xpReward: 50 }] }] },
    'users/u1/server/progressReset': { epoch: NOW + 2 * 86400000 }, // relógio adiantado antes
    'users/u1/server/sceneSteps': {
      scenes: {
        'a@semente': { d: '2026-11-20', s: 50, at: old },
        'b@semente': { d: '2026-12-01', s: 50, at: old },
      },
    },
    'caravanMonths/2026-11': { month: '2026-11' },
    'caravanScenes/2026-11/walkers/u1': { scenes: 1, steps: 50, days: 1 },
  });
  const res = await C.syncProgress(db, 'u1', {}, {}, FV, NOW, { epoch: NOW - 1000 });
  assert.deepEqual(res.months, ['2026-12']);
  assert.equal(db.docs.get('users/u1/server/progressReset').epoch, NOW - 1000);
  // Novembro já fechou: a linha fica como estava.
  assert.equal(db.docs.get('caravanScenes/2026-11/walkers/u1').scenes, 1);
});

test('dropBeforeReset keeps entries from the cut on and lists live months', () => {
  const NOW_MS = Date.parse('2026-12-02T18:00:00Z');
  const { kept, months } = C.dropBeforeReset(
    {
      a: { d: '2026-12-01', at: 10 },
      b: { d: '2026-12-02', at: 30 },
      c: { d: '2026-11-20', at: 5 },
      d: { d: '2026-08-01', at: 5 }, // mês fora do placar
      e: null,
    },
    20,
    NOW_MS,
  );
  assert.deepEqual(Object.keys(kept), ['b']);
  assert.deepEqual(months.sort(), ['2026-11', '2026-12']);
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
  // gn-1: 2 leituras; gn-2: registro recusado não volta pelo
  // missionCompletedOn; gn-4: build antigo (registro sem hora) = 1; gn-3
  // fora do mês.
  assert.equal(C.monthScenes(record, completedOn, '2026-12'), 3);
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

// ---- Regras do dia (de 2027-01-01, decisão 2026-12-18) ----------------------

test('dayCap: only the tamper lock, every day', () => {
  assert.equal(C.dayCap('2026-12-31'), C.DAILY_SCENE_CAP);
  assert.equal(C.dayCap('2027-01-01'), C.DAILY_SCENE_CAP);
  assert.equal(C.dayFactor, undefined);
});

test('January: every new scene of the day pays full, no half and no block', () => {
  const record = {};
  for (let i = 0; i < 8; i++) {
    record[`s${i}@semente`] = { d: '2027-01-05', s: 100, k: 100, at: 1, o: i };
  }
  const t = C.monthTotals(record, {}, '2027-01');
  assert.equal(t.modeScenes.semente, 8);
  assert.equal(t.steps - t.prize, 800);
});

test('season walk day key counts as its own new scene', () => {
  const nowMs = Date.parse('2027-01-05T15:00:00Z');
  const index = { steps: { 'gen-01': 50 }, multipliers: { semente: 1 } };
  const log = {
    'gen-01@semente': { d: '2027-01-05', c: 6, t: 6, s: 100, v: 2, o: 1 },
    'advento-2026:d02@semente': { d: '2027-01-05', c: 6, t: 6, s: 100, v: 2, o: 2 },
  };
  const { record } = C.acceptLog({}, log, { nowMs, index });
  assert.equal(record['advento-2026:d02@semente'].s, 100);
  assert.equal(C.monthScenes(record, {}, '2027-01'), 2);
  const t = C.monthTotals(record, {}, '2027-01');
  assert.equal(t.modeScenes.semente, 2);
  assert.equal(t.steps - t.prize, 200);
});

test('constancy prize: 10 × days in a row with a scene, resets on a miss', () => {
  assert.equal(C.constancyPrize([]), 0);
  assert.equal(
    C.constancyPrize(['2027-01-01', '2027-01-02', '2027-01-03', '2027-01-05']),
    10 + 20 + 30 + 10,
  );
  const month = [];
  for (let d = 1; d <= 31; d++) month.push(`2027-01-${String(d).padStart(2, '0')}`);
  assert.equal(C.constancyPrize(month), 10 * (31 * 32) / 2); // sem teto: 4.960
});

test('constancy prize: one scene makes the day, old goal ignored, month resets', () => {
  const record = {
    // dia 30: meta 2 de um build de dez/2026 e uma cena só → conta igual
    'a@semente': { d: '2027-01-30', s: 100, k: 100, at: 1, g: 2 },
    // dia 31: sem g → conta
    'b@semente': { d: '2027-01-31', s: 100, k: 100, at: 2 },
    // 1º de fevereiro: conta zera no mês novo
    'c@semente': { d: '2027-02-01', s: 100, k: 100, at: 3, g: 1 },
  };
  assert.equal(C.monthTotals(record, {}, '2027-01').prize, 10 + 20);
  assert.equal(C.monthTotals(record, {}, '2027-02').prize, 10);
  // Dezembro/2026: sem prêmio.
  const dec = { 'd@semente': { d: '2026-12-10', s: 100, at: 1, g: 1 } };
  assert.equal(C.monthTotals(dec, {}, '2026-12').prize, 0);
});

test('fornalha alone does not keep the constancy run', () => {
  const record = {
    'a@semente': { d: '2027-01-01', s: 100, k: 100, at: 1 },
    'fornalha:2027-01-02': { d: '2027-01-02', s: 30, at: 2 },
    'b@semente': { d: '2027-01-03', s: 100, k: 100, at: 3 },
  };
  const t = C.monthTotals(record, {}, '2027-01');
  assert.equal(t.prize, 20); // 10 + 10, não 10 + 20
  assert.equal(t.days, 3); // Fornalha ainda conta dia para o Constante
});

test('judgeReview caps by paid answers and the hardest mode', () => {
  const opts = { today: '2027-01-05', nowMs: 1 };
  assert.deepEqual(
    C.judgeReview({ d: '2027-01-05', c: 8, s: 1000 }, opts),
    { d: '2027-01-05', c: 8, s: 160, at: 1 },
  );
  assert.equal(C.judgeReview({ d: '2027-01-05', c: 13, s: 10 }, opts).x, 'shape');
  assert.equal(C.judgeReview({ d: '2020-01-01', c: 1, s: 10 }, opts).x, 'date');
});

test('review: 12 paid answers a day across sessions, to the main-mode podium', () => {
  const record = {
    'a@caminhada': { d: '2027-01-05', s: 150, k: 150, at: 1 },
    'review:2027-01-05:1': { d: '2027-01-05', c: 8, s: 80, at: 2 },
    'review:2027-01-05:2': { d: '2027-01-05', c: 8, s: 80, at: 3 },
    'review:2027-01-06:1': { d: '2027-01-06', c: 2, s: 20, at: 4 },
  };
  const t = C.monthTotals(record, {}, '2027-01');
  assert.equal(t.review, 80 + 40 + 20); // a 2ª sessão só tinha 4 acertos pagos
  assert.equal(t.modeSteps.caminhada, 150 + 140 + t.prize);
  assert.equal(t.days, 1); // revisão não é dia de cena
  assert.equal(C.monthScenes(record, {}, '2027-01'), 1); // nem cena da meta
});

test('acceptLog sends review keys to judgeReview, keeps k and o, drops g', () => {
  const nowMs = Date.parse('2027-01-05T15:00:00Z');
  const index = { steps: { x: 50 }, multipliers: { semente: 1 } };
  const log = {
    'x@semente': { d: '2027-01-05', c: 5, t: 6, s: 120, v: 2, o: 77, g: 5 },
    'review:2027-01-05:1': { d: '2027-01-05', c: 3, s: 30 },
  };
  const { record } = C.acceptLog({}, log, { nowMs, index });
  const scene = record['x@semente'];
  assert.equal(scene.k, C.maxSceneStepsV2('semente', 5, 6));
  assert.equal(scene.o, 77);
  assert.equal(scene.g, undefined); // meta do dia não existe mais
  assert.deepEqual(record['review:2027-01-05:1'], { d: '2027-01-05', c: 3, s: 30, at: nowMs });
});

test('judgeMemory caps a verse at a new pass, plus the firm bonus', () => {
  const opts = { today: '2027-01-05', nowMs: 1 };
  const { perNewPass, firmBonus } = require('./steps_rules.json').memory;
  assert.deepEqual(C.judgeMemory({ d: '2027-01-05', s: 999 }, opts), { d: '2027-01-05', s: perNewPass, at: 1 });
  assert.deepEqual(
    C.judgeMemory({ d: '2027-01-05', s: 999, m: 1 }, opts),
    { d: '2027-01-05', s: perNewPass + firmBonus, at: 1, m: 1 },
  );
  assert.equal(C.judgeMemory({ d: '2027-01-05', s: 10, m: 2 }, opts).x, 'shape');
  assert.equal(C.judgeMemory({ d: '2027-01-05', s: -1 }, opts).x, 'shape');
  assert.equal(C.judgeMemory({ d: '2020-01-01', s: 10 }, opts).x, 'date');
});

test('memory: daily cap across verses, main-mode podium, not a scene nor a day', () => {
  const cap = require('./steps_rules.json').memory.paidPerDay;
  const record = { 'a@profundezas': { d: '2027-01-05', s: 200, k: 200, at: 1 } };
  for (let n = 1; n <= 12; n++) record[`memory:2027-01-05:${n}`] = { d: '2027-01-05', s: 30, at: 1 + n };
  record['memory:2027-01-07:1'] = { d: '2027-01-07', s: 15, at: 50 };
  record['memory:2026-12-30:1'] = { d: '2026-12-30', s: 30, at: 60 }; // antes das regras do dia
  const t = C.monthTotals(record, {}, '2027-01');
  assert.equal(t.memory, Math.min(12 * 30, cap) + 15);
  assert.equal(t.modeSteps.profundezas, 200 + t.prize + t.memory);
  assert.equal(t.days, 1); // Memorizar não é dia de cena
  assert.equal(C.monthScenes(record, {}, '2027-01'), 1);
  assert.equal(C.isSceneKey('memory:2027-01-05:1'), false);
  assert.equal(C.monthTotals(record, {}, '2026-12').memory, 0);
});

test('memory: only the first versesPerDay verses of a day pay', () => {
  const { versesPerDay } = require('./steps_rules.json').memory;
  const record = {};
  for (let n = 1; n <= versesPerDay + 4; n++) {
    record[`memory:2027-01-05:${n}`] = { d: '2027-01-05', s: 5, at: n };
  }
  assert.equal(C.monthTotals(record, {}, '2027-01').memory, versesPerDay * 5);
});

test('acceptLog sends memory keys to judgeMemory', () => {
  const nowMs = Date.parse('2027-01-05T15:00:00Z');
  const { record } = C.acceptLog({}, { 'memory:2027-01-05:1': { d: '2027-01-05', s: 15 } }, {
    nowMs, index: { steps: {}, multipliers: { semente: 1 } },
  });
  assert.deepEqual(record['memory:2027-01-05:1'], { d: '2027-01-05', s: 15, at: nowMs });
});

test('judgeEntry refuses scenes outside the catalog and too many questions', () => {
  const ctx = { today: '2026-12-02', index: INDEX, nowMs: NOW };
  assert.equal(C.judgeEntry('inventada@profundezas', { d: '2026-12-02', c: 5, t: 5, s: 80 }, ctx).x, 'slug');
  assert.equal(C.judgeEntry('amc-01@semente', { d: '2026-12-02', c: 11, t: 11, s: 80 }, ctx).x, 'shape');
  // Dia de Caminhada conhecida passa; dia fora dela, não.
  assert.equal(C.judgeEntry('advento-2026:d02@semente', { d: '2026-12-02', c: 6, t: 6, s: 80 }, ctx).x, undefined);
  assert.equal(C.judgeEntry('advento-2026:d99@semente', { d: '2026-12-02', c: 6, t: 6, s: 80 }, ctx).x, 'slug');
  assert.equal(C.judgeEntry('outra-2026:d02@semente', { d: '2026-12-02', c: 6, t: 6, s: 80 }, ctx).x, 'slug');
});

test('late scene pays steps but makes no day', () => {
  const nowMs = Date.parse('2027-01-10T15:00:00Z');
  const index = { steps: { a: 50, b: 50, c: 50 }, multipliers: { semente: 1 } };
  const log = {
    'a@semente': { d: '2027-01-10', c: 5, t: 5, s: 100, v: 2, o: 1 },
    'b@semente': { d: '2027-01-08', c: 5, t: 5, s: 100, v: 2, o: 2 },
    'c@semente': { d: '2027-01-02', c: 5, t: 5, s: 100, v: 2, o: 3 },
  };
  const { record } = C.acceptLog({}, log, { nowMs, index });
  assert.equal(record['b@semente'].late, undefined);
  assert.equal(record['c@semente'].late, true);
  // missionCompletedOn com o mesmo slug não devolve o dia.
  const completedOn = { c: '2027-01-02', antiga: '2027-01-03' };
  const t = C.monthTotals(record, completedOn, '2027-01');
  assert.equal(t.steps - t.prize, 300);
  assert.equal(t.days, 3); // 10, 08 e o dia da cena antiga sem registro
  assert.equal(t.prize, 10 + 10);
  assert.deepEqual(C.sceneDayList(record, completedOn, '2027-01'), ['2027-01-03', '2027-01-08', '2027-01-10']);
});

test('after the first record, completedOn days without an entry do not count', () => {
  const at = Date.parse('2026-12-10T15:00:00Z');
  const record = {
    // Dia da Caminhada: o registro usa a chave do dia, não o slug real.
    'advento-2026:d05@semente': { d: '2026-12-15', s: 100, at: Date.parse('2026-12-22T15:00:00Z'), late: true },
    'gn-1@semente': { d: '2026-12-10', s: 100, at },
  };
  const completedOn = {
    'gn-1': '2026-12-10',
    'fp-05': '2026-12-15', // slug real do dia da Caminhada (relógio voltado)
    'promessa-04': '2026-12-10', // cena ligada, não jogada
    'gn-old': '2026-12-03', // build antigo, antes do registro
  };
  assert.equal(C.monthScenes(record, completedOn, '2026-12'), 3); // gn-1, d05, gn-old
  const t = C.monthTotals(record, completedOn, '2026-12');
  assert.equal(t.days, 2); // 10 e 03; o 15 é atrasado e não volta pelo slug real
  assert.deepEqual(C.sceneDayList(record, completedOn, '2026-12'), ['2026-12-03', '2026-12-10']);
});

test('isSeasonDaySlug accepts this or last year Advent, up to 28 days', () => {
  const y = new Date(Date.now() - 3 * 3600 * 1000).getUTCFullYear();
  const judge = (slug) => C.judgeEntry(`${slug}@semente`, { d: '2026-12-02', c: 5, t: 5, s: 50 },
    { today: '2026-12-02', index: INDEX, nowMs: NOW }).x;
  assert.equal(C.isSeasonDaySlug(`advento-${y}:d03`), true);
  assert.equal(C.isSeasonDaySlug(`advento-${y - 1}:d03`), true);
  assert.equal(C.isSeasonDaySlug(`advento-${y}:d29`), false);
  assert.equal(C.isSeasonDaySlug('advento-1999:d03'), false);
  assert.equal(C.isSeasonDaySlug('advento-9999:d03'), false);
  assert.equal(judge('advento-9999:d03'), 'slug');
});

test('old builds map: only scenes of the catalog (or Caminhada days) count', () => {
  C.setIndexForTest({ steps: { real: 50 } });
  const days = C.legacyCompleted({}, { real: '2026-12-03', fake1: '2026-12-03', fake2: '2026-12-04' }, '2026-12');
  assert.deepEqual(days, [['real', '2026-12-03']]);
  assert.equal(C.catalogKnows('real'), true);
  assert.equal(C.catalogKnows('fake1'), false);
  C.resetIndexCache();
  // Sem índice carregado: aceita (quem lê carrega antes).
  assert.equal(C.catalogKnows('fake1'), true);
});

test('made-up mode and out-of-window dates do not make new scenes or far months', () => {
  const index = { steps: { 'gn-1': 50 }, multipliers: { semente: 1, caminhada: 1.5, profundezas: 2 } };
  const nowMs = Date.parse('2027-01-10T15:00:00Z');
  const e = { d: '2027-01-10', c: 5, t: 5, s: 100, v: 2 };
  const { record, months } = C.acceptLog({}, {
    'gn-1@semente': e,
    'gn-1@qualquer': e,
    'gn-1@constructor': e,
    'constructor@semente': e,
    'gn-1@caminhada': { ...e, d: '2099-12-31' },
  }, { nowMs, index });
  assert.equal(record['gn-1@semente'].x, undefined);
  assert.equal(record['gn-1@qualquer'].x, 'mode');
  assert.equal(record['gn-1@constructor'].x, 'mode');
  assert.equal(record['constructor@semente'].x, 'slug');
  // Data fora da janela: fica no dia de hoje, a mandada só como nota.
  assert.equal(record['gn-1@caminhada'].x, 'date');
  assert.equal(record['gn-1@caminhada'].d, '2027-01-10');
  assert.equal(record['gn-1@caminhada'].cd, '2099-12-31');
  assert.deepEqual(months, ['2027-01']);
});

test('acceptLegacy: old map entry marked days late does not count', () => {
  C.setIndexForTest({ steps: { a: 50, b: 50, c: 50 } });
  const now = Date.parse('2026-12-31T15:00:00Z');
  // Último dia do mês: o mês todo "jogado" de uma vez no mapa antigo.
  const legacy = C.acceptLegacy({}, {}, { a: '2026-12-03', b: '2026-12-30', c: '2026-12-31', junk: '2026-12-31' }, now);
  assert.equal(legacy.a.late, true);
  assert.equal(legacy.b.late, undefined);
  assert.equal(legacy.junk, undefined);
  const raw = { a: '2026-12-03', b: '2026-12-30', c: '2026-12-31' };
  assert.deepEqual(C.trustedCompletedOn({ legacy }, raw), { b: '2026-12-30', c: '2026-12-31' });
  // Mesmo dia de novo não muda a entrada; app que mudou o dia não conta o velho.
  assert.deepEqual(C.acceptLegacy(legacy, raw, raw, now + 86400000 * 5), legacy);
  assert.deepEqual(C.trustedCompletedOn({ legacy }, { b: '2026-12-29' }), {});
  // Sem registro ainda (antes da semente): o mapa do app.
  assert.deepEqual(C.trustedCompletedOn({}, raw), raw);
});

test('acceptLog keeps only a few rejected entries per save', () => {
  C.setIndexForTest({ steps: { real: 50 } });
  const now = Date.parse('2026-12-20T15:00:00Z');
  const log = {};
  for (let i = 0; i < 500; i++) log[`junk${String(i).padStart(4, '0')}`] = { d: '2026-12-20', c: 1, t: 1, s: 10 };
  log['x'.repeat(300)] = { d: '2026-12-20', c: 1, t: 1, s: 10 };
  log['real@semente'] = { d: '2026-12-20', c: 1, t: 1, s: 10 };
  const { record } = C.acceptLog({}, log, { nowMs: now, index: { steps: { real: 50 }, multipliers: {} } });
  assert.equal(Object.keys(record).length, 51);
  assert.ok(record['real@semente'] && !record['real@semente'].x);
});

test('acceptLog keeps at most a few memory and review keys per day', () => {
  const nowMs = Date.parse('2027-01-05T15:00:00Z');
  const log = {};
  for (let n = 0; n < 100; n++) {
    log[`memory:2027-01-05:${n}`] = { d: '2027-01-05', s: 10 };
    log[`review:2027-01-05:${n}`] = { d: '2027-01-05', c: 1, s: 5 };
  }
  const { record } = C.acceptLog({}, log, { nowMs, index: { steps: {}, multipliers: { semente: 1 } } });
  const keys = Object.keys(record);
  const { versesPerDay } = require('./steps_rules.json').memory;
  assert.equal(keys.filter((k) => k.startsWith('memory:')).length, versesPerDay * 2);
  assert.equal(keys.filter((k) => k.startsWith('review:')).length, 30);
});
