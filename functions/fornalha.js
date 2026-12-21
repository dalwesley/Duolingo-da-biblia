'use strict';

/**
 * Fornalha (Dn 3): todo dia, o mesmo trecho e as mesmas perguntas para todo
 * mundo, tiradas do banco V3. Uma tentativa por pergunta, sem lâmpadas.
 *
 * Semana (segunda a domingo, Brasília). O multiplicador da semana começa em
 * 0× na segunda e vai até 7×:
 * - Segunda a sábado: 3 perguntas, Observação e Interpretação (2+1 e 1+2
 *   alternando), 10 passos por acerto. 2 ou 3 acertos acendem o dia (+1×);
 *   1 acerto não muda nada; 0 apaga (−1×, nunca abaixo de 0×).
 * - Domingo vale dobro: 6 perguntas a 20 passos (4 ou mais acendem, +1×;
 *   0 apaga, −1×) e a 7ª é a pergunta de fogo, que vale 20 × multiplicador
 *   (mínimo 20). Errou a de fogo: ganha metade.
 * - 7 domingos seguidos chegando com 7×: medalha "Sem cheiro de fumaça"
 *   (Dn 3:27).
 *
 * - `fornalhaTick` (agendada) grava `fornalha/{YYYY-MM-DD}` de hoje e de
 *   amanhã, se ainda não existirem: o trecho da cena e as perguntas do dia (3; 7 no domingo)
 *   (com a resposta: o app mostra o acerto na hora). Doc já gravado não é
 *   sobrescrito, então dá para trocar um dia à mão antes dele chegar.
 * - `fornalhaSubmit` (chamada pelo app) corrige com a cópia do doc do dia e
 *   grava `fornalha/{dia}/players/{uid}`, uma vez só por pessoa e dia.
 *
 * O dia é o de Brasília. Fila dos trechos em `content_meta/fornalha_pool`
 * (ordem embaralhada fixa, sem repetir trilha em dias seguidos) e os já
 * usados em `content_meta/fornalha_state`.
 */

/** Perguntas de segunda a sábado e do domingo. */
const WEEKDAY_QUESTIONS = 3;
const SUNDAY_QUESTIONS = 7;

/** Multiplicador máximo da semana e passos da pergunta de fogo por 1×. */
const MAX_HEAT = 7;
const STEPS_RULES = require('./steps_rules.json');
const HEAT_BONUS = STEPS_RULES.fornalha.fireStepsPerX;

/** Domingo: 6 perguntas comuns (4 acendem) e a de fogo por último. */
const SUNDAY_PLAIN = 6;
const SUNDAY_MIN = 4;

/** Domingos seguidos com 7× para a medalha. */
const MEDAL_SUNDAYS = 7;

/** Passos por acerto (domingo vale dobro): total e Caravana (igual ao app). */
const STEPS_PER_CORRECT = STEPS_RULES.fornalha.stepsPerCorrect;
const SUNDAY_STEPS_PER_CORRECT = STEPS_RULES.fornalha.sundayStepsPerCorrect;

const caravan = require('./caravan');

/** Modos que definem a fila de trechos (todo trecho regular tem os três). */
const MODES = ['semente', 'caminhada'];

/** Pool refeito no máximo a cada 7 dias (lê o banco inteiro). */
const POOL_MAX_AGE_MS = 7 * 24 * 3600 * 1000;

/** Campos da pergunta que vão para o app (o resto é do pipeline). */
const QUESTION_FIELDS = [
  'id', 'type', 'difficulty', 'prompt', 'question', 'options', 'template',
  'correctOptionId', 'correctOrder', 'correctAnswer', 'feedbackCorrect',
  'feedbackWrong', 'hint', 'evidenceSpan', 'verseRef', 'passageText',
  'passageA', 'passageB', 'cue',
];

class FornalhaError extends Error {
  constructor(code, message, reason) {
    super(message);
    this.code = code;
    this.reason = reason;
  }
}

