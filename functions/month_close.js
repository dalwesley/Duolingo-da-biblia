'use strict';

/**
 * Fechamento do mês da Caravana (decidido em 2026-12-17).
 *
 * No dia 2 às 00:05 (Brasília) o servidor fecha o mês anterior: as 24 h de
 * folga deixam quem jogou offline sincronizar. Grava uma vez e congela:
 *
 * - `caravanMonths/{YYYY-MM}`: pódio (3 primeiros em passos; de janeiro de
 *   2027 em diante, um pódio por modo) e os títulos do mês.
 * - `caravanTitles/{uid}`: os títulos de cada pessoa, para o perfil.
 *
 * Títulos: quem tem mais leva, sem mínimo (só precisa de 1). Empate: todos
 * levam. O número vai junto ("Constante · 16 dias").
 * - Constante: dias com cena ou Fornalha.
 * - Guardião: capítulos da Bíblia lidos no mês; o livro é o mais lido.
 * - Companheiro: dupla da Companhia com mais dias em que os dois fizeram
 *   cena; os dois levam.
 * - Desafiante: Desafios concluídos no mês (chegou à cena ou jogou o duelo).
 *
 * O ranking (pódio) mede só cena e Fornalha. Desafio, Cordão e outros
 * bônus ficam fora: favorecem quem tem amigos e são contados no aparelho.
 */

const caravan = require('./caravan');

/** Fonte do pódio muda aqui: antes, só o placar do app tinha passos. */
const SERVER_PODIUM_FROM = '2027-01';

/** Teto de uma cena: Travessia (8 perguntas) toda de primeira, ×2. */
const MAX_SCENE_STEPS = caravan.maxSceneStepsV2('profundezas', 8, 8);

const PODIUM_PLACES = 3;
const MODES = ['semente', 'caminhada', 'profundezas'];
const TITLES = ['constante', 'guardiao', 'companheiro', 'desafiante'];
const BLOCKED_STATES = caravan.OFF_BOARD_STATES;

const MONTH_RE = /^\d{4}-\d{2}$/;

// Meta coletiva (igual a LeagueService.monthSceneGoal no app): até 12/2026,
// pessoas do mês anterior × 12; de 2027-01 em diante, cenas do mês anterior
// + 10%. Sempre em dezenas, nunca abaixo de 60.
const GOAL_SCENES_PER_WALKER = 12;
const GOAL_GROWTH = 0.1;
const GOAL_BY_SCENES_FROM = '2027-01';
const GOAL_FLOOR = 60;

/** Meta de cenas da Caravana em [month]. */
function sceneGoal(month, { lastMonthWalkers = 0, lastMonthScenes = 0 } = {}) {
  const raw =
    month < GOAL_BY_SCENES_FROM
      ? lastMonthWalkers * GOAL_SCENES_PER_WALKER
      : lastMonthScenes * (1 + GOAL_GROWTH);
  return Math.max(GOAL_FLOOR, Math.ceil(raw / 10) * 10);
}

/**
 * Cenas por dia do mês ({ 'YYYY-MM-DD': n }) de uma pessoa: as do registro
 * (teto diário da Caravana) e as que só o app marcou (missionCompletedOn),
 * uma por cena. Fornalha e revisão de erros não são cena.
 */
function dailyScenes(record, completedOn, month) {
  const byDay = {};
  const seen = new Set();
  for (const [key, e] of Object.entries(record || {})) {
    if (!e || e.x || typeof e.d !== 'string' || !e.d.startsWith(month)) continue;
    if (!caravan.isSceneKey(key)) continue;
    seen.add(caravan.parseKey(key).slug);
    byDay[e.d] = Math.min((byDay[e.d] || 0) + 1, caravan.dayCap(e.d));
  }
  // Só cenas de antes do registro (builds antigos): depois dele, cena sem
  // entrada é dia da Caminhada já contado ou cena ligada (caravan.js).
  for (const [slug, day] of caravan.legacyCompleted(record, completedOn, month)) {
    if (seen.has(slug)) continue;
    byDay[day] = Math.min((byDay[day] || 0) + 1, caravan.dayCap(day));
  }
  return byDay;
}

/**
 * O caminho da Caravana no mês: cenas por dia (índice 0 = dia 1), total,
 * meta e o dia em que a meta foi batida (null se não foi).
 */
function journeyOf(month, people, goal) {
  const [y, m] = month.split('-').map(Number);
  const length = new Date(Date.UTC(y, m, 0)).getUTCDate();
  const daily = new Array(length).fill(0);
  for (const p of people.values()) {
    for (const [day, n] of Object.entries(dailyScenes(p.record, p.completedOn, month))) {
      const i = Number(day.slice(8, 10)) - 1;
      if (i >= 0 && i < length) daily[i] += n;
    }
  }
  let sum = 0;
  let goalDay = null;
  daily.forEach((n, i) => {
    sum += n;
    if (goalDay == null && goal > 0 && sum >= goal) goalDay = i + 1;
  });
  return { scenes: sum, daily, goal: goal || 0, goalDay };
}

