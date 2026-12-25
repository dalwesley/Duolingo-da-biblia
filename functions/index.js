'use strict';

const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const { getAuth } = require('firebase-admin/auth');
const functions = require('firebase-functions/v1');
const { logger } = require('firebase-functions');
const { defineSecret } = require('firebase-functions/params');
const { isAllowed } = require('./content_filter');
const cornerPush = require('./corner_push');
const roomHeir = require('./room_heir');
const pushGate = require('./push_gate');

/**
 * Token FCM do peregrino: `users/{uid}/private/data` (app novo) ou
 * `users/{uid}` (versões antigas, até o próximo save migrar).
 */
async function fcmTokenOf(db, uid) {
  const priv = await db.doc(`users/${uid}/private/data`).get();
  const token = priv.data()?.fcmToken;
  if (typeof token === 'string' && token) return token;
  const pub = await db.doc(`users/${uid}`).get();
  return pub.data()?.fcmToken;
}

initializeApp();

/**
 * Quando alguém acena na companhia, empurra o parceiro (mesmo com o app fechado).
 * 1ª geração de propósito: o 1º deploy 2ª gen trava no Eventarc Service Agent.
 */
exports.onCompanionNudge = functions.firestore
  .document('companies/{code}')
  .onWrite(async (change, context) => {
    const after = change.after.exists ? change.after.data() : null;
    const before = change.before.exists ? change.before.data() : null;
    if (!after) return;

    const fromId = (after.nudgeFromId || '').trim();
    const day = after.nudgeDay || '';
    const message = (after.nudgeMessage || '').trim();
    if (!fromId || !day) return;

    const same =
      before &&
      before.nudgeFromId === fromId &&
      before.nudgeDay === day &&
      (before.nudgeMessage || '').trim() === message;
    if (same) return;

    const hostId = after.hostId || '';
    const guestId = after.guestId || '';
    const toId = fromId === hostId ? guestId : hostId;
    if (!toId || toId === fromId) {
      logger.info('aceno sem destinatário', { code: context.params.code });
      return;
    }

    const db = getFirestore();
    // Quem bloqueou não recebe nada de quem foi bloqueado (App Store 1.2).
    const blocked = await db.doc(`users/${toId}/blocks/${fromId}`).get();
    if (blocked.exists) {
      logger.info('aceno de bloqueado, sem push', { toId });
      return;
    }

    const token = await fcmTokenOf(db, toId);
    if (!token || typeof token !== 'string') {
      logger.info('destinatário sem token FCM', { toId });
      return;
    }
    if (!(await pushGate.allowPush(db, 'aceno', fromId, toId))) {
      logger.info('aceno: freio de push', { toId });
      return;
    }

    const fromName = await pushGate.senderName(db, fromId);
    // Texto escrito (Peregrino+) passa pelo filtro; barrado vira o padrão.
    const fallback = 'Um aceno na trilha. Vem caminhar.';
    const body = message && isAllowed(message) ? message : fallback;

    try {
      await getMessaging().send({
        token,
        notification: {
          title: `${fromName} te animou`,
          body,
        },
        data: {
          action: 'home',
          type: 'aceno',
        },
        android: {
          priority: 'high',
          notification: {
            channelId: 'trilha_habits',
            sound: 'default',
          },
        },
        apns: {
          payload: {
            aps: {
              sound: 'default',
            },
          },
        },
      });
      logger.info('push de aceno enviado', {
        toId,
        code: context.params.code,
      });
    } catch (err) {
      logger.error('falha no push de aceno', err);
    }
  });

/**
 * Quando alguém reconhece a cena ou uma medalha, avisa quem recebeu.
 * O aviso não diz o nome: quem não é Peregrino+ vê o coração, não quem foi.
 * O corpo não usa texto livre do remetente.
 */
exports.onRecognition = functions.firestore
  .document('users/{uid}/recognitions/{recognitionId}')
  .onCreate(async (snap, context) => {
    const data = snap.data() || {};
    const toId = context.params.uid;
    const fromId = (data.fromUid || '').trim();
    if (!fromId || fromId === toId) return;

    const db = getFirestore();
    const blocked = await db.doc(`users/${toId}/blocks/${fromId}`).get();
    if (blocked.exists) return;
    const token = await fcmTokenOf(db, toId);
    if (!token || typeof token !== 'string') {
      logger.info('reconhecimento sem token FCM', { toId });
      return;
    }
    if (!(await pushGate.allowPush(db, 'recognition', fromId, toId))) {
      logger.info('reconhecimento: freio de push', { toId });
      return;
    }

    const body = data.kind === 'medal'
      ? 'Reconheceu uma medalha sua.'
      : 'Reconheceu a sua cena.';

    try {
      await getMessaging().send({
        token,
        notification: {
          title: 'Alguém viu o seu passo',
          body,
        },
        data: {
          action: 'home',
          type: 'reconhecimento',
        },
        android: {
          priority: 'high',
          notification: {
            channelId: 'trilha_habits',
            sound: 'default',
          },
        },
        apns: {
          payload: {
            aps: {
              sound: 'default',
            },
          },
        },
      });
      logger.info('push de reconhecimento enviado', {
        toId,
        recognitionId: context.params.recognitionId,
      });
    } catch (err) {
      logger.error('falha no push de reconhecimento', err);
    }
  });

/** Mesmo teto do app (`kRoomMemberLimit`). */
const ROOM_MEMBER_LIMIT = 20;

/**
 * O app confere o teto antes de entrar, mas duas entradas ao mesmo tempo
 * passam. Aqui quem chegou depois do 20º sai da lista.
 */
/**
 * `rooms/{code}.memberCount`: quantos estão no grupo. Só o servidor grava;
 * as rules usam para exigir 3 pessoas antes de propósito, estudo, leitura
 * e fechamento da semana (o app também confere).
 */
async function syncRoomMemberCount(db, code) {
  try {
    const roomRef = db.doc(`rooms/${code}`);
    const agg = await db.collection(`rooms/${code}/members`).count().get();
    const n = agg.data().count;
    const room = await roomRef.get();
    if (!room.exists) return null;
    if (room.get('memberCount') !== n) {
      await roomRef.set({ memberCount: n }, { merge: true });
    }
    return n;
  } catch (e) {
    logger.warn('grupo: não contei os membros', { code, error: e.message });
    return null;
  }
}

/**
 * O trigger de entrada às vezes não dispara (evento perdido) e o grupo
 * fica com `memberCount` velho: as rules recusam propósito, estudo e
 * leitura. Quem é do grupo pede a recontagem e o app tenta de novo.
 */
exports.syncRoomMemberCount = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Entre na sua conta.');
  }
  const code = typeof data?.code === 'string' ? data.code.trim().toUpperCase() : '';
  if (!/^[A-Z0-9]{4,12}$/.test(code)) {
    throw new functions.https.HttpsError('invalid-argument', 'Código inválido.');
  }
  const db = getFirestore();
  const mine = await db.doc(`rooms/${code}/members/${context.auth.uid}`).get();
  if (!mine.exists) {
    throw new functions.https.HttpsError('permission-denied', 'Você não está neste grupo.');
  }
  return { count: await syncRoomMemberCount(db, code) };
});

/**
 * Saiu da lista. Se era o líder de um grupo aberto, a liderança passa para
 * quem caminhou por último (empate: quem entrou antes); sem mais ninguém,
 * o grupo é encerrado. O app novo passa a liderança antes de sair — aí o
 * líder já mudou e nada acontece aqui; apps antigos (até 1.1.1) saíam sem
 * passar e deixavam o grupo sem dono.
 */
