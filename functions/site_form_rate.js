'use strict';

/**
 * Limpeza dos contadores do formulário do site (`siteFormRate/{id}`, ver
 * index.js siteFormGate). Cada contador leva `expireAt` (2 dias depois de
 * gravado); passado isso, não serve para nada. Sem política de TTL no
 * Firestore, a função agendada apaga os vencidos.
 */

const BATCH = 400;
const MAX_ROUNDS = 25;

/** Apaga os contadores com `expireAt` antes de [nowMs]. Devolve quantos. */
async function pruneSiteFormRate(db, nowMs = Date.now()) {
  const cutoff = new Date(nowMs);
  let removed = 0;
  for (let round = 0; round < MAX_ROUNDS; round++) {
    const snap = await db
      .collection('siteFormRate')
      .where('expireAt', '<', cutoff)
      .limit(BATCH)
      .get();
    if (snap.empty) break;
    const batch = db.batch();
    for (const doc of snap.docs) batch.delete(doc.ref);
    await batch.commit();
    removed += snap.size;
    if (snap.size < BATCH) break;
  }
  return removed;
}

module.exports = { pruneSiteFormRate };