/** Mês ("YYYY-MM") anterior a [month]. */
function previousMonth(month) {
  return caravan.previousMonthStart(`${month}-01`).slice(0, 7);
}

/** Mês a fechar agora: o anterior ao mês de hoje em Brasília. */
function monthToSettle(nowMs) {
  return previousMonth(caravan.brDay(nowMs).slice(0, 7));
}

/**
 * Quem tem mais. [entries] = [{ uid, value, ...extra }]. Devolve
 * `{ value, winners }` com todos os empatados no topo, ou null se ninguém
 * passou de 0.
 */
function topOf(entries) {
  let best = 0;
  for (const e of entries) if (e.value > best) best = e.value;
  if (best < 1) return null;
  return { value: best, winners: entries.filter((e) => e.value === best) };
}

/**
 * Pódio: os [PODIUM_PLACES] primeiros lugares por passos. Empate divide o
 * lugar (dois em 1º, o próximo é 3º).
 */
function podiumOf(entries) {
  const sorted = entries
    .filter((e) => e.steps > 0)
    .sort((a, b) => b.steps - a.steps || (a.name || '').localeCompare(b.name || ''));
  const out = [];
  let place = 0;
  let last = null;
  sorted.forEach((e, i) => {
    if (e.steps !== last) {
      place = i + 1;
      last = e.steps;
    }
    if (place <= PODIUM_PLACES) out.push({ ...e, place });
  });
  return out;
}

/** Dias do mês com cena (sem Fornalha): a regra do Cordão. */
function sceneDays(record, completedOn, month) {
  return new Set(caravan.sceneDayList(record, completedOn, month));
}

/** Passos da Fornalha no mês (o servidor corrige e grava no registro). */
function fornalhaSteps(record, month) {
  let s = 0;
  for (const [key, e] of Object.entries(record || {})) {
    if (!caravan.isFornalhaKey(key) || !e || typeof e.d !== 'string') continue;
    if (e.d.startsWith(month)) s += e.s || 0;
  }
  return s;
}

/** Capítulos por livro (sigla minúscula, igual a `bibleChapterKey` do app). */
const BIBLE_CHAPTERS = require('./bible_chapters.json');

/**
 * Trava contra o impossível na leitura: capítulos atentos que contam por
 * dia (o app exige um tempo mínimo por capítulo; o plano mais rápido pede
 * ~13 por dia).
 */
const READ_DAY_CAP = 40;

/** Livro de uma chave "abrev:capítulo" que existe na Bíblia; null se não. */
function chapterBook(key) {
  const m = /^([^:]+):(\d{1,3})$/.exec(String(key));
  if (!m) return null;
  const total = Object.prototype.hasOwnProperty.call(BIBLE_CHAPTERS, m[1]) ? BIBLE_CHAPTERS[m[1]] : null;
  const n = Number(m[2]);
  return Number.isInteger(total) && n >= 1 && n <= total ? m[1] : null;
}

/**
 * Capítulos lidos no mês e o livro mais lido. Chave `abrev:capítulo` →
 * dia da última leitura atenta.
 */
function readingOf(readOn, month) {
  const perBook = {};
  const perDay = {};
  let chapters = 0;
  // Ordem fixa: o teto do dia corta sempre os mesmos capítulos.
  for (const key of Object.keys(readOn || {}).sort()) {
    const day = readOn[key];
    if (!caravan.isDay(day) || !day.startsWith(month)) continue;
    // Só capítulo que existe ("gn:1".."ap:22"): o mapa é escrito pelo app.
    const book = chapterBook(key);
    if (!book) continue;
    if ((perDay[day] || 0) >= READ_DAY_CAP) continue;
    perDay[day] = (perDay[day] || 0) + 1;
    chapters++;
    perBook[book] = (perBook[book] || 0) + 1;
  }
  let book = null;
  for (const [b, n] of Object.entries(perBook)) {
    if (book === null || n > perBook[book] || (n === perBook[book] && b < book)) book = b;
  }
  return { chapters, book };
}

// ---- Registro de leitura do servidor ---------------------------------------
//
// O mapa `bibleChapterReadOn` (capítulo → dia) é escrito pelo app. Sem
// registro, quem gravasse a Bíblia toda espalhada em dias passados no fim do
// mês levava o Guardião. Como as cenas (caravan.js LATE_DAYS), o servidor
// guarda quando viu cada capítulo de cada mês (`users/{uid}/server/readLog`,
// chave "capítulo|AAAA-MM"): chegado mais de LATE_DAYS dias depois do dia
// marcado, fica `late` e não conta.

/** Chave do registro de leitura: "gn:1|2026-12". */
function readLogKey(chapter, month) {
  return `${chapter}|${month}`;
}

