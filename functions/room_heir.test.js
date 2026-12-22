'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const H = require('./room_heir');
const A = require('./account');

const ts = (ms) => ({ toMillis: () => ms });

/** Firestore em memória: docs, coleções, where '==', transação, recursiveDelete. */
function fakeDb(seed = {}) {
  const docs = new Map(Object.entries(seed));
  const childrenOf = (path) =>
    [...docs.keys()].filter((p) => p.startsWith(`${path}/`) && !p.slice(path.length + 1).includes('/'));
  const snap = (path) => {
    const d = docs.get(path);
    return {
      exists: d !== undefined,
      id: path.split('/').pop(),
      ref: doc(path),
      data: () => d,
      get: (k) => d?.[k],
      createTime: d?.__createTime,
    };
  };
  function doc(path) {
    return {
      path,
      id: path.split('/').pop(),
      get: async () => snap(path),
      set: async (data, opts) =>
        docs.set(path, opts?.merge ? { ...(docs.get(path) || {}), ...data } : data),
      update: async (data) => {
        if (!docs.has(path)) throw new Error(`missing ${path}`);
        docs.set(path, { ...docs.get(path), ...data });
      },
      delete: async () => docs.delete(path),
      collection: (name) => collection(`${path}/${name}`),
    };
  }
  function query(path, filter) {
    return {
      get: async () => {
        const ds = childrenOf(path).filter((p) => !filter || filter(docs.get(p))).map(snap);
        return { docs: ds, empty: ds.length === 0, size: ds.length };
      },
    };
  }
  function collection(path) {
    return {
      ...query(path),
      __query: true,
      doc: (id) => doc(`${path}/${id}`),
      where: (field, op, value) => query(path, (d) => d?.[field] === value),
      listDocuments: async () => {
        const ids = new Set(
          [...docs.keys()]
            .filter((p) => p.startsWith(`${path}/`))
            .map((p) => p.slice(path.length + 1).split('/')[0]),
        );
        return [...ids].map((id) => doc(`${path}/${id}`));
      },
    };
  }
  return {
    docs,
    doc,
    collection,
    batch: () => {
      const ops = [];
      return {
        delete: (ref) => ops.push(() => docs.delete(ref.path)),
        commit: async () => ops.forEach((f) => f()),
      };
    },
    recursiveDelete: async (ref) => {
      for (const p of [...docs.keys()]) if (p === ref.path || p.startsWith(`${ref.path}/`)) docs.delete(p);
    },
    runTransaction: async (fn) => {
      const writes = [];
      const tx = {
        get: (ref) => ref.get(),
        update: (ref, data) => writes.push(() => ref.update(data)),
      };
      const out = await fn(tx);
      for (const w of writes) await w();
      return out;
    },
  };
}

test('heirOrder: latest walk first, then earliest join, then createTime, then id', () => {
  const m = (id, data, createTime) => ({ id, data: () => data, createTime });
  const docs = [
    m('a', { lastWalkDate: '2026-12-01', joinedAt: ts(1) }),
    m('b', { lastWalkDate: '2026-12-10', joinedAt: ts(5) }),
    m('c', { lastWalk: '2026-12-10', joinedAt: ts(2) }),
    m('owner', { lastWalkDate: '2026-12-20' }),
  ];
  assert.equal(H.pickHeir(docs, 'owner').id, 'c');
  // Sem joinedAt: hora em que o doc nasceu.
  assert.equal(
    H.pickHeir([m('x', { lastWalkDate: '2026-12-10' }, ts(9)), m('y', { lastWalkDate: '2026-12-10' }, ts(3))], 'o').id,
    'y',
  );
  assert.equal(H.pickHeir([m('x', {}), m('w', {})], 'o').id, 'w');
  assert.equal(H.pickHeir([m('owner', {})], 'owner'), null);
  // Data do futuro ou fora do formato não fura a fila.
  assert.equal(
    H.pickHeir([m('f', { lastWalkDate: '9999-12-31' }), m('g', { lastWalkDate: '2026-12-01' }), m('h', { lastWalkDate: 'zzz' })], 'o').id,
    'g',
  );
  // Doc mais antigo no servidor vence um joinedAt escrito para trás.
  assert.equal(
    H.pickHeir([m('p', { joinedAt: ts(1) }, ts(9)), m('q', { joinedAt: ts(8) }, ts(3))], 'o').id,
    'q',
  );
});

