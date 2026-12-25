'use strict';

/**
 * Códigos de Peregrino+ ("Tenho um código" no app): a equipe cria um lote
 * no painel, manda cada código para uma pessoa e o app resgata aqui.
 *
 *   plusCodeCampaigns/{id}   { name, days, quantity, usesPerCode, expiresMs,
 *                              createdMs, createdBy, cancelled, redeemed }
 *   plusCodes/{CODIGO}       { campaignId, n, uses, maxUses, sentMs }
 *   plusCodeRedemptions/{campanha_uid}
 *                            { uid, campaignId, code, status, atMs, untilMs }
 *   plusCodeAttempts/{uid}   { fails, sinceMs }
 *
 * Nada disso tem regra de cliente: só o servidor lê e grava.
 *
 * O resgate reserva o código numa transação (status `pending`) e só depois
 * chama o RevenueCat. Se ele falhar, ou a função cair no meio, a reserva
 * fica com a conta: tentar de novo continua dela, sem gastar outro uso.
 */

const { randomInt } = require('node:crypto');
const { FieldValue } = require('firebase-admin/firestore');
const family = require('./family');

const CAMPAIGNS = 'plusCodeCampaigns';
const CODES = 'plusCodes';
const REDEMPTIONS = 'plusCodeRedemptions';
const ATTEMPTS = 'plusCodeAttempts';
const LOG = 'moderation_log';

const DAY_MS = 86_400_000;
const HOUR_MS = 3_600_000;
const PLUS_DAYS = new Set([7, 30, 90]);
const MAX_CODES = 500;
const MAX_USES = 1000;
/** Códigos errados por conta em 1 hora, antes de pedir para esperar. */
const MAX_FAILS = 8;

/** Sem I, O, 0 e 1 (igual aos outros códigos do app). */
const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const PREFIX = 'PLUS-';
const LENGTH = 6;

/** [reason] é o que o app traduz; [message] é só para o log e o painel. */
class PlusCodeError extends Error {
  constructor(code, reason, message, extra = {}) {
    super(message);
    this.code = code;
    this.reason = reason;
    this.extra = extra;
  }
}

function newCode(random = randomInt) {
  let s = PREFIX;
  for (let i = 0; i < LENGTH; i += 1) s += ALPHABET[random(ALPHABET.length)];
  return s;
}

/** "plus 7k4m9q" → "PLUS-7K4M9Q"; null se não tem a forma de um código. */
function cleanCode(raw) {
  const m = /^PLUS[-\s]?([A-HJ-NP-Z2-9]{6})$/.exec(String(raw || '').trim().toUpperCase());
  return m ? PREFIX + m[1] : null;
}

/** Fim do dia "AAAA-MM-DD" em Brasília (UTC−3), ou null. */
function endOfDayMs(ymd) {
  const text = String(ymd || '');
  if (!/^\d{4}-\d{2}-\d{2}$/.test(text)) return null;
  const ms = Date.parse(`${text}T23:59:59.999-03:00`);
  if (!Number.isFinite(ms)) return null;
  // "2027-02-31" não vira 3 de março.
  return new Date(ms - 3 * HOUR_MS).toISOString().slice(0, 10) === text ? ms : null;
}

// ---- App: resgate ----------------------------------------------------------

function invalid() {
  return new PlusCodeError('not-found', 'invalid', 'Código não encontrado.');
}

/** Barra quem errou demais na última hora. */
async function checkAttempts(db, uid, now) {
  const snap = await db.doc(`${ATTEMPTS}/${uid}`).get();
  if (!snap.exists) return;
  if (now - Number(snap.get('sinceMs') || 0) >= HOUR_MS) return;
  if (Number(snap.get('fails') || 0) >= MAX_FAILS) {
    throw new PlusCodeError('resource-exhausted', 'tooMany', 'Muitas tentativas. Espere uma hora.');
  }
}

async function countFail(db, uid, now) {
  const ref = db.doc(`${ATTEMPTS}/${uid}`);
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const since = snap.exists ? Number(snap.get('sinceMs') || 0) : 0;
    const fresh = now - since < HOUR_MS;
    tx.set(ref, {
      fails: (fresh ? Number(snap.get('fails') || 0) : 0) + 1,
      sinceMs: fresh ? since : now,
    });
  });
}

/**
 * Resgata [rawCode] para [uid]. Devolve { days, untilMs }. Recusa com
 * PlusCodeError; nenhum motivo de recusa gasta o código.
 */
