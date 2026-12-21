'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const G = require('./push_gate');

const H = 3600 * 1000;
const NOW = Date.parse('2026-12-21T15:00:00Z'); // 12:00 em Brasília

test('decide: one push per pair per gap', () => {
  const lim = { gapMs: 6 * H, dayCap: 5 };
  assert.equal(G.decide({ lastMs: NOW - 5 * H }, lim, NOW).ok, false);
  assert.equal(G.decide({ lastMs: NOW - 7 * H }, lim, NOW).ok, true);
  assert.equal(G.decide({}, lim, NOW).ok, true);
});

test('decide: daily cap per recipient resets on a new Brasília day', () => {
  const lim = { gapMs: 0, dayCap: 2 };
  assert.deepEqual(G.decide({ cap: { day: '2026-12-21', n: 1 } }, lim, NOW).cap, { day: '2026-12-21', n: 2 });
  assert.equal(G.decide({ cap: { day: '2026-12-21', n: 2 } }, lim, NOW).ok, false);
  assert.deepEqual(G.decide({ cap: { day: '2026-12-20', n: 9 } }, lim, NOW).cap, { day: '2026-12-21', n: 1 });
});

test('allowPush counts in a transaction and stops the next one', async () => {
  const docs = new Map();
  const db = {
    doc: (path) => ({ path }),
    runTransaction: async (fn) =>
      fn({
        get: async (ref) => ({ exists: docs.has(ref.path), data: () => docs.get(ref.path) }),
        set: (ref, data) => docs.set(ref.path, data),
      }),
  };
  assert.equal(await G.allowPush(db, 'roomInvite', 'a', 'b', NOW), true);
  assert.equal(await G.allowPush(db, 'roomInvite', 'a', 'b', NOW + H), false);
  // Outro remetente passa até o teto do dia.
  for (let i = 0; i < G.LIMITS.roomInvite.dayCap - 1; i++) {
    assert.equal(await G.allowPush(db, 'roomInvite', `x${i}`, 'b', NOW), true);
  }
  assert.equal(await G.allowPush(db, 'roomInvite', 'z', 'b', NOW), false);
  await assert.rejects(G.allowPush(db, 'nope', 'a', 'b', NOW));
});

test('safeFirstName: first word, no control chars, blocked words fall back', () => {
  assert.equal(G.safeFirstName('  Ana   Maria '), 'Ana');
  assert.equal(G.safeFirstName('\u202eAna'), 'Ana');
  assert.equal(G.safeFirstName(''), 'Alguém');
  assert.equal(G.safeFirstName('', 'en'), 'Someone');
  assert.equal(G.safeFirstName('x'.repeat(60)).length, 20);
});

test('safeFirstName: offensive name becomes the fallback', () => {
  assert.equal(G.safeFirstName('porra da silva'), 'Alguém');
  assert.equal(G.safeText('porra', 40, 'seu grupo'), 'seu grupo');
  assert.equal(G.safeText('Jovens da Fé', 40, 'seu grupo'), 'Jovens da Fé');
});
