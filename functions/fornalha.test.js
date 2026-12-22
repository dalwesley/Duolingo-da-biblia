'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const F = require('./fornalha');

const q = (id, type, difficulty, extra = {}) => ({
  id,
  type,
  difficulty,
  correctOptionId: 'a',
  correctAnswer: 'a',
  ...extra,
});

test('isRegularSection drops Travessia sections', () => {
  assert.equal(F.isRegularSection('amc-01-por-tres-transgressoes'), true);
  assert.equal(F.isRegularSection('amc-boss-1'), false);
  assert.equal(F.isRegularSection('zacarias-03-desafio-zacarias'), false);
  assert.equal(F.isRegularSection(''), false);
});

test('poolFromQuestions keeps sections with 5+ questions and 3+ types', () => {
  const rows = [];
  for (const t of ['choice', 'true_false', 'order', 'complete', 'connect']) {
    rows.push({ trail: 'amos-cap', section: 'amc-01', difficulty: 'semente', type: t });
  }
  // Só 2 tipos: fora.
  for (let i = 0; i < 6; i++) {
    rows.push({ trail: 'amos-cap', section: 'amc-02', difficulty: 'semente', type: i % 2 ? 'choice' : 'order' });
  }
  // Interpretação não conta.
  for (const t of ['choice', 'true_false', 'order', 'complete', 'connect']) {
    rows.push({ trail: 'amos-cap', section: 'amc-03', difficulty: 'profundezas', type: t });
  }
  assert.deepEqual(F.poolFromQuestions(rows), ['amos-cap|amc-01']);
});

test('orderPool is stable and avoids the same trail twice in a row', () => {
  const keys = ['a|1', 'a|2', 'a|3', 'b|1', 'b|2', 'c|1'];
  const order = F.orderPool(keys);
  assert.deepEqual(F.orderPool([...keys].reverse()), order);
  assert.equal(order.length, keys.length);
  for (let i = 1; i < 4; i++) {
    assert.notEqual(order[i].split('|')[0], order[i - 1].split('|')[0]);
  }
});

test('nextSection skips used keys and restarts at the end', () => {
  assert.deepEqual(F.nextSection(['x', 'y'], ['x']), { key: 'y', reset: false });
  assert.deepEqual(F.nextSection(['x', 'y'], ['x', 'y']), { key: 'x', reset: true });
  assert.deepEqual(F.nextSection([], []), { key: null, reset: true });
});

test('planFor: weekday 3 questions alternating, Sunday 7', () => {
  // 2026-12-07 é segunda.
  assert.equal(F.weekdayOf('2026-12-07'), 0);
  assert.equal(F.weekdayOf('2026-12-13'), 6);
  assert.equal(F.mondayOf('2026-12-10'), '2026-12-07');
  assert.deepEqual(F.planFor('2026-12-07'), [['semente', 2], ['profundezas', 1]]);
  assert.deepEqual(F.planFor('2026-12-08'), [['semente', 1], ['profundezas', 2]]);
  assert.deepEqual(F.planFor('2026-12-13'), [['caminhada', 3], ['profundezas', 4]]);
});

test('pickQuestions follows the plan, mixes types, stable per day', () => {
  const qs = [
    q('1', 'choice', 'caminhada'),
    q('2', 'choice', 'semente'),
    q('2b', 'order', 'semente'),
    q('4', 'true_false', 'semente'),
    q('8', 'choice', 'profundezas'),
    q('9', 'connect', 'profundezas'),
    q('10', 'complete', 'profundezas'),
  ];
  const a = F.pickQuestions(qs, '2026-12-07');
  assert.deepEqual(a.map((x) => x.difficulty), ['semente', 'semente', 'profundezas']);
  assert.equal(new Set(a.map((x) => x.type)).size, 3);
  assert.deepEqual(F.pickQuestions([...qs].reverse(), '2026-12-07').map((x) => x.id), a.map((x) => x.id));
  const b = F.pickQuestions(qs, '2026-12-08');
  assert.deepEqual(b.map((x) => x.difficulty), ['semente', 'profundezas', 'profundezas']);
  // Faltou Interpretação: Observação completa.
  const noInterp = qs.filter((x) => x.difficulty !== 'profundezas');
  assert.equal(F.pickQuestions(noInterp, '2026-12-08').length, 3);
});

