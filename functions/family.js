'use strict';

/**
 * Casal e Família: o mesmo Peregrino+ em 2, 3 ou 4 contas.
 *
 * A loja não divide assinatura entre contas diferentes (nem entre Android
 * e iOS), então a divisão mora aqui:
 *
 * 1. Quem compra (o titular) assina um produto de família na loja. O
 *    webhook do RevenueCat chama [familyActionFromEvent] e cria ou
 *    atualiza `families/{titular}`: produto, vagas, fim e um código de
 *    convite.
 * 2. O titular manda o link (`stway://familia/CODIGO`). Quem entra chama
 *    a callable `familyAction` (join). A vaga é reservada na transação e
 *    o Plus entra como entitlement promocional do RevenueCat até o fim da
 *    assinatura do titular (+ [GRACE_MS]). O app do membro enxerga pelo
 *    SDK, sem nada especial.
 * 3. Renovou: os membros ganham um promocional novo até o novo fim.
 *    Venceu, foi reembolsado ou trocou para um plano individual: o plano
 *    fica pausado (`active: false`) e os promocionais dos membros saem.
 *    Os membros continuam na lista: se o titular voltar a assinar a
 *    família, o Plus volta para todos sem novo convite.
 *
 * O membro nunca grava nada: o doc é só leitura para titular e membros
 * (firestore.rules). Um membro está em uma família por vez.
 *
 * Revogar promocional no RevenueCat tira TODOS os promocionais da conta
 * (mês de indicação, Plus de pastor). [restoreOtherPromos] devolve os que
 * ainda valiam.
 */

const { FieldValue } = require('firebase-admin/firestore');
const { splitPlus, PLUS_STATE, validUid } = require('./revenuecat');

const ENTITLEMENT_ID = 'peregrino_plus';
const FAMILIES = 'families';
const TOMBSTONES = 'deletedAccounts';

/** Vagas extras de cada produto (o titular já conta como uma pessoa). */
const FAMILY_PRODUCTS = {
  plus_casal_annual: 1,
  plus_familia3_annual: 2,
  plus_familia4_annual: 3,
};

/** Folga do promocional depois do fim: a renovação chega a tempo. */
const GRACE_MS = 3 * 24 * 3600 * 1000;

/** Sem I, O, 0 e 1: código ditado por telefone não confunde. */
const CODE_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const CODE_LENGTH = 6;

class FamilyError extends Error {
  constructor(code, message, reason) {
    super(message);
    this.code = code;
    this.reason = reason || code;
  }
}

// ---- Decisões puras --------------------------------------------------------

/** Id da loja sem o plano base do Android (`plus_casal_annual:annual`). */
function baseProductId(id) {
  return String(id || '').split(':')[0];
}

/** Vagas extras do produto, ou 0 se não é plano de família. */
function seatsForProduct(id) {
  return FAMILY_PRODUCTS[baseProductId(id)] || 0;
}

/** Uid que pode virar caminho (revenuecat.validUid); anônimo ou "a/b" vira ''. */
function cleanUid(v) {
  return validUid(v);
}

/**
 * O que este evento do RevenueCat faz com a família do titular.
 * Devolve null (nada), {kind:'sync', uid, productId, seats, expiresMs}
 * ou {kind:'pause', uid}. Pura, para testar.
 *
 * - Compra, renovação, volta do cancelamento, extensão: sync.
 * - Troca de plano: só a subida entra na hora (mais vagas). A descida
 *   espera a renovação, que já vem com o produto novo.
 * - Fim (EXPIRATION) de um produto de família: pausa.
 * - Compra ou renovação de um produto que não é de família (o titular
 *   voltou ao individual): pausa, se havia família.
 * - Cancelamento: nada (o acesso vai até o fim). Reembolso chega como
 *   CANCELLATION com motivo CUSTOMER_SUPPORT: pausa.
 * - Promocional nunca mexe em família (o promocional do membro não pode
 *   criar uma família para ele).
 */
