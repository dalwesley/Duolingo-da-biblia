'use strict';

/**
 * Herdeiro do grupo. Quem caminhou por último vem primeiro; empate, quem
 * entrou antes (hora em que o doc de membro nasceu; sem ela, `joinedAt`);
 * depois, o uid.
 *
 * "Caminhou por último" vem só do servidor: o último dia com cena na linha
 * do mês da Caravana (`caravanScenes/{mês}/walkers/{uid}.sceneDays`, que só
 * o servidor grava). O `lastWalkDate` do doc de membro o próprio membro
 * escreve (marcar amanhã punha qualquer um na frente da herança): não vale
 * aqui. O app (RoomService._heirOrder) ainda usa o dele quando o líder sai
 * pelo app; o servidor decide na exclusão de conta, no banimento e no
 * gatilho que passa a liderança quando um app antigo (até 1.1.1) tira o
 * líder da lista sem passar a liderança antes.
 *
 * Banido nunca herda; suspenso só se não sobrar mais ninguém (melhor que
 * apagar ou fechar o grupo dos outros).
 */

const { FieldValue } = require('firebase-admin/firestore');

/** Estados de moderação que tiram a pessoa da herança (igual a caravan.js). */
const OFF_STATES = new Set(['banned', 'suspended']);

/** Leituras por chamada de getAll. */
const READ_CHUNK = 100;

function millisOf(v) {
  if (!v) return null;
  if (typeof v.toMillis === 'function') return v.toMillis();
  if (v instanceof Date) return v.getTime();
  if (typeof v === 'number') return v;
  if (typeof v === 'string') {
    const ms = Date.parse(v);
    return Number.isFinite(ms) ? ms : null;
  }
  return null;
}

/** "YYYY-MM-DD" de Brasília + [days] dias. */
function brDay(nowMs, days = 0) {
  return new Date(nowMs - 3 * 3600 * 1000 + days * 86400 * 1000).toISOString().slice(0, 10);
}

/** Mês de Brasília e o anterior ("YYYY-MM"). */
function brMonths(nowMs) {
  const month = brDay(nowMs).slice(0, 7);
  const [y, m] = month.split('-').map(Number);
  const prev = m === 1 ? `${y - 1}-12` : `${y}-${String(m - 1).padStart(2, '0')}`;
  return [month, prev];
}

/** Lê [refs] em lotes (getAll quando houver; fake de teste: um a um). */
async function readAll(db, refs) {
  const out = [];
  for (let i = 0; i < refs.length; i += READ_CHUNK) {
    const chunk = refs.slice(i, i + READ_CHUNK);
    out.push(...(typeof db.getAll === 'function' ? await db.getAll(...chunk) : await Promise.all(chunk.map((r) => r.get()))));
  }
  return out;
}

/** Último dia (até amanhã em Brasília) de uma lista `sceneDays`. */
function lastDayOf(days, nowMs) {
  if (!Array.isArray(days)) return '';
  const max = brDay(nowMs, 1);
  let best = '';
  for (const d of days) {
    if (typeof d === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(d) && d <= max && d > best) best = d;
  }
  return best;
}

/**
 * Dados do servidor para a herança de [uids]: estado de moderação e o
 * último dia com cena (mês corrente; sem linha nele, o anterior). Custo:
 * 2 leituras por membro, mais 1 para quem não caminhou no mês.
 * Devolve { states: Map<uid, estado>, walks: Map<uid, 'YYYY-MM-DD'> }.
 */
async function heirContext(db, uids, nowMs = Date.now()) {
  const states = new Map();
  const walks = new Map();
  if (!uids.length) return { states, walks };
  const [month, prev] = brMonths(nowMs);
  const [mods, rows] = await Promise.all([
    readAll(db, uids.map((u) => db.doc(`moderation/${u}`))),
    readAll(db, uids.map((u) => db.doc(`caravanScenes/${month}/walkers/${u}`))),
  ]);
  const missing = [];
  uids.forEach((u, i) => {
    if (mods[i]?.exists) states.set(u, mods[i].get('state'));
    const day = rows[i]?.exists ? lastDayOf(rows[i].get('sceneDays'), nowMs) : '';
    if (day) walks.set(u, day);
    else missing.push(u);
  });
  if (missing.length) {
    const older = await readAll(db, missing.map((u) => db.doc(`caravanScenes/${prev}/walkers/${u}`)));
    missing.forEach((u, i) => {
      const day = older[i]?.exists ? lastDayOf(older[i].get('sceneDays'), nowMs) : '';
      if (day) walks.set(u, day);
    });
  }
  return { states, walks };
}