exports.onRoomMemberDelete = functions.firestore
  .document('rooms/{code}/members/{uid}')
  .onDelete(async (_snap, context) => {
    const { code, uid } = context.params;
    const db = getFirestore();
    try {
      const result = await roomHeir.handOffRoom(db, db.doc(`rooms/${code}`), uid, { closeEmpty: true });
      if (result !== 'noop') logger.info('grupo: líder saiu', { code, uid, result });
    } catch (e) {
      logger.error('grupo: não passei a liderança', { code, uid, error: e.message });
    }
    await syncRoomMemberCount(db, code);
  });

exports.onRoomMemberCreate = functions.firestore
  .document('rooms/{code}/members/{uid}')
  .onCreate(async (snap, context) => {
    const { code, uid } = context.params;
    // `uid` no doc: a exclusão de conta e a moderação acham os grupos da
    // pessoa numa consulta só (account.roomsOf), sem passar grupo por grupo.
    // update, não set: membro que já saiu não volta como doc vazio.
    try {
      await snap.ref.update({ uid });
    } catch (err) {
      logger.info('membro sem uid (já saiu?)', { code, uid, err: err.message });
    }
    try {
      await roomMemberJoined(snap, context);
    } finally {
      await syncRoomMemberCount(getFirestore(), code);
    }
  });

async function roomMemberJoined(snap, context) {
    const { code, uid } = context.params;
    const db = getFirestore();
    const room = await db.doc(`rooms/${code}`).get();
    if (!room.exists) return;
    if (room.data()?.ownerId === uid) return;

    const members = await db.collection(`rooms/${code}/members`).get();
    if (members.size <= ROOM_MEMBER_LIMIT) {
      await attributeReferral(db, {
        inviteeUid: uid,
        inviterUid: room.data()?.ownerId,
        via: 'grupo',
        code,
      });
      return;
    }

    // Nem todo doc tem joinedAt (o save de progresso grava sem ele).
    const ownerId = room.data()?.ownerId;
    const byArrival = members.docs
      .filter((d) => d.id !== ownerId)
      .sort((a, b) => a.createTime.toMillis() - b.createTime.toMillis());
    const allowed = new Set(
      byArrival.slice(0, ROOM_MEMBER_LIMIT - 1).map((d) => d.id),
    );
    if (allowed.has(uid)) {
      await attributeReferral(db, { inviteeUid: uid, inviterUid: ownerId, via: 'grupo', code });
      return;
    }
    await snap.ref.delete();
    logger.info('grupo cheio, membro removido', { code, uid });
}

/**
 * Alguém do grupo chamou outra pessoa para estudar.
 * O corpo não usa texto livre do remetente.
 */
exports.onRoomNudge = functions.firestore
  .document('rooms/{code}/nudges/{toId}')
  .onWrite(async (change, context) => {
    const after = change.after.exists ? change.after.data() : null;
    if (!after) return;
    const before = change.before.exists ? change.before.data() : null;
    if (before && before.day === after.day) return;

    const { toId } = context.params;
    const fromId = (after.fromId || '').trim();
    if (!fromId || fromId === toId) return;

    const db = getFirestore();
    const blocked = await db.doc(`users/${toId}/blocks/${fromId}`).get();
    if (blocked.exists) {
      logger.info('chamado do grupo de bloqueado, sem push', { toId });
      return;
    }
    // Só quem é do grupo chama (a regra já exige; o gatilho confere).
    const member = await db.doc(`rooms/${context.params.code}/members/${fromId}`).get();
    if (!member.exists) return;
    const token = await fcmTokenOf(db, toId);
    if (!token || typeof token !== 'string') {
      logger.info('chamado do grupo sem token FCM', { toId });
      return;
    }
    if (!(await pushGate.allowPush(db, 'roomNudge', fromId, toId))) {
      logger.info('chamado do grupo: freio de push', { toId });
      return;
    }

    const fromName = await pushGate.senderName(db, fromId);
    const room = await db.doc(`rooms/${context.params.code}`).get();
    const roomName = pushGate.safeText(room.get('name') || after.roomName, 40, 'seu grupo');
    // Recado pronto escolhido no app (sem texto livre). App antigo não manda
    // `kind`: fica o chamado para estudar.
    const waves = {
      plan: `O propósito do grupo ${roomName} vai começar. Entra com a gente?`,
      pray: 'Estou orando por você.',
      cheer: `Força! O grupo ${roomName} está com você.`,
      miss: `Sentimos sua falta no grupo ${roomName}.`,
    };
    const wave = waves[after.kind];

    try {
      await getMessaging().send({
        token,
        notification: {
          title: wave ? `${fromName} acenou para você` : `${fromName} chamou você`,
          body: wave || `O grupo ${roomName} está estudando. Vem junto.`,
        },
        data: {
          action: 'home',
          type: 'grupo',
        },
        android: {
          priority: 'high',
          notification: {
            channelId: 'trilha_habits',
            sound: 'default',
          },
        },
        apns: {
          payload: {
            aps: {
              sound: 'default',
            },
          },
        },
      });
      logger.info('push de chamado do grupo enviado', {
        toId,
        code: context.params.code,
      });
    } catch (err) {
      logger.error('falha no push de chamado do grupo', err);
    }
  });

/**
 * Convite de companhia pelo nome (chamar alguém da Caravana). Avisa quando
 * o convite fica pendente para alguém novo — inclusive quando quem chamou
 * troca o destinatário.
 */
exports.onCompanionInvite = functions.firestore
  .document('companionInvites/{code}')
  .onWrite(async (change, context) => {
    const after = change.after.exists ? change.after.data() : null;
    if (!after || after.status !== 'pending') return;
    const before = change.before.exists ? change.before.data() : null;
    // Foto que a moderação tirou não volta pelo convite.
    try {
      const patch = await moderation.removedPhotoPatch(getFirestore(), before, after, [
        [after.fromUid, 'fromPhotoUrl'],
      ]);
      if (Object.keys(patch).length) {
        await change.after.ref.update(patch);
        after.fromPhotoUrl = null;
      }
    } catch (err) {
      logger.warn('convite de companhia: conferir foto tirada falhou', { err: err.message });
    }
    if (before && before.status === 'pending' && before.toUid === after.toUid) {
      return;
    }

    const toId = (after.toUid || '').trim();
    const fromId = (after.fromUid || '').trim();
    if (!toId || !fromId || toId === fromId) return;

    const db = getFirestore();
    const blocked = await db.doc(`users/${toId}/blocks/${fromId}`).get();
    if (blocked.exists) {
      logger.info('convite de companhia de bloqueado, sem push', { toId });
      return;
    }
    const token = await fcmTokenOf(db, toId);
    if (!token || typeof token !== 'string') {
      logger.info('convite de companhia sem token FCM', { toId });
      return;
    }
    if (!(await pushGate.allowPush(db, 'companionInvite', fromId, toId))) {
      logger.info('convite de companhia: freio de push', { toId });
      return;
    }

    const fromName = await pushGate.senderName(db, fromId);

    try {
      await getMessaging().send({
        token,
        notification: {
          title: `${fromName} te chamou`,
          body: 'Para caminhar junto na companhia. O convite está em Juntos.',
        },
        data: {
          action: 'league',
          type: 'companhia-convite',
        },
        android: {
          priority: 'high',
          notification: {
            channelId: 'trilha_habits',
            sound: 'default',
          },
        },
        apns: {
          payload: {
            aps: {
              sound: 'default',
            },
          },
        },
      });
      logger.info('push de convite de companhia enviado', {
        toId,
        code: context.params.code,
      });
    } catch (err) {
      logger.error('falha no push de convite de companhia', err);
    }
  });

