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

function walkOf(data) {
  const w = data?.lastWalkDate ?? data?.lastWalk ?? '';
  return typeof w === 'string' ? w : '';
}

/** Ordem de herança entre dois snapshots de membro (Firestore ou fake). */
function heirOrder(a, b) {
  const da = (typeof a.data === 'function' ? a.data() : a.data) || {};
  const db = (typeof b.data === 'function' ? b.data() : b.data) || {};
  const byWalk = walkOf(db).localeCompare(walkOf(da));
  if (byWalk !== 0) return byWalk;
  const ja = millisOf(da.joinedAt) ?? millisOf(a.createTime);
  const jb = millisOf(db.joinedAt) ?? millisOf(b.createTime);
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
        updatedAt: FieldValue.serverTimestamp(),
      });
      return 'handed';
    }
    if (closed) return 'noop';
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