/**
 * Ordem de herança entre dois snapshots de membro (Firestore ou fake).
 * [walks]: último dia com cena de cada uid (do servidor, [heirContext]).
 */
function heirOrder(a, b, walks) {
  const da = (typeof a.data === 'function' ? a.data() : a.data) || {};
  const db = (typeof b.data === 'function' ? b.data() : b.data) || {};
  const wa = (walks && walks.get(String(a.id))) || '';
  const wb = (walks && walks.get(String(b.id))) || '';
  const byWalk = wb.localeCompare(wa);
  if (byWalk !== 0) return byWalk;
  // Hora em que o doc nasceu (do servidor) antes do `joinedAt` que o
  // aparelho escreve.
  const ja = millisOf(a.createTime) ?? millisOf(da.joinedAt);
  const jb = millisOf(b.createTime) ?? millisOf(db.joinedAt);
  if (ja != null && jb != null && ja !== jb) return ja - jb;
  if (ja != null && jb == null) return -1;
  if (jb != null && ja == null) return 1;
  return String(a.id).localeCompare(String(b.id));
}

/**
 * Herdeiro entre [docs], sem [excludeUid]; null se não sobra ninguém.
 * [states]/[walks]: de [heirContext]. Banido nunca; suspenso só sem outro.
 */
function pickHeir(docs, excludeUid, { states, walks } = {}) {
  const stateOf = (d) => (states && states.get(String(d.id))) || null;
  const others = (docs || []).filter((d) => d.id !== excludeUid && stateOf(d) !== 'banned');
  if (!others.length) return null;
  const active = others.filter((d) => !OFF_STATES.has(stateOf(d)));
  const pool = active.length ? active : others;
  return [...pool].sort((a, b) => heirOrder(a, b, walks))[0];
}

/**
 * Se [uid] lidera o grupo [roomRef] (aberto ou encerrado), passa a liderança (ou, sem mais
 * ninguém, encerra com `closedAt` quando [closeEmpty]). Em transação: lê a
 * lista de membros e o grupo juntos, então o novo líder sempre é membro e
 * só fecha se a lista estiver vazia de verdade.
 *
 * Devolve 'handed' | 'closed' | 'empty' (vazio e !closeEmpty) | 'noop'.
 */
async function handOffRoom(db, roomRef, uid, { closeEmpty = true, nowMs = Date.now() } = {}) {
  return db.runTransaction(async (tx) => {
    const room = await tx.get(roomRef);
    if (!room.exists) return 'noop';
    if (room.get('ownerId') !== uid) return 'noop';
    const closed = room.get('closedAt') != null;
    const members = await tx.get(roomRef.collection('members'));
    // Fora da transação (só leitura): moderação e último dia de cada um.
    const ids = members.docs.map((d) => d.id).filter((id) => id !== uid);
    const heir = pickHeir(members.docs, uid, await heirContext(db, ids, nowMs));
    // Grupo encerrado também troca de líder (continua encerrado): sem isso,
    // líder que apagou a conta ou foi banido deixa o grupo sem ninguém que
    // possa reabrir.
    if (heir) {
      tx.update(roomRef, {
        ownerId: heir.id,
        ownerName: heir.get('name') || '',
        // Quem encerrou saiu: o nome dele não fica no grupo.
        ...(room.get('closedBy') === uid
          ? { closedBy: FieldValue.delete(), closedByName: FieldValue.delete() }
          : {}),
        updatedAt: FieldValue.serverTimestamp(),
      });
      return 'handed';
    }
    // Encerrado e sem ninguém: na exclusão de conta (!closeEmpty) o grupo
    // some (não fica o nome do líder num grupo que ninguém mais vê); no
    // banimento fica como está.
    if (closed) return closeEmpty ? 'noop' : 'empty';
    if (!closeEmpty) return 'empty';
    tx.update(roomRef, {
      closedAt: FieldValue.serverTimestamp(),
      closedBy: uid,
      closedByName: room.get('ownerName') || '',
      updatedAt: FieldValue.serverTimestamp(),
    });
    return 'closed';
  });
}

module.exports = { heirOrder, pickHeir, heirContext, handOffRoom };