test('heatOf: multiplier +1 lit, -1 out (floor 0), Sunday lights with 4 of 6', () => {
  const all = ['111', '111', '111', '111', '111', '111'];
  assert.deepEqual(F.heatOf(all, '1111111'), {
    heat: 7, before: 6, days: [true, true, true, true, true, true, true],
  });
  // Domingo com 3 de 6: não muda; a pergunta de fogo não conta para acender.
  assert.equal(F.heatOf(all, '1110001').heat, 6);
  // 1 de 3 não muda; 0 de 3 apaga um.
  assert.equal(F.heatOf(['110', '101', '011', '100', '000', '111']).heat, 3);
  // Nunca abaixo de 0×.
  assert.equal(F.heatOf(['000', '000', '111']).heat, 1);
  // Dia sem jogar não muda nada.
  assert.equal(F.heatOf(['111', null, '111', '111', '111', '111'], '1111000').heat, 6);
  assert.equal(F.heatOf([null, null, null, null, null, null], '0000001').heat, 0);
  assert.equal(F.dayLit('11110'), true);
  assert.equal(F.dayLit('11100'), false);
});

test('fireSteps and dayStepsOf: weekday 10, Sunday 20 plus 20 x multiplier, half if wrong', () => {
  assert.equal(F.fireSteps(7, true), 140);
  assert.equal(F.fireSteps(5, false), 50);
  assert.equal(F.fireSteps(0, true), 20);
  assert.equal(F.fireSteps(0, false), 10);
  assert.equal(F.dayStepsOf('101', false), 20);
  assert.equal(F.dayStepsOf('1111111', true, 7), 260);
  assert.equal(F.dayStepsOf('1111110', true, 3), 150);
});

test('grade compares option ids and order lists', () => {
  const questions = [
    q('a1', 'choice', 'semente', { correctOptionId: 'b', correctAnswer: 'b' }),
    q('a2', 'true_false', 'semente', { correctOptionId: 'false', correctAnswer: 'Falso' }),
    q('a3', 'order', 'caminhada', { correctOrder: ['c', 'a', 'b'], correctAnswer: 'c,a,b' }),
    q('a4', 'order', 'caminhada', { correctAnswer: 'a,b,c' }),
    q('a5', 'complete', 'caminhada', { correctOptionId: 'a', correctAnswer: 'c' }),
  ];
  const r = F.grade(questions, {
    a1: 'b',
    a2: 'true',
    a3: ['c', 'a', 'b'],
    a4: 'a, b, c',
  });
  assert.equal(r.grid, '10110');
  assert.equal(r.score, 3);
  assert.equal(r.correct.a3, 'c,a,b');
  assert.equal(r.correct.a2, 'false');
  assert.equal(r.correct.a5, 'c');
});

// ---- Firestore falso ----------------------------------------------------------

function fakeDb(seed = {}) {
  const docs = new Map(Object.entries(seed));
  const DEL = { __delete: true };
  const merge = (cur, patch) => {
    const out = { ...(cur || {}) };
    for (const [k, v] of Object.entries(patch)) {
      if (v === DEL) delete out[k];
      else out[k] = v;
    }
    return out;
  };
  // eslint-disable-next-line prefer-const
  let doc;
  const snap = (path) => ({
    exists: docs.has(path),
    id: path.split('/').pop(),
    ref: doc(path),
    data: () => docs.get(path),
    get: (f) => (docs.get(path) || {})[f],
  });
  doc = (path) => ({
    path,
    get: async () => snap(path),
    set: async (data, opts) => docs.set(path, opts?.merge ? merge(docs.get(path), data) : data),
    update: async (patch) => docs.set(path, { ...(docs.get(path) || {}), ...patch }),
  });
  const list = (path, filters = []) => async () => ({
    docs: [...docs.keys()]
      .filter((p) => p.startsWith(`${path}/`) && !p.slice(path.length + 1).includes('/'))
      .filter((p) => filters.every(([f, v]) => docs.get(p)[f] === v))
      .map(snap),
  });
  const collection = (path) => {
    const query = (filters) => ({
      get: list(path, filters),
      where: (f, _op, v) => query([...filters, [f, v]]),
      select: () => query(filters),
    });
    return query([]);
  };
  const inc = (n) => ({ __inc: n });
  const apply = (cur, patch) => {
    const out = { ...(cur || {}) };
    for (const [k, v] of Object.entries(patch)) {
      if (v && v.__inc !== undefined) out[k] = (out[k] || 0) + v.__inc;
      else out[k] = v;
    }
    return out;
  };
  return {
    docs,
    doc,
    collection,
    FieldValue: { serverTimestamp: () => 'ts', increment: inc, delete: () => DEL },
    runTransaction: async (fn) =>
      fn({
        get: (ref) => ref.get(),
        set: (ref, data) => docs.set(ref.path, data),
        update: (ref, patch) => docs.set(ref.path, apply(docs.get(ref.path), patch)),
        delete: (ref) => docs.delete(ref.path),
      }),
  };
}

