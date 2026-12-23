'use strict';

/**
 * Etapa do mês da Caravana: a meta coletiva soma as cenas de todos, e os
 * passos de cada um são recontados aqui, no servidor.
 *
 * O app grava o dia de cada cena concluída em
 * `users/{uid}/private/data.missionCompletedOn` (toda versão, inclusive as
 * antigas). Aqui o servidor conta as cenas de cada mês e grava
 * `caravanScenes/{YYYY-MM}/walkers/{uid}` = { scenes, steps, days, modeSteps,
 * modeScenes, mainMode }. O app
 * soma a coleção do mês (agregação), sem estimativa e sem o cliente poder
 * inflar.
 *
 * Passos (1.1.0+): o app grava `sceneLog` = { "slug@modo": { d, c, t, s } }
 * (dia, acertos, total, passos que o app deu) para cada cena nova. O
 * servidor aceita cada chave uma vez só, em `users/{uid}/server/sceneSteps`
 * (o cliente não lê nem grava), e recalcula o teto da cena com a base do
 * conteúdo e o multiplicador do modo: o app não consegue inflar a base, o
 * modo nem a data. Os acertos ainda vêm do app.
 *
 * Regras do dia (de 2027-01-01; decisão 2026-12-18): toda cena nova vale
 * cheio, sem limite de jogo (só a trava contra adulteração,
 * [DAILY_SCENE_CAP]). O dia com pelo menos uma cena nova rende o prêmio de
 * constância: 10 × dias seguidos com cena no mês, sem teto, zerando no dia
 * 1. Revisar erros (`review:` no `sceneLog`) paga os 12 primeiros acertos do
 * dia. Memorizar (`memory:`, um versículo por entrada) paga até 160 passos
 * no dia. Prêmio, revisão e Memorizar vão para o pódio do modo principal.
 */

/** Números da conta de passos (fonte única, gerada também para o app). */
const STEPS_RULES = require('./steps_rules.json');
const SEASON_WALKS = require('./advent.js').DEFAULTS;

/**
 * Trava contra o impossível: acima disto no mesmo dia é app adulterado (em
 * nov/2026 o máximo real foi ~12). Não é teto de jogo: a constância tem a
 * coroa do Constante; o pódio mede o quanto a pessoa caminhou.
 */
const DAILY_SCENE_CAP = 40;

/** Primeiro dia das regras do dia (prêmio de constância, revisão). */
const DAY_RULES_FROM = '2027-01-01';

/** Cenas que contam no dia: só a trava contra adulteração (toda cena vale
 * cheio; decisão 2026-12-18 tirou a escala 3 cheias / 3 metade / bloqueio). */
function dayCap() {
  return DAILY_SCENE_CAP;
}

/** Base de passos quando a cena não está no catálogo (igual ao app). */
const DEFAULT_BASE_STEPS = 50;

/**
 * Data aceita para uma cena nova: do dia 1 do mês anterior até amanhã
 * (fuso adiantado de quem mora fora do Brasil). Cena feita sem internet
 * sobe dias depois e paga os passos no dia em que foi feita; com mais de
 * [LATE_DAYS] dias de atraso, não conta mais como dia (Constante, prêmio). Uma janela curta não
 * barraria fraude (app adulterado inventa cenas com a data que quiser) e
 * só tiraria passos de quem joga offline.
 */
const DAYS_AHEAD = 1;

/** Dia 1 do mês anterior ao de [day]. */
function previousMonthStart(day) {
  const y = Number(day.slice(0, 4));
  const m = Number(day.slice(5, 7));
  const py = m === 1 ? y - 1 : y;
  const pm = m === 1 ? 12 : m - 1;
  return `${py}-${String(pm).padStart(2, '0')}-01`;
}

/** O registro do servidor esquece cenas mais velhas que isto. */
const KEEP_DAYS = 100;

/** Tamanho máximo de uma chave do `sceneLog` ("slug@modo", "review:…"). */
const MAX_LOG_KEY = 120;

/** Recusadas guardadas por gravação (o resto fica de fora, sem pagar). */
const MAX_REJECTED_PER_SAVE = 50;

/** Perguntas por cena: cena tem 5 ou 6, Travessia 8; acima disso é lixo. */
const MAX_TOTAL = 10;

/**
 * Cena que chega ao servidor mais de [LATE_DAYS] dias depois do dia dela
 * (pela hora do servidor) paga os passos, mas não conta dia: nem Constante,
 * nem prêmio de constância, nem dia da dupla. Fecha o "voltar a data do
 * aparelho e preencher os dias que faltaram".
 */
const LATE_DAYS = 2;

/**
 * Teto do dia para cenas sem registro (`missionCompletedOn`, que o app
 * escreve sem o servidor conferir): o máximo real em nov/2026 foi ~12.
 */
const LEGACY_DAY_CAP = 15;

/** Forma de um slug de cena (ou dia de Caminhada "advento-2026:d02"). */
const SLUG_RE = /^[a-z0-9][a-z0-9_-]{0,80}(:d\d{2})?$/;

/** Dias máximos de um Advento (do 1º domingo à véspera de Natal). */
const MAX_ADVENT_DAYS = 28;

/**
 * Dia de uma Caminhada da estação ("advento-2026:d02"): o app registra a
 * cena com a chave do dia. Caminhadas configuradas (advent.DEFAULTS) ou
 * qualquer Advento de um ano ("advento-AAAA", até 28 dias): o app gera o id
 * pelo ano, e um ano novo sem cadastro não pode ser recusado para sempre.
 */
