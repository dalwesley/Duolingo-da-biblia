'use strict';

/**
 * RevenueCat → Firestore: o registro no servidor do Peregrino+.
 *
 * O app continua lendo o entitlement do SDK no aparelho (é ele que abre
 * os recursos). Isto aqui é a cópia no servidor para o que o aparelho
 * sozinho não resolve: Família (várias contas), bolsa pastoral no admin
 * e auditoria. Sem esta cópia, `supporter` era gravado pelo cliente —
 * qualquer um podia se dar o selo mexendo no próprio doc.
 *
 * A função HTTP só liga quando o segredo estiver configurado:
 *   firebase functions:config:set revenuecat.auth="Bearer <segredo>"
 * (ou a variável REVENUECAT_WEBHOOK_AUTH no ambiente da função).
 * Sem segredo, responde 503 e não grava nada.
 */

const { FieldValue } = require('firebase-admin/firestore');
const fnLogger = require('firebase-functions/logger');

/**
 * `app_user_id` vira caminho do Firestore (`users/{uid}`): o app faz
 * `Purchases.logIn` com o uid do Firebase (28 letras e números), mas o id
 * vem do aparelho e pode ser qualquer texto ("a/b/c" apontava para outro
 * doc; "a/b" derrubava o webhook com 500 e o RevenueCat reenviava sem fim).
 * Só letras, números, _ e -, até 128. Anônimo do RevenueCat
 * ("$RCAnonymousID:...") não passa (o $). Devolve o uid limpo ou ''.
 */
const UID_RE = /^[A-Za-z0-9_-]{1,128}$/;
function validUid(v) {
  const s = String(v ?? '').trim();
  return UID_RE.test(s) ? s : '';
}

/** Id do evento que não serve como uid (nem anônimo): vale um aviso no log. */
function badAppUserId(event) {
  if (!event || typeof event !== 'object') return null;
  const ids = [event.app_user_id, ...(Array.isArray(event.transferred_to) ? event.transferred_to : [])];
  for (const raw of ids) {
    const s = String(raw ?? '').trim();
    if (s && !s.startsWith('$RCAnonymousID') && !validUid(s)) return s.slice(0, 80);
  }
  return null;
}

const ENTITLEMENT_ID = 'peregrino_plus';
const SUPPORT_PREFIX = 'apoio';

/// Pioneiro: vitalício de lançamento (compra única, sem teste), as
/// primeiras 200 vagas. A vaga conta na compra. `plus_founder_annual` era
/// o anual de lançamento antigo (só testadores): continua reconhecido
/// para o selo, e a conversão do teste dele ainda conta vaga.
const PIONEER_PRODUCT_ID = 'plus_pioneer_lifetime';
const PIONEER_LEGACY_IDS = ['plus_founder_annual'];
const PIONEER_CAP = 200;
const PIONEER_SLOT_TYPES = new Set([
  'NON_RENEWING_PURCHASE',
  'INITIAL_PURCHASE',
  'RENEWAL',
  'PRODUCT_CHANGE',
  'TRANSFER',
]);

const ACTIVATE = new Set([
  'INITIAL_PURCHASE',
  'RENEWAL',
  'PRODUCT_CHANGE',
  'UNCANCELLATION',
  'SUBSCRIPTION_EXTENDED',
  // Reembolso desfeito: o acesso volta.
  'REFUND_REVERSED',
  // Loja fora do ar: o RevenueCat concede o acesso por um tempo curto.
  'TEMPORARY_ENTITLEMENT_GRANT',
]);
// Pausa (Play) é agendada para o fim do período: o acesso vai até lá,
// e a loja manda EXPIRATION quando a pausa começar de fato.
const STILL_ACTIVE = new Set(['CANCELLATION', 'SUBSCRIPTION_PAUSED']);
const DEACTIVATE = new Set(['EXPIRATION']);

/**
 * Estado Plus a gravar para um evento, ou null se o evento não muda nada.
 * Pura para testar: recebe o `event` do webhook e devolve {uid, fields}.
 * Não conhece SKU/preço: decide pelo entitlement, não pelo produto.
 */
