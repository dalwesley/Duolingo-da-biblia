'use strict';

/**
 * Leituras do painel que o cliente não pode fazer sozinho (regras fecham
 * prova do Advento, convites, companhias e a marca do webhook). Entram pelo
 * callable `moderateUser`, que já confere se quem chama é admin.
 *
 *   ops       saúde do webhook RevenueCat (`ops/revenuecat`)
 *   advent    quem caminha o Advento: provas, dupla/grupo, nível e meses
 *   timeline  o que aconteceu com uma conta, em ordem
 *
 * Só leitura. O webhook grava a marca em `recordWebhook`.
 */

const { FieldValue } = require('firebase-admin/firestore');
const advent = require('./advent');

const OPS_REF = 'ops/revenuecat';

const msOf = (t) => {
  if (t == null) return null;
  if (typeof t === 'number') return Number.isFinite(t) ? t : null;
  if (typeof t.toMillis === 'function') return t.toMillis();
  if (typeof t === 'string') {
    const ms = Date.parse(t.length === 10 ? `${t}T12:00:00Z` : t);
    return Number.isNaN(ms) ? null : ms;
  }
  return null;
};

// ---- Webhook --------------------------------------------------------------

/**
 * Carimbo de cada entrega do webhook. Nunca derruba a entrega.
 * `outcome`: 'ok' | 'ignored' | 'unauthorized' | 'error'.
 */
async function recordWebhook(db, { outcome, event, error } = {}) {
  const now = FieldValue.serverTimestamp();
  const patch = { received: FieldValue.increment(1), lastAt: now, lastOutcome: outcome };
  if (outcome === 'ok' || outcome === 'ignored') {
    patch.lastOkAt = now;
    patch.lastType = String(event?.type || '');
    patch.lastEnv = String(event?.environment || '');
    patch.lastStore = String(event?.store || '');
    if (outcome === 'ok' && event?.environment === 'PRODUCTION') patch.lastProductionAt = now;
  } else if (outcome === 'unauthorized') {
    patch.lastUnauthorizedAt = now;
  } else if (outcome === 'error') {
    patch.lastErrorAt = now;
    patch.lastError = String(error || '').slice(0, 300);
  }
  await db.doc(OPS_REF).set(patch, { merge: true });
}

async function opsStatus(db) {
  const [snap, plus] = await Promise.all([
    db.doc(OPS_REF).get(),
    db.collection('users').where('plusActive', '==', true).get(),
  ]);
  const d = snap.exists ? snap.data() : {};
  const iso = (k) => (msOf(d[k]) ? new Date(msOf(d[k])).toISOString() : null);
  let viaWebhook = 0;
  let manual = 0;
  let trial = 0;
  // Origem e teste moram em plusState (revenuecat.splitPlus); perfil ainda
  // não migrado guarda no público.
  const states = plus.docs.length
    ? await db.getAll(...plus.docs.map((u) => db.doc(`plusState/${u.id}`)))
    : [];
  plus.docs.forEach((u, i) => {
    const s = { ...u.data(), ...(states[i]?.data() || {}) };
    if (s.plusSource === 'revenuecat') viaWebhook += 1;
    else manual += 1;
    if (s.plusInTrial === true) trial += 1;
  });
  return {
    webhook: {
      received: d.received || 0,
      lastAt: iso('lastAt'),
      lastOkAt: iso('lastOkAt'),
      lastProductionAt: iso('lastProductionAt'),
      lastOutcome: d.lastOutcome || null,
      lastType: d.lastType || null,
      lastEnv: d.lastEnv || null,
      lastStore: d.lastStore || null,
      lastUnauthorizedAt: iso('lastUnauthorizedAt'),
      lastErrorAt: iso('lastErrorAt'),
      lastError: d.lastError || null,
    },
    plus: { total: plus.size, viaWebhook, manual, trial },
  };
}

// ---- Advento --------------------------------------------------------------