function familyActionFromEvent(event, { allowSandbox = false } = {}) {
  if (!event || typeof event !== 'object') return null;
  if (!allowSandbox && String(event.environment || '') === 'SANDBOX') return null;
  if (String(event.store || '') === 'PROMOTIONAL') return null;
  const type = String(event.type || '');
  if (type === 'TRANSFER') return null;
  const uid = cleanUid(event.app_user_id);
  if (!uid) return null;
  const product = String(event.product_id || '');
  const seats = seatsForProduct(product);
  const expiresMs =
    typeof event.expiration_at_ms === 'number' ? event.expiration_at_ms : null;
  // Titular no teste grátis: os membros também ficam "em teste"
  // (plusInTrial), com as mesmas travas de quem testa sozinho.
  const inTrial = String(event.period_type || '') === 'TRIAL';

  if (type === 'PRODUCT_CHANGE') {
    const next = String(event.new_product_id || '');
    const nextSeats = seatsForProduct(next);
    if (nextSeats > seats && nextSeats > 0) {
      return { kind: 'sync', uid, productId: baseProductId(next), seats: nextSeats, expiresMs, inTrial, upgradeOnly: true };
    }
    return null;
  }
  if (type === 'EXPIRATION') {
    return seats > 0 ? { kind: 'pause', uid } : null;
  }
  if (type === 'CANCELLATION') {
    const refund = String(event.cancel_reason || '') === 'CUSTOMER_SUPPORT';
    return seats > 0 && refund ? { kind: 'pause', uid } : null;
  }
  const renewing = new Set([
    'INITIAL_PURCHASE',
    'RENEWAL',
    'UNCANCELLATION',
    'SUBSCRIPTION_EXTENDED',
  ]);
  if (!renewing.has(type)) return null;
  if (seats === 0) {
    // Assinatura individual nova: se havia família, ela pausa. Compra
    // avulsa (apoio, vitalício) não encerra a família de ninguém.
    return type === 'INITIAL_PURCHASE' || type === 'RENEWAL'
      ? { kind: 'pause', uid, onlyIfExists: true }
      : null;
  }
  if (expiresMs == null || expiresMs <= Date.now()) return null;
  return { kind: 'sync', uid, productId: baseProductId(product), seats, expiresMs, inTrial };
}

/**
 * Pode entrar? Pura: recebe o que já foi lido. Devolve null (pode) ou o
 * motivo: invalid, inactive, own, full, other_family, has_plus.
 */
function joinDecision({ family, uid, now, otherFamilyOwner, paidPlus }) {
  if (!family) return 'invalid';
  if (family.ownerUid === uid) return 'own';
  const members = family.members || {};
  if (members[uid]) return null; // já é membro: entra de novo sem gastar vaga
  if (otherFamilyOwner && otherFamilyOwner !== family.ownerUid) return 'other_family';
  if (family.active !== true || !(family.expiresAtMs > now)) return 'inactive';
  if (paidPlus) return 'has_plus';
  if (Object.keys(members).length >= (family.seats || 0)) return 'full';
  return null;
}

/** Membros que sobram depois de diminuir as vagas: os que entraram por último. */
function membersOverSeats(members, seats) {
  const list = Object.entries(members || {}).sort(
    (a, b) => (a[1].joinedAtMs || 0) - (b[1].joinedAtMs || 0),
  );
  return list.slice(Math.max(0, seats)).map(([uid]) => uid);
}

/**
 * Plus pago pela loja que faria a pessoa pagar duas vezes: assinatura que
 * renova ou vitalício. Promocional (indicação, pastor, outra família) e
 * assinatura já cancelada não contam.
 */
function paidPlusBlocks(info) {
  if (!info || !info.active) return false;
  const product = String(info.productId || '');
  if (!product || product.startsWith('rc_promo')) return false;
  if (info.expiresAt == null) return true; // vitalício
  return info.willRenew === true;
}

function newCode(random = Math.random) {
  let out = '';
  for (let i = 0; i < CODE_LENGTH; i++) {
    out += CODE_ALPHABET[Math.floor(random() * CODE_ALPHABET.length)];
  }
  return out;
}

function normalizeCode(raw) {
  const s = String(raw || '').trim().toUpperCase();
  return /^[A-Z0-9]{6}$/.test(s) ? s : '';
}

// ---- RevenueCat ------------------------------------------------------------

/**
 * Promocional até [endMs]. Usa o cliente de referral.js (mesma chave).
 * O RevenueCat soma promocionais: o maior fim vale.
 */
