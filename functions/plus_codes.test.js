'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const P = require('./plus_codes');
const M = require('./moderation');

const DAY = 86_400_000;
const NOW = Date.UTC(2026, 11, 24, 15);

/** Firestore mínimo em memória: doc, where ==, lote e transação. */
function fakeDb(seed = {}) {
  const store = new Map(Object.entries(seed));
  const log = [];
  const snap = (path) => {
    const d = store.get(path);
    return { id: path.split('/').pop(), ref: doc(path), exists: d !== undefined, data: () => d && { ...d }, get: (k) => d?.[k] };
  };
  const update = (path, data) => {
    if (!store.has(path)) throw new Error(`no doc ${path}`);
    store.set(path, { ...store.get(path), ...data });
  };
  const set = (path, data, opts) => store.set(path, { ...(opts?.merge ? store.get(path) : {}), ...data });
  function doc(path) {
    return {
      path,
      id: path.split('/').pop(),
      get: async () => snap(path),
      set: async (data, opts) => set(path, data, opts),
      update: async (data) => update(path, data),
      delete: async () => store.delete(path),
    };
  }
  const query = (name, filters) => ({
    where: (f, _op, v) => query(name, [...filters, [f, v]]),
    add: async (data) => log.push(data),
    get: async () => ({
      docs: [...store.keys()]
        .filter((k) => k.startsWith(`${name}/`) && filters.every(([f, v]) => store.get(k)[f] === v))
        .map(snap),
    }),
  });
  let queue = Promise.resolve();
  return {
    store,
    log,
    doc,
    collection: (name) => query(name, []),
    getAll: async (...refs) => refs.map((r) => snap(r.path)),
    batch: () => {
      const ops = [];
      return {
        create: (ref, data) => ops.push([ref.path, data]),
        commit: async () => {
          for (const [p] of ops) if (store.has(p)) throw new Error('already exists');
          for (const [p, d] of ops) set(p, d);
        },
      };
    },
    // Uma por vez, e nada fica gravado quando a transação lança.
    runTransaction: (fn) => {
      const run = queue.then(async () => {
        const ops = [];
        const out = await fn({
          get: async (ref) => snap(ref.path),
          set: (ref, d) => ops.push(() => set(ref.path, d)),
          update: (ref, d) => ops.push(() => update(ref.path, d)),
        });
        ops.forEach((op) => op());
        return out;
      });
      queue = run.catch(() => {});
      return run;
    },
  };
}

function fakeRc({ plus = [], failGrants = 0 } = {}) {
  const active = new Set(plus);
  const grants = [];
  let fails = failGrants;
  return {
    grants,
    hasPlus: async (uid) => active.has(uid),
    grantUntil: async (uid, endMs) => {
      if (fails > 0) {
        fails -= 1;
        throw new Error('timeout');
      }
      grants.push([uid, endMs]);
      active.add(uid);
      return endMs;
    },
  };
}

const logger = { info() {}, warn() {}, error() {} };
const reason = (r) => (e) => e instanceof P.PlusCodeError && e.reason === r;

async function setup(over = {}, rc = fakeRc()) {
  const db = fakeDb();
  const { id } = await P.create(
    db,
    { uid: 'adm' },
    { name: 'Instagram dez', days: 30, quantity: 2, usesPerCode: 1, expiresOn: '2026-12-31', ...over },
    NOW,
  );
  const codes = [...db.store.keys()].filter((k) => k.startsWith('plusCodes/')).map((k) => k.slice(10));
  const redeem = (uid, code, now = NOW) => P.redeem({ db, revenueCat: rc, logger }, uid, code, now);
  return { db, id, codes, rc, redeem };
}

test('forma do código: aceita minúsculas e sem traço, recusa o resto', () => {
  assert.match(P.newCode(), /^PLUS-[A-HJ-NP-Z2-9]{6}$/);
  assert.equal(P.cleanCode(' plus-7k4m9q '), 'PLUS-7K4M9Q');
  assert.equal(P.cleanCode('PLUS7K4M9Q'), 'PLUS-7K4M9Q');
  assert.equal(P.cleanCode('PLUS-7K4M9'), null);
  assert.equal(P.cleanCode('PLUS-7K4M0Q'), null);
  assert.equal(P.cleanCode('a/b'), null);
  assert.equal(P.cleanCode(null), null);
});

test('validade vai até o fim do dia em Brasília', () => {
  assert.equal(P.endOfDayMs('2026-12-31'), Date.UTC(2027, 0, 1, 2, 59, 59, 999));
  assert.equal(P.endOfDayMs('2027-02-31'), null);
  assert.equal(P.endOfDayMs('31/12/2026'), null);
});

test('resgate libera o Plus, grava o espelho e entra no histórico', async () => {
  const { db, id, codes, rc, redeem } = await setup();
  const until = NOW + 30 * DAY;
  assert.deepEqual(await redeem('u1', codes[0].toLowerCase()), { days: 30, untilMs: until });
  assert.deepEqual(rc.grants, [['u1', until]]);
  assert.equal(db.store.get('users/u1').plusActive, true);
  assert.equal(db.store.get('plusState/u1').plusManual, true);
  assert.equal(db.store.get('manualPlusGrants/u1').untilMs, until);
  assert.equal(db.store.get(`plusCodes/${codes[0]}`).uses, 1);
  assert.equal(db.store.get(`plusCodeCampaigns/${id}`).redeemed, 1);
  assert.equal(db.store.get(`plusCodeRedemptions/${id}_u1`).status, 'done');
  assert.equal(db.log[0].action, 'plusCode');
});