/** Roster vivo (antes da foto): mesma regra da foto, com os dados de agora. */
async function liveRoster(db, cfg) {
  const companies = (
    await db.collection('companies').select('hostId', 'guestId', 'endedAt', 'guestJoinedAt').get()
  ).docs.map((d) => {
    const x = d.data() || {};
    return {
      hostId: x.hostId,
      guestId: x.guestId,
      endedAt: x.endedAt || null,
      createdMs: advent.msOf(d.createTime),
      guestJoinedMs: advent.msOf(x.guestJoinedAt),
    };
  });
  const [memberRooms, roomDocs] = await Promise.all([
    advent.roomMembers(db),
    db.collection('rooms').select('name').get(),
  ]);
  const roomName = new Map(roomDocs.docs.map((r) => [r.id, r.get('name') || '']));
  const rooms = memberRooms.map((r) => ({ ...r, name: roomName.get(r.code) || '' }));
  const roster = advent.buildRoster(cfg, { companies, rooms });
  const names = Object.fromEntries(rooms.map((r) => [r.code, r.name]));
  return { ...roster, roomNames: names };
}

async function savedRoster(db, cfg) {
  const base = `seasonWalks/${cfg.id}`;
  const [users, groups] = await Promise.all([
    db.collection(`${base}/roster`).get(),
    db.collection(`${base}/groups`).get(),
  ]);
  const roster = { users: {}, groups: {}, roomNames: {} };
  for (const d of users.docs) roster.users[d.id] = { pairs: d.get('pairs') || [], groups: d.get('groups') || [] };
  for (const d of groups.docs) roster.groups[d.id] = d.get('members') || [];
  const codes = Object.keys(roster.groups);
  if (codes.length) {
    const rooms = await db.getAll(...codes.map((c) => db.doc(`rooms/${c}`)));
    for (const r of rooms) if (r.exists) roster.roomNames[r.id] = r.get('name') || '';
  }
  return roster;
}