function isSeasonDaySlug(slug) {
  const m = /^(.+):d(\d{2})$/.exec(slug);
  if (!m) return false;
  const n = Number(m[2]);
  const walk = has(SEASON_WALKS, m[1]) ? SEASON_WALKS[m[1]] : null;
  if (walk) return n >= 1 && n <= (walk.days || 0);
  if (!/^advento-\d{4}$/.test(m[1]) || n < 1 || n > MAX_ADVENT_DAYS) return false;
  // Só o Advento deste ano ou do anterior: qualquer ano (1999, 9999) virava
  // fonte sem fim de cenas "novas".
  const year = Number(m[1].slice(-4));
  const now = new Date(Date.now() - 3 * 3600 * 1000).getUTCFullYear();
  return year >= now - 1 && year <= now;
}

/** Slugs de cena que já têm entrada no registro (qualquer modo). */
function recordedSlugs(record) {
  const out = new Set();
  for (const key of Object.keys(record || {})) {
    if (isSceneKey(key)) out.add(parseKey(key).slug);
  }
  return out;
}

/**
 * Dia (Brasília) em que o servidor recebeu a primeira entrada do `sceneLog`
 * desta pessoa: dali em diante o app dela já manda o registro de toda cena
 * que conta. Null: só builds antigos (sem registro).
 */
function recordSince(record) {
  let first = null;
  for (const [key, e] of Object.entries(record || {})) {
    if (isFornalhaKey(key) || !e || !Number.isFinite(e.at)) continue;
    if (isResetKey(key) && e.k !== 'scene') continue;
    const day = brDay(e.at);
    if (first == null || day < first) first = day;
  }
  return first;
}

/**
 * Cenas de `missionCompletedOn` (o app escreve) que ainda valem como cena e
 * dia: só de slugs sem entrada no registro e de antes de o registro
 * existir para a pessoa (builds antigos). Depois disso, cena sem entrada é
 * o slug real de um dia da Caminhada (o registro usa a chave do dia, que já
 * conta) ou cena ligada que não foi jogada: contá-las dobrava a cena e
 * deixava o dia do relógio do aparelho passar pela porta dos fundos.
 */
function legacyCompleted(record, completedOn, month) {
  const known = recordedSlugs(record);
  const since = recordSince(record);
  const out = [];
  const perDay = {};
  // Ordem fixa: o teto do dia corta sempre as mesmas.
  const entries = Object.entries(completedOn || {}).sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0));
  for (const [slug, day] of entries) {
    if (known.has(slug)) continue;
    if (!isDay(day) || !day.startsWith(month)) continue;
    if (since != null && day >= since) continue;
    if (!SLUG_RE.test(slug)) continue;
    // Só cena que existe no catálogo (ou dia de Caminhada): o mapa é
    // escrito pelo aparelho.
    if (!catalogKnows(slug)) continue;
    if ((perDay[day] || 0) >= LEGACY_DAY_CAP) continue;
    perDay[day] = (perDay[day] || 0) + 1;
    out.push([slug, day]);
  }
  return out;
}

/**
 * Registro do mapa antigo (`missionCompletedOn`, que o dono grava como
 * quiser): o servidor guarda quando viu cada cena com cada dia, em
 * `users/{uid}/server/sceneSteps.legacy` = { slug: { d, at, late? } }. Cena
 * que chega mais de [LATE_DAYS] dias depois do dia marcado fica `late` e não
 * conta (sem isso, o mês inteiro dava para marcar no último dia). Só cena do
 * catálogo e dia do mês vivo entram; o resto não ocupa o doc.
 */
function acceptLegacy(legacy, before, after, nowMs) {
  const today = brDay(nowMs);
  const minDay = previousMonthStart(today);
  const maxDay = addDays(today, DAYS_AHEAD);
  const next = { ...(legacy && typeof legacy === 'object' ? legacy : {}) };
  const b = before && typeof before === 'object' ? before : {};
  const a = after && typeof after === 'object' ? after : {};
  for (const slug of new Set([...Object.keys(b), ...Object.keys(a)])) {
    if (b[slug] === a[slug]) continue;
    const d = a[slug];
    if (!isDay(d) || d < minDay || d > maxDay) continue;
    if (!SLUG_RE.test(slug) || !catalogKnows(slug)) continue;
    if (has(next, slug) && next[slug]?.d === d) continue;
    const entry = { d, at: nowMs };
    if (d < addDays(today, -LATE_DAYS)) entry.late = true;
    next[slug] = entry;
  }
  for (const [slug, e] of Object.entries(next)) {
    if (!e || !isDay(e.d) || e.d < minDay) delete next[slug];
  }
  return next;
}

/**
 * Mapa antigo que vale: só cenas que o servidor viu a tempo
 * ([acceptLegacy]) e que o app ainda marca com o mesmo dia. Doc do servidor
 * sem `legacy` (antes da semente, scripts/seed_legacy_log.mjs): o mapa do
 * app, como antes.
 */
function trustedCompletedOn(serverDoc, completedOn) {
  const raw = completedOn && typeof completedOn === 'object' ? completedOn : {};
  const legacy = serverDoc && typeof serverDoc === 'object' ? serverDoc.legacy : null;
  if (!legacy || typeof legacy !== 'object') return raw;
  const out = {};
  for (const [slug, e] of Object.entries(legacy)) {
    if (!e || e.late || !isDay(e.d) || !has(raw, slug) || raw[slug] !== e.d) continue;
    out[slug] = e.d;
  }
  return out;
}

/** Dias de [legacyCompleted]. */
function legacyDays(record, completedOn, month) {
  return legacyCompleted(record, completedOn, month).map(([, day]) => day);
}

const DAY_RE = /^\d{4}-\d{2}-\d{2}$/;

/**
 * Dia de calendário que existe ("YYYY-MM-DD"). Só o formato não basta:
 * "2026-12-00" e "2026-12-32" passam no texto, ficam "dentro do mês" na
 * comparação e quebram a conta de semana (data inválida).
 */
