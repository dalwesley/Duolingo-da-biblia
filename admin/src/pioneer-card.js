/**
 * Cartão do Pioneiro (vagas do vitalício limitado). Mora em Assinaturas.
 */
import { COL, getDocById } from './db.js';
import { loadRemoteConfig, rcValue } from './remote-config.js';
import { escapeHtml } from './ui.js';

async function safe(promise, fallback = null) {
  try {
    return await promise;
  } catch (e) {
    console.warn(e);
    return fallback;
  }
}

export async function pioneerCardHtml() {
  const [pioneer, rc] = await Promise.all([
    safe(getDocById(COL.stats, 'pioneer')),
    safe(loadRemoteConfig(), null),
  ]);
  const cap = Number(pioneer?.cap) || 200;
  const count = Number(pioneer?.count) || 0;
  const reserved = rc ? Number(rc.pioneer_reserved?.asNumber?.() || 0) : 0;
  const taken = Math.min(cap, count + reserved);
  const body = pioneer
    ? `<div class="db-meter" role="img" aria-label="${taken} de ${cap} vagas">
         <span style="width:${Math.round((taken / cap) * 100)}%"></span>
       </div>
       <ul class="db-list">
         <li><span>Compras contadas</span><strong>${count}</strong></li>
         <li><span>Reservadas (Remote Config)</span><strong>${rc ? reserved : '—'}</strong></li>
         <li><span>Vagas restantes</span><strong>${Math.max(0, cap - taken)} de ${cap}</strong></li>
         <li><span>Até</span><strong>${escapeHtml(rc ? rcValue(rc, { key: 'pioneer_until', kind: 'date' }).text : '—')}</strong></li>
       </ul>`
    : '<p class="db-lead">Sem compras do Pioneiro ainda (<code>stats/pioneer</code> não existe).</p>';
  return `<section class="db-card">
    <header><h3>Pioneiro</h3></header>
    <p class="db-why">Plano vitalício com vagas limitadas. A barra mostra quantas das ${cap} já foram vendidas ou reservadas.</p>
    ${body}
  </section>`;
}
