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

/** Mês de Brasília de agora (linha da Caravana que o servidor lê). */
const MONTH = new Date(Date.now() - 3 * 3600 * 1000).toISOString().slice(0, 7);
const PREV = (() => {
  const [y, m] = MONTH.split('-').map(Number);
  return m === 1 ? `${y - 1}-12` : `${y}-${String(m - 1).padStart(2, '0')}`;
})();
const row = (uid, days, month = MONTH) => ({ [`caravanScenes/${month}/walkers/${uid}`]: { sceneDays: days } });

test('heirOrder: latest server walk first, then earliest join, then createTime, then id', () => {
  const m = (id, data, createTime) => ({ id, data: () => data, createTime });
  const walks = new Map([
    ['a', '2026-12-01'],
    ['b', '2026-12-10'],
    ['c', '2026-12-10'],
    ['owner', '2026-12-20'],
  ]);
  const docs = [
    m('a', { joinedAt: ts(1) }),
    m('b', { joinedAt: ts(5) }),
    m('c', { joinedAt: ts(2) }),
    m('owner', {}),
  ];
  assert.equal(H.pickHeir(docs, 'owner', { walks }).id, 'c');
  // Sem joinedAt: hora em que o doc nasceu.
  assert.equal(H.pickHeir([m('x', {}, ts(9)), m('y', {}, ts(3))], 'o').id, 'y');
  assert.equal(H.pickHeir([m('x', {}), m('w', {})], 'o').id, 'w');
  assert.equal(H.pickHeir([m('owner', {})], 'owner'), null);
  // `lastWalkDate` que o membro escreve não fura a fila (nem amanhã, nem 9999).
  assert.equal(
    H.pickHeir(
      [m('f', { lastWalkDate: '9999-12-31' }, ts(5)), m('g', { lastWalkDate: '2026-12-22' }, ts(4)), m('h', {}, ts(3))],
      'o',
    ).id,
    'h',
  );
  // Doc mais antigo no servidor vence um joinedAt escrito para trás.
  assert.equal(H.pickHeir([m('p', { joinedAt: ts(1) }, ts(9)), m('q', { joinedAt: ts(8) }, ts(3))], 'o').id, 'q');
});

test('pickHeir: banned never inherits; suspended only when no one else is left', () => {
  const m = (id, createTime) => ({ id, data: () => ({}), createTime });
  const docs = [m('ban', ts(1)), m('sus', ts(2)), m('ok', ts(9))];
  const states = new Map([
    ['ban', 'banned'],
    ['sus', 'suspended'],
  ]);
  assert.equal(H.pickHeir(docs, 'o', { states }).id, 'ok');
  assert.equal(H.pickHeir([docs[0], docs[1]], 'o', { states }).id, 'sus');
  assert.equal(H.pickHeir([docs[0]], 'o', { states }), null);
});

test('heirContext: last day from the server month row, previous month as fallback, capped at tomorrow', async () => {
  const now = Date.parse('2026-12-21T12:00:00Z');
  const db = fakeDb({
    'caravanScenes/2026-12/walkers/a': { sceneDays: ['2026-12-02', '2026-12-20'] },
    'caravanScenes/2026-12/walkers/far': { sceneDays: ['2026-12-03', '2026-12-30'] },
    'caravanScenes/2026-11/walkers/b': { sceneDays: ['2026-11-28'] },
    'moderation/b': { state: 'suspended' },
  });
  const { states, walks } = await H.heirContext(db, ['a', 'b', 'c', 'far'], now);
  assert.equal(walks.get('a'), '2026-12-20');
  assert.equal(walks.get('b'), '2026-11-28');
  assert.equal(walks.has('c'), false);
  assert.equal(walks.get('far'), '2026-12-03');
  assert.equal(states.get('b'), 'suspended');
});

test('handOffRoom: heir becomes owner; empty room closes; not owner does nothing', async () => {
  const db = fakeDb({
    'rooms/R1': { ownerId: 'o', ownerName: 'Ola' },
    // Ana escreveu "amanhã" no próprio doc; o servidor viu Bia caminhar depois.
    'rooms/R1/members/a': { name: 'Ana', lastWalkDate: '2099-01-01' },
    'rooms/R1/members/b': { name: 'Bia', lastWalkDate: '2026-12-09' },
    ...row('a', [`${MONTH}-01`]),
    ...row('b', [`${MONTH}-02`]),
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
    ...row('b', [`${PREV}-09`], PREV),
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

test('handOffRoom skips a banned or suspended member', async () => {
  const db = fakeDb({
    'rooms/R1': { ownerId: 'o', ownerName: 'Ola' },
    'rooms/R1/members/a': { name: 'Ana', __createTime: ts(1) },
    'rooms/R1/members/b': { name: 'Bia', __createTime: ts(2) },
    'rooms/R1/members/c': { name: 'Cid', __createTime: ts(3) },
    ...row('a', [`${MONTH}-05`]),
    'moderation/a': { state: 'banned' },
    'moderation/b': { state: 'suspended' },
  });
  assert.equal(await H.handOffRoom(db, db.doc('rooms/R1'), 'o'), 'handed');
  assert.equal(db.docs.get('rooms/R1').ownerId, 'c');
});
