/**
 * Assinaturas: saúde do webhook RevenueCat e contagem de Plus por origem.
 */
import { getFunctions, httpsCallable } from 'firebase/functions';
import { app } from './firebase.js';
import { getRole } from './roles.js';
import { escapeHtml } from './ui.js';
import { pioneerCardHtml } from './pioneer-card.js';

const moderateUser = httpsCallable(getFunctions(app, 'us-central1'), 'moderateUser');
const DAY_MS = 24 * 3600 * 1000;

function ago(iso) {
  if (!iso) return 'nunca';
  const ms = Date.now() - Date.parse(iso);
  if (ms < 3600 * 1000) return `há ${Math.max(1, Math.round(ms / 60000))} min`;
  if (ms < DAY_MS) return `há ${Math.round(ms / 3600000)} h`;
  return `há ${Math.round(ms / DAY_MS)} dia(s)`;
}

function card(title, body, tone = '') {
  return `<section class="db-card ${tone}"><header><h3>${title}</h3></header>${body}</section>`;
}

const RC_EVENT_LABEL = {
  INITIAL_PURCHASE: { label: 'Nova assinatura', hint: 'Alguém assinou pela primeira vez (ou começou teste).' },
  RENEWAL: { label: 'Renovação', hint: 'Assinatura renovou e foi cobrada de novo.' },
  CANCELLATION: { label: 'Cancelamento', hint: 'Desligou a renovação automática. Plus segue até o fim do período já pago.' },
  UNCANCELLATION: { label: 'Voltou atrás', hint: 'Religou a renovação depois de cancelar.' },
  EXPIRATION: { label: 'Expirou', hint: 'Período acabou sem renovar: Plus foi desligado.' },
  BILLING_ISSUE: { label: 'Problema no pagamento', hint: 'Cobrança falhou; a loja vai tentar de novo.' },
  PRODUCT_CHANGE: { label: 'Troca de plano', hint: 'Mudou de plano (ex.: mensal para anual).' },
  NON_RENEWING_PURCHASE: { label: 'Compra única', hint: 'Compra sem renovação (ex.: vitalício).' },
  SUBSCRIPTION_PAUSED: { label: 'Pausada', hint: 'Assinatura pausada na Play Store.' },
  TRANSFER: { label: 'Transferência', hint: 'Compra passou de uma conta para outra.' },
  TEST: { label: 'Teste', hint: 'Evento de teste enviado pelo painel do RevenueCat.' },
};
const RC_STORE_LABEL = { PLAY_STORE: 'Play Store', APP_STORE: 'App Store', STRIPE: 'Stripe', PROMOTIONAL: 'promocional' };

/**
 * Saúde do webhook RevenueCat. O carimbo (`ops/revenuecat`) só existe depois
 * do deploy que o grava; até lá, sem entregas registradas.
 */
