'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const M = require('./moderation');

/** Firestore mínimo em memória: o bastante para moderation.js. */
function fakeDb(seed = {}) {
  const docs = new Map(Object.entries(seed));
  const log = [];
  const added = [];
  const ref = (path) => ({
    path,
    id: path.split('/').pop(),
    async get() {
      const d = docs.get(path);
      return { exists: d !== undefined, ref: this, id: this.id, data: () => d, get: (k) => d?.[k] };
    },
    async set(data, opts) {
      docs.set(path, opts?.merge ? { ...(docs.get(path) || {}), ...data } : data);
    },
    async update(data) {
      docs.set(path, { ...(docs.get(path) || {}), ...data });
    },
    async delete() {
      docs.delete(path);
    },
    collection: (name) => col(`${path}/${name}`),
  });
  const col = (path) => ({
    doc: (id) => ref(`${path}/${id}`),
    async add(data) {
      if (path === 'moderation_log') log.push(data);
      else added.push({ path, data });
      return ref(`${path}/x${log.length}`);
    },
    async listDocuments() {
      return [];
    },
    async get() {
      const ds = [...docs]
        .filter(([k]) => k.startsWith(`${path}/`) && !k.slice(path.length + 1).includes('/'))
        .map(([k, v]) => ({ id: k.split('/').pop(), data: () => v }));
      return { docs: ds, size: ds.length, empty: ds.length === 0 };
    },
    where: () => {
      const q = { async get() { return { docs: [], size: 0, empty: true }; }, limit: () => q };
      return q;
    },
  });
  return {
    docs,
    log,
    added,
    doc: ref,
    collection: col,
    async getAll(...refs) {
      return Promise.all(refs.map((r) => r.get()));
    },
    batch: () => ({ update() {}, delete() {}, async commit() {} }),
  };
}

function fakeAuth() {
  const calls = [];
  return {
    calls,
    async updateUser(uid, patch) { calls.push(['updateUser', uid, patch]); },
    async revokeRefreshTokens(uid) { calls.push(['revoke', uid]); },
    async deleteUser(uid) { calls.push(['delete', uid]); },
    async getUser(uid) {
      return { uid, email: 'x@y.z', disabled: false, providerData: [{ providerId: 'google.com' }], metadata: {} };
    },
  };
}

const logger = { info() {}, error() {}, warn() {} };
const deps = (db, auth) => ({ db, auth, messaging: { async send() {} }, fcmTokenOf: async () => null, logger });
const admin = { uid: 'adm', email: 'a@b.c' };
const seed = { 'admin_users/adm': { role: 'admin' }, 'admin_users/ed': { role: 'editor' } };

test('só admin modera', async () => {
  const db = fakeDb(seed);
  await assert.rejects(
    M.moderate(deps(db, fakeAuth()), { uid: 'ed' }, { uid: 'u1', action: 'ban', reason: 'spam' }),
    { code: 'permission-denied' },
  );
});

test('motivo é obrigatório e não modera a si nem a equipe', async () => {
  const db = fakeDb(seed);
  const auth = fakeAuth();
  await assert.rejects(M.moderate(deps(db, auth), admin, { uid: 'u1', action: 'ban', reason: '' }), { code: 'invalid-argument' });
  await assert.rejects(M.moderate(deps(db, auth), admin, { uid: 'adm', action: 'ban', reason: 'teste' }), { code: 'failed-precondition' });
  await assert.rejects(M.moderate(deps(db, auth), admin, { uid: 'ed', action: 'ban', reason: 'teste' }), { code: 'failed-precondition' });
  assert.equal(auth.calls.length, 0);
});

test('suspender desliga o login, grava estado, histórico e fecha a denúncia', async () => {
  const db = fakeDb({ ...seed, 'user_reports/r1': { status: 'open' } });
  const auth = fakeAuth();
  await M.moderate(deps(db, auth), admin, { uid: 'u1', action: 'suspend', days: 7, reason: 'nome ofensivo', reportId: 'r1' });
  assert.deepEqual(auth.calls[0], ['updateUser', 'u1', { disabled: true }]);
  assert.deepEqual(auth.calls[1], ['revoke', 'u1']);
  assert.equal(db.docs.get('moderation/u1').state, 'suspended');
  assert.equal(db.log[0].action, 'suspend');
  assert.equal(db.log[0].by, 'adm');
  assert.equal(db.docs.get('user_reports/r1').status, 'actioned');
});

test('inativar sai dos grupos e encerra as companhias (estado banned)', async () => {
  const db = fakeDb({ ...seed });
  const auth = fakeAuth();
  await M.moderate(deps(db, auth), admin, { uid: 'u1', action: 'ban', reason: 'spam' });
  assert.equal(db.docs.get('moderation/u1').state, 'banned');
  assert.equal(db.log[0].details.rooms, 'left');
  assert.deepEqual(db.log[0].details.companies, []);
});

