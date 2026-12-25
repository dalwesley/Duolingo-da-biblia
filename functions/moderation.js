'use strict';

/**
 * Moderação de peregrinos (painel admin → callable `moderateUser`).
 *
 * Base: Termos de Uso ("podemos remover o conteúdo, trocar o nome ou a foto,
 * e suspender ou excluir a conta de quem abusou") e App Store 1.2.
 *
 * Toda ação exige motivo e fica em `moderation_log` (quem, quando, por quê) —
 * é o registro que sustenta a decisão se a pessoa contestar. O estado atual
 * mora em `moderation/{uid}`. Os dois só o admin lê; ninguém grava pelo cliente.
 *
 *   info         dados do Auth (e-mail, login, criada, último acesso)
 *   emails       e-mail do Auth de uma lista de uids (a lista do Suporte;
 *                o perfil público não guarda mais e-mail)
 *   ops / advent / timeline   leituras do painel (admin_insights.js)
 *   message      push da equipe para uma lista de contas (team_message.js)
 *   plusCodes*   códigos de Peregrino+ (plus_codes.js)
 *   teamMessages mensagens da equipe que uma conta recebeu
 *   warn         aviso por push (fica no histórico mesmo sem push)
 *   rename       nome neutro no perfil, placares, grupos e companhias
 *   removePhoto  tira a foto do perfil, dos placares e do Auth
 *   suspend      desativa o login por N dias (volta sozinha: liftSuspensions)
 *   ban          inativa: desliga o login sem prazo (o Auth não deixa o mesmo
 *                e-mail entrar; perfil, placares e dados ficam como estão)
 *   reactivate   desfaz suspensão ou inativação
 *
 * Excluir conta não é ação de moderação: quem exclui é a própria pessoa (app).
 */

const { FieldValue, Timestamp } = require('firebase-admin/firestore');
const {
  rankingRefs,
  leaveRooms,
  leaveCompanions,
  deleteRefs,
  liveBoardRefs,
  closePendingInvites,
  fornalhaRefs,
  inviterPersonRef,
  roomsOf,
  answerRefsOf,
} = require('./account');
const insights = require('./admin_insights');
const teamMessage = require('./team_message');
const family = require('./family');
const plusCodes = require('./plus_codes');
const { PLUS_STATE } = require('./revenuecat');

const ACTIONS = new Set(['info', 'warn', 'rename', 'removePhoto', 'suspend', 'ban', 'reactivate']);
const SUSPEND_DAYS = new Set([1, 3, 7, 15, 30]);
const LOG = 'moderation_log';
const STATE = 'moderation';

class ModerationError extends Error {
  constructor(code, message) {
    super(message);
    this.code = code;
  }
}

async function roleOf(db, uid) {
  if (!uid) return null;
  const snap = await db.doc(`admin_users/${uid}`).get();
  return snap.exists ? snap.get('role') || null : null;
}

/** Nome neutro e estável: o mesmo uid sempre vira o mesmo "Peregrino XXXX". */
function neutralName(uid) {
  return `Peregrino ${String(uid).slice(0, 4).toUpperCase()}`;
}

/** Atualiza só os docs que existem (os placares têm muitos caminhos vazios). */
async function updateExisting(db, refs, patch) {
  let n = 0;
  for (let i = 0; i < refs.length; i += 100) {
    const chunk = refs.slice(i, i + 100);
    const snaps = await db.getAll(...chunk);
    const batch = db.batch();
    let any = false;
    for (const s of snaps) {
      if (!s.exists) continue;
      batch.update(s.ref, patch);
      any = true;
      n += 1;
    }
    if (any) await batch.commit();
  }
  return n;
}

async function roomMemberRefs(db, uid) {
  const rooms = await roomsOf(db, uid);
  return rooms.map((r) => r.collection('members').doc(uid));
}

/** Nome do uid nas companhias (host ou guest). */
async function renameInCompanions(db, uid, name) {
  const [hosted, guested] = await Promise.all([
    db.collection('companies').where('hostId', '==', uid).get(),
    db.collection('companies').where('guestId', '==', uid).get(),
  ]);
  for (const d of hosted.docs) await d.ref.update({ hostName: name });
  for (const d of guested.docs) await d.ref.update({ guestName: name });
  return hosted.size + guested.size;
}

/** Resultados da Fornalha da pessoa (nome e foto aparecem para os outros). */
async function fornalhaPlayerRefs(db, uid) {
  return (await fornalhaRefs(db, uid)).filter((r) => r.path.includes('/players/'));
}

/** Nome da pessoa nos Desafios (o lado dela). */
async function renameInCorners(db, uid, name) {
  const snap = await db.collection('corners').where('participantIds', 'array-contains', uid).get();
  let n = 0;
  for (const d of snap.docs) {
    const patch = {};
    if (d.get('challengerId') === uid) patch.challengerName = name;
    if (d.get('opponentId') === uid) patch.opponentName = name;
    if (!Object.keys(patch).length) continue;
    await d.ref.update(patch);
    n += 1;
  }
  return n;
}

/** Atualiza cada doc de [query] com [patch]; devolve quantos. */
async function patchQuery(query, patch) {
  const snap = await query.get();
  for (const d of snap.docs) await d.ref.update(patch);
  return snap.docs.length;
}