/** "YYYY-MM-DD" em Brasília (UTC−3, sem horário de verão desde 2019). */
function brDay(ms) {
  return new Date(ms - 3 * 3600 * 1000).toISOString().slice(0, 10);
}

function addDays(day, delta) {
  const t = Date.parse(`${day}T12:00:00Z`) + delta * 86400 * 1000;
  return new Date(t).toISOString().slice(0, 10);
}

/** 0 = segunda … 6 = domingo. */
function weekdayOf(day) {
  return (new Date(`${day}T12:00:00Z`).getUTCDay() + 6) % 7;
}

/** Segunda-feira da semana de [day]. */
function mondayOf(day) {
  return addDays(day, -weekdayOf(day));
}

/**
 * Quais perguntas o dia leva: [[modo, quantas], …], o modo mais leve antes.
 * Segunda, quarta e sexta 2 Observação + 1 Interpretação; terça, quinta e
 * sábado 1 + 2; domingo 3 Compreensão + 4 Interpretação.
 */
function planFor(day) {
  const w = weekdayOf(day);
  if (w === 6) return [['caminhada', 3], ['profundezas', 4]];
  return w % 2 === 0
    ? [['semente', 2], ['profundezas', 1]]
    : [['semente', 1], ['profundezas', 2]];
}

/** O dia acendeu? 2 de 3 (dois terços: no domingo, 4 das 6 comuns). */
function dayLit(grid) {
  if (typeof grid !== 'string' || !grid.length) return false;
  const right = [...grid].filter((c) => c === '1').length;
  return right * 3 >= grid.length * 2;
}

/** O dia apagou? Jogou e não acertou nenhuma. */
function dayOut(grid) {
  return typeof grid === 'string' && grid.length > 0 && !grid.includes('1');
}

/** Efeito do dia no multiplicador: +1 acendeu, −1 apagou, 0 resto. */
function dayDelta(grid) {
  if (dayLit(grid)) return 1;
  if (dayOut(grid)) return -1;
  return 0;
}

/** Domingo: só as perguntas comuns contam para acender (a de fogo não). */
function sundayPlainGrid(grid) {
  return typeof grid === 'string' ? grid.slice(0, SUNDAY_PLAIN) : grid;
}

/**
 * Multiplicador da semana. [grids] = resultado de segunda a sábado ("101",
 * ou null se não jogou); [sundayGrid] = grade do domingo (ou null). Começa
 * em 0×, dia a dia: acendeu +1, apagou −1 (nunca abaixo de 0), até 7×.
 * [before] = o que a pessoa leva para o domingo; [heat] = depois dele.
 */
function heatOf(grids, sundayGrid = null) {
  let heat = 0;
  for (const g of grids) heat = Math.min(MAX_HEAT, Math.max(0, heat + dayDelta(g)));
  const before = heat;
  const plain = sundayPlainGrid(sundayGrid);
  heat = Math.min(MAX_HEAT, Math.max(0, heat + dayDelta(plain)));
  return { heat, before, days: [...grids.map(dayLit), dayLit(plain)] };
}

/** Passos da pergunta de fogo: 20 × multiplicador (mín. 20); errou, metade. */
function fireSteps(heat, right) {
  const full = HEAT_BONUS * Math.max(1, heat);
  return right ? full : Math.floor(full / 2);
}

/**
 * Passos do dia. Segunda a sábado: 10 por acerto. Domingo: 20 por acerto
 * nas 6 comuns + a pergunta de fogo (a última da grade).
 */
function dayStepsOf(grid, sunday, heat = 0) {
  const g = typeof grid === 'string' ? grid : '';
  if (!sunday) return [...g].filter((c) => c === '1').length * STEPS_PER_CORRECT;
  const plain = [...g.slice(0, SUNDAY_PLAIN)].filter((c) => c === '1').length;
  const fire = g.length > SUNDAY_PLAIN ? fireSteps(heat, g[SUNDAY_PLAIN] === '1') : 0;
  return plain * SUNDAY_STEPS_PER_CORRECT + fire;
}