function plusStateFromEvent(event, { allowSandbox = false } = {}) {
  if (!event || typeof event !== 'object') return null;
  // Compra de teste (licença do Play, TestFlight) não liga Plus de
  // verdade no banco de produção (passe de trilha, aceno, regras).
  if (!allowSandbox && String(event.environment || '') === 'SANDBOX') {
    return null;
  }
  const type = String(event.type || '');
  // TRANSFER: quem recebe é o destino — a origem pode ser anônima.
  let uid = validUid(event.app_user_id);
  if (type === 'TRANSFER' && Array.isArray(event.transferred_to)) {
    uid = validUid(event.transferred_to[0]);
  }
  if (!uid) return null;
  // Sem a lista de entitlements não dá para saber se o evento é do Plus:
  // ausência não liga nada (antes contava como Plus).
  const entitlements = Array.isArray(event.entitlement_ids)
    ? event.entitlement_ids
    : Array.isArray(event.entitlement_id)
      ? event.entitlement_id
      : typeof event.entitlement_id === 'string'
        ? [event.entitlement_id]
        : null;
  const hasEntitlement =
    entitlements != null && entitlements.includes(ENTITLEMENT_ID);
  const product = String(event.product_id || '');

  const expiresMs =
    typeof event.expiration_at_ms === 'number' ? event.expiration_at_ms : null;

  // Compra única: apoio avulso (só o selo) ou o Pioneiro vitalício
  // (Plus sem data de fim).
  if (type === 'NON_RENEWING_PURCHASE') {
    if (product.startsWith(SUPPORT_PREFIX)) return { uid, fields: { supporter: true } };
    if (!hasEntitlement) return null;
    return {
      uid,
      fields: {
        plusProductId: product || null,
        plusExpiresAt: expiresMs ? new Date(expiresMs).toISOString() : null,
        plusSource: 'revenuecat',
        plusActive: true,
        plusWillRenew: false,
        plusInTrial: false,
      },
    };
  }
  const expiresAt = expiresMs ? new Date(expiresMs).toISOString() : null;
  // Teste grátis: o passe de trilha exige Plus pago. plusInTrial trava
  // a create em firestore.rules — quem inicia o teste e cancela não
  // doa trilhas Plus nos 14 dias (nem 2 se atravessar o mês).
  const inTrial = String(event.period_type || '') === 'TRIAL';
  const base = {
    plusProductId: product || null,
    plusExpiresAt: expiresAt,
    plusSource: 'revenuecat',
  };

  // Assinatura mudou de conta (compra anônima que ganhou login, troca
  // de usuário da loja): o Plus morre na origem, que vem em `also` para
  // a função gravar junto. No destino só nasce se ainda vale — restaurar
  // recibo vencido ou de apoio não dá Plus. Vitalício vem sem data de fim:
  // o destino é lido no RevenueCat ([withTransferLookup]).
  // Sem nada a ligar no destino, `fields` é null e só a origem é gravada.
  if (type === 'TRANSFER') {
    const from = Array.isArray(event.transferred_from)
      ? event.transferred_from.map(validUid).filter((u) => u && u !== uid)
      : [];
    let fields = null;
    if (product.startsWith(SUPPORT_PREFIX)) {
      fields = { supporter: true };
    } else if (hasEntitlement && expiresMs != null && expiresMs > Date.now()) {
      fields = {
        ...base,
        plusActive: true,
        plusWillRenew: true,
        plusInTrial: inTrial,
      };
    }
    if (!fields && from.length === 0) return null;
    return {
      uid,
      fields,
      also: from.map((u) => ({
        uid: u,
        fields: {
          plusActive: false,
          plusWillRenew: false,
          plusInTrial: false,
        },
      })),
    };
  }

  if (!hasEntitlement) return null;
  // Cobrança falhou mas a loja ainda concede o entitlement (graça da
  // loja): no aparelho a pessoa continua Plus, então o servidor também.
  if (type === 'BILLING_ISSUE') {
    return {
      uid,
      fields: {
        ...base,
        plusActive: true,
        plusWillRenew: false,
        plusInTrial: inTrial,
      },
    };
  }
  if (ACTIVATE.has(type)) {
    return {
      uid,
      fields: {
        ...base,
        plusActive: true,
        plusWillRenew: true,
        plusInTrial: inTrial,
      },
    };
  }
  // Compra única sem data de fim (vitalício) só é cancelada por
  // reembolso: o acesso acaba na hora.
  if (type === 'CANCELLATION' && expiresMs == null) {
    return {
      uid,
      fields: {
        ...base,
        plusActive: false,
        plusWillRenew: false,
        plusInTrial: false,
      },
    };
  }
  if (STILL_ACTIVE.has(type)) {
    // Cancelou ≠ acabou: o acesso vai até a data de fim.
    const active =
      expiresAt == null || expiresAt > new Date().toISOString();
    return {
      uid,
      fields: {
        ...base,
        plusActive: active,
        plusWillRenew: false,
        // Sem acesso, não há trial; com acesso, o period_type do evento.
        plusInTrial: active && inTrial,
      },
    };
  }
  if (DEACTIVATE.has(type)) {
    return {
      uid,
      fields: {
        ...base,
        plusActive: false,
        plusWillRenew: false,
        plusInTrial: false,
      },
    };
  }
  return null;
}

