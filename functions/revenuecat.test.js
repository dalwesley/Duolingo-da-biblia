'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const RC = require('./revenuecat');

const future = Date.now() + 30 * 24 * 3600 * 1000;
const past = Date.now() - 24 * 3600 * 1000;
const iso = (ms) => new Date(ms).toISOString();

test('compra inicial ativa o Plus pelo entitlement, sem olhar preço/SKU', () => {
  const out = RC.plusStateFromEvent({
    type: 'INITIAL_PURCHASE',
    app_user_id: 'uid1',
    product_id: 'qualquer_produto',
    entitlement_ids: ['peregrino_plus'],
    expiration_at_ms: future,
  });
  assert.equal(out.uid, 'uid1');
  assert.equal(out.fields.plusActive, true);
  assert.equal(out.fields.plusWillRenew, true);
  assert.equal(out.fields.plusInTrial, false);
  assert.equal(out.fields.plusExpiresAt, iso(future));
});

test('teste grátis ativa o Plus mas marca plusInTrial (sem passe)', () => {
  const out = RC.plusStateFromEvent({
    type: 'INITIAL_PURCHASE',
    app_user_id: 'uid1',
    product_id: 'plus_annual',
    entitlement_ids: ['peregrino_plus'],
    period_type: 'TRIAL',
    expiration_at_ms: future,
  });
  assert.equal(out.fields.plusActive, true);
  assert.equal(out.fields.plusInTrial, true);
});

test('cancelar mantém ativo até vencer, sem renovar', () => {
  const out = RC.plusStateFromEvent({
    type: 'CANCELLATION',
    app_user_id: 'uid1',
    product_id: 'p',
    entitlement_ids: ['peregrino_plus'],
    expiration_at_ms: future,
  });
  assert.equal(out.fields.plusActive, true);
  assert.equal(out.fields.plusWillRenew, false);
  assert.equal(out.fields.plusInTrial, false);

  const trialCancel = RC.plusStateFromEvent({
    type: 'CANCELLATION',
    app_user_id: 'uid1',
    product_id: 'p',
    entitlement_ids: ['peregrino_plus'],
    period_type: 'TRIAL',
    expiration_at_ms: future,
  });
  assert.equal(trialCancel.fields.plusActive, true);
  assert.equal(trialCancel.fields.plusInTrial, true);

  const expired = RC.plusStateFromEvent({
    type: 'CANCELLATION',
    app_user_id: 'uid1',
    product_id: 'p',
    entitlement_ids: ['peregrino_plus'],
    expiration_at_ms: past,
  });
  assert.equal(expired.fields.plusActive, false);
  assert.equal(expired.fields.plusInTrial, false);
});

test('expiração desliga', () => {
  const out = RC.plusStateFromEvent({
    type: 'EXPIRATION',
    app_user_id: 'uid1',
    entitlement_ids: ['peregrino_plus'],
    expiration_at_ms: past,
  });
  assert.equal(out.fields.plusActive, false);
  assert.equal(out.fields.plusInTrial, false);
});

test('evento de outro entitlement é ignorado', () => {
  assert.equal(
    RC.plusStateFromEvent({
      type: 'INITIAL_PURCHASE',
      app_user_id: 'uid1',
      entitlement_ids: ['outra_coisa'],
    }),
    null,
  );
});

test('apoio avulso dá só o selo; outro consumível, nada', () => {
  const tip = RC.plusStateFromEvent({
    type: 'NON_RENEWING_PURCHASE',
    app_user_id: 'uid1',
    product_id: 'apoio_15',
  });
  assert.deepEqual(tip.fields, { supporter: true });
  assert.equal(
    RC.plusStateFromEvent({
      type: 'NON_RENEWING_PURCHASE',
      app_user_id: 'uid1',
      product_id: 'moedas_100',
    }),
    null,
  );
});

test('usuário anônimo ou evento vazio não grava', () => {
  assert.equal(RC.plusStateFromEvent(null), null);
  assert.equal(
    RC.plusStateFromEvent({
      type: 'RENEWAL',
      app_user_id: '$RCAnonymousID:abc',
    }),
    null,
  );
});

test('autorização exige o segredo, com ou sem prefixo Bearer', () => {
  assert.equal(RC.authorized('Bearer segredo', 'segredo'), true);
  assert.equal(RC.authorized('Bearer segredo', 'Bearer segredo'), true);
  assert.equal(RC.authorized('segredo', 'segredo'), true);
  assert.equal(RC.authorized('segredo', 'Bearer segredo'), true);
  assert.equal(RC.authorized('Bearer outro', 'segredo'), false);
  assert.equal(RC.authorized('Bearer segredo', ''), false);
  assert.equal(RC.authorized(undefined, 'segredo'), false);
});