async function grantUntil(rc, uid, endMs) {
  if (typeof rc.grantUntil !== 'function') throw new Error('cliente RevenueCat sem grantUntil');
  return rc.grantUntil(uid, endMs);
}

/** Primeiro nome curto, como o resto do app mostra. */
async function displayName(db, uid) {
  try {
    const snap = await db.doc(`users/${uid}`).get();
    const raw = snap.exists ? snap.get('userName') || snap.get('name') || snap.get('displayName') || '' : '';
    return String(raw).trim().slice(0, 40);
  } catch (_) {
    return '';
  }
}

/**
 * Espelho a partir do RevenueCat: selo em `users/{uid}`, detalhes em
 * `plusState/{uid}` (revenuecat.splitPlus).
 */
async function mirrorPlus(db, rc, uid, logger) {
  try {
    // Conta apagada: nada a espelhar; marca que sobrou sai junto.
    if (await isTombstoned(db, uid)) {
      await db.doc(`${PLUS_STATE}/${uid}`).delete();
      return true;
    }
    const info = await rc.plusInfo(uid);
    // Plus que vem por promocional (vaga de família) não diz se o titular
    // está no teste: vale o da família (`inTrial`), para o membro ter as
    // mesmas travas de teste (firestore.rules: passe de trilha).
    const trial = info.active && (info.inTrial === true || (await familyTrial(db, uid, info)));
    const fields = info.active
      ? {
          plusActive: true,
          plusExpiresAt: info.expiresAt,
          plusProductId: info.productId,
          plusInTrial: trial,
          plusWillRenew: info.willRenew === true,
          plusUpdatedAt: FieldValue.serverTimestamp(),
          plusRecheck: FieldValue.delete(),
        }
      : {
          plusActive: false,
          plusWillRenew: false,
          plusInTrial: false,
          plusUpdatedAt: FieldValue.serverTimestamp(),
          plusRecheck: FieldValue.delete(),
        };
    await writePlusFields(db, uid, fields);
    return true;
  } catch (e) {
    logger?.warn?.('família: espelho do Plus falhou', { uid, error: e.message });
    // Fica marcado para conferir de novo (expireManualPlus, de hora em hora).
    await markPlus(db, uid, { plusRecheck: true });
    return false;
  }
}

/**
 * O Plus de [uid] é a vaga numa família cujo titular está no teste grátis?
 * Só quando o Plus ativo é promocional (assinatura própria tem o próprio
 * `period_type`). Falha na leitura: false (como antes).
 */
async function familyTrial(db, uid, info) {
  if (!String(info?.productId || '').startsWith('rc_promo')) return false;
  try {
    const f = (await familyOfMember(db, uid))?.data();
    return Boolean(f && f.active === true && f.ownerUid !== uid && f.inTrial === true);
  } catch (_) {
    return false;
  }
}

/** Conta apagada (lápide): nada de Plus é gravado para ela. */
async function isTombstoned(db, uid) {
  return (await db.doc(`${TOMBSTONES}/${uid}`).get()).exists;
}

/**
 * Marca em `plusState/{uid}` o que a passada de hora em hora ainda tem a
 * fazer (plusRecheck, plusRevokePending, plusRestorePending). Conta
 * apagada não ganha marca; falha aqui só fica no log.
 */
async function markPlus(db, uid, marks) {
  try {
    if (await isTombstoned(db, uid)) return;
    await db.doc(`${PLUS_STATE}/${uid}`).set(marks, { merge: true });
  } catch (_) {
    // sem marca: o próximo evento da loja corrige
  }
}

/** Grava campos de Plus: selo no público, detalhes em `plusState/{uid}`. */
async function writePlusFields(db, uid, fields) {
  // Conta apagada: não recria `users/{uid}` (doc vazio de quem saiu).
  if (await isTombstoned(db, uid)) return;
  const { pub, priv } = splitPlus(fields, FieldValue.delete());
  await db.doc(`users/${uid}`).set(pub, { merge: true });
  if (Object.keys(priv).length) await db.doc(`${PLUS_STATE}/${uid}`).set(priv, { merge: true });
}

/** Plus manual dado no painel (cortesia, Igreja piloto): fim em ms. */
const MANUAL_GRANTS = 'manualPlusGrants';