const NOW = Date.parse('2026-12-02T18:00:00Z');

function seedBank() {
  const seed = {
    'users/u1': { name: 'Ana' },
    'content_mission_studies/amc-01': {
      passageRef: 'Amós 1:3–8',
      passages: [{ ref: 'Amós 1:3–8', text: 'Assim diz o Senhor' }],
    },
  };
  const types = ['choice', 'true_false', 'order', 'complete', 'connect', 'find_in_text'];
  for (const [i, t] of types.entries()) {
    for (const d of ['semente', 'caminhada', 'profundezas']) {
      seed[`content_bank_questions/amc-01-${d}-${i}`] = {
        trail: 'amos-cap', section: 'amc-01', difficulty: d, type: t,
        correctOptionId: 'a', correctAnswer: 'a', prompt: `p${i}`, learningObjective: 'x',
      };
    }
  }
  return seed;
}

test('ensureDays writes today and tomorrow once, then submit grades once', async () => {
  const db = fakeDb(seedBank());
  const created = await F.ensureDays(db, db.FieldValue, NOW);
  assert.deepEqual(created, ['2026-12-02', '2026-12-03']);
  const day = db.docs.get('fornalha/2026-12-02');
  // Quarta: 2 Observação + 1 Interpretação.
  assert.deepEqual(day.questions.map((x) => x.difficulty), ['semente', 'semente', 'profundezas']);
  assert.equal(day.sunday, false);
  assert.equal(day.passageRef, 'Amós 1:3–8');
  assert.equal(day.questions[0].learningObjective, undefined);
  // Id opaco: não abre o doc do banco (público, com o gabarito).
  for (const q of day.questions) {
    assert.match(q.id, /^fq-[0-9a-f]{12}$/);
    assert.equal(db.docs.has(`content_bank_questions/${q.id}`), false);
  }
  const key = db.docs.get('fornalha/2026-12-02/key/answers');
  assert.equal(Object.keys(key.sources).length, 3);
  assert.equal(day.sources, undefined);
  assert.deepEqual(await F.ensureDays(db, db.FieldValue, NOW), []);

  const answers = {};
  day.questions.forEach((x, i) => { answers[x.id] = i === 1 ? 'b' : 'a'; });
  const r = await F.submit({ db, FieldValue: db.FieldValue, nowMs: NOW }, 'u1', { day: '2026-12-02', answers });
  assert.deepEqual([r.already, r.score, r.grid, r.bonus], [false, 2, '101', 0]);
  const player = db.docs.get('fornalha/2026-12-02/players/u1');
  assert.deepEqual([player.score, player.name], [2, 'Ana']);
  assert.equal(db.docs.get('fornalha/2026-12-02').players, 1);
  // 2 acertos = 20 passos no ranking do mês (registro do servidor).
  assert.equal(r.steps, 20);
  assert.equal(player.steps, 20);
  assert.equal(db.docs.get('users/u1/server/sceneSteps').scenes['fornalha:2026-12-02'].s, 20);
  const row = db.docs.get('caravanScenes/2026-12/walkers/u1');
  // Dia de Fornalha conta para o Constante (2026-12-17).
  assert.deepEqual([row.scenes, row.steps, row.days], [0, 20, 1]);

  // Segunda entrega: devolve a primeira, não regrava.
  const all = {};
  day.questions.forEach((x) => { all[x.id] = 'a'; });
  const again = await F.submit({ db, FieldValue: db.FieldValue, nowMs: NOW }, 'u1', { day: '2026-12-02', answers: all });
  assert.deepEqual([again.already, again.score, again.steps], [true, 2, 20]);
  assert.equal(db.docs.get('fornalha/2026-12-02').players, 1);
});

test('submit refuses a closed day', async () => {
  const db = fakeDb(seedBank());
  await assert.rejects(
    F.submit({ db, FieldValue: db.FieldValue, nowMs: NOW }, 'u1', { day: '2026-11-30', answers: {} }),
    (e) => e.reason === 'day_closed',
  );
});