/** Hash estável (FNV-1a 32 bits) para embaralhar sem aleatório. */
function hash(text) {
  let h = 0x811c9dc5;
  for (let i = 0; i < text.length; i++) {
    h ^= text.charCodeAt(i);
    h = Math.imul(h, 0x01000193) >>> 0;
  }
  return h;
}

/** Travessia (boss/desafio) fica fora: é revisão, não trecho. */
function isRegularSection(section) {
  return (
    typeof section === 'string' &&
    section.length > 0 &&
    !/(^|-)boss(-|$)/.test(section) &&
    !/(^|-)desafio(-|$)/.test(section)
  );
}

/**
 * Trechos que servem: >= 5 perguntas de Observação/Compreensão e >= 3 tipos.
 * [rows] = { trail, section, difficulty, type } de cada pergunta do banco.
 */
function poolFromQuestions(rows) {
  const by = new Map();
  for (const r of rows) {
    if (!r || !MODES.includes(r.difficulty) || !isRegularSection(r.section)) continue;
    if (typeof r.trail !== 'string' || !r.trail) continue;
    const key = `${r.trail}|${r.section}`;
    const cur = by.get(key) || { n: 0, types: new Set() };
    cur.n += 1;
    cur.types.add(r.type);
    by.set(key, cur);
  }
  const keys = [];
  for (const [key, v] of by) {
    if (v.n >= 5 && v.types.size >= 3) keys.push(key);
  }
  return keys;
}

/**
 * Ordem fixa da fila: embaralha por hash e evita a mesma trilha em dias
 * seguidos (quando dá).
 */
function orderPool(keys) {
  const rest = [...keys].sort((a, b) => hash(a) - hash(b) || (a < b ? -1 : 1));
  const out = [];
  while (rest.length) {
    const lastTrail = out.length ? out[out.length - 1].split('|')[0] : null;
    let i = rest.findIndex((k) => k.split('|')[0] !== lastTrail);
    if (i < 0) i = 0;
    out.push(rest.splice(i, 1)[0]);
  }
  return out;
}

/** Próximo trecho da fila que ainda não foi usado (fila acabou: recomeça). */
function nextSection(order, used) {
  const seen = new Set(used || []);
  const key = order.find((k) => !seen.has(k));
  return key ? { key, reset: false } : { key: order[0] || null, reset: true };
}

/**
 * As perguntas do dia segundo [plan] ([[modo, quantas], …]): sem repetir
 * tipo enquanto der; faltou num modo, completa com os outros do plano.
 * Escolha estável por [day]; o modo mais leve antes.
 */
function pickQuestions(questions, day, plan = planFor(day)) {
  const byHash = (a, b) => hash(`${day}:${a.id}`) - hash(`${day}:${b.id}`);
  const of = (mode) =>
    questions.filter((q) => q && q.id && q.difficulty === mode).sort(byHash);
  const total = plan.reduce((n, [, k]) => n + k, 0);
  const picked = [];
  const types = new Set();
  const take = (list, upTo, distinct) => {
    let added = 0;
    for (const q of list) {
      if (added >= upTo || picked.length >= total) return;
      if (picked.includes(q) || (distinct && types.has(q.type))) continue;
      types.add(q.type);
      picked.push(q);
      added += 1;
    }
  };
  const lists = plan.map(([mode]) => of(mode));
  const countOf = (mode) => picked.filter((q) => q.difficulty === mode).length;
  plan.forEach(([mode, k], i) => take(lists[i], k - countOf(mode), true));
  plan.forEach(([mode, k], i) => take(lists[i], k - countOf(mode), false));
  // Um modo sem perguntas bastantes: os outros do plano completam.
  for (const list of lists) take(list, total - picked.length, false);
  const rank = (q) => plan.findIndex(([mode]) => mode === q.difficulty);
  return picked.sort((a, b) => rank(a) - rank(b));
}

