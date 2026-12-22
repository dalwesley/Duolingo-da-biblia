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
 *   amanhã, se ainda não existirem: o trecho da cena e as perguntas do dia
 *   (3; 7 no domingo). O gabarito vai para `fornalha/{dia}/key/answers`, que
 *   só o servidor lê (sem regra = cliente não lê). Enquanto [PUBLIC_KEY] for
 *   true ele também segue no doc público (o app 1.1.1 corrige no aparelho).
 *   Doc já gravado não é sobrescrito, então dá para trocar um dia à mão
 *   antes dele chegar.
 * - `fornalhaCheck` (app novo, uma por resposta) confere uma pergunta e
 *   grava a primeira resposta dela em `fornalha/{dia}/attempts/{uid}`: a
 *   resposta vista não muda mais (outro aparelho, sair e voltar).
 * - `fornalhaSubmit` (chamada pelo app) corrige com o gabarito do dia (as
 *   respostas já conferidas valem no lugar das enviadas) e grava
 *   `fornalha/{dia}/players/{uid}`, uma vez só por pessoa e dia.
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
const crypto = require('crypto');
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

/**
 * Gabarito no doc público do dia (`fornalha/{dia}`, que todo mundo logado lê).
 *
 * true agora: o app 1.1.1 (nas lojas) ainda corrige no aparelho com o
 * gabarito do doc. O app novo já ignora esses campos e confere cada
 * resposta com `fornalhaCheck`.
 *
 * Virar para false quando `content_meta/app_release.minBuild` passar o
 * primeiro build com `fornalhaCheck` (todo mundo atualizado). Depois do
 * deploy, a próxima `fornalhaTick` (de hora em hora) tira o gabarito dos
 * docs de hoje e de amanhã que já existem; os dias novos nascem sem ele.
 */
const PUBLIC_KEY = true;

/** Campos do gabarito: vão para `fornalha/{dia}/key/answers`. */
const KEY_FIELDS = [
  'correctOptionId', 'correctOrder', 'correctAnswer', 'feedbackCorrect', 'feedbackWrong',
];

/** Resposta enviada maior que isso é recusada (ordem de 10 ids cabe folgado). */
const MAX_ANSWER_LENGTH = 400;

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

/** Pergunta sem o gabarito (o que o doc público leva sem [PUBLIC_KEY]). */
function publicQuestion(q) {
  const out = { ...q };
  for (const f of KEY_FIELDS) delete out[f];
  return out;
}

/** A pergunta traz algum campo do gabarito? */
function hasKey(q) {
  return !!q && KEY_FIELDS.some((f) => q[f] !== undefined);
}

/** JSON com as chaves em ordem (o Firestore não guarda a ordem). */
function stableJson(v) {
  if (Array.isArray(v)) return `[${v.map(stableJson).join(',')}]`;
  if (v && typeof v === 'object') {
    return `{${Object.keys(v).sort().map((k) => `${JSON.stringify(k)}:${stableJson(v[k])}`).join(',')}}`;
  }
  return JSON.stringify(v ?? null);
}

/** Gabarito das perguntas: { id: { correctOptionId, … } } (o que existir). */
function keyOf(questions) {
  const out = {};
  for (const q of questions || []) {
    if (!q || typeof q.id !== 'string') continue;
    const k = {};
    for (const f of KEY_FIELDS) if (q[f] !== undefined) k[f] = q[f];
    out[q.id] = k;
  }
  return out;
}

/**
 * Perguntas do dia com o gabarito: o doc público mais
 * `fornalha/{dia}/key/answers` (que manda quando existe). Dia gravado antes
 * do doc do gabarito: o próprio doc público traz a resposta.
 */
function keyedQuestions(dayData, keyData) {
  const key = keyData && typeof keyData.questions === 'object' ? keyData.questions : {};
  return (dayData?.questions || []).map((q) => (q && key[q.id] ? { ...q, ...key[q.id] } : q));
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
  // Id opaco por dia: o id do banco abria `content_bank_questions/{id}`
  // (leitura pública, com o gabarito) e tirava a graça de esconder a chave.
  // O id de origem fica só no gabarito (`key/answers.sources`).
  const sources = {};
  const questions = pickQuestions(
    qs.docs.map((d) => ({ id: d.id, ...d.data() })),
    day,
    plan,
  ).map((q) => {
    const id = opaqueId();
    sources[id] = q.id;
    return slimQuestion({ ...q, id });
  });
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
    sources,
    sunday: weekdayOf(day) === 6,
  };
}