test('Sunday: 6 questions + fire question at 20 x multiplier, 7 hot Sundays give the medal', async () => {
  const sunday = '2026-12-13';
  const seed = seedBank();
  // Semana toda certa (7×), e o domingo anterior também 7× com 6 seguidos.
  for (let i = 0; i < 6; i++) {
    seed[`fornalha/${F.addDays('2026-12-07', i)}/players/u1`] = { grid: '111', score: 3 };
  }
  seed['fornalha/2026-12-06/players/u1'] = { grid: '1111111', heat: 7, hotSundays: 6 };
  const db = fakeDb(seed);
  const now = Date.parse(`${sunday}T18:00:00Z`);
  await F.ensureDays(db, db.FieldValue, now);
  const day = db.docs.get(`fornalha/${sunday}`);
  assert.equal(day.sunday, true);
  assert.deepEqual(
    day.questions.map((x) => x.difficulty),
    ['caminhada', 'caminhada', 'caminhada', 'profundezas', 'profundezas', 'profundezas', 'profundezas'],
  );
  const answers = {};
  day.questions.forEach((x, i) => { answers[x.id] = i === 0 ? 'b' : 'a'; });
  const r = await F.submit({ db, FieldValue: db.FieldValue, nowMs: now }, 'u1', { day: sunday, answers });
  // 5 de 6 comuns (100) acendem o domingo: 7×; fogo certo = 140.
  assert.deepEqual([r.score, r.heat, r.bonus, r.steps, r.days], [6, 7, 140, 240, '1111111']);
  assert.deepEqual([r.hotSundays, r.medal], [7, true]);
  const player = db.docs.get(`fornalha/${sunday}/players/u1`);
  assert.deepEqual([player.heat, player.hotSundays, player.medal], [7, 7, true]);
});

test('Sunday with a missed day and the fire question wrong: half, hot Sundays reset', async () => {
  const sunday = '2026-12-13';
  const seed = seedBank();
  // Faltou segunda; terça a sábado 2 de 3 ou mais.
  for (let i = 1; i < 6; i++) {
    seed[`fornalha/${F.addDays('2026-12-07', i)}/players/u2`] = { grid: '110', score: 2 };
  }
  seed['fornalha/2026-12-06/players/u2'] = { grid: '1111111', heat: 7, hotSundays: 3 };
  seed['users/u2'] = { name: 'Bia' };
  const db = fakeDb(seed);
  const now = Date.parse(`${sunday}T18:00:00Z`);
  await F.ensureDays(db, db.FieldValue, now);
  const day = db.docs.get(`fornalha/${sunday}`);
  const answers = {};
  day.questions.forEach((x, i) => { answers[x.id] = i < 4 ? 'a' : 'b'; });
  const r = await F.submit({ db, FieldValue: db.FieldValue, nowMs: now }, 'u2', { day: sunday, answers });
  // 5 dias acesos; domingo 4 de 6 acende: 6×. Fogo errado = metade (60).
  assert.deepEqual([r.score, r.heat, r.bonus, r.steps, r.days], [4, 6, 60, 140, '0111111']);
  assert.deepEqual([r.hotSundays, r.medal], [0, false]);
});

test('ensureDays stamps opensAt; submit closes yesterday at noon and needs an answer', async () => {
  const db = fakeDb(seedBank());
  await F.ensureDays(db, db.FieldValue, NOW);
  const tomorrow = db.docs.get('fornalha/2026-12-03');
  assert.equal(tomorrow.opensAt.toISOString(), '2026-12-03T03:00:00.000Z');
  const day = db.docs.get('fornalha/2026-12-02');
  const answers = {};
  day.questions.forEach((x) => { answers[x.id] = 'a'; });
  await assert.rejects(
    F.submit({ db, FieldValue: db.FieldValue, nowMs: NOW }, 'u1', { day: '2026-12-02', answers: {} }),
    (e) => e.reason === 'no_answers',
  );
  // 2026-12-03 11:00 Brasília: ontem ainda entra; 13:00 já fechou.
  const at11 = Date.parse('2026-12-03T14:00:00Z');
  const at13 = Date.parse('2026-12-03T16:00:00Z');
  await assert.rejects(
    F.submit({ db, FieldValue: db.FieldValue, nowMs: at13 }, 'u2', { day: '2026-12-02', answers }),
    (e) => e.reason === 'day_closed',
  );
  const ok = await F.submit({ db, FieldValue: db.FieldValue, nowMs: at11 }, 'u2', { day: '2026-12-02', answers });
  assert.notEqual(ok.already, true);
});