/** Só os campos que o app usa. */
function slimQuestion(q) {
  const out = {};
  for (const f of QUESTION_FIELDS) if (q[f] !== undefined) out[f] = q[f];
  return out;
}

const VF = { true: 'true', verdadeiro: 'true', v: 'true', false: 'false', falso: 'false', f: 'false' };

/**
 * Resposta certa no formato que o app manda — mesma regra do app
 * (`SessionComposer.fromBankQuestion` + `Exercise.checkAnswer`):
 * `correctAnswer` antes de `correctOptionId`; V/F vira true/false; ordem
 * vira "a,b,c".
 */
function expectedAnswer(q) {
  if (q.type === 'order') {
    const order = Array.isArray(q.correctOrder) && q.correctOrder.length
      ? q.correctOrder
      : String(q.correctAnswer || '').split(',');
    return order.map((s) => String(s).trim()).join(',');
  }
  const raw = String(q.correctAnswer || '').trim() || String(q.correctOptionId || '').trim();
  if (q.type === 'true_false') {
    return VF[raw.toLowerCase()] || VF[String(q.correctOptionId || '').toLowerCase()] || raw;
  }
  return raw;
}

/** Resposta do app → texto comparável (ordem: lista ou "a,b,c"). */
function normalizeAnswer(value) {
  if (Array.isArray(value)) return value.map((s) => String(s).trim()).join(',');
  if (typeof value !== 'string') return '';
  return value.split(',').map((s) => s.trim()).join(',');
}

/** Corrige: grade "10110" (1 = acerto) na ordem das perguntas do dia. */
function grade(questions, answers) {
  const given = answers && typeof answers === 'object' ? answers : {};
  let score = 0;
  let grid = '';
  const correct = {};
  for (const q of questions) {
    const want = expectedAnswer(q);
    const ok = want !== '' && normalizeAnswer(given[q.id]) === want;
    if (ok) score += 1;
    grid += ok ? '1' : '0';
    correct[q.id] = want;
  }
  return { score, grid, correct };
}

// ---- Firestore ---------------------------------------------------------------

/** Fila dos trechos (refeita quando falta ou passou de 7 dias). */
async function loadPool(db, nowMs, logger) {
  const ref = db.doc('content_meta/fornalha_pool');
  const snap = await ref.get();
  const data = snap.exists ? snap.data() : null;
  const builtMs = data?.builtAtMs || 0;
  if (data && Array.isArray(data.order) && data.order.length && nowMs - builtMs < POOL_MAX_AGE_MS) {
    return data.order;
  }
  const bank = await db
    .collection('content_bank_questions')
    .select('trail', 'section', 'difficulty', 'type')
    .get();
  const order = orderPool(poolFromQuestions(bank.docs.map((d) => d.data())));
  await ref.set({ order, size: order.length, builtAtMs: nowMs });
  logger?.info?.('fornalha: fila refeita', { size: order.length });
  return order;
}

/** Monta o doc de [day] a partir de um trecho [key] ("trilha|cena"). */
async function buildDay(db, day, key) {
  const plan = planFor(day);
  const need = plan.reduce((n, [, k]) => n + k, 0);
  const [trail, section] = key.split('|');
  const [qs, study] = await Promise.all([
    db.collection('content_bank_questions')
      .where('trail', '==', trail)
      .where('section', '==', section)
      .get(),
    db.doc(`content_mission_studies/${section}`).get(),
  ]);
  const questions = pickQuestions(
    qs.docs.map((d) => ({ id: d.id, ...d.data() })),
    day,
    plan,
  ).map((q) => slimQuestion({ ...q }));
  if (questions.length < need) return null;
  const s = study.exists ? study.data() : {};
  const passages = Array.isArray(s.passages) && s.passages.length
    ? s.passages
      .filter((p) => p && typeof p.ref === 'string')
      .map((p) => ({ ref: p.ref, text: typeof p.text === 'string' ? p.text : '' }))
    : s.passageRef
      ? [{ ref: s.passageRef, text: s.passageText || '' }]
      : [];
  return {
    day,
    trail,
    section,
    passageRef: s.passageRef || passages[0]?.ref || '',
    passages,
    questions,
    sunday: weekdayOf(day) === 6,
  };
}