test('transferência liga o Plus na conta de destino', () => {
  const out = RC.plusStateFromEvent({
    type: 'TRANSFER',
    app_user_id: '$RCAnonymousID:abc',
    transferred_to: ['uid-novo'],
    product_id: 'plus_annual',
    entitlement_ids: ['peregrino_plus'],
    expiration_at_ms: future,
  });
  // app_user_id anônimo seria ignorado; o destino é quem recebe.
  assert.equal(out.uid, 'uid-novo');
  assert.equal(out.fields.plusActive, true);
});

test('transferência desliga a conta de origem', () => {
  const out = RC.plusStateFromEvent({
    type: 'TRANSFER',
    app_user_id: 'uid-velho',
    transferred_from: ['uid-velho'],
    transferred_to: ['uid-novo'],
    product_id: 'plus_annual',
    entitlement_ids: ['peregrino_plus'],
    expiration_at_ms: future,
  });
  assert.equal(out.uid, 'uid-novo');
  assert.deepEqual(out.also, [
    {
      uid: 'uid-velho',
      fields: {
        plusActive: false,
        plusWillRenew: false,
        plusInTrial: false,
      },
    },
  ]);
});

test('transferência de assinatura vencida não liga o destino, só desliga a origem', () => {
  const out = RC.plusStateFromEvent({
    type: 'TRANSFER',
    transferred_from: ['uid-velho'],
    transferred_to: ['uid-novo'],
    product_id: 'plus_annual',
    entitlement_ids: ['peregrino_plus'],
    expiration_at_ms: past,
  });
  assert.equal(out.uid, 'uid-novo');
  assert.equal(out.fields, null);
  assert.deepEqual(out.also, [
    {
      uid: 'uid-velho',
      fields: {
        plusActive: false,
        plusWillRenew: false,
        plusInTrial: false,
      },
    },
  ]);
});

test('transferência sem data de fim ou sem entitlement não dá Plus', () => {
  // Não há produto vitalício: sem data, não há como saber que ainda vale.
  const noDate = RC.plusStateFromEvent({
    type: 'TRANSFER',
    transferred_to: ['uid-novo'],
    product_id: 'plus_annual',
    entitlement_ids: ['peregrino_plus'],
  });
  assert.equal(noDate, null);
  const noEntitlement = RC.plusStateFromEvent({
    type: 'TRANSFER',
    transferred_from: ['uid-velho'],
    transferred_to: ['uid-novo'],
    product_id: 'plus_annual',
    expiration_at_ms: future,
  });
  assert.equal(noEntitlement.fields, null);
  assert.equal(noEntitlement.also.length, 1);
});

test('transferência de recibo de apoio dá só o selo', () => {
  const out = RC.plusStateFromEvent({
    type: 'TRANSFER',
    transferred_from: ['uid-velho'],
    transferred_to: ['uid-novo'],
    product_id: 'apoio_15',
    entitlement_ids: ['peregrino_plus'],
    expiration_at_ms: future,
  });
  assert.deepEqual(out.fields, { supporter: true });
});

test('evento sem lista de entitlements não liga o Plus', () => {
  assert.equal(
    RC.plusStateFromEvent({
      type: 'INITIAL_PURCHASE',
      app_user_id: 'uid1',
      product_id: 'plus_annual',
      expiration_at_ms: future,
    }),
    null,
  );
  // Formato antigo: `entitlement_id` como texto.
  const legacy = RC.plusStateFromEvent({
    type: 'RENEWAL',
    app_user_id: 'uid1',
    entitlement_id: 'peregrino_plus',
    expiration_at_ms: future,
  });
  assert.equal(legacy.fields.plusActive, true);
});