test('handOffRoom: heir becomes owner; empty room closes; not owner does nothing', async () => {
  const db = fakeDb({
    'rooms/R1': { ownerId: 'o', ownerName: 'Ola' },
    'rooms/R1/members/a': { name: 'Ana', lastWalkDate: '2026-12-01' },
    'rooms/R1/members/b': { name: 'Bia', lastWalkDate: '2026-12-09' },
    'rooms/R2': { ownerId: 'o', ownerName: 'Ola' },
    'rooms/R3': { ownerId: 'z' },
    'rooms/R4': { ownerId: 'o', closedAt: ts(1) },
  });
  assert.equal(await H.handOffRoom(db, db.doc('rooms/R1'), 'o'), 'handed');
  assert.equal(db.docs.get('rooms/R1').ownerId, 'b');
  assert.equal(db.docs.get('rooms/R1').ownerName, 'Bia');
  // Já passou (app novo): o gatilho não mexe.
  assert.equal(await H.handOffRoom(db, db.doc('rooms/R1'), 'o'), 'noop');
  assert.equal(await H.handOffRoom(db, db.doc('rooms/R2'), 'o'), 'closed');
  assert.equal(db.docs.get('rooms/R2').closedBy, 'o');
  assert.ok('closedAt' in db.docs.get('rooms/R2'));
  // Encerrado e vazio na exclusão de conta: some (leaveRooms apaga).
  assert.equal(await H.handOffRoom(db, db.doc('rooms/R2'), 'o', { closeEmpty: false }), 'empty');
  assert.equal(await H.handOffRoom(db, db.doc('rooms/R3'), 'o'), 'noop');
  assert.equal(await H.handOffRoom(db, db.doc('rooms/R4'), 'o'), 'noop');
  assert.equal(await H.handOffRoom(db, db.doc('rooms/NOPE'), 'o'), 'noop');
});

test('handOffRoom: a closed room still gets a new leader (stays closed)', async () => {
  const db = fakeDb({
    'rooms/C1': { ownerId: 'o', ownerName: 'Ola', closedAt: ts(1), closedBy: 'o', closedByName: 'Ola' },
    'rooms/C1/members/a': { name: 'Ana', lastWalkDate: '2026-12-01' },
  });
  assert.equal(await H.handOffRoom(db, db.doc('rooms/C1'), 'o'), 'handed');
  assert.equal(db.docs.get('rooms/C1').ownerId, 'a');
  assert.ok('closedAt' in db.docs.get('rooms/C1'));
  // Quem encerrou saiu: o nome não fica.
  assert.notEqual(db.docs.get('rooms/C1').closedByName, 'Ola');
  assert.notEqual(db.docs.get('rooms/C1').closedBy, 'o');
});

test('leaveRooms (account deletion): hands off by heir order, deletes empty room', async () => {
  const db = fakeDb({
    'rooms/R1': { ownerId: 'o', ownerName: 'Ola' },
    'rooms/R1/members/o': { name: 'Ola' },
    'rooms/R1/members/a': { name: 'Ana', lastWalkDate: '2026-12-01' },
    'rooms/R1/members/b': { name: 'Bia', lastWalkDate: '2026-12-09' },
    'rooms/R1/removed/o': { by: 'x' },
    'rooms/R2': { ownerId: 'o' },
    'rooms/R2/members/o': { name: 'Ola' },
  });
  await A.leaveRooms(db, 'o');
  assert.equal(db.docs.get('rooms/R1').ownerId, 'b');
  assert.equal(db.docs.has('rooms/R1/members/o'), false);
  assert.equal(db.docs.has('rooms/R1/removed/o'), false);
  assert.equal(db.docs.has('rooms/R2'), false);
});