function webhookParts(ops) {
  const w = ops.webhook || {};
  const p = ops.plus || {};
  const okMs = w.lastOkAt ? Date.parse(w.lastOkAt) : 0;
  const newer = (iso) => iso && Date.parse(iso) > okMs;
  let tone = 'ok';
  let verdict = 'Entregando normalmente.';
  if (newer(w.lastUnauthorizedAt)) {
    tone = 'bad';
    verdict = 'Última entrega recusada: o Authorization header do RevenueCat não bate com o segredo.';
  } else if (newer(w.lastErrorAt)) {
    tone = 'bad';
    verdict = `Última entrega falhou ao gravar: ${escapeHtml(w.lastError || 'erro')}.`;
  } else if (!w.received) {
    tone = p.total ? 'warn' : '';
    verdict = 'Nenhuma entrega registrada ainda. Use "Send test event" no RevenueCat para conferir.';
  } else if (p.viaWebhook && Date.now() - okMs > 35 * DAY_MS) {
    tone = 'warn';
    verdict = 'Mais de 35 dias sem evento com assinantes ativos: renovações deveriam ter chegado.';
  }
  const viaStore = p.viaWebhook || 0;
  const manual = p.manual || 0;
  const row = (label, hint, value) =>
    `<li><span>${label}<br><small class="db-hint">${hint}</small></span><strong>${value}</strong></li>`;
  const typeInfo = RC_EVENT_LABEL[w.lastType] || null;
  const envLabel = w.lastEnv === 'PRODUCTION' ? 'real' : w.lastEnv === 'SANDBOX' ? 'teste' : '';
  const storeLabel = RC_STORE_LABEL[w.lastStore] || (w.lastStore ? w.lastStore.toLowerCase() : '');
  const lastDetail = [typeInfo ? typeInfo.label : w.lastType, envLabel, storeLabel].filter(Boolean).join(' · ');
  const subs = `
    <ul class="db-list">
      ${row('Plus ativos (total)', 'Todo mundo com Plus ligado neste momento, qualquer origem.', p.total || 0)}
      ${row('Pagos pela loja', 'Plus vindo de compra na Play Store / App Store (via RevenueCat).', viaStore)}
      ${row('Ligados à mão', 'Plus dado fora da loja: cortesia, presente, indicação, Advento ou painel. Não gera receita.', manual)}
      ${p.trial ? row('Em período de teste', 'Ainda não pagaram; viram pagantes se não cancelarem antes do fim do teste.', p.trial) : ''}
    </ul>`;
  const events = `
    <ul class="db-list">
      ${row('Último aviso recebido', typeInfo ? escapeHtml(typeInfo.hint) : 'Tipo do evento que o RevenueCat mandou por último.', `${escapeHtml(ago(w.lastOkAt))}${lastDetail ? `<br><small>${escapeHtml(lastDetail)}</small>` : ''}`)}
      ${row('Último aviso de compra real', 'Ignora eventos de teste (sandbox). Se ficar velho demais com pagantes ativos, algo travou.', escapeHtml(ago(w.lastProductionAt)))}
      ${row('Avisos recebidos (total)', 'Contador desde que o registro começou, inclui testes e recusados.', w.received || 0)}
      ${w.lastUnauthorizedAt ? row('Último aviso recusado', 'Segredo do Authorization header não bateu.', escapeHtml(ago(w.lastUnauthorizedAt))) : ''}
      ${w.lastErrorAt ? row('Última falha ao gravar', escapeHtml(w.lastError || 'erro'), escapeHtml(ago(w.lastErrorAt))) : ''}
    </ul>`;
  return { tone, verdict, subs, events };
}


export async function renderRevenuePage(root) {
  if (getRole() !== 'admin') {
    root.innerHTML = '<div class="card"><p>Só administradores.</p></div>';
    return;
  }
  root.innerHTML = `<div class="ez-page wide"><div class="ez-skeleton">Carregando…</div></div>`;
  let ops = null;
  try {
    ops = (await moderateUser({ action: 'ops' })).data;
  } catch (e) {
    console.warn(e);
  }
  const hero = `
    <header class="ez-hero">
      <div>
        <h1>Assinaturas</h1>
        <p class="ez-lead">Plus ativos e avisos do RevenueCat</p>
      </div>
      <div class="ez-hero-actions">
        <button type="button" class="btn btn-secondary" id="rev-reload">Atualizar</button>
      </div>
    </header>`;
  if (!ops) {
    root.innerHTML = `<div class="ez-page wide">${hero}${card('Sem dados', '<p class="db-lead">Não consegui ler (a função <code>moderateUser</code> precisa do deploy novo).</p>', 'bad')}</div>`;
  } else {
    const { tone, verdict, subs, events } = webhookParts(ops);
    const pioneer = await pioneerCardHtml();
    root.innerHTML = `
      <div class="ez-page wide">
        ${hero}
        <section class="db-card ${tone} wide">
          <header><h3>Estado</h3></header>
          <p class="db-lead">${verdict}</p>
          <p class="db-hint">O RevenueCat avisa o servidor a cada compra, renovação, cancelamento ou expiração. Aqui você vê se esses avisos chegam e quantos Plus existem hoje.</p>
        </section>
        <div class="db-grid rev-grid">
          ${card('Assinantes agora', '<p class="db-why">Quantas contas têm Plus hoje, separadas por origem (loja, presente, à mão).</p>' + subs)}
          ${card('Avisos do RevenueCat', '<p class="db-why">Últimos avisos de compra, renovação e cancelamento que chegaram ao servidor.</p>' + events)}
          ${pioneer}
        </div>
      </div>`;
  }
  root.querySelector('#rev-reload')?.addEventListener('click', () => renderRevenuePage(root));
}
