'use strict';

/**
 * Exclusão de conta (App Store 5.1.1(v)).
 *
 * O app reautentica e chama `user.delete()`. Este módulo roda no gatilho
 * `auth.user().onDelete` e apaga tudo que o peregrino deixou no Firestore:
 * perfil, placares, grupos, companhias, convites, esquinas, passes de trilha e reconhecimentos.
 * Fica só a lápide `deletedAccounts/{uid}` (sem dado pessoal), para eventos
 * atrasados de compra não recriarem o perfil.
 *
 * Grupo com outros membros passa a liderança; companhia com parceiro é
 * encerrada para os dois, como quando alguém sai pelo app.
 */

const { FieldValue } = require('firebase-admin/firestore');
const { TOMBSTONES } = require('./revenuecat');
const { handOffRoom } = require('./room_heir');
const plusCodes = require('./plus_codes');

const TIERS = ['0', '1', '2', '3', '4'];

async function deleteRefs(db, refs) {
  for (let i = 0; i < refs.length; i += 400) {
    const batch = db.batch();
    refs.slice(i, i + 400).forEach((ref) => batch.delete(ref));
    await batch.commit();
  }
}

/** Placar do uid em cada semana/mês. Os docs-pai podem não existir. */
async function rankingRefs(db, uid) {
  const refs = [db.doc(`overallPlayers/${uid}`)];

  for (const week of await db.collection('leagues').listDocuments()) {
    refs.push(week.collection('players').doc(uid));
    for (const tier of TIERS) {
      refs.push(week.collection('tiers').doc(tier).collection('players').doc(uid));
    }
  }

  for (const month of await db.collection('monthlyLeagues').listDocuments()) {
    refs.push(month.collection('players').doc(uid));
  }

  for (const walk of await db.collection('seasonWalks').listDocuments()) {
    refs.push(walk.collection('walkers').doc(uid));
  }

  for (const month of await db.collection('caravanScenes').listDocuments()) {
    refs.push(month.collection('walkers').doc(uid));
    refs.push(month.collection('readers').doc(uid));
    refs.push(month.collection('challengers').doc(uid));
    const pairs = await month.collection('pairs').where('members', 'array-contains', uid).get();
    for (const p of pairs.docs) refs.push(p.ref);
  }

  for (const group of await db.collection('leagueGroups').listDocuments()) {
    for (const week of await group.collection('weeks').listDocuments()) {
      refs.push(week.collection('players').doc(uid));
    }
  }

  return refs;
}

/**
 * Sai de cada grupo. Se liderava, passa a liderança antes de sair da lista
 * (mesma ordem do app: room_heir.js) — o gatilho de saída vê que o líder já
 * mudou e não faz nada. Sem mais ninguém: na exclusão de conta o grupo vazio
 * é apagado; com `closeEmpty` (banimento) é só encerrado (closedAt), como no
 * app: nada é apagado.
 *
 * `keepRemoved` (banimento): a marca `removed/{uid}` de quem o líder tirou
 * fica — sem ela a pessoa voltaria pelo código depois de reativada.
 */
async function leaveRooms(db, uid, { closeEmpty = false, keepRemoved = false } = {}) {
  // Respostas e chamados que a pessoa deixou em qualquer grupo, mesmo nos
  // que ela já tinha deixado (sair pelo app só apaga o membro).
  await deleteRefs(db, await answerRefsOf(db, uid));
  await deleteRefs(db, await sentNudgeRefsOf(db, uid));
  const rooms = await roomsOf(db, uid);
  for (const room of rooms) {
    const member = room.collection('members').doc(uid);
    const [memberSnap, roomSnap] = await Promise.all([member.get(), room.get()]);
    const owns = roomSnap.exists && roomSnap.get('ownerId') === uid;
    if (!memberSnap.exists && !owns) continue;

    if (owns) {
      const result = await handOffRoom(db, room, uid, { closeEmpty });
      if (result === 'empty') {
        await db.recursiveDelete(room);
        continue;
      }
    }

    await member.delete();
    await room.collection('nudges').doc(uid).delete();
    if (!keepRemoved) await room.collection('removed').doc(uid).delete();
  }
}