test('Pioneiro: primeira compra ocupa vaga; renovar, cancelar e sandbox não', () => {
  const buy = RC.pioneerSlotFromEvent({
    type: 'INITIAL_PURCHASE',
    app_user_id: 'uid1',
    product_id: 'plus_founder_annual',
    environment: 'PRODUCTION',
  });
  assert.deepEqual(buy, { uid: 'uid1', from: [] });

  assert.equal(
    RC.pioneerSlotFromEvent({
      type: 'RENEWAL',
      app_user_id: 'uid1',
      product_id: 'plus_founder_annual',
      environment: 'PRODUCTION',
    }),
    null,
  );
  assert.equal(
    RC.pioneerSlotFromEvent({
      type: 'CANCELLATION',
      app_user_id: 'uid1',
      product_id: 'plus_founder_annual',
      environment: 'PRODUCTION',
    }),
    null,
  );
  assert.equal(
    RC.pioneerSlotFromEvent({
      type: 'INITIAL_PURCHASE',
      app_user_id: 'uid1',
      product_id: 'plus_founder_annual',
      environment: 'SANDBOX',
    }),
    null,
  );
  assert.equal(
    RC.pioneerSlotFromEvent({
      type: 'INITIAL_PURCHASE',
      app_user_id: 'uid1',
      product_id: 'plus_annual',
      environment: 'PRODUCTION',
    }),
    null,
  );
});

test('Pioneiro: começo do teste não ocupa vaga; a conversão ocupa', () => {
  const base = {
    app_user_id: 'uid1',
    product_id: 'plus_founder_annual',
    environment: 'PRODUCTION',
  };
  assert.equal(
    RC.pioneerSlotFromEvent({ ...base, type: 'INITIAL_PURCHASE', period_type: 'TRIAL' }),
    null,
  );
  assert.deepEqual(
    RC.pioneerSlotFromEvent({ ...base, type: 'INITIAL_PURCHASE', period_type: 'NORMAL' }),
    { uid: 'uid1', from: [] },
  );
  assert.deepEqual(
    RC.pioneerSlotFromEvent({ ...base, type: 'RENEWAL', is_trial_conversion: true }),
    { uid: 'uid1', from: [] },
  );
  assert.equal(
    RC.pioneerSlotFromEvent({ ...base, type: 'RENEWAL', is_trial_conversion: false }),
    null,
  );
  assert.equal(
    RC.pioneerSlotFromEvent({
      ...base,
      type: 'PRODUCT_CHANGE',
      product_id: 'plus_annual',
      new_product_id: 'plus_founder_annual',
      period_type: 'TRIAL',
    }),
    null,
  );

  const moved = RC.pioneerSlotFromEvent({
    ...base,
    type: 'TRANSFER',
    period_type: 'TRIAL',
    transferred_from: ['uid-velho'],
    transferred_to: ['uid-novo'],
  });
  assert.deepEqual(moved, { uid: 'uid-novo', from: ['uid-velho'], inheritOnly: true });
  assert.deepEqual(
    RC.pioneerClaimDecision({ alreadyCounted: false, sourceCounted: false, count: 4, inheritOnly: true }),
    { action: 'skip' },
  );
  assert.deepEqual(
    RC.pioneerClaimDecision({ alreadyCounted: false, sourceCounted: true, count: 4, inheritOnly: true }),
    { action: 'inherit' },
  );
});

test('Pioneiro: troca para o produto e transferência anônima contam uma vez', () => {
  const changed = RC.pioneerSlotFromEvent({
    type: 'PRODUCT_CHANGE',
    app_user_id: 'uid1',
    product_id: 'plus_annual',
    new_product_id: 'plus_founder_annual:annual',
    environment: 'PRODUCTION',
  });
  assert.equal(changed.uid, 'uid1');
  assert.equal(
    RC.pioneerSlotFromEvent({
      type: 'PRODUCT_CHANGE',
      app_user_id: 'uid1',
      product_id: 'plus_founder_annual',
      new_product_id: 'plus_monthly',
      environment: 'PRODUCTION',
    }),
    null,
  );

  assert.equal(
    RC.pioneerSlotFromEvent({
      type: 'INITIAL_PURCHASE',
      app_user_id: '$RCAnonymousID:abc',
      product_id: 'plus_founder_annual',
      environment: 'PRODUCTION',
    }),
    null,
  );
  const moved = RC.pioneerSlotFromEvent({
    type: 'TRANSFER',
    app_user_id: '$RCAnonymousID:abc',
    transferred_from: ['$RCAnonymousID:abc'],
    transferred_to: ['uid-novo'],
    product_id: 'plus_founder_annual',
    environment: 'PRODUCTION',
  });
  assert.deepEqual(moved, { uid: 'uid-novo', from: [] });
});

