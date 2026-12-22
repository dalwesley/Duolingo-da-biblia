/**
 * Placares ao vivo da Caravana, um por prêmio do fechamento do mês
 * (month_close.js), com a mesma conta, para a aba mostrar o que vai valer:
 *
 * - Passos e Dias: `caravanScenes/{mês}/walkers/{uid}` (caravan.js).
 * - Leitura (Guardião): `caravanScenes/{mês}/readers/{uid}` {chapters, book}.
 * - Desafio (Desafiante): `caravanScenes/{mês}/challengers/{uid}` {done}.
 * - Companhia (Companheiro): `caravanScenes/{mês}/pairs/{a|b}`
 *   {members: [a, b], days} — dias em que os dois fizeram cena, dentro do
 *   período da dupla (de quando o par entrou até o fim).
 *
 * O fechamento continua recalculando tudo dos dados de origem; estes docs
 * só mostram o mês correndo. Bíblia escondida no perfil: o app esconde o
 * número (lê o perfil público na hora).
 */

const monthClose = require('./month_close');
const caravan = require('./caravan');

const DAY_RE = /^\d{4}-\d{2}-\d{2}$/;

/** Meses que aparecem nos valores de um mapa chave → "YYYY-MM-DD". */
function monthsOf(map, nowMs) {
  const out = new Set();
  for (const d of Object.values(map || {})) {
    if (typeof d !== 'string' || !DAY_RE.test(d)) continue;
    // Só meses que o placar ao vivo ainda mexe (data inventada no mapa do
    // aparelho não vira linha em mês nenhum).
    if (caravan.liveMonth(d.slice(0, 7), nowMs)) out.add(d.slice(0, 7));
  }
  return out;
}

/** Meses cuja leitura mudou entre [before] e [after] (`bibleChapterReadOn`). */
function changedReadMonths(before, after, nowMs = Date.now()) {
  const months = new Set([...monthsOf(before, nowMs), ...monthsOf(after, nowMs)]);
  return [...months]
    .filter((m) => {
      const a = monthClose.readingOf(before, m);
      const b = monthClose.readingOf(after, m);
      return a.chapters !== b.chapters || a.book !== b.book;
    })
    .sort();
}

/** Chave da dupla: os dois uids em ordem, separados por "|". */
function pairKey(a, b) {
  return [a, b].sort().join('|');
}

/** Dias em comum entre duas listas de dias. */
function togetherDays(a, b) {
  const other = new Set(b || []);
  return (a || []).filter((d) => other.has(d)).length;
}

/** Meses com Desafio concluído neste doc de esquina. */
function cornerMonths(corner, nowMs = Date.now()) {
  const out = new Set();
  const add = (v) => {
    if (typeof v !== 'string' || !/^\d{4}-\d{2}/.test(v)) return;
    // `DoneAt` é do aparelho: só meses que o placar ao vivo ainda mexe.
    if (caravan.liveMonth(v.slice(0, 7), nowMs)) out.add(v.slice(0, 7));
  };
  for (const side of ['challenger', 'opponent']) add(corner?.[`${side}DoneAt`]);
  add(corner?.fornalhaDay);
  return out;
}

// ---- Gravação ---------------------------------------------------------------

/**
 * Leitura salva: o servidor registra quando viu cada capítulo
 * (`users/{uid}/server/readLog`, month_close.acceptReads) e regrava
 * `readers/{uid}` dos meses que mudaram, contando só o que chegou a tempo.
 */
async function syncReading(db, uid, before, after, FieldValue, nowMs = Date.now()) {
  // Sem mudança no mapa: nada a registrar (o gatilho roda a cada save).
  if (!changedReadKeys(before, after)) return [];
  const logRef = db.doc(`users/${uid}/server/readLog`);
  const { log, months } = await db.runTransaction(async (tx) => {
    const snap = await tx.get(logRef);
    const res = monthClose.acceptReads(snap.exists ? snap.data().chapters : {}, before, after, nowMs);
    if (res.months.length || !snap.exists) {
      tx.set(logRef, { chapters: res.log, updatedAt: FieldValue.serverTimestamp() });
    }
    return res;
  });
  if (!months.length) return months;
  // Banido ou suspenso não volta ao placar (o fechamento também o tira).
  const off = await caravan.offBoards(db, uid);
  for (const month of months) {
    const ref = db.doc(`caravanScenes/${month}/readers/${uid}`);
    const r = monthClose.readingFromLog(log, month);
    if (!off && r.chapters > 0) {
      await ref.set({ chapters: r.chapters, book: r.book, updatedAt: FieldValue.serverTimestamp() });
    } else {
      await ref.delete();
    }
  }
  return months;
}