async function adventStatus(db, campaignId = 'advento-2026') {
  const cfg = await advent.loadConfig(db, campaignId);
  if (!cfg) throw new Error(`Campanha desconhecida: ${campaignId}`);
  const base = `seasonWalks/${cfg.id}`;
  const [walkers, proofs, rewards, meta] = await Promise.all([
    db.collection(`${base}/walkers`).get(),
    db.collection(`${base}/proof`).get(),
    db.collection(`${base}/rewards`).get(),
    db.doc(`${base}/server/roster`).get(),
  ]);
  const rosterTaken = Boolean(meta.exists && meta.get('takenAtMs'));
  const roster = rosterTaken ? await savedRoster(db, cfg) : await liveRoster(db, cfg);

  const people = new Map();
  const person = (uid) => {
    if (!people.has(uid)) {
      people.set(uid, {
        uid,
        name: '',
        joined: false,
        walkerDays: 0,
        proven: 0,
        completedAtMs: null,
        lastDoneMs: null,
        rejects: 0,
        lastReject: null,
        tier: 'none',
        months: 0,
        grantedMonths: 0,
        pairs: [],
        groups: [],
      });
    }
    return people.get(uid);
  };
  for (const d of walkers.docs) {
    const p = person(d.id);
    p.joined = true;
    p.name = d.get('name') || p.name;
    p.walkerDays = d.get('days') || 0;
  }
  for (const d of proofs.docs) {
    const p = person(d.id);
    p.proven = d.get('count') || 0;
    p.completedAtMs = d.get('completedAtMs') || null;
    p.lastDoneMs = d.get('lastDoneMs') || null;
    p.rejects = d.get('rejects') || 0;
    p.lastReject = d.get('lastReject') || null;
  }
  for (const d of rewards.docs) {
    const p = person(d.id);
    p.tier = d.get('tier') || 'none';
    p.months = d.get('months') || 0;
    p.grantedMonths = d.get('grantedMonths') || 0;
  }
  // Dupla/grupo só importa para quem caminha.
  for (const [uid, r] of Object.entries(roster.users)) {
    if (!people.has(uid)) continue;
    const p = person(uid);
    p.pairs = r.pairs || [];
    p.groups = r.groups || [];
  }

  // Nomes que faltam (provas de quem não está em walkers, parceiros).
  const need = new Set();
  for (const p of people.values()) {
    if (!p.name) need.add(p.uid);
    for (const o of p.pairs) if (!people.get(o)?.name) need.add(o);
  }
  const names = {};
  const ids = [...need];
  for (let i = 0; i < ids.length; i += 100) {
    const snaps = await db.getAll(...ids.slice(i, i + 100).map((u) => db.doc(`users/${u}`)));
    for (const s of snaps) {
      if (s.exists) names[s.id] = s.get('userName') || s.get('name') || s.get('displayName') || '';
    }
  }
  for (const p of people.values()) if (!p.name) p.name = names[p.uid] || '';
  for (const uid of Object.keys(names)) if (!people.has(uid)) people.set(uid, null);

  const nameOf = (uid) => people.get(uid)?.name || names[uid] || '';
  const list = [...people.values()].filter(Boolean).map((p) => ({
    ...p,
    pairs: p.pairs.map((o) => ({ uid: o, name: nameOf(o), proven: people.get(o)?.proven || 0 })),
    groups: p.groups.map((code) => ({
      code,
      name: roster.roomNames[code] || '',
      size: (roster.groups[code] || []).length,
      proven: (roster.groups[code] || []).filter((m) => (people.get(m)?.proven || 0) > 0).length,
    })),
    // Melhor nível possível hoje, se todos concluírem.
    potential: p.groups.length ? 'group' : p.pairs.length ? 'pair' : 'solo',
  }));

  return {
    config: {
      id: cfg.id,
      startYmd: cfg.startYmd,
      days: cfg.days,
      deadline: new Date(cfg.deadlineMs).toISOString(),
      rosterAt: new Date(cfg.rosterAtMs).toISOString(),
      months: cfg.months,
      groupMin: cfg.groupMin,
    },
    rosterTaken,
    rosterTakenAt: rosterTaken ? new Date(meta.get('takenAtMs')).toISOString() : null,
    people: list,
  };
}

// ---- Linha do tempo -------------------------------------------------------

/**
 * Marcas de convite (`users/{x}/server/referral`) que apontam para `uid`.
 * Consulta de grupo precisa de índice que o projeto não declara: sem ele,
 * varre as contas (poucas centenas hoje; só o admin chama).
 */
async function invitedBy(db, uid) {
  try {
    const snap = await db.collectionGroup('server').where('inviterUid', '==', uid).get();
    return snap.docs;
  } catch (_) {
    const users = await db.collection('users').select().limit(5000).get();
    const refs = users.docs.map((d) => d.ref.collection('server').doc('referral'));
    const out = [];
    for (let i = 0; i < refs.length; i += 300) {
      const snaps = await db.getAll(...refs.slice(i, i + 300));
      for (const s of snaps) if (s.exists && s.get('inviterUid') === uid) out.push(s);
    }
    return out;
  }
}