/**
 * Convite de Desafio (Esquina): avisa quem foi chamado quando o convite
 * nasce. Bloqueado não gera push. Texto no idioma do app da pessoa.
 */
exports.onCornerInvite = functions.firestore
  .document('corners/{id}')
  .onCreate(async (snap, context) => {
    const corner = snap.data() || {};
    if (corner.status !== 'pending') return;
    const toId = String(corner.opponentId || '').trim();
    const fromId = String(corner.challengerId || '').trim();
    if (!toId || !fromId || toId === fromId) return;

    const db = getFirestore();
    // Convite repetido ou acima do teto do dia: recusado pelo servidor,
    // sem push.
    const refused = await cornerPush.inviteGate(db, context.params.id, corner, Date.now());
    if (refused) {
      await snap.ref.update({ status: 'declined', serverDeclined: refused });
      logger.info('convite de desafio recusado pelo servidor', { fromId, reason: refused });
      return;
    }
    const blocked = await db.doc(`users/${toId}/blocks/${fromId}`).get();
    if (blocked.exists) {
      logger.info('convite de desafio de bloqueado, sem push', { toId });
      return;
    }
    const priv = await db.doc(`users/${toId}/private/data`).get();
    const token = await fcmTokenOf(db, toId);
    if (!token || typeof token !== 'string') {
      logger.info('convite de desafio sem token FCM', { toId });
      return;
    }
    // Um push por par a cada 6 h: convite cancelado e refeito em série não
    // vira spam. Registro só do servidor (`cornerPushLog`, sem regra).
    const logRef = db.doc(`cornerPushLog/${cornerPush.pushPairKey(fromId, toId)}`);
    const nowMs = Date.now();
    const allowed = await db.runTransaction(async (tx) => {
      const last = await tx.get(logRef);
      if (!cornerPush.pushAllowed(last.exists ? last.data().lastMs : null, nowMs)) return false;
      tx.set(logRef, { fromId, toId, lastMs: nowMs, at: FieldValue.serverTimestamp() });
      return true;
    });
    if (!allowed) {
      logger.info('convite de desafio: push recente para o mesmo par, sem push', { toId });
      return;
    }
    if (!(await pushGate.allowPush(db, 'cornerInvite', fromId, toId, nowMs))) {
      logger.info('convite de desafio: teto do dia de quem recebe, sem push', { toId });
      return;
    }
    // Nome do perfil de quem chamou, não o campo do doc (que o aparelho
    // escreve): título do push não vira texto livre.
    const lang = cornerPush.langOf(priv.data());
    const { title, body } = cornerPush.inviteCopy(corner, lang, await pushGate.senderName(db, fromId, lang));
    try {
      await getMessaging().send({
        token,
        notification: { title, body },
        data: { action: 'home', type: 'desafio-convite' },
        android: {
          priority: 'high',
          notification: { channelId: 'trilha_habits', sound: 'default' },
        },
        apns: { payload: { aps: { sound: 'default' } } },
      });
      logger.info('push de convite de desafio enviado', {
        toId,
        id: context.params.id,
        kind: corner.kind || 'scenes',
      });
    } catch (err) {
      logger.error('falha no push de convite de desafio', err);
    }
  });

/**
 * Convite de grupo dentro do app. Só avisa quando o status vira pending
 * (convite novo ou reenvio depois de uma recusa).
 */
exports.onRoomInvite = functions.firestore
  .document('roomInvites/{id}')
  .onWrite(async (change) => {
    const after = change.after.exists ? change.after.data() : null;
    if (!after || after.status !== 'pending') return;
    const before = change.before.exists ? change.before.data() : null;
    // Pendente que continua pendente não chama de novo — a não ser que o
    // líder tenha assumido o convite de outro membro.
    if (before && before.status === 'pending' && before.fromUid === after.fromUid) return;

    const toId = (after.toUid || '').trim();
    const fromId = (after.fromUid || '').trim();
    if (!toId || !fromId || toId === fromId) return;

    const db = getFirestore();
    const blocked = await db.doc(`users/${toId}/blocks/${fromId}`).get();
    if (blocked.exists) {
      logger.info('convite de grupo de bloqueado, sem push', { toId });
      return;
    }
    const token = await fcmTokenOf(db, toId);
    if (!token || typeof token !== 'string') {
      logger.info('convite de grupo sem token FCM', { toId });
      return;
    }
    if (!(await pushGate.allowPush(db, 'roomInvite', fromId, toId))) {
      logger.info('convite de grupo: freio de push', { toId });
      return;
    }

    const fromName = await pushGate.senderName(db, fromId);
    const room = after.roomCode ? await db.doc(`rooms/${after.roomCode}`).get() : null;
    const roomName = pushGate.safeText(room?.get('name') || after.roomName, 40, 'um grupo');

    try {
      await getMessaging().send({
        token,
        notification: {
          title: `${fromName} te chamou`,
          body: `Entra no grupo ${roomName}. O convite está em Juntos.`,
        },
        data: {
          action: 'league',
          type: 'grupo-convite',
        },
        android: {
          priority: 'high',
          notification: {
            channelId: 'trilha_habits',
            sound: 'default',
          },
        },
        apns: {
          payload: {
            aps: {
              sound: 'default',
            },
          },
        },
      });
      logger.info('push de convite de grupo enviado', { toId, id: change.after.id });
    } catch (err) {
      logger.error('falha no push de convite de grupo', err);
    }
  });

const SITE_ORIGINS = new Set([
  'https://stway.com.br',
  'https://www.stway.com.br',
  'https://stway-app.web.app',
  'https://stway-app.firebaseapp.com',
]);

function clip(value, max) {
  if (typeof value !== 'string') return '';
  return value.replace(/\s+/g, ' ').trim().slice(0, max);
}

function validEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) && email.length <= 120;
}

function phoneDigits(value) {
  return clip(value, 30).replace(/\D/g, '');
}

/**
 * Tetos do formulário do site, além dos 5 por e-mail por dia: no total
 * (por hora e por dia, contra robô que troca de e-mail) e por IP.
 */
const SITE_FORM_LIMITS = { globalHour: 60, globalDay: 300, ipHour: 5, ipDay: 15 };

/**
 * IP de quem enviou. Pelo Hosting (/api/form) vem em `fastly-client-ip`;
 * direto na função, o primeiro do `x-forwarded-for`. Dá para forjar
 * chamando a função direto: o teto por IP é o melhor possível, o total
 * é a trava de verdade.
 */
function siteFormIp(req) {
  const fastly = clip(req.get('fastly-client-ip') || '', 64);
  if (fastly) return fastly;
  const first = String(req.get('x-forwarded-for') || '').split(',')[0];
  return clip(first, 64) || clip(String(req.ip || ''), 64);
}

/** IP com hash e o dia (nenhum IP cru fica guardado; dias não se ligam). */
function siteFormIpKey(ip, day) {
  return require('crypto').createHash('sha256').update(`stway-site-form|${day}|${ip}`).digest('hex').slice(0, 32);
}

/**
 * Conta o envio nos tetos, em transação. Devolve null (passa), 'global'
 * ou 'ip'. Contadores em `siteFormRate/{id}` (sem regra = só o servidor),
 * com `expireAt`: a função agendada pruneSiteFormRate apaga os vencidos.
 */