/** Respostas da pessoa nas perguntas do propósito dos grupos. */
async function roomAnswerRefs(db, uid) {
  return answerRefsOf(db, uid);
}

/**
 * Nome da pessoa onde os outros veem, além de perfil, placares, membros,
 * companhias, Fornalha e Desafios: grupo que lidera (ou encerrou),
 * respostas no grupo, convites, passes de trilha, reconhecimentos,
 * Família e indicação. Cada parte falha sozinha.
 */
async function renameElsewhere(db, uid, name) {
  const out = {};
  const run = async (label, fn) => {
    try {
      out[label] = await fn();
    } catch (e) {
      out[`${label}Error`] = e.message;
    }
  };
  await run('roomOwner', () => patchQuery(db.collection('rooms').where('ownerId', '==', uid), { ownerName: name }));
  await run('roomClosedBy', () => patchQuery(db.collection('rooms').where('closedBy', '==', uid), { closedByName: name }));
  await run('answers', async () => updateExisting(db, await roomAnswerRefs(db, uid), { name }));
  for (const col of ['roomInvites', 'companionInvites', 'trailGifts']) {
    await run(`${col}From`, () => patchQuery(db.collection(col).where('fromUid', '==', uid), { fromName: name }));
    await run(`${col}To`, () => patchQuery(db.collection(col).where('toUid', '==', uid), { toName: name }));
  }
  // Grupo de coleção: sem o índice a consulta falha e só esta parte fica.
  await run('recognitions', () =>
    patchQuery(db.collectionGroup('recognitions').where('fromUid', '==', uid), { fromName: name }));
  await run('familyOwner', async () => updateExisting(db, [db.doc(`${family.FAMILIES}/${uid}`)], { ownerName: name }));
  await run('familyMember', () =>
    patchQuery(db.collection(family.FAMILIES).where('memberIds', 'array-contains', uid), {
      [`members.${uid}.name`]: name,
    }));
  await run('referral', async () => {
    const person = await inviterPersonRef(db, uid);
    if (!person) return 0;
    let n = await updateExisting(db, [person], { name });
    const sum = await person.parent.parent.get();
    if (sum.exists && sum.get('lastReward')?.uid === uid) {
      await sum.ref.update({ 'lastReward.name': name });
      n += 1;
    }
    return n;
  });
  return out;
}

/** Foto da pessoa fora do perfil e dos placares (membros, respostas, Desafios, convites, Fornalha). */
async function removePhotoElsewhere(db, uid) {
  const out = {};
  const run = async (label, fn) => {
    try {
      out[label] = await fn();
    } catch (e) {
      out[`${label}Error`] = e.message;
    }
  };
  const del = FieldValue.delete();
  await run('rooms', async () => updateExisting(db, await roomMemberRefs(db, uid), { photoUrl: del }));
  await run('answers', async () => updateExisting(db, await roomAnswerRefs(db, uid), { photoUrl: del }));
  await run('fornalha', async () => updateExisting(db, await fornalhaPlayerRefs(db, uid), { photoUrl: null }));
  await run('corners', async () => {
    const snap = await db.collection('corners').where('participantIds', 'array-contains', uid).get();
    let n = 0;
    for (const d of snap.docs) {
      const patch = {};
      if (d.get('challengerId') === uid) patch.challengerPhotoUrl = del;
      if (d.get('opponentId') === uid) patch.opponentPhotoUrl = del;
      if (!Object.keys(patch).length) continue;
      await d.ref.update(patch);
      n += 1;
    }
    return n;
  });
  for (const col of ['roomInvites', 'companionInvites']) {
    await run(`${col}From`, () => patchQuery(db.collection(col).where('fromUid', '==', uid), { fromPhotoUrl: del }));
  }
  await run('roomInvitesTo', () => patchQuery(db.collection('roomInvites').where('toUid', '==', uid), { toPhotoUrl: del }));
  return out;
}

/** Nome neutro no perfil, placares, grupos, companhias, Fornalha, Desafios e o resto que os outros veem. */
async function applyName(db, uid, name) {
  await db.doc(`users/${uid}`).set({ userName: name }, { merge: true });
  return {
    rankings: await updateExisting(db, await rankingRefs(db, uid), { name }),
    rooms: await updateExisting(db, await roomMemberRefs(db, uid), { name }),
    companions: await renameInCompanions(db, uid, name),
    fornalha: await updateExisting(db, await fornalhaPlayerRefs(db, uid), { name }),
    corners: await renameInCorners(db, uid, name),
    elsewhere: await renameElsewhere(db, uid, name),
  };
}

/** Tira a foto do perfil, dos placares e de todo o resto. */
async function stripPhoto(db, uid) {
  await db.doc(`users/${uid}`).set({ photoUrl: FieldValue.delete() }, { merge: true });
  return {
    rankings: await updateExisting(db, await rankingRefs(db, uid), { photoUrl: FieldValue.delete() }),
    elsewhere: await removePhotoElsewhere(db, uid),
  };
}

/**
 * Chave da foto para comparar: a do Google muda só o tamanho no fim
 * (`=s96-c`, `=s400-c`, `=w100-h100-p`, ou `/s96-c/` no caminho). Tirar a
 * de 96 px e o app regravar a de 400 px é a mesma foto.
 */