async function timeline(db, auth, uid) {
  const events = [];
  const push = (ms, kind, text, extra = {}) => {
    if (ms == null) return;
    events.push({ at: new Date(ms).toISOString(), kind, text, ...extra });
  };
  const safe = (p) => p.catch(() => null);

  const [user, authUser, referral, rewardsSum, rcMark, plusState] = await Promise.all([
    db.doc(`users/${uid}`).get(),
    safe(auth.getUser(uid)),
    db.doc(`users/${uid}/server/referral`).get(),
    db.doc(`referralRewards/${uid}`).get(),
    db.doc(`users/${uid}/server/revenuecat`).get(),
    db.doc(`plusState/${uid}`).get(),
  ]);
  const u = { ...(user.exists ? user.data() : {}), ...(plusState.exists ? plusState.data() : {}) };

  if (authUser) {
    push(msOf(authUser.metadata?.creationTime), 'account', 'Criou a conta', {
      detail: (authUser.providerData || []).map((p) => p.providerId).join(', '),
    });
    push(msOf(authUser.metadata?.lastSignInTime), 'account', 'Último login');
  }
  push(msOf(u.firstOpenDate), 'app', 'Primeiro acesso ao app');
  push(msOf(u.firstLessonDate), 'scene', 'Primeira cena', { detail: u.firstLessonTrailSlug || '' });
  for (const [slug, at] of Object.entries(u.trailChosenAt || {})) push(msOf(at), 'trail', 'Escolheu a trilha', { detail: slug });
  for (const [slug, at] of Object.entries(u.trailsLeftAt || {})) push(msOf(at), 'trail', 'Deixou a trilha', { detail: slug });
  push(msOf(u.lastMissionCompletedDate), 'scene', 'Última cena concluída', { detail: u.lastMissionSlug || '' });
  push(msOf(u.lastBibleReadDate), 'bible', 'Última leitura na Bíblia');
  push(msOf(u.lastSeenDate), 'app', 'Visto por último', {
    detail: [u.platform, u.appVersion].filter(Boolean).join(' '),
  });

  if (referral.exists) {
    const inviter = referral.get('inviterUid');
    push(msOf(referral.get('createdAt')), 'invite', 'Entrou por convite', {
      detail: `via ${referral.get('via') || '?'}`,
      uid: inviter,
    });
    push(msOf(referral.get('rewardedAt')), 'invite', 'Pagou Plus: mês contado para quem convidou', { uid: inviter });
  }
  for (const d of await invitedBy(db, uid)) {
    const invitee = d.ref.parent.parent?.id;
    push(msOf(d.get('createdAt')), 'invite', 'Convidou alguém que entrou', { uid: invitee });
    push(msOf(d.get('rewardedAt')), 'invite', 'Ganhou mês: convidado pagou Plus', { uid: invitee });
  }

  if (rcMark.exists) {
    push(msOf(rcMark.get('lastEventAtMs')), 'plus', `RevenueCat: ${rcMark.get('lastEventType') || 'evento'}`);
  }
  if (u.plusActive) {
    const until = msOf(u.plusExpiresAt);
    push(msOf(u.plusUpdatedAt) || null, 'plus', u.plusInTrial ? 'Plus em teste grátis' : 'Plus ativo', {
      detail: until ? `até ${new Date(until).toISOString().slice(0, 10)}` : 'sem data (ligado à mão?)',
    });
  }
  if (rewardsSum.exists) {
    const r = rewardsSum.data();
    if (r.banked || r.adventMonths || r.earned) {
      push(msOf(r.updatedAt), 'plus', 'Saldo de meses grátis', {
        detail: `guardados ${r.banked || 0} · Advento ${r.adventMonths || 0}`,
      });
    }
  }

  const [hosted, guested, giftsFrom, giftsTo] = await Promise.all([
    safe(db.collection('companies').where('hostId', '==', uid).get()),
    safe(db.collection('companies').where('guestId', '==', uid).get()),
    safe(db.collection('trailGifts').where('fromUid', '==', uid).get()),
    safe(db.collection('trailGifts').where('toUid', '==', uid).get()),
  ]);
  for (const d of [...(hosted?.docs || []), ...(guested?.docs || [])]) {
    const other = d.get('hostId') === uid ? d.get('guestId') : d.get('hostId');
    const otherName = d.get('hostId') === uid ? d.get('guestName') : d.get('hostName');
    const start = msOf(d.get('guestJoinedAt')) || msOf(d.createTime);
    push(start, 'together', 'Companhia começou', { detail: otherName || '', uid: other });
    push(msOf(d.get('endedAt')), 'together', 'Companhia terminou', { detail: otherName || '', uid: other });
  }
  for (const d of giftsFrom?.docs || []) {
    push(msOf(d.get('createdAt')), 'gift', 'Criou presente de trilha', { detail: d.id });
    push(msOf(d.get('redeemedAt')), 'gift', 'Presente resgatado', { detail: d.get('toName') || '', uid: d.get('toUid') });
  }
  for (const d of giftsTo?.docs || []) {
    push(msOf(d.get('redeemedAt')), 'gift', 'Recebeu presente de trilha', { detail: d.get('trailSlug') || '', uid: d.get('fromUid') });
  }

  const rooms = await safe(db.collection('rooms').listDocuments());
  if (rooms?.length) {
    const memberRefs = rooms.map((r) => r.collection('members').doc(uid));
    for (let i = 0; i < memberRefs.length; i += 100) {
      const snaps = await db.getAll(...memberRefs.slice(i, i + 100));
      const hits = snaps.filter((s) => s.exists);
      const roomSnaps = hits.length ? await db.getAll(...hits.map((s) => s.ref.parent.parent)) : [];
      hits.forEach((s, k) => {
        push(msOf(s.createTime), 'together', 'Entrou no grupo', { detail: roomSnaps[k]?.get('name') || s.ref.parent.parent.id });
      });
    }
  }

  const [rep1, rep2, rep3, rep4, mod] = await Promise.all([
    safe(db.collection('user_reports').where('targetUid', '==', uid).get()),
    safe(db.collection('user_reports').where('reporterUid', '==', uid).get()),
    safe(db.collection('app_reports').where('uid', '==', uid).get()),
    safe(db.collection('content_question_reports').where('uid', '==', uid).get()),
    safe(db.collection('moderation_log').where('uid', '==', uid).get()),
  ]);
  for (const d of rep1?.docs || []) push(msOf(d.get('createdAt')), 'report', 'Foi denunciada', { detail: d.get('reason') || '' });
  for (const d of rep2?.docs || []) push(msOf(d.get('createdAt')), 'report', 'Denunciou alguém', { detail: d.get('reason') || '', uid: d.get('targetUid') });
  for (const d of rep3?.docs || []) push(msOf(d.get('createdAt')), 'report', 'Relatou problema no app', { detail: String(d.get('comment') || d.get('category') || '').slice(0, 80) });
  for (const d of rep4?.docs || []) push(msOf(d.get('createdAt')), 'report', 'Relatou erro em pergunta', { detail: String(d.get('comment') || d.get('reason') || '').slice(0, 80) });
  for (const d of mod?.docs || []) push(msOf(d.get('at')), 'moderation', `Moderação: ${d.get('action') || ''}`, { detail: d.get('reason') || '' });

  for (const id of Object.keys(advent.DEFAULTS)) {
    const p = await safe(db.doc(`seasonWalks/${id}/proof/${uid}`).get());
    if (p?.exists) {
      push(p.get('lastDoneMs'), 'season', `${id}: ${p.get('count') || 0} cena(s) provada(s)`);
      push(p.get('completedAtMs'), 'season', `${id}: concluiu`);
    }
    const r = await safe(db.doc(`seasonWalks/${id}/rewards/${uid}`).get());
    if (r?.exists) push(r.get('firstAtMs'), 'season', `${id}: prêmio ${r.get('tier')} · ${r.get('months') || 0} mês(es)`);
  }

  await activity(db, uid, push, safe);

  events.sort((a, b) => (a.at < b.at ? 1 : a.at > b.at ? -1 : 0));
  return { events };
}