async function siteFormGate(db, ip, nowMs = Date.now()) {
  const iso = new Date(nowMs).toISOString();
  const hour = iso.slice(0, 13).replace(/[-T]/g, '');
  const day = iso.slice(0, 10).replace(/-/g, '');
  const refs = { gh: db.doc(`siteFormRate/g_h_${hour}`), gd: db.doc(`siteFormRate/g_d_${day}`) };
  if (ip) {
    const key = siteFormIpKey(ip, day);
    refs.ih = db.doc(`siteFormRate/ip_h_${hour}_${key}`);
    refs.id = db.doc(`siteFormRate/ip_d_${day}_${key}`);
  }
  const L = SITE_FORM_LIMITS;
  return db.runTransaction(async (tx) => {
    const keys = Object.keys(refs);
    const snaps = await Promise.all(keys.map((k) => tx.get(refs[k])));
    const n = {};
    keys.forEach((k, i) => {
      n[k] = snaps[i].exists ? Number(snaps[i].get('count')) || 0 : 0;
    });
    if (n.gh >= L.globalHour || n.gd >= L.globalDay) return 'global';
    if (refs.ih && (n.ih >= L.ipHour || n.id >= L.ipDay)) return 'ip';
    const expireAt = new Date(nowMs + 2 * 24 * 3600 * 1000);
    for (const k of keys) tx.set(refs[k], { count: n[k] + 1, expireAt });
    return null;
  });
}

/** Contadores do formulário do site vencidos (`expireAt`), uma vez por dia. */
exports.pruneSiteFormRate = functions.pubsub
  .schedule('every 24 hours')
  .onRun(async () => {
    const removed = await siteFormRate.pruneSiteFormRate(getFirestore());
    if (removed) logger.info('formulário do site: contadores apagados', { removed });
  });

const siteFormRate = require('./site_form_rate');

/**
 * Formulários do site público (lista de espera iOS / tester e fale conosco).
 * Grava em site_inbox. O console do Firestore lê; o cliente não.
 */
exports.submitSiteForm = functions
  .region('us-central1')
  .https.onRequest(async (req, res) => {
    res.set('Cache-Control', 'no-store');
    if (req.method !== 'POST') {
      res.status(405).json({ ok: false, error: 'Use POST.' });
      return;
    }

    // O navegador sempre manda Origin no POST (mesmo do próprio site, via
    // /api/form): sem ela é script, não o formulário.
    const origin = req.get('origin');
    if (!origin || !SITE_ORIGINS.has(origin)) {
      res.status(403).json({ ok: false, error: 'Origem não permitida.' });
      return;
    }

    const body = req.body && typeof req.body === 'object' ? req.body : {};
    if (clip(body.website, 200)) {
      res.status(200).json({ ok: true });
      return;
    }

    const kind = body.kind === 'contact' ? 'contact' : body.kind === 'tester' ? 'tester' : '';
    const name = clip(body.name, 80);
    const email = clip(body.email, 120).toLowerCase();
    const phone = clip(body.phone, 30);
    const platform = clip(body.platform, 12);
    const subject = clip(body.subject, 120);
    const message = clip(body.message, 1500);
    const consent = body.consent === 'sim' || body.consent === true;

    if (!kind) {
      res.status(400).json({ ok: false, error: 'Formulário inválido.' });
      return;
    }
    if (name.length < 2) {
      res.status(400).json({ ok: false, error: 'Escreva seu nome.' });
      return;
    }
    if (!validEmail(email)) {
      res.status(400).json({ ok: false, error: 'E-mail inválido.' });
      return;
    }
    if (!consent) {
      res.status(400).json({ ok: false, error: 'Confirme o uso dos dados para continuar.' });
      return;
    }

    if (kind === 'tester') {
      if (phoneDigits(phone).length < 10) {
        res.status(400).json({ ok: false, error: 'Informe um celular com DDD.' });
        return;
      }
      if (!['android', 'ios', 'both'].includes(platform)) {
        res.status(400).json({ ok: false, error: 'Escolha o aparelho.' });
        return;
      }
    } else if (message.length < 8) {
      res.status(400).json({ ok: false, error: 'Escreva a mensagem.' });
      return;
    }

    const db = getFirestore();
    try {
      let gate;
      try {
        gate = await siteFormGate(db, siteFormIp(req));
      } catch (e) {
        // Contador disputado demais (enxurrada): espera, não grava.
        logger.warn('formulário do site: contador ocupado', { error: e.message });
        gate = 'busy';
      }
      if (gate) {
        if (gate !== 'busy') logger.warn('formulário do site: teto', { gate });
        res.status(429).json({
          ok: false,
          error: 'Muitas mensagens agora. Tente de novo mais tarde.',
        });
        return;
      }

      const prior = await db.collection('site_inbox').where('email', '==', email).limit(10).get();
      const dayAgo = Date.now() - 24 * 60 * 60 * 1000;
      const recent = prior.docs.filter((doc) => {
        const created = doc.get('createdAt');
        return created && typeof created.toMillis === 'function' && created.toMillis() > dayAgo;
      });
      if (recent.length >= 5) {
        res.status(429).json({
          ok: false,
          error: 'Este e-mail já enviou várias mensagens hoje. Tente amanhã.',
        });
        return;
      }

      await db.collection('site_inbox').add({
        kind,
        name,
        email,
        phone: kind === 'tester' ? phone : '',
        platform: kind === 'tester' ? platform : '',
        subject: kind === 'contact' ? subject : '',
        message,
        status: 'new',
        source: 'stway-app',
        createdAt: FieldValue.serverTimestamp(),
      });
      res.status(200).json({ ok: true });
    } catch (err) {
      logger.error('falha no formulário do site', err);
      res.status(500).json({ ok: false, error: 'Não foi possível enviar. Tente de novo em instantes.' });
    }
  });

// ---- Peregrino+: webhook do RevenueCat (ver revenuecat.js) ---------------

const revenueCat = require('./revenuecat');
const insights = require('./admin_insights');

// Mesmo valor do "Authorization header" do webhook no RevenueCat.
// `firebase functions:secrets:set REVENUECAT_WEBHOOK_AUTH`. O
// `functions.config()` antigo foi removido no firebase-functions v7 e
// derrubava toda chamada com 500.
const revenueCatWebhookAuth = defineSecret('REVENUECAT_WEBHOOK_AUTH');

const referral = require('./referral');

// Chave secreta (sk_...) da API REST do RevenueCat: concede o mês
// promocional. `firebase functions:secrets:set REVENUECAT_SECRET_KEY`.
const revenueCatSecretKey = defineSecret('REVENUECAT_SECRET_KEY');

/**
 * Grava `users/{uid}.plus*` (e o selo, no apoio avulso) a partir do
 * RevenueCat. Sem o segredo configurado, 503 — nunca grava sem conferir.
 */