test('vaga de Pioneiro não soma duas vezes nem na transferência de quem já contou', () => {
  assert.deepEqual(
    RC.pioneerClaimDecision({ alreadyCounted: true, sourceCounted: false, count: 4 }),
    { action: 'skip' },
  );
  assert.deepEqual(
    RC.pioneerClaimDecision({ alreadyCounted: false, sourceCounted: true, count: 4 }),
    { action: 'inherit' },
  );
  assert.deepEqual(
    RC.pioneerClaimDecision({ alreadyCounted: false, sourceCounted: false, count: 4 }),
    { action: 'increment', count: 5 },
  );
  assert.deepEqual(
    RC.pioneerClaimDecision({ alreadyCounted: false, sourceCounted: false, count: null }),
    { action: 'increment', count: 1 },
  );
});

test('problema de cobrança mantém ativo (graça da loja)', () => {
  const out = RC.plusStateFromEvent({
    type: 'BILLING_ISSUE',
    app_user_id: 'uid1',
    product_id: 'p',
    entitlement_ids: ['peregrino_plus'],
    expiration_at_ms: past,
  });
  assert.equal(out.fields.plusActive, true);
  assert.equal(out.fields.plusWillRenew, false);
});

test('pausa agendada mantém ativo até vencer, sem renovar', () => {
  const r = RC.plusStateFromEvent({
    type: 'SUBSCRIPTION_PAUSED',
    app_user_id: 'uid1',
    entitlement_ids: ['peregrino_plus'],
    product_id: 'plus_monthly',
    expiration_at_ms: future,
  });
  assert.equal(r.fields.plusActive, true);
  assert.equal(r.fields.plusWillRenew, false);
});

test('compra de teste (sandbox) não liga Plus, a não ser liberada', () => {
  const ev = {
    type: 'INITIAL_PURCHASE',
    environment: 'SANDBOX',
    app_user_id: 'u1',
    entitlement_ids: [RC.ENTITLEMENT_ID],
    product_id: 'plus_monthly',
    expiration_at_ms: future,
  };
  assert.equal(RC.plusStateFromEvent(ev), null);
  assert.equal(RC.plusStateFromEvent(ev, { allowSandbox: true }).fields.plusActive, true);
});

test('reembolso desfeito e acesso temporário ligam o Plus', () => {
  for (const type of ['REFUND_REVERSED', 'TEMPORARY_ENTITLEMENT_GRANT']) {
    const out = RC.plusStateFromEvent({
      type,
      app_user_id: 'u1',
      entitlement_ids: [RC.ENTITLEMENT_ID],
      product_id: 'plus_monthly',
      expiration_at_ms: future,
    });
    assert.equal(out.fields.plusActive, true, type);
  }
});

test('transferência sem data: pergunta ao RevenueCat e liga o destino', async () => {
  const ev = {
    type: 'TRANSFER',
    transferred_from: ['orig'],
    transferred_to: ['dest'],
    app_user_id: 'dest',
  };
  const base = RC.plusStateFromEvent(ev);
  assert.equal(base.fields, null); // sem perguntar, ninguém liga
  const asked = [];
  const rc = {
    async plusInfo(uid) {
      asked.push(uid);
      return { active: true, willRenew: true, inTrial: false, productId: 'plus_annual', expiresAt: iso(future) };
    },
  };
  const out = await RC.withTransferLookup(base, ev, rc);
  assert.deepEqual(asked, ['dest']);
  assert.equal(out.fields.plusActive, true);
  assert.equal(out.fields.plusProductId, 'plus_annual');
  assert.equal(out.also[0].uid, 'orig'); // a origem continua desligando

  const off = await RC.withTransferLookup(base, ev, { plusInfo: async () => ({ active: false }) });
  assert.equal(off.fields, null);
  const down = await RC.withTransferLookup(base, ev, {
    plusInfo: async () => {
      throw new Error('fora do ar');
    },
  });
  assert.equal(down.fields, null);
  // Outros eventos não perguntam.
  const buy = RC.plusStateFromEvent({ type: 'EXPIRATION', app_user_id: 'u', entitlement_ids: [RC.ENTITLEMENT_ID] });
  assert.equal(await RC.withTransferLookup(buy, { type: 'EXPIRATION' }, rc), buy);
  assert.equal(asked.length, 1);
});

// ---- Pioneiro vitalício (compra única) ----

test('vitalício: Plus sem data de fim, sem renovar', () => {
  const out = RC.plusStateFromEvent({
    type: 'NON_RENEWING_PURCHASE',
    app_user_id: 'uid1',
    product_id: 'plus_pioneer_lifetime',
    entitlement_ids: ['peregrino_plus'],
  });
  assert.equal(out.fields.plusActive, true);
  assert.equal(out.fields.plusExpiresAt, null);
  assert.equal(out.fields.plusWillRenew, false);
  assert.equal(out.fields.plusProductId, 'plus_pioneer_lifetime');
});