/**
 * Junta ao [log] as mudanças de leitura entre [before] e [after] (mapas
 * capítulo → dia). Capítulo marcado ou com dia novo entra com a hora de
 * agora (primeira vez no mês fica; repetir não muda). Dia novo no mesmo mês
 * troca a entrada. Dia novo em outro mês (releitura no dia 1º) não mexe no
 * mês antigo: cada mês conta a sua leitura. Capítulo desmarcado fica com
 * `off` (não conta): voltando com o mesmo dia (aparelho desatualizado que
 * regravou o mapa sem ele), volta a contar sem virar atraso. Devolve o log
 * novo (podado: só mês anterior em diante) e os meses que mudaram.
 */
function acceptReads(log, before, after, nowMs) {
  const today = caravan.brDay(nowMs);
  const minDay = caravan.previousMonthStart(today);
  const maxDay = caravan.addDays(today, caravan.DAYS_AHEAD);
  const next = { ...(log || {}) };
  const months = new Set();
  const b = before && typeof before === 'object' ? before : {};
  const a = after && typeof after === 'object' ? after : {};
  for (const key of new Set([...Object.keys(b), ...Object.keys(a)])) {
    if (b[key] === a[key] || !chapterBook(key)) continue;
    const old = b[key];
    const raw = a[key];
    const d = caravan.isDay(raw) && raw >= minDay && raw <= maxDay ? raw : null;
    if (caravan.isDay(old)) {
      const k = readLogKey(key, old.slice(0, 7));
      const e = caravan.has(next, k) ? next[k] : null;
      if (e && e.d === old && !e.off) {
        if (!caravan.isDay(raw)) {
          next[k] = { ...e, off: true };
          months.add(old.slice(0, 7));
        } else if (d && d.slice(0, 7) === old.slice(0, 7)) {
          delete next[k];
          months.add(old.slice(0, 7));
        }
      }
    }
    if (!d) continue;
    const k = readLogKey(key, d.slice(0, 7));
    const cur = caravan.has(next, k) ? next[k] : null;
    if (cur && !cur.off) continue;
    if (cur && cur.d === d) {
      const { off: _off, ...rest } = cur;
      next[k] = rest;
      months.add(d.slice(0, 7));
      continue;
    }
    const entry = { d, at: nowMs };
    if (d < caravan.addDays(today, -caravan.LATE_DAYS)) entry.late = true;
    next[k] = entry;
    months.add(d.slice(0, 7));
  }
  const minMonth = minDay.slice(0, 7);
  for (const k of Object.keys(next)) {
    const month = k.slice(k.lastIndexOf('|') + 1);
    if (month < minMonth) delete next[k];
  }
  return { log: next, months: [...months].filter((m) => caravan.liveMonth(m, nowMs)).sort() };
}

/** Mapa capítulo → dia de [month] no registro (só o que chegou a tempo). */
function readMapOf(log, month) {
  const out = {};
  for (const [k, e] of Object.entries(log || {})) {
    const at = k.lastIndexOf('|');
    if (at <= 0 || k.slice(at + 1) !== month) continue;
    if (!e || e.late || e.off || !caravan.isDay(e.d)) continue;
    out[k.slice(0, at)] = e.d;
  }
  return out;
}

/** Leitura de [month] pelo registro do servidor ([readingOf] do mapa). */
function readingFromLog(log, month) {
  return readingOf(readMapOf(log, month), month);
}

/** Status de desafio que já foi aceito (convite pendente ou recusado não vale). */
const ACCEPTED = new Set(['active', 'settled']);

/** Dia ("YYYY-MM-DD") em que o desafio vale: o da Fornalha ou o do `DoneAt`
 * dentro da semana do desafio, segunda a domingo (relógio do aparelho fora
 * dela não conta; a segunda seguinte já é outra semana). */
function challengeDay(c, done) {
  if (c.kind === 'fornalha') return caravan.isDay(c.fornalhaDay) ? c.fornalhaDay : null;
  // `DoneAt` e `weekStart` o aparelho escreve: só dia que existe.
  const day = typeof done === 'string' && caravan.isDay(done.slice(0, 10)) ? done.slice(0, 10) : null;
  const rawStart = typeof c.weekStart === 'string' ? c.weekStart.slice(0, 10) : null;
  const start = caravan.isDay(rawStart) ? rawStart : null;
  if (rawStart && !start) return null;
  if (!day || !start) return day && !start ? day : null;
  const end = new Date(Date.parse(`${start}T12:00:00Z`) + 6 * 86400000).toISOString().slice(0, 10);
  return day >= start && day <= end ? day : null;
}

/**
 * Dias de [month] em que a pessoa jogou de verdade, pelo que o servidor
 * guardou: `scene` = dias com cena (registro, mesmo chegada atrasada, e
 * builds antigos sem registro); `fornalha` = dias com entrega corrigida.
 * É o que prova um Desafio: o `DoneAt` do desafio o aparelho escreve.
 */
function playedDays(record, completedOn, month) {
  const scene = new Set();
  const fornalha = new Set();
  for (const [key, e] of Object.entries(record || {})) {
    if (!e || e.x || !caravan.isDay(e.d) || !e.d.startsWith(month)) continue;
    // Jogo de antes de um "Apagar progresso" também: o Desafio é dos dois.
    const kind = caravan.playedKind(key, e);
    if (kind === 'fornalha') fornalha.add(e.d);
    else if (kind === 'scene') scene.add(e.d);
  }
  for (const [, day] of caravan.legacyCompleted(record, completedOn, month)) scene.add(day);
  return { scene, fornalha };
}