/** Algum capítulo mudou de dia (ou foi marcado/desmarcado)? */
function changedReadKeys(before, after) {
  const b = before && typeof before === 'object' ? before : {};
  const a = after && typeof after === 'object' ? after : {};
  for (const k of new Set([...Object.keys(b), ...Object.keys(a)])) {
    if (b[k] !== a[k]) return true;
  }
  return false;
}

/**
 * Cenas do mês mudaram: regrava as duplas de [uid] em [months], cruzando os
 * dias de cena das linhas dos dois (`walkers.sceneDays`).
 */
async function syncPairs(db, uid, months, FieldValue) {
  if (!months.length) return 0;
  const [asHost, asGuest] = await Promise.all([
    db.collection('companies').where('hostId', '==', uid).get(),
    db.collection('companies').where('guestId', '==', uid).get(),
  ]);
  const partners = new Map();
  for (const doc of [...asHost.docs, ...asGuest.docs]) {
    const c = doc.data() || {};
    const other = c.hostId === uid ? c.guestId : c.hostId;
    if (!other || other === uid) continue;
    (partners.get(other) || partners.set(other, []).get(other)).push(c);
  }
  // Banido ou suspenso (ele ou o parceiro): a dupla sai do placar.
  const offs = new Map();
  const isOff = async (id) => {
    if (!offs.has(id)) offs.set(id, await caravan.offBoards(db, id));
    return offs.get(id);
  };
  const meOff = await isOff(uid);
  let written = 0;
  for (const month of months) {
    const mine = await db.doc(`caravanScenes/${month}/walkers/${uid}`).get();
    const myDays = mine.exists ? mine.data().sceneDays || [] : [];
    // Linha de dupla que já não existe (Companhia desfeita, parceiro saiu)
    // ou que não vale no mês: sai do placar, como sai do fechamento.
    const rows = await db
      .collection(`caravanScenes/${month}/pairs`)
      .where('members', 'array-contains', uid)
      .get();
    for (const row of rows.docs) {
      const other = (row.data().members || []).find((m) => m !== uid);
      const companies = partners.get(other) || [];
      if (meOff || !companies.some((c) => monthClose.pairActiveIn(c, month))) {
        await row.ref.delete();
        written++;
      }
    }
    for (const [other, companies] of partners) {
      const ref = db.doc(`caravanScenes/${month}/pairs/${pairKey(uid, other)}`);
      const active = companies.filter((c) => monthClose.pairActiveIn(c, month));
      if (!active.length) continue;
      if (meOff || (await isOff(other))) {
        await ref.delete();
        written++;
        continue;
      }
      const theirs = await db.doc(`caravanScenes/${month}/walkers/${other}`).get();
      // Só os dias dentro do período da dupla (entrada → fim), como no
      // fechamento do mês.
      const days = monthClose.pairTogetherDays(
        active,
        myDays,
        theirs.exists ? theirs.data().sceneDays : [],
      );
      if (days > 0) {
        await ref.set({
          members: [uid, other].sort(),
          days,
          updatedAt: FieldValue.serverTimestamp(),
        });
      } else {
        await ref.delete();
      }
      written++;
    }
  }
  return written;
}

/**
 * Regrava `challengers/{uid}` de [months]: Desafios que o servidor viu
 * jogados (registro de cenas e Fornalha da pessoa), 1 por par e período,
 * como no fechamento.
 */
