'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const R = require('./referral');

// ---- Firestore falso (get/set merge, increment, transação, where >) ----

function fakeDb(seed = {}) {
  const store = new Map(Object.entries(seed).map(([k, v]) => [k, { ...v }]));
  const resolve = (prev, value) => {
    const name = value && value.constructor && value.constructor.name;
    if (name === 'NumericIncrementTransform') return (typeof prev === 'number' ? prev : 0) + value.operand;
    if (name === 'ServerTimestampTransform') return 'ts';
    return value;
  };
  const snap = (path) => {
    const data = store.get(path);
    return {
      id: path.split('/').pop(),
      exists: data !== undefined,
      data: () => (data ? { ...data } : undefined),
      get: (f) => (data ? data[f] : undefined),
    };
  };
  const write = (path, data, opts) => {
    const prev = opts && opts.merge ? store.get(path) || {} : {};
    const next = { ...prev };
    for (const [k, v] of Object.entries(data)) next[k] = resolve(prev[k], v);
    store.set(path, next);
  };
  const doc = (path) => ({
    path,
    get: async () => snap(path),
    set: async (data, opts) => write(path, data, opts),
    delete: async () => store.delete(path),
  });
  return {
    store,
    doc,
    collection: (name) => ({
      where: (field, op, val) => ({
        get: async () => ({
          docs: [...store.keys()]
            .filter((k) => k.startsWith(`${name}/`) && k.split('/').length === 2)
            .filter((k) => op === '>' && store.get(k)[field] > val)
            .map((k) => snap(k)),
        }),
      }),
    }),
    runTransaction: async (fn) =>
      fn({
        get: async (ref) => snap(ref.path),
        set: (ref, data, opts) => write(ref.path, data, opts),
      }),
  };
}

function fakeRc(plus = {}) {
  const grants = [];
  return {
    grants,
    hasPlus: async (uid) => Boolean(plus[uid]),
    grantMonth: async (uid, now) => {
      grants.push(uid);
      plus[uid] = true;
      return now + R.MONTH_MS;
    },
  };
}

const NOW = Date.UTC(2026, 10, 13);

// ---- Decisões puras ----

test('compra fora do teste e conversão do teste contam; teste e promo não', () => {
  const base = { app_user_id: 'b', entitlement_ids: ['peregrino_plus'], environment: 'PRODUCTION' };
  assert.equal(R.paidUidFromEvent({ ...base, type: 'INITIAL_PURCHASE', period_type: 'NORMAL' }), 'b');
  assert.equal(R.paidUidFromEvent({ ...base, type: 'INITIAL_PURCHASE', period_type: 'TRIAL' }), null);
  assert.equal(R.paidUidFromEvent({ ...base, type: 'RENEWAL', is_trial_conversion: true }), 'b');
  assert.equal(R.paidUidFromEvent({ ...base, type: 'RENEWAL' }), null);
  assert.equal(
    R.paidUidFromEvent({ ...base, type: 'INITIAL_PURCHASE', period_type: 'NORMAL', store: 'PROMOTIONAL' }),
    null,
  );
  assert.equal(
    R.paidUidFromEvent({ ...base, type: 'INITIAL_PURCHASE', environment: 'SANDBOX' }),
    null,
  );
  assert.equal(
    R.paidUidFromEvent({ ...base, type: 'INITIAL_PURCHASE', environment: 'SANDBOX' }, { allowSandbox: true }),
    'b',
  );
  assert.equal(R.paidUidFromEvent({ ...base, entitlement_ids: ['outro'], type: 'INITIAL_PURCHASE' }), null);
});

test('teto de 12 meses em 365 dias', () => {
  const recent = Array.from({ length: 12 }, (_, i) => NOW - i * 1000);
  assert.equal(R.rewardDecision({ earnedAtMs: recent, now: NOW, inviterHasPlus: false }), 'cap');
  const old = Array.from({ length: 12 }, () => NOW - 400 * 24 * 3600 * 1000);
  assert.equal(R.rewardDecision({ earnedAtMs: old, now: NOW, inviterHasPlus: false }), 'grant');
  assert.equal(R.rewardDecision({ earnedAtMs: [], now: NOW, inviterHasPlus: true }), 'bank');
});

// ---- Atribuição ----

