'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const A = require('./account');

/** Firestore de mentira: caminhos, listDocuments, where '=='/'array-contains'. */
function fakeDb(seed = {}) {
  const docs = new Map(Object.entries(seed));
  const ref = (path) => ({
    path,
    id: path.split('/').pop(),
    async get() {
      const d = docs.get(path);
      return { exists: d !== undefined, ref: this, id: this.id, data: () => d, get: (k) => d?.[k] };
    },
    async delete() { docs.delete(path); },
    async update(data) { docs.set(path, { ...(docs.get(path) || {}), ...data }); },
    collection: (name) => col(`${path}/${name}`),
    get parent() {
      const parts = path.split('/');
      return { path: parts.slice(0, -1).join('/'), parent: ref(parts.slice(0, -2).join('/')) };
    },
  });
  const children = (path) => {
    const ids = new Set();
    for (const k of docs.keys()) {
      if (!k.startsWith(`${path}/`)) continue;
      ids.add(k.slice(path.length + 1).split('/')[0]);
    }
    return [...ids];
  };
  const col = (path) => ({
    doc: (id) => ref(`${path}/${id}`),
    async listDocuments() { return children(path).map((id) => ref(`${path}/${id}`)); },
    where: (field, op, value) => ({
      async get() {
        const ds = children(path)
          .map((id) => `${path}/${id}`)
          .filter((p) => docs.has(p))
          .filter((p) => {
            const v = docs.get(p)[field];
            return op === '==' ? v === value : Array.isArray(v) && v.includes(value);
          })
          .map((p) => ({ id: p.split('/').pop(), ref: ref(p), data: () => docs.get(p), get: (k) => docs.get(p)[k] }));
        return { docs: ds, empty: !ds.length };
      },
    }),
  });
  return {
    docs,
    doc: ref,
    collection: col,
    batch: () => {
      const ops = [];
      return { delete: (r) => ops.push(r), commit: async () => ops.forEach((r) => docs.delete(r.path)) };
    },
  };
}

test('fornalhaRefs: result and answers of every day', async () => {
  const db = fakeDb({
    'fornalha/2026-12-01': { players: 1 },
    'fornalha/2026-12-01/players/u1': { name: 'Ana' },
    'fornalha/2026-12-02': { players: 0 },
  });
  const paths = (await A.fornalhaRefs(db, 'u1')).map((r) => r.path).sort();
  assert.deepEqual(paths, [
    'fornalha/2026-12-01/attempts/u1',
    'fornalha/2026-12-01/players/u1',
    'fornalha/2026-12-02/attempts/u1',
    'fornalha/2026-12-02/players/u1',
  ]);
});

test('liveBoardRefs: this month and the previous, pairs included', async () => {
  const db = fakeDb({ 'caravanScenes/2026-12/pairs/a|u1': { members: ['a', 'u1'] } });
  const paths = (await A.liveBoardRefs(db, 'u1', Date.parse('2027-01-01T12:00:00Z'))).map((r) => r.path);
  assert.ok(paths.includes('caravanScenes/2027-01/walkers/u1'));
  assert.ok(paths.includes('caravanScenes/2026-12/readers/u1'));
  assert.ok(paths.includes('caravanScenes/2026-12/pairs/a|u1'));
});

test('closePendingInvites: pending Desafio declined, pending invites gone, the rest stays', async () => {
  const db = fakeDb({
    'corners/c1': { status: 'pending', participantIds: ['u1', 'b'] },
    'corners/c2': { status: 'settled', participantIds: ['u1', 'b'] },
    'roomInvites/r1': { status: 'pending', participantIds: ['u1', 'b'] },
    'roomInvites/r2': { status: 'accepted', participantIds: ['u1', 'b'] },
    'companionInvites/k1': { status: 'pending', participantIds: ['c', 'u1'] },
  });
  assert.equal(await A.closePendingInvites(db, 'u1'), 3);
  assert.equal(db.docs.get('corners/c1').status, 'declined');
  assert.equal(db.docs.get('corners/c2').status, 'settled');
  assert.equal(db.docs.has('roomInvites/r1'), false);
  assert.equal(db.docs.has('roomInvites/r2'), true);
  assert.equal(db.docs.has('companionInvites/k1'), false);
});

test('forgetReferral: the inviter loses the row and the last-reward name of this person only', async () => {
  const db = fakeDb({
    'referralRewards/inv': { banked: 1, lastReward: { name: 'Ana', uid: 'u1', at: 1 } },
    'referralRewards/inv/people/u1': { name: 'Ana' },
    'referralRewards/old': { banked: 1, lastReward: { name: 'Bia', at: 1 } },
    'referralRewards/old/people/u2': { name: 'Bia' },
    'referralRewards/other': { banked: 1, lastReward: { name: 'Caio', uid: 'u9', at: 1 } },
    'referralRewards/other/people/u3': { name: 'Duda' },
  });
  await A.forgetReferral(db.doc('referralRewards/inv/people/u1'), 'u1');
  assert.equal(db.docs.has('referralRewards/inv/people/u1'), false);
  assert.notEqual(db.docs.get('referralRewards/inv').lastReward?.name, 'Ana');
  // Prêmio antigo (sem uid): vale o nome igual.
  await A.forgetReferral(db.doc('referralRewards/old/people/u2'), 'u2');
  assert.notEqual(db.docs.get('referralRewards/old').lastReward?.name, 'Bia');
  // Último prêmio de outra pessoa: fica.
  await A.forgetReferral(db.doc('referralRewards/other/people/u3'), 'u3');
  assert.equal(db.docs.get('referralRewards/other').lastReward.name, 'Caio');
  await A.forgetReferral(null, 'x');
});