/** Uma consulta por grupo de coleção; sem o índice (ou falha), null. */
async function groupQuery(query) {
  try {
    return (await query.get()).docs;
  } catch (_) {
    return null;
  }
}

/**
 * Grupos da pessoa: os que ela lidera e os em que é membro (`uid` no doc
 * de membro, gravado pelo servidor em onRoomMemberCreate). Sem o índice de
 * grupo de coleção, passa grupo por grupo (lento com muitos grupos).
 */
async function roomsOf(db, uid) {
  let owned = null;
  let members = null;
  try {
    [owned, members] = await Promise.all([
      groupQuery(db.collection('rooms').where('ownerId', '==', uid).select()),
      groupQuery(db.collectionGroup('members').where('uid', '==', uid).select()),
    ]);
  } catch (_) {
    // sem consulta (cliente de teste): grupo por grupo
  }
  if (owned == null || members == null) return db.collection('rooms').listDocuments();
  const out = new Map();
  for (const d of owned) out.set(d.ref.path, d.ref);
  for (const d of members) {
    const room = d.ref.parent.parent;
    if (room && room.parent.id === 'rooms') out.set(room.path, room);
  }
  return [...out.values()];
}

/** Respostas da pessoa em qualquer grupo (`rooms/{code}/answers/{dia}/by/{uid}`). */
async function answerRefsOf(db, uid) {
  let docs = null;
  try {
    docs = await groupQuery(db.collectionGroup('by').where('uid', '==', uid).select());
  } catch (_) {
    // sem consulta de grupo de coleção: grupo por grupo
  }
  if (docs != null) {
    return docs.map((d) => d.ref).filter((ref) => ref.path.startsWith('rooms/') && ref.id === uid);
  }
  const refs = [];
  for (const room of await db.collection('rooms').listDocuments()) {
    for (const day of await room.collection('answers').listDocuments()) {
      refs.push(day.collection('by').doc(uid));
    }
  }
  return refs;
}

/** Chamados que a pessoa mandou, em qualquer grupo (levam o nome dela). */
async function sentNudgeRefsOf(db, uid) {
  let docs = null;
  try {
    docs = await groupQuery(db.collectionGroup('nudges').where('fromId', '==', uid).select());
  } catch (_) {
    // sem consulta de grupo de coleção: grupo por grupo
  }
  if (docs != null) return docs.map((d) => d.ref).filter((ref) => ref.path.startsWith('rooms/'));
  const refs = [];
  for (const room of await db.collection('rooms').listDocuments()) {
    const sent = await room.collection('nudges').where('fromId', '==', uid).get();
    refs.push(...sent.docs.map((d) => d.ref));
  }
  return refs;
}

/**
 * Encerra as companhias de [uid] como o app faz ao sair
 * (`BackendService.leaveCompanion`): `endedAt` + `endedBy`, a dupla acaba
 * para os dois e o parceiro vê no próximo refresh. Não "reabre" a vaga:
 * as regras não deixam outra pessoa entrar numa companhia que já teve par
 * (guestJoinedAt fica) e o Cordão seguiria com os dias da dupla antiga.
 * Convite aberto (sem parceiro) é apagado.
 *
 * `scrubName` (exclusão de conta): tira o nome de quem saiu do doc.
 */
async function leaveCompanions(db, uid, { scrubName = false } = {}) {
  const [hosted, guested] = await Promise.all([
    db.collection('companies').where('hostId', '==', uid).get(),
    db.collection('companies').where('guestId', '==', uid).get(),
  ]);

  const ended = [];
  for (const [side, snap] of [['host', hosted], ['guest', guested]]) {
    for (const doc of snap.docs) {
      const data = doc.data() || {};
      if (side === 'host' && !data.guestId && data.endedAt == null) {
        await doc.ref.delete();
        continue;
      }
      const patch = {};
      if (data.endedAt == null) {
        patch.endedAt = FieldValue.serverTimestamp();
        patch.endedBy = uid;
        patch.updatedAt = FieldValue.serverTimestamp();
        ended.push(doc.id);
      }
      if (scrubName && data[`${side}Name`] != null) patch[`${side}Name`] = null;
      if (Object.keys(patch).length) await doc.ref.update(patch);
    }
  }
  return ended;
}