test('cornerFix swaps the device score for the graded one, side by side', () => {
  const corner = {
    kind: 'fornalha', fornalhaDay: '2026-12-02',
    challengerId: 'a', opponentId: 'b',
    challengerDoneAt: 'x', challengerCorrect: 99, challengerTotal: 3, challengerDaySteps: 260,
    opponentDoneAt: 'y', opponentCorrect: 2, opponentTotal: 3, opponentDaySteps: 20,
  };
  const results = { a: { score: 1, total: 3, steps: 10 }, b: { score: 2, total: 3, steps: 20 } };
  assert.deepEqual(F.cornerFix(corner, results), {
    challengerCorrect: 1, challengerDaySteps: 10,
  });
  // Sem entrega no servidor ainda (offline): não mexe.
  assert.deepEqual(F.cornerFix(corner, { b: results.b }), {});
  // Lado que não chegou: não mexe.
  assert.deepEqual(F.cornerFix({ ...corner, challengerDoneAt: null }, results), {});
});

// ---- Gabarito fora do doc público + fornalhaCheck ------------------------------

const ctx = (db, nowMs = NOW) => ({ db, FieldValue: db.FieldValue, nowMs });

test('ensureDays writes the key to key/answers; public doc keeps it only while PUBLIC_KEY', async () => {
  const db = fakeDb(seedBank());
  await F.ensureDays(db, db.FieldValue, NOW);
  const day = db.docs.get('fornalha/2026-12-02');
  const key = db.docs.get('fornalha/2026-12-02/key/answers');
  assert.equal(Object.keys(key.questions).length, day.questions.length);
  const first = day.questions[0];
  assert.equal(key.questions[first.id].correctOptionId, 'a');
  assert.equal(day.keyPublic, F.PUBLIC_KEY);
  assert.equal(first.correctOptionId !== undefined, F.PUBLIC_KEY);
  // Sem PUBLIC_KEY: o doc já gravado perde o gabarito, que fica no key.
  const ref = db.doc('fornalha/2026-12-02');
  assert.equal(await F.moveKey(db, db.FieldValue, ref, { questions: day.questions.map((x) => ({ ...x, correctOptionId: 'a' })) }, false), true);
  const stripped = db.docs.get('fornalha/2026-12-02');
  assert.equal(stripped.keyPublic, false);
  for (const qq of stripped.questions) {
    for (const f of F.KEY_FIELDS) assert.equal(qq[f], undefined);
  }
  assert.ok(stripped.questions[0].prompt);
  // Já sem gabarito: nada a fazer.
  assert.equal(await F.moveKey(db, db.FieldValue, ref, stripped, false), false);
});

test('moveKey backfills key/answers for a day written before it', async () => {
  const db = fakeDb({
    'fornalha/2026-12-02': { questions: [q('x1', 'choice', 'semente', { correctOptionId: 'c', correctAnswer: 'c' })] },
  });
  const ref = db.doc('fornalha/2026-12-02');
  await F.moveKey(db, db.FieldValue, ref, db.docs.get('fornalha/2026-12-02'), true);
  assert.equal(db.docs.get('fornalha/2026-12-02/key/answers').questions.x1.correctAnswer, 'c');
  // Com PUBLIC_KEY o doc público segue igual (app 1.1.1).
  assert.equal(db.docs.get('fornalha/2026-12-02').questions[0].correctAnswer, 'c');
});

/** Dia só com o gabarito em key/answers (como fica depois de virar PUBLIC_KEY). */
function seedHiddenDay() {
  const questions = [
    q('h1', 'choice', 'semente', { correctOptionId: 'b', correctAnswer: 'b', feedbackCorrect: 'Isso.' }),
    q('h2', 'true_false', 'semente', { correctOptionId: 'false', correctAnswer: 'Falso' }),
    q('h3', 'order', 'profundezas', { correctOrder: ['c', 'a', 'b'], correctAnswer: 'c,a,b' }),
  ];
  return {
    'users/u1': { name: 'Ana' },
    'fornalha/2026-12-02': { questions: questions.map(F.publicQuestion), players: 0 },
    'fornalha/2026-12-02/key/answers': { questions: F.keyOf(questions) },
  };
}

