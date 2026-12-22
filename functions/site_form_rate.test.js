'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { pruneSiteFormRate } = require('./site_form_rate');

function fakeDb(docs) {
  const store = new Map(Object.entries(docs));
  return {
    store,
    collection(name) {
      const q = { field: null, value: null, n: Infinity };
      const api = {
        where(field, op, value) {
          assert.equal(op, '<');
          Object.assign(q, { field, value });
          return api;
        },
        limit(n) {
          q.n = n;
          return api;
        },
        async get() {
          const docs = [...store.entries()]
            .filter(([path, d]) => path.startsWith(`${name}/`) && d[q.field] < q.value)
            .slice(0, q.n)
            .map(([path]) => ({ ref: { path } }));
          return { empty: docs.length === 0, size: docs.length, docs };
        },
      };
      return api;
    },
    batch() {
      const dels = [];
      return {
        delete: (ref) => dels.push(ref.path),
        commit: async () => dels.forEach((p) => store.delete(p)),
      };
    },
  };
}

test('pruneSiteFormRate deletes only expired counters', async () => {
  const now = Date.parse('2026-12-22T12:00:00Z');
  const db = fakeDb({
    'siteFormRate/g_h_old': { count: 3, expireAt: new Date(now - 1000) },
    'siteFormRate/ip_d_old': { count: 1, expireAt: new Date(now - 86400000) },
    'siteFormRate/g_d_live': { count: 9, expireAt: new Date(now + 1000) },
    'site_inbox/x': { expireAt: new Date(now - 1000) },
  });
  assert.equal(await pruneSiteFormRate(db, now), 2);
  assert.deepEqual([...db.store.keys()].sort(), ['siteFormRate/g_d_live', 'site_inbox/x']);
  assert.equal(await pruneSiteFormRate(db, now), 0);
});

test('pruneSiteFormRate pages through more than one batch', async () => {
  const now = Date.parse('2026-12-22T12:00:00Z');
  const docs = {};
  for (let i = 0; i < 950; i++) docs[`siteFormRate/c${i}`] = { count: 1, expireAt: new Date(now - 1) };
  const db = fakeDb(docs);
  assert.equal(await pruneSiteFormRate(db, now), 950);
  assert.equal(db.store.size, 0);
});