/**
 * Depois de revogar: o RevenueCat tira todos os promocionais de uma vez.
 * Devolve os que continuam valendo e não são o que está saindo ([skip]:
 * 'referral' | 'pastor' | 'manual' | 'family'): mês de indicação ainda
 * correndo, Plus de pastor, Plus manual do painel, vaga numa família ativa.
 */
async function restoreOtherPromos(db, rc, uid, logger, now = Date.now(), { skip = ['family'] } = {}) {
  const ends = [];
  const read = async (kind, fn) => {
    if (skip.includes(kind)) return;
    try {
      const until = await fn();
      if (typeof until === 'number' && until > now) ends.push(until);
    } catch (_) {
      /* sem esse promocional */
    }
  };
  await read('referral', async () => (await db.doc(`referralRewards/${uid}`).get()).get('promoUntilMs'));
  await read('pastor', async () => (await db.doc(`pastorGrants/${uid}`).get()).get('untilMs'));
  await read('manual', async () => (await db.doc(`${MANUAL_GRANTS}/${uid}`).get()).get('untilMs'));
  await read('family', async () => {
    const doc = await familyOfMember(db, uid);
    const f = doc?.data();
    if (!f || f.active !== true || f.ownerUid === uid) return null;
    return typeof f.expiresAtMs === 'number' ? f.expiresAtMs + GRACE_MS : null;
  });
  let failed = 0;
  for (const end of ends) {
    try {
      await grantUntil(rc, uid, end);
    } catch (e) {
      failed += 1;
      logger?.error?.('plus: falha ao devolver promocional', { uid, error: e.message });
    }
  }
  // Devolver falhou: a passada de hora em hora tenta de novo.
  if (failed) await markPlus(db, uid, { plusRestorePending: true });
  return { restored: ends.length - failed, failed };
}

/** Tira o Plus da família de um membro (e devolve os outros promocionais). */
async function revokeMember(db, rc, uid, logger) {
  if (!rc) return false;
  try {
    await rc.revokePromotional(uid);
  } catch (e) {
    logger?.error?.('família: falha ao revogar', { uid, error: e.message });
    // Sem isso a vaga ficava com Plus até o fim da família (até 1 ano).
    await markPlus(db, uid, { plusRevokePending: true });
    return false;
  }
  await restoreOtherPromos(db, rc, uid, logger);
  await mirrorPlus(db, rc, uid, logger);
  return true;
}

/**
 * Passada de hora em hora: revoga de novo quem saiu da família e o
 * RevenueCat não respondeu (`plusRevokePending`), devolve promocionais que
 * falharam (`plusRestorePending`) e relê o estado. No máximo [limit] por
 * marca a cada passada. Devolve quantos resolveu.
 */
async function repairPending(db, rc, logger, { limit = 25 } = {}) {
  if (!rc) return 0;
  let fixed = 0;
  const revoke = await db.collection(PLUS_STATE).where('plusRevokePending', '==', true).limit(limit).get();
  for (const d of revoke.docs) {
    const uid = d.id;
    try {
      const fam = (await familyOfMember(db, uid))?.data();
      // Voltou para uma família ativa: o Plus dela vale, nada a revogar.
      if (!(fam && fam.active === true && fam.ownerUid !== uid)) {
        await rc.revokePromotional(uid);
        await restoreOtherPromos(db, rc, uid, logger, Date.now(), { skip: [] });
      }
      await d.ref.set({ plusRevokePending: FieldValue.delete() }, { merge: true });
      await mirrorPlus(db, rc, uid, logger);
      fixed += 1;
    } catch (e) {
      logger?.warn?.('plus: revogar pendente falhou de novo', { uid, error: e.message });
    }
  }
  const grant = await db.collection(PLUS_STATE).where('plusGrantPending', '==', true).limit(limit).get();
  for (const d of grant.docs) {
    const uid = d.id;
    try {
      const fam = (await familyOfMember(db, uid))?.data();
      const until = fam && Number(fam.expiresAtMs);
      // Ainda membro de família ativa e no prazo: concede até a data dela.
      if (fam && fam.active === true && fam.ownerUid !== uid && until > Date.now()) {
        await grantUntil(rc, uid, until + GRACE_MS);
      }
      await d.ref.set({ plusGrantPending: FieldValue.delete() }, { merge: true });
      await mirrorPlus(db, rc, uid, logger);
      fixed += 1;
    } catch (e) {
      logger?.warn?.('família: conceder pendente falhou de novo', { uid, error: e.message });
    }
  }
  const restore = await db.collection(PLUS_STATE).where('plusRestorePending', '==', true).limit(limit).get();
  for (const d of restore.docs) {
    const uid = d.id;
    try {
      await d.ref.set({ plusRestorePending: FieldValue.delete() }, { merge: true });
      const { failed } = await restoreOtherPromos(db, rc, uid, logger, Date.now(), { skip: [] });
      await mirrorPlus(db, rc, uid, logger);
      if (!failed) fixed += 1;
    } catch (e) {
      logger?.warn?.('plus: devolver pendente falhou de novo', { uid, error: e.message });
    }
  }
  return fixed;
}