test('prazo de suspensão fora da lista é recusado', async () => {
  const db = fakeDb(seed);
  await assert.rejects(
    M.moderate(deps(db, fakeAuth()), admin, { uid: 'u1', action: 'suspend', days: 365, reason: 'x y z' }),
    { code: 'invalid-argument' },
  );
});

test('trocar nome usa nome neutro estável', async () => {
  const db = fakeDb({ ...seed, 'users/abcd123': { userName: 'Ofensivo' } });
  await M.moderate(deps(db, fakeAuth()), admin, { uid: 'abcd123', action: 'rename', reason: 'nome ofensivo' });
  assert.equal(db.docs.get('users/abcd123').userName, 'Peregrino ABCD');
  assert.equal(M.neutralName('abcd123'), 'Peregrino ABCD');
});

test('trocar nome e tirar foto chegam na Fornalha e nos Desafios', async () => {
  const db = fakeDb({
    ...seed,
    'users/abcd123': { userName: 'Ofensivo', photoUrl: 'x.jpg' },
    'fornalha/2026-12-20/players/abcd123': { name: 'Ofensivo', photoUrl: 'x.jpg', score: 3 },
    'fornalha/2026-12-21/players/outra': { name: 'Outra' },
    'corners/c1': { challengerId: 'abcd123', opponentId: 'b', challengerName: 'Ofensivo', opponentName: 'Bia', participantIds: ['abcd123', 'b'] },
  });
  const col = db.collection;
  db.collection = (name) => {
    const c = col(name);
    if (name === 'fornalha') {
      return { ...c, listDocuments: async () => [db.doc('fornalha/2026-12-20'), db.doc('fornalha/2026-12-21')] };
    }
    if (name === 'corners') {
      return {
        ...c,
        where: () => ({
          async get() {
            const d = db.docs.get('corners/c1');
            return { docs: [{ id: 'c1', ref: db.doc('corners/c1'), get: (k) => d[k], data: () => d }] };
          },
        }),
      };
    }
    return c;
  };
  db.batch = () => {
    const ops = [];
    return { update: (ref, data) => ops.push([ref, data]), delete() {}, async commit() { for (const [r, d] of ops) await r.update(d); } };
  };
  await M.moderate(deps(db, fakeAuth()), admin, { uid: 'abcd123', action: 'rename', reason: 'nome ofensivo' });
  assert.equal(db.docs.get('fornalha/2026-12-20/players/abcd123').name, 'Peregrino ABCD');
  assert.equal(db.docs.get('fornalha/2026-12-20/players/abcd123').score, 3);
  assert.equal(db.docs.has('fornalha/2026-12-21/players/abcd123'), false);
  assert.equal(db.docs.get('corners/c1').challengerName, 'Peregrino ABCD');
  assert.equal(db.docs.get('corners/c1').opponentName, 'Bia');
  await M.moderate(deps(db, fakeAuth()), admin, { uid: 'abcd123', action: 'removePhoto', reason: 'foto' });
  assert.equal(db.docs.get('fornalha/2026-12-20/players/abcd123').photoUrl, null);
});

/** where(campo, '=='|'array-contains', valor) de verdade em qualquer coleção de topo. */
function withQueries(db) {
  const col = db.collection;
  db.collection = (name) => ({
    ...col(name),
    where: (field, op, value) => ({
      async get() {
        const docs = [...db.docs]
          .filter(([k, v]) => k.startsWith(`${name}/`) && k.split('/').length === 2)
          .filter(([, v]) => (op === '==' ? v[field] === value : Array.isArray(v[field]) && v[field].includes(value)))
          .map(([k, v]) => ({ id: k.split('/')[1], ref: db.doc(k), get: (f) => v[f], data: () => v }));
        return { docs, size: docs.length, empty: !docs.length };
      },
    }),
  });
  db.collectionGroup = () => ({ where: () => ({ async get() { return { docs: [] }; } }) });
  return db;
}

test('trocar nome chega no grupo que lidera, convites e passes', async () => {
  const db = withQueries(fakeDb({
    ...seed,
    'users/abcd123': { userName: 'Ofensivo' },
    'rooms/R1': { ownerId: 'abcd123', ownerName: 'Ofensivo' },
    'rooms/R2': { ownerId: 'x', ownerName: 'Xis' },
    'roomInvites/i1': { fromUid: 'abcd123', fromName: 'Ofensivo', toUid: 'b', toName: 'Bia' },
    'trailGifts/g1': { fromUid: 'b', fromName: 'Bia', toUid: 'abcd123', toName: 'Ofensivo' },
  }));
  const { details } = await M.moderate(deps(db, fakeAuth()), admin, { uid: 'abcd123', action: 'rename', reason: 'nome ofensivo' });
  assert.equal(db.docs.get('rooms/R1').ownerName, 'Peregrino ABCD');
  assert.equal(db.docs.get('rooms/R2').ownerName, 'Xis');
  assert.equal(db.docs.get('roomInvites/i1').fromName, 'Peregrino ABCD');
  assert.equal(db.docs.get('roomInvites/i1').toName, 'Bia');
  assert.equal(db.docs.get('trailGifts/g1').toName, 'Peregrino ABCD');
  assert.equal(details.elsewhere.roomOwner, 1);
});