/**
 * [playedDays] de [month] e dos meses vizinhos: o Desafio da semana que
 * vira o mês tem um lado num mês e o outro no seguinte.
 */
function playedAround(record, completedOn, month) {
  const scene = new Set();
  const fornalha = new Set();
  const [y, m] = month.split('-').map(Number);
  const next = m === 12 ? `${y + 1}-01` : `${y}-${String(m + 1).padStart(2, '0')}`;
  for (const mm of [previousMonth(month), month, next]) {
    const p = playedDays(record, completedOn, mm);
    for (const d of p.scene) scene.add(d);
    for (const d of p.fornalha) fornalha.add(d);
  }
  return { scene, fornalha };
}

/** Segunda-feira ("YYYY-MM-DD") da semana de [day]. */
function mondayOfDay(day) {
  const t = Date.parse(`${day}T12:00:00Z`);
  if (!Number.isFinite(t)) return null;
  const back = (new Date(t).getUTCDay() + 6) % 7;
  return new Date(t - back * 86400000).toISOString().slice(0, 10);
}

/**
 * Dia em que [side] concluiu o Desafio [c], se o servidor viu o jogo: dia
 * válido do `DoneAt` ([challengeDay]), nunca antes de o Desafio existir
 * (`createdMs`, a hora de criação que o Firestore guarda; o aparelho não
 * escreve) nem depois da semana dele, e com jogo no registro naquele dia
 * (cena para Desafio de cenas, Fornalha corrigida para Desafio Fornalha).
 */
function sideDay(c, side, playedOf) {
  const uid = c[`${side}Id`];
  const done = c[`${side}DoneAt`];
  if (!uid || !done) return null;
  const day = challengeDay(c, done);
  if (!day) return null;
  const fornalha = c.kind === 'fornalha';
  if (!fornalha && Number.isFinite(c.createdMs)) {
    const created = caravan.brDay(c.createdMs);
    // Um dia de folga para cada lado do fuso do aparelho (o app escreve o
    // dia local): atrás de Brasília o dia local é o de antes; à frente, a
    // segunda local pode ser domingo em Brasília (semana do dia seguinte).
    if (day < caravan.addDays(created, -1)) return null;
    if (day > caravan.addDays(mondayOfDay(caravan.addDays(created, 1)), 6)) return null;
  }
  // Conta apagada: o servidor guardou o dia conferido no Desafio antes de
  // o registro sumir (account.settleCornersOfDeleted).
  const kept = c[`${side}ServerDay`];
  if (typeof kept === 'string' && kept) return kept === day ? day : null;
  const played = playedOf?.(uid);
  if (!played || !(fornalha ? played.fornalha : played.scene).has(day)) return null;
  return day;
}

/**
 * Desafios aceitos que cada pessoa concluiu no mês. Concluído = os dois
 * lados jogaram ([sideDay]): conta nova sem jogo não serve de adversário.
 * [playedOf](uid) = [playedDays] dela; sem dados (null, banido, conta
 * apagada), o lado não conta. Com a mesma pessoa vale 1 Desafio por semana
 * (cenas) e 1 por dia (Fornalha): repetir o par não faz o Desafiante.
 */
function challengesDone(corners, month, playedOf) {
  const seen = {};
  for (const c of corners) {
    if (!ACCEPTED.has(c.status)) continue;
    const fornalha = c.kind === 'fornalha';
    const days = {
      challenger: sideDay(c, 'challenger', playedOf),
      opponent: sideDay(c, 'opponent', playedOf),
    };
    if (!days.challenger || !days.opponent) continue;
    // Concluído no dia do segundo lado: vale para os dois no mês desse
    // dia. Semana que vira o mês (um joga dia 30, o outro dia 2) conta no
    // mês seguinte para ambos; o fechamento do mês anterior já não via o
    // Desafio concluído.
    const doneDay = days.challenger > days.opponent ? days.challenger : days.opponent;
    if (doneDay.slice(0, 7) !== month) continue;
    for (const side of ['challenger', 'opponent']) {
      const uid = c[`${side}Id`];
      const other = c[side === 'challenger' ? 'opponentId' : 'challengerId'];
      const day = days[side];
      const key = `${other || ''}|${fornalha ? `f${day}` : `s${mondayOfDay(day)}`}`;
      (seen[uid] ||= new Set()).add(key);
    }
  }
  const count = {};
  for (const [uid, keys] of Object.entries(seen)) count[uid] = keys.size;
  return count;
}

/**
 * Desafio [c] pode valer em [month]: aceito e com o dia (Fornalha) ou a
 * semana (cenas) perto do mês — mesma janela de [loadCorners].
 */