test('vitalício reembolsado (CANCELLATION sem data de fim) desliga', () => {
  const out = RC.plusStateFromEvent({
    type: 'CANCELLATION',
    app_user_id: 'uid1',
    product_id: 'plus_pioneer_lifetime',
    entitlement_ids: ['peregrino_plus'],
    cancel_reason: 'CUSTOMER_SUPPORT',
  });
  assert.equal(out.fields.plusActive, false);
});

test('vitalício conta a vaga na compra; o anual antigo segue reconhecido', () => {
  const slot = RC.pioneerSlotFromEvent({
    type: 'NON_RENEWING_PURCHASE',
    app_user_id: 'uid1',
    product_id: 'plus_pioneer_lifetime',
    environment: 'PRODUCTION',
  });
  assert.deepEqual(slot, { uid: 'uid1', from: [] });
  assert.equal(RC.isPioneerProduct('plus_founder_annual:annual'), true);
  assert.equal(RC.isPioneerProduct('plus_annual'), false);
});

// ---- Mensal + Pioneiro na mesma conta ----

test('mensal vence depois do Pioneiro: o RevenueCat mantém o Plus vitalício', async () => {
  const lifetimeInfo = {
    active: true,
    willRenew: false,
    inTrial: false,
    productId: 'plus_pioneer_lifetime',
    expiresAt: null,
  };
  const asked = [];
  const rc = {
    async plusInfo(uid) {
      asked.push(uid);
      return lifetimeInfo;
    },
  };
  const ent = { app_user_id: 'u1', entitlement_ids: [RC.ENTITLEMENT_ID], product_id: 'plus_monthly' };

  const expire = { ...ent, type: 'EXPIRATION', expiration_at_ms: Date.now() - 1000 };
  const off = RC.plusStateFromEvent(expire);
  assert.equal(off.fields.plusActive, false); // o evento sozinho desligaria
  const kept = await RC.withAccountLookup(off, expire, rc);
  assert.equal(kept.fields.plusActive, true);
  assert.equal(kept.fields.plusExpiresAt, null);
  assert.equal(kept.fields.plusWillRenew, false);
  assert.equal(kept.fields.plusProductId, 'plus_pioneer_lifetime');

  // Cancelar o mensal não troca o produto gravado (o selo de Pioneiro fica).
  const cancel = { ...ent, type: 'CANCELLATION', expiration_at_ms: Date.now() + 86400000 };
  const c = await RC.withAccountLookup(RC.plusStateFromEvent(cancel), cancel, rc);
  assert.equal(c.fields.plusProductId, 'plus_pioneer_lifetime');
  assert.equal(c.fields.plusExpiresAt, null);
  assert.deepEqual(asked, ['u1', 'u1']);
});

test('consulta da conta só mantém ou liga: inativo ou fora do ar fica o evento', async () => {
  const ev = {
    type: 'EXPIRATION',
    app_user_id: 'u1',
    entitlement_ids: [RC.ENTITLEMENT_ID],
    product_id: 'plus_monthly',
    expiration_at_ms: Date.now() - 1000,
  };
  const base = RC.plusStateFromEvent(ev);
  const inactive = await RC.withAccountLookup(base, ev, { plusInfo: async () => ({ active: false }) });
  assert.equal(inactive, base);
  const down = await RC.withAccountLookup(base, ev, {
    plusInfo: async () => {
      throw new Error('fora do ar');
    },
  });
  assert.equal(down, base);
  assert.equal(await RC.withAccountLookup(base, ev, null), base);
});

test('consulta da conta pula vitalício, apoio e transferência', async () => {
  let asked = 0;
  const rc = {
    async plusInfo() {
      asked += 1;
      return { active: false };
    },
  };
  const buy = {
    type: 'NON_RENEWING_PURCHASE',
    app_user_id: 'u1',
    product_id: 'plus_pioneer_lifetime',
    entitlement_ids: [RC.ENTITLEMENT_ID],
  };
  const s1 = RC.plusStateFromEvent(buy);
  assert.equal(await RC.withAccountLookup(s1, buy, rc), s1);
  const tip = { type: 'NON_RENEWING_PURCHASE', app_user_id: 'u1', product_id: 'apoio_10' };
  const s2 = RC.plusStateFromEvent(tip);
  assert.equal(await RC.withAccountLookup(s2, tip, rc), s2);
  const tr = { type: 'TRANSFER', app_user_id: 'd', transferred_to: ['d'], transferred_from: ['o'] };
  const s3 = RC.plusStateFromEvent(tr);
  assert.equal(await RC.withAccountLookup(s3, tr, rc), s3);
  assert.equal(asked, 0);
});