async function grantMember(db, rc, uid, expiresAtMs, logger) {
  if (!rc) return false;
  try {
    await grantUntil(rc, uid, expiresAtMs + GRACE_MS);
    await mirrorPlus(db, rc, uid, logger);
    return true;
  } catch (e) {
    logger?.error?.('família: falha ao conceder', { uid, error: e.message });
    // A loja não reenvia (o webhook já respondeu): repairPending tenta de
    // novo de hora em hora com a data da família.
    await markPlus(db, uid, { plusGrantPending: true });
    return false;
  }
}

// ---- Webhook -----------------------------------------------------------------

/**
 * Aplica a ação do webhook. Transação para o doc; chamadas ao RevenueCat
 * depois (rede fora de transação).
 */
async function applyFamilyEvent(db, rc, event, logger, { allowSandbox = false } = {}) {
  const action = familyActionFromEvent(event, { allowSandbox });
  if (!action) return null;
  const ref = db.doc(`${FAMILIES}/${action.uid}`);
  // Ordem da loja: evento reenviado (retentativa) chega depois de um mais
  // novo. Mais velho que o último aplicado nesta família não mexe nela.
  const at = typeof event.event_timestamp_ms === 'number' ? event.event_timestamp_ms : null;
  const staleFor = (snap) => {
    const last = snap.exists ? snap.get('lastEventAtMs') : undefined;
    return at != null && typeof last === 'number' && at < last;
  };
  const markAt = (snap) => {
    const last = snap.exists ? snap.get('lastEventAtMs') : undefined;
    if (at == null) return typeof last === 'number' ? { lastEventAtMs: last } : {};
    return { lastEventAtMs: typeof last === 'number' ? Math.max(last, at) : at };
  };

  if (action.kind === 'pause') {
    const members = await db.runTransaction(async (tx) => {
      const snap = await tx.get(ref);
      if (!snap.exists) return null;
      if (staleFor(snap)) return null;
      if (snap.get('active') !== true) return [];
      tx.set(ref, {
        active: false,
        ...markAt(snap),
        pausedAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
      }, { merge: true });
      return Object.keys(snap.get('members') || {});
    });
    if (members == null) return null;
    for (const m of members) await revokeMember(db, rc, m, logger);
    logger?.info?.('família: pausada', { owner: action.uid, members: members.length });
    return { kind: 'pause', owner: action.uid };
  }

  const ownerName = await displayName(db, action.uid);
  const result = await db.runTransaction(async (tx) => {
    const tomb = await tx.get(db.doc(`${TOMBSTONES}/${action.uid}`));
    if (tomb.exists) return null;
    const snap = await tx.get(ref);
    if (staleFor(snap)) return null;
    const prev = snap.exists ? snap.data() : {};
    const seats = action.upgradeOnly ? Math.max(prev.seats || 0, action.seats) : action.seats;
    const members = { ...(prev.members || {}) };
    const removed = membersOverSeats(members, seats);
    for (const uid of removed) delete members[uid];
    const expiresAtMs = action.expiresMs ?? prev.expiresAtMs ?? null;
    tx.set(
      ref,
      {
        ownerUid: action.uid,
        ownerName: ownerName || prev.ownerName || '',
        productId: action.productId,
        seats,
        expiresAtMs,
        active: true,
        // Titular no teste: membros com plusInTrial (mirrorPlus).
        inTrial: action.inTrial === true,
        inviteCode: prev.inviteCode || newCode(),
        members,
        memberIds: Object.keys(members),
        ...markAt(snap),
        createdAt: prev.createdAt || FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: false },
    );
    return { members: Object.keys(members), removed, expiresAtMs };
  });
  if (!result) return null;
  // Era membro da família de outra pessoa e comprou a própria: sai da
  // outra (a vaga volta para aquele titular).
  try {
    const asMember = await familyOfMember(db, action.uid);
    if (asMember && asMember.id !== action.uid) {
      await removeMember({ db, rc, logger }, asMember.id, action.uid, { self: true });
    }
  } catch (e) {
    logger?.warn?.('família: não saiu da família anterior', { uid: action.uid, error: e.message });
  }
  for (const uid of result.removed) await revokeMember(db, rc, uid, logger);
  if (result.expiresAtMs) {
    for (const uid of result.members) await grantMember(db, rc, uid, result.expiresAtMs, logger);
  }
  logger?.info?.('família: sincronizada', {
    owner: action.uid,
    seats: action.seats,
    members: result.members.length,
    removed: result.removed.length,
  });
  return { kind: 'sync', owner: action.uid };
}