test('check grades with the hidden key and the first answer wins', async () => {
  const db = fakeDb(seedHiddenDay());
  const r1 = await F.check(ctx(db), 'u1', { day: '2026-12-02', questionId: 'h1', answer: 'a' });
  assert.deepEqual([r1.correct, r1.expected, r1.answer, r1.first], [false, 'b', 'a', true]);
  assert.equal(r1.key.feedbackCorrect, 'Isso.');
  // Viu a resposta e manda a certa (outro aparelho): vale a primeira.
  const r2 = await F.check(ctx(db), 'u1', { day: '2026-12-02', questionId: 'h1', answer: 'b' });
  assert.deepEqual([r2.correct, r2.answer, r2.first], [false, 'a', false]);
  assert.deepEqual(db.docs.get('fornalha/2026-12-02/attempts/u1').answers, { h1: 'a' });
  // Ordem chega como lista; V/F como true/false.
  const r3 = await F.check(ctx(db), 'u1', { day: '2026-12-02', questionId: 'h3', answer: ['c', 'a', 'b'] });
  assert.deepEqual([r3.correct, r3.expected], [true, 'c,a,b']);
  const r4 = await F.check(ctx(db), 'u1', { day: '2026-12-02', questionId: 'h2', answer: 'false' });
  assert.equal(r4.correct, true);
});

test('check refuses a closed day, a foreign question and an empty answer', async () => {
  const db = fakeDb(seedHiddenDay());
  await assert.rejects(
    F.check(ctx(db), 'u1', { day: '2026-11-30', questionId: 'h1', answer: 'b' }),
    (e) => e.reason === 'day_closed',
  );
  // Amanhã ainda não abriu.
  await assert.rejects(
    F.check(ctx(db), 'u1', { day: '2026-12-03', questionId: 'h1', answer: 'b' }),
    (e) => e.reason === 'day_closed',
  );
  await assert.rejects(
    F.check(ctx(db), 'u1', { day: '2026-12-02', questionId: 'outra', answer: 'b' }),
    (e) => e.reason === 'no_question',
  );
  await assert.rejects(
    F.check(ctx(db), 'u1', { day: '2026-12-02', questionId: 'h1', answer: '' }),
    (e) => e.reason === 'no_answers',
  );
  await assert.rejects(
    F.check(ctx(db), 'u1', { day: '2026-12-02', questionId: 'h1', answer: 'x'.repeat(500) }),
    (e) => e.reason === 'bad_answer',
  );
  // Ontem até meio-dia de Brasília ainda confere (mesma regra da entrega).
  const at11 = Date.parse('2026-12-03T14:00:00Z');
  const ok = await F.check(ctx(db, at11), 'u1', { day: '2026-12-02', questionId: 'h1', answer: 'b' });
  assert.equal(ok.correct, true);
  assert.equal(db.docs.has('fornalha/2026-12-02/attempts/u1'), true);
});

test('submit grades with the hidden key and checked answers override the sent ones', async () => {
  const db = fakeDb(seedHiddenDay());
  await F.check(ctx(db), 'u1', { day: '2026-12-02', questionId: 'h1', answer: 'a' });
  // Manda h1 certa (depois de ver a resposta): a conferida (errada) vale.
  const r = await F.submit(ctx(db), 'u1', {
    day: '2026-12-02',
    answers: { h1: 'b', h2: 'false', h3: 'c,a,b' },
  });
  assert.deepEqual([r.score, r.grid, r.steps], [2, '011', 20]);
  // O gabarito do dia não volta na entrega.
  assert.equal(r.correct, undefined);
  // Depois da entrega, check só confere: não grava.
  const after = await F.check(ctx(db), 'u1', { day: '2026-12-02', questionId: 'h2', answer: 'true' });
  assert.deepEqual([after.correct, after.already, after.first], [false, true, false]);
  assert.deepEqual(db.docs.get('fornalha/2026-12-02/attempts/u1').answers, { h1: 'a' });
});

test('submit with nothing sent still counts the checked answers', async () => {
  const db = fakeDb(seedHiddenDay());
  await F.check(ctx(db), 'u1', { day: '2026-12-02', questionId: 'h1', answer: 'b' });
  const r = await F.submit(ctx(db), 'u1', { day: '2026-12-02', answers: {} });
  assert.deepEqual([r.score, r.grid], [1, '100']);
});

test('submit needs an answer to a question of the day, not any key', async () => {
  const db = fakeDb(seedHiddenDay());
  await assert.rejects(
    F.submit(ctx(db), 'u1', { day: '2026-12-02', answers: { junk: 'a', other: ['x'] } }),
    (e) => e.reason === 'no_answers',
  );
  await assert.rejects(
    F.submit(ctx(db), 'u1', { day: '2026-12-02', answers: { h1: '', h2: [] } }),
    (e) => e.reason === 'no_answers',
  );
  assert.equal(db.docs.has('fornalha/2026-12-02/players/u1'), false);
  const r = await F.submit(ctx(db), 'u1', { day: '2026-12-02', answers: { junk: 'a', h2: 'false' } });
  assert.equal(r.grid, '010');
});