function isDay(v) {
  if (typeof v !== 'string' || !DAY_RE.test(v)) return false;
  const t = Date.parse(`${v}T12:00:00Z`);
  return Number.isFinite(t) && new Date(t).toISOString().slice(0, 10) === v;
}

/** Cenas por mês ("YYYY-MM" → n) de um mapa slug → "YYYY-MM-DD". */
function scenesByMonth(completedOn) {
  const out = {};
  if (!completedOn || typeof completedOn !== 'object') return out;
  for (const day of Object.values(completedOn)) {
    if (!isDay(day)) continue;
    const month = day.slice(0, 7);
    out[month] = (out[month] || 0) + 1;
  }
  return out;
}

/**
 * Cenas de [month] para a meta coletiva: cada leitura conta. Mesma cena em
 * outro modo tem perguntas diferentes, então "gn-1@semente" e
 * "gn-1@caminhada" são duas cenas. Por cena (slug): o maior entre as
 * chaves aceitas do registro no mês e 1 do `missionCompletedOn` (builds
 * antigos não gravam registro) — a primeira leitura nunca conta em dobro.
 */
function monthScenes(record, completedOn, month) {
  const perSlug = {};
  for (const [key, e] of Object.entries(record || {})) {
    if (!e || e.x || typeof e.d !== 'string' || !e.d.startsWith(month)) continue;
    if (!isSceneKey(key)) continue;
    const { slug } = parseKey(key);
    perSlug[slug] = (perSlug[slug] || 0) + 1;
  }
  for (const [slug] of legacyCompleted(record, completedOn, month)) {
    perSlug[slug] = Math.max(perSlug[slug] || 0, 1);
  }
  return Object.values(perSlug).reduce((a, b) => a + b, 0);
}

/**
 * Meses que o placar ao vivo ainda mexe: o anterior, o de agora e (perto
 * da virada, com a folga do relógio) o seguinte. Data fora disso no mapa
 * do aparelho (ano 0001, 9999) não faz o servidor gravar linha nenhuma.
 */
function liveMonth(month, nowMs = Date.now()) {
  const today = brDay(nowMs);
  return month >= previousMonthStart(today).slice(0, 7) && month <= addDays(today, DAYS_AHEAD).slice(0, 7);
}

/** Meses cuja contagem mudou entre [before] e [after] (para gravar só eles). */
function changedMonths(before, after, nowMs = Date.now()) {
  const a = scenesByMonth(before);
  const b = scenesByMonth(after);
  const months = new Set([...Object.keys(a), ...Object.keys(b)]);
  return [...months].filter((m) => (a[m] || 0) !== (b[m] || 0) && liveMonth(m, nowMs)).sort();
}

/** Chaves de `sceneLog` que aparecem em [after] e não em [before]. */
function newLogKeys(before, after) {
  if (!after || typeof after !== 'object') return [];
  const old = before && typeof before === 'object' ? before : {};
  return Object.keys(after).filter((k) => !(k in old));
}

/** "YYYY-MM-DD" em Brasília (UTC−3, sem horário de verão desde 2019). */
function brDay(ms) {
  return new Date(ms - 3 * 3600 * 1000).toISOString().slice(0, 10);
}

/** [day] + [delta] dias. */
function addDays(day, delta) {
  const t = Date.parse(`${day}T12:00:00Z`) + delta * 86400 * 1000;
  return new Date(t).toISOString().slice(0, 10);
}

/** "slug@modo" → { slug, mode } (sem @: modo nulo). */
function parseKey(key) {
  const at = key.lastIndexOf('@');
  if (at <= 0) return { slug: key, mode: null };
  return { slug: key.slice(0, at), mode: key.slice(at + 1) };
}

/**
 * Teto de passos de uma cena: a mesma conta do app
 * (`ProgressService.computeLessonSteps`), supondo o bônus de lâmpadas.
 */
function maxSceneSteps(base, multiplier, correct, total) {
  const scaled = Math.round(base * multiplier);
  if (!(total > 0)) return scaled;
  const accuracy = Math.min(1, Math.max(0, correct / total));
  let reward = scaled * accuracy;
  if (accuracy >= 1) reward *= 1.25;
  reward *= 1.1;
  return Math.min(Math.max(Math.round(reward), 10), scaled * 2);
}

/** Multiplicador de passos por modo (igual ao app, `SceneScore.modeMultiplier`). */
const MODE_MULTIPLIERS = STEPS_RULES.modeMultipliers;

/**
 * Teto da conta nova da cena (app >= 1.0.52): 10 por acerto de primeira,
 * 5 por acerto depois do erro, 5 por lâmpada acesa (= acertos de primeira)
 * e a bônus de 10 × acertos de primeira (mín. 10), tudo × o modo.
 */
function maxSceneStepsV2(mode, correct, total) {
  if (!(total > 0)) return 0;
  const c = Math.min(Math.max(0, correct), total);
  const { perFirstTry, perLamp, bonusPerFirstTry } = STEPS_RULES.scene;
  const raw = perFirstTry * c + perLamp * total + Math.max(bonusPerFirstTry, bonusPerFirstTry * c);
  return Math.round(raw * (has(MODE_MULTIPLIERS, mode) ? MODE_MULTIPLIERS[mode] : 1));
}

/** Chave própria do objeto (nunca `constructor`, `__proto__`...). */
function has(obj, key) {
  return obj != null && Object.prototype.hasOwnProperty.call(obj, key);
}

/**
 * Modo da chave é de verdade: um dos três do pódio ou um id de
 * `content_difficulties` (índice). Sem modo (trilha sem banco por
 * dificuldade) também vale.
 */
function knownMode(mode, index) {
  return mode == null || MODES.includes(mode) || has(index?.multipliers, mode);
}