function photoKey(url) {
  if (typeof url !== 'string') return '';
  let u = url.trim();
  if (/googleusercontent\.com/i.test(u)) {
    u = u.replace(/=[a-z0-9-]+$/i, '').replace(/\/s\d+(-c)?\//i, '/');
  }
  return u;
}

/** Mês de Brasília (AAAA-MM) de [ms] e o anterior. */
function liveMonths(ms) {
  const br = new Date(ms - 3 * 3600 * 1000);
  const y = br.getUTCFullYear();
  const m = br.getUTCMonth() + 1;
  const key = (yy, mm) => `${yy}-${String(mm).padStart(2, '0')}`;
  return [key(y, m), m === 1 ? key(y - 1, 12) : key(y, m - 1)];
}

/**
 * Só o que o app regrava num save: perfil, placar geral, placar do mês
 * (este e o anterior) e o membro do grupo ativo. Barato: roda a cada save.
 */
async function stripPhotoLight(db, uid, nowMs) {
  const del = FieldValue.delete();
  await db.doc(`users/${uid}`).set({ photoUrl: del }, { merge: true });
  const refs = [db.doc(`overallPlayers/${uid}`)];
  for (const m of liveMonths(nowMs)) refs.push(db.doc(`monthlyLeagues/${m}/players/${uid}`));
  const priv = await db.doc(`users/${uid}/private/data`).get();
  const room = priv.exists ? priv.get('activeRoomCode') : null;
  if (typeof room === 'string' && /^[A-Za-z0-9]{4,8}$/.test(room)) {
    refs.push(db.doc(`rooms/${room}/members/${uid}`));
  }
  return updateExisting(db, refs, { photoUrl: del });
}

/** Varredura completa da foto no máximo uma vez a cada 24 h por pessoa. */
const FULL_STRIP_GAP_MS = 24 * 3600 * 1000;

/**
 * Foto tirada pela moderação: o app reconstrói a foto do login (Google) e
 * a regrava no próximo save. Se `photoUrl` volta igual a uma foto tirada
 * (mesmo em outro tamanho), o servidor tira de novo: do perfil e do que o
 * save regravou; de todo o resto no máximo uma vez por dia (a varredura
 * completa percorre todos os grupos e placares). Foto nova (outra) fica.
 * Devolve true se tirou.
 */
async function enforcePhotoLock({ db, logger }, uid, before, after, nowMs = Date.now()) {
  const url = typeof after?.photoUrl === 'string' ? after.photoUrl.trim() : '';
  if (!url || url === before?.photoUrl) return false;
  const stateRef = db.doc(`${STATE}/${uid}`);
  const state = await stateRef.get();
  const removed = state.exists ? state.get('photoRemovedUrls') : null;
  const key = photoKey(url);
  if (!Array.isArray(removed) || !removed.some((r) => photoKey(r) === key)) return false;
  const last = Number(state.get('photoStripFullMs')) || 0;
  if (nowMs - last >= FULL_STRIP_GAP_MS) {
    await stateRef.set({ photoStripFullMs: nowMs }, { merge: true });
    await stripPhoto(db, uid);
  } else {
    await stripPhotoLight(db, uid, nowMs);
  }
  logger?.info?.('moderação: foto tirada reaplicada', { uid });
  return true;
}

/**
 * Foto tirada pela moderação copiada fora do perfil (Desafio, convite de
 * companhia): o app manda a foto do login, que a regra não confere. Só os
 * campos que mudaram ([before] → [after]); [pairs] = [[uid, campo]].
 * Devolve o patch ({ campo: null }) para o chamador gravar.
 */
async function removedPhotoPatch(db, before, after, pairs) {
  const patch = {};
  const removedOf = new Map();
  for (const [uid, field] of pairs) {
    const url = typeof after?.[field] === 'string' ? after[field].trim() : '';
    if (typeof uid !== 'string' || !uid || !url) continue;
    if (before && before[field] === after[field]) continue;
    if (!removedOf.has(uid)) {
      const state = await db.doc(`${STATE}/${uid}`).get();
      removedOf.set(uid, state.exists ? state.get('photoRemovedUrls') : null);
    }
    const removed = removedOf.get(uid);
    const key = photoKey(url);
    if (Array.isArray(removed) && removed.some((r) => photoKey(r) === key)) patch[field] = null;
  }
  return patch;
}

/**
 * Sai dos placares ao vivo da Caravana (o fechamento do mês já deixa de
 * fora quem está suspenso ou inativado). Volta sozinho no próximo jogo
 * depois de reativado. Falha não desfaz a ação.
 */
async function leaveLiveBoards(db, uid, details) {
  try {
    await deleteRefs(db, await liveBoardRefs(db, uid));
    details.boards = 'left';
  } catch (e) {
    details.boardsError = e.message;
  }
}

/**
 * Aviso que a própria pessoa lê no app (`users/{uid}/notices`): aviso da
 * equipe ou nome trocado. O app marca `seenAt` ao mostrar.
 */
async function addNotice(db, uid, notice) {
  await db.collection(`users/${uid}/notices`).add({
    ...notice,
    createdAt: FieldValue.serverTimestamp(),
  });
}

/**
 * Nome travado pela moderação: o app (até a 1.0.50) regrava o nome antigo
 * no backup. Quando `userName` muda para outro nome, o servidor põe o nome
 * neutro de volta em tudo. Devolve true se reaplicou.
 */
async function enforceNameLock({ db, logger }, uid, before, after) {
  const name = typeof after?.userName === 'string' ? after.userName : null;
  if (!name || name === before?.userName) return false;
  const state = await db.doc(`${STATE}/${uid}`).get();
  const lock = state.exists ? state.get('nameLocked') : null;
  if (typeof lock !== 'string' || !lock || name === lock) return false;
  await applyName(db, uid, lock);
  logger?.info?.('moderação: nome travado reaplicado', { uid });
  return true;
}

/** Uids únicos e curtos. O que não serve é ignorado. */
function uniqueUids(raw) {
  const uids = [];
  const seen = new Set();
  if (!Array.isArray(raw)) return uids;
  for (const item of raw) {
    const uid = String(item || '').trim();
    if (!uid || uid.length > 128 || seen.has(uid)) continue;
    seen.add(uid);
    uids.push(uid);
  }
  return uids;
}

/** E-mail do login, em lotes de 100 (limite do Auth). Sem e-mail, o uid fica de fora. */
async function emailsFor(auth, uids) {
  const emails = {};
  for (let i = 0; i < uids.length; i += 100) {
    const chunk = uids.slice(i, i + 100).map((uid) => ({ uid }));
    const res = await auth.getUsers(chunk);
    for (const u of res.users || []) {
      const email = String(u.email || '').trim();
      if (email) emails[u.uid] = email;
    }
  }
  return emails;
}

async function authInfo(auth, uid) {
  try {
    const u = await auth.getUser(uid);
    return {
      exists: true,
      email: u.email || null,
      emailVerified: Boolean(u.emailVerified),
      disabled: Boolean(u.disabled),
      providers: (u.providerData || []).map((p) => p.providerId),
      createdAt: u.metadata?.creationTime || null,
      lastSignInAt: u.metadata?.lastSignInTime || null,
      lastRefreshAt: u.metadata?.lastRefreshTime || null,
    };
  } catch (e) {
    if (e.code === 'auth/user-not-found') return { exists: false };
    throw e;
  }
}

/**
 * @param {{ db, auth, messaging, fcmTokenOf, logger }} deps
 * @param {{ uid: string, email?: string }} caller
 * @param {{ uid: string, action: string, reason?: string, message?: string, days?: number, reportId?: string }} input
 */
async function moderate(deps, caller, input) {
  const { db, auth, messaging, fcmTokenOf, logger } = deps;
  if ((await roleOf(db, caller?.uid)) !== 'admin') {
    throw new ModerationError('permission-denied', 'Só administradores moderam contas.');
  }

  const action = String(input?.action || '');
  if (action === 'emails') {
    const uids = uniqueUids(input?.uids);
    if (uids.length > 2000) throw new ModerationError('invalid-argument', 'Lista grande demais.');
    return { emails: await emailsFor(auth, uids) };
  }
  if (action === 'ops') return insights.opsStatus(db);
  if (action === 'funnelSocial') return insights.funnelSocial(db);
  if (action === 'funnelPrivate') return insights.funnelPrivate(db);
  if (action === 'engagement') return insights.engagement(db);
  if (action === 'advent') {
    return insights.adventStatus(db, String(input?.campaign || 'advento-2026'));
  }
  if (action === 'plusOn' || action === 'plusOff') {
    return setPlus(deps, caller, input, action === 'plusOn');
  }
  if (action === 'pastorOn' || action === 'pastorOff') {
    return setPastor(deps, caller, input, action === 'pastorOn');
  }
  if (action === 'roomPlusOn' || action === 'roomPlusOff') {
    return setRoomPlus(deps, caller, input, action === 'roomPlusOn');
  }
  if (action.startsWith('plusCodes')) {
    try {
      return await plusCodes.admin(db, caller, action, input);
    } catch (e) {
      if (e instanceof plusCodes.PlusCodeError) throw new ModerationError(e.code, e.message);
      throw e;
    }
  }
  if (action === 'message') {
    try {
      return await teamMessage.sendTeamMessage(deps, caller, input);
    } catch (e) {
      if (e instanceof teamMessage.TeamMessageError) throw new ModerationError(e.code, e.message);
      throw e;
    }
  }
  if (action === 'teamMessages') {
    const who = String(input?.uid || '').trim();
    if (!who || who.length > 128) throw new ModerationError('invalid-argument', 'uid inválido.');
    return { messages: await teamMessage.messagesFor(db, who) };
  }
  if (action === 'timeline') {
    const who = String(input?.uid || '').trim();
    if (!who || who.length > 128) throw new ModerationError('invalid-argument', 'uid inválido.');
    return insights.timeline(db, auth, who);
  }

  const uid = String(input?.uid || '').trim();
  const reason = String(input?.reason || '').trim().slice(0, 500);
  if (!uid || uid.length > 128) throw new ModerationError('invalid-argument', 'uid inválido.');
  if (!ACTIONS.has(action)) throw new ModerationError('invalid-argument', `Ação desconhecida: ${action}`);

  if (action === 'info') {
    const [authUser, state] = await Promise.all([authInfo(auth, uid), db.doc(`${STATE}/${uid}`).get()]);
    return { auth: authUser, state: state.exists ? serialize(state.data()) : null };
  }

  if (reason.length < 3) throw new ModerationError('invalid-argument', 'Escreva o motivo (fica no histórico).');
  if (uid === caller.uid) throw new ModerationError('failed-precondition', 'Você não pode moderar a própria conta.');
  if (await roleOf(db, uid)) {
    throw new ModerationError('failed-precondition', 'Esta conta é da equipe do painel. Tire o acesso dela antes.');
  }

  const stateRef = db.doc(`${STATE}/${uid}`);
  const details = {};
  let state = null;

  switch (action) {
    case 'warn': {
      const message = String(input.message || '').trim().slice(0, 300);
      if (message.length < 5) throw new ModerationError('invalid-argument', 'Escreva a mensagem do aviso.');
      details.message = message;
      const token = await fcmTokenOf(db, uid);
      if (token) {
        try {
          await messaging.send({
            token,
            notification: { title: 'Aviso da equipe STWAY', body: message },
            data: { type: 'moderation_warning' },
          });
          details.pushed = true;
        } catch (e) {
          details.pushed = false;
          details.pushError = e.code || e.message;
        }
      } else {
        details.pushed = false;
        details.pushError = 'sem token de push';
      }
      await stateRef.set({ warnings: FieldValue.increment(1) }, { merge: true });
      await addNotice(db, uid, { kind: 'warning', message });
      break;
    }

    case 'rename': {
      const name = neutralName(uid);
      details.name = name;
      // Trava primeiro: se a troca em toda parte estourar o tempo, o nome
      // antigo já não volta (enforceNameLock termina no próximo save).
      await stateRef.set({ nameLocked: name }, { merge: true });
      Object.assign(details, await applyName(db, uid, name));
      await addNotice(db, uid, { kind: 'rename', name });
      break;
    }

    case 'removePhoto': {
      // Fotos que não podem voltar: a do perfil e a do login (o app
      // reconstrói a do Google e regrava; enforcePhotoLock tira de novo).
      const urls = new Set();
      const profile = await db.doc(`users/${uid}`).get();
      const current = profile.exists ? profile.get('photoUrl') : null;
      if (typeof current === 'string' && current.trim()) urls.add(current.trim());
      try {
        const user = await auth.getUser(uid);
        for (const u of [user.photoURL, ...(user.providerData || []).map((p) => p.photoURL)]) {
          if (typeof u === 'string' && u.trim()) urls.add(u.trim());
        }
      } catch (_) {
        // sem Auth: fica a do perfil
      }
      await stateRef.set(
        { photoRemoved: true, ...(urls.size ? { photoRemovedUrls: FieldValue.arrayUnion(...urls) } : {}) },
        { merge: true },
      );
      Object.assign(details, await stripPhoto(db, uid));
      try {
        await auth.updateUser(uid, { photoURL: null });
      } catch (e) {
        details.authError = e.code || e.message;
      }
      break;
    }

    case 'suspend': {
      const days = Number(input.days);
      if (!SUSPEND_DAYS.has(days)) throw new ModerationError('invalid-argument', 'Prazo inválido.');
      // Banida não vira suspensa: o `until` da suspensão faria a passada
      // automática (liftExpired) reativar quem foi banido. Para mudar,
      // reative antes.
      const current = await stateRef.get();
      if (current.exists && current.get('state') === 'banned') {
        throw new ModerationError('failed-precondition', 'Conta banida. Reative antes de suspender.');
      }
      const until = Timestamp.fromMillis(Date.now() + days * 86_400_000);
      await auth.updateUser(uid, { disabled: true });
      await auth.revokeRefreshTokens(uid);
      details.days = days;
      // Estado antes de limpar: os gatilhos dos placares (e as rules) já
      // o veem e não regravam a pessoa.
      await stateRef.set({ state: 'suspended', until }, { merge: true });
      await leaveLiveBoards(db, uid, details);
      state = { state: 'suspended', until };
      break;
    }

    case 'ban': {
      await auth.updateUser(uid, { disabled: true });
      await auth.revokeRefreshTokens(uid);
      // Estado antes de tudo: as rules recusam a volta ao grupo e os
      // gatilhos dos placares não regravam a pessoa enquanto a limpeza roda.
      await stateRef.set({ state: 'banned', until: null }, { merge: true });
      // Sai dos grupos: a liderança passa adiante; grupo que ficaria vazio
      // é encerrado (não apagado). A marca de quem o líder tirou fica
      // (`removed/{uid}`), e as rules recusam entrada nova enquanto
      // `moderation/{uid}.state` for 'banned'. Falha aqui não desfaz o
      // banimento.
      try {
        await leaveRooms(db, uid, { closeEmpty: true, keepRemoved: true });
        details.rooms = 'left';
      } catch (e) {
        details.roomsError = e.message;
      }
      // Companhias acabam para os dois (como sair pelo app): o parceiro
      // não fica preso a uma dupla com quem não volta.
      try {
        details.companies = await leaveCompanions(db, uid);
      } catch (e) {
        details.companiesError = e.message;
      }
      await leaveLiveBoards(db, uid, details);
      try {
        details.invites = await closePendingInvites(db, uid);
      } catch (e) {
        details.invitesError = e.message;
      }
      state = { state: 'banned', until: null };
      break;
    }

    case 'reactivate': {
      await auth.updateUser(uid, { disabled: false });
      state = { state: 'active', until: null };
      break;
    }

    default:
      break;
  }

  const at = FieldValue.serverTimestamp();
  await stateRef.set(
    { ...(state || {}), lastAction: action, lastReason: reason, updatedAt: at },
    { merge: true },
  );
  await db.collection(LOG).add({
    uid,
    action,
    reason,
    details,
    by: caller.uid,
    byEmail: caller.email || null,
    reportId: input.reportId || null,
    at,
  });

  // A denúncia que motivou a ação sai da fila.
  if (input.reportId) {
    try {
      await db.doc(`user_reports/${input.reportId}`).update({ status: 'actioned', reviewedAt: Timestamp.now() });
    } catch (e) {
      details.reportError = e.message;
    }
  }

  logger.info('moderação', { uid, action, by: caller.uid });
  return { ok: true, details };
}

const PLUS_DAYS = new Set([7, 30, 90, 365]);

/**
 * Plus manual (teste, cortesia): promocional no RevenueCat, que é o que
 * abre o Plus no aparelho, e o espelho em `users/{uid}` (selo para os
 * outros, regras do servidor). Desligar tira só o promocional: assinatura
 * paga pela loja continua. Vale para a própria conta e para a equipe.
 */
async function setPlus(deps, caller, input, on) {
  const { db, revenueCat, logger } = deps;
  const uid = String(input?.uid || '').trim();
  if (!uid || uid.length > 128) throw new ModerationError('invalid-argument', 'uid inválido.');
  const reason = String(input?.reason || '').trim().slice(0, 500);
  if (reason.length < 3) throw new ModerationError('invalid-argument', 'Escreva o motivo (fica no histórico).');
  const days = Number(input?.days || 30);
  if (on && !PLUS_DAYS.has(days)) throw new ModerationError('invalid-argument', 'Prazo inválido.');

  const details = { days: on ? days : null };
  let endMs = null;
  const grantRef = db.doc(`${family.MANUAL_GRANTS}/${uid}`);
  if (revenueCat && !on) {
    // O RevenueCat revoga todos os promocionais de uma vez. Se ele não
    // responder, nada muda (a concessão continua lá): desligar só no
    // espelho tirava o Plus de quem paga a loja até a próxima renovação.
    try {
      await revenueCat.revokePromotional(uid);
    } catch (e) {
      throw new ModerationError(
        'failed-precondition',
        `O RevenueCat não respondeu (${e.message}). Nada mudou: tente de novo.`,
      );
    }
    details.revenueCat = true;
    await grantRef.delete();
    // Devolve os outros (indicação, família, pastor); o espelho abaixo lê
    // o estado real, que inclui a assinatura paga pela loja.
    try {
      const skip = input?.keepPastor === false ? ['manual', 'pastor'] : ['manual'];
      const { failed } = await family.restoreOtherPromos(db, revenueCat, uid, logger, Date.now(), { skip });
      // Falhou devolver: marcado (plusRestorePending), a passada de hora em
      // hora tenta de novo; o painel mostra.
      if (failed) details.restoreFailed = failed;
    } catch (e) {
      details.restoreError = e.message;
    }
  } else if (revenueCat) {
    try {
      endMs = await revenueCat.grantDays(uid, days);
      details.revenueCat = true;
    } catch (e) {
      details.revenueCat = false;
      details.revenueCatError = e.message;
    }
  } else {
    details.revenueCat = false;
    details.revenueCatError = 'chave REVENUECAT_SECRET_KEY ausente';
  }

  const untilMs = endMs || Date.now() + days * 86_400_000;
  if (on) {
    await grantRef.set({ untilMs, by: caller.uid, at: FieldValue.serverTimestamp() });
    await family.writePlusFields(db, uid, {
      plusActive: true,
      plusInTrial: false,
      plusExpiresAt: new Date(untilMs).toISOString(),
      plusManual: true,
    });
  } else {
    // Desliga no espelho e, com o RevenueCat, regrava pelo estado real
    // (assinatura da loja e promocionais devolvidos voltam a valer).
    await family.writePlusFields(db, uid, {
      plusActive: false,
      plusManual: FieldValue.delete(),
      plusExpiresAt: FieldValue.delete(),
    });
    // Espelho falhou: fica marcado (plusRecheck) e a passada de hora em
    // hora relê o estado real.
    if (details.revenueCat) details.mirrored = await family.mirrorPlus(db, revenueCat, uid, logger);
  }
  await db.collection(LOG).add({
    uid,
    action: on ? 'plusOn' : 'plusOff',
    reason,
    details,
    by: caller.uid,
    byEmail: caller.email || null,
    at: FieldValue.serverTimestamp(),
  });
  logger.info('plus manual', { uid, on, by: caller.uid, rc: details.revenueCat });
  return { ok: true, details };
}

const PASTOR_DAYS = 365;

/** Igreja + cidade sem acento nem caixa: a mesma igreja digitada de outro jeito. */
function churchKey(church, city) {
  return `${church}|${city}`
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9|]+/g, ' ')
    .trim();
}