test('foto tirada não volta quando o app regrava a do login; foto nova fica', async () => {
  const db = withQueries(fakeDb({ ...seed, 'users/u1': { userName: 'Ana', photoUrl: 'https://g/old.jpg' } }));
  const auth = fakeAuth();
  auth.getUser = async (uid) => ({ uid, photoURL: 'https://g/old.jpg', providerData: [{ photoURL: 'https://g/old.jpg' }] });
  await M.moderate(deps(db, auth), admin, { uid: 'u1', action: 'removePhoto', reason: 'foto' });
  assert.notEqual(db.docs.get('users/u1').photoUrl, 'https://g/old.jpg');
  const state = db.docs.get('moderation/u1');
  assert.equal(state.photoRemoved, true);
  // fakeDb não resolve arrayUnion: grava o valor como veio.
  db.docs.set('moderation/u1', { ...state, photoRemovedUrls: ['https://g/old.jpg'] });
  // O app regravou a foto do Google: sai de novo.
  db.docs.set('users/u1', { userName: 'Ana', photoUrl: 'https://g/old.jpg' });
  assert.equal(await M.enforcePhotoLock({ db, logger }, 'u1', {}, { photoUrl: 'https://g/old.jpg' }), true);
  assert.notEqual(db.docs.get('users/u1').photoUrl, 'https://g/old.jpg');
  // Foto nova (outra): fica.
  assert.equal(await M.enforcePhotoLock({ db, logger }, 'u1', {}, { photoUrl: 'https://g/new.jpg' }), false);
  // Sem mudança na foto: nem lê o estado.
  assert.equal(await M.enforcePhotoLock({ db, logger }, 'u1', { photoUrl: 'a' }, { photoUrl: 'a' }), false);
});

test('foto tirada em outro tamanho também sai; varredura completa 1 vez por dia', async () => {
  const old = 'https://lh3.googleusercontent.com/a/ABC=s96-c';
  const big = 'https://lh3.googleusercontent.com/a/ABC=s400-c';
  const db = withQueries(fakeDb({
    ...seed,
    'users/u1': { userName: 'Ana', photoUrl: big },
    'moderation/u1': { photoRemoved: true, photoRemovedUrls: [old] },
    'overallPlayers/u1': { name: 'Ana', photoUrl: big },
  }));
  const now = Date.parse('2026-12-22T15:00:00Z');
  assert.equal(await M.enforcePhotoLock({ db, logger }, 'u1', {}, { photoUrl: big }, now), true);
  assert.notEqual(db.docs.get('users/u1').photoUrl, big);
  assert.equal(db.docs.get('moderation/u1').photoStripFullMs, now);
  // Uma hora depois: só o leve (a marca da varredura não muda).
  db.docs.set('users/u1', { userName: 'Ana', photoUrl: big });
  assert.equal(await M.enforcePhotoLock({ db, logger }, 'u1', {}, { photoUrl: big }, now + 3600000), true);
  assert.notEqual(db.docs.get('users/u1').photoUrl, big);
  assert.equal(db.docs.get('moderation/u1').photoStripFullMs, now);
});

test('aviso sem push fica no histórico', async () => {
  const db = fakeDb(seed);
  const r = await M.moderate(deps(db, fakeAuth()), admin, { uid: 'u1', action: 'warn', message: 'Troque seu nome, por favor.', reason: 'nome' });
  assert.equal(r.details.pushed, false);
  assert.equal(db.log[0].details.message, 'Troque seu nome, por favor.');
});

test('emails devolve o e-mail do Auth e ignora uid repetido ou vazio', async () => {
  const db = fakeDb(seed);
  const auth = fakeAuth();
  auth.getUsers = async (ids) => ({
    users: ids.map(({ uid }) => ({ uid, email: uid === 'u2' ? '' : `${uid}@x.com` })),
    notFound: [],
  });
  const r = await M.moderate(deps(db, auth), admin, { action: 'emails', uids: ['u1', 'u2', 'u1', ''] });
  assert.deepEqual(r.emails, { u1: 'u1@x.com' });
  assert.equal(db.log.length, 0);
});

test('editor não lista e-mails', async () => {
  const db = fakeDb(seed);
  await assert.rejects(
    M.moderate(deps(db, fakeAuth()), { uid: 'ed' }, { action: 'emails', uids: ['u1'] }),
    { code: 'permission-denied' },
  );
});