/** Meia-noite de Brasília do [day]: a partir daí o app lê o doc. */
function opensAtOf(day) {
  return new Date(`${day}T03:00:00Z`);
}

/**
 * Até que hora (Brasília) de hoje ainda entra a entrega de ontem: jogo
 * terminado perto da meia-noite ou sem internet de madrugada. Depois disso,
 * ontem fechou (antes dava para jogar o dia perdido inteiro no dia seguinte).
 */
const YESTERDAY_UNTIL_HOUR = 12;

/**
 * Garante os docs de hoje e de amanhã. Pula trecho que não monta (poucas
 * perguntas) e marca como usado.
 */
async function ensureDays(db, FieldValue, nowMs, logger) {
  const today = brDay(nowMs);
  const created = [];
  for (const day of [today, addDays(today, 1)]) {
    const ref = db.doc(`fornalha/${day}`);
    const existing = await ref.get();
    if (existing.exists) {
      // Doc de antes da trava: ganha a hora de abrir (as regras escondem o
      // dia de amanhã, que já traz o gabarito, até a meia-noite de Brasília).
      if (!existing.data()?.opensAt) await ref.set({ opensAt: opensAtOf(day) }, { merge: true });
      continue;
    }
    const order = await loadPool(db, nowMs, logger);
    const stateRef = db.doc('content_meta/fornalha_state');
    const state = (await stateRef.get()).data() || {};
    let used = Array.isArray(state.used) ? state.used : [];
    let doc = null;
    for (let tries = 0; tries < 10 && !doc; tries++) {
      const { key, reset } = nextSection(order, used);
      if (!key) break;
      if (reset) used = [];
      used = [...used, key];
      doc = await buildDay(db, day, key);
    }
    if (!doc) {
      logger?.error?.('fornalha: nenhum trecho montou', { day });
      continue;
    }
    await ref.set({
      ...doc,
      players: 0,
      opensAt: opensAtOf(day),
      createdAt: FieldValue.serverTimestamp(),
    });
    await stateRef.set({ used, updatedAt: FieldValue.serverTimestamp() });
    created.push(day);
    const left = order.length - used.length;
    if (left < 30) logger?.warn?.('fornalha: fila acabando', { left });
  }
  return created;
}

/** Nome e foto públicos (placar entre conhecidos). */
async function publicProfile(db, uid) {
  const snap = await db.doc(`users/${uid}`).get();
  const d = snap.exists ? snap.data() : {};
  return {
    name: String(d.name || d.displayName || '').trim().slice(0, 40),
    photoUrl: typeof d.photoUrl === 'string' ? d.photoUrl : null,
  };
}

/**
 * Entrega do app: { day, answers: { questionId: resposta } }. Aceita o dia de
 * hoje e o de ontem (fuso / jogo terminado perto da meia-noite). Segunda
 * entrega do mesmo dia devolve a primeira, sem regravar.
 */