function isPioneerProduct(id) {
  const product = String(id || '').split(':')[0];
  return product === PIONEER_PRODUCT_ID || PIONEER_LEGACY_IDS.includes(product);
}

/**
 * Esta compra ocupa uma vaga de Pioneiro? Null se não.
 * Sandbox não conta. O vitalício conta na compra (NON_RENEWING_PURCHASE).
 * No anual antigo, começo de teste não conta: a vaga vem na conversão
 * do teste (RENEWAL com `is_trial_conversion`). Outras renovações,
 * cancelamento e expiração não contam.
 * TRANSFER de uma conta que já ocupou vaga herda (`from`), sem somar;
 * TRANSFER ainda no teste só herda (`inheritOnly`), a conversão soma depois.
 */
function pioneerSlotFromEvent(event) {
  if (!event || typeof event !== 'object') return null;
  if (String(event.environment || '') === 'SANDBOX') return null;
  const type = String(event.type || '');
  if (!PIONEER_SLOT_TYPES.has(type)) return null;
  // Troca de plano conta só quando o destino é o Pioneiro: sair dele
  // (Pioneiro → mensal) não ocupa vaga.
  const pioneer =
    type === 'PRODUCT_CHANGE'
      ? isPioneerProduct(event.new_product_id)
      : isPioneerProduct(event.product_id);
  if (!pioneer) return null;
  const inTrial = String(event.period_type || '') === 'TRIAL';
  if (type === 'RENEWAL' && event.is_trial_conversion !== true) return null;
  if ((type === 'INITIAL_PURCHASE' || type === 'PRODUCT_CHANGE') && inTrial) {
    return null;
  }
  let uid = validUid(event.app_user_id);
  if (type === 'TRANSFER' && Array.isArray(event.transferred_to)) {
    uid = validUid(event.transferred_to[0]);
  }
  if (!uid) return null;
  const from =
    type === 'TRANSFER' && Array.isArray(event.transferred_from)
      ? event.transferred_from.map(validUid).filter((u) => u && u !== uid)
      : [];
  return type === 'TRANSFER' && inTrial
    ? { uid, from, inheritOnly: true }
    : { uid, from };
}

/**
 * O que fazer com a vaga, dados os docs já lidos.
 * `skip`: esta conta já contou. `inherit`: a origem já contou, a vaga
 * só muda de conta. `increment`: primeiro pagamento, soma 1.
 * `inheritOnly` (transferência ainda no teste) nunca soma.
 */
function pioneerClaimDecision({ alreadyCounted, sourceCounted, count, inheritOnly }) {
  if (alreadyCounted) return { action: 'skip' };
  if (sourceCounted) return { action: 'inherit' };
  if (inheritOnly) return { action: 'skip' };
  const next = (typeof count === 'number' && count > 0 ? count : 0) + 1;
  return { action: 'increment', count: next };
}

/** O header Authorization bate com o segredo configurado? */
function authorized(header, secret) {
  if (!secret) return false;
  if (typeof header !== 'string' || !header) return false;
  const bare = secret.startsWith('Bearer ') ? secret.slice(7) : secret;
  // O RevenueCat manda o header como foi digitado no painel: com ou sem
  // "Bearer ". Comparação simples: o segredo é longo e o endpoint só grava
  // 3 campos.
  return header === `Bearer ${bare}` || header === bare;
}