test('info não exige motivo e devolve o Auth', async () => {
  const db = fakeDb(seed);
  const r = await M.moderate(deps(db, fakeAuth()), admin, { uid: 'u1', action: 'info' });
  assert.equal(r.auth.email, 'x@y.z');
  assert.equal(db.log.length, 0);
});

test('excluir conta não é ação de moderação', async () => {
  const db = fakeDb(seed);
  const auth = fakeAuth();
  await assert.rejects(
    M.moderate(deps(db, auth), admin, { uid: 'u1', action: 'delete', reason: 'teste' }),
    { code: 'invalid-argument' },
  );
  assert.equal(auth.calls.length, 0);
});

test('Plus manual: promocional no RevenueCat, espelho no doc e histórico', async () => {
  const db = fakeDb(seed);
  const calls = [];
  const revenueCat = {
    async grantDays(uid, days) { calls.push(['grant', uid, days]); return Date.UTC(2027, 0, 1); },
    async revokePromotional(uid) { calls.push(['revoke', uid]); },
  };
  const d = { ...deps(db, fakeAuth()), revenueCat };
  await assert.rejects(M.moderate(d, admin, { uid: 'u1', action: 'plusOn', reason: '' }), { code: 'invalid-argument' });
  await assert.rejects(M.moderate(d, admin, { uid: 'u1', action: 'plusOn', days: 5, reason: 'teste' }), { code: 'invalid-argument' });

  // Vale para a própria conta (teste no aparelho do admin).
  await M.moderate(d, admin, { uid: 'adm', action: 'plusOn', days: 30, reason: 'teste' });
  assert.deepEqual(calls[0], ['grant', 'adm', 30]);
  assert.equal(db.docs.get('users/adm').plusActive, true);
  // Detalhes (fim, cortesia) em plusState; no público só o selo.
  assert.equal(db.docs.get('plusState/adm').plusExpiresAt, '2027-01-01T00:00:00.000Z');
  assert.equal(db.docs.get('plusState/adm').plusManual, true);
  assert.notEqual(typeof db.docs.get('users/adm').plusExpiresAt, 'string');

  assert.equal(db.docs.get('manualPlusGrants/adm').untilMs, Date.UTC(2027, 0, 1));

  await M.moderate(d, admin, { uid: 'adm', action: 'plusOff', reason: 'fim do teste' });
  assert.deepEqual(calls[1], ['revoke', 'adm']);
  assert.equal(db.docs.get('users/adm').plusActive, false);
  assert.equal(db.docs.has('manualPlusGrants/adm'), false);
  assert.deepEqual(db.log.map((l) => l.action), ['plusOn', 'plusOff']);
});

test('Plus manual desligado: assinatura da loja e mês de indicação continuam', async () => {
  const until = Date.now() + 10 * 86_400_000;
  const db = fakeDb({ ...seed, 'referralRewards/u1': { promoUntilMs: until } });
  const calls = [];
  const revenueCat = {
    async grantDays() { return Date.now() + 30 * 86_400_000; },
    async grantUntil(uid, end) { calls.push(['until', uid, end]); },
    async revokePromotional(uid) { calls.push(['revoke', uid]); },
    async plusInfo() {
      return { active: true, expiresAt: '2027-02-01T00:00:00.000Z', productId: 'plus_annual', willRenew: true };
    },
  };
  const d = { ...deps(db, fakeAuth()), revenueCat };
  await M.moderate(d, admin, { uid: 'u1', action: 'plusOn', days: 30, reason: 'cortesia' });
  await M.moderate(d, admin, { uid: 'u1', action: 'plusOff', reason: 'fim da cortesia' });
  assert.deepEqual(calls, [['revoke', 'u1'], ['until', 'u1', until]]);
  const user = db.docs.get('users/u1');
  assert.equal(user.plusActive, true);
  assert.equal(user.plusPioneer, false);
  assert.notEqual(typeof user.plusProductId, 'string');
  assert.equal(db.docs.get('plusState/u1').plusProductId, 'plus_annual');
  assert.notEqual(db.docs.get('plusState/u1').plusManual, true);
});

test('Plus manual sem chave do RevenueCat ainda grava o espelho e avisa', async () => {
  const db = fakeDb(seed);
  const { details } = await M.moderate(deps(db, fakeAuth()), admin, { uid: 'u1', action: 'plusOn', days: 7, reason: 'teste' });
  assert.equal(details.revenueCat, false);
  assert.equal(db.docs.get('users/u1').plusActive, true);
});

