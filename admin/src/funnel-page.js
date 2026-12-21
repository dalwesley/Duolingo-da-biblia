/**
 * Funil (só admin): de conta a assinante, retenção D1/D7/D30 por coorte
 * semanal e por trilha de entrada. Lê `users` inteiro e calcula no
 * navegador — serve enquanto a base é pequena (alguns milhares de contas).
 * Cálculo em funnel-stats.js.
 */
import { getFunctions, httpsCallable } from 'firebase/functions';
import { app } from './firebase.js';
import { COL, listDocs, listUsersWithPlus } from './db.js';
import { computeFunnel, localKey, WINDOWS } from './funnel-stats.js';
import { escapeHtml, showToast } from './ui.js';

let cache = null;
let social = null;
let priv = null;
let engage = null;
let trailTitles = {};
const moderateUser = httpsCallable(getFunctions(app, 'us-central1'), 'moderateUser');
const brl = (v) => v.toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' });
let includeTesters = false;
let since = '';
const FN_TABS = [
  { id: 'geral', label: 'Visão geral' },
  { id: 'plus', label: 'Plus' },
  { id: 'retencao', label: 'Retenção' },
  { id: 'social', label: 'Social' },
  { id: 'recortes', label: 'Recortes' },
];
let tabNow = 'geral';

function pct(kept, eligible) {
  if (!eligible) return '—';
  return `${Math.round((kept / eligible) * 100)}%`;
}

/** Pílula colorida pela meta: verde ≥ boa, amarela ≥ ruim, vermelha abaixo. */
function retPill({ kept, eligible }, good, bad) {
  if (!eligible) return '<span class="rv-pill sm">—</span>';
  const r = kept / eligible;
  const tone = r >= good ? 'ok' : r >= bad ? 'warn' : 'bad';
  return `<span class="rv-pill sm ${tone}" title="${kept} de ${eligible}">${pct(kept, eligible)}</span>`;
}

// Metas do plano de 90 dias (nov/2026).
const TARGETS = { d1: [0.4, 0.25], w2: [0.2, 0.1], d30: [0.12, 0.06] };

function funnelBars(steps) {
  const top = steps[0]?.n || 1;
  return `<ol class="fn-bars">
    ${steps.map((s, i) => {
      const prev = i ? steps[i - 1].n : null;
      const conv = prev ? ` <small>${pct(s.n, prev)} do passo anterior</small>` : '';
      return `<li>
        <div class="fn-bar-label"><span>${escapeHtml(s.label)}${s.hint ? ` <small>· ${escapeHtml(s.hint)}</small>` : ''}</span><strong>${s.n}</strong></div>
        <div class="fn-bar"><span style="width:${Math.max(1, Math.round((s.n / top) * 100))}%"></span></div>
        ${conv ? `<div class="fn-conv">${conv}</div>` : ''}
      </li>`;
    }).join('')}
  </ol>`;
}

function dailyChart(daily) {
  const max = Math.max(1, ...daily.map((d) => Math.max(d.active, d.signups)));
  return `<div class="fn-daily" role="img" aria-label="Atividade dos últimos 30 dias">
    ${daily.map((d) => `
      <div class="fn-day" title="${d.day}: ${d.active} ativos · ${d.signups} contas novas · ${d.firsts} 1ª cena">
        <span class="fn-day-active" style="height:${Math.round((d.active / max) * 100)}%"></span>
        <span class="fn-day-new" style="height:${Math.round((d.signups / max) * 100)}%"></span>
      </div>`).join('')}
  </div>
  <div class="fn-legend"><span><i class="fn-dot active"></i>ativos no dia</span><span><i class="fn-dot new"></i>contas novas</span><span>${escapeHtml(daily[0].day)} → ${escapeHtml(daily[daily.length - 1].day)}</span></div>`;
}