test('pioneerCapAlert: near from 180, over above 200', () => {
  const { pioneerCapAlert } = require('./revenuecat');
  assert.equal(pioneerCapAlert(null), null);
  assert.equal(pioneerCapAlert(179), null);
  assert.equal(pioneerCapAlert(180), 'near');
  assert.equal(pioneerCapAlert(200), 'near');
  assert.equal(pioneerCapAlert(201), 'over');
});

test('app_user_id que não é uid não grava e não derruba o webhook', async () => {
  const base = {
    type: 'INITIAL_PURCHASE',
    entitlement_ids: ['peregrino_plus'],
    product_id: 'plus_annual',
    expiration_at_ms: future,
    environment: 'PRODUCTION',
  };
  assert.equal(RC.validUid('AbC_09-z'), 'AbC_09-z');
  assert.equal(RC.validUid('k3JxQ9yZ0pW2mN8vB5tR7cL1dF4a'), 'k3JxQ9yZ0pW2mN8vB5tR7cL1dF4a');
  for (const bad of ['a/b', 'users/x/server/revenuecat', '$RCAnonymousID:9', '', ' ', 'x'.repeat(129), 'a.b']) {
    assert.equal(RC.validUid(bad), '', bad);
    assert.equal(RC.plusStateFromEvent({ ...base, app_user_id: bad }), null, bad);
  }
  // Pioneiro com id ruim também não ocupa vaga.
  assert.equal(
    RC.pioneerSlotFromEvent({ ...base, type: 'NON_RENEWING_PURCHASE', product_id: 'plus_pioneer_lifetime', app_user_id: 'a/b' }),
    null,
  );
  // Origem de transferência com id ruim fica de fora.
  const t = RC.plusStateFromEvent({
    ...base,
    type: 'TRANSFER',
    transferred_to: ['dest'],
    transferred_from: ['x/y', 'orig'],
  });
  assert.deepEqual(t.also.map((a) => a.uid), ['orig']);
  assert.equal(RC.badAppUserId({ app_user_id: 'a/b' }), 'a/b');
  assert.equal(RC.badAppUserId({ app_user_id: '$RCAnonymousID:9' }), null);
  assert.equal(RC.badAppUserId({ app_user_id: 'ok' }), null);

  // applyEvent: nada a gravar (o handler responde 200 "ignored"), só o aviso.
  const warned = [];
  const db = { doc: () => { throw new Error('não devia tocar no Firestore'); } };
  const out = await RC.applyEvent(db, { ...base, app_user_id: 'users/x/y' }, {
    logger: { warn: (...a) => warned.push(a) },
  });
  assert.equal(out, null);
  assert.equal(warned.length, 1);
});

test('withFamilyTrial: promotional seat in a family on trial keeps plusInTrial', async () => {
  const R = require('./revenuecat');
  const docs = {
    'families/dono': { ownerUid: 'dono', active: true, inTrial: true, memberIds: ['m1'] },
  };
  const db = {
    doc: (p) => ({ get: async () => ({ exists: p in docs, data: () => docs[p], get: (k) => docs[p]?.[k] }) }),
    collection: (name) => ({
      where: (f, op, v) => ({
        limit: () => ({
          get: async () => {
            const hits = Object.entries(docs).filter(([k, d]) => k.startsWith(`${name}/`) && (d[f] || []).includes(v));
            return { empty: !hits.length, docs: hits.map(([k, d]) => ({ id: k.split('/')[1], data: () => d, ref: { path: k } })) };
          },
        }),
      }),
    }),
  };
  const state = { uid: 'm1', fields: { plusActive: true, plusInTrial: false, plusProductId: 'rc_promo_x' } };
  const out = await R.withFamilyTrial(db, state, { store: 'PROMOTIONAL' });
  assert.equal(out.fields.plusInTrial, true);
  // Assinatura própria: não mexe.
  const own = { uid: 'm1', fields: { plusActive: true, plusInTrial: false, plusProductId: 'plus_annual' } };
  assert.equal((await R.withFamilyTrial(db, own, { store: 'PLAY_STORE' })).fields.plusInTrial, false);
});