async function submit({ db, FieldValue, nowMs = Date.now() }, uid, data) {
  const day = typeof data?.day === 'string' ? data.day : '';
  const today = brDay(nowMs);
  const brHour = new Date(nowMs - 3 * 3600 * 1000).getUTCHours();
  const yesterdayOpen = day === addDays(today, -1) && brHour < YESTERDAY_UNTIL_HOUR;
  if (day !== today && !yesterdayOpen) {
    throw new FornalhaError('failed-precondition', 'Esta Fornalha já fechou.', 'day_closed');
  }
  const answers = data?.answers && typeof data.answers === 'object' ? data.answers : {};
  const answered = Object.values(answers).some((v) => v != null && v !== '' &&
    !(Array.isArray(v) && v.length === 0));
  const dayRef = db.doc(`fornalha/${day}`);
  const playerRef = db.doc(`fornalha/${day}/players/${uid}`);
  const recordRef = db.doc(`users/${uid}/server/sceneSteps`);
  const privateRef = db.doc(`users/${uid}/private/data`);
  const profile = await publicProfile(db, uid);
  // Domingo: a semana da pessoa (segunda a sábado) e o domingo anterior.
  const sunday = weekdayOf(day) === 6;
  const weekRefs = sunday
    ? [0, 1, 2, 3, 4, 5].map((i) =>
      db.doc(`fornalha/${addDays(mondayOf(day), i)}/players/${uid}`))
    : [];
  const prevSundayRef = sunday
    ? db.doc(`fornalha/${addDays(day, -7)}/players/${uid}`)
    : null;
  return db.runTransaction(async (tx) => {
    const [daySnap, playerSnap, recordSnap, privateSnap, prevSunday, ...week] =
      await Promise.all([
        tx.get(dayRef),
        tx.get(playerRef),
        tx.get(recordRef),
        tx.get(privateRef),
        prevSundayRef ? tx.get(prevSundayRef) : Promise.resolve(null),
        ...weekRefs.map((r) => tx.get(r)),
      ]);
    if (!daySnap.exists) {
      throw new FornalhaError('not-found', 'Fornalha do dia não encontrada.', 'no_day');
    }
    const questions = daySnap.data().questions || [];
    if (playerSnap.exists) {
      const prev = playerSnap.data();
      return {
        already: true,
        score: prev.score,
        grid: prev.grid,
        steps: prev.steps || 0,
        heat: prev.heat || 0,
        bonus: prev.bonus || 0,
        hotSundays: prev.hotSundays || 0,
        medal: prev.medal === true,
        correct: grade(questions, {}).correct,
      };
    }
    // Entrega sem nenhuma resposta não é jogo: não paga nem conta dia.
    if (!answered) {
      throw new FornalhaError('invalid-argument', 'Nenhuma resposta enviada.', 'no_answers');
    }
    const result = grade(questions, answers);
    // Domingo: a pergunta de fogo vale 20 × o multiplicador da semana
    // (com o próprio domingo); 7× conta para a medalha.
    let sundayFields = {};
    let bonus = 0;
    if (sunday) {
      const grids = week.map((snap) =>
        (snap && snap.exists && typeof snap.data().grid === 'string' ? snap.data().grid : null));
      const { heat, days } = heatOf(grids, result.grid);
      bonus = result.grid.length > SUNDAY_PLAIN
        ? fireSteps(heat, result.grid[SUNDAY_PLAIN] === '1')
        : 0;
      const prev = prevSunday && prevSunday.exists ? prevSunday.data() : null;
      const hotSundays = heat === MAX_HEAT
        ? (prev && prev.heat === MAX_HEAT ? (prev.hotSundays || 1) : 0) + 1
        : 0;
      const medal = hotSundays >= MEDAL_SUNDAYS || prev?.medal === true;
      sundayFields = {
        heat,
        days: days.map((d) => (d ? '1' : '0')).join(''),
        bonus,
        hotSundays,
        medal,
      };
    }
    const steps = sunday
      ? dayStepsOf(result.grid, true, sundayFields.heat)
      : dayStepsOf(result.grid, false);
    tx.set(playerRef, {
      score: result.score,
      steps,
      grid: result.grid,
      total: questions.length,
      name: profile.name,
      photoUrl: profile.photoUrl,
      ...sundayFields,
      at: FieldValue.serverTimestamp(),
    });
    tx.update(dayRef, {
      players: FieldValue.increment(1),
      [`scores.s${result.score}`]: FieldValue.increment(1),
    });
    // Passos no ranking da Caravana: entram no registro do servidor e a
    // linha do mês é recontada (mesma conta das cenas, caravan.js).
    const record = {
      ...(recordSnap.exists ? recordSnap.data().scenes || {} : {}),
      [`${caravan.FORNALHA_PREFIX}${day}`]: { d: day, s: steps, at: nowMs },
    };
    tx.set(recordRef, { scenes: record, updatedAt: FieldValue.serverTimestamp() });
    caravan.writeMonthRow(
      tx,
      db,
      uid,
      day.slice(0, 7),
      record,
      privateSnap.exists ? privateSnap.data().missionCompletedOn : null,
      FieldValue,
    );
    return {
      already: false,
      steps,
      heat: 0,
      bonus: 0,
      hotSundays: 0,
      medal: false,
      ...sundayFields,
      ...result,
    };
  });
}

