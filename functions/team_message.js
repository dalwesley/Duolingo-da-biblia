'use strict';

/**
 * Mensagem da equipe para um grupo de contas (painel → Suporte → filtro →
 * "Mandar mensagem"). Ex.: quem não fez nenhuma cena ou parou na 1ª.
 *
 * Só push (título e texto escritos pelo admin; o toque abre o início do app).
 * Não grava aviso em `users/{uid}/notices`: o app mostra lá só avisos da
 * moderação, com o Anan triste.
 *
 * Fica de fora: conta da equipe, suspensa ou inativa, e quem recebeu outra
 * mensagem nos últimos 7 dias (`moderation/{uid}.lastTeamMessageAt`).
 * `dryRun` só conta. Cada envio vira um doc em `team_messages` (só o admin lê).
 *
 * Token que o Google diz que morreu (app removido, dados apagados, token
 * trocado) é apagado do perfil, se ainda for o mesmo: na próxima contagem a
 * pessoa entra como "sem aparelho" em vez de "recebe" e depois "falhou".
 * O app grava um token novo quando a pessoa abre com notificação ligada.
 */

const { FieldValue, Timestamp } = require('firebase-admin/firestore');

const MAX_UIDS = 500;
const COOLDOWN_MS = 7 * 24 * 3600 * 1000;
const TITLE_MAX = 60;
const BODY_MAX = 180;
const CHUNK = 20;
const DEAD_TOKEN = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
]);

class TeamMessageError extends Error {
  constructor(code, message) {
    super(message);
    this.code = code;
  }
}

function cleanUids(raw) {
  const out = [];
  const seen = new Set();
  if (!Array.isArray(raw)) return out;
  for (const item of raw) {
    const uid = String(item || '').trim();
    if (!uid || uid.length > 128 || seen.has(uid)) continue;
    seen.add(uid);
    out.push(uid);
  }
  return out;
}

function millis(v) {
  if (!v) return 0;
  if (typeof v.toMillis === 'function') return v.toMillis();
  const n = Date.parse(v);
  return Number.isNaN(n) ? 0 : n;
}

/** Apaga o token morto onde ele ainda estiver (privado e perfil antigo). */
async function dropDeadToken(db, uid, token) {
  let n = 0;
  for (const ref of [db.doc(`users/${uid}/private/data`), db.doc(`users/${uid}`)]) {
    const snap = await ref.get();
    if (!snap.exists || snap.data()?.fcmToken !== token) continue;
    await ref.update({ fcmToken: FieldValue.delete() });
    n += 1;
  }
  return n > 0;
}

/** Por que a conta fica de fora (ou null se recebe). */
async function skipReason(db, uid, now) {
  const [team, mod] = await Promise.all([
    db.doc(`admin_users/${uid}`).get(),
    db.doc(`moderation/${uid}`).get(),
  ]);
  if (team.exists) return 'team';
  const m = mod.exists ? mod.data() || {} : {};
  const until = millis(m.until);
  if (m.state === 'banned') return 'moderated';
  if (m.state === 'suspended' && (!until || until > now)) return 'moderated';
  if (now - millis(m.lastTeamMessageAt) < COOLDOWN_MS) return 'recent';
  return null;
}

/**
 * @param {{ db, messaging, fcmTokenOf, logger }} deps
 * @param {{ uid: string, email?: string }} caller  (já conferido como admin)
 * @param {{ uids: string[], title?: string, body?: string, segment?: string, dryRun?: boolean }} input
 */