function isInt(v, min, max) {
  return Number.isInteger(v) && v >= min && v <= max;
}

/**
 * Avalia uma entrada nova de `sceneLog`. Recusada ainda entra no registro
 * (com `s: 0` e o motivo em `x`), para não ser reavaliada com outra data.
 */
function judgeEntry(key, entry, { today, index, nowMs }) {
  const e = entry && typeof entry === 'object' ? entry : {};
  const d = isDay(e.d) ? e.d : null;
  const out = { d: d || today, s: 0, at: nowMs };
  if (!d) return { ...out, x: 'date' };
  // Data fora da janela: a entrada fica no dia de hoje (registro podado e
  // mês vivo); a data mandada só como nota.
  if (d < previousMonthStart(today) || d > addDays(today, DAYS_AHEAD)) {
    return { ...out, d: today, x: 'date', cd: d };
  }
  const { c, t, s } = e;
  if (!isInt(t, 0, MAX_TOTAL) || !isInt(c, 0, t) || !isInt(s, 0, 100000)) {
    return { ...out, x: 'shape' };
  }
  const { slug, mode } = parseKey(key);
  // Modo inventado ("slug@qualquer") fazia da mesma cena várias novas.
  if (!knownMode(mode, index)) return { ...out, d, x: 'mode' };
  // Cena fora do catálogo (nem dia de Caminhada conhecido) não existe:
  // quem manda isso inventou a cena.
  if (!has(index.steps, slug) && !isSeasonDaySlug(slug)) return { ...out, d, x: 'slug' };
  if (d < addDays(today, -LATE_DAYS)) out.late = true;
  const base = Number.isInteger(index.steps[slug]) ? index.steps[slug] : DEFAULT_BASE_STEPS;
  const multiplier = mode == null || !has(index.multipliers, mode) ? 1 : index.multipliers[mode];
  // Entrada marcada `v: 2` vem da conta nova: só o teto novo. Sem marca
  // (builds antigos), o maior dos dois. Tirar a conta velha (e
  // DEFAULT_BASE_STEPS / xpReward) quando o minBuild passar dos builds que
  // ainda a usam.
  const v2 = maxSceneStepsV2(mode, c, t);
  const cap = e.v === 2 ? v2 : Math.max(maxSceneSteps(base, multiplier, c, t), v2);
  // k = teto cheio da cena; o = hora em que a cena terminou no app (ordem
  // do dia quando várias sobem juntas). O `g` (meta do dia) que builds de
  // dez/2026 mandam é ignorado: o prêmio de constância só pede uma cena.
  const extra = { k: cap };
  if (isInt(e.o, 0, 1e13)) extra.o = e.o;
  return { ...out, s: Math.min(s, cap), ...extra };
}

/** Maior multiplicador de modo (teto da revisão, que mistura modos). */
const MAX_MODE_MULTIPLIER = Math.max(...Object.values(MODE_MULTIPLIERS));

/**
 * Avalia uma sessão de revisar erros ("review:YYYY-MM-DD:n"): c = acertos
 * pagos na sessão, s = passos que o app deu. O limite do dia (12 acertos)
 * é aplicado na soma do mês, juntando as sessões do dia.
 */
function judgeReview(entry, { today, nowMs }) {
  const e = entry && typeof entry === 'object' ? entry : {};
  const d = isDay(e.d) ? e.d : null;
  const out = { d: today, s: 0, c: 0, at: nowMs };
  if (!d || d < previousMonthStart(today) || d > addDays(today, DAYS_AHEAD)) {
    return { ...out, x: 'date', ...(d ? { cd: d } : {}) };
  }
  out.d = d;
  const { perRight, paidPerDay } = STEPS_RULES.review;
  if (!isInt(e.c, 0, paidPerDay) || !isInt(e.s, 0, 100000)) return { ...out, x: 'shape' };
  const cap = Math.round(e.c * perRight * MAX_MODE_MULTIPLIER);
  return { ...out, c: e.c, s: Math.min(e.s, cap) };
}

/**
 * Avalia um versículo do Memorizar ("memory:YYYY-MM-DD:n"): s = passos que
 * o app deu, m = 1 quando o verso ficou firme agora (bônus). O teto do dia
 * é aplicado na soma do mês, juntando os versos do dia.
 */
function judgeMemory(entry, { today, nowMs }) {
  const e = entry && typeof entry === 'object' ? entry : {};
  const d = isDay(e.d) ? e.d : null;
  const out = { d: today, s: 0, at: nowMs };
  if (!d || d < previousMonthStart(today) || d > addDays(today, DAYS_AHEAD)) {
    return { ...out, x: 'date', ...(d ? { cd: d } : {}) };
  }
  out.d = d;
  const m = e.m == null ? 0 : e.m;
  if (!isInt(m, 0, 1) || !isInt(e.s, 0, 100000)) return { ...out, x: 'shape' };
  const { perNewPass, firmBonus } = STEPS_RULES.memory;
  const cap = perNewPass + m * firmBonus;
  return { ...out, s: Math.min(e.s, cap), ...(m ? { m } : {}) };
}

/**
 * Junta as entradas novas de [log] ao [record] do servidor.
 * Devolve o registro novo (podado) e os meses que ganharam entrada.
 */
/**
 * Entradas de revisão e de Memorizar aceitas por dia: o pagamento já tem
 * teto no mês ([monthTotals]); isto só segura o tamanho do registro (doc
 * de 1 MiB), que chave nova sem fim faria estourar.
 */
const MAX_REVIEW_KEYS_PER_DAY = 30;
const MAX_MEMORY_KEYS_PER_DAY = STEPS_RULES.memory.versesPerDay * 2;