// ---- Desafio Fornalha: lado sem entrega, preencher, verifiedAt ----------------

const fCorner = (extra = {}) => ({
  kind: 'fornalha', fornalhaDay: '2026-12-02', status: 'active',
  challengerId: 'a', opponentId: 'b', participantIds: ['a', 'b'],
  ...extra,
});

test('dayClosed: yesterday closes at noon Brasília, today never', () => {
  assert.equal(F.dayClosed('2026-12-02', NOW), false);
  assert.equal(F.dayClosed('2026-12-02', Date.parse('2026-12-03T14:00:00Z')), false);
  assert.equal(F.dayClosed('2026-12-02', Date.parse('2026-12-03T15:00:00Z')), true);
  assert.equal(F.dayClosed('2026-12-01', NOW), true);
  assert.equal(F.dayClosed('2026-12-03', NOW), false);
});

test('cornerFix: closed day resets a side with no server result; fill an empty accepted side', () => {
  const forged = fCorner({
    challengerDoneAt: 'x', challengerCorrect: 3, challengerTotal: 3, challengerDaySteps: 30,
    opponentDoneAt: 'y', opponentCorrect: 1, opponentTotal: 3, opponentDaySteps: 10,
  });
  const results = { b: { score: 1, total: 3, steps: 10 } };
  // Dia aberto: ainda pode chegar (entrega pendente), não mexe.
  assert.deepEqual(F.cornerFix(forged, results), {});
  assert.equal(F.cornerFinal(forged, results), false);
  // Fechado: o lado forjado volta a "não jogou".
  assert.deepEqual(F.cornerFix(forged, results, { closed: true }), {
    challengerDoneAt: null, challengerCorrect: null, challengerTotal: null, challengerDaySteps: null,
  });
  // Lado vazio com entrega no servidor: preenche e fecha (o outro já chegou).
  const empty = fCorner({ opponentDoneAt: 'y', opponentCorrect: 1, opponentTotal: 3, opponentDaySteps: 10 });
  const both = { a: { score: 2, total: 3, steps: 20, at: '2026-12-02T13:00:00.000Z' }, ...results };
  assert.deepEqual(F.cornerFix(empty, both), {
    challengerDoneAt: '2026-12-02T13:00:00.000Z',
    challengerCorrect: 2, challengerTotal: 3, challengerDaySteps: 20,
    status: 'settled',
  });
  // Convite ainda pendente ou lado que saiu: não preenche.
  assert.deepEqual(F.cornerFix({ ...empty, status: 'pending' }, both), {});
  assert.deepEqual(F.cornerFix({ ...empty, withdrawnBy: 'a' }, both), {});
});

test('verifyCorner: matching sides get verifiedAt; forged side reset after the close', async () => {
  const db = fakeDb({
    'fornalha/2026-12-02/players/a': { score: 1, total: 3, steps: 10, at: '2026-12-02T12:00:00.000Z' },
    'fornalha/2026-12-02/players/b': { score: 2, total: 3, steps: 20, at: '2026-12-02T13:00:00.000Z' },
    'corners/c1': fCorner({
      challengerDoneAt: 'x', challengerCorrect: 3, challengerTotal: 3, challengerDaySteps: 30,
      opponentDoneAt: 'y', opponentCorrect: 2, opponentTotal: 3, opponentDaySteps: 20,
    }),
    // Só "a" jogou de verdade; "b" escreveu o lado à mão.
    'corners/c2': fCorner({
      challengerDoneAt: 'x', challengerCorrect: 1, challengerTotal: 3, challengerDaySteps: 10,
      opponentDoneAt: 'y', opponentCorrect: 3, opponentTotal: 3, opponentDaySteps: 30,
      opponentId: 'z', participantIds: ['a', 'z'],
    }),
  });
  const opts = { FieldValue: db.FieldValue, nowMs: NOW };
  await F.verifyCorner(db, db.doc('corners/c1'), db.docs.get('corners/c1'), opts);
  const c1 = db.docs.get('corners/c1');
  assert.deepEqual([c1.challengerCorrect, c1.challengerDaySteps, c1.verifiedAt], [1, 10, 'ts']);
  // c2 com o dia aberto: z ainda pode entregar, nada de verifiedAt.
  await F.verifyCorner(db, db.doc('corners/c2'), db.docs.get('corners/c2'), opts);
  assert.equal(db.docs.get('corners/c2').verifiedAt, undefined);
  assert.equal(db.docs.get('corners/c2').opponentCorrect, 3);
  // Varredura depois do meio-dia seguinte: z volta a "não jogou" e fecha.
  const after = Date.parse('2026-12-03T16:00:00Z');
  const swept = await F.sweepClosedCorners(db, db.FieldValue, after);
  assert.deepEqual(swept, ['c2']);
  const c2 = db.docs.get('corners/c2');
  assert.equal('opponentDoneAt' in c2, false);
  assert.equal('opponentCorrect' in c2, false);
  assert.equal(c2.challengerCorrect, 1);
  assert.equal(c2.verifiedAt, 'ts');
  // De novo: já conferido, não mexe.
  assert.deepEqual(await F.sweepClosedCorners(db, db.FieldValue, after), []);
});

