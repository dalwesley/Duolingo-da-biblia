/**
 * Códigos de Peregrino+ ("Tenho um código" no app): criar o lote, entregar
 * um a um e acompanhar os resgates. Tudo passa por `moderateUser`
 * (functions/plus_codes.js); o painel não lê as coleções direto.
 */
import { getFunctions, httpsCallable } from 'firebase/functions';
import { app } from './firebase.js';
import { getRole } from './roles.js';
import { callableErrorText, confirmAction, escapeHtml, showToast } from './ui.js';

const moderateUser = httpsCallable(getFunctions(app, 'us-central1'), 'moderateUser');
const call = async (action, input = {}) => (await moderateUser({ ...input, action })).data;

const TZ = 'America/Sao_Paulo';
const day = (ms) => (ms ? new Date(ms).toLocaleDateString('pt-BR', { timeZone: TZ }) : '—');
const dayTime = (ms) =>
  ms ? new Date(ms).toLocaleString('pt-BR', { timeZone: TZ, dateStyle: 'short', timeStyle: 'short' }) : '—';

/** Mensagem pronta para o direct. */
export function codeMessage(code, campaign) {
  return [
    `Seu código do Peregrino+: ${code}`,
    '',
    `Ele libera ${campaign.days} dias, sem cartão e sem renovação.`,
    'No app STWAY (Android), atualizado na Play Store, abra o Perfil e toque em "Tenho um código".',
    `Use até ${day(campaign.expiresMs)}.`,
  ].join('\n');
}

export function campaignState(c, now = Date.now()) {
  if (c.cancelled) return 'Cancelada';
  if (now > c.expiresMs) return 'Vencida';
  if (c.redeemed >= c.quantity * c.usesPerCode) return 'Esgotada';
  return 'Aberta';
}

const hero = (title, lead, actions = '') => `
  <header class="ez-hero">
    <div><h1>${title}</h1><p class="ez-lead">${lead}</p></div>
    <div class="ez-hero-actions">${actions}</div>
  </header>`;

const fail = (e) => showToast(callableErrorText(e), 'error');

export async function renderCodesPage(root) {
  if (getRole() !== 'admin') {
    root.innerHTML = '<div class="card"><p>Só administradores.</p></div>';
    return;
  }
  await renderList(root);
}

async function renderList(root) {
  root.innerHTML = '<div class="ez-page wide"><div class="ez-skeleton">Carregando…</div></div>';
  let campaigns = [];
  let error = '';
  try {
    ({ campaigns } = await call('plusCodesList'));
  } catch (e) {
    error = callableErrorText(e);
  }
  const min = new Date().toLocaleDateString('sv-SE', { timeZone: TZ });
  root.innerHTML = `
    <div class="ez-page wide">
      ${hero('Códigos', 'Peregrino+ de presente, resgatado em "Tenho um código" no app')}
      <section class="db-card wide">
        <header><h3>Criar códigos</h3></header>
        <form id="cd-form">
          <div class="ez-form-grid">
            <label class="ez-field"><span class="ez-label">Nome da ação</span>
              <input name="name" required minlength="3" maxlength="80" placeholder="Instagram dez/2026" /></label>
            <label class="ez-field"><span class="ez-label">Dias de Plus</span>
              <select name="days"><option value="7">7 dias</option><option value="30" selected>30 dias</option><option value="90">90 dias</option></select></label>
            <label class="ez-field"><span class="ez-label">Quantos códigos</span>
              <input name="quantity" type="number" required min="1" max="500" value="50" /></label>
            <label class="ez-field"><span class="ez-label">Usos por código</span>
              <input name="usesPerCode" type="number" required min="1" max="1000" value="1" /></label>
            <label class="ez-field"><span class="ez-label">Resgatar até</span>
              <input name="expiresOn" type="date" required min="${min}" /></label>
          </div>
          <p class="ez-hint">1 uso: um código por pessoa. Mais usos: um código só para um grupo ou evento. Cada conta resgata uma vez por ação, e quem já tem Plus não gasta o código. Só funciona no Android, na versão do app que tem o campo novo.</p>
          <button type="submit" class="btn btn-primary">Criar</button>
        </form>
      </section>
      <section class="db-card wide">
        <header><h3>Ações</h3></header>
        ${error
          ? `<p class="db-lead">Não consegui ler: ${escapeHtml(error)}</p>`
          : campaigns.length
            ? `<div class="table-wrap"><table class="data-table">
                <thead><tr><th>Ação</th><th>Plus</th><th>Resgatados</th><th>Até</th><th>Situação</th><th></th></tr></thead>
                <tbody>${campaigns.map((c) => `
                  <tr>
                    <td>${escapeHtml(c.name)}</td>
                    <td>${c.days} dias</td>
                    <td>${c.redeemed} de ${c.quantity * c.usesPerCode}</td>
                    <td>${day(c.expiresMs)}</td>
                    <td>${campaignState(c)}</td>
                    <td><button type="button" class="btn btn-secondary btn-sm" data-open="${escapeHtml(c.id)}">Abrir</button></td>
                  </tr>`).join('')}</tbody>
              </table></div>`
            : '<p class="db-lead">Nenhuma ação ainda.</p>'}
      </section>
    </div>`;

  root.querySelectorAll('[data-open]').forEach((b) =>
    b.addEventListener('click', () => renderDetail(root, b.dataset.open)));
  root.querySelector('#cd-form').addEventListener('submit', async (ev) => {
    ev.preventDefault();
    const form = ev.currentTarget;
    const btn = form.querySelector('[type="submit"]');
    const f = Object.fromEntries(new FormData(form));
    btn.disabled = true;
    try {
      const { id } = await call('plusCodesCreate', {
        name: f.name,
        days: Number(f.days),
        quantity: Number(f.quantity),
        usesPerCode: Number(f.usesPerCode),
        expiresOn: f.expiresOn,
      });
      showToast('Códigos criados');
      await renderDetail(root, id);
    } catch (e) {
      fail(e);
      btn.disabled = false;
    }
  });
}