exports.revenueCatWebhook = functions
  .runWith({ secrets: [revenueCatWebhookAuth, revenueCatSecretKey] })
  .region('us-central1')
  .https.onRequest(async (req, res) => {
    res.set('Cache-Control', 'no-store');
    const secret = revenueCatWebhookAuth.value() || '';
    if (!secret) {
      res.status(503).json({ ok: false, error: 'Webhook não configurado.' });
      return;
    }
    if (req.method !== 'POST') {
      res.status(405).json({ ok: false, error: 'Use POST.' });
      return;
    }
    // Carimbo para o painel (Hoje › Webhook): nunca derruba a entrega.
    const stamp = (outcome, event, error) =>
      insights.recordWebhook(getFirestore(), { outcome, event, error }).catch((e) =>
        logger.warn('revenuecat: carimbo falhou', { error: e.message }),
      );
    if (!revenueCat.authorized(req.get('authorization'), secret)) {
      await stamp('unauthorized');
      res.status(401).json({ ok: false, error: 'Não autorizado.' });
      return;
    }
    const event = req.body && req.body.event;
    try {
      const out = await revenueCat.applyEvent(getFirestore(), event, {
        rc: referralRc(),
        // Teste com compra de mentira: ligue só enquanto testa.
        allowSandbox: process.env.REVENUECAT_ALLOW_SANDBOX === '1',
      });
      await referralFromEvent(getFirestore(), event);
      // Ordem dos eventos da família: family.js (lastEventAtMs no doc dela;
      // a marca do titular mistura a assinatura individual).
      const fam = await familyFromEvent(getFirestore(), event);
      await stamp(out || fam ? 'ok' : 'ignored', event);
      if (!out) {
        // Evento que não muda o Plus nem ocupa vaga de Pioneiro.
        res.status(200).json({ ok: true, ignored: true });
        return;
      }
      logger.info('revenuecat: estado gravado', {
        uid: out.uid,
        type: event && event.type,
        pioneer: out.pioneer,
        skipped: out.skipped,
      });
      if (out.pioneerAlert === 'over') {
        logger.error('pioneiro: vagas acima do limite', {
          count: out.pioneerCount,
          cap: revenueCat.PIONEER_CAP,
        });
      } else if (out.pioneerAlert === 'near') {
        logger.warn('pioneiro: vagas acabando', {
          count: out.pioneerCount,
          cap: revenueCat.PIONEER_CAP,
        });
      }
      res.status(200).json({ ok: true });
    } catch (err) {
      logger.error('revenuecat: falha ao gravar', err);
      await stamp('error', event, err && err.message);
      res.status(500).json({ ok: false, error: 'Falha ao gravar.' });
    }
  });

// ---- Casal e Família (ver family.js) ----------------------------------------

const family = require('./family');

/**
 * Depois do estado Plus gravado: compra, renovação ou fim de um plano de
 * família cria, estende ou pausa `families/{titular}` e o Plus dos
 * membros. Falha na transação da família devolve erro (500): a loja
 * reenvia o evento (o resto do webhook é idempotente). Concessão que falha
 * por membro fica marcada (plusGrantPending) para o reparo de hora em hora.
 */
async function familyFromEvent(db, event) {
  const rc = referralRc();
  if (!rc) return null;
  try {
    return await family.applyFamilyEvent(db, rc, event, logger, {
      allowSandbox: process.env.REVENUECAT_ALLOW_SANDBOX === '1',
    });
  } catch (e) {
    logger.error('família: falha no webhook', { error: e.message });
    throw e;
  }
}

/** App: entrar, sair, tirar alguém, trocar o código (ver family.js). */
exports.familyAction = functions
  .region('us-central1')
  .runWith({ secrets: [revenueCatSecretKey], timeoutSeconds: 60, memory: '256MB' })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'Entre na sua conta.', { reason: 'needs_account' });
    }
    try {
      return await family.handle(
        { db: getFirestore(), rc: referralRc(), logger },
        context.auth.uid,
        data || {},
      );
    } catch (e) {
      if (e instanceof family.FamilyError) {
        throw new functions.https.HttpsError(e.code, e.message, { reason: e.reason });
      }
      logger.error('família: falhou', { error: e.message, action: data?.action });
      throw new functions.https.HttpsError('internal', 'Não deu certo agora. Tente de novo.', { reason: 'failed' });
    }
  });

// ---- Convite que vira assinatura (ver referral.js) --------------------------

/**
 * Quando a conta foi criada (Auth), ou null (conta sumiu). `undefined`
 * quando o Auth falhou: idade desconhecida, não "conta antiga".
 */
async function accountCreatedAtMs(uid) {
  try {
    const user = await getAuth().getUser(uid);
    const ms = Date.parse(user.metadata?.creationTime || '');
    return Number.isFinite(ms) ? ms : null;
  } catch (e) {
    if (e?.code === 'auth/user-not-found') return null;
    logger.warn('indicação: não consegui ler a idade da conta', { uid, error: e?.message });
    return undefined;
  }
}

/**
 * Atribuição nunca derruba o trigger que a chama. Lê a idade da conta do
 * convidado: conta nova entra em "quem você trouxe" (referral.js).
 */
async function attributeReferral(db, input) {
  try {
    const inviteeCreatedAtMs = await accountCreatedAtMs(input.inviteeUid);
    const saved = await referral.attribute(db, {
      ...input,
      inviteeCreatedAtMs,
      inviteeAgeUnknown: inviteeCreatedAtMs === undefined,
    });
    if (saved) logger.info('indicação: convite atribuído', input);
  } catch (e) {
    logger.error('indicação: falha ao atribuir', { ...input, error: e.message });
  }
}

function referralRc() {
  // Até a chave real entrar, o segredo pode guardar um marcador
  // ("pendente"): sem `sk_`, a indicação fica desligada (só a atribuição corre).
  const key = (revenueCatSecretKey.value() || '').trim();
  return key.startsWith('sk_') ? referral.revenueCatClient(key) : null;
}

/**
 * Depois do estado Plus gravado: 1º pagamento do convidado conta o mês
 * de quem convidou; Plus que acabou solta um mês guardado. Falha aqui
 * só loga — o webhook já gravou o principal e não deve ser reenviado.
 */
async function referralFromEvent(db, event) {
  const rc = referralRc();
  if (!rc) return;
  const allowSandbox = process.env.REFERRAL_ALLOW_SANDBOX === '1';
  try {
    const paid = referral.paidUidFromEvent(event, { allowSandbox });
    if (paid) await referral.rewardInviter(db, rc, paid, logger);
    const expired = referral.expiredUidFromEvent(event);
    if (expired) await referral.releaseBanked(db, rc, expired, logger);
  } catch (e) {
    logger.error('indicação: falha no webhook', { error: e.message });
  }
}

/** Companhia aceita pelo link: quem entra de convidado foi chamado pelo host. */
exports.onCompanionJoinReferral = functions.firestore
  .document('companies/{code}')
  .onWrite(async (change, context) => {
    const after = change.after.exists ? change.after.data() : null;
    const before = change.before.exists ? change.before.data() : null;
    const guest = (after && after.guestId) || '';
    if (!guest || (before && before.guestId === guest)) return;
    await attributeReferral(getFirestore(), {
      inviteeUid: guest,
      inviterUid: after.hostId,
      via: 'companhia',
      code: context.params.code,
    });
  });

/** Passe de trilha resgatado: quem recebeu foi chamado por quem deu. */
exports.onTrailGiftReferral = functions.firestore
  .document('trailGifts/{code}')
  .onUpdate(async (change, context) => {
    const before = change.before.data() || {};
    const after = change.after.data() || {};
    if (!after.toUid || before.toUid) return;
    const db = getFirestore();
    await attributeReferral(db, {
      inviteeUid: after.toUid,
      inviterUid: after.fromUid,
      via: 'passe',
      code: context.params.code,
    });
    await notifyTrailGiftRedeemed(db, after, context.params.code);
  });

/**
 * Avisa quem deu que o passe foi recebido: fecha o ciclo do presente.
 * Falha de push não desfaz nada (o resgate já está gravado).
 */