async function redeem({ db, revenueCat, logger }, uid, rawCode, now = Date.now()) {
  await checkAttempts(db, uid, now);
  const code = cleanCode(rawCode);
  const codeRef = code && db.doc(`${CODES}/${code}`);
  const found = codeRef && (await codeRef.get());
  if (!found || !found.exists) {
    await countFail(db, uid, now);
    throw invalid();
  }
  if (!revenueCat) {
    throw new PlusCodeError('unavailable', 'unavailable', 'RevenueCat sem chave.');
  }

  const campaignId = found.get('campaignId');
  const campaignRef = db.doc(`${CAMPAIGNS}/${campaignId}`);
  const redemptionRef = db.doc(`${REDEMPTIONS}/${campaignId}_${uid}`);

  // Reserva que ficou no meio: continua, mesmo que o RevenueCat já mostre o
  // Plus (a concessão pode ter saído e a resposta se perdido).
  const before = await redemptionRef.get();
  const resuming = before.exists && before.get('status') === 'pending';
  if (before.exists && !resuming) {
    throw new PlusCodeError('already-exists', 'already', 'Esta conta já usou um código desta ação.');
  }
  if (!resuming) {
    let active;
    try {
      active = await revenueCat.hasPlus(uid, now);
    } catch (e) {
      logger.warn('código de Plus: RevenueCat não respondeu', { uid, error: e.message });
      throw new PlusCodeError('unavailable', 'unavailable', 'RevenueCat não respondeu.');
    }
    if (active) {
      throw new PlusCodeError('failed-precondition', 'hasPlus', 'Esta conta já tem o Peregrino+.');
    }
  }

  const campaign = await db.runTransaction(async (tx) => {
    const [codeSnap, campaignSnap, mine] = await Promise.all([
      tx.get(codeRef),
      tx.get(campaignRef),
      tx.get(redemptionRef),
    ]);
    if (!campaignSnap.exists || !codeSnap.exists) throw invalid();
    const c = campaignSnap.data();
    if (mine.exists) {
      if (mine.get('status') === 'pending') return c;
      throw new PlusCodeError('already-exists', 'already', 'Esta conta já usou um código desta ação.');
    }
    if (c.cancelled === true) {
      throw new PlusCodeError('failed-precondition', 'cancelled', 'Código cancelado.');
    }
    const uses = Number(codeSnap.get('uses') || 0);
    if (uses >= Number(codeSnap.get('maxUses') || 1)) {
      throw new PlusCodeError('failed-precondition', 'used', 'Código já usado.');
    }
    if (now > c.expiresMs) {
      throw new PlusCodeError('failed-precondition', 'expired', 'Código vencido.', { expiresMs: c.expiresMs });
    }
    tx.update(codeRef, { uses: uses + 1 });
    tx.update(campaignRef, { redeemed: Number(c.redeemed || 0) + 1 });
    tx.set(redemptionRef, { uid, campaignId, code, status: 'pending', atMs: now, untilMs: null });
    return c;
  });

  // Mesma concessão do "Dar Plus" do painel: promocional no RevenueCat,
  // registro para devolver depois de uma revogação e espelho no perfil.
  const untilMs = now + campaign.days * DAY_MS;
  try {
    await revenueCat.grantUntil(uid, untilMs);
    await db.doc(`${family.MANUAL_GRANTS}/${uid}`).set({
      untilMs,
      by: `codigo:${campaignId}`,
      at: FieldValue.serverTimestamp(),
    });
    await family.writePlusFields(db, uid, {
      plusActive: true,
      plusInTrial: false,
      plusExpiresAt: new Date(untilMs).toISOString(),
      plusManual: true,
    });
    await redemptionRef.update({ status: 'done', untilMs });
  } catch (e) {
    logger.error('código de Plus: falha ao conceder', { uid, campaignId, error: e.message });
    throw new PlusCodeError('unavailable', 'unavailable', 'Falha ao liberar. A reserva continua desta conta.');
  }
  // O Plus já está liberado: histórico que falha não vira erro no app.
  try {
    await db.collection(LOG).add({
      uid,
      action: 'plusCode',
      reason: `Código ${code} · ${campaign.name}`,
      details: { days: campaign.days, campaignId, code, revenueCat: true },
      by: 'codigo',
      at: FieldValue.serverTimestamp(),
    });
  } catch (e) {
    logger.warn('código de Plus: histórico falhou', { uid, error: e.message });
  }
  logger.info('código de Plus resgatado', { uid, campaignId });
  return { days: campaign.days, untilMs };
}

// ---- Painel (moderateUser, só admin) ---------------------------------------

function bad(message) {
  return new PlusCodeError('invalid-argument', 'input', message);
}

function wholeNumber(value, min, max, label) {
  const n = Number(value);
  if (!Number.isInteger(n) || n < min || n > max) throw bad(`${label}: de ${min} a ${max}.`);
  return n;
}