/** Tabela de recorte: pessoas, voltaram, D7, D30, Plus. */
function sliceTable(rows, first = 'Grupo') {
  if (!rows?.length) return '<p class="db-lead">Sem dados neste filtro.</p>';
  return `<div class="table-wrap"><table class="data-table">
    <thead><tr><th>${first}</th><th>Pessoas</th><th>Voltaram</th><th>D7</th><th>D30</th><th>Plus</th></tr></thead>
    <tbody>${rows.map((r) => `<tr>
      <td>${escapeHtml(r.label)}</td><td>${r.n}</td>
      <td>${r.returned} <small>(${pct(r.returned, r.n)})</small></td>
      <td>${retPill(r.w2, ...TARGETS.w2)}</td>
      <td>${retPill(r.d30, ...TARGETS.d30)}</td>
      <td>${r.plus} <small>(${pct(r.plus, r.n)})</small></td>
    </tr>`).join('')}</tbody></table></div>`;
}

function engageCard(e) {
  if (!e) return section('Uso social', '', '<p class="db-lead">Precisa do deploy novo de <code>moderateUser</code>.</p>');
  const ST = { pending: 'Esperando resposta', active: 'Em andamento', settled: 'Terminados', declined: 'Recusados' };
  const weeks = Object.entries(e.duel.byWeek).sort((a, b) => b[0].localeCompare(a[0])).slice(0, 8);
  const months = Object.entries(e.gift.byMonth).sort((a, b) => b[0].localeCompare(a[0]));
  const maxF = Math.max(1, ...e.furnace.map((x) => x.players));
  return `<div class="db-grid two">
    <section class="db-card"><header><h3>Desafio</h3><small class="db-sub">${e.duel.total} no total</small></header><p class="db-why">Duelos entre pessoas: quantos terminam, quantos ficam parados.</p>
      <ul class="db-list">
        ${Object.entries(e.duel.byStatus).map(([k, n]) => `<li><span>${escapeHtml(ST[k] || k)}</span><strong>${n} <small>(${pct(n, e.duel.total)})</small></strong></li>`).join('')}
        <li><span>Revanches</span><strong>${e.duel.revenge}</strong></li>
        <li><span>Desistências</span><strong>${e.duel.forfeit}</strong></li>
      </ul>
      <header style="margin-top:16px"><h3>Por semana</h3></header>
      <ul class="db-list">${weeks.map(([w, n]) => `<li><span>${escapeHtml(w)}</span><strong>${n}</strong></li>`).join('') || '<li><span>—</span></li>'}</ul>
    </section>
    <section class="db-card"><header><h3>Fornalha</h3><small class="db-sub">quem jogou por dia · últimos 14</small></header><p class="db-why">Quantas pessoas jogaram a Fornalha em cada dia.</p>
      ${funnelBars(e.furnace.map((x) => ({ label: x.day, n: x.players })).sort((a, b) => b.label.localeCompare(a.label)))}
      <p class="db-lead">Maior dia: ${maxF} pessoas.</p>
    </section>
    <section class="db-card"><header><h3>Convites</h3></header><p class="db-why">Links de convite e quantas pessoas entraram por eles.</p>
      <ul class="db-list">
        <li><span>Links de convite criados</span><strong>${e.invite.links}</strong></li>
        ${e.invite.ok ? `<li><span>Pessoas que convidaram alguém que entrou</span><strong>${e.invite.inviters}</strong></li>
        <li><span>Entraram por convite</span><strong>${e.invite.joined}</strong></li>
        <li><span>Contas novas trazidas por convite (desde 12/2026)</span><strong>${e.invite.newAccounts ?? 0}</strong></li>
        <li><span>Convites que viraram mês grátis (convidado assinou)</span><strong>${e.invite.rewarded}</strong></li>` : '<li><span>Entradas por convite</span><strong>precisa de índice</strong></li>'}
      </ul>
    </section>
    <section class="db-card"><header><h3>Passes de trilha</h3><small class="db-sub">enviados por assinantes</small></header><p class="db-why">Trilhas que assinantes deram de presente e quantas foram usadas.</p>
      <ul class="db-list">
        <li><span>Enviados</span><strong>${e.gift.total}</strong></li>
        <li><span>Resgatados</span><strong>${e.gift.redeemed} <small>(${pct(e.gift.redeemed, e.gift.total)})</small></strong></li>
        ${months.map(([m, v]) => `<li><span>${escapeHtml(m)}</span><strong>${v.redeemed}/${v.sent}</strong></li>`).join('')}
      </ul>
    </section>
  </div>`;
}