function cornerCanCount(c, month) {
  if (!c || !ACCEPTED.has(c.status)) return false;
  const day = c.kind === 'fornalha' ? c.fornalhaDay : c.weekStart;
  // Desafio de cenas antigo sem semana: não dá para filtrar, segue.
  if (c.kind !== 'fornalha' && day == null) return true;
  if (typeof day !== 'string') return false;
  const d = day.slice(0, 10);
  if (!caravan.isDay(d)) return false;
  const from = c.kind === 'fornalha' ? `${month}-01` : caravan.addDays(`${month}-01`, -9);
  return d >= from && d <= `${month}-31`;
}

/** Desafio lido do Firestore, com a hora de criação do próprio servidor. */
function cornerOf(doc) {
  const created = doc.createTime;
  return {
    ...doc.data(),
    createdMs: created && typeof created.toMillis === 'function' ? created.toMillis() : null,
  };
}

/** Dupla viva em algum dia do mês (não acabou antes de ele começar). */
function pairActiveIn(company, month) {
  const end = company.endedAt;
  if (!end) return true;
  const ms = typeof end.toMillis === 'function' ? end.toMillis() : Date.parse(end);
  if (!Number.isFinite(ms)) return true;
  return caravan.brDay(ms) >= `${month}-01`;
}

/** Dia de Brasília de um Timestamp / ISO / millis; null se não der. */
function brDayOfTime(v) {
  if (v == null) return null;
  let ms = null;
  if (typeof v.toMillis === 'function') ms = v.toMillis();
  else if (typeof v === 'number') ms = v;
  else if (typeof v === 'string') ms = Date.parse(v);
  return Number.isFinite(ms) ? caravan.brDay(ms) : null;
}

/**
 * Período da dupla, dias de Brasília inclusive: do dia em que o par entrou
 * (`guestJoinedAt`; sem ele, `createdAt` da Companhia) ao dia em que acabou
 * (`endedAt`). null = sem limite daquele lado.
 */
function pairWindow(company) {
  return {
    from: brDayOfTime(company?.guestJoinedAt) || brDayOfTime(company?.createdAt),
    to: brDayOfTime(company?.endedAt),
  };
}

/**
 * Dias em que os dois fizeram cena ([daysA] ∩ [daysB]) dentro do período de
 * alguma das Companhias da dupla ([companies]: a mesma dupla pode ter
 * refeito a Companhia com outro código). Antes de entrar e depois de sair
 * não conta.
 */
function pairTogetherDays(companies, daysA, daysB) {
  const windows = (companies || []).map(pairWindow);
  if (!windows.length) return 0;
  const other = daysB instanceof Set ? daysB : new Set(daysB || []);
  let n = 0;
  for (const d of daysA || []) {
    if (!other.has(d)) continue;
    if (windows.some((w) => (!w.from || d >= w.from) && (!w.to || d <= w.to))) n++;
  }
  return n;
}

/**
 * Monta o fechamento a partir de dados já lidos. Puro (testável).
 *
 * people: Map uid → { name, photo, portrait, record, completedOn, readOn, bibleHidden }
 * leagueRows: [{ uid, steps }] (placar do app; pódio antes de 2027-01)
 * companies: [{ hostId, guestId, guestJoinedAt, createdAt, endedAt }]
 * corners: [{ challengerId, opponentId, challengerDoneAt, opponentDoneAt }]
 * goal: meta coletiva de cenas do mês (sceneGoal)
 */