const MODE_LABEL = { semente: 'Observação', caminhada: 'Compreensão', profundezas: 'Interpretação' };
/** Meio-dia em Brasília: um dia sem hora fica no meio do dia certo. */
const dayMs = (ymd) => Date.parse(`${ymd}T15:00:00Z`);

/**
 * Atividade recente, uma linha por coisa feita: cada cena (registro do
 * servidor, com hora; o `missionCompletedOn` cobre o que é mais velho),
 * capítulos lidos por dia, Fornalha e Desafio.
 */
async function activity(db, uid, push, safe) {
  const [record, priv, corners] = await Promise.all([
    safe(db.doc(`users/${uid}/server/sceneSteps`).get()),
    safe(db.doc(`users/${uid}/private/data`).get()),
    safe(db.collection('corners').where('participantIds', 'array-contains', uid).get()),
  ]);

  const seen = new Set();
  const scenes = (record?.exists && record.get('scenes')) || {};
  for (const [key, e] of Object.entries(scenes)) {
    if (!e || typeof e.d !== 'string') continue;
    // `o` = hora em que terminou no app; `at` = hora em que o servidor aceitou.
    const at = Number(e.o) || Number(e.at) || dayMs(e.d);
    const timed = Boolean(Number(e.o) || Number(e.at));
    if (key.startsWith('reset:')) continue; // jogo de antes do "Apagar progresso"
    if (key.startsWith('fornalha:')) {
      push(at, 'fornalha', 'Jogou a Fornalha', { detail: `+${e.s || 0} passos`, timed });
      continue;
    }
    if (key.startsWith('memory:')) {
      push(at, 'scene', 'Memorizou versículo', { detail: `+${e.s || 0} passos${e.m ? ' · firme' : ''}`, timed });
      continue;
    }
    if (key.startsWith('review:')) {
      push(at, 'scene', 'Revisou erros', { detail: `${e.c || 0} acerto(s) · +${e.s || 0} passos`, timed });
      continue;
    }
    const cut = key.lastIndexOf('@');
    const slug = cut > 0 ? key.slice(0, cut) : key;
    const mode = cut > 0 ? key.slice(cut + 1) : '';
    seen.add(slug);
    const bits = [slug, MODE_LABEL[mode] || mode, e.x ? `recusada (${e.x})` : `+${e.s || 0} passos`];
    push(at, 'scene', 'Jogou a cena', { detail: bits.filter(Boolean).join(' · '), timed });
  }

  const p = priv?.exists ? priv.data() : {};
  for (const [slug, d] of Object.entries(p.missionCompletedOn || {})) {
    if (seen.has(slug) || typeof d !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(d)) continue;
    push(dayMs(d), 'scene', 'Concluiu a cena', { detail: slug });
  }

  const readByDay = {};
  for (const [key, d] of Object.entries(p.bibleChapterReadOn || {})) {
    if (typeof d !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(d)) continue;
    (readByDay[d] ??= []).push(key.replace(':', ' '));
  }
  for (const [d, list] of Object.entries(readByDay)) {
    const shown = list.slice(0, 6).join(', ') + (list.length > 6 ? ` +${list.length - 6}` : '');
    push(dayMs(d), 'bible', `Leu ${list.length} capítulo(s)`, { detail: shown });
  }

  for (const c of corners?.docs || []) {
    const mine = c.get('challengerId') === uid;
    const other = mine ? c.get('opponentId') : c.get('challengerId');
    const kind = c.get('kind') === 'fornalha' ? 'Fornalha' : 'Cenas';
    push(msOf(c.createTime), 'duel', mine ? 'Desafiou alguém' : 'Foi desafiada', { detail: kind, uid: other, timed: true });
    push(msOf(c.get(mine ? 'challengerDoneAt' : 'opponentDoneAt')), 'duel', 'Jogou o Desafio', { detail: kind, uid: other, timed: true });
  }
}