test('primeira atribuição vale; a si mesmo e Plus pago não contam', async () => {
  const db = fakeDb({
    'users/pago': { plusActive: true, plusInTrial: false },
    'users/teste': { plusActive: true, plusInTrial: true },
  });
  assert.equal(await R.attribute(db, { inviteeUid: 'b', inviterUid: 'a', via: 'grupo', code: 'X' }), true);
  assert.equal(await R.attribute(db, { inviteeUid: 'b', inviterUid: 'c', via: 'companhia' }), false);
  assert.equal(db.store.get('users/b/server/referral').inviterUid, 'a');
  assert.equal(await R.attribute(db, { inviteeUid: 'a', inviterUid: 'a', via: 'grupo' }), false);
  assert.equal(await R.attribute(db, { inviteeUid: 'pago', inviterUid: 'a', via: 'grupo' }), false);
  assert.equal(await R.attribute(db, { inviteeUid: 'teste', inviterUid: 'a', via: 'passe' }), true);
  assert.equal(await R.attribute(db, { inviteeUid: 'z', inviterUid: 'a', via: 'outro' }), false);
});

test('conta excluída não é atribuída', async () => {
  const db = fakeDb({ 'deletedAccounts/a': {} });
  assert.equal(await R.attribute(db, { inviteeUid: 'b', inviterUid: 'a', via: 'grupo' }), false);
});

test('conta nova entra em "quem você trouxe"; conta antiga só atribui', async () => {
  const DAY = 24 * 3600 * 1000;
  const db = fakeDb({ 'users/novo': { userName: 'Ana Maria' } });
  assert.equal(
    await R.attribute(db, {
      inviteeUid: 'novo', inviterUid: 'a', via: 'companhia', code: 'C1',
      inviteeCreatedAtMs: NOW - DAY, now: NOW,
    }),
    true,
  );
  assert.equal(db.store.get('users/novo/server/referral').newAccount, true);
  assert.deepEqual(db.store.get('referralRewards/a/people/novo'), {
    name: 'Ana', via: 'companhia', at: NOW, plus: false,
  });
  assert.equal(db.store.get('referralRewards/a').broughtCount, 1);
  assert.equal(db.store.get('users/a').broughtCount, 1);

  assert.equal(
    await R.attribute(db, {
      inviteeUid: 'velho', inviterUid: 'a', via: 'companhia',
      inviteeCreatedAtMs: NOW - 30 * DAY, now: NOW,
    }),
    true,
  );
  assert.equal(db.store.get('users/velho/server/referral').newAccount, false);
  assert.equal(db.store.has('referralRewards/a/people/velho'), false);
  assert.equal(db.store.get('users/a').broughtCount, 1);

  // Auth fora do ar: atribui, sem `newAccount` (o backfill decide depois).
  assert.equal(
    await R.attribute(db, {
      inviteeUid: 'incerto', inviterUid: 'a', via: 'companhia',
      inviteeCreatedAtMs: undefined, inviteeAgeUnknown: true, now: NOW,
    }),
    true,
  );
  assert.equal('newAccount' in db.store.get('users/incerto/server/referral'), false);
  assert.equal(db.store.has('referralRewards/a/people/incerto'), false);
  assert.equal(db.store.get('users/a').broughtCount, 1);

  // Sem data de criação: atribui, não conta como trazido.
  assert.equal(await R.attribute(db, { inviteeUid: 'semdata', inviterUid: 'a', via: 'grupo', now: NOW }), true);
  assert.equal(db.store.get('referralRewards/a').broughtCount, 1);
});

test('isNewAccount: até 7 dias, com folga de relógio', () => {
  assert.equal(R.isNewAccount(NOW - R.NEW_ACCOUNT_MS, NOW), true);
  assert.equal(R.isNewAccount(NOW - R.NEW_ACCOUNT_MS - 1, NOW), false);
  assert.equal(R.isNewAccount(NOW + 30_000, NOW), true);
  assert.equal(R.isNewAccount(NOW + 120_000, NOW), false);
  assert.equal(R.isNewAccount(null, NOW), false);
});

// ---- Recompensa ----

test('assinatura marca a pessoa trazida como Plus', async () => {
  const db = fakeDb({
    'users/b/server/referral': { inviterUid: 'a', via: 'companhia', newAccount: true },
    'referralRewards/a/people/b': { name: 'Bia', via: 'companhia', at: 1, plus: false },
    'users/b': { userName: 'Beatriz Souza' },
  });
  const rc = fakeRc();
  assert.equal(await R.rewardInviter(db, rc, 'b', null, NOW), 'grant');
  const person = db.store.get('referralRewards/a/people/b');
  assert.equal(person.plus, true);
  assert.equal(person.plusAt, NOW);
  assert.equal(person.name, 'Beatriz');
});