test('Plus manual vencido sai do doc; o que ainda vale fica', async () => {
  const past = new Date(Date.now() - 3600_000).toISOString();
  const future = new Date(Date.now() + 86_400_000).toISOString();
  const db = fakeDb({
    'users/a': { plusActive: true },
    'plusState/a': { plusManual: true, plusExpiresAt: past },
    'users/b': { plusActive: true },
    'plusState/b': { plusManual: true, plusExpiresAt: future },
    // Perfil ainda não migrado: detalhes no público.
    'users/c': { plusActive: true, plusManual: true, plusExpiresAt: past },
  });
  const manual = (prefix) =>
    [...db.docs]
      .filter(([k, v]) => k.startsWith(`${prefix}/`) && k.split('/').length === 2 && v.plusManual === true)
      .map(([k, v]) => ({ id: k.split('/')[1], get: (f) => v[f] }));
  const col = db.collection;
  db.collection = (name) =>
    name === 'plusState' || name === 'users'
      ? { ...col(name), where: () => ({ async get() { return { docs: manual(name) }; } }) }
      : col(name);
  const n = await M.expireManualPlus({ db, logger });
  assert.equal(n, 2);
  assert.equal(db.docs.get('users/a').plusActive, false);
  assert.equal(db.docs.get('users/b').plusActive, true);
  assert.equal(db.docs.get('users/c').plusActive, false);
  assert.deepEqual(db.log.map((l) => l.action), ['plusExpired', 'plusExpired']);
});

/** where(campo, '==', valor) de verdade em plusState e users (perfis). */
function withWhere(db) {
  const col = db.collection;
  db.collection = (name) =>
    name === 'plusState' || name === 'users'
      ? {
          ...col(name),
          where: (field, _op, value) => ({
            async get() {
              const docs = [...db.docs]
                .filter(([k, v]) => k.startsWith(`${name}/`) && k.split('/').length === 2 && v[field] === value)
                .map(([k, v]) => ({ id: k.split('/')[1], get: (f) => v[f] }));
              return { docs };
            },
          }),
        }
      : col(name);
  return db;
}

test('Plus manual desligado com o RevenueCat fora: nada muda e o painel avisa', async () => {
  const db = fakeDb(seed);
  const revenueCat = {
    async grantDays() { return Date.now() + 30 * 86_400_000; },
    async revokePromotional() { throw new Error('timeout'); },
  };
  const d = { ...deps(db, fakeAuth()), revenueCat };
  await M.moderate(d, admin, { uid: 'u1', action: 'plusOn', days: 30, reason: 'cortesia' });
  await assert.rejects(
    M.moderate(d, admin, { uid: 'u1', action: 'plusOff', reason: 'fim' }),
    { code: 'failed-precondition' },
  );
  assert.equal(db.docs.get('users/u1').plusActive, true);
  assert.equal(db.docs.get('plusState/u1').plusManual, true);
  assert.equal(db.docs.has('manualPlusGrants/u1'), true);
  assert.deepEqual(db.log.map((l) => l.action), ['plusOn']);
});

test('espelho do Plus que falha fica marcado e a passada de hora em hora corrige', async () => {
  const db = withWhere(fakeDb(seed));
  let rcUp = true;
  const revenueCat = {
    async grantDays() { return Date.now() + 30 * 86_400_000; },
    async revokePromotional() {},
    async plusInfo() {
      if (!rcUp) throw new Error('timeout');
      // Assinante da loja: o Plus continua depois da cortesia.
      return { active: true, expiresAt: '2027-02-01T00:00:00.000Z', productId: 'plus_annual', willRenew: true };
    },
  };
  const d = { ...deps(db, fakeAuth()), revenueCat };
  await M.moderate(d, admin, { uid: 'u1', action: 'plusOn', days: 30, reason: 'cortesia' });
  rcUp = false;
  const { details } = await M.moderate(d, admin, { uid: 'u1', action: 'plusOff', reason: 'fim' });
  assert.equal(details.mirrored, false);
  assert.equal(db.docs.get('users/u1').plusActive, false);
  assert.equal(db.docs.get('plusState/u1').plusRecheck, true);
  // RevenueCat ainda fora: continua marcado.
  await M.expireManualPlus({ db, logger, revenueCat });
  assert.equal(db.docs.get('plusState/u1').plusRecheck, true);
  rcUp = true;
  await M.expireManualPlus({ db, logger, revenueCat });
  assert.equal(db.docs.get('users/u1').plusActive, true);
  assert.notEqual(db.docs.get('plusState/u1').plusRecheck, true);
});

test('Plus manual vencido com o RevenueCat fora: fica para a próxima passada', async () => {
  const past = new Date(Date.now() - 3600_000).toISOString();
  const db = withWhere(fakeDb({
    'users/a': { plusActive: true },
    'plusState/a': { plusManual: true, plusExpiresAt: past },
  }));
  let rcUp = false;
  const revenueCat = {
    async plusInfo() {
      if (!rcUp) throw new Error('timeout');
      return { active: false };
    },
  };
  assert.equal(await M.expireManualPlus({ db, logger, revenueCat }), 0);
  assert.equal(db.docs.get('plusState/a').plusManual, true);
  assert.equal(db.docs.get('users/a').plusActive, true);
  assert.deepEqual(db.log, []);
  rcUp = true;
  assert.equal(await M.expireManualPlus({ db, logger, revenueCat }), 1);
  assert.equal(db.docs.get('users/a').plusActive, false);
  assert.notEqual(db.docs.get('plusState/a').plusManual, true);
  assert.deepEqual(db.log.map((l) => l.action), ['plusExpired']);
});