function acceptLog(record, log, { nowMs, index }) {
  const today = brDay(nowMs);
  const next = { ...(record || {}) };
  const months = new Set();
  const perDay = new Map();
  const dayKey = (kind, d) => `${kind}|${d}`;
  for (const [key, e] of Object.entries(next)) {
    const kind = isReviewKey(key) ? 'review' : isMemoryKey(key) ? 'memory' : null;
    if (!kind || !e || typeof e.d !== 'string') continue;
    perDay.set(dayKey(kind, e.d), (perDay.get(dayKey(kind, e.d)) || 0) + 1);
  }
  if (log && typeof log === 'object') {
    let rejected = 0;
    for (const key of Object.keys(log).sort()) {
      if (key in next || isFornalhaKey(key) || isResetKey(key)) continue;
      // Cena que o "Apagar progresso" já tirou (outro aparelho ou backup
      // reenviando o log velho): não volta a contar. Replay depois do
      // reset tem dia novo ou hora de fim (`o`) depois do corte.
      const twin = resetTwin(next, key, log[key]);
      if (twin) continue;
      // Chave absurda nem entra: o registro (doc de 1 MiB) não pode ser
      // inchado por um mapa de lixo até a transação falhar.
      if (key.length > MAX_LOG_KEY) continue;
      const judged = isReviewKey(key)
        ? judgeReview(log[key], { today, nowMs })
        : isMemoryKey(key)
          ? judgeMemory(log[key], { today, nowMs })
          : judgeEntry(key, log[key], { today, index, nowMs });
      if (judged.x && ++rejected > MAX_REJECTED_PER_SAVE) continue;
      const kind = isReviewKey(key) ? 'review' : isMemoryKey(key) ? 'memory' : null;
      if (kind) {
        const k = dayKey(kind, judged.d);
        const cap = kind === 'review' ? MAX_REVIEW_KEYS_PER_DAY : MAX_MEMORY_KEYS_PER_DAY;
        if ((perDay.get(k) || 0) >= cap) continue;
        perDay.set(k, (perDay.get(k) || 0) + 1);
      }
      next[key] = judged;
      if (liveMonth(judged.d.slice(0, 7), nowMs)) months.add(judged.d.slice(0, 7));
    }
  }
  const oldest = addDays(today, -KEEP_DAYS);
  for (const [key, e] of Object.entries(next)) {
    if (!e || typeof e.d !== 'string' || e.d < oldest) delete next[key];
  }
  return { record: next, months: [...months].sort() };
}

/** Modos do pódio, do mais fácil ao mais difícil (ids do banco). */
const MODES = ['semente', 'caminhada', 'profundezas'];

/** Cenas sem modo (trilha sem banco por dificuldade) contam na Observação. */
function modeOf(key) {
  const { mode } = parseKey(key);
  return MODES.includes(mode) ? mode : 'semente';
}

/**
 * Modo principal do mês: o de mais cenas contadas; empate fica com o mais
 * difícil. Nulo sem cena. Cada pessoa disputa um pódio só (o deste modo).
 */
function mainModeOf(modeScenes) {
  let best = null;
  for (const mode of MODES) {
    const n = modeScenes[mode] || 0;
    if (n > 0 && (best == null || n >= modeScenes[best])) best = mode;
  }
  return best;
}

/**
 * Passos e dias de [month]. Cenas: por dia, na ordem em que terminaram, até
 * [dayCap], todas cheias. Os passos saem também por
 * modo (pódio por modo). Dias = dias com cena ou Fornalha, juntando o
 * registro e `missionCompletedOn` (builds antigos não gravam o registro).
 * Prêmio de constância, revisão de erros e Memorizar (de [DAY_RULES_FROM])
 * somam no total e no pódio do modo principal.
 */
function monthTotals(record, completedOn, month) {
  const byDay = {};
  const fornalha = [];
  const reviews = {};
  const memories = {};
  for (const [key, e] of Object.entries(record || {})) {
    if (!e || typeof e.d !== 'string' || !e.d.startsWith(month)) continue;
    if (e.x || isResetKey(key)) continue;
    if (isFornalhaKey(key)) {
      fornalha.push(e);
      continue;
    }
    if (isReviewKey(key)) {
      (reviews[e.d] ||= []).push({ key, at: e.at || 0, c: e.c || 0, s: e.s || 0 });
      continue;
    }
    if (isMemoryKey(key)) {
      (memories[e.d] ||= []).push({ key, at: e.at || 0, s: e.s || 0 });
      continue;
    }
    (byDay[e.d] ||= []).push({
      key, at: e.at || 0, o: e.o || 0, s: e.s || 0, late: e.late === true,
    });
  }
  let steps = 0;
  const modeSteps = {};
  const modeScenes = {};
  const days = new Set();
  const metDays = [];
  for (const [day, list] of Object.entries(byDay)) {
    list.sort((a, b) => a.at - b.at || a.o - b.o || (a.key < b.key ? -1 : 1));
    const counted = list.slice(0, dayCap());
    counted.forEach((e) => {
      const s = e.s;
      const mode = modeOf(e.key);
      steps += s;
      modeSteps[mode] = (modeSteps[mode] || 0) + s;
      modeScenes[mode] = (modeScenes[mode] || 0) + 1;
    });
    // Dia com cena nova = dia de constância (sem meta a escolher). Cena que
    // chegou atrasada paga, mas não faz o dia.
    if (!counted.some((e) => !e.late)) continue;
    days.add(day);
    if (day >= DAY_RULES_FROM) metDays.push(day);
  }
  const mainMode = mainModeOf(modeScenes);
  const toMain = (s) => {
    steps += s;
    if (mainMode) modeSteps[mainMode] = (modeSteps[mainMode] || 0) + s;
  };
  // Fornalha: soma no total e no pódio da pessoa (o modo principal). Não é
  // cena, mas conta dia para o Constante (decisão 2026-12-17: dias com cena
  // ou Fornalha; leitura da Bíblia fica para o Guardião).
  for (const e of fornalha) {
    toMain(e.s || 0);
    if (!e.late) days.add(e.d);
  }
  const prize = constancyPrize(metDays);
  toMain(prize);
  let review = 0;
  for (const [day, list] of Object.entries(reviews)) {
    if (day < DAY_RULES_FROM) continue;
    list.sort((a, b) => a.at - b.at || (a.key < b.key ? -1 : 1));
    let left = STEPS_RULES.review.paidPerDay;
    for (const e of list) {
      const take = Math.min(e.c, left);
      left -= take;
      if (take > 0) review += Math.round((e.s * take) / e.c);
    }
  }
  toMain(review);
  // Memorizar: os primeiros versesPerDay versos do dia, até paidPerDay passos.
  let memory = 0;
  for (const [day, list] of Object.entries(memories)) {
    if (day < DAY_RULES_FROM) continue;
    list.sort((a, b) => a.at - b.at || (a.key < b.key ? -1 : 1));
    const sum = list
      .slice(0, STEPS_RULES.memory.versesPerDay)
      .reduce((n, e) => n + e.s, 0);
    memory += Math.min(sum, STEPS_RULES.memory.paidPerDay);
  }
  toMain(memory);
  for (const day of legacyDays(record, completedOn, month)) days.add(day);
  return { steps, days: days.size, modeSteps, modeScenes, mainMode, prize, review, memory };
}