/**
 * Pastor / missionário (por contato, grátis): Plus de 1 ano, renovável à
 * mão. O pedido fica em `pastorGrants/{uid}` (igreja, cidade, link) — é
 * também o que a família usa para devolver o promocional depois de
 * revogar. Uma concessão por igreja: a segunda pede `force`.
 */
async function setPastor(deps, caller, input, on) {
  const { db } = deps;
  const uid = String(input?.uid || '').trim();
  if (!uid || uid.length > 128) throw new ModerationError('invalid-argument', 'uid inválido.');
  const ref = db.doc(`pastorGrants/${uid}`);
  if (!on) {
    const r = await setPlus(
      deps,
      caller,
      { uid, reason: input?.reason || 'Fim da bolsa pastoral', keepPastor: false },
      false,
    );
    await ref.delete();
    return r;
  }
  const church = String(input?.church || '').trim().slice(0, 120);
  const city = String(input?.city || '').trim().slice(0, 80);
  const link = String(input?.link || '').trim().slice(0, 300);
  if (church.length < 2) throw new ModerationError('invalid-argument', 'Escreva o nome da igreja.');
  if (city.length < 2) throw new ModerationError('invalid-argument', 'Escreva a cidade.');
  if (link.length < 5) throw new ModerationError('invalid-argument', 'Cole um link da igreja (Instagram, site ou CNPJ).');
  const key = churchKey(church, city);
  const now = Date.now();
  if (input?.force !== true) {
    const same = await db.collection('pastorGrants').where('churchKey', '==', key).get();
    const other = same.docs.find((d) => d.id !== uid && (d.get('untilMs') || 0) > now);
    if (other) {
      throw new ModerationError(
        'already-exists',
        `Esta igreja já tem bolsa (${other.get('name') || other.id.slice(0, 6)}). Confirme para dar mesmo assim.`,
      );
    }
  }
  const r = await setPlus(
    deps,
    caller,
    { uid, days: PASTOR_DAYS, reason: `[pastor] ${church} — ${city}. ${String(input?.reason || '').trim()}`.trim() },
    true,
  );
  const user = await db.doc(`users/${uid}`).get();
  await ref.set({
    church,
    city,
    link,
    churchKey: key,
    name: String((user.exists && (user.get('userName') || user.get('name'))) || '').slice(0, 60),
    untilMs: now + PASTOR_DAYS * 86_400_000,
    by: caller.uid,
    byEmail: caller.email || null,
    at: FieldValue.serverTimestamp(),
  });
  return r;
}