// ---- Callable (app) ----------------------------------------------------------

async function findFamilyByCode(db, code) {
  const snap = await db.collection(FAMILIES).where('inviteCode', '==', code).limit(1).get();
  return snap.empty ? null : snap.docs[0];
}

async function familyOfMember(db, uid) {
  const snap = await db.collection(FAMILIES).where('memberIds', 'array-contains', uid).limit(1).get();
  return snap.empty ? null : snap.docs[0];
}

/** Pré-visualização do convite: de quem é e se ainda cabe gente. */
async function peek(db, uid, code) {
  const doc = await findFamilyByCode(db, code);
  if (!doc) throw new FamilyError('not-found', 'Convite inválido.', 'invalid');
  const f = doc.data();
  return {
    ownerName: f.ownerName || '',
    seats: f.seats || 0,
    taken: Object.keys(f.members || {}).length,
    active: f.active === true && f.expiresAtMs > Date.now(),
    own: f.ownerUid === uid,
    member: Boolean((f.members || {})[uid]),
  };
}

async function join(deps, uid, code) {
  const { db, rc, logger } = deps;
  if (!rc) throw new FamilyError('unavailable', 'Plano da família indisponível agora.', 'unavailable');
  const doc = await findFamilyByCode(db, code);
  if (!doc) throw new FamilyError('not-found', 'Convite inválido.', 'invalid');
  const other = await familyOfMember(db, uid);
  // Plus pago fora da transação (rede). Na dúvida (API fora), não bloqueia.
  let paidPlus = false;
  try {
    paidPlus = paidPlusBlocks(await rc.plusInfo(uid));
  } catch (e) {
    logger?.warn?.('família: não consegui ler o Plus de quem entra', { uid, error: e.message });
  }
  const name = await displayName(db, uid);
  const now = Date.now();
  const outcome = await db.runTransaction(async (tx) => {
    const snap = await tx.get(doc.ref);
    const family = snap.exists ? snap.data() : null;
    const reason = joinDecision({
      family,
      uid,
      now,
      otherFamilyOwner: other ? other.id : null,
      paidPlus,
    });
    if (reason) return { reason };
    const members = { ...(family.members || {}) };
    const again = Boolean(members[uid]);
    if (!again) members[uid] = { name, joinedAtMs: now };
    tx.update(doc.ref, {
      members,
      memberIds: Object.keys(members),
      updatedAt: FieldValue.serverTimestamp(),
    });
    return { again, expiresAtMs: family.expiresAtMs, active: family.active === true };
  });
  if (outcome.reason) {
    const messages = {
      invalid: 'Convite inválido.',
      own: 'Este é o seu próprio plano.',
      other_family: 'Você já está em outro plano de família.',
      inactive: 'Este plano da família não está ativo.',
      has_plus: 'Você já tem o Peregrino+. Cancele a sua assinatura antes de entrar.',
      full: 'Todas as vagas deste plano já foram usadas.',
    };
    throw new FamilyError('failed-precondition', messages[outcome.reason], outcome.reason);
  }
  if (outcome.active) await grantMember(db, rc, uid, outcome.expiresAtMs, logger);
  logger?.info?.('família: entrou', { owner: doc.id, uid, again: outcome.again });
  return { ok: true, owner: doc.id };
}