test('Plus manual ainda válido não trava a reconferência dele', async () => {
  const future = new Date(Date.now() + 300 * 86_400_000).toISOString();
  const db = withWhere(fakeDb({
    'users/p': { plusActive: false },
    'plusState/p': { plusManual: true, plusExpiresAt: future, plusRecheck: true },
  }));
  const revenueCat = { async plusInfo() { return { active: true, expiresAt: future, productId: 'promo' }; } };
  assert.equal(await M.expireManualPlus({ db, logger, revenueCat }), 0);
  assert.equal(db.docs.get('users/p').plusActive, true);
  assert.notEqual(db.docs.get('plusState/p').plusRecheck, true);
  assert.equal(db.docs.get('plusState/p').plusManual, true);
});

test('Plus para o grupo inteiro: cada membro atual, com o código no motivo', async () => {
  const db = fakeDb({
    ...seed,
    'rooms/ABC123': { name: 'Igreja Piloto' },
    'rooms/ABC123/members/m1': { name: 'Ana' },
    'rooms/ABC123/members/m2': { name: 'Davi' },
  });
  const calls = [];
  const revenueCat = {
    async grantDays(uid, days) { calls.push(['grant', uid, days]); return Date.UTC(2027, 10, 24); },
    async revokePromotional(uid) { calls.push(['revoke', uid]); },
  };
  const d = { ...deps(db, fakeAuth()), revenueCat };
  await assert.rejects(M.moderate(d, admin, { action: 'roomPlusOn', code: 'NOPE99', days: 365, reason: 'igreja' }), { code: 'not-found' });
  await assert.rejects(M.moderate(d, admin, { action: 'roomPlusOn', code: 'ABC123', days: 365, reason: '' }), { code: 'invalid-argument' });
  await assert.rejects(
    M.moderate(deps(db, fakeAuth()), { uid: 'ed' }, { action: 'roomPlusOn', code: 'ABC123', days: 365, reason: 'igreja' }),
    { code: 'permission-denied' },
  );

  const r = await M.moderate(d, admin, { action: 'roomPlusOn', code: 'abc123', days: 365, reason: 'igreja piloto' });
  assert.equal(r.done, 2);
  assert.equal(r.members, 2);
  assert.deepEqual(r.rcFailed, []);
  assert.deepEqual(calls.map((c) => c[1]).sort(), ['m1', 'm2']);
  assert.equal(db.docs.get('users/m1').plusActive, true);
  assert.ok(db.log.every((l) => l.reason.startsWith('[grupo ABC123]')));

  const off = await M.moderate(d, admin, { action: 'roomPlusOff', code: 'ABC123', reason: 'fim do piloto' });
  assert.equal(off.done, 2);
  assert.equal(db.docs.get('users/m2').plusActive, false);
});

test('aviso e troca de nome viram aviso no app da pessoa', async () => {
  const db = fakeDb({ ...seed, 'users/abcd123': { userName: 'Ofensivo' } });
  await M.moderate(deps(db, fakeAuth()), admin, { uid: 'abcd123', action: 'warn', message: 'Troque seu nome, por favor.', reason: 'nome' });
  await M.moderate(deps(db, fakeAuth()), admin, { uid: 'abcd123', action: 'rename', reason: 'nome ofensivo' });
  const notices = db.added.filter((a) => a.path === 'users/abcd123/notices');
  assert.equal(notices.length, 2);
  assert.equal(notices[0].data.kind, 'warning');
  assert.equal(notices[0].data.message, 'Troque seu nome, por favor.');
  assert.equal(notices[1].data.kind, 'rename');
  assert.equal(notices[1].data.name, 'Peregrino ABCD');
});

test('nome travado: app que regrava o nome antigo leva o neutro de volta', async () => {
  const db = fakeDb({
    'moderation/abcd123': { nameLocked: 'Peregrino ABCD' },
    'users/abcd123': { userName: 'Ofensivo' },
  });
  const deps2 = { db, logger };
  const again = await M.enforceNameLock(deps2, 'abcd123', { userName: 'Peregrino ABCD' }, { userName: 'Ofensivo' });
  assert.equal(again, true);
  assert.equal(db.docs.get('users/abcd123').userName, 'Peregrino ABCD');
  assert.equal(await M.enforceNameLock(deps2, 'abcd123', { userName: 'x' }, { userName: 'Peregrino ABCD' }), false);
  assert.equal(await M.enforceNameLock(deps2, 'abcd123', { userName: 'Ofensivo' }, { userName: 'Ofensivo' }), false);
  assert.equal(await M.enforceNameLock(deps2, 'zzz', { userName: 'a' }, { userName: 'b' }), false);
});