async function notifyTrailGiftRedeemed(db, gift, code) {
  const fromUid = gift.fromUid || '';
  const toUid = gift.toUid || '';
  if (!fromUid || !toUid || fromUid === toUid) return;
  try {
    const blocked = await db.doc(`users/${fromUid}/blocks/${toUid}`).get();
    if (blocked.exists) return;
    const token = await fcmTokenOf(db, fromUid);
    if (!token || typeof token !== 'string') return;
    let trailTitle = '';
    const slug = gift.trailSlug || '';
    if (slug) {
      const trail = await db.doc(`content_trails/${slug}`).get();
      const title = trail.data()?.title;
      if (typeof title === 'string') trailTitle = title.trim();
    }
    // Nome do perfil de quem recebeu, filtrado (o `toName` do passe é
    // texto que o aparelho escreve).
    const name = await pushGate.senderName(db, toUid);
    const body = trailTitle
      ? `Sua assinatura liberou ${trailTitle} inteira para essa pessoa.`
      : 'Sua assinatura liberou uma trilha inteira para essa pessoa.';
    await getMessaging().send({
      token,
      notification: { title: `${name} recebeu seu passe de trilha 🎁`, body },
      data: { action: 'home', type: 'passe' },
      android: {
        priority: 'high',
        notification: { channelId: 'trilha_habits', sound: 'default' },
      },
      apns: { payload: { aps: { sound: 'default' } } },
    });
    logger.info('push de passe recebido enviado', { fromUid, code });
  } catch (err) {
    logger.error('falha no push de passe recebido', err);
  }
}

// ---- Link pessoal de convite (ver invite_link.js) ---------------------------

const inviteLink = require('./invite_link');

function inviteLinkHttpsError(e) {
  if (e instanceof inviteLink.InviteLinkError) {
    return new functions.https.HttpsError(e.code, e.message);
  }
  logger.error('link de convite: falhou', { error: e.message });
  return new functions.https.HttpsError('internal', 'Falhou. Tente de novo.');
}

/** O app pede o próprio link: { code }. */
exports.inviteLinkCode = functions.https.onCall(async (_data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Entre na sua conta.');
  }
  try {
    return { code: await inviteLink.codeFor(getFirestore(), context.auth.uid) };
  } catch (e) {
    throw inviteLinkHttpsError(e);
  }
});

/**
 * Quem chegou por um link resgata o código (deep link, colado ou Install
 * Referrer). Atribui a indicação e avisa quem convidou.
 */
exports.claimInviteLink = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Entre na sua conta.');
  }
  const db = getFirestore();
  let out;
  try {
    out = await inviteLink.claim(
      { db, auth: getAuth(), attribute: referral.attribute },
      context.auth.uid,
      data?.code,
    );
  } catch (e) {
    throw inviteLinkHttpsError(e);
  }
  if (out.attributed) {
    logger.info('indicação: link atribuído', { invitee: context.auth.uid, inviter: out.inviterUid });
    await notifyInviteLinkJoined(db, out.inviterUid, context.auth.uid);
  }
  return { attributed: out.attributed, inviterName: out.inviterName || '', reason: out.reason || null };
});

/** Avisa quem convidou que alguém entrou pelo link. Falha só loga. */
async function notifyInviteLinkJoined(db, inviterUid, inviteeUid) {
  try {
    const blocked = await db.doc(`users/${inviterUid}/blocks/${inviteeUid}`).get();
    if (blocked.exists) return;
    const token = await fcmTokenOf(db, inviterUid);
    if (!token || typeof token !== 'string') return;
    if (!(await pushGate.allowPush(db, 'inviteJoin', inviteeUid, inviterUid))) return;
    const priv = await db.doc(`users/${inviterUid}/private/data`).get();
    const lang = cornerPush.langOf(priv.data());
    const name = await pushGate.senderName(db, inviteeUid, lang);
    const copy = {
      pt: [`${name} entrou pelo seu convite`, 'Se assinar o Peregrino+, você ganha 1 mês.'],
      en: [`${name} joined through your invite`, 'If they subscribe to Peregrino+, you get 1 month.'],
      es: [`${name} entró por tu invitación`, 'Si se suscribe a Peregrino+, ganas 1 mes.'],
    }[lang];
    await getMessaging().send({
      token,
      notification: { title: copy[0], body: copy[1] },
      data: { action: 'home', type: 'convite-link' },
      android: {
        priority: 'high',
        notification: { channelId: 'trilha_habits', sound: 'default' },
      },
      apns: { payload: { aps: { sound: 'default' } } },
    });
  } catch (err) {
    logger.error('falha no push de link de convite', err);
  }
}

/** Mês guardado de quem ficou sem Plus (fim do mês dado ou da assinatura). */
exports.releaseReferralMonths = functions
  .runWith({ secrets: [revenueCatSecretKey] })
  .pubsub.schedule('every 60 minutes')
  .onRun(async () => {
    const rc = referralRc();
    if (!rc) return;
    const released = await referral.releaseAllBanked(getFirestore(), rc, logger);
    if (released) logger.info('indicação: meses guardados entregues', { released });
  });

// ---- Prêmio do Advento (ver advent.js) -------------------------------------

const advent = require('./advent');

/** Cena do Advento terminada: confere os horários e grava a prova. */
exports.onAdventSceneDone = functions
  .runWith({ secrets: [revenueCatSecretKey] })
  .firestore.document('seasonWalks/{campaign}/scenes/{id}')
  .onUpdate(async (change, context) => {
    const before = change.before.data() || {};
    const after = change.after.data() || {};
    if (before.state !== 'start' || after.state !== 'done') return;
    const db = getFirestore();
    const cfg = await advent.loadConfig(db, context.params.campaign);
    if (!cfg) return;
    const uid = String(after.uid || '');
    if (!uid || context.params.id !== `${uid}_${after.day}`) return;
    try {
      const out = await advent.onSceneDone(
        db,
        cfg,
        {
          uid,
          day: after.day,
          startMs: advent.msOf(change.after.createTime),
          doneMs: advent.msOf(change.after.updateTime),
          ref: change.after.ref,
        },
        logger,
      );
      if (!out.accepted) {
        // `pending`: sem cena no registro ainda; a varredura confere depois.
        logger.info(out.pending ? 'advento: cena aguardando registro' : 'advento: cena recusada', {
          uid, day: after.day, reason: out.reason,
        });
        return;
      }
      if (out.completed) {
        await advent.evaluateAround(db, cfg, uid, {
          rc: referralRc(),
          release: referral.releaseBanked,
          logger,
        });
      }
    } catch (e) {
      logger.error('advento: falha na prova', { uid, error: e.message });
    }
  });

/**
 * De meia em meia hora durante a campanha: tira a foto do dia 1 (uma vez)
 * e recalcula quem concluiu (cobre duas conclusões ao mesmo tempo).
 */
exports.adventTick = functions
  .runWith({ secrets: [revenueCatSecretKey], timeoutSeconds: 300, memory: '512MB' })
  .pubsub.schedule('every 30 minutes')
  .onRun(async () => {
    const db = getFirestore();
    const now = Date.now();
    for (const id of Object.keys(advent.DEFAULTS)) {
      const cfg = await advent.loadConfig(db, id);
      if (!cfg) continue;
      // Até 3 dias depois do prazo (meses que ficaram na fila).
      if (now > cfg.deadlineMs + 3 * advent.DAY_MS) continue;
      try {
        await advent.takeRosterIfDue(db, cfg, now, logger);
        if (now >= cfg.rosterAtMs) {
          const delta = await advent.sweep(db, cfg, {
            rc: referralRc(),
            release: referral.releaseBanked,
            logger,
          });
          if (delta) logger.info('advento: varredura', { id, delta });
        }
      } catch (e) {
        logger.error('advento: falha na rodada', { id, error: e.message });
      }
    }
  });

// ---- Caravana: salas e fechamento semanal (league.js) — em pausa ------------
// Com a base pequena a Caravana é um ranking só, o do mês, e o nível sobe no
// app por semanas firmes. As salas semanais (`assignCohort`, `settleWeek`)
// ficam em league.js para voltar quando houver gente para encher salas.