// ---- Gravação no Firestore (o handler em index.js só confere e chama) ----

/// Lápide da conta excluída (account.js grava antes de apagar o perfil):
/// evento atrasado do RevenueCat não recria `users/{uid}` de quem saiu.
/// O uid do Firebase não volta — entrar de novo cria outro.
const TOMBSTONES = 'deletedAccounts';

/**
 * Grava o estado Plus só se o evento não for mais velho que o último
 * aplicado: a RevenueCat pode entregar fora de ordem (reenvio de falha),
 * e uma EXPIRATION atrasada não pode desligar quem já renovou.
 * A marca fica em `users/{uid}/server/revenuecat`, fora do alcance do
 * cliente (sem regra = negado) e apagada junto com a conta.
 * Só evento de assinatura (mexe em `plusActive`) lê e carimba a marca:
 * o selo do apoio avulso não pode fazer uma EXPIRATION reenviada parecer
 * velha. `mustExist`: só grava em doc que já existe (origem do TRANSFER).
 * Devolve 'stale' (evento velho), 'gone' (conta excluída / doc ausente)
 * ou null quando gravou.
 */
/**
 * Detalhes da assinatura (plano, fim, teste, renovação, origem, cortesia):
 * só em `plusState/{uid}` (servidor e painel). O perfil público
 * (`users/{uid}`, que qualquer conta lê) guarda só o selo: `plusActive` e
 * `plusPioneer`. Até o minBuild passar da 1.1.2, o app antigo lê o
 * Pioneiro por `plusProductId`: fica público só quando é o do Pioneiro.
 */
const PLUS_STATE = 'plusState';
const PRIVATE_PLUS_FIELDS = [
  'plusProductId',
  'plusExpiresAt',
  'plusWillRenew',
  'plusInTrial',
  'plusManual',
  'plusSource',
  'plusUpdatedAt',
  // Espelho do RevenueCat falhou: a próxima passada de hora em hora
  // (expireManualPlus) lê o estado real de novo.
  'plusRecheck',
  // Revogar (saiu da família) ou devolver promocional falhou no RevenueCat:
  // family.repairPending tenta de novo.
  'plusRevokePending',
  'plusRestorePending',
];

/**
 * Separa [fields] em { pub, priv }. Campo privado que vem em [fields] sai
 * do público ([deleteValue], o FieldValue.delete()).
 */
function splitPlus(fields, deleteValue) {
  const pub = {};
  const priv = {};
  for (const [k, v] of Object.entries(fields || {})) {
    if (PRIVATE_PLUS_FIELDS.includes(k)) {
      priv[k] = v;
      pub[k] = deleteValue;
    } else {
      pub[k] = v;
    }
  }
  if (Object.prototype.hasOwnProperty.call(fields || {}, 'plusProductId')) {
    const pioneer = typeof fields.plusProductId === 'string' && isPioneerProduct(fields.plusProductId);
    pub.plusPioneer = pioneer;
    if (pioneer) pub.plusProductId = fields.plusProductId;
  }
  return { pub, priv };
}

/** Estado Plus completo de [uid]: o público com o privado por cima. */
async function plusOf(db, uid, publicData) {
  const pub = publicData === undefined ? (await db.doc(`users/${uid}`).get()).data() || {} : publicData || {};
  const priv = (await db.doc(`${PLUS_STATE}/${uid}`).get()).data() || {};
  return { ...pub, ...priv };
}

async function writePlusState(db, uid, fields, event, { mustExist = false } = {}) {
  const userRef = db.doc(`users/${uid}`);
  const markRef = db.doc(`users/${uid}/server/revenuecat`);
  const tombRef = db.doc(`${TOMBSTONES}/${uid}`);
  const subscription = Object.prototype.hasOwnProperty.call(fields, 'plusActive');
  const at =
    subscription && event && typeof event.event_timestamp_ms === 'number'
      ? event.event_timestamp_ms
      : null;
  return db.runTransaction(async (tx) => {
    const tomb = await tx.get(tombRef);
    if (tomb.exists) return 'gone';
    if (mustExist) {
      const user = await tx.get(userRef);
      if (!user.exists) return 'gone';
    }
    if (subscription) {
      const mark = await tx.get(markRef);
      const last = mark.exists ? mark.get('lastEventAtMs') : undefined;
      if (at != null && typeof last === 'number' && at < last) return 'stale';
    }
    const { pub, priv } = splitPlus(
      { ...fields, plusUpdatedAt: FieldValue.serverTimestamp() },
      FieldValue.delete(),
    );
    tx.set(userRef, pub, { merge: true });
    tx.set(db.doc(`${PLUS_STATE}/${uid}`), priv, { merge: true });
    if (at != null) {
      tx.set(markRef, { lastEventAtMs: at, lastEventType: String(event.type || '') });
    }
    return null;
  });
}