async function participantDocs(db, collection, uid) {
  const snap = await db
    .collection(collection)
    .where('participantIds', 'array-contains', uid)
    .get();
  return snap.docs.map((d) => d.ref);
}

/**
 * Desafios de quem sai. Aceito em que o servidor viu o jogo dessa pessoa,
 * num mês ainda vivo, fica: o adversário não perde o Desafio do mês (o
 * fechamento lê o registro, que some com o perfil). O lado dela guarda só
 * o dia conferido (`<lado>ServerDay`), sem nome nem foto. Os outros saem.
 * Roda antes de o perfil sumir (lê o registro de cenas).
 */
async function settleCornersOfDeleted(db, uid, nowMs = Date.now()) {
  const caravan = require('./caravan');
  const monthClose = require('./month_close');
  const snap = await db.collection('corners').where('participantIds', 'array-contains', uid).get();
  if (!snap.docs.length) return { kept: 0, deleted: 0 };
  const [recordSnap, privSnap] = await Promise.all([
    db.doc(`users/${uid}/server/sceneSteps`).get(),
    db.doc(`users/${uid}/private/data`).get(),
  ]);
  const record = recordSnap.exists ? recordSnap.data() || {} : {};
  const scenes = record.scenes || {};
  const completedOn = caravan.trustedCompletedOn(
    record,
    privSnap.exists ? (privSnap.data() || {}).missionCompletedOn || {} : {},
  );
  let kept = 0;
  const drop = [];
  for (const doc of snap.docs) {
    const c = monthClose.cornerOf(doc);
    const side = c.challengerId === uid ? 'challenger' : c.opponentId === uid ? 'opponent' : null;
    const other = side === 'challenger' ? c.opponentId : c.challengerId;
    const month = String(c.fornalhaDay || c.weekStart || '').slice(0, 7);
    let day = null;
    if (side && other && other !== uid && monthClose.ACCEPTED.has(c.status) && /^\d{4}-\d{2}$/.test(month)) {
      const played = monthClose.playedAround(scenes, completedOn, month);
      day = monthClose.sideDay(c, side, (id) => (id === uid ? played : null));
    }
    if (day && caravan.liveMonth(day.slice(0, 7), nowMs)) {
      await doc.ref.update({
        [`${side}ServerDay`]: day,
        [`${side}Name`]: 'Peregrino',
        [`${side}PhotoUrl`]: null,
      });
      kept += 1;
    } else {
      drop.push(doc.ref);
    }
  }
  await deleteRefs(db, drop);
  return { kept, deleted: drop.length };
}

/** Passes de trilha que o uid deu (levam o nome dele). */
async function trailGiftRefs(db, uid) {
  const snap = await db.collection('trailGifts').where('fromUid', '==', uid).get();
  return snap.docs.map((d) => d.ref);
}

/**
 * Passes que o uid recebeu: apagar deixava o `giftMonths` de quem deu
 * apontando para o nada — o app mostrava o passe como livre e o envio
 * caía na regra. Fica o passe, sai quem recebeu. `toUid` vazio continua
 * presente: a regra não deixa outra pessoa resgatar de novo.
 */
async function detachReceivedGifts(db, uid) {
  const snap = await db.collection('trailGifts').where('toUid', '==', uid).get();
  for (const doc of snap.docs) {
    await doc.ref.update({ toUid: '', toName: FieldValue.delete() });
  }
}

/** Reconhecimentos que o uid deu a outros (levam o nome dele). */
async function sentRecognitionRefs(db, uid, logger) {
  try {
    const snap = await db
      .collectionGroup('recognitions')
      .where('fromUid', '==', uid)
      .get();
    return snap.docs.map((d) => d.ref);
  } catch (e) {
    // Sem índice de grupo de coleção em fromUid a consulta falha; o resto segue.
    logger.warn('conta: reconhecimentos enviados não apagados', { uid, error: e.message });
    return [];
  }
}