async function renderDetail(root, id) {
  root.innerHTML = '<div class="ez-page wide"><div class="ez-skeleton">Carregando…</div></div>';
  let data;
  try {
    data = await call('plusCodesDetail', { id });
  } catch (e) {
    fail(e);
    return renderList(root);
  }
  const { campaign: c, codes, redemptions } = data;
  const open = campaignState(c) === 'Aberta';
  const sentCount = () => codes.filter((x) => x.sentMs).length;
  const codeRow = (x) => {
    const full = x.uses >= x.maxUses;
    const uses = x.maxUses > 1 ? `${x.uses} de ${x.maxUses} usos` : full ? 'Resgatado' : 'Livre';
    return `
      <tr data-row="${x.code}">
        <td>${x.n}</td>
        <td><code>${x.code}</code></td>
        <td>${uses}</td>
        <td><label><input type="checkbox" data-sent="${x.code}" ${x.sentMs ? 'checked' : ''} /> ${x.sentMs ? `Enviado em ${dayTime(x.sentMs)}` : 'Marcar como enviado'}</label></td>
        <td>${open && !full ? `<button type="button" class="btn btn-secondary btn-sm" data-copy="${x.code}">Copiar mensagem</button>` : ''}</td>
      </tr>`;
  };
  root.innerHTML = `
    <div class="ez-page wide">
      ${hero(escapeHtml(c.name), `${c.days} dias de Plus · até ${day(c.expiresMs)} · ${campaignState(c)}`, `
        <button type="button" class="btn btn-secondary" id="cd-back">Voltar</button>
        ${open ? '<button type="button" class="btn btn-ghost" id="cd-cancel">Cancelar ação</button>' : ''}`)}
      <section class="db-card wide">
        <ul class="db-list">
          <li><span>Criados</span><strong>${c.quantity}</strong></li>
          <li><span>Enviados</span><strong id="cd-sent">${sentCount()}</strong></li>
          <li><span>Resgates</span><strong>${c.redeemed} de ${c.quantity * c.usesPerCode}</strong></li>
        </ul>
      </section>
      <section class="db-card wide">
        <header><h3>Quem resgatou</h3></header>
        ${redemptions.length
          ? `<div class="table-wrap"><table class="data-table">
              <thead><tr><th>Pessoa</th><th>Código</th><th>Quando</th><th>Plus até</th></tr></thead>
              <tbody>${redemptions.map((r) => `
                <tr>
                  <td>${escapeHtml(r.name || '(sem nome)')}<br><code>${escapeHtml(r.uid)}</code></td>
                  <td><code>${escapeHtml(r.code)}</code></td>
                  <td>${dayTime(r.atMs)}</td>
                  <td>${r.status === 'done' ? day(r.untilMs) : 'Falhou no RevenueCat: a pessoa precisa usar o código de novo'}</td>
                </tr>`).join('')}</tbody>
            </table></div>`
          : '<p class="db-lead">Ninguém ainda.</p>'}
      </section>
      <section class="db-card wide">
        <header><h3>Códigos</h3></header>
        <p class="ez-hint">Copiar a mensagem já marca o código como enviado.</p>
        <div class="table-wrap"><table class="data-table">
          <thead><tr><th>Nº</th><th>Código</th><th>Uso</th><th>Enviado</th><th></th></tr></thead>
          <tbody id="cd-codes">${codes.map(codeRow).join('')}</tbody>
        </table></div>
      </section>
    </div>`;

  const body = root.querySelector('#cd-codes');
  async function setSent(code, sent) {
    const item = codes.find((x) => x.code === code);
    try {
      item.sentMs = (await call('plusCodesSent', { code, sent })).sentMs;
    } catch (e) {
      fail(e);
    }
    const row = body.querySelector(`[data-row="${code}"]`);
    if (!row) return;
    row.outerHTML = codeRow(item);
    root.querySelector('#cd-sent').textContent = sentCount();
  }
  body.addEventListener('click', async (ev) => {
    const code = ev.target.closest('[data-copy]')?.dataset.copy;
    if (!code) return;
    try {
      await navigator.clipboard.writeText(codeMessage(code, c));
    } catch {
      showToast('O navegador não deixou copiar. O código não foi marcado como enviado.', 'error');
      return;
    }
    showToast('Mensagem copiada');
    if (!codes.find((x) => x.code === code).sentMs) await setSent(code, true);
  });
  body.addEventListener('change', (ev) => {
    const code = ev.target.dataset.sent;
    if (code) setSent(code, ev.target.checked);
  });
  root.querySelector('#cd-back').addEventListener('click', () => renderList(root));
  root.querySelector('#cd-cancel')?.addEventListener('click', async () => {
    const ok = await confirmAction(
      'Cancelar esta ação? Os códigos não usados param de funcionar. Quem já resgatou continua com o Plus.',
      { confirmLabel: 'Cancelar ação' },
    );
    if (!ok) return;
    try {
      await call('plusCodesCancel', { id });
      showToast('Ação cancelada');
      await renderDetail(root, id);
    } catch (e) {
      fail(e);
    }
  });
}