async function removeMember(deps, ownerUid, memberUid, { self = false } = {}) {
  const { db, rc, logger } = deps;
  const ref = db.doc(`${FAMILIES}/${ownerUid}`);
  const removed = await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) return false;
    const members = { ...(snap.get('members') || {}) };
    if (!members[memberUid]) return false;
    delete members[memberUid];
    tx.update(ref, {
      members,
      memberIds: Object.keys(members),
      updatedAt: FieldValue.serverTimestamp(),
    });
    return true;
  });
  if (!removed) throw new FamilyError('not-found', 'Essa pessoa não está no plano.', 'not_member');
  await revokeMember(db, rc, memberUid, logger);
  logger?.info?.('família: saiu', { owner: ownerUid, uid: memberUid, self });
  return { ok: true };
}

async function rotateCode(deps, ownerUid) {
  const { db } = deps;
  const ref = db.doc(`${FAMILIES}/${ownerUid}`);
  const snap = await ref.get();
  if (!snap.exists) throw new FamilyError('not-found', 'Você não tem plano de família.', 'no_family');
  const code = newCode();
  await ref.update({ inviteCode: code, updatedAt: FieldValue.serverTimestamp() });
  return { ok: true, code };
}

/**
 * Entrada da callable `familyAction`.
 *   peek {code}      de quem é o convite
 *   join {code}      entrar
 *   leave            membro sai
 *   remove {uid}     titular tira alguém
 *   rotate           titular troca o código (link antigo para de valer)
 */
async function handle(deps, uid, input) {
  if (!uid) throw new FamilyError('unauthenticated', 'Entre na sua conta.', 'needs_account');
  const action = String(input?.action || '');
  if (action === 'peek' || action === 'join') {
    const code = normalizeCode(input?.code);
    if (!code) throw new FamilyError('invalid-argument', 'Convite inválido.', 'invalid');
    return action === 'peek' ? peek(deps.db, uid, code) : join(deps, uid, code);
  }
  if (action === 'leave') {
    const doc = await familyOfMember(deps.db, uid);
    if (!doc) throw new FamilyError('not-found', 'Você não está em um plano de família.', 'not_member');
    return removeMember(deps, doc.id, uid, { self: true });
  }
  if (action === 'remove') {
    const member = String(input?.uid || '').trim();
    if (!member || member.length > 128) throw new FamilyError('invalid-argument', 'Pessoa inválida.', 'invalid');
    return removeMember(deps, uid, member);
  }
  if (action === 'rotate') return rotateCode(deps, uid);
  throw new FamilyError('invalid-argument', 'Ação desconhecida.', 'invalid');
}

/**
 * Conta excluída: sai da família em que estava (vaga volta para o
 * titular). Se era titular, o plano fica pausado e os membros perdem o
 * Plus (a assinatura da loja também morre com a conta).
 */
async function onAccountDeleted(deps, uid) {
  const { db, rc, logger } = deps;
  const asMember = await familyOfMember(db, uid);
  if (asMember) {
    await db.runTransaction(async (tx) => {
      const snap = await tx.get(asMember.ref);
      const members = { ...(snap.get('members') || {}) };
      delete members[uid];
      tx.update(asMember.ref, { members, memberIds: Object.keys(members) });
    });
  }
  const own = await db.doc(`${FAMILIES}/${uid}`).get();
  if (own.exists) {
    for (const m of Object.keys(own.get('members') || {})) {
      await revokeMember(db, rc, m, logger);
    }
    await own.ref.delete();
  }
}

module.exports = {
  familyTrial,
  FAMILY_PRODUCTS,
  GRACE_MS,
  FamilyError,
  seatsForProduct,
  familyActionFromEvent,
  joinDecision,
  membersOverSeats,
  paidPlusBlocks,
  newCode,
  normalizeCode,
  applyFamilyEvent,
  restoreOtherPromos,
  repairPending,
  mirrorPlus,
  writePlusFields,
  MANUAL_GRANTS,
  FAMILIES,
  handle,
  onAccountDeleted,
};