async function create(db, caller, input, now = Date.now()) {
  const name = String(input?.name || '').trim().slice(0, 80);
  if (name.length < 3) throw bad('Dê um nome à ação.');
  const days = Number(input?.days);
  if (!PLUS_DAYS.has(days)) throw bad('Prazo do Plus inválido.');
  const quantity = wholeNumber(input?.quantity, 1, MAX_CODES, 'Quantidade');
  const usesPerCode = wholeNumber(input?.usesPerCode ?? 1, 1, MAX_USES, 'Usos por código');
  const expiresMs = endOfDayMs(input?.expiresOn);
  if (!expiresMs) throw bad('Validade inválida.');
  if (expiresMs <= now) throw bad('A validade já passou.');

  const codes = new Set();
  while (codes.size < quantity) codes.add(newCode());
  const id = newCode().slice(PREFIX.length) + now.toString(36);
  // A ação entra por último: nunca aparece no painel pela metade.
  const all = [...codes];
  for (let i = 0; i < all.length; i += 400) {
    const batch = db.batch();
    all.slice(i, i + 400).forEach((code, k) => {
      // create: código que já existe derruba o lote em vez de ser trocado.
      batch.create(db.doc(`${CODES}/${code}`), {
        campaignId: id,
        n: i + k + 1,
        uses: 0,
        maxUses: usesPerCode,
        sentMs: null,
      });
    });
    await batch.commit();
  }
  await db.doc(`${CAMPAIGNS}/${id}`).set({
    name,
    days,
    quantity,
    usesPerCode,
    expiresMs,
    createdMs: now,
    createdBy: caller.uid,
    cancelled: false,
    redeemed: 0,
  });
  return { id };
}

async function list(db) {
  const snap = await db.collection(CAMPAIGNS).get();
  return {
    campaigns: snap.docs
      .map((d) => ({ id: d.id, ...d.data() }))
      .sort((a, b) => b.createdMs - a.createdMs),
  };
}

async function campaignOf(db, input) {
  const id = String(input?.id || '');
  if (!/^[A-Za-z0-9]{1,40}$/.test(id)) throw bad('Ação inválida.');
  const snap = await db.doc(`${CAMPAIGNS}/${id}`).get();
  if (!snap.exists) throw new PlusCodeError('not-found', 'input', 'Ação não encontrada.');
  return { id, ...snap.data() };
}

async function detail(db, input) {
  const campaign = await campaignOf(db, input);
  const [codes, redemptions] = await Promise.all([
    db.collection(CODES).where('campaignId', '==', campaign.id).get(),
    db.collection(REDEMPTIONS).where('campaignId', '==', campaign.id).get(),
  ]);
  const rows = redemptions.docs.map((d) => d.data()).sort((a, b) => b.atMs - a.atMs);
  const names = new Map();
  for (let i = 0; i < rows.length; i += 100) {
    const refs = rows.slice(i, i + 100).map((r) => db.doc(`users/${r.uid}`));
    for (const s of await db.getAll(...refs)) names.set(s.id, s.exists ? s.get('userName') || s.get('name') || '' : '');
  }
  return {
    campaign,
    codes: codes.docs
      .map((d) => ({ code: d.id, n: d.get('n'), uses: d.get('uses'), maxUses: d.get('maxUses'), sentMs: d.get('sentMs') || null }))
      .sort((a, b) => a.n - b.n),
    redemptions: rows.map((r) => ({
      uid: r.uid,
      name: names.get(r.uid) || '',
      code: r.code,
      status: r.status,
      atMs: r.atMs,
      untilMs: r.untilMs,
    })),
  };
}

async function markSent(db, input, now = Date.now()) {
  const code = cleanCode(input?.code);
  if (!code) throw bad('Código inválido.');
  const ref = db.doc(`${CODES}/${code}`);
  if (!(await ref.get()).exists) throw new PlusCodeError('not-found', 'input', 'Código não encontrado.');
  const sentMs = input?.sent === false ? null : now;
  await ref.update({ sentMs });
  return { sentMs };
}

async function cancel(db, input) {
  const { id } = await campaignOf(db, input);
  await db.doc(`${CAMPAIGNS}/${id}`).update({ cancelled: true });
  return { ok: true };
}

/** Ações do painel; quem chama já conferiu que é admin. */
async function admin(db, caller, action, input) {
  if (action === 'plusCodesList') return list(db);
  if (action === 'plusCodesCreate') return create(db, caller, input);
  if (action === 'plusCodesDetail') return detail(db, input);
  if (action === 'plusCodesSent') return markSent(db, input);
  if (action === 'plusCodesCancel') return cancel(db, input);
  throw bad('Ação desconhecida.');
}

/** Conta apagada: some o vínculo com a pessoa; a contagem da ação fica. */
async function forget(db, uid) {
  const mine = await db.collection(REDEMPTIONS).where('uid', '==', uid).get();
  await Promise.all([
    ...mine.docs.map((d) => d.ref.delete()),
    db.doc(`${ATTEMPTS}/${uid}`).delete(),
  ]);
}

module.exports = { PlusCodeError, admin, cleanCode, create, endOfDayMs, forget, newCode, redeem };