/** Relatos, sugestões e denúncias guardam o uid — desliga do autor sem perder o conteúdo. */
async function detachAuthorship(db, uid) {
  for (const [name, field] of [
    ['content_question_reports', 'uid'],
    ['app_reports', 'uid'],
    ['content_trail_suggestions', 'uid'],
    ['content_author_suggestions', 'uid'],
    ['user_reports', 'reporterUid'],
  ]) {
    const snap = await db.collection(name).where(field, '==', uid).get();
    for (const doc of snap.docs) {
      if (name === 'content_author_suggestions') {
        await doc.ref.delete();
      } else if (name === 'app_reports') {
        await doc.ref.update({
          uid: FieldValue.delete(),
          email: FieldValue.delete(),
          displayName: FieldValue.delete(),
        });
      } else {
        await doc.ref.update({ [field]: FieldValue.delete() });
      }
    }
  }
}

/**
 * Tira o nome de [uid] dos fechamentos do mês (`caravanMonths`). O lugar
 * fica, sem nome nem uid: o pódio dos outros não muda.
 */
async function scrubMonthCloses(db, uid) {
  const snap = await db.collection('caravanMonths').where('winnerIds', 'array-contains', uid).get();
  const scrub = (e) => {
    if (!e || e.uid !== uid) return e;
    const { photo: _photo, portrait: _portrait, ...rest } = e;
    return { ...rest, uid: null, name: null };
  };
  for (const doc of snap.docs) {
    const d = doc.data();
    const podium = {};
    for (const [mode, list] of Object.entries(d.podium || {})) podium[mode] = (list || []).map(scrub);
    const titles = {};
    for (const [key, t] of Object.entries(d.titles || {})) {
      titles[key] = {
        ...t,
        ...(t.winners ? { winners: t.winners.map(scrub) } : {}),
        // Dupla: {members: [...]} (lista antiga, por segurança, também).
        ...(t.pairs
          ? {
              pairs: t.pairs.map((pair) =>
                Array.isArray(pair)
                  ? { members: pair.map(scrub) }
                  : { ...pair, members: (pair?.members || []).map(scrub) },
              ),
            }
          : {}),
      };
    }
    await doc.ref.update({
      podium,
      titles,
      winnerIds: (d.winnerIds || []).filter((id) => id !== uid),
    });
  }
}

/**
 * Fornalha: o resultado de cada dia (`players/{uid}`, com nome e foto que
 * qualquer conta lê) e as respostas guardadas (`attempts/{uid}`).
 */
async function fornalhaRefs(db, uid) {
  const refs = [];
  for (const day of await db.collection('fornalha').listDocuments()) {
    refs.push(day.collection('players').doc(uid));
    refs.push(day.collection('attempts').doc(uid));
  }
  return refs;
}

/** Dias que a cena do Advento pode ter (firestore.rules: day <= 40). */
const SEASON_MAX_DAYS = 40;

/**
 * Prêmio do Advento (advent.js), em cada campanha de `seasonWalks`: a prova
 * (`proof/{uid}`), o prêmio (`rewards/{uid}`), a foto do dia 1
 * (`roster/{uid}`) e as cenas do dia (`scenes/{uid}_{dia}`) somem; o uid sai
 * da lista dos grupos da foto (`groups/{código}.members`) e das duplas de
 * quem estava com ele (`roster/{outro}.pairs`). O `walkers/{uid}` sai com
 * os placares ([rankingRefs]). Devolve quantas campanhas tinham algo.
 */