test('código único: a segunda pessoa não leva, nem ao mesmo tempo', async () => {
  const { codes, rc, redeem } = await setup();
  const out = await Promise.allSettled([redeem('u1', codes[0]), redeem('u2', codes[0])]);
  assert.deepEqual(out.map((o) => o.status).sort(), ['fulfilled', 'rejected']);
  assert.equal(out.find((o) => o.status === 'rejected').reason.reason, 'used');
  assert.equal(rc.grants.length, 1);
});

test('código com vários usos para no teto', async () => {
  const { codes, redeem } = await setup({ quantity: 1, usesPerCode: 2 });
  await redeem('u1', codes[0]);
  await redeem('u2', codes[0]);
  await assert.rejects(redeem('u3', codes[0]), reason('used'));
});

test('uma vez por conta na mesma ação, mesmo depois que o Plus acaba', async () => {
  const { db, codes, redeem } = await setup();
  await redeem('u1', codes[0]);
  await assert.rejects(redeem('u1', codes[1], NOW + 5 * DAY), reason('already'));
  assert.equal(db.store.get(`plusCodes/${codes[1]}`).uses, 0);
});

test('quem já tem Plus não gasta o código', async () => {
  const { db, codes, redeem } = await setup({}, fakeRc({ plus: ['u1'] }));
  await assert.rejects(redeem('u1', codes[0]), reason('hasPlus'));
  assert.equal(db.store.get(`plusCodes/${codes[0]}`).uses, 0);
});

test('vencido e cancelado são recusados', async () => {
  const { db, id, codes, redeem } = await setup();
  await assert.rejects(redeem('u1', codes[0], Date.UTC(2027, 0, 1, 3)), (e) => e.reason === 'expired' && e.extra.expiresMs > 0);
  await P.admin(db, { uid: 'adm' }, 'plusCodesCancel', { id });
  await assert.rejects(redeem('u1', codes[0]), reason('cancelled'));
});

test('RevenueCat falhou: a reserva fica com a conta e a nova tentativa conclui', async () => {
  const { db, id, codes, rc, redeem } = await setup({}, fakeRc({ failGrants: 1 }));
  await assert.rejects(redeem('u1', codes[0]), reason('unavailable'));
  assert.notEqual(db.store.get('users/u1')?.plusActive, true);
  await assert.rejects(redeem('u2', codes[0]), reason('used'));
  await redeem('u1', codes[0]);
  assert.equal(rc.grants.length, 1);
  assert.equal(db.store.get(`plusCodes/${codes[0]}`).uses, 1);
  assert.equal(db.store.get(`plusCodeCampaigns/${id}`).redeemed, 1);
});

test('muitos códigos errados: espera uma hora', async () => {
  const { codes, redeem } = await setup();
  for (let i = 0; i < 8; i += 1) await assert.rejects(redeem('u1', 'PLUS-AAAAAA'), reason('invalid'));
  await assert.rejects(redeem('u1', codes[0]), reason('tooMany'));
  await redeem('u1', codes[0], NOW + 3_600_001);
});

test('criar confere os campos', async () => {
  for (const over of [
    { name: 'x' },
    { days: 31 },
    { quantity: 0 },
    { quantity: 501 },
    { usesPerCode: 1.5 },
    { expiresOn: '2026-12-23' },
    { expiresOn: '' },
  ]) {
    await assert.rejects(setup(over), reason('input'), JSON.stringify(over));
  }
  const { codes } = await setup({ quantity: 500 });
  assert.equal(codes.length, 500);
});

test('painel: detalhe, enviado e conta apagada', async () => {
  const { db, id, codes, redeem } = await setup();
  db.store.set('users/u1', { userName: 'Ana' });
  await redeem('u1', codes[0]);
  await P.admin(db, {}, 'plusCodesSent', { code: codes[1], sent: true });
  const d = await P.admin(db, {}, 'plusCodesDetail', { id });
  assert.deepEqual(d.codes.map((c) => c.n), [1, 2]);
  assert.ok(d.codes[1].sentMs > 0);
  assert.equal(d.redemptions[0].name, 'Ana');
  await P.forget(db, 'u1');
  const after = await P.admin(db, {}, 'plusCodesDetail', { id });
  assert.equal(after.redemptions.length, 0);
  assert.equal(after.campaign.redeemed, 1);
});

test('só admin chega às ações do painel', async () => {
  const db = fakeDb({ 'admin_users/ed': { role: 'editor' }, 'admin_users/adm': { role: 'admin' } });
  await assert.rejects(M.moderate({ db, logger }, { uid: 'ed' }, { action: 'plusCodesList' }), { code: 'permission-denied' });
  assert.deepEqual(await M.moderate({ db, logger }, { uid: 'adm' }, { action: 'plusCodesList' }), { campaigns: [] });
  await assert.rejects(M.moderate({ db, logger }, { uid: 'adm' }, { action: 'plusCodesCreate' }), (e) => e instanceof M.ModerationError);
});