/**
 * Prêmio de constância de um mês: cada dia com cena nova paga 10 × dias
 * seguidos com cena até ele (dia sem cena zera a conta). Sem teto.
 */
function constancyPrize(metDays) {
  let prize = 0;
  let run = 0;
  let prev = null;
  for (const day of [...metDays].sort()) {
    run = prev != null && addDays(prev, 1) === day ? run + 1 : 1;
    prize += STEPS_RULES.constancy.perDay * run;
    prev = day;
  }
  return prize;
}

/** Entrada da Fornalha no registro: "fornalha:YYYY-MM-DD". */
const FORNALHA_PREFIX = 'fornalha:';
function isFornalhaKey(key) {
  return typeof key === 'string' && key.startsWith(FORNALHA_PREFIX);
}

/** Sessão de revisar erros no registro: "review:YYYY-MM-DD:n". */
const REVIEW_PREFIX = 'review:';
function isReviewKey(key) {
  return typeof key === 'string' && key.startsWith(REVIEW_PREFIX);
}

/** Versículo do Memorizar no registro: "memory:YYYY-MM-DD:n". */
const MEMORY_PREFIX = 'memory:';
function isMemoryKey(key) {
  return typeof key === 'string' && key.startsWith(MEMORY_PREFIX);
}

/**
 * Jogo de antes de um "Apagar progresso": "reset:YYYY-MM-DD:<chave>" =
 * { d, at, k: 'scene'|'fornalha', late?, r: corte }. Não conta nada para
 * a própria pessoa (passos, cenas, dias, pódio); continua valendo como
 * "jogou naquele dia" para quem joga junto (Desafio, Companheiro).
 */
const RESET_PREFIX = 'reset:';
function isResetKey(key) {
  return typeof key === 'string' && key.startsWith(RESET_PREFIX);
}

/** Entrada que é cena (nem Fornalha, nem revisão, nem Memorizar, nem reset). */
function isSceneKey(key) {
  return !isFornalhaKey(key) && !isReviewKey(key) && !isMemoryKey(key) && !isResetKey(key);
}

/** Jogo do dia [e.d] (cena ou Fornalha) no registro, inclusive o de antes de um reset. */
function playedKind(key, e) {
  if (isResetKey(key)) return e.k === 'scene' || e.k === 'fornalha' ? e.k : null;
  if (isFornalhaKey(key)) return 'fornalha';
  return isSceneKey(key) ? 'scene' : null;
}

/** Entrada de reset da mesma cena no mesmo dia, se [entry] é o jogo velho. */
function resetTwin(record, key, entry) {
  const d = entry && typeof entry === 'object' && isDay(entry.d) ? entry.d : null;
  if (!d) return null;
  const twin = record[`${RESET_PREFIX}${d}:${key}`];
  if (!twin || typeof twin !== 'object') return null;
  if (isInt(entry.o, 0, 1e13) && Number.isFinite(twin.r) && entry.o >= twin.r) return null;
  return twin;
}

/**
 * Dias de [month] com cena (sem Fornalha nem revisão), em ordem: a regra do
 * Cordão e do Companheiro do mês. Junta o registro e `missionCompletedOn`.
 */
function sceneDayList(record, completedOn, month) {
  const days = new Set();
  for (const [key, e] of Object.entries(record || {})) {
    if (!e || e.x || typeof e.d !== 'string' || !e.d.startsWith(month)) continue;
    if (playedKind(key, e) !== 'scene' || e.late) continue;
    days.add(e.d);
  }
  for (const d of legacyDays(record, completedOn, month)) days.add(d);
  return [...days].sort();
}

/** Estados de moderação que tiram a pessoa dos placares e do fechamento. */
const OFF_BOARD_STATES = new Set(['banned', 'suspended']);

/** Banido ou suspenso agora (`moderation/{uid}.state`). */
async function offBoards(db, uid) {
  const snap = await db.doc(`moderation/${uid}`).get();
  return snap.exists && OFF_BOARD_STATES.has(snap.get('state'));
}

/**
 * Linha do mês na Caravana (dentro de uma transação). [off]: banido ou
 * suspenso, a linha sai do placar (o registro continua).
 */