/**
 * Primeiro pagamento do Pioneiro soma 1 em `stats/pioneer`. A mesma conta
 * não soma de novo. Transferência de quem já contou só marca o destino.
 * Conta excluída não ganha marca nem vaga.
 */
async function claimPioneerSlot(db, slot) {
  const userRef = db.doc(`users/${slot.uid}`);
  const tombRef = db.doc(`${TOMBSTONES}/${slot.uid}`);
  const statRef = db.doc('stats/pioneer');
  const sourceRefs = (slot.from || []).map((uid) => db.doc(`users/${uid}`));
  return db.runTransaction(async (tx) => {
    const tomb = await tx.get(tombRef);
    if (tomb.exists) return null;
    const user = await tx.get(userRef);
    const sources = [];
    for (const ref of sourceRefs) sources.push(await tx.get(ref));
    const stat = await tx.get(statRef);
    const decision = pioneerClaimDecision({
      alreadyCounted: user.get('pioneerCounted') === true,
      sourceCounted: sources.some((s) => s.get('pioneerCounted') === true),
      count: stat.get('count'),
      inheritOnly: slot.inheritOnly === true,
    });
    if (decision.action === 'skip') return null;
    tx.set(userRef, { pioneerCounted: true }, { merge: true });
    if (decision.action === 'increment') {
      tx.set(
        statRef,
        {
          count: decision.count,
          cap: PIONEER_CAP,
          updatedAt: FieldValue.serverTimestamp(),
        },
        { merge: true },
      );
      return decision.count;
    }
    return null;
  });
}

/**
 * Aviso das vagas do Pioneiro: o servidor não consegue recusar uma compra
 * da loja, então avisa perto do fim e grita se passar do limite.
 */
function pioneerCapAlert(count, cap = PIONEER_CAP) {
  if (typeof count !== 'number') return null;
  if (count > cap) return 'over';
  if (count >= cap - 20) return 'near';
  return null;
}

/**
 * TRANSFER costuma vir sem entitlement nem data de fim: pergunta ao
 * RevenueCat se o destino tem Plus agora (senão ficava sem Plus no
 * servidor até a próxima renovação, que pode levar um ano). Sem resposta,
 * devolve o estado como veio: a origem desliga mesmo assim e o destino
 * liga na próxima renovação ou no "Restaurar compras".
 */
async function withTransferLookup(state, event, rc) {
  if (
    !rc ||
    !state ||
    state.fields ||
    String((event && event.type) || '') !== 'TRANSFER' ||
    !validUid(state.uid)
  ) {
    return state;
  }
  try {
    const info = await rc.plusInfo(state.uid);
    if (!info.active) return state;
    return {
      ...state,
      fields: {
        plusActive: true,
        plusWillRenew: info.willRenew,
        plusInTrial: info.inTrial,
        plusProductId: info.productId,
        plusExpiresAt: info.expiresAt,
        plusSource: 'revenuecat',
      },
    };
  } catch (_) {
    return state;
  }
}

/**
 * Um evento fala de um produto, não da conta. Quem tem o mensal e compra
 * o Pioneiro recebe depois o CANCELLATION/EXPIRATION do mensal, e o
 * evento sozinho desligaria o Plus (ou trocaria o produto gravado para o
 * mensal, tirando o selo de Pioneiro). Antes de gravar um estado com data
 * de fim ou desligado, pergunta ao RevenueCat o entitlement da conta
 * inteira. Se ele diz ativo, vale o que ele diz. A consulta só pode manter
 * ou ligar o Plus, nunca desligar: se ele diz inativo (ou não responde),
 * fica o estado do evento, como antes.
 * Compra do vitalício (ativo, sem data de fim) não precisa perguntar.
 */