test('leaveRooms (ban): closes empty room and keeps the removed mark', async () => {
  const db = fakeDb({
    'rooms/R1': { ownerId: 'o', ownerName: 'Ola' },
    'rooms/R1/members/o': { name: 'Ola' },
    'rooms/R3': { ownerId: 'z' },
    'rooms/R3/members/z': { name: 'Zé' },
    'rooms/R3/removed/o': { by: 'z' },
  });
  await A.leaveRooms(db, 'o', { closeEmpty: true, keepRemoved: true });
  assert.ok('closedAt' in db.docs.get('rooms/R1'));
  assert.equal(db.docs.get('rooms/R1').ownerId, 'o');
  assert.equal(db.docs.has('rooms/R1/members/o'), false);
  assert.equal(db.docs.has('rooms/R3/removed/o'), true);
});

test('leaveCompanions: ends the pair for both, never reopens the seat', async () => {
  const db = fakeDb({
    'companies/H1': { hostId: 'u', hostName: 'Uma', guestId: 'p', guestName: 'Pia', guestJoinedAt: ts(1), sharedDays: 9 },
    'companies/G1': { hostId: 'q', hostName: 'Quim', guestId: 'u', guestName: 'Uma', sharedDays: 3 },
    'companies/OPEN': { hostId: 'u', guestId: null },
    'companies/OLD': { hostId: 'u', hostName: 'Uma', guestId: 'r', endedAt: ts(5), endedBy: 'r' },
  });
  const ended = await A.leaveCompanions(db, 'u', { scrubName: true });
  assert.deepEqual(ended.sort(), ['G1', 'H1']);
  const h1 = db.docs.get('companies/H1');
  assert.equal(h1.hostId, 'u');
  assert.equal(h1.guestId, 'p');
  assert.equal(h1.endedBy, 'u');
  assert.ok(h1.endedAt);
  assert.equal(h1.sharedDays, 9);
  assert.equal(h1.hostName, null);
  assert.equal(h1.guestName, 'Pia');
  const g1 = db.docs.get('companies/G1');
  assert.equal(g1.guestId, 'u');
  assert.equal(g1.endedBy, 'u');
  assert.equal(g1.guestName, null);
  assert.equal(db.docs.has('companies/OPEN'), false);
  // Já encerrada: só o nome sai; o fim fica como estava.
  assert.equal(db.docs.get('companies/OLD').endedBy, 'r');
  assert.equal(db.docs.get('companies/OLD').hostName, null);
});

test('leaveCompanions without scrubName (ban) keeps names', async () => {
  const db = fakeDb({ 'companies/H1': { hostId: 'u', hostName: 'Uma', guestId: 'p' } });
  await A.leaveCompanions(db, 'u');
  assert.equal(db.docs.get('companies/H1').hostName, 'Uma');
  assert.equal(db.docs.get('companies/H1').endedBy, 'u');
});

test('leaveRooms (account deletion): answers in a group already left are deleted too', async () => {
  const db = fakeDb({
    'rooms/R1': { ownerId: 'z' },
    'rooms/R1/members/z': { name: 'Zé' },
    // A pessoa saiu do grupo (membro apagado), mas a resposta ficou.
    'rooms/R1/answers/p_1/by/o': { uid: 'o', name: 'Ola', text: 'oi' },
    'rooms/R1/answers/p_1/by/z': { uid: 'z', name: 'Zé', text: 'oi' },
  });
  await A.leaveRooms(db, 'o');
  assert.equal(db.docs.has('rooms/R1/answers/p_1/by/o'), false);
  assert.equal(db.docs.has('rooms/R1/answers/p_1/by/z'), true);
});