/** Teto de membros por chamada (Igreja piloto: até ~150 pessoas). */
const ROOM_PLUS_MAX = 200;

/**
 * Plus manual para todos os membros atuais de um grupo de uma vez (Igreja
 * piloto, vendida à mão). Cada membro passa pelo mesmo [setPlus] — mesmo
 * promocional, mesmo espelho, uma linha no histórico por pessoa. Quem
 * entrar no grupo depois não ganha sozinho: rode de novo.
 */
async function setRoomPlus(deps, caller, input, on) {
  const { db } = deps;
  const code = String(input?.code || '').trim().toUpperCase();
  if (!/^[A-Z0-9]{4,12}$/.test(code)) throw new ModerationError('invalid-argument', 'Código do grupo inválido.');
  const reason = String(input?.reason || '').trim().slice(0, 500);
  if (reason.length < 3) throw new ModerationError('invalid-argument', 'Escreva o motivo (fica no histórico).');
  const room = await db.doc(`rooms/${code}`).get();
  if (!room.exists) throw new ModerationError('not-found', `Grupo ${code} não existe.`);
  const members = await db.collection(`rooms/${code}/members`).get();
  if (members.empty) throw new ModerationError('failed-precondition', 'O grupo não tem membros.');
  if (members.size > ROOM_PLUS_MAX) {
    throw new ModerationError('invalid-argument', `Grupo grande demais (${members.size}).`);
  }
  let done = 0;
  const rcFailed = [];
  const failed = [];
  for (const m of members.docs) {
    try {
      const r = await setPlus(deps, caller, { uid: m.id, days: input?.days, reason: `[grupo ${code}] ${reason}` }, on);
      done += 1;
      if (!r.details.revenueCat) rcFailed.push(m.id);
    } catch (e) {
      failed.push({ uid: m.id, error: e.message });
    }
  }
  return { ok: failed.length === 0, room: code, name: room.get('name') || null, members: members.size, done, rcFailed, failed };
}