function buildClose(month, { people: input, leagueRows = [], companies = [], corners = [], goal = 0 }) {
  // Cópia: quem sai do mês (dado que quebra a conta) não some da entrada.
  const people = new Map(input);
  const nameOf = (uid) => people.get(uid)?.name || null;
  // Rosto no fechamento: a foto do perfil ou o estilo de retrato, como
  // estavam no dia (o app desenha a letra/retrato sem foto).
  const faceOf = (uid) => {
    const p = people.get(uid);
    return {
      ...(p?.photo ? { photo: p.photo } : {}),
      ...(p?.portrait ? { portrait: p.portrait } : {}),
    };
  };
  const days = [];
  const reading = [];
  const scenesBy = new Map();
  const totals = new Map();
  const legacyBy = new Map();
  const playedBy = new Map();
  // Dado estranho de uma pessoa não derruba o fechamento de todos: ela
  // fica de fora do mês (e o erro vai para o log).
  const skipped = [];
  for (const [uid, p] of input) {
    try {
      const t = caravan.monthTotals(p.record, p.completedOn, month);
      const scenes = sceneDays(p.record, p.completedOn, month);
      const r = readingOf(p.readOn, month);
      const legacy = caravan.legacyCompleted(p.record, p.completedOn, month).length;
      const played = playedAround(p.record, p.completedOn, month);
      totals.set(uid, t);
      days.push({ uid, value: t.days });
      scenesBy.set(uid, scenes);
      legacyBy.set(uid, legacy);
      playedBy.set(uid, played);
      reading.push({ uid, value: r.chapters, book: r.book, hidden: p.bibleHidden === true });
    } catch (e) {
      skipped.push(uid);
      people.delete(uid);
      console.warn('fechamento: pessoa fora do mês', { uid, error: e && e.message });
    }
  }

  // Pódio
  let podium;
  if (month < SERVER_PODIUM_FROM) {
    // Dezembro/2026: só 1.0.52+ grava o registro no servidor. Vale o placar
    // do app, com o teto do que o mês pode render: os passos que o servidor
    // já conferiu (cenas do registro e Fornalha) e, para cena sem registro
    // (builds antigos), o teto de uma cena.
    const rows = [];
    for (const row of leagueRows) {
      const p = people.get(row.uid);
      if (!p) continue;
      const cap = totals.get(row.uid).steps + legacyBy.get(row.uid) * MAX_SCENE_STEPS;
      const steps = Math.min(Math.max(0, Math.round(row.steps || 0)), cap);
      rows.push({ uid: row.uid, name: nameOf(row.uid), ...faceOf(row.uid), steps });
    }
    podium = { all: podiumOf(rows) };
  } else {
    // Um pódio por modo: cada pessoa no do seu modo principal.
    podium = {};
    for (const mode of MODES) {
      const rows = [];
      for (const [uid, t] of totals) {
        if (t.mainMode !== mode) continue;
        rows.push({ uid, name: nameOf(uid), ...faceOf(uid), steps: t.modeSteps[mode] || 0 });
      }
      podium[mode] = podiumOf(rows);
    }
  }

  // Companheiro: dias em que os dois fizeram cena, só dentro do período da
  // dupla (de quando o par entrou até o fim). A mesma dupla pode ter refeito
  // a Companhia (código novo): uma linha só, somando os períodos.
  const pairs = [];
  const byPair = new Map();
  for (const c of companies) {
    const a = c.hostId;
    const b = c.guestId;
    if (!a || !b || a === b || !people.has(a) || !people.has(b)) continue;
    if (!pairActiveIn(c, month)) continue;
    const key = [a, b].sort().join('|');
    if (!byPair.has(key)) byPair.set(key, { members: [a, b], companies: [] });
    byPair.get(key).companies.push(c);
  }
  for (const [key, { members: [a, b], companies: list }] of byPair) {
    const together = pairTogetherDays(list, scenesBy.get(a), scenesBy.get(b));
    pairs.push({ uid: key, value: together, members: [a, b] });
  }

  const playedOf = (uid) => playedBy.get(uid) || null;
  const done = challengesDone(corners, month, playedOf);
  const challenges = [...people.keys()].map((uid) => ({ uid, value: done[uid] || 0 }));

  const withName = (e) => ({ uid: e.uid, name: nameOf(e.uid), ...faceOf(e.uid) });
  const titles = {};
  const constante = topOf(days);
  if (constante) titles.constante = { value: constante.value, winners: constante.winners.map(withName) };
  const guardiao = topOf(reading);
  if (guardiao) {
    titles.guardiao = {
      value: guardiao.value,
      // Quem escondeu a Bíblia no perfil: o app mostra o título sem número
      // nem livro.
      winners: guardiao.winners.map((e) => ({ ...withName(e), book: e.book, hidden: e.hidden })),
    };
  }
  const companheiro = topOf(pairs);
  if (companheiro) {
    titles.companheiro = {
      value: companheiro.value,
        // O Firestore não grava lista dentro de lista: cada dupla é um mapa.
      pairs: companheiro.winners.map((e) => ({ members: e.members.map((uid) => withName({ uid })) })),
    };
  }
  const desafiante = topOf(challenges);
  if (desafiante) titles.desafiante = { value: desafiante.value, winners: desafiante.winners.map(withName) };

  const walkers = days.filter((e) => e.value > 0).length;
  const journey = journeyOf(month, people, goal);
  return {
    month,
    podium,
    titles,
    walkers,
    journey,
    winnerIds: winnerIdsOf({ podium, titles }),
    ...(skipped.length ? { skipped } : {}),
  };
}

/** As duas pessoas de uma dupla do Companheiro ({members}; lista antiga). */
function pairMembers(pair) {
  if (Array.isArray(pair)) return pair;
  return Array.isArray(pair?.members) ? pair.members : [];
}

/** Todos os uids premiados (pódio + títulos). */
function winnerIdsOf({ podium, titles }) {
  const ids = new Set();
  for (const list of Object.values(podium || {})) for (const e of list) ids.add(e.uid);
  for (const t of Object.values(titles || {})) {
    for (const w of t.winners || []) ids.add(w.uid);
    for (const pair of t.pairs || []) for (const w of pairMembers(pair)) ids.add(w.uid);
  }
  return [...ids].sort();
}

/**
 * O que cada pessoa ganhou: [{ m, t, v, place?, mode?, book?, hidden? }].
 * `t` = podium | constante | guardiao | companheiro | desafiante.
 */