test('verifyCornersOf after an offline submit fills the empty side (no walkover)', async () => {
  const db = fakeDb({
    ...seedHiddenDay(),
    'fornalha/2026-12-02/players/u2': { score: 1, total: 3, steps: 10, at: '2026-12-02T12:00:00.000Z' },
    'corners/c3': fCorner({
      challengerId: 'u1', opponentId: 'u2', participantIds: ['u1', 'u2'],
      opponentDoneAt: 'y', opponentCorrect: 1, opponentTotal: 3, opponentDaySteps: 10,
    }),
  });
  // Fake: array-contains vira igualdade; filtra pelo campo dia aqui.
  db.collection = ((orig) => (path) => (path === 'corners'
    ? { where: () => ({ get: async () => ({ docs: [await db.doc('corners/c3').get()] }) }) }
    : orig(path)))(db.collection);
  const at11 = Date.parse('2026-12-03T14:00:00Z');
  await F.submit(ctx(db, at11), 'u1', { day: '2026-12-02', answers: { h1: 'b', h2: 'false', h3: 'x' } });
  await F.verifyCornersOf(db, 'u1', '2026-12-02', { FieldValue: db.FieldValue, nowMs: at11 });
  const c3 = db.docs.get('corners/c3');
  assert.equal(typeof c3.challengerDoneAt, 'string');
  assert.deepEqual([c3.challengerCorrect, c3.challengerTotal, c3.challengerDaySteps], [2, 3, 20]);
  assert.deepEqual([c3.status, c3.verifiedAt], ['settled', 'ts']);
});

test('check after the day is submitted does not reveal unanswered questions', async () => {
  const db = fakeDb({
    ...seedHiddenDay(),
    'fornalha/2026-12-02/attempts/u1': { answers: { h1: 'a' } },
    'fornalha/2026-12-02/players/u1': { score: 0, grid: '0', total: 3 },
  });
  const answered = await F.check(ctx(db), 'u1', { day: '2026-12-02', questionId: 'h1', answer: 'b' });
  assert.deepEqual([answered.correct, answered.expected, answered.already], [false, 'b', true]);
  const skipped = await F.check(ctx(db), 'u1', { day: '2026-12-02', questionId: 'h2', answer: 'true' });
  assert.deepEqual([skipped.expected, skipped.key], ['', {}]);
  assert.deepEqual(db.docs.get('fornalha/2026-12-02/attempts/u1').answers, { h1: 'a' });
});

test('moveKey takes a question swapped by hand into key/answers before stripping', async () => {
  const db = fakeDb({
    'fornalha/2026-12-02': {
      questions: [
        q('x1', 'choice', 'semente', { correctOptionId: 'c', correctAnswer: 'c' }),
        q('new', 'choice', 'semente', { correctOptionId: 'b', correctAnswer: 'b' }),
      ],
    },
    'fornalha/2026-12-02/key/answers': { questions: { x1: { correctOptionId: 'c', correctAnswer: 'c' }, old: { correctOptionId: 'a' } } },
  });
  const ref = db.doc('fornalha/2026-12-02');
  await F.moveKey(db, db.FieldValue, ref, db.docs.get('fornalha/2026-12-02'), false);
  const key = db.docs.get('fornalha/2026-12-02/key/answers').questions;
  assert.equal(key.new.correctAnswer, 'b');
  assert.equal(key.x1.correctAnswer, 'c');
  assert.equal(db.docs.get('fornalha/2026-12-02').keyPublic, false);
});