// ---- Exclusão de conta (ver account.js) -----------------------------------

const account = require('./account');

/** Conta apagada no app (ou no Console): limpa o rastro no Firestore. */
exports.onAuthUserDelete = functions
  .runWith({ timeoutSeconds: 300, memory: '256MB', secrets: [revenueCatSecretKey] })
  .auth.user()
  .onDelete(async (user) => {
    // Família antes do resto: libera a vaga (membro) ou tira o Plus dos
    // membros (titular). Falha não segura a limpeza.
    try {
      await family.onAccountDeleted({ db: getFirestore(), rc: referralRc(), logger }, user.uid);
    } catch (e) {
      logger.error('conta: falha ao sair da família', { uid: user.uid, error: e.message });
    }
    const failed = await account.purgeUserData(getFirestore(), user.uid, logger);
    logger.info('conta: excluída', { uid: user.uid, failed });
  });

const moderation = require('./moderation');
const plusCodes = require('./plus_codes');

/** "Tenho um código" no app: libera o Peregrino+ (ver plus_codes.js). */
exports.redeemPlusCode = functions
  .region('us-central1')
  .runWith({ secrets: [revenueCatSecretKey], timeoutSeconds: 60 })
  .https.onCall(async (data, context) => {
    // Visitante (login anônimo) perderia o Plus junto com o aparelho.
    if (!context.auth || context.auth.token?.firebase?.sign_in_provider === 'anonymous') {
      throw new functions.https.HttpsError('unauthenticated', 'Entre na sua conta.', { reason: 'account' });
    }
    try {
      return await plusCodes.redeem(
        { db: getFirestore(), revenueCat: referralRc(), logger },
        context.auth.uid,
        data?.code,
      );
    } catch (e) {
      if (e instanceof plusCodes.PlusCodeError) {
        throw new functions.https.HttpsError(e.code, e.message, { reason: e.reason, ...e.extra });
      }
      logger.error('código de Plus: falhou', { error: e.message });
      throw new functions.https.HttpsError('internal', 'Falhou. Tente de novo.', { reason: 'unavailable' });
    }
  });

/** Painel admin: ver e moderar uma conta (ver moderation.js). */
exports.moderateUser = functions
  .region('us-central1')
  .runWith({ secrets: [revenueCatSecretKey], timeoutSeconds: 120, memory: '256MB' })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'Entre no painel.');
    }
    try {
      return await moderation.moderate(
        {
          db: getFirestore(),
          auth: getAuth(),
          messaging: getMessaging(),
          fcmTokenOf,
          logger,
          revenueCat: referralRc(),
        },
        { uid: context.auth.uid, email: context.auth.token?.email },
        data || {},
      );
    } catch (e) {
      if (e instanceof moderation.ModerationError) {
        throw new functions.https.HttpsError(e.code, e.message);
      }
      logger.error('moderação: falhou', { error: e.message, action: data?.action });
      throw new functions.https.HttpsError('internal', e.message || 'Falhou.');
    }
  });

/**
 * Nome trocado pela moderação: o app antigo regrava o nome de antes no
 * backup; aqui o nome neutro volta para perfil, placares, grupos e
 * companhias. Foto tirada que o app regravou sai de novo. Só lê
 * `moderation/{uid}` quando `userName` ou `photoUrl` mudou.
 */
exports.onUserNameLock = functions.firestore
  .document('users/{uid}')
  .onUpdate(async (change, context) => {
    try {
      await moderation.enforceNameLock(
        { db: getFirestore(), logger },
        context.params.uid,
        change.before.data(),
        change.after.data(),
      );
    } catch (e) {
      logger.error('moderação: trava de nome falhou', { error: e.message });
    }
    // Foto tirada pela moderação que o app regravou (a do login).
    try {
      await moderation.enforcePhotoLock(
        { db: getFirestore(), logger },
        context.params.uid,
        change.before.data(),
        change.after.data(),
      );
    } catch (e) {
      logger.error('moderação: trava de foto falhou', { error: e.message });
    }
  });

/** Suspensão vencida: reativa o login (de hora em hora). */
exports.liftSuspensions = functions
  // Cada chamada ao RevenueCat espera até 8 s: com ele fora do ar, 60 s
  // (o padrão) não dava para a fila.
  .runWith({ secrets: [revenueCatSecretKey], timeoutSeconds: 300 })
  .pubsub.schedule('every 60 minutes')
  .onRun(async () => {
    const lifted = await moderation.liftExpired({ db: getFirestore(), auth: getAuth(), logger });
    if (lifted) logger.info('moderação: suspensões encerradas', { lifted });
    const revenueCat = referralRc();
    // Plus dado no painel que venceu sai do doc (selo, passe, aceno).
    await moderation.expireManualPlus({ db: getFirestore(), logger, revenueCat });
    // Revogar/devolver promocional que falhou no RevenueCat.
    try {
      const fixed = await family.repairPending(getFirestore(), revenueCat, logger);
      if (fixed) logger.info('plus: pendências resolvidas', { fixed });
    } catch (e) {
      logger.error('plus: pendências falharam', { error: e.message });
    }
  });

// ---- Etapa do mês da Caravana (ver caravan.js) ----------------------------

const caravan = require('./caravan');

/**
 * Progresso salvo: recontar as cenas do mês que mudou (meta coletiva) e os
 * passos das cenas novas do `sceneLog` (base do catálogo, todas cheias, trava de
 * 40/dia contra adulteração).
 */
exports.onProgressScenes = functions.firestore
  .document('users/{uid}/private/{docId}')
  .onWrite(async (change, context) => {
    if (context.params.docId !== 'data') return;
    // Conta apagada: account.js já remove as linhas da Caravana; recontar
    // aqui recriaria a linha a partir do registro que ainda não sumiu.
    if (!change.after.exists) return;
    const before = change.before.exists ? change.before.data() : {};
    const after = change.after.data();
    const db = getFirestore();
    const uid = context.params.uid;
    // Cada parte no seu try: uma falha (registro de cenas grande demais,
    // disputa com a Fornalha) não pode deixar a leitura sem registro, que o
    // fechamento usa no Guardião.
    // Marca do "Apagar progresso": o app novo grava também no privado; o
    // antigo só no público (gravado logo depois deste doc — se ainda não
    // chegou, o próximo save aplica).
    let epoch = Number(after.progressEpoch) || 0;
    if (typeof after.progressEpoch !== 'number') {
      try {
        epoch = Number((await db.doc(`users/${uid}`).get()).get('progressEpoch')) || 0;
      } catch (err) {
        logger.warn('marca do reset não lida', { uid, err: err.message });
      }
    }
    let months = [];
    try {
      ({ months } = await caravan.syncProgress(db, uid, before, after, FieldValue, Date.now(), { epoch }));
    } catch (err) {
      logger.error('registro de cenas da Caravana falhou', { uid, err });
    }
    try {
      await caravanBoards.syncReading(
        db,
        uid,
        before.bibleChapterReadOn,
        after.bibleChapterReadOn,
        FieldValue,
      );
    } catch (err) {
      logger.error('placar da Caravana (leitura) falhou', { uid, err });
    }
    // Placares ao vivo dos prêmios (caravan_boards.js): Companhia.
    try {
      await caravanBoards.syncPairs(db, uid, months, FieldValue);
    } catch (err) {
      logger.error('placar da Caravana (dupla) falhou', { uid, err });
    }
    // Desafio só conta com a cena no registro: a cena pode subir depois do
    // `DoneAt` do desafio.
    try {
      await caravanBoards.recountChallenges(db, uid, months, FieldValue);
    } catch (err) {
      logger.error('placar da Caravana (desafio) falhou', { uid, err });
    }
  });