// ---- Desafio Fornalha: placar conferido -------------------------------------

/**
 * Placar de um lado do Desafio Fornalha pelo resultado que o servidor
 * corrigiu (`fornalha/{dia}/players/{uid}`), não pelo que o aparelho
 * escreveu. Devolve os campos a regravar no desafio (vazio = já bate, ou o
 * servidor ainda não tem a entrega daquele lado).
 */
function cornerFix(corner, results) {
  const fix = {};
  for (const side of ['challenger', 'opponent']) {
    const uid = corner?.[`${side}Id`];
    const r = uid ? results[uid] : null;
    if (!r || corner[`${side}DoneAt`] == null) continue;
    const want = {
      [`${side}Correct`]: r.score || 0,
      [`${side}Total`]: r.total || 0,
      [`${side}DaySteps`]: r.steps || 0,
    };
    for (const [k, v] of Object.entries(want)) if (corner[k] !== v) fix[k] = v;
  }
  return fix;
}

/** Regrava o placar do Desafio Fornalha [ref] quando o aparelho escreveu outro. */
async function verifyCorner(db, ref, corner) {
  if (corner?.kind !== 'fornalha' || typeof corner.fornalhaDay !== 'string') return {};
  const ids = [corner.challengerId, corner.opponentId].filter(Boolean);
  const snaps = await Promise.all(
    ids.map((uid) => db.doc(`fornalha/${corner.fornalhaDay}/players/${uid}`).get()),
  );
  const results = {};
  snaps.forEach((snap, i) => { if (snap.exists) results[ids[i]] = snap.data(); });
  const fix = cornerFix(corner, results);
  if (Object.keys(fix).length) await ref.set(fix, { merge: true });
  return fix;
}

/** Depois da entrega: confere os Desafios Fornalha daquele dia da pessoa. */
async function verifyCornersOf(db, uid, day) {
  // Sem índice composto: poucos desafios por pessoa, filtra aqui.
  const snap = await db.collection('corners').where('participantIds', 'array-contains', uid).get();
  for (const d of snap.docs) {
    if (d.get('fornalhaDay') === day) await verifyCorner(db, d.ref, d.data());
  }
}

module.exports = {
  cornerFix,
  verifyCorner,
  verifyCornersOf,
  WEEKDAY_QUESTIONS,
  SUNDAY_QUESTIONS,
  STEPS_PER_CORRECT,
  SUNDAY_STEPS_PER_CORRECT,
  MAX_HEAT,
  HEAT_BONUS,
  SUNDAY_PLAIN,
  SUNDAY_MIN,
  MEDAL_SUNDAYS,
  dayLit,
  dayOut,
  dayDelta,
  fireSteps,
  dayStepsOf,
  FornalhaError,
  weekdayOf,
  mondayOf,
  planFor,
  heatOf,
  brDay,
  addDays,
  hash,
  isRegularSection,
  poolFromQuestions,
  orderPool,
  nextSection,
  pickQuestions,
  slimQuestion,
  expectedAnswer,
  normalizeAnswer,
  grade,
  loadPool,
  buildDay,
  ensureDays,
  submit,
};
