'use strict';

/**
 * Link pessoal de convite: stway.com.br/i/CODIGO (um por pessoa, para
 * quantos quiser). Quem entra por ele fica atribuído a quem convidou
 * (referral.js, via 'link'): se pagar o Peregrino+, quem convidou ganha
 * 1 mês, com as mesmas regras dos outros convites.
 *
 * `inviteLinks/{CODIGO}` = { uid, createdAt }. Só o servidor lê e grava
 * (sem regra = negado): o app pede o próprio código e resgata o de
 * outro por callable.
 */

const { FieldValue } = require('firebase-admin/firestore');

/** Sem 0/O/1/I (lê-se em voz alta e não confunde). */
const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const CODE_LENGTH = 7;
/** Só conta para conta nova: link pessoal é para quem chega agora. */
const CLAIM_WINDOW_MS = 30 * 24 * 3600 * 1000;

class InviteLinkError extends Error {
  constructor(code, message) {
    super(message);
    this.code = code;
  }
}

function newCode(random = Math.random) {
  let out = '';
  for (let i = 0; i < CODE_LENGTH; i++) {
    out += ALPHABET[Math.floor(random() * ALPHABET.length)];
  }
  return out;
}

/** Código válido (maiúsculas, alfabeto do link) ou null. */
function cleanCode(raw) {
  const code = String(raw || '').trim().toUpperCase();
  if (code.length !== CODE_LENGTH) return null;
  for (const ch of code) if (!ALPHABET.includes(ch)) return null;
  return code;
}

/**
 * Pode resgatar? Conta criada há pouco, com login de verdade (não
 * anônima: o app só resgata depois do login; conta anônima em série
 * inflava "quem você trouxe") e não é o próprio link. O teto de trazidos
 * por dia fica em referral.attribute.
 * @returns {null|string} motivo da recusa, ou null se pode.
 */
function claimRefusal({ inviteeUid, inviterUid, createdAtMs, now, anonymous = false }) {
  if (!inviterUid) return 'not_found';
  if (inviterUid === inviteeUid) return 'own_link';
  if (anonymous) return 'anonymous';
  if (!Number.isFinite(createdAtMs) || now - createdAtMs > CLAIM_WINDOW_MS) {
    return 'old_account';
  }
  return null;
}

/** O código da pessoa (cria na primeira vez). */
async function codeFor(db, uid) {
  const found = await db.collection('inviteLinks').where('uid', '==', uid).limit(1).get();
  if (!found.empty) return found.docs[0].id;
  for (let tries = 0; tries < 8; tries++) {
    const code = newCode();
    const ref = db.doc(`inviteLinks/${code}`);
    const created = await db.runTransaction(async (tx) => {
      const snap = await tx.get(ref);
      if (snap.exists) return false;
      tx.set(ref, { uid, createdAt: FieldValue.serverTimestamp() });
      return true;
    });
    if (created) return code;
  }
  throw new InviteLinkError('resource-exhausted', 'Não deu para criar o link. Tente de novo.');
}

/**
 * Resgate do link por quem entrou. Devolve { attributed, inviterName }.
 * `attribute` é referral.attribute (primeira atribuição vale; quem já é
 * Plus pago não conta).
 */
async function claim({ db, auth, attribute, now = Date.now() }, inviteeUid, rawCode) {
  const code = cleanCode(rawCode);
  if (!code) throw new InviteLinkError('invalid-argument', 'Código inválido.');
  const link = await db.doc(`inviteLinks/${code}`).get();
  const inviterUid = link.exists ? link.get('uid') : null;
  let createdAtMs = null;
  let anonymous = false;
  try {
    const user = await auth.getUser(inviteeUid);
    createdAtMs = Date.parse(user.metadata?.creationTime || '');
    // Conta anônima do Firebase não tem provedor (Google, Apple, e-mail).
    anonymous = Array.isArray(user.providerData) && user.providerData.length === 0;
  } catch (e) {
    // Falha passageira do Auth não pode virar "conta antiga" (o app apaga
    // o código): devolve erro e o app tenta de novo depois.
    if (e?.code !== 'auth/user-not-found') {
      throw new InviteLinkError('unavailable', 'Tente de novo em instantes.');
    }
    createdAtMs = null;
  }
  const refusal = claimRefusal({ inviteeUid, inviterUid, createdAtMs, now, anonymous });
  if (refusal === 'not_found') {
    throw new InviteLinkError('not-found', 'Este convite não existe.');
  }
  if (refusal) return { attributed: false, reason: refusal };
  const attributed = await attribute(db, {
    inviteeUid,
    inviterUid,
    via: 'link',
    code,
    inviteeCreatedAtMs: createdAtMs,
    now,
  });
  const inviter = await db.doc(`users/${inviterUid}`).get();
  const name = String(inviter.get('userName') || '').trim().split(/\s+/)[0] || '';
  return { attributed, inviterUid, inviterName: name };
}

module.exports = {
  ALPHABET,
  CODE_LENGTH,
  CLAIM_WINDOW_MS,
  InviteLinkError,
  newCode,
  cleanCode,
  claimRefusal,
  codeFor,
  claim,
};