function writeMonthRow(tx, db, uid, month, record, completedOn, FieldValue, { off = false } = {}) {
  const ref = db.doc(`caravanScenes/${month}/walkers/${uid}`);
  const scenes = monthScenes(record, completedOn, month);
  const t = monthTotals(record, completedOn, month);
  const sceneDays = sceneDayList(record, completedOn, month);
  // Linha só com dias de antes de um reset fica (zerada): o parceiro cruza
  // esses dias no placar da Companhia.
  if (off || (scenes === 0 && t.steps === 0 && sceneDays.length === 0)) {
    tx.delete(ref);
    return;
  }
  tx.set(ref, {
    scenes,
    steps: t.steps,
    days: t.days,
    modeSteps: t.modeSteps,
    modeScenes: t.modeScenes,
    mainMode: t.mainMode,
    prize: t.prize,
    review: t.review,
    memory: t.memory,
    // Dias com cena: o filtro Companhia cruza os dias dos dois da dupla.
    sceneDays,
    updatedAt: FieldValue.serverTimestamp(),
  });
}

// ---- Índice cena → base de passos ------------------------------------------

const INDEX_TTL_MS = 10 * 60 * 1000;
let indexCache = null;

/** Base de cada cena (`xpReward`/`stepsReward`) dos docs de trilha. */
function stepsFromTrails(trails) {
  const steps = {};
  for (const trail of trails) {
    for (const mod of Array.isArray(trail?.modules) ? trail.modules : []) {
      for (const m of Array.isArray(mod?.missions) ? mod.missions : []) {
        if (!m || typeof m.slug !== 'string') continue;
        const base = m.stepsReward ?? m.xpReward;
        steps[m.slug] = Number.isInteger(base) ? base : DEFAULT_BASE_STEPS;
      }
    }
  }
  return steps;
}

/**
 * Índice { steps: {slug: base}, multipliers: {modo: n} }. Fica em
 * `content_meta/scene_steps`, refeito quando a versão do catálogo muda, e
 * em memória por 10 min (o gatilho roda a cada save de progresso).
 */
async function loadIndex(db, nowMs = Date.now()) {
  if (indexCache && nowMs - indexCache.loadedAt < INDEX_TTL_MS) {
    return indexCache;
  }
  const [catalog, saved, diffs] = await Promise.all([
    db.doc('content_meta/catalog').get(),
    db.doc('content_meta/scene_steps').get(),
    db.collection('content_difficulties').get(),
  ]);
  const version = catalog.data()?.version ?? null;
  const multipliers = {};
  for (const doc of diffs.docs) {
    const d = doc.data() || {};
    const n = d.stepsMultiplier ?? d.xpMultiplier;
    if (typeof n === 'number' && n > 0) multipliers[doc.id] = n;
  }
  let steps = saved.exists ? saved.data().steps : null;
  if (!steps || saved.data().version !== version) {
    const trails = await db.collection('content_trails').select('modules').get();
    steps = stepsFromTrails(trails.docs.map((d) => d.data()));
    await db.doc('content_meta/scene_steps').set({
      version,
      steps,
      builtAt: new Date(nowMs),
    });
  }
  indexCache = { steps, multipliers, loadedAt: nowMs };
  return indexCache;
}

/** Só para testes. */
function resetIndexCache() {
  indexCache = null;
}

/** Só para testes: índice pronto, sem Firestore. */
function setIndexForTest(index) {
  indexCache = index ? { multipliers: {}, ...index, loadedAt: Date.now() } : null;
}

/**
 * Cena do catálogo (índice já carregado por [loadIndex]) ou dia de
 * Caminhada. Sem índice carregado ainda, aceita: quem lê o mapa antigo
 * carrega o índice antes (fechamento, gatilhos, backfill).
 */
function catalogKnows(slug) {
  if (!indexCache) return true;
  return has(indexCache.steps, slug) || isSeasonDaySlug(slug);
}

// ---- Gravação ---------------------------------------------------------------

/**
 * Progresso salvo: aceita as cenas novas do `sceneLog` e regrava os meses
 * afetados em `caravanScenes/{mês}/walkers/{uid}`.
 */
/**
 * "Apagar progresso" no app grava uma marca nova (`progressEpoch`, ms). O
 * registro do servidor só cresce, então sem isto a linha do mês na Caravana
 * (cenas, passos, dias, Fornalha) ficava cheia com a jornada zerada. Tira
 * de [map] o que o servidor aceitou antes de [cutoffMs]. O jogo tirado
 * (cena ou Fornalha) fica como entrada de reset ([RESET_PREFIX]): não conta
 * para a pessoa, mas o parceiro e o adversário não perdem o Desafio nem os
 * dias de Companheiro. [legacy]: o mapa é `sceneSteps.legacy` (slug →
 * { d, at, late? }). Devolve o que fica, as entradas de reset e os meses
 * vivos que perderam entrada.
 */
function dropBeforeReset(map, cutoffMs, nowMs = Date.now(), { legacy = false } = {}) {
  const kept = {};
  const moved = {};
  const months = new Set();
  for (const [key, e] of Object.entries(map && typeof map === 'object' ? map : {})) {
    if (!legacy && isResetKey(key)) {
      kept[key] = e;
      continue;
    }
    if (e && typeof e === 'object' && Number(e.at) >= cutoffMs) {
      kept[key] = e;
      continue;
    }
    const d = e && typeof e.d === 'string' ? e.d : '';
    if (!isDay(d)) continue;
    if (liveMonth(d.slice(0, 7), nowMs)) months.add(d.slice(0, 7));
    const kind = legacy ? 'scene' : playedKind(key, e);
    if (!kind || e.x) continue;
    const name = legacy ? `legacy:${key}` : key;
    moved[`${RESET_PREFIX}${d}:${name}`] = {
      d,
      at: Number.isFinite(e.at) ? e.at : cutoffMs,
      k: kind,
      ...(e.late === true ? { late: true } : {}),
      r: cutoffMs,
    };
  }
  return { kept, moved, months: [...months] };
}