/**
 * Recortes sociais do Funil: quem está em Companhia (sala de 2), em grupo
 * (sala de 3+), já jogou Desafio, ou entrou por convite. Só uids, mais
 * contagens por conta para o Suporte: Desafios (`duels`) e dias de Fornalha.
 */
async function funnelSocial(db) {
  const [members, corners, refs, players] = await Promise.all([
    db.collectionGroup('members').select().get(),
    db.collection('corners').select('participantIds', 'challengerId').get(),
    db.collectionGroup('server').where('inviterUid', '!=', null).select('inviterUid').get().catch(() => null),
    // Mesma coleção de nome `players` existe nas ligas: fica só a da Fornalha.
    db.collectionGroup('players').select().get().catch(() => null),
  ]);
  const rooms = new Map();
  for (const d of members.docs) {
    const room = d.ref.parent.parent;
    if (!room || room.parent.id !== 'rooms') continue;
    if (!rooms.has(room.id)) rooms.set(room.id, []);
    rooms.get(room.id).push(d.id);
  }
  const pair = new Set();
  const group = new Set();
  for (const list of rooms.values()) {
    for (const uid of list) (list.length >= 3 ? group : list.length === 2 ? pair : null)?.add(uid);
  }
  const duel = new Set();
  // Por conta: quantos Desafios jogou e quantos ela mesma começou.
  const duels = {};
  for (const d of corners.docs) {
    const by = d.get('challengerId');
    for (const uid of d.get('participantIds') || []) {
      duel.add(uid);
      duels[uid] ??= { n: 0, started: 0 };
      duels[uid].n += 1;
      if (uid === by) duels[uid].started += 1;
    }
  }
  // Por conta: dias (YYYY-MM-DD) em que jogou a Fornalha.
  const fornalha = {};
  for (const d of players?.docs || []) {
    const dayDoc = d.ref.parent.parent;
    if (!dayDoc || dayDoc.parent.id !== 'fornalha') continue;
    (fornalha[d.id] ??= []).push(dayDoc.id);
  }
  for (const list of Object.values(fornalha)) list.sort();
  const invited = [];
  for (const d of refs?.docs || []) {
    if (d.id === 'referral' && d.ref.parent.parent) invited.push(d.ref.parent.parent.id);
  }
  return { pair: [...pair], group: [...group], duel: [...duel], duels, fornalha, fornalhaOk: !!players, invited, invitedOk: !!refs };
}