/** Suspensão ainda vencida neste doc (nunca banimento). */
function expiredSuspension(data, nowMs) {
  if (!data || data.state !== 'suspended') return false;
  const until = data.until;
  const ms = until && typeof until.toMillis === 'function' ? until.toMillis() : null;
  return ms != null && ms <= nowMs;
}

/**
 * Suspensões vencidas voltam sozinhas. Banimento nunca: o estado é lido de
 * novo antes de religar o login (a consulta pode estar velha), e a troca
 * para 'active' só acontece em transação se ainda for a mesma suspensão
 * vencida. Banida no meio do caminho: o login volta a ser desligado.
 */
async function liftExpired({ db, auth, logger }) {
  const now = Timestamp.now();
  const snap = await db.collection(STATE).where('until', '<=', now).get();
  let lifted = 0;
  for (const d of snap.docs) {
    if (d.get('state') !== 'suspended') continue;
    const fresh = await d.ref.get();
    if (!expiredSuspension(fresh.exists ? fresh.data() : null, now.toMillis())) continue;
    try {
      await auth.updateUser(d.id, { disabled: false });
    } catch (e) {
      if (e.code !== 'auth/user-not-found') {
        logger.error('moderação: falha ao reativar', { uid: d.id, error: e.message });
        continue;
      }
    }
    const ok = await db.runTransaction(async (tx) => {
      const cur = await tx.get(d.ref);
      if (!expiredSuspension(cur.exists ? cur.data() : null, now.toMillis())) return false;
      tx.set(d.ref, { state: 'active', until: null, updatedAt: FieldValue.serverTimestamp() }, { merge: true });
      return true;
    });
    if (!ok) {
      // Mudou no meio (banida ou suspensa de novo): o login fica desligado.
      try {
        await auth.updateUser(d.id, { disabled: true });
      } catch (e) {
        if (e.code !== 'auth/user-not-found') {
          logger.error('moderação: falha ao desligar de novo', { uid: d.id, error: e.message });
        }
      }
      continue;
    }
    await db.collection(LOG).add({
      uid: d.id,
      action: 'autoReactivate',
      reason: 'Fim da suspensão',
      details: {},
      by: 'sistema',
      at: FieldValue.serverTimestamp(),
    });
    lifted += 1;
  }
  return lifted;
}

