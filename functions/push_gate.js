'use strict';

/**
 * Freio dos pushes entre pessoas (aceno, chamado do grupo, convites,
 * reconhecimento, entrada pelo link). Duas travas, só no servidor:
 *
 * - por par e tipo: quem manda → quem recebe, no máximo 1 push a cada
 *   [gapMs] (convite cancelado e refeito em série não vira spam);
 * - por pessoa e tipo: no máximo [dayCap] pushes daquele tipo por dia de
 *   Brasília, somando todos os remetentes (várias contas novas contra a
 *   mesma pessoa).
 *
 * O que passa do freio continua valendo no app (convite, aceno, coração):
 * só o push não sai. Registros em `pushLog/*` e `pushCap/*`, sem regra
 * (cliente não lê nem grava).
 */

const { isAllowed } = require('./content_filter');
const { cleanName } = require('./corner_push');

const HOUR = 3600 * 1000;

/** Freio de cada tipo. */
const LIMITS = {
  // Companhia: o app acena 1×/dia.
  aceno: { gapMs: 12 * HOUR, dayCap: 3 },
  // Grupo: chamado para estudar / recado pronto.
  roomNudge: { gapMs: 12 * HOUR, dayCap: 5 },
  companionInvite: { gapMs: 6 * HOUR, dayCap: 5 },
  roomInvite: { gapMs: 6 * HOUR, dayCap: 5 },
  // Coração na cena ou medalha: várias seguidas da mesma pessoa viram uma.
  recognition: { gapMs: 1 * HOUR, dayCap: 8 },
  // Alguém entrou pelo link de quem convidou.
  inviteJoin: { gapMs: 0, dayCap: 10 },
  // Convite de Desafio: o intervalo por par (6 h) fica em cornerPushLog;
  // aqui só o teto do dia de quem recebe, somando todos que convidam.
  cornerInvite: { gapMs: 0, dayCap: 8 },
};

/** "YYYY-MM-DD" em Brasília (UTC−3). */
function brDay(ms) {
  return new Date(ms - 3 * HOUR).toISOString().slice(0, 10);
}

/**
 * Decide sem tocar no banco. [lastMs] = último push do par; [cap] =
 * { day, n } do destinatário no tipo. Devolve { ok, cap } (o cap novo a
 * gravar quando ok).
 */
function decide({ lastMs, cap }, { gapMs, dayCap }, nowMs) {
  if (typeof lastMs === 'number' && gapMs > 0 && nowMs - lastMs < gapMs) {
    return { ok: false, reason: 'pair' };
  }
  const today = brDay(nowMs);
  const n = cap && cap.day === today && Number.isInteger(cap.n) ? cap.n : 0;
  if (n >= dayCap) return { ok: false, reason: 'day' };
  return { ok: true, cap: { day: today, n: n + 1 } };
}

/**
 * Pode mandar o push [kind] de [fromId] para [toId] agora? Se pode, já
 * conta (transação: dois gatilhos juntos não passam os dois).
 */
async function allowPush(db, kind, fromId, toId, nowMs = Date.now()) {
  const limit = LIMITS[kind];
  if (!limit) throw new Error(`push sem freio: ${kind}`);
  const pairRef = db.doc(`pushLog/${kind}_${fromId}_${toId}`);
  const capRef = db.doc(`pushCap/${kind}_${toId}`);
  return db.runTransaction(async (tx) => {
    const [pair, cap] = await Promise.all([tx.get(pairRef), tx.get(capRef)]);
    const res = decide(
      { lastMs: pair.exists ? pair.data().lastMs : null, cap: cap.exists ? cap.data() : null },
      limit,
      nowMs,
    );
    if (!res.ok) return false;
    tx.set(pairRef, { lastMs: nowMs });
    tx.set(capRef, res.cap);
    return true;
  });
}

const FALLBACK = { pt: 'Alguém', en: 'Someone', es: 'Alguien' };

/**
 * Primeiro nome para o título do push, a partir de um nome qualquer: sem
 * caracteres de controle, até 20 letras, e barrado pelo filtro vira
 * "Alguém".
 */
function safeFirstName(raw, lang = 'pt') {
  const fallback = FALLBACK[lang] || FALLBACK.pt;
  const first = cleanName(raw).split(' ')[0].slice(0, 20);
  return first && isAllowed(first) ? first : fallback;
}

/**
 * Nome de quem mandou, do perfil (`users/{uid}.userName`; `name` é
 * legado), não do campo que o aparelho escreve no convite.
 */
async function senderName(db, uid, lang = 'pt') {
  try {
    const snap = await db.doc(`users/${uid}`).get();
    const d = snap.exists ? snap.data() : {};
    return safeFirstName(d.userName || d.name || d.displayName || '', lang);
  } catch (_) {
    return FALLBACK[lang] || FALLBACK.pt;
  }
}

/** Texto curto que o aparelho escreve (nome do grupo): filtrado e cortado. */
function safeText(raw, max, fallback) {
  const t = cleanName(raw).slice(0, max).trim();
  return t && isAllowed(t) ? t : fallback;
}

module.exports = { LIMITS, decide, allowPush, safeFirstName, senderName, safeText, brDay };