/**
 * Dados privados que o Funil e a página Conteúdo usam, resumidos: o painel
 * não lê `users/{uid}/private/data` (só o dono lê). Nada pessoal sai daqui:
 * só ajustes, contadores de acerto, dias das cenas e dias de leitura da Bíblia.
 */
async function funnelPrivate(db) {
  const snap = await db.collectionGroup('private')
    .select('settings', 'answerCorrect', 'answerTotal', 'trailAnswerCorrect', 'trailAnswerTotal',
      'domainAnswerCorrect', 'domainAnswerTotal', 'missionCompletedOn', 'companionCodes', 'authProvider', 'bibleReadingPlan', 'sceneExits',
      'bibleChapterReadOn')
    .get();
  const people = {};
  const sum = (into, from) => {
    for (const [k, v] of Object.entries(from || {})) into[k] = (into[k] || 0) + (Number(v) || 0);
  };
  const byType = { correct: {}, total: {} };
  const byTrail = { correct: {}, total: {} };
  const byDomain = { correct: {}, total: {} };
  // Saída no meio da cena, já somada (sem uid): { cena: { people, times, acts } }.
  const exits = {};
  for (const d of snap.docs) {
    if (d.id !== 'data' || d.ref.parent.parent?.parent?.id !== 'users') continue;
    const uid = d.ref.parent.parent.id;
    const st = d.get('settings') || {};
    const done = Object.values(d.get('missionCompletedOn') || {}).filter((x) => typeof x === 'string');
    const total = Object.values(d.get('answerTotal') || {}).reduce((a, b) => a + (Number(b) || 0), 0);
    const correct = Object.values(d.get('answerCorrect') || {}).reduce((a, b) => a + (Number(b) || 0), 0);
    people[uid] = {
      push: st.notifications !== false,
      dailyGoal: Number(st.dailyGoal) || 1,
      lang: String(st.language || 'device'),
      reminderHour: st.reminderHour == null ? null : Number(st.reminderHour),
      streakGoal: Number(st.streakGoal) || 0,
      intent: String(st.intent || ''),
      companion: (d.get('companionCodes') || []).length > 0,
      auth: String(d.get('authProvider') || ''),
      readingPlan: d.get('bibleReadingPlan')?.active === true,
      sceneDays: done.sort(),
      // Dias (YYYY-MM-DD) em que leu ao menos um capítulo; o Suporte soma aos dias de cena.
      readDays: [...new Set(Object.values(d.get('bibleChapterReadOn') || {})
        .filter((x) => typeof x === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(x)))].sort(),
      // Capítulos com data por mês ("YYYY-MM" → n): os que valem no placar
      // Leitura (marcado rápido demais fica sem data e não conta).
      readMonths: Object.values(d.get('bibleChapterReadOn') || {}).reduce((m, x) => {
        if (typeof x === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(x)) m[x.slice(0, 7)] = (m[x.slice(0, 7)] || 0) + 1;
        return m;
      }, {}),
      acc: total ? correct / total : null,
    };
    sum(byType.correct, d.get('answerCorrect'));
    sum(byType.total, d.get('answerTotal'));
    sum(byTrail.correct, d.get('trailAnswerCorrect'));
    sum(byTrail.total, d.get('trailAnswerTotal'));
    sum(byDomain.correct, d.get('domainAnswerCorrect'));
    sum(byDomain.total, d.get('domainAnswerTotal'));
    for (const [k, v] of Object.entries(d.get('sceneExits') || {})) {
      exits[k] ??= { people: 0, times: 0, acts: [] };
      exits[k].people += 1;
      exits[k].times += Number(v?.n) || 1;
      if (v?.total) exits[k].acts.push(`${v.act}/${v.total}`);
    }
  }
  return { people, byType, byTrail, byDomain, exits };
}