/**
 * Plus manual (painel) vencido sai do doc: o promocional do RevenueCat já
 * acaba sozinho, mas o espelho em users/{uid} (selo, passe, aceno) ficava
 * ligado para sempre se o RevenueCat tivesse falhado na hora de dar.
 * Quem assinou de verdade depois também tem `plusExpiresAt` do webhook:
 * só sai quando a assinatura vence (o webhook também desliga nessa hora).
 */
async function expireManualPlus({ db, logger, revenueCat = null, limit = 25 }, nowMs = Date.now()) {
  // Detalhes do Plus moram em plusState (revenuecat.splitPlus); perfis
  // ainda não migrados guardam no público.
  const [state, legacy, recheck] = await Promise.all([
    db.collection(PLUS_STATE).where('plusManual', '==', true).get(),
    db.collection('users').where('plusManual', '==', true).get(),
    revenueCat
      ? db.collection(PLUS_STATE).where('plusRecheck', '==', true).get()
      : Promise.resolve({ docs: [] }),
  ]);
  // `seen`: quem já foi tratado nesta passada (vencido). Plus manual ainda
  // válido não entra: a marca de reconferir dele roda abaixo.
  const seen = new Set();
  let expired = 0;
  for (const d of [...state.docs, ...legacy.docs]) {
    if (seen.has(d.id)) continue;
    const at = Date.parse(String(d.get('plusExpiresAt') || ''));
    if (Number.isNaN(at) || at > nowMs) continue;
    if (expired >= limit) break;
    seen.add(d.id);
    await db.doc(`${family.MANUAL_GRANTS}/${d.id}`).delete();
    if (revenueCat) {
      // Pode ter assinatura da loja ou outro promocional: vale o estado
      // real. Sem resposta do RevenueCat, `plusManual` fica e a próxima
      // passada tenta de novo (sem ele, ninguém mais olharia esta conta).
      if (!(await family.mirrorPlus(db, revenueCat, d.id, logger))) continue;
      await family.writePlusFields(db, d.id, { plusManual: FieldValue.delete() });
    } else {
      await family.writePlusFields(db, d.id, { plusActive: false, plusManual: FieldValue.delete() });
    }
    await db.collection(LOG).add({
      uid: d.id,
      action: 'plusExpired',
      reason: 'Fim do Plus manual',
      details: { expiresAt: d.get('plusExpiresAt') },
      by: 'sistema',
      at: FieldValue.serverTimestamp(),
    });
    expired += 1;
  }
  // Espelho que falhou antes (desligar no painel, família, vencimento):
  // relê o estado real.
  let rechecked = 0;
  for (const d of recheck.docs) {
    if (seen.has(d.id)) continue;
    if (rechecked >= limit) break;
    if (await family.mirrorPlus(db, revenueCat, d.id, logger)) rechecked += 1;
  }
  if (expired) logger.info('plus manual vencido', { expired });
  if (rechecked) logger.info('plus reconferido', { rechecked });
  return expired;
}

/** Timestamps viram ISO para o cliente (só o nível de cima; o doc é raso). */
function serialize(obj) {
  return Object.fromEntries(
    Object.entries(obj || {}).map(([k, v]) => [k, v && typeof v.toDate === 'function' ? v.toDate().toISOString() : v]),
  );
}

module.exports = {
  removedPhotoPatch,
  moderate,
  liftExpired,
  expireManualPlus,
  enforceNameLock,
  enforcePhotoLock,
  photoKey,
  liveMonths,
  ModerationError,
  neutralName,
};