test('quem convidou sem Plus ganha o mês na hora, uma vez só', async () => {
  const db = fakeDb({
    'users/b/server/referral': { inviterUid: 'a', via: 'grupo' },
    'users/b': { name: 'Maria Souza' },
  });
  const rc = fakeRc();
  assert.equal(await R.rewardInviter(db, rc, 'b', null, NOW), 'grant');
  assert.deepEqual(rc.grants, ['a']);
  const sum = db.store.get('referralRewards/a');
  assert.equal(sum.banked, 0);
  assert.equal(sum.earnedTotal, 1);
  assert.equal(sum.promoUntilMs, NOW + R.MONTH_MS);
  assert.equal(sum.lastReward.name, 'Maria');
  // Webhook reenviado: nada muda.
  assert.equal(await R.rewardInviter(db, rc, 'b', null, NOW), null);
  assert.deepEqual(rc.grants, ['a']);
});

test('quem convidou já com Plus guarda o mês e recebe quando o Plus acabar', async () => {
  const db = fakeDb({ 'users/b/server/referral': { inviterUid: 'a', via: 'companhia' } });
  const plus = { a: true };
  const rc = fakeRc(plus);
  assert.equal(await R.rewardInviter(db, rc, 'b', null, NOW), 'bank');
  assert.equal(db.store.get('referralRewards/a').banked, 1);
  assert.equal(await R.releaseBanked(db, rc, 'a', null, NOW), false);
  plus.a = false;
  assert.equal(await R.releaseAllBanked(db, rc, null, NOW), 1);
  assert.deepEqual(rc.grants, ['a']);
  assert.equal(db.store.get('referralRewards/a').banked, 0);
});

test('com dois meses guardados, o segundo só entra depois do primeiro acabar', async () => {
  const db = fakeDb({ 'referralRewards/a': { banked: 2 } });
  const plus = {};
  const rc = fakeRc(plus);
  assert.equal(await R.releaseBanked(db, rc, 'a', null, NOW), true);
  plus.a = false; // mesmo se a API disser sem Plus, o mês dado ainda vale
  assert.equal(await R.releaseBanked(db, rc, 'a', null, NOW + 1000), false);
  assert.equal(await R.releaseBanked(db, rc, 'a', null, NOW + R.MONTH_MS + 1), true);
  assert.equal(db.store.get('referralRewards/a').banked, 0);
});

test('falha da API ao entregar devolve o mês ao saldo', async () => {
  const db = fakeDb({ 'referralRewards/a': { banked: 1 } });
  const rc = {
    hasPlus: async () => false,
    grantMonth: async () => {
      throw new Error('500');
    },
  };
  assert.equal(await R.releaseBanked(db, rc, 'a', null, NOW), false);
  assert.equal(db.store.get('referralRewards/a').banked, 1);
  assert.equal(db.store.get('referralRewards/a').promoUntilMs, null);
});

test('passou do teto: marca e não dá', async () => {
  const earned = Array.from({ length: 12 }, (_, i) => NOW - i);
  const db = fakeDb({
    'users/b/server/referral': { inviterUid: 'a', via: 'grupo' },
    'referralRewards/a': { earnedAtMs: earned, banked: 0 },
  });
  const rc = fakeRc();
  assert.equal(await R.rewardInviter(db, rc, 'b', null, NOW), 'cap');
  assert.deepEqual(rc.grants, []);
  assert.equal(db.store.get('users/b/server/referral').outcome, 'cap');
});

test('cliente REST: lê entitlement e concede com end_time_ms', async () => {
  const calls = [];
  const fetchImpl = async (url, opts = {}) => {
    calls.push({ url, opts });
    if (opts.method === 'POST') return { ok: true, json: async () => ({}) };
    return {
      ok: true,
      json: async () => ({
        subscriber: { entitlements: { peregrino_plus: { expires_date: new Date(NOW + 1000).toISOString() } } },
      }),
    };
  };
  const rc = R.revenueCatClient('sk_test', fetchImpl);
  assert.equal(await rc.hasPlus('u 1', NOW), true);
  assert.equal(await rc.hasPlus('u 1', NOW + 2000), false);
  const end = await rc.grantMonth('u1', NOW);
  assert.equal(end, NOW + R.MONTH_MS);
  const post = calls.find((c) => c.opts.method === 'POST');
  assert.match(post.url, /subscribers\/u1\/entitlements\/peregrino_plus\/promotional$/);
  assert.deepEqual(JSON.parse(post.opts.body), { end_time_ms: NOW + R.MONTH_MS });
  assert.equal(post.opts.headers.Authorization, 'Bearer sk_test');
  assert.match(calls[0].url, /subscribers\/u%201$/);
});