test('mensagem da equipe: só admin, pula equipe, suspensos, recentes e sem token', async () => {
  const recent = { toMillis: () => Date.now() - 2 * 24 * 3600 * 1000 };
  const old = { toMillis: () => Date.now() - 10 * 24 * 3600 * 1000 };
  const db = fakeDb({
    ...seed,
    'moderation/u2': { state: 'banned' },
    'moderation/u3': { lastTeamMessageAt: recent },
    'moderation/u4': { lastTeamMessageAt: old },
  });
  const sent = [];
  const d = {
    ...deps(db, fakeAuth()),
    messaging: { async send(m) { sent.push(m); } },
    fcmTokenOf: async (_db, uid) => (uid === 'u5' ? null : `tok-${uid}`),
  };
  const input = { action: 'message', uids: ['u1', 'u2', 'u3', 'u4', 'u5', 'ed', 'u1'], title: 'Sua cena', body: 'A próxima cena te espera.', segment: 'Parou na 1ª cena' };

  await assert.rejects(M.moderate(d, { uid: 'ed' }, input), { code: 'permission-denied' });

  const dry = await M.moderate(d, admin, { ...input, dryRun: true });
  assert.equal(dry.total, 6);
  assert.equal(dry.ready, 2);
  assert.deepEqual([dry.team, dry.moderated, dry.recent, dry.noToken], [1, 1, 1, 1]);
  assert.equal(sent.length, 0);

  const res = await M.moderate(d, admin, input);
  assert.equal(res.sent, 2);
  assert.deepEqual(sent.map((m) => m.token).sort(), ['tok-u1', 'tok-u4']);
  assert.equal(sent[0].data.type, 'team_message');
  assert.ok(db.docs.get('moderation/u1').lastTeamMessageAt);
  const logged = db.added.find((a) => a.path === 'team_messages');
  assert.deepEqual(logged.data.uids.sort(), ['u1', 'u4']);
  assert.equal(db.added.some((a) => a.path.endsWith('/notices')), false);
});

test('mensagem da equipe: título e texto obrigatórios no envio', async () => {
  const db = fakeDb(seed);
  await assert.rejects(
    M.moderate(deps(db, fakeAuth()), admin, { action: 'message', uids: ['u1'], title: '', body: 'oi oi oi' }),
    { code: 'invalid-argument' },
  );
  await assert.rejects(
    M.moderate(deps(db, fakeAuth()), admin, { action: 'message', uids: [], title: 'Olá', body: 'oi oi oi', dryRun: true }),
    { code: 'invalid-argument' },
  );
});

test('mensagem da equipe: token morto sai do perfil, token trocado fica', async () => {
  const db = fakeDb({
    ...seed,
    'users/u1/private/data': { fcmToken: 'dead-1' },
    'users/u2/private/data': { fcmToken: 'new-2' },
  });
  const d = {
    ...deps(db, fakeAuth()),
    messaging: {
      async send() {
        const e = new Error('NotRegistered');
        e.code = 'messaging/registration-token-not-registered';
        throw e;
      },
    },
    // u2 já trocou de token entre a leitura e a resposta do Google.
    fcmTokenOf: async (_db, uid) => (uid === 'u1' ? 'dead-1' : 'old-2'),
  };
  const res = await M.moderate(d, admin, { action: 'message', uids: ['u1', 'u2'], title: 'Olá', body: 'Sua cena te espera.' });
  assert.equal(res.failed, 2);
  assert.equal(res.deadTokens, 1);
  // O fake não aplica FieldValue.delete(): basta não ser mais o token morto.
  assert.notEqual(db.docs.get('users/u1/private/data').fcmToken, 'dead-1');
  assert.equal(db.docs.get('users/u2/private/data').fcmToken, 'new-2');
  assert.equal(db.docs.get('moderation/u1'), undefined);
});

test('mensagens da equipe de uma conta: entregues e falhas, mais novas primeiro', async () => {
  const db = fakeDb(seed);
  const msg = (id, at, extra) => ({ id, data: () => ({ title: `T${id}`, body: 'b', at: { toMillis: () => at }, ...extra }) });
  db.collection = ((orig) => (path) => {
    if (path !== 'team_messages') return orig(path);
    return {
      where: (field, _op, uid) => ({
        limit: () => ({
          async get() {
            const all = [msg('a', 1, { uids: ['u1'] }), msg('b', 3, { failedUids: ['u1'] }), msg('c', 2, { uids: ['u2'] })];
            return { docs: all.filter((d) => (d.data()[field] || []).includes(uid)) };
          },
        }),
      }),
    };
  })(db.collection);
  const res = await M.moderate(deps(db, fakeAuth()), admin, { action: 'teamMessages', uid: 'u1' });
  assert.deepEqual(res.messages.map((m) => [m.id, m.status]), [['b', 'failed'], ['a', 'sent']]);
  await assert.rejects(M.moderate(deps(db, fakeAuth()), { uid: 'ed' }, { action: 'teamMessages', uid: 'u1' }), { code: 'permission-denied' });
});