async function forgetSeasonWalks(db, uid) {
  let touched = 0;
  for (const walk of await db.collection('seasonWalks').listDocuments()) {
    const rosterRef = walk.collection('roster').doc(uid);
    const roster = await rosterRef.get();
    const pairs = roster.exists && Array.isArray(roster.get('pairs')) ? roster.get('pairs') : [];
    for (const other of pairs) {
      if (typeof other !== 'string' || !other || other === uid) continue;
      const ref = walk.collection('roster').doc(other);
      const snap = await ref.get();
      const list = snap.exists && Array.isArray(snap.get('pairs')) ? snap.get('pairs') : null;
      if (list && list.includes(uid)) await ref.update({ pairs: list.filter((m) => m !== uid) });
    }
    const groups = await walk.collection('groups').where('members', 'array-contains', uid).get();
    for (const g of groups.docs) {
      const members = (g.get('members') || []).filter((m) => m !== uid);
      await g.ref.update({ members, size: members.length });
    }
    const refs = [
      walk.collection('proof').doc(uid),
      walk.collection('rewards').doc(uid),
      rosterRef,
    ];
    for (let day = 1; day <= SEASON_MAX_DAYS; day++) refs.push(walk.collection('scenes').doc(`${uid}_${day}`));
    await deleteRefs(db, refs);
    if (roster.exists || groups.docs.length) touched++;
  }
  return touched;
}

/**
 * Indicação: a linha de quem convidou que mostra esta pessoa
 * (`referralRewards/{quemConvidou}/people/{uid}`, com o nome). A marca de
 * quem convidou mora no perfil: ler antes de apagá-lo. O número de
 * trazidos (medalha) fica.
 */
async function inviterPersonRef(db, uid) {
  const mark = await db.doc(`users/${uid}/server/referral`).get();
  const inviter = mark.exists ? mark.get('inviterUid') : null;
  return typeof inviter === 'string' && inviter
    ? db.doc(`referralRewards/${inviter}/people/${uid}`)
    : null;
}

/**
 * Placares ao vivo da Caravana (mês corrente e anterior) de quem foi
 * suspenso ou inativado: o fechamento já deixa a pessoa de fora; o placar
 * ao vivo não pode mostrar quem não vai levar.
 */
async function liveBoardRefs(db, uid, nowMs = Date.now()) {
  const month = new Date(nowMs - 3 * 3600 * 1000).toISOString().slice(0, 7);
  const [y, m] = month.split('-').map(Number);
  const prev = m === 1 ? `${y - 1}-12` : `${y}-${String(m - 1).padStart(2, '0')}`;
  const refs = [];
  for (const mm of [month, prev]) {
    const base = db.collection('caravanScenes').doc(mm);
    refs.push(base.collection('walkers').doc(uid));
    refs.push(base.collection('readers').doc(uid));
    refs.push(base.collection('challengers').doc(uid));
    const pairs = await base.collection('pairs').where('members', 'array-contains', uid).get();
    for (const p of pairs.docs) refs.push(p.ref);
  }
  return refs;
}

/**
 * Convites ainda abertos de [uid] (os dele e para ele): desafio pendente
 * vira recusado; convite de grupo e de companhia pendente é apagado.
 */
async function closePendingInvites(db, uid) {
  let n = 0;
  for (const doc of (await db.collection('corners').where('participantIds', 'array-contains', uid).get()).docs) {
    if (doc.get('status') !== 'pending') continue;
    await doc.ref.update({ status: 'declined', updatedAt: FieldValue.serverTimestamp() });
    n++;
  }
  for (const name of ['roomInvites', 'companionInvites']) {
    for (const ref of await participantDocs(db, name, uid)) {
      const snap = await ref.get();
      if (snap.get('status') !== 'pending') continue;
      await ref.delete();
      n++;
    }
  }
  return n;
}

/**
 * Tira a pessoa da lista de quem convidou (`people/{uid}`) e do aviso do
 * último prêmio (`lastReward`, com o nome), quando o prêmio foi por ela.
 * Prêmio antigo sem uid: vale o nome igual ao da linha dela.
 */
async function forgetReferral(personRef, uid) {
  if (!personRef) return;
  const sumRef = personRef.parent.parent;
  const [person, sum] = await Promise.all([personRef.get(), sumRef.get()]);
  const last = sum.exists ? sum.get('lastReward') : null;
  const mine =
    last &&
    (last.uid === uid ||
      (!last.uid && person.exists && last.name && last.name === person.get('name')));
  if (mine) await sumRef.update({ lastReward: FieldValue.delete() });
  await personRef.delete();
}