test('scrubMonthCloses takes the person out of podium, titles and pairs ({members})', async () => {
  const db = fakeDb({
    'caravanMonths/2026-12': {
      winnerIds: ['u1', 'u2', 'u3'],
      podium: { all: [{ uid: 'u1', name: 'Ana', photo: 'p.jpg', steps: 10, place: 1 }, { uid: 'u3', name: 'Caio', steps: 5, place: 2 }] },
      titles: {
        constante: { value: 3, winners: [{ uid: 'u1', name: 'Ana' }] },
        companheiro: { value: 2, pairs: [{ members: [{ uid: 'u1', name: 'Ana', photo: 'p.jpg' }, { uid: 'u2', name: 'Bia' }] }] },
      },
    },
  });
  await A.scrubMonthCloses(db, 'u1');
  const d = db.docs.get('caravanMonths/2026-12');
  assert.deepEqual(d.winnerIds, ['u2', 'u3']);
  assert.deepEqual(d.podium.all[0], { uid: null, name: null, steps: 10, place: 1 });
  assert.equal(d.podium.all[1].name, 'Caio');
  assert.deepEqual(d.titles.constante.winners, [{ uid: null, name: null }]);
  assert.deepEqual(d.titles.companheiro.pairs, [{ members: [{ uid: null, name: null }, { uid: 'u2', name: 'Bia' }] }]);
  assert.equal(JSON.stringify(d).includes('Ana'), false);
});

test('forgetSeasonWalks: proof, reward, roster and day scenes gone; out of groups and partner pairs', async () => {
  const C = 'seasonWalks/advento-2026';
  const db = fakeDb({
    [`${C}/proof/u1`]: { days: { 1: 1 }, completedAtMs: 1 },
    [`${C}/rewards/u1`]: { tier: 'pair', grantedMonths: 2 },
    [`${C}/roster/u1`]: { pairs: ['p'], groups: ['G'] },
    [`${C}/roster/p`]: { pairs: ['u1'], groups: [] },
    [`${C}/roster/q`]: { pairs: ['z'], groups: ['G'] },
    [`${C}/scenes/u1_1`]: { uid: 'u1', day: 1, state: 'done' },
    [`${C}/scenes/u1_26`]: { uid: 'u1', day: 26, state: 'start' },
    [`${C}/scenes/q_1`]: { uid: 'q', day: 1, state: 'done' },
    [`${C}/groups/G`]: { members: ['u1', 'q', 'r'], size: 3 },
    [`${C}/groups/H`]: { members: ['q', 'r', 's'], size: 3 },
    [`${C}/proof/q`]: { completedAtMs: 1 },
  });
  assert.equal(await A.forgetSeasonWalks(db, 'u1'), 1);
  for (const p of ['proof/u1', 'rewards/u1', 'roster/u1', 'scenes/u1_1', 'scenes/u1_26']) {
    assert.equal(db.docs.has(`${C}/${p}`), false, p);
  }
  assert.deepEqual(db.docs.get(`${C}/groups/G`), { members: ['q', 'r'], size: 2 });
  assert.deepEqual(db.docs.get(`${C}/groups/H`).members, ['q', 'r', 's']);
  assert.deepEqual(db.docs.get(`${C}/roster/p`).pairs, []);
  assert.deepEqual(db.docs.get(`${C}/roster/q`).pairs, ['z']);
  assert.equal(db.docs.has(`${C}/scenes/q_1`), true);
  assert.equal(db.docs.has(`${C}/proof/q`), true);
});

test('settleCornersOfDeleted: a verified Desafio stays for the opponent, the rest goes', async () => {
  const NOW = Date.parse('2026-12-20T15:00:00Z');
  const base = { weekStart: '2026-12-14', participantIds: ['u1', 'b'], challengerId: 'u1', opponentId: 'b' };
  const db = fakeDb({
    'users/u1/server/sceneSteps': { scenes: { 'a@semente': { d: '2026-12-15', s: 50, at: 1 } } },
    'corners/c1': { ...base, status: 'settled', challengerName: 'Ana', challengerPhotoUrl: 'x', challengerDoneAt: '2026-12-15T10:00:00', opponentDoneAt: '2026-12-16T10:00:00' },
    'corners/c2': { ...base, status: 'settled', challengerDoneAt: '2026-12-17T10:00:00' }, // dia sem cena no registro
    'corners/c3': { ...base, status: 'pending' },
  });
  const out = await A.settleCornersOfDeleted(db, 'u1', NOW);
  assert.deepEqual(out, { kept: 1, deleted: 2 });
  const c1 = db.docs.get('corners/c1');
  assert.equal(c1.challengerServerDay, '2026-12-15');
  assert.equal(c1.challengerName, 'Peregrino');
  assert.equal(c1.challengerPhotoUrl, null);
  assert.equal(db.docs.has('corners/c2'), false);
  // O fechamento conta o Desafio do adversário com o dia guardado.
  const M = require('./month_close');
  const played = { scene: new Set(['2026-12-16']), fornalha: new Set() };
  const done = M.challengesDone([c1], '2026-12', (id) => (id === 'b' ? played : null));
  assert.equal(done.b, 1);
});
