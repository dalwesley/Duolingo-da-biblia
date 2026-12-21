'use strict';

/**
 * Herdeiro do grupo: a mesma ordem do app (RoomService._heirOrder).
 * Quem caminhou por último vem primeiro; empate, quem entrou antes
 * (`joinedAt`; sem ele, a hora em que o doc nasceu); depois, o uid.
 *
 * Usado na exclusão de conta, no banimento e no gatilho que passa a
 * liderança quando um app antigo (até 1.1.1) tira o líder da lista sem
 * passar a liderança antes.
 */

const { FieldValue } = require('firebase-admin/firestore');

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

/** Amanhã em Brasília (fuso adiantado de quem mora fora). */
function latestWalkDay(nowMs) {
  return new Date(nowMs - 3 * 3600 * 1000 + 86400 * 1000).toISOString().slice(0, 10);
}

/**
 * Último dia de caminhada que o membro gravou. O aparelho escreve: data
 * fora do formato ou depois de amanhã ("9999-12-31") não vale, para
 * ninguém se pôr sempre na frente da herança.
 */
function walkOf(data, nowMs = Date.now()) {
  const w = data?.lastWalkDate ?? data?.lastWalk ?? '';
  if (typeof w !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(w)) return '';
  return w <= latestWalkDay(nowMs) ? w : '';
}

/** Ordem de herança entre dois snapshots de membro (Firestore ou fake). */
function heirOrder(a, b) {
  const da = (typeof a.data === 'function' ? a.data() : a.data) || {};
  const db = (typeof b.data === 'function' ? b.data() : b.data) || {};
  const byWalk = walkOf(db).localeCompare(walkOf(da));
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

/** Herdeiro entre [docs], sem [excludeUid]; null se não sobra ninguém. */
function pickHeir(docs, excludeUid) {
  const others = (docs || []).filter((d) => d.id !== excludeUid);
  if (!others.length) return null;
  return [...others].sort(heirOrder)[0];
}

/**
 * Se [uid] lidera o grupo [roomRef] (aberto ou encerrado), passa a liderança (ou, sem mais
 * ninguém, encerra com `closedAt` quando [closeEmpty]). Em transação: lê a
 * lista de membros e o grupo juntos, então o novo líder sempre é membro e
 * só fecha se a lista estiver vazia de verdade.
 *
 * Devolve 'handed' | 'closed' | 'empty' (vazio e !closeEmpty) | 'noop'.
 */
async function handOffRoom(db, roomRef, uid, { closeEmpty = true } = {}) {
  return db.runTransaction(async (tx) => {
    const room = await tx.get(roomRef);
    if (!room.exists) return 'noop';
    if (room.get('ownerId') !== uid) return 'noop';
    const closed = room.get('closedAt') != null;
    const members = await tx.get(roomRef.collection('members'));
    const heir = pickHeir(members.docs, uid);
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

module.exports = { heirOrder, pickHeir, handOffRoom };