function awardsByUid(close) {
  const out = new Map();
  const add = (uid, award) => {
    if (!out.has(uid)) out.set(uid, []);
    out.get(uid).push({ m: close.month, ...award });
  };
  for (const [mode, list] of Object.entries(close.podium)) {
    for (const e of list) {
      add(e.uid, { t: 'podium', v: e.steps, place: e.place, ...(mode === 'all' ? {} : { mode }) });
    }
  }
  const { constante, guardiao, companheiro, desafiante } = close.titles;
  for (const w of constante?.winners || []) add(w.uid, { t: 'constante', v: constante.value });
  for (const w of guardiao?.winners || []) {
    add(w.uid, { t: 'guardiao', v: guardiao.value, book: w.book, hidden: w.hidden === true });
  }
  for (const pair of companheiro?.pairs || []) {
    const members = pairMembers(pair);
    for (const w of members) {
      const partner = members.find((o) => o.uid !== w.uid);
      add(w.uid, { t: 'companheiro', v: companheiro.value, with: partner?.uid || null });
    }
  }
  for (const w of desafiante?.winners || []) add(w.uid, { t: 'desafiante', v: desafiante.value });
  return out;
}

// ---- Leitura e gravação -----------------------------------------------------

async function getAllDocs(db, refs, fieldMask) {
  const out = [];
  for (let i = 0; i < refs.length; i += 200) {
    const chunk = refs.slice(i, i + 200);
    if (!chunk.length) continue;
    out.push(...(await (fieldMask ? db.getAll(...chunk, { fieldMask }) : db.getAll(...chunk))));
  }
  return out;
}

const COMPANY_FIELDS = ['hostId', 'guestId', 'guestJoinedAt', 'createdAt', 'endedAt'];
const CORNER_FIELDS = [
  'status', 'kind', 'fornalhaDay', 'weekStart',
  'challengerId', 'opponentId', 'challengerDoneAt', 'opponentDoneAt',
  'challengerServerDay', 'opponentServerDay',
];

/** Lê tudo o que o fechamento de [month] precisa. */
async function loadInputs(db, month) {
  // Índice do catálogo: o mapa antigo de cenas só conta cena que existe.
  await caravan.loadIndex(db);
  // Só os campos usados: doc inchado (o dono grava o próprio perfil) não
  // pesa no fechamento.
  const users = await db
    .collection('users')
    .select('userName', 'photoUrl', 'portraitStyle', 'caravanProfilePrefs.bible', 'settings.portraitStyle')
    .get();
  const uids = users.docs.map((d) => d.id);
  const [privs, records, states, readLogs] = await Promise.all([
    getAllDocs(
      db,
      uids.map((uid) => db.doc(`users/${uid}/private/data`)),
      ['missionCompletedOn', 'bibleChapterReadOn', 'settings.language', 'settings.notifications'],
    ),
    getAllDocs(db, uids.map((uid) => db.doc(`users/${uid}/server/sceneSteps`)), ['scenes', 'legacy']),
    getAllDocs(db, uids.map((uid) => db.doc(`moderation/${uid}`)), ['state']),
    getAllDocs(db, uids.map((uid) => db.doc(`users/${uid}/server/readLog`)), ['chapters']),
  ]);
  const people = new Map();
  users.docs.forEach((doc, i) => {
    if (BLOCKED_STATES.has(states[i].data()?.state)) return;
    const pub = doc.data() || {};
    const priv = privs[i].data() || {};
    people.set(doc.id, {
      name: typeof pub.userName === 'string' ? pub.userName.trim() || null : null,
      record: records[i].data()?.scenes || {},
      completedOn: caravan.trustedCompletedOn(records[i].data(), priv.missionCompletedOn || {}),
      // Leitura pelo registro do servidor; sem registro (conta que não
      // mexeu na leitura desde o registro existir), o mapa do app.
      readOn: readLogs[i].exists
        ? readMapOf(readLogs[i].data()?.chapters, month)
        : priv.bibleChapterReadOn || {},
      bibleHidden: pub.caravanProfilePrefs?.bible === false,
      photo: typeof pub.photoUrl === 'string' ? pub.photoUrl.trim() || null : null,
      portrait:
        (typeof pub.portraitStyle === 'string' && pub.portraitStyle) ||
        (typeof pub.settings?.portraitStyle === 'string' && pub.settings.portraitStyle) ||
        null,
      lang: priv.settings?.language,
      notifications: priv.settings?.notifications !== false,
    });
  });

  let leagueRows = [];
  if (month < SERVER_PODIUM_FROM) {
    const snap = await db.collection(`monthlyLeagues/${month}/players`).select('steps', 'xp').get();
    leagueRows = snap.docs.map((d) => ({ uid: d.id, steps: d.data().steps ?? d.data().xp ?? 0 }));
  }
  // Só Companhia com parceiro conta (a vazia não forma dupla), e só os
  // campos do período da dupla.
  const companies = (
    await db
      .collection('companies')
      .where('guestId', '!=', null)
      .select(...COMPANY_FIELDS)
      .get()
  ).docs.map((d) => d.data());
  const corners = await loadCorners(db, month);
  const goal = await loadGoal(db, month);
  return { people, leagueRows, companies, corners, goal };
}

/**
 * Desafios que podem valer em [month]. Cenas: semanas que começam perto do
 * mês. Fornalha: pelo dia jogado (`weekStart` é a segunda de quem criou, e
 * o convite nasce até 3 dias antes: o do dia 1 pode ter a semana de 8 dias
 * antes do mês).
 */