async function recountChallenges(db, uid, months, FieldValue) {
  if (!months.length) return;
  await caravan.loadIndex(db);
  const snap = await db
    .collection('corners')
    .where('participantIds', 'array-contains', uid)
    .select(...monthClose.CORNER_FIELDS)
    .get();
  // Só os Desafios que podem valer nos meses recontados: convite em série
  // (aberto, recusado ou de outro mês) não faz ler o registro de ninguém.
  const corners = snap.docs
    .map(monthClose.cornerOf)
    .filter((c) => months.some((m) => monthClose.cornerCanCount(c, m)));
  // Desafio só conta com os dois lados jogados: lê o registro de cada um.
  // Banido ou suspenso fica sem dados (não conta nem faz contar).
  const ids = new Set([uid]);
  for (const c of corners) {
    for (const id of [c.challengerId, c.opponentId]) if (typeof id === 'string' && id) ids.add(id);
  }
  const list = [...ids];
  const [records, privs, states] = await Promise.all([
    db.getAll(...list.map((id) => db.doc(`users/${id}/server/sceneSteps`)), { fieldMask: ['scenes', 'legacy'] }),
    db.getAll(...list.map((id) => db.doc(`users/${id}/private/data`)), {
      fieldMask: ['missionCompletedOn'],
    }),
    db.getAll(...list.map((id) => db.doc(`moderation/${id}`)), { fieldMask: ['state'] }),
  ]);
  const people = new Map();
  list.forEach((id, i) => {
    if (caravan.OFF_BOARD_STATES.has(states[i].exists ? states[i].get('state') : null)) return;
    people.set(id, {
      scenes: records[i].exists ? records[i].data().scenes || {} : {},
      completedOn: caravan.trustedCompletedOn(
        records[i].exists ? records[i].data() : null,
        privs[i].exists ? privs[i].data().missionCompletedOn || {} : {},
      ),
    });
  });
  for (const month of months) {
    const played = new Map();
    const playedOf = (id) => {
      const p = people.get(id);
      if (!p) return null;
      if (!played.has(id)) played.set(id, monthClose.playedAround(p.scenes, p.completedOn, month));
      return played.get(id);
    };
    const done = people.has(uid) ? monthClose.challengesDone(corners, month, playedOf)[uid] || 0 : 0;
    const ref = db.doc(`caravanScenes/${month}/challengers/${uid}`);
    if (done > 0) {
      await ref.set({ done, updatedAt: FieldValue.serverTimestamp() });
    } else {
      await ref.delete();
    }
  }
}

/** Esquina mudou: recontar os Desafios do mês dos dois participantes. */
async function syncChallenges(db, before, after, FieldValue, nowMs = Date.now()) {
  const months = new Set([...cornerMonths(before, nowMs), ...cornerMonths(after, nowMs)]);
  if (!months.size) return;
  const uids = new Set(
    [after, before].flatMap((c) => [c?.challengerId, c?.opponentId]).filter(Boolean),
  );
  for (const uid of uids) await recountChallenges(db, uid, [...months], FieldValue);
}

/**
 * Quem recontar quando a Companhia muda: os membros de antes e de depois,
 * só se a dupla ou o fim mudaram (aceno e passos da semana não contam).
 */
function companyMembersChanged(before, after) {
  const endKey = (e) =>
    e && typeof e.toMillis === 'function' ? e.toMillis() : String(e ?? '');
  const same =
    before?.hostId === after?.hostId &&
    before?.guestId === after?.guestId &&
    endKey(before?.endedAt) === endKey(after?.endedAt);
  if (same) return [];
  return [
    ...new Set(
      [before?.hostId, before?.guestId, after?.hostId, after?.guestId].filter(Boolean),
    ),
  ];
}

/** Mudou algo que os prêmios do mês contam? (evita trabalho a cada save) */
function cornerChanged(before, after) {
  return (
    before?.challengerDoneAt !== after?.challengerDoneAt ||
    before?.opponentDoneAt !== after?.opponentDoneAt ||
    // Aceite depois de quem convidou já ter jogado passa a contar.
    before?.status !== after?.status ||
    // Desafio Fornalha conferido pelo servidor (a entrega já está no registro).
    (before?.verifiedAt == null) !== (after?.verifiedAt == null)
  );
}

module.exports = {
  changedReadMonths,
  pairKey,
  togetherDays,
  cornerMonths,
  cornerChanged,
  companyMembersChanged,
  syncReading,
  syncPairs,
  syncChallenges,
  recountChallenges,
};
