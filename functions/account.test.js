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
  return { docs, doc: ref, collection: col };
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