async function withAccountLookup(state, event, rc) {
  if (
    !rc ||
    !state ||
    !state.fields ||
    String((event && event.type) || '') === 'TRANSFER' ||
    !Object.prototype.hasOwnProperty.call(state.fields, 'plusActive')
  ) {
    return state;
  }
  const f = state.fields;
  if (f.plusActive === true && f.plusExpiresAt == null) return state;
  try {
    const info = await rc.plusInfo(state.uid);
    if (!info || !info.active) return state;
    return {
      ...state,
      fields: {
        plusActive: true,
        plusWillRenew: info.willRenew === true,
        plusInTrial: info.inTrial === true,
        plusProductId: info.productId || f.plusProductId || null,
        plusExpiresAt: info.expiresAt == null ? null : info.expiresAt,
        plusSource: 'revenuecat',
      },
    };
  } catch (_) {
    return state;
  }
}

/**
 * Plus promocional da vaga numa família cujo titular está no teste grátis:
 * o evento (e a consulta à conta) dizem "fora do teste", e gravar isso
 * soltava a trava do passe de trilha que mirrorPlus pôs (plusInTrial).
 * Vale o teste da família.
 */
async function withFamilyTrial(db, state, event) {
  const f = state && state.fields;
  if (!f || f.plusActive !== true || f.plusInTrial === true) return state;
  const promo =
    String((event && event.store) || '') === 'PROMOTIONAL' ||
    String(f.plusProductId || '').startsWith('rc_promo');
  if (!promo) return state;
  try {
    // Atrasado: family.js usa este módulo.
    const family = require('./family');
    const trial = await family.familyTrial(db, state.uid, {
      productId: String(f.plusProductId || 'rc_promo'),
    });
    return trial ? { ...state, fields: { ...f, plusInTrial: true } } : state;
  } catch (_) {
    return state;
  }
}

/**
 * Aplica um evento já conferido. Devolve null se o evento não muda nada;
 * senão o resumo para o log.
 */
async function applyEvent(db, event, { rc = null, allowSandbox = false, logger = fnLogger } = {}) {
  // Id que não é uid: nada é gravado e o webhook responde 200 (ignorado),
  // sem reenvio. Só o aviso no log.
  const bad = badAppUserId(event);
  if (bad) {
    logger?.warn?.('revenuecat: app_user_id inválido, evento ignorado', {
      type: event && event.type,
      appUserId: bad,
    });
  }
  let state = plusStateFromEvent(event, { allowSandbox });
  const slot = pioneerSlotFromEvent(event);
  state = await withTransferLookup(state, event, rc);
  state = await withAccountLookup(state, event, rc);
  state = await withFamilyTrial(db, state, event);
  if (!state && !slot) return null;
  let skipped = null;
  if (state && state.fields) {
    skipped = await writePlusState(db, state.uid, state.fields, event);
  }
  // Escritas companheiras (TRANSFER: desligar a conta de origem). Cada
  // origem passa pela mesma marca: evento mais velho que o TRANSFER não
  // a religa, e o TRANSFER atrasado não desliga quem já assinou de novo.
  // Só em doc que já existe: nada de doc-zumbi de conta excluída.
  if (state) {
    for (const extra of state.also || []) {
      await writePlusState(db, extra.uid, extra.fields, event, { mustExist: true });
    }
  }
  const pioneerCount = slot ? await claimPioneerSlot(db, slot) : null;
  return {
    uid: (state && state.uid) || slot.uid,
    pioneer: Boolean(slot),
    pioneerCount,
    pioneerAlert: pioneerCapAlert(pioneerCount),
    skipped,
  };
}

module.exports = {
  applyEvent,
  withFamilyTrial,
  withTransferLookup,
  withAccountLookup,
  TOMBSTONES,
  plusStateFromEvent,
  pioneerSlotFromEvent,
  pioneerClaimDecision,
  pioneerCapAlert,
  authorized,
  ENTITLEMENT_ID,
  PIONEER_PRODUCT_ID,
  PIONEER_CAP,
  isPioneerProduct,
  validUid,
  badAppUserId,
  PLUS_STATE,
  PRIVATE_PLUS_FIELDS,
  splitPlus,
  plusOf,
};