test('cliente REST: revogar quem o RevenueCat não conhece (404) não é erro; 500 é', async () => {
  let status = 404;
  const rc = R.revenueCatClient('sk_test', async () => ({ ok: status < 300, status, json: async () => ({}) }));
  await rc.revokePromotional('u1');
  status = 500;
  await assert.rejects(rc.revokePromotional('u1'), /revenuecat revoke 500/);
});

// ---- Pioneiro, ids que não são uid, teto de trazidos, moderação ----

test('Pioneiro vitalício (compra única) conta como pagamento, uma vez só', async () => {
  const base = { app_user_id: 'b', environment: 'PRODUCTION', type: 'NON_RENEWING_PURCHASE' };
  assert.equal(R.paidUidFromEvent({ ...base, product_id: 'plus_pioneer_lifetime', entitlement_ids: ['peregrino_plus'] }), 'b');
  // Sem a lista de entitlements: o produto basta.
  assert.equal(R.paidUidFromEvent({ ...base, product_id: 'plus_pioneer_lifetime' }), 'b');
  // Outra compra única (apoio) não é pagamento do Plus.
  assert.equal(R.paidUidFromEvent({ ...base, product_id: 'apoio_10', entitlement_ids: ['peregrino_plus'] }), null);
  assert.equal(R.paidUidFromEvent({ ...base, product_id: 'plus_pioneer_lifetime', store: 'PROMOTIONAL' }), null);

  const db = fakeDb({ 'users/b/server/referral': { inviterUid: 'a', via: 'link' } });
  const rc = fakeRc();
  const paid = R.paidUidFromEvent({ ...base, product_id: 'plus_pioneer_lifetime' });
  assert.equal(await R.rewardInviter(db, rc, paid, null, NOW), 'grant');
  // Reenvio do webhook: nada.
  assert.equal(await R.rewardInviter(db, rc, paid, null, NOW), null);
  assert.deepEqual(rc.grants, ['a']);
});

test('app_user_id que não é uid é ignorado (sem caminho inventado)', () => {
  const base = { entitlement_ids: ['peregrino_plus'], environment: 'PRODUCTION', type: 'INITIAL_PURCHASE' };
  for (const bad of ['a/b', 'users/x/server/referral', '$RCAnonymousID:1', '', 'x'.repeat(129)]) {
    assert.equal(R.paidUidFromEvent({ ...base, app_user_id: bad }), null, bad);
    assert.equal(R.expiredUidFromEvent({ type: 'EXPIRATION', app_user_id: bad }), null, bad);
  }
});

test('trazidos: no máximo 5 por dia para quem convidou; o 6º atribui sem contar', async () => {
  const DAY = 24 * 3600 * 1000;
  const db = fakeDb();
  const bring = (n, now) =>
    R.attribute(db, { inviteeUid: `alt${n}`, inviterUid: 'a', via: 'link', inviteeCreatedAtMs: now - 1000, now });
  for (let i = 1; i <= R.BROUGHT_PER_DAY; i++) assert.equal(await bring(i, NOW), true);
  assert.equal(db.store.get('users/a').broughtCount, 5);
  assert.equal(await bring(6, NOW + 1000), true);
  assert.equal(db.store.get('users/a').broughtCount, 5);
  assert.equal(db.store.get('referralRewards/a').broughtCount, 5);
  const mark = db.store.get('users/alt6/server/referral');
  assert.equal(mark.inviterUid, 'a');
  assert.equal(mark.newAccount, false);
  assert.equal(mark.broughtCapped, true);
  assert.equal(db.store.has('referralRewards/a/people/alt6'), false);
  // Mesmo convidado de novo: a primeira atribuição vale, nada soma.
  assert.equal(await bring(1, NOW + 2000), false);
  // Dia seguinte (Brasília): volta a contar.
  assert.equal(await bring(7, NOW + DAY), true);
  assert.equal(db.store.get('users/a').broughtCount, 6);
  assert.equal(db.store.get('referralRewards/a').broughtDayCount, 1);
});

test('banido ou suspenso não recebe o mês guardado', async () => {
  const db = fakeDb({ 'referralRewards/a': { banked: 1 }, 'moderation/a': { state: 'banned' } });
  const rc = fakeRc();
  assert.equal(await R.releaseBanked(db, rc, 'a', null, NOW), false);
  db.store.set('moderation/a', { state: 'suspended' });
  assert.equal(await R.releaseAllBanked(db, rc, null, NOW), 0);
  db.store.set('moderation/a', { state: 'active' });
  assert.equal(await R.releaseBanked(db, rc, 'a', null, NOW), true);
  assert.deepEqual(rc.grants, ['a']);
});