/** Id de pergunta sem relação com o banco ("fq-" + 12 hex aleatórios). */
function opaqueId() {
  return `fq-${crypto.randomBytes(6).toString('hex')}`;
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

/** Dia ainda aberto para jogar: hoje, ou ontem até meio-dia de Brasília. */
function dayOpen(day, nowMs) {
  const today = brDay(nowMs);
  if (day === today) return true;
  const brHour = new Date(nowMs - 3 * 3600 * 1000).getUTCHours();
  return day === addDays(today, -1) && brHour < YESTERDAY_UNTIL_HOUR;
}

function assertDayOpen(day, nowMs) {
  if (typeof day !== 'string' || !dayOpen(day, nowMs)) {
    throw new FornalhaError('failed-precondition', 'Esta Fornalha já fechou.', 'day_closed');
  }
}

/** Referências do gabarito e das respostas conferidas (só o servidor). */
function keyRefOf(db, day) {
  return db.doc(`fornalha/${day}/key/answers`);
}

function attemptsRefOf(db, day, uid) {
  return db.doc(`fornalha/${day}/attempts/${uid}`);
}

/**
 * Garante os docs de hoje e de amanhã. Pula trecho que não monta (poucas
 * perguntas) e marca como usado.
 */
async function ensureDays(db, FieldValue, nowMs, logger) {
  const today = brDay(nowMs);
  const created = [];
  // Ontem ainda se joga até o meio-dia: sem [PUBLIC_KEY], o gabarito sai
  // dele também.
  const yesterday = db.doc(`fornalha/${addDays(today, -1)}`);
  const ySnap = await yesterday.get();
  if (ySnap.exists) await moveKey(db, FieldValue, yesterday, ySnap.data());
  for (const day of [today, addDays(today, 1)]) {
    const ref = db.doc(`fornalha/${day}`);
    const existing = await ref.get();
    if (existing.exists) {
      // Doc de antes da trava: ganha a hora de abrir (as regras escondem o
      // dia de amanhã, que já traz o gabarito, até a meia-noite de Brasília).
      if (!existing.data()?.opensAt) await ref.set({ opensAt: opensAtOf(day) }, { merge: true });
      await moveKey(db, FieldValue, ref, existing.data());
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
    // Gabarito primeiro: o doc público nunca existe sem ele.
    const { sources, ...pub } = doc;
    await keyRefOf(db, day).set({
      questions: keyOf(doc.questions),
      sources: sources || {},
      createdAt: FieldValue.serverTimestamp(),
    });
    await ref.set({
      ...pub,
      questions: PUBLIC_KEY ? doc.questions : doc.questions.map(publicQuestion),
      keyPublic: PUBLIC_KEY,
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

/**
 * Doc do dia já gravado: garante o gabarito em `key/answers` (dia de antes
 * dele) e, sem [PUBLIC_KEY], tira o gabarito do doc público.
 */
async function moveKey(db, FieldValue, ref, data, publicKey = PUBLIC_KEY) {
  const questions = Array.isArray(data?.questions) ? data.questions : [];
  if (!questions.some(hasKey)) return false;
  const day = ref.path.split('/').pop();
  const keyRef = keyRefOf(db, day);
  const keySnap = await keyRef.get();
  // O doc público com gabarito é a fonte: pergunta trocada à mão no
  // console entra (ou é corrigida) no `key/answers` antes de o gabarito
  // sair do doc público; sem isso, a pergunta nova ficaria sem resposta.
  const stored = keySnap.exists ? keySnap.data().questions || {} : {};
  const fresh = keyOf(questions.filter(hasKey));
  const changed = Object.entries(fresh).some(([id, k]) => stableJson(stored[id]) !== stableJson(k));
  if (!keySnap.exists || changed) {
    await keyRef.set({
      questions: { ...stored, ...fresh },
      ...(keySnap.exists && keySnap.data().sources ? { sources: keySnap.data().sources } : {}),
      createdAt: keySnap.exists ? keySnap.data().createdAt || null : FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    });
  }
  if (publicKey) return false;
  await ref.update({ questions: questions.map(publicQuestion), keyPublic: false });
  return true;
}

/** Nome e foto públicos (placar entre conhecidos). */
async function publicProfile(db, uid) {
  const snap = await db.doc(`users/${uid}`).get();
  const d = snap.exists ? snap.data() : {};
  return {
    name: String(d.userName || d.name || d.displayName || '').trim().slice(0, 40),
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
  assertDayOpen(day, nowMs);
  const sent = data?.answers && typeof data.answers === 'object' ? data.answers : {};
  const dayRef = db.doc(`fornalha/${day}`);
  const keyRef = keyRefOf(db, day);
  const attemptsRef = attemptsRefOf(db, day, uid);
  const playerRef = db.doc(`fornalha/${day}/players/${uid}`);
  const recordRef = db.doc(`users/${uid}/server/sceneSteps`);
  const privateRef = db.doc(`users/${uid}/private/data`);
  const profile = await publicProfile(db, uid);
  const off = await caravan.offBoards(db, uid);
  // Linha do mês recontada abaixo: o mapa antigo só conta cena do catálogo.
  await caravan.loadIndex(db, nowMs);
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
    const [daySnap, keySnap, attemptsSnap, playerSnap, recordSnap, privateSnap, prevSunday,
      ...week] =
      await Promise.all([
        tx.get(dayRef),
        tx.get(keyRef),
        tx.get(attemptsRef),
        tx.get(playerRef),
        tx.get(recordRef),
        tx.get(privateRef),
        prevSundayRef ? tx.get(prevSundayRef) : Promise.resolve(null),
        ...weekRefs.map((r) => tx.get(r)),
      ]);
    if (!daySnap.exists) {
      throw new FornalhaError('not-found', 'Fornalha do dia não encontrada.', 'no_day');
    }
    const questions = keyedQuestions(daySnap.data(), keySnap.exists ? keySnap.data() : null);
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
      };
    }
    // Respostas já conferidas (`fornalhaCheck`) valem no lugar das enviadas:
    // quem viu a resposta não troca em outro aparelho.
    const checked = attemptsSnap.exists ? attemptsSnap.data().answers || {} : {};
    const answers = { ...sent, ...checked };
    // Só conta resposta de pergunta do dia (chave qualquer não vale jogo).
    const answered = questions.some((x) => x && typeof x.id === 'string' &&
      Object.prototype.hasOwnProperty.call(answers, x.id) &&
      normalizeAnswer(answers[x.id]) !== '');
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
    // `legacy` (mapa antigo visto pelo servidor) segue junto: set sem merge.
    const legacy = recordSnap.exists ? recordSnap.data().legacy : undefined;
    tx.set(recordRef, {
      scenes: record,
      ...(legacy ? { legacy } : {}),
      updatedAt: FieldValue.serverTimestamp(),
    });
    caravan.writeMonthRow(
      tx,
      db,
      uid,
      day.slice(0, 7),
      record,
      caravan.trustedCompletedOn(
        { legacy },
        privateSnap.exists ? privateSnap.data().missionCompletedOn : null,
      ),
      FieldValue,
      { off },
    );
    return {
      already: false,
      steps,
      heat: 0,
      bonus: 0,
      hotSundays: 0,
      medal: false,
      ...sundayFields,
      // Só a nota e a grade: o gabarito inteiro do dia não volta (o app
      // confere cada resposta em fornalhaCheck).
      score: result.score,
      grid: result.grid,
    };
  });
}

/**
 * Confere uma resposta (app novo, logo depois de responder):
 * { day, questionId, answer } → { correct, expected, answer, first, already,
 * key }. A primeira resposta de cada pergunta fica gravada em
 * `fornalha/{dia}/attempts/{uid}` e vale dali em diante: mandar outra depois
 * devolve a correção da primeira (`answer` = a gravada, `first` = false).
 * Depois da entrega do dia (`already`), só confere, não grava.
 */
async function check({ db, FieldValue, nowMs = Date.now() }, uid, data) {
  const day = typeof data?.day === 'string' ? data.day : '';
  assertDayOpen(day, nowMs);
  const questionId = typeof data?.questionId === 'string' ? data.questionId : '';
  if (!questionId) {
    throw new FornalhaError('invalid-argument', 'Pergunta não informada.', 'no_question');
  }
  const answer = normalizeAnswer(data?.answer);
  if (!answer) {
    throw new FornalhaError('invalid-argument', 'Nenhuma resposta enviada.', 'no_answers');
  }
  if (answer.length > MAX_ANSWER_LENGTH) {
    throw new FornalhaError('invalid-argument', 'Resposta grande demais.', 'bad_answer');
  }
  const dayRef = db.doc(`fornalha/${day}`);
  const keyRef = keyRefOf(db, day);
  const attemptsRef = attemptsRefOf(db, day, uid);
  const playerRef = db.doc(`fornalha/${day}/players/${uid}`);
  return db.runTransaction(async (tx) => {
    const [daySnap, keySnap, attemptsSnap, playerSnap] = await Promise.all([
      tx.get(dayRef),
      tx.get(keyRef),
      tx.get(attemptsRef),
      tx.get(playerRef),
    ]);
    if (!daySnap.exists) {
      throw new FornalhaError('not-found', 'Fornalha do dia não encontrada.', 'no_day');
    }
    const q = keyedQuestions(daySnap.data(), keySnap.exists ? keySnap.data() : null)
      .find((x) => x && x.id === questionId);
    if (!q) {
      throw new FornalhaError('not-found', 'Pergunta fora da Fornalha do dia.', 'no_question');
    }
    const prev = attemptsSnap.exists ? attemptsSnap.data().answers || {} : {};
    const recorded = Object.prototype.hasOwnProperty.call(prev, questionId);
    const given = recorded ? normalizeAnswer(prev[questionId]) : answer;
    const already = playerSnap.exists;
    // Dia entregue e pergunta sem resposta da pessoa: não vira consulta de
    // gabarito (entregar com 1 resposta e perguntar o resto).
    if (already && !recorded) {
      return { correct: false, expected: '', answer: '', first: false, already: true, key: {} };
    }
    if (!recorded && !already) {
      tx.set(attemptsRef, {
        answers: { ...prev, [questionId]: answer },
        updatedAt: FieldValue.serverTimestamp(),
      });
    }
    const want = expectedAnswer(q);
    return {
      correct: want !== '' && given === want,
      expected: want,
      answer: given,
      first: !recorded && !already,
      already,
      key: keyOf([q])[q.id],
    };
  });
}

// ---- Desafio Fornalha: placar conferido -------------------------------------

/**
 * O dia [day] fechou de vez: ninguém mais entrega (passou de ontem, ou é
 * ontem e já deu meio-dia de Brasília). Só então um lado sem entrega no
 * servidor deixa de poder chegar.
 */
function dayClosed(day, nowMs) {
  return typeof day === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(day) &&
    day < brDay(nowMs) && !dayOpen(day, nowMs);
}

const SIDES = ['challenger', 'opponent'];
const SIDE_FIELDS = ['DoneAt', 'Correct', 'Total', 'DaySteps'];

/** Hora da entrega (`players.at`) em ISO, para o `DoneAt` preenchido. */
function isoOf(at, nowMs) {
  if (at && typeof at.toDate === 'function') return at.toDate().toISOString();
  if (at instanceof Date) return at.toISOString();
  if (typeof at === 'string' && !Number.isNaN(Date.parse(at))) return new Date(at).toISOString();
  return new Date(nowMs).toISOString();
}

/**
 * Placar de um lado do Desafio Fornalha pelo resultado que o servidor
 * corrigiu (`fornalha/{dia}/players/{uid}`), não pelo que o aparelho
 * escreveu. Devolve os campos a regravar no desafio (vazio = já bate).
 *
 * - Lado chegado com placar diferente do servidor: troca pelo corrigido.
 * - Lado vazio (sem `DoneAt`) com entrega no servidor, desafio aceito
 *   (active/settled) e sem ter saído: preenche (quem jogou sem internet não
 *   perde por W.O.). Os dois resolvidos e ainda `active`: fecha (settled).
 * - Dia fechado ([closed]) e lado chegado sem entrega no servidor: volta a
 *   "não jogou" (valor null = apagar o campo). Placar escrito à mão no
 *   aparelho sem jogo de verdade não vale.
 */
function cornerFix(corner, results, { closed = false, nowMs = Date.now() } = {}) {
  const fix = {};
  const accepted = corner?.status === 'active' || corner?.status === 'settled';
  const resolved = {};
  for (const side of SIDES) {
    const uid = corner?.[`${side}Id`];
    const r = uid ? results[uid] : null;
    const done = corner?.[`${side}DoneAt`] != null;
    const left = !!uid && corner?.withdrawnBy === uid;
    resolved[side] = done || left;
    if (!r) {
      if (done && closed) {
        for (const f of SIDE_FIELDS) if (corner[`${side}${f}`] !== undefined) fix[`${side}${f}`] = null;
        resolved[side] = left;
      }
      continue;
    }
    if (!done && (!accepted || left)) continue;
    const want = {
      [`${side}Correct`]: r.score || 0,
      [`${side}Total`]: r.total || 0,
      [`${side}DaySteps`]: r.steps || 0,
    };
    if (!done) {
      fix[`${side}DoneAt`] = isoOf(r.at, nowMs);
      resolved[side] = true;
    }
    for (const [k, v] of Object.entries(want)) if (corner[k] !== v) fix[k] = v;
  }
  const filled = SIDES.some((side) => fix[`${side}DoneAt`]);
  if (filled && corner?.status === 'active' && resolved.challenger && resolved.opponent) {
    fix.status = 'settled';
  }
  return fix;
}

/**
 * Os dois lados já são finais (depois de aplicar [cornerFix]): cada um bate
 * com a entrega do servidor, saiu, ou o dia fechou (quem não entregou não
 * chega mais). Aí o desafio ganha `verifiedAt` e o app paga a aposta.
 */
function cornerFinal(corner, results, { closed = false } = {}) {
  if (closed) return true;
  return SIDES.every((side) => {
    const uid = corner?.[`${side}Id`];
    if (!uid) return true;
    const left = corner?.withdrawnBy === uid;
    const done = corner?.[`${side}DoneAt`] != null;
    if (!done) return left;
    return !!results[uid];
  });
}

/**
 * Regrava o placar do Desafio Fornalha [ref] pelo do servidor ([cornerFix])
 * e marca `verifiedAt` quando os dois lados ficaram finais.
 */
async function verifyCorner(db, ref, corner, { FieldValue, nowMs = Date.now() } = {}) {
  if (corner?.kind !== 'fornalha' || typeof corner.fornalhaDay !== 'string') return {};
  const ids = [corner.challengerId, corner.opponentId].filter(Boolean);
  const snaps = await Promise.all(
    ids.map((uid) => db.doc(`fornalha/${corner.fornalhaDay}/players/${uid}`).get()),
  );
  const results = {};
  snaps.forEach((snap, i) => { if (snap.exists) results[ids[i]] = snap.data(); });
  const closed = dayClosed(corner.fornalhaDay, nowMs);
  const fix = cornerFix(corner, results, { closed, nowMs });
  const after = { ...corner };
  for (const [k, v] of Object.entries(fix)) {
    if (v === null) delete after[k];
    else after[k] = v;
  }
  const write = {};
  for (const [k, v] of Object.entries(fix)) {
    write[k] = v === null && FieldValue ? FieldValue.delete() : v;
  }
  if (corner.verifiedAt == null && FieldValue && cornerFinal(after, results, { closed })) {
    write.verifiedAt = FieldValue.serverTimestamp();
  }
  if (Object.keys(write).length) await ref.set(write, { merge: true });
  return write;
}

/** Depois da entrega: confere os Desafios Fornalha daquele dia da pessoa. */
async function verifyCornersOf(db, uid, day, { FieldValue, nowMs = Date.now() } = {}) {
  // Sem índice composto: poucos desafios por pessoa, filtra aqui.
  const snap = await db.collection('corners').where('participantIds', 'array-contains', uid).get();
  for (const d of snap.docs) {
    if (d.get('fornalhaDay') === day) await verifyCorner(db, d.ref, d.data(), { FieldValue, nowMs });
  }
}

/** Quantos dias fechados para trás a varredura confere (deploy atrasado, tick perdido). */
const SWEEP_DAYS = 3;

/**
 * Varredura (fornalhaTick): Desafios Fornalha dos últimos dias já fechados
 * que ainda não têm `verifiedAt`. Lado chegado sem entrega no servidor volta
 * a "não jogou"; o resto fica final e ganha `verifiedAt`.
 */
async function sweepClosedCorners(db, FieldValue, nowMs = Date.now(), logger) {
  const today = brDay(nowMs);
  const done = [];
  for (let i = 1; i <= SWEEP_DAYS; i++) {
    const day = addDays(today, -i);
    if (!dayClosed(day, nowMs)) continue;
    // Igualdade num campo só: índice simples, sem composto.
    const snap = await db.collection('corners').where('fornalhaDay', '==', day).get();
    for (const d of snap.docs) {
      const corner = d.data();
      if (corner.kind !== 'fornalha' || corner.verifiedAt != null) continue;
      try {
        const write = await verifyCorner(db, d.ref, corner, { FieldValue, nowMs });
        if (Object.keys(write).length) done.push(d.id);
      } catch (err) {
        logger?.error?.('desafio fornalha: varredura falhou', { id: d.id, err });
      }
    }
  }
  return done;
}

module.exports = {
  cornerFix,
  cornerFinal,
  dayClosed,
  verifyCorner,
  verifyCornersOf,
  sweepClosedCorners,
  SWEEP_DAYS,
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
  check,
  PUBLIC_KEY,
  KEY_FIELDS,
  publicQuestion,
  keyOf,
  keyedQuestions,
  moveKey,
  dayOpen,
};