/** Engajamento social: Desafio, Fornalha, passes de trilha, convites. */
async function engagement(db) {
  const [corners, gifts, links, refs, days] = await Promise.all([
    db.collection('corners').select('status', 'revenge', 'weekStart', 'forfeit').get(),
    db.collection('trailGifts').select('month', 'redeemedAt', 'redeemedBy').get(),
    db.collection('inviteLinks').select('uid').get(),
    db.collectionGroup('server').where('inviterUid', '!=', null).select('inviterUid', 'rewardedAt').get().catch(() => null),
    db.collection('fornalha').orderBy('day', 'desc').limit(14).select('day').get(),
  ]);
  const duel = { total: corners.size, byStatus: {}, revenge: 0, forfeit: 0, byWeek: {} };
  for (const d of corners.docs) {
    const st = String(d.get('status') || '?');
    duel.byStatus[st] = (duel.byStatus[st] || 0) + 1;
    if (d.get('revenge')) duel.revenge += 1;
    if (d.get('forfeit') === true) duel.forfeit += 1;
    const w = String(d.get('weekStart') || '');
    if (w) duel.byWeek[w] = (duel.byWeek[w] || 0) + 1;
  }
  const gift = { total: gifts.size, redeemed: 0, byMonth: {} };
  for (const d of gifts.docs) {
    const m = String(d.get('month') || '?');
    gift.byMonth[m] ??= { sent: 0, redeemed: 0 };
    gift.byMonth[m].sent += 1;
    if (d.get('redeemedAt') || d.get('redeemedBy')) {
      gift.redeemed += 1;
      gift.byMonth[m].redeemed += 1;
    }
  }
  const invited = (refs?.docs || []).filter((d) => d.id === 'referral');
  const invite = {
    links: links.size,
    inviters: new Set(invited.map((d) => d.get('inviterUid'))).size,
    joined: invited.length,
    // Conta criada até 7 dias antes de entrar pelo convite (referral.js).
    newAccounts: invited.filter((d) => d.get('newAccount') === true).length,
    rewarded: invited.filter((d) => d.get('rewardedAt')).length,
    ok: !!refs,
  };
  const furnace = await Promise.all(days.docs.map(async (d) => {
    const c = await d.ref.collection('players').count().get();
    return { day: d.get('day') || d.id, players: c.data().count };
  }));
  return { duel, gift, invite, furnace };
}

module.exports = { recordWebhook, opsStatus, funnelSocial, funnelPrivate, engagement, adventStatus, timeline, OPS_REF };