function section(title, sub, body) {
  return `<section class="db-card wide"><header><h3>${title}</h3>${sub ? `<small class="db-sub">${sub}</small>` : ''}</header>${body}</section>`;
}

function render(root, f) {
  const r = f.retention;
  const kpi = (label, value, hint) => `<div class="fn-kpi"><span>${escapeHtml(label)}</span><strong>${value}</strong>${hint ? `<small>${escapeHtml(hint)}</small>` : ''}</div>`;

  root.innerHTML = `
    <div class="ez-page wide">
      <header class="ez-hero db-hero">
        <div>
          <h1>Funil</h1>
          <p class="ez-lead">De conta a assinante. Retenção conta a partir da 1ª cena.</p>
        </div>
        <div class="ez-hero-actions">
          <label class="fn-toggle"><input type="checkbox" id="fn-testers" ${includeTesters ? 'checked' : ''}/> Incluir testers${f.testersHidden ? ` (${f.testersHidden} ocultos)` : ''}</label>
          <label class="fn-toggle">Desde <input type="date" id="fn-since" value="${escapeHtml(since)}"/></label>
          <button type="button" class="btn btn-secondary" id="fn-reload">Recarregar</button>
        </div>
      </header>

      <div class="fn-kpis">
        ${kpi('Ativos hoje', f.active.dau)}
        ${kpi('Ativos 7 dias', f.active.wau)}
        ${kpi('Ativos 30 dias', f.active.mau)}
        ${WINDOWS.map((w) => kpi(`Retenção ${w.label}`, retPill(r[w.key], ...TARGETS[w.key]), `${w.hint} · ${r[w.key].kept}/${r[w.key].eligible}`)).join('')}
        ${kpi('Norte: D30 de quem fez 7+', retPill(f.north, ...TARGETS.d30), `${f.north.kept}/${f.north.eligible} com idade para medir`)}
      </div>

      <div class="ct-tabs fn-tabs" role="tablist">
        ${FN_TABS.map((t) => `<button type="button" role="tab" class="${t.id === tabNow ? 'on' : ''}" data-fn-tab="${t.id}">${escapeHtml(t.label)}</button>`).join('')}
      </div>

      <div class="fn-tab" data-panel="geral"$>
        <p class="db-why fn-tab-lead">Do download à assinatura: onde as pessoas param e quem está indo embora.</p>
      <div class="db-grid two">
        <section class="db-card">
          <header><h3>Funil</h3></header><p class="db-why">Quantas pessoas chegam a cada etapa. A maior queda é onde agir primeiro.</p>
          ${funnelBars(f.steps)}
        </section>
        <section class="db-card">
          <header><h3>Da conta à 1ª cena</h3><small class="db-sub">onboarding</small></header><p class="db-why">Quanto tempo a pessoa leva da conta criada até jogar. Conta sem cena = onboarding falhou.</p>
          <ul class="db-list">
            <li><span>1ª cena no mesmo dia da conta</span><strong>${f.activation.sameDay}</strong></li>
            <li><span>1ª cena em 1 a 7 dias</span><strong>${f.activation.week}</strong></li>
            <li><span>1ª cena depois de 7 dias</span><strong>${f.activation.later}</strong></li>
            <li><span>Conta sem nenhuma cena <small>(${f.activation.stuckRecent} criadas nos últimos 7 dias)</small></span><strong>${f.activation.stuck}</strong></li>
          </ul>
          <p class="db-lead" style="margin-top:12px">Use "Desde" para comparar antes e depois de uma versão do onboarding.</p>
        </section>
      </div>

      ${section(`Sumindo <span class="rv-pill sm ${f.fading.length ? 'warn' : 'ok'}">${f.fading.length}</span>`, 'fizeram 7+ cenas e não abrem há 7 dias ou mais · os mais recentes primeiro (ainda dá para trazer de volta)', f.fading.length ? `<div class="table-wrap"><table class="data-table">
          <thead><tr><th>Pessoa</th><th>Sumiu há</th><th>Cenas</th><th>Sequência</th><th>Push</th><th>Plus</th></tr></thead>
          <tbody>${f.fading.slice(0, 50).map((x) => `<tr>
            <td>${escapeHtml(x.name || '(sem nome)')} <small><code>${escapeHtml(x.id.slice(0, 8))}</code></small></td>
            <td>${x.away >= 999 ? '?' : `${x.away} dias`}</td><td>${x.scenes}</td><td>${x.streak}</td>
            <td>${x.push == null ? '?' : x.push ? 'ligado' : '<span class="rv-pill sm warn">desligado</span>'}</td>
            <td>${x.paid ? 'pagando' : x.trial ? 'teste' : x.manual ? 'à mão' : '—'}</td>
          </tr>`).join('')}</tbody></table></div>${f.fading.length > 50 ? `<p class="db-lead">Mostrando 50 de ${f.fading.length}.</p>` : ''}` : '<p class="db-lead">Ninguém com 7+ cenas sumido. Bom sinal.</p>')}

      </div>
      <div class="fn-tab" data-panel="plus"$ hidden>
        <p class="db-why fn-tab-lead">Quem paga, quanto entra por mês e em que momento oferecer o Plus.</p>
      <div class="db-grid two">
        <section class="db-card">
          <header><h3>Peregrino+</h3></header><p class="db-why">Assinantes hoje: em teste, pagando e quantos vieram de quem já joga bastante.</p>
          <ul class="db-list">
            <li><span>Em teste grátis</span><strong>${f.plus.trial}</strong></li>
            <li><span>Pagando</span><strong>${f.plus.paid}</strong></li>
            <li><span>…dos quais Pioneiro</span><strong>${f.plus.pioneer}</strong></li>
            <li><span>Pagando ÷ fizeram 7+ cenas</span><strong>${pct(f.plus.paid, f.steps[3].n)}</strong></li>
            <li><span>Plus dado à mão <small>(cortesia, presente, indicação; fora da conta acima)</small></span><strong>${f.manualPlus}</strong></li>
          </ul>
          <header style="margin-top:16px"><h3>Pagantes por plano</h3></header><p class="db-why">Quantos pagam cada plano e quanto isso dá por mês.</p>
          <ul class="db-list">
            ${f.plans.length ? f.plans.map((p) => `<li><span>${escapeHtml(p.label)}</span><strong>${p.n}${p.mrr ? ` <small>≈ ${brl(p.mrr)}/mês</small>` : ''}</strong></li>`).join('') : '<li><span>Ninguém pagando ainda</span><strong>—</strong></li>'}
            <li><span><strong>Receita estimada/mês</strong> <small>preço cheio, antes da taxa da loja${f.unpriced ? ` · ${f.unpriced} sem preço cadastrado` : ''}</small></span><strong>${brl(f.mrr)}</strong></li>
          </ul>
          <p class="db-lead" style="margin-top:12px">Conversão do teste em pago: acompanhe no RevenueCat (o doc só guarda o estado atual).</p>
          <header style="margin-top:16px"><h3>Últimos 30 dias</h3></header><p class="db-why">Movimento diário: barra clara = ativos, escura = contas novas.</p>
          ${dailyChart(f.daily)}
        </section>
      
        <section class="db-card">
          <header><h3>Quantas cenas prevê Plus?</h3><small class="db-sub">quem passou de N cenas</small></header><p class="db-why">Para quem passou de N cenas, quantos assinaram.</p>
          <div class="table-wrap"><table class="data-table">
            <thead><tr><th>Cenas</th><th>Pessoas</th><th>Com Plus</th><th>D30</th></tr></thead>
            <tbody>${f.thresholds.map((t) => `<tr><td>${t.t}+</td><td>${t.n}</td><td>${t.plus} <small>(${pct(t.plus, t.n)})</small></td><td>${retPill(t.d30, ...TARGETS.d30)}</td></tr>`).join('')}</tbody>
          </table></div>
          <p class="db-lead" style="margin-top:12px">Onde o % com Plus dá um salto é o melhor momento de oferecer o Plus.</p>
        </section>
      
      </div>
      </div>
      <div class="fn-tab" data-panel="retencao"$ hidden>
        <p class="db-why fn-tab-lead">Quem volta depois da 1ª cena, por semana de entrada, por trilha e por hábito.</p>
      <section class="db-card wide">
        <header><h3>Coortes semanais</h3><small class="db-sub">semana da 1ª cena · passe o mouse para ver os números</small></header><p class="db-why">Cada linha é a semana em que a pessoa fez a 1ª cena. Mostra se a retenção melhora com o tempo.</p>
        <div class="table-wrap">
          <table class="data-table">
            <thead><tr><th>Semana</th><th>Pessoas</th>${WINDOWS.map((w) => `<th title="${escapeHtml(w.hint)}">${w.label}</th>`).join('')}<th>7+ cenas</th><th>Plus</th></tr></thead>
            <tbody>
              ${f.cohorts.length ? f.cohorts.map((c) => `
                <tr>
                  <td>${escapeHtml(c.week)}</td>
                  <td>${c.n}</td>
                  ${WINDOWS.map((w) => `<td>${retPill(c[w.key], ...TARGETS[w.key])}</td>`).join('')}
                  <td>${c.committed} <small>(${pct(c.committed, c.n)})</small></td>
                  <td>${c.plus}</td>
                </tr>`).join('') : '<tr><td colspan="7">Ninguém fez cena ainda neste filtro.</td></tr>'}
            </tbody>
          </table>
        </div>
      </section>


      <section class="db-card wide">
        <header><h3>Trilha da 1ª cena</h3><small class="db-sub">qual porta segura mais gente</small></header><p class="db-why">A trilha onde a pessoa começou e quanto ela segura.</p>
        <div class="table-wrap">
          <table class="data-table">
            <thead><tr><th>Trilha</th><th>Pessoas</th><th>Voltaram em outro dia</th><th>D7</th><th>Plus</th></tr></thead>
            <tbody>
              ${f.entryTrails.map((t) => `
                <tr>
                  <td>${t.title ? `${escapeHtml(t.title)} <small><code>${escapeHtml(t.trail)}</code></small>` : `<code>${escapeHtml(t.trail)}</code>`}</td>
                  <td>${t.n}</td>
                  <td>${t.returned} <small>(${pct(t.returned, t.n)})</small></td>
                  <td>${retPill(t.w2, ...TARGETS.w2)}</td>
                  <td>${t.plus} <small>(${pct(t.plus, t.n)})</small></td>
                </tr>`).join('')}
            </tbody>
          </table>
        </div>
      </section>

      <div class="db-grid two">
        <section class="db-card"><header><h3>Hábito</h3><small class="db-sub">push, meta, hora do lembrete, login</small></header><p class="db-why">Retenção de quem liga push, define meta ou lembrete, comparada a quem não liga.</p>${f.habit ? sliceTable(f.habit) : '<p class="db-lead">Precisa do deploy novo de <code>moderateUser</code> (lê ajustes no servidor).</p>'}</section>
        <section class="db-card">
          <header><h3>Sequência atual</h3><small class="db-sub">dias seguidos, todas as contas</small></header><p class="db-why">Quantas pessoas estão em cada faixa de dias seguidos jogando.</p>
          ${funnelBars(f.streaks.map((x) => ({ label: `${x.label} dias`, n: x.n })) )}
        </section>
      </div>


      ${section('Recursos: quem usa retém mais?', 'compara quem usou com quem não usou · cuidado: quem já é fiel usa mais, então diferença não prova causa', `<div class="table-wrap"><table class="data-table">
        <thead><tr><th>Recurso</th><th>Usaram</th><th>D7 usou</th><th>D7 não usou</th><th>D30 usou</th><th>D30 não usou</th><th>Plus usou / não</th></tr></thead>
        <tbody>${f.features.map((x) => `<tr>
          <td>${escapeHtml(x.label)}</td><td>${x.yes.n} <small>de ${x.yes.n + x.no.n}</small></td>
          <td>${retPill(x.yes.w2, ...TARGETS.w2)}</td><td>${retPill(x.no.w2, ...TARGETS.w2)}</td>
          <td>${retPill(x.yes.d30, ...TARGETS.d30)}</td><td>${retPill(x.no.d30, ...TARGETS.d30)}</td>
          <td>${pct(x.yes.plus, x.yes.n)} / ${pct(x.no.plus, x.no.n)}</td>
        </tr>`).join('')}</tbody></table></div>`)}

      </div>
      <div class="fn-tab" data-panel="social"$ hidden>
        <p class="db-why fn-tab-lead">Desafio, Fornalha, convites e passes: o uso junto com outras pessoas.</p>
      ${section('Social', 'quem caminha junto retém mais?', f.social ? sliceTable(f.social) : '<p class="db-lead">Não consegui ler (a função <code>moderateUser</code> precisa do deploy novo).</p>')}

      ${engageCard(engage)}

      </div>
      <div class="fn-tab" data-panel="recortes"$ hidden>
        <p class="db-why fn-tab-lead">A mesma retenção cortada por plataforma, idioma, modo e versão do app. Serve para achar um build ou grupo com problema.</p>
      ${section('Por plataforma', '“sem registro” = conta que não abriu o app numa versão que grava a plataforma', sliceTable(f.slices.platform, 'Plataforma'))}
      <div class="db-grid two">
        <section class="db-card"><header><h3>Por idioma</h3></header><p class="db-why">Retenção por idioma do app.</p>${f.slices.lang ? sliceTable(f.slices.lang, 'Idioma') : '<p class="db-lead">Precisa do deploy novo de <code>moderateUser</code> (lê ajustes no servidor).</p>'}</section>
        <section class="db-card"><header><h3>Por modo mais usado</h3></header><p class="db-why">Retenção por modo que a pessoa mais joga (Observação, Compreensão, Interpretação).</p>${sliceTable(f.slices.mode, 'Modo')}</section>
      </div>
      ${section('Por versão do app', 'build atual de cada pessoa · build ruim aparece com D1/D7 baixo', sliceTable(f.slices.build, 'Build'))}

      </div>
      <p class="ez-hint">Fonte: <code>users/{uid}</code> (${f.total} contas). Dias são o dia local do aparelho. <code>playDates</code> guarda só os últimos 120 dias. Quem fez a 1ª cena sem conta e não entrou não aparece aqui — esse topo do funil está no Analytics (<code>guest_*</code>).</p>
    </div>`;

  root.querySelectorAll('[data-fn-tab]').forEach((b) => b.addEventListener('click', () => {
    tabNow = b.dataset.fnTab;
    root.querySelectorAll('[data-fn-tab]').forEach((x) => x.classList.toggle('on', x === b));
    root.querySelectorAll('[data-panel]').forEach((p) => { p.hidden = p.dataset.panel !== tabNow; });
  }));
  root.querySelector('#fn-testers')?.addEventListener('change', (e) => {
    includeTesters = e.target.checked;
    draw(root);
  });
  root.querySelector('#fn-since')?.addEventListener('change', (e) => {
    since = e.target.value || '';
    draw(root);
  });
  root.querySelector('#fn-reload')?.addEventListener('click', () => {
    cache = null;
    renderFunnelPage(root);
  });
}