// ---- Banimento nunca vira suspensão nem volta sozinho ----

const { Timestamp } = require('firebase-admin/firestore');

/** fakeDb com where('until', '<=') de verdade em moderation e transação. */
function liftDb(seed) {
  const db = fakeDb(seed);
  const base = db.collection;
  db.collection = (name) =>
    name === 'moderation'
      ? {
          ...base(name),
          where: (_f, _op, value) => ({
            async get() {
              const docs = [...db.docs]
                .filter(([k, v]) => k.startsWith('moderation/') && v.until && v.until.toMillis() <= value.toMillis())
                .map(([k, v]) => ({ id: k.split('/').pop(), ref: db.doc(k), data: () => v, get: (f) => v[f] }));
              return { docs, size: docs.length, empty: !docs.length };
            },
          }),
        }
      : base(name);
  db.runTransaction = async (fn) => {
    const writes = [];
    const out = await fn({ get: (ref) => ref.get(), set: (ref, data, opts) => writes.push([ref, data, opts]) });
    for (const [ref, data, opts] of writes) await ref.set(data, opts);
    return out;
  };
  return db;
}

test('suspender quem está banido é recusado (o banimento fica)', async () => {
  const db = fakeDb({ ...seed, 'moderation/u1': { state: 'banned', until: null } });
  const auth = fakeAuth();
  await assert.rejects(
    M.moderate(deps(db, auth), admin, { uid: 'u1', action: 'suspend', days: 7, reason: 'mais uma' }),
    { code: 'failed-precondition' },
  );
  assert.equal(db.docs.get('moderation/u1').state, 'banned');
  assert.equal(db.docs.get('moderation/u1').until, null);
  assert.equal(auth.calls.length, 0);
});

test('liftExpired reativa suspensão vencida e nunca banimento', async () => {
  const past = Timestamp.fromMillis(Date.now() - 1000);
  const future = Timestamp.fromMillis(Date.now() + 86_400_000);
  const db = liftDb({
    'moderation/s1': { state: 'suspended', until: past },
    'moderation/s2': { state: 'suspended', until: future },
    // Banido com `until` velho (dado antigo): não volta.
    'moderation/b1': { state: 'banned', until: past },
  });
  const auth = fakeAuth();
  assert.equal(await M.liftExpired({ db, auth, logger }), 1);
  assert.equal(db.docs.get('moderation/s1').state, 'active');
  assert.equal(db.docs.get('moderation/s2').state, 'suspended');
  assert.equal(db.docs.get('moderation/b1').state, 'banned');
  assert.deepEqual(auth.calls, [['updateUser', 's1', { disabled: false }]]);
});

test('liftExpired: banida entre a consulta e a troca continua banida e desligada', async () => {
  const past = Timestamp.fromMillis(Date.now() - 1000);
  const db = liftDb({ 'moderation/u1': { state: 'suspended', until: past } });
  const auth = fakeAuth();
  // O banimento chega enquanto o login é religado.
  auth.updateUser = async (uid, patch) => {
    auth.calls.push(['updateUser', uid, patch]);
    if (patch.disabled === false) db.docs.set('moderation/u1', { state: 'banned', until: null });
  };
  assert.equal(await M.liftExpired({ db, auth, logger }), 0);
  assert.equal(db.docs.get('moderation/u1').state, 'banned');
  assert.deepEqual(auth.calls.at(-1), ['updateUser', 'u1', { disabled: true }]);
});

test('removedPhotoPatch: only changed fields with a removed photo of that uid', async () => {
  const M = require('./moderation');
  const docs = {
    'moderation/a': { photoRemovedUrls: ['https://lh3.googleusercontent.com/x=s96-c'] },
  };
  const db = { doc: (p) => ({ get: async () => ({ exists: p in docs, get: (f) => docs[p]?.[f] }) }) };
  const after = {
    challengerPhotoUrl: 'https://lh3.googleusercontent.com/x=s400-c',
    opponentPhotoUrl: 'https://lh3.googleusercontent.com/y',
  };
  const pairs = [['a', 'challengerPhotoUrl'], ['b', 'opponentPhotoUrl']];
  assert.deepEqual(await M.removedPhotoPatch(db, null, after, pairs), { challengerPhotoUrl: null });
  // Sem mudança no campo: nada a ler nem tirar.
  assert.deepEqual(await M.removedPhotoPatch(db, after, after, pairs), {});
});
