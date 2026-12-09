'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const L = require('./invite_link');

test('newCode uses the link alphabet and length', () => {
  const code = L.newCode();
  assert.equal(code.length, L.CODE_LENGTH);
  assert.equal(L.cleanCode(code.toLowerCase()), code);
});

test('cleanCode refuses wrong length and confusing letters', () => {
  assert.equal(L.cleanCode('ABC'), null);
  assert.equal(L.cleanCode('ABCDEF0'), null);
  assert.equal(L.cleanCode('ABCDEFO'), null);
  assert.equal(L.cleanCode(' abcdefg '), 'ABCDEFG');
});

test('claimRefusal: own link, old account, missing link', () => {
  const now = Date.parse('2026-12-03T12:00:00Z');
  const fresh = now - 2 * 864e5;
  assert.equal(L.claimRefusal({ inviteeUid: 'a', inviterUid: null, createdAtMs: fresh, now }), 'not_found');
  assert.equal(L.claimRefusal({ inviteeUid: 'a', inviterUid: 'a', createdAtMs: fresh, now }), 'own_link');
  assert.equal(L.claimRefusal({ inviteeUid: 'a', inviterUid: 'b', createdAtMs: now - 31 * 864e5, now }), 'old_account');
  assert.equal(L.claimRefusal({ inviteeUid: 'a', inviterUid: 'b', createdAtMs: NaN, now }), 'old_account');
  assert.equal(L.claimRefusal({ inviteeUid: 'a', inviterUid: 'b', createdAtMs: fresh, now }), null);
});

test('claim attributes via link for a new account', async () => {
  const docs = {
    'inviteLinks/ABCDEFG': { uid: 'inviter' },
    'users/inviter': { userName: 'Ana Souza' },
  };
  const db = {
    doc: (p) => ({
      async get() {
        const d = docs[p];
        return { exists: !!d, get: (k) => d?.[k] };
      },
    }),
  };
  const now = Date.parse('2026-12-03T12:00:00Z');
  const auth = { async getUser() { return { metadata: { creationTime: '2026-12-01T10:00:00Z' } }; } };
  const calls = [];
  const attribute = async (_db, args) => { calls.push(args); return true; };
  const out = await L.claim({ db, auth, attribute, now }, 'newbie', 'abcdefg');
  assert.equal(out.attributed, true);
  assert.equal(out.inviterName, 'Ana');
  assert.deepEqual(calls[0], {
    inviteeUid: 'newbie',
    inviterUid: 'inviter',
    via: 'link',
    code: 'ABCDEFG',
    inviteeCreatedAtMs: Date.parse('2026-12-01T10:00:00Z'),
    now,
  });
  await assert.rejects(L.claim({ db, auth, attribute, now }, 'newbie', 'ZZZZZZZ'), { code: 'not-found' });
});

test('claim: falha passageira do Auth pede para tentar de novo', async () => {
  const db = {
    doc: () => ({ async get() { return { exists: true, get: () => 'inviter' }; } }),
  };
  const auth = { async getUser() { const e = new Error('boom'); e.code = 'auth/internal-error'; throw e; } };
  let called = false;
  await assert.rejects(
    L.claim({ db, auth, attribute: async () => { called = true; return true; } }, 'invitee', 'ABCDEFGH'.slice(0, L.CODE_LENGTH)),
    (e) => e instanceof L.InviteLinkError && e.code === 'unavailable',
  );
  assert.equal(called, false);
});