async function loadCorners(db, month) {
  const from = caravan.addDays(`${month}-01`, -9);
  const [byWeek, byDay] = await Promise.all([
    db
      .collection('corners')
      .where('weekStart', '>=', from)
      .where('weekStart', '<=', `${month}-31`)
      .select(...CORNER_FIELDS)
      .get(),
    db.collection('corners')
      .where('fornalhaDay', '>=', `${month}-01`)
      .where('fornalhaDay', '<=', `${month}-31`)
      .select(...CORNER_FIELDS)
      .get(),
  ]);
  const out = new Map();
  for (const d of [...byWeek.docs, ...byDay.docs]) out.set(d.id, cornerOf(d));
  return [...out.values()];
}

/** Meta coletiva de [month], lida como o app lê (fetchCaravanGoal). */
async function loadGoal(db, month) {
  const prev = previousMonth(month);
  const [players, walkers] = await Promise.all([
    db.collection(`monthlyLeagues/${prev}/players`).where('xp', '>', 0).count().get(),
    db.collection(`caravanScenes/${prev}/walkers`).get(),
  ]);
  const lastMonthScenes = walkers.docs.reduce((sum, d) => sum + (d.data().scenes || 0), 0);
  return sceneGoal(month, { lastMonthWalkers: players.data().count || 0, lastMonthScenes });
}

/**
 * Fecha [month]. Já fechado: não mexe (congelado), salvo [force].
 * [apply] false: só calcula (simulação), nada é gravado.
 */
async function settleMonth(db, FieldValue, month, { apply = true, force = false } = {}) {
  if (!MONTH_RE.test(month)) throw new Error(`mês inválido: ${month}`);
  const ref = db.doc(`caravanMonths/${month}`);
  const existing = await ref.get();
  if (existing.exists && !force) return { skipped: true, close: existing.data() };

  const inputs = await loadInputs(db, month);
  const close = buildClose(month, inputs);
  if (!apply) return { skipped: false, close, inputs };

  const batch = db.batch();
  batch.set(ref, { ...close, settledAt: FieldValue.serverTimestamp() });
  for (const [uid, awards] of awardsByUid(close)) {
    const titleRef = db.doc(`caravanTitles/${uid}`);
    const prev = (await titleRef.get()).data()?.titles || [];
    // Refazer o mês (force) troca as entradas dele, sem duplicar.
    const kept = prev.filter((a) => a.m !== month);
    batch.set(titleRef, { titles: [...kept, ...awards], updatedAt: FieldValue.serverTimestamp() });
  }
  await batch.commit();
  return { skipped: false, close, inputs };
}

// ---- Push -------------------------------------------------------------------

const MONTH_NAMES = {
  pt: ['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'],
  en: ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'],
  es: ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'],
};

const TITLE_NAMES = {
  pt: { podium: 'Pódio', constante: 'Constante', guardiao: 'Guardião', companheiro: 'Companheiro', desafiante: 'Desafiante' },
  en: { podium: 'Podium', constante: 'Steadfast', guardiao: 'Keeper', companheiro: 'Companion', desafiante: 'Challenger' },
  es: { podium: 'Podio', constante: 'Constante', guardiao: 'Guardián', companheiro: 'Compañero', desafiante: 'Desafiante' },
};

/** Texto do push para quem ganhou algo no mês. */
function winnerCopy(month, awards, lang) {
  const l = MONTH_NAMES[lang] ? lang : 'pt';
  const monthName = MONTH_NAMES[l][Number(month.slice(5, 7)) - 1];
  const names = [...new Set(awards.map((a) => TITLE_NAMES[l][a.t]))].join(' · ');
  return {
    pt: { title: `A Caravana de ${monthName} fechou`, body: `Você ficou com: ${names}. Veja no app.` },
    en: { title: `The ${monthName} Caravan closed`, body: `You earned: ${names}. See it in the app.` },
    es: { title: `La Caravana de ${monthName} cerró`, body: `Te quedaste con: ${names}. Míralo en la app.` },
  }[l];
}

module.exports = {
  ACCEPTED,
  SERVER_PODIUM_FROM,
  MAX_SCENE_STEPS,
  TITLES,
  previousMonth,
  monthToSettle,
  topOf,
  podiumOf,
  sceneDays,
  fornalhaSteps,
  readingOf,
  readLogKey,
  acceptReads,
  readMapOf,
  readingFromLog,
  chapterBook,
  READ_DAY_CAP,
  challengesDone,
  sideDay,
  cornerOf,
  cornerCanCount,
  loadCorners,
  CORNER_FIELDS,
  pairMembers,
  playedDays,
  playedAround,
  mondayOfDay,
  pairActiveIn,
  pairWindow,
  pairTogetherDays,
  buildClose,
  sceneGoal,
  dailyScenes,
  journeyOf,
  winnerIdsOf,
  awardsByUid,
  loadInputs,
  settleMonth,
  winnerCopy,
};