async function sendTeamMessage(deps, caller, input) {
  const { db, messaging, fcmTokenOf, logger } = deps;
  const uids = cleanUids(input?.uids);
  if (!uids.length) throw new TeamMessageError('invalid-argument', 'Nenhuma conta na lista.');
  if (uids.length > MAX_UIDS) {
    throw new TeamMessageError('invalid-argument', `No máximo ${MAX_UIDS} contas por envio.`);
  }
  const dryRun = input?.dryRun === true;
  const title = String(input?.title || '').trim();
  const body = String(input?.body || '').trim();
  const segment = String(input?.segment || '').trim().slice(0, 80);
  if (!dryRun) {
    if (title.length < 3 || title.length > TITLE_MAX) {
      throw new TeamMessageError('invalid-argument', `Título entre 3 e ${TITLE_MAX} caracteres.`);
    }
    if (body.length < 5 || body.length > BODY_MAX) {
      throw new TeamMessageError('invalid-argument', `Texto entre 5 e ${BODY_MAX} caracteres.`);
    }
  }

  const now = Date.now();
  const counts = {
    total: uids.length, team: 0, moderated: 0, recent: 0, noToken: 0, ready: 0, sent: 0, failed: 0, deadTokens: 0,
  };
  const targets = [];
  for (let i = 0; i < uids.length; i += CHUNK) {
    const chunk = uids.slice(i, i + CHUNK);
    const rows = await Promise.all(chunk.map(async (uid) => {
      const why = await skipReason(db, uid, now);
      if (why) return { uid, why };
      const token = await fcmTokenOf(db, uid);
      return token ? { uid, token } : { uid, why: 'noToken' };
    }));
    for (const r of rows) {
      if (r.why) counts[r.why] += 1;
      else targets.push(r);
    }
  }
  counts.ready = targets.length;
  if (dryRun) return counts;

  const sentUids = [];
  const failedUids = [];
  const errors = {};
  for (let i = 0; i < targets.length; i += CHUNK) {
    const chunk = targets.slice(i, i + CHUNK);
    await Promise.all(chunk.map(async ({ uid, token }) => {
      try {
        await messaging.send({
          token,
          notification: { title, body },
          data: { type: 'team_message', action: 'home' },
        });
        sentUids.push(uid);
        await db.doc(`moderation/${uid}`).set(
          { lastTeamMessageAt: FieldValue.serverTimestamp() },
          { merge: true },
        );
      } catch (e) {
        counts.failed += 1;
        failedUids.push(uid);
        const code = String(e?.code || e?.message || 'erro');
        errors[code] = (errors[code] || 0) + 1;
        if (DEAD_TOKEN.has(code)) {
          try {
            if (await dropDeadToken(db, uid, token)) counts.deadTokens += 1;
          } catch (err) {
            logger?.warn?.('mensagem da equipe: token morto não apagado', { uid, error: err?.message });
          }
        }
      }
    }));
  }
  counts.sent = sentUids.length;

  await db.collection('team_messages').add({
    title,
    body,
    segment,
    by: caller.uid,
    byEmail: caller.email || null,
    at: Timestamp.now(),
    counts,
    errors,
    uids: sentUids,
    failedUids,
  });
  logger?.info?.('mensagem da equipe', { segment, ...counts });
  return { ...counts, errors };
}

/**
 * Mensagens da equipe que uma conta recebeu (ou em que o push falhou), mais
 * novas primeiro. Lida pelo servidor: `team_messages` não abre para o cliente.
 */
async function messagesFor(db, uid) {
  const [sent, failed] = await Promise.all([
    db.collection('team_messages').where('uids', 'array-contains', uid).limit(50).get(),
    db.collection('team_messages').where('failedUids', 'array-contains', uid).limit(50).get(),
  ]);
  const row = (d, status) => {
    const m = d.data() || {};
    return {
      id: d.id,
      status,
      title: m.title || '',
      body: m.body || '',
      segment: m.segment || '',
      at: millis(m.at),
      by: m.byEmail || m.by || '',
    };
  };
  return [
    ...sent.docs.map((d) => row(d, 'sent')),
    ...failed.docs.map((d) => row(d, 'failed')),
  ].sort((a, b) => b.at - a.at);
}

module.exports = { messagesFor, sendTeamMessage, TeamMessageError, MAX_UIDS, TITLE_MAX, BODY_MAX };