/** Mês com fechamento gravado (`caravanMonths/{mês}`): o reset não mexe nele. */
async function closedMonths(db, months) {
  const out = new Set();
  await Promise.all(months.map(async (m) => {
    if ((await db.doc(`caravanMonths/${m}`).get()).exists) out.add(m);
  }));
  return out;
}

/**
 * [epoch]: marca do último "Apagar progresso" da conta (0 = nunca). Vale
 * uma vez por marca (`users/{uid}/server/progressReset`); marca diferente
 * da aplicada vale de novo (relógio adiantado gravou uma marca no futuro e
 * o reset seguinte, com hora certa, tem marca menor). Corte no menor entre
 * a marca e agora: relógio adiantado não apaga as cenas jogadas depois.
 */
async function syncProgress(db, uid, before, after, FieldValue, nowMs = Date.now(), { epoch = 0 } = {}) {
  const sceneMonths = changedMonths(
    before?.missionCompletedOn,
    after?.missionCompletedOn,
    nowMs,
  );
  const hasNewLog = newLogKeys(before?.sceneLog, after?.sceneLog).length > 0;
  const resetRef = db.doc(`users/${uid}/server/progressReset`);
  let resetPending = false;
  if (Number.isFinite(epoch) && epoch > 0) {
    const done = await resetRef.get();
    resetPending = !done.exists || Number(done.data().epoch) !== epoch;
  }
  if (sceneMonths.length === 0 && !hasNewLog && !resetPending) return { months: [] };

  // Sempre: o mapa antigo (`missionCompletedOn`) só conta cena do catálogo.
  let index = await loadIndex(db, nowMs);
  // Cena publicada há pouco pode não estar no índice em memória: antes de
  // recusar uma cena por slug, recarrega o índice uma vez.
  if (index && newLogKeys(before?.sceneLog, after?.sceneLog).some((k) => (
    isSceneKey(k) && !has(index.steps, parseKey(k).slug) && !isSeasonDaySlug(parseKey(k).slug)
  ))) {
    indexCache = null;
    index = await loadIndex(db, nowMs);
  }
  const recordRef = db.doc(`users/${uid}/server/sceneSteps`);
  const off = await offBoards(db, uid);
  // Reset não reescreve mês já fechado (a meta do mês seguinte lê a soma).
  const today0 = brDay(nowMs);
  const closed = resetPending
    ? await closedMonths(db, [previousMonthStart(today0).slice(0, 7), today0.slice(0, 7)])
    : new Set();
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(recordRef);
    const resetSnap = resetPending ? await tx.get(resetRef) : null;
    let record = snap.exists ? snap.data().scenes || {} : {};
    let oldLegacy = snap.exists ? snap.data().legacy : null;
    const months = new Set(sceneMonths);
    if (resetSnap && !(resetSnap.exists && Number(resetSnap.data().epoch) === epoch)) {
      const cutoff = Math.min(epoch, nowMs);
      const scenes = dropBeforeReset(record, cutoff, nowMs);
      const old = dropBeforeReset(oldLegacy, cutoff, nowMs, { legacy: true });
      record = { ...scenes.kept, ...scenes.moved, ...old.moved };
      oldLegacy = old.kept;
      const today = brDay(nowMs);
      // Linha que veio só do mapa antigo (sem entrada no registro) também
      // é recontada: o mês de agora e o anterior.
      const touched = [
        ...scenes.months,
        ...old.months,
        today.slice(0, 7),
        previousMonthStart(today).slice(0, 7),
      ];
      for (const m of touched) if (!closed.has(m)) months.add(m);
      tx.set(resetRef, { epoch, appliedAt: FieldValue.serverTimestamp() });
    }
    const legacy = acceptLegacy(
      oldLegacy,
      before?.missionCompletedOn,
      after?.missionCompletedOn,
      nowMs,
    );
    if (hasNewLog) {
      const res = acceptLog(record, after.sceneLog, { nowMs, index });
      record = res.record;
      for (const m of res.months) months.add(m);
    }
    tx.set(recordRef, { scenes: record, legacy, updatedAt: FieldValue.serverTimestamp() });
    const completedOn = trustedCompletedOn({ legacy }, after?.missionCompletedOn);
    for (const month of months) {
      writeMonthRow(tx, db, uid, month, record, completedOn, FieldValue, { off });
    }
    return { months: [...months].sort() };
  });
}

module.exports = {
  LATE_DAYS,
  DAYS_AHEAD,
  has,
  knownMode,
  isDay,
  liveMonth,
  dropBeforeReset,
  OFF_BOARD_STATES,
  offBoards,
  DAILY_SCENE_CAP,
  DAY_RULES_FROM,
  dayCap,
  constancyPrize,
  judgeReview,
  judgeMemory,
  REVIEW_PREFIX,
  isReviewKey,
  isMemoryKey,
  isSceneKey,
  isResetKey,
  playedKind,
  scenesByMonth,
  monthScenes,
  changedMonths,
  newLogKeys,
  brDay,
  addDays,
  previousMonthStart,
  parseKey,
  maxSceneSteps,
  maxSceneStepsV2,
  MODE_MULTIPLIERS,
  judgeEntry,
  acceptLog,
  MODES,
  mainModeOf,
  monthTotals,
  FORNALHA_PREFIX,
  isFornalhaKey,
  writeMonthRow,
  sceneDayList,
  legacyCompleted,
  LEGACY_DAY_CAP,
  acceptLegacy,
  trustedCompletedOn,
  isSeasonDaySlug,
  stepsFromTrails,
  loadIndex,
  resetIndexCache,
  setIndexForTest,
  catalogKnows,
  syncProgress,
};