const caravanBoards = require('./caravan_boards');

/**
 * Companhia mudou de membros ou acabou: recontar as duplas do mês corrente
 * dos dois lados (quem saiu perde a linha; quem entrou ganha).
 */
exports.onCompanyBoards = functions.firestore
  .document('companies/{code}')
  .onWrite(async (change) => {
    const before = change.before.exists ? change.before.data() : null;
    const after = change.after.exists ? change.after.data() : null;
    const uids = caravanBoards.companyMembersChanged(before, after);
    if (!uids.length) return;
    const month = caravan.brDay(Date.now()).slice(0, 7);
    const db = getFirestore();
    for (const uid of uids) {
      try {
        await caravanBoards.syncPairs(db, uid, [month], FieldValue);
      } catch (err) {
        logger.error('placar da Caravana (dupla) falhou', { uid, err });
      }
    }
  });

/** Desafio concluído (ou desfeito): recontar o placar Desafio do mês. */
exports.onCornerBoards = functions.firestore
  .document('corners/{id}')
  .onWrite(async (change) => {
    const before = change.before.exists ? change.before.data() : null;
    const after = change.after.exists ? change.after.data() : null;
    // Foto que a moderação tirou não volta pelo Desafio.
    if (after) {
      try {
        const patch = await moderation.removedPhotoPatch(getFirestore(), before, after, [
          [after.challengerId, 'challengerPhotoUrl'],
          [after.opponentId, 'opponentPhotoUrl'],
        ]);
        if (Object.keys(patch).length) await change.after.ref.update(patch);
      } catch (err) {
        logger.warn('desafio: conferir foto tirada falhou', { err: err.message });
      }
    }
    // Desafio Fornalha: o placar que vale é o que o servidor corrigiu.
    if (after?.kind === 'fornalha') {
      try {
        await fornalha.verifyCorner(getFirestore(), change.after.ref, after, { FieldValue });
      } catch (err) {
        logger.error('desafio fornalha: conferir placar falhou', { err });
      }
    }
    if (!caravanBoards.cornerChanged(before, after)) return;
    await caravanBoards.syncChallenges(getFirestore(), before, after, FieldValue);
  });

// ---- Caravana: fechamento do mês (ver month_close.js) -------------------------

const monthClose = require('./month_close');

/**
 * Dia 2 às 00:05 (Brasília): fecha o mês anterior (pódio + títulos) e avisa
 * só quem ganhou algo. Já fechado não muda (congelado).
 */
/**
 * Fecha o mês anterior e avisa quem ganhou. Mês já fechado não muda nem
 * avisa de novo: a segunda e a terceira passada (settleCaravanMonthRetry)
 * só agem se a primeira falhou.
 */
async function settleCaravanNow(run) {
  const db = getFirestore();
  const month = monthClose.monthToSettle(Date.now());
  const res = await monthClose.settleMonth(db, FieldValue, month);
  if (res.skipped) {
    logger.info('caravana: mês já fechado', { month, run });
    return;
  }
  const { close, inputs } = res;
  logger.info('caravana: mês fechado', {
    month,
    run,
    walkers: close.walkers,
    winners: close.winnerIds.length,
    titles: Object.keys(close.titles),
    skipped: close.skipped || [],
  });
  for (const [uid, awards] of monthClose.awardsByUid(close)) {
    const person = inputs.people.get(uid);
    if (!person || !person.notifications) continue;
    const token = await fcmTokenOf(db, uid);
    if (!token || typeof token !== 'string') continue;
    const { title, body } = monthClose.winnerCopy(month, awards, cornerPush.langOf({ settings: { language: person.lang } }));
    try {
      await getMessaging().send({
        token,
        notification: { title, body },
        data: { action: 'home', type: 'caravana-mes', month },
        android: {
          priority: 'high',
          notification: { channelId: 'trilha_habits', sound: 'default' },
        },
        apns: { payload: { aps: { sound: 'default' } } },
      });
    } catch (err) {
      logger.warn('caravana: falha no push do mês', { uid, error: err.message });
    }
  }
}

exports.settleCaravanMonth = functions
  .runWith({ timeoutSeconds: 540, memory: '1GB' })
  .pubsub.schedule('5 0 2 * *')
  .timeZone('America/Sao_Paulo')
  .onRun(() => settleCaravanNow('first'));

// Segunda chance: se a passada das 00:05 falhou, fecha às 06:00 ou 12:00.
exports.settleCaravanMonthRetry = functions
  .runWith({ timeoutSeconds: 540, memory: '1GB' })
  .pubsub.schedule('0 6,12 2 * *')
  .timeZone('America/Sao_Paulo')
  .onRun(() => settleCaravanNow('retry'));

// ---- Fornalha: perguntas do dia (3; 7 no domingo), iguais para todos (ver fornalha.js) -----

const fornalha = require('./fornalha');

/** Grava a Fornalha de hoje e de amanhã (se faltar). Brasília. Roda de hora
 * em hora: se amanhã não montou, tenta de novo antes da virada do dia. */
exports.fornalhaTick = functions
  .runWith({ timeoutSeconds: 300, memory: '512MB' })
  .pubsub.schedule('10 * * * *')
  .timeZone('America/Sao_Paulo')
  .onRun(async () => {
    const created = await fornalha.ensureDays(getFirestore(), FieldValue, Date.now(), logger);
    if (created.length) logger.info('fornalha: dias gravados', { created });
    // Desafios Fornalha de dias já fechados: lado sem entrega no servidor
    // volta a "não jogou" e o desafio ganha verifiedAt (o app paga a aposta).
    try {
      const swept = await fornalha.sweepClosedCorners(getFirestore(), FieldValue, Date.now(), logger);
      if (swept.length) logger.info('desafio fornalha: varredura', { swept });
    } catch (err) {
      logger.error('desafio fornalha: varredura falhou', { err });
    }
  });

/** Entrega da Fornalha: corrige no servidor e grava uma vez por dia. */
exports.fornalhaSubmit = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Entre na sua conta.', { reason: 'needs_account' });
  }
  try {
    const res = await fornalha.submit(
      { db: getFirestore(), FieldValue },
      context.auth.uid,
      data || {},
    );
    if (!res.already) {
      // Desafio Fornalha do dia: troca o placar do aparelho pelo corrigido e
      // preenche o lado de quem jogou sem internet (não perde por W.O.).
      await fornalha.verifyCornersOf(getFirestore(), context.auth.uid, data.day, { FieldValue })
        .catch((err) => logger.error('desafio fornalha: conferir após entrega falhou', { err }));
    }
    return res;
  } catch (e) {
    if (e instanceof fornalha.FornalhaError) {
      throw new functions.https.HttpsError(e.code, e.message, { reason: e.reason });
    }
    logger.error('fornalha: falha na entrega', e);
    throw new functions.https.HttpsError('internal', 'Não deu para entregar agora.');
  }
});

/** Confere uma resposta da Fornalha (app novo): o gabarito fica no servidor
 * e a primeira resposta de cada pergunta vale (fornalha.js check). */
exports.fornalhaCheck = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Entre na sua conta.', { reason: 'needs_account' });
  }
  try {
    return await fornalha.check(
      { db: getFirestore(), FieldValue },
      context.auth.uid,
      data || {},
    );
  } catch (e) {
    if (e instanceof fornalha.FornalhaError) {
      throw new functions.https.HttpsError(e.code, e.message, { reason: e.reason });
    }
    logger.error('fornalha: falha ao conferir', e);
    throw new functions.https.HttpsError('internal', 'Não deu para conferir agora.');
  }
});