function draw(root) {
  render(root, computeFunnel(cache, { today: localKey(new Date()), includeTesters, since, social, priv, trailTitles }));
}

export async function renderFunnelPage(root) {
  root.innerHTML = `<div class="ez-page wide"><div class="ez-skeleton">Lendo contas…</div></div>`;
  try {
    if (!cache) {
      const [users, trails, soc, pv] = await Promise.all([
        listUsersWithPlus(),
        listDocs(COL.trails).catch(() => []),
        moderateUser({ action: 'funnelSocial' }).then((r) => r.data).catch((e) => { console.warn(e); return null; }),
        moderateUser({ action: 'funnelPrivate' }).then((r) => r.data).catch((e) => { console.warn(e); return null; }),
      ]);
      priv = pv;
      engage = await moderateUser({ action: 'engagement' }).then((r) => r.data).catch((e) => { console.warn(e); return null; });
      cache = users;
      social = soc;
      trailTitles = Object.fromEntries(trails.map((t) => [t.slug || t.id, t.title || t.name || '']));
    }
    draw(root);
  } catch (e) {
    console.error(e);
    root.innerHTML = `<div class="card"><p>Falhou ao ler contas: ${escapeHtml(e.message || String(e))}</p></div>`;
    showToast(e.message || 'Erro', 'error');
  }
}