async function purgeUserData(db, uid, logger) {
  // Antes de o perfil sumir (a marca de quem convidou mora nele).
  let personRef = null;
  try {
    personRef = await inviterPersonRef(db, uid);
  } catch (e) {
    logger.error('conta: falha ao ler quem convidou', { uid, error: e.message });
  }
  const steps = [
    // Antes do perfil: o webhook do RevenueCat confere a lápide e não
    // recria `users/{uid}` com evento atrasado (ver revenuecat.js).
    [
      'lápide',
      () =>
        db.doc(`${TOMBSTONES}/${uid}`).set({ deletedAt: FieldValue.serverTimestamp() }),
    ],
    // Antes do perfil: lê o registro de cenas para guardar o Desafio do
    // adversário.
    ['esquinas', () => settleCornersOfDeleted(db, uid)],
    ['perfil', () => db.recursiveDelete(db.doc(`users/${uid}`))],
    // Saldo de meses ganhos por convite (referral.js). A marca de quem
    // convidou mora em users/{uid}/server e sai junto com o perfil.
    // Com a lista de quem esta pessoa trouxe (people/*, nomes).
    ['indicações', () => db.recursiveDelete(db.doc(`referralRewards/${uid}`))],
    ['indicação recebida', () => forgetReferral(personRef, uid)],
    // Pedido de Plus pastor (nome, igreja, cidade): some, e a igreja pode
    // pedir de novo por outra pessoa.
    ['pastor', () => db.doc(`pastorGrants/${uid}`).delete()],
    // Títulos do mês: some o perfil de títulos e o nome nos fechamentos.
    ['títulos', () => db.doc(`caravanTitles/${uid}`).delete()],
    // Detalhes da assinatura (revenuecat.splitPlus) e Plus manual do painel.
    ['plus', () => Promise.all([db.doc(`plusState/${uid}`).delete(), db.doc(`manualPlusGrants/${uid}`).delete()])],
    // Códigos de Plus resgatados e tentativas (plus_codes.js).
    ['códigos de Plus', () => plusCodes.forget(db, uid)],
    // Contagem de convites de Desafio do dia (corner_push.inviteGate).
    ['convites do dia', () => db.doc(`cornerInviteLog/${uid}`).delete()],
    ['fechamentos', () => scrubMonthCloses(db, uid)],
    ['placares', async () => deleteRefs(db, await rankingRefs(db, uid))],
    ['grupos', () => leaveRooms(db, uid)],
    ['companhias', () => leaveCompanions(db, uid, { scrubName: true })],
    ['convites', async () => deleteRefs(db, await participantDocs(db, 'roomInvites', uid))],
    ['convites de companhia', async () => deleteRefs(db, await participantDocs(db, 'companionInvites', uid))],
    ['fornalha', async () => deleteRefs(db, await fornalhaRefs(db, uid))],
    // Prova, prêmio e foto do Advento; sai dos grupos e duplas da foto.
    ['advento', () => forgetSeasonWalks(db, uid)],
    ['passes', async () => deleteRefs(db, await trailGiftRefs(db, uid))],
    ['passes recebidos', () => detachReceivedGifts(db, uid)],
    ['reconhecimentos', async () => deleteRefs(db, await sentRecognitionRefs(db, uid, logger))],
    ['autoria', () => detachAuthorship(db, uid)],
  ];

  // Uma etapa que falha não impede as outras.
  const failed = [];
  for (const [label, run] of steps) {
    try {
      await run();
    } catch (e) {
      failed.push(label);
      logger.error(`conta: falha em ${label}`, { uid, error: e.message });
    }
  }
  return failed;
}

module.exports = {
  settleCornersOfDeleted,
  inviterPersonRef,
  purgeUserData,
  rankingRefs,
  deleteRefs,
  scrubMonthCloses,
  leaveRooms,
  roomsOf,
  answerRefsOf,
  sentNudgeRefsOf,
  leaveCompanions,
  liveBoardRefs,
  closePendingInvites,
  fornalhaRefs,
  forgetSeasonWalks,
  forgetReferral,
};
