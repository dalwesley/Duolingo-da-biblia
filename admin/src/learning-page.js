/**
 * Aprendizado (só admin): onde o conteúdo está difícil, fácil ou cansa.
 * Acerto vem do servidor (soma dos docs privados, action `funnelPrivate`);
 * trilhas largadas e última cena vêm do doc público `users`; relatos de
 * `content_question_reports`.
 */
import { getFunctions, httpsCallable } from 'firebase/functions';
import { app } from './firebase.js';
import { COL, listDocs } from './db.js';
import { getRole } from './roles.js';
import { escapeHtml, showToast } from './ui.js';
import { dayKey, daysBetween, localKey } from './funnel-stats.js';

const moderateUser = httpsCallable(getFunctions(app, 'us-central1'), 'moderateUser');

const MODES = [['semente', 'Observação'], ['caminhada', 'Compreensão'], ['profundezas', 'Interpretação']];
const TYPE_LABEL = {
  choice: 'Múltipla escolha', true_false: 'Verdadeiro ou falso', complete: 'Completar',
  connect: 'Ligar', order: 'Ordenar', find_in_text: 'Achar no texto',
  link: 'Ponte de palavras', pairs: 'Ligar pares',
};
const DOMAIN_LABEL = {
  pentateuco: 'Pentateuco', historicos: 'Históricos', poeticos: 'Poéticos', 'profetas-maiores': 'Profetas maiores',
  'profetas-menores': 'Profetas menores', evangelhos: 'Evangelhos', atos: 'Atos', paulinas: 'Cartas de Paulo',
  gerais: 'Cartas gerais', 'cartas-gerais': 'Cartas gerais', 'cartas-paulo': 'Cartas de Paulo', 'cartas-joao': 'Cartas de João', apocalipse: 'Apocalipse',
};
const MIN = 20; // abaixo disso o % não diz nada

/** Pílula de acerto: muito alto = fácil demais; baixo = difícil demais. */
function accPill(c, t) {
  if (!t) return '<span class="rv-pill sm">—</span>';
  const r = c / t;
  const tone = t < MIN ? '' : r >= 0.95 ? 'warn' : r < 0.6 ? 'bad' : 'ok';
  const tip = r >= 0.95 ? ' · fácil demais?' : r < 0.6 ? ' · difícil demais?' : '';
  return `<span class="rv-pill sm ${tone}" title="${c} de ${t}${tip}">${Math.round(r * 100)}%</span> <small>${t}</small>`;
}

/** Junta chaves `modo.x` em { x: { modo: [c, t] } }. */
function byModeKey(correct, total) {
  const out = {};
  for (const [k, t] of Object.entries(total || {})) {
    const i = k.indexOf('.');
    const [a, b] = i > 0 ? [k.slice(0, i), k.slice(i + 1)] : ['?', k];
    // answerTotal usa modo.tipo; domain usa domínio.modo.
    const mode = MODES.some(([m]) => m === a) ? a : b;
    const key = mode === a ? b : a;
    out[key] ??= {};
    out[key][mode] = [Number(correct?.[k]) || 0, Number(t) || 0];
  }
  return out;
}

function modeTable(map, labels, first) {
  const rows = Object.entries(map).sort((a, b) => sumT(b[1]) - sumT(a[1]));
  if (!rows.length) return '<p class="db-lead">Sem respostas ainda.</p>';
  return `<div class="table-wrap"><table class="data-table">
    <thead><tr><th>${first}</th>${MODES.map(([, l]) => `<th>${l}</th>`).join('')}<th>Total</th></tr></thead>
    <tbody>${rows.map(([k, m]) => {
      const c = Object.values(m).reduce((a, [x]) => a + x, 0);
      return `<tr><td>${escapeHtml(labels[k] || k)}</td>${MODES.map(([mode]) => `<td>${m[mode] ? accPill(...m[mode]) : '—'}</td>`).join('')}<td>${accPill(c, sumT(m))}</td></tr>`;
    }).join('')}</tbody></table></div>`;
}
const sumT = (m) => Object.values(m).reduce((a, [, t]) => a + t, 0);

function card(title, sub, body, wide = true) {
  return `<section class="db-card ${wide ? 'wide' : ''}"><header><h3>${title}</h3>${sub ? `<small class="db-sub">${sub}</small>` : ''}</header>${body}</section>`;
}

function render(root, { priv, users, reports, titles }) {
  const today = localKey(new Date());
  const title = (slug) => titles[slug] || slug;

  // Acerto por trilha, do mais baixo ao mais alto (com amostra mínima).
  const trails = priv
    ? Object.entries(priv.byTrail.total).map(([slug, t]) => ({ slug, t, c: Number(priv.byTrail.correct[slug]) || 0 }))
      .filter((x) => x.t >= MIN).sort((a, b) => a.c / a.t - b.c / b.t)
    : [];

  // Trilhas escolhidas vs largadas.
  const chosen = {};
  const left = {};
  for (const u of users) {
    for (const s of Object.keys(u.trailChosenAt || {})) chosen[s] = (chosen[s] || 0) + 1;
    for (const s of Object.keys(u.trailsLeftAt || {})) left[s] = (left[s] || 0) + 1;
  }
  const leftRows = Object.keys({ ...chosen, ...left })
    .map((s) => ({ s, chosen: (chosen[s] || 0) + (left[s] || 0), left: left[s] || 0 }))
    .filter((x) => x.left).sort((a, b) => b.left - a.left).slice(0, 20);

  // Última cena de quem sumiu (7+ dias sem abrir, já tinha feito cena).
  const stop = {};
  let gone = 0;
  for (const u of users) {
    const last = dayKey(u.lastSeenDate) || dayKey(u.lastPlayedDate);
    if (!u.lastMissionSlug || !last || daysBetween(last, today) < 7 || u.desbravador) continue;
    gone += 1;
    const k = u.lastMissionSlug;
    stop[k] ??= { n: 0, scenes: 0 };
    stop[k].n += 1;
    stop[k].scenes += (u.completedMissions || []).length;
  }
  const stopRows = Object.entries(stop).sort((a, b) => b[1].n - a[1].n).slice(0, 20);

  // Saída no meio da cena (app 1.1.0+): private/data.sceneExits, somado no funnelPrivate.
  const exits = priv?.exits || {};
  const exitRows = Object.entries(exits).sort((a, b) => b[1].people - a[1].people).slice(0, 20);
  const topAct = (acts) => {
    const c = {};
    for (const a of acts) c[a] = (c[a] || 0) + 1;
    return Object.entries(c).sort((a, b) => b[1] - a[1]).slice(0, 3).map(([a, n]) => `${a}${n > 1 ? ` ×${n}` : ''}`).join(', ');
  };

  // Relatos por cena.
  const rep = {};
  for (const r of reports) {
    const k = r.missionSlug || '(sem cena)';
    rep[k] ??= { n: 0, open: 0, wrong: 0, trail: r.trailSlug || '', sample: '' };
    rep[k].n += 1;
    if (r.status === 'open') rep[k].open += 1;
    if (r.userWasCorrect === false) rep[k].wrong += 1;
    if (!rep[k].sample && r.questionText) rep[k].sample = r.questionText;
  }
  const repRows = Object.entries(rep).sort((a, b) => b[1].n - a[1].n).slice(0, 20);

  // Ritmo: cenas por dia em que a pessoa jogou.
  let pace = null;
  if (priv) {
    const perDay = [];
    for (const p of Object.values(priv.people)) {
      const days = new Map();
      for (const d of p.sceneDays || []) days.set(d, (days.get(d) || 0) + 1);
      for (const n of days.values()) perDay.push(n);
    }
    perDay.sort((a, b) => a - b);
    const q = (f) => perDay[Math.floor((perDay.length - 1) * f)] || 0;
    pace = { days: perDay.length, med: q(0.5), p90: q(0.9), one: perDay.filter((n) => n === 1).length };
  }

  const NEED = '<p class="db-lead">Precisa do deploy novo de <code>moderateUser</code>.</p>';
  root.innerHTML = `
    <div class="ez-page wide">
      <header class="ez-hero">
        <div>
          <h1>Aprendizado</h1>
          <p class="ez-lead">Onde o conteúdo está difícil, fácil demais, ou faz a pessoa parar.</p>
        </div>
        <div class="ez-hero-actions"><button type="button" class="btn btn-secondary" id="lp-reload">Recarregar</button></div>
      </header>
      <p class="db-hint">Acerto: <span class="rv-pill sm ok">ok</span> entre 60% e 94% · <span class="rv-pill sm warn">95%+</span> fácil demais? · <span class="rv-pill sm bad">abaixo de 60%</span> difícil demais? · sem cor = menos de ${MIN} respostas. O número pequeno ao lado é quantas respostas.</p>

      ${card('Acerto por tipo de questão', 'qual formato confunde em cada modo', priv ? modeTable(byModeKey(priv.byType.correct, priv.byType.total), TYPE_LABEL, 'Tipo') : NEED)}
      ${card('Acerto por parte da Bíblia', '', priv ? modeTable(byModeKey(priv.byDomain.correct, priv.byDomain.total), DOMAIN_LABEL, 'Parte') : NEED)}

      <div class="db-grid two">
        ${card('Trilhas: acerto do mais baixo ao mais alto', `só trilhas com ${MIN}+ respostas`, priv ? (trails.length ? `<div class="table-wrap"><table class="data-table">
          <thead><tr><th>Trilha</th><th>Acerto</th></tr></thead>
          <tbody>${trails.map((x) => `<tr><td>${escapeHtml(title(x.slug))}</td><td>${accPill(x.c, x.t)}</td></tr>`).join('')}</tbody></table></div>` : '<p class="db-lead">Pouca resposta ainda.</p>') : NEED, false)}
        ${card('Ritmo', 'cenas por dia jogado', pace ? `<ul class="db-list">
          <li><span>Dias com cena (todas as pessoas)</span><strong>${pace.days}</strong></li>
          <li><span>Cenas num dia típico (mediana)</span><strong>${pace.med}</strong></li>
          <li><span>Dia forte (90% dos dias ficam abaixo)</span><strong>${pace.p90}</strong></li>
          <li><span>Dias com só 1 cena</span><strong>${pace.one} <small>(${pace.days ? Math.round((pace.one / pace.days) * 100) : 0}%)</small></strong></li>
        </ul><p class="db-lead" style="margin-top:12px">Se a maioria faz 1 cena por dia, a meta diária e o tamanho da cena estão certos para hábito curto.</p>` : NEED, false)}
      </div>

      <div class="db-grid two">
        ${card('Onde param', `última cena de quem não abre há 7+ dias · ${gone} pessoas`, stopRows.length ? `<div class="table-wrap"><table class="data-table">
          <thead><tr><th>Última cena</th><th>Pessoas</th><th>Cenas feitas (média)</th></tr></thead>
          <tbody>${stopRows.map(([k, v]) => `<tr><td><code>${escapeHtml(k)}</code></td><td>${v.n}</td><td>${Math.round(v.scenes / v.n)}</td></tr>`).join('')}</tbody></table></div>
          <p class="db-lead" style="margin-top:12px">Cena que aparece muito aqui com poucas cenas feitas = porta que não segura (1ª ou 2ª cena). Com muitas cenas feitas = fim natural de trilha.</p>` : '<p class="db-lead">Ninguém sumido.</p>', false)}
        ${card('Trilhas largadas', 'saíram da trilha pelo botão "sair"', leftRows.length ? `<div class="table-wrap"><table class="data-table">
          <thead><tr><th>Trilha</th><th>Largaram</th><th>De quem escolheu</th></tr></thead>
          <tbody>${leftRows.map((x) => `<tr><td>${escapeHtml(title(x.s))}</td><td>${x.left}</td><td>${Math.round((x.left / x.chosen) * 100)}%</td></tr>`).join('')}</tbody></table></div>` : '<p class="db-lead">Ninguém largou trilha.</p>', false)}
      </div>

      ${card('Onde saem no meio da cena', 'quem tocou em sair antes de terminar · conta a partir da próxima versão do app', exitRows.length ? `<div class="table-wrap"><table class="data-table">
        <thead><tr><th>Cena</th><th>Pessoas</th><th>Saídas</th><th>Pergunta em que saíram</th></tr></thead>
        <tbody>${exitRows.map(([k, v]) => `<tr><td><code>${escapeHtml(k)}</code></td><td>${v.people}</td><td>${v.times}</td><td><small>${escapeHtml(topAct(v.acts))}</small></td></tr>`).join('')}</tbody></table></div>
        <p class="db-lead" style="margin-top:12px">Mesma pergunta repetida (ex.: 3/6 ×5) = ponto que trava. A pessoa volta de onde parou.</p>` : '<p class="db-lead">Ainda sem saídas registradas (precisa do app novo).</p>')}

      ${card('Cenas com mais relato de erro', `${reports.length} relatos no total`, repRows.length ? `<div class="table-wrap"><table class="data-table">
        <thead><tr><th>Cena</th><th>Relatos</th><th>Abertos</th><th>Quem errou e relatou</th><th>Exemplo</th></tr></thead>
        <tbody>${repRows.map(([k, v]) => `<tr><td><code>${escapeHtml(k)}</code><br><small>${escapeHtml(title(v.trail))}</small></td><td>${v.n}</td><td>${v.open}</td><td>${v.wrong}</td><td><small>${escapeHtml(v.sample.slice(0, 120))}</small></td></tr>`).join('')}</tbody></table></div>
        <p class="db-lead" style="margin-top:12px">Muito relato de quem errou = pergunta ambígua ou gabarito discutível.</p>` : '<p class="db-lead">Sem relatos.</p>')}

      <p class="ez-hint">"Onde param" usa a última cena terminada; "Onde saem" usa a saída no meio da cena. Acerto conta respostas desde que o contador existe no aparelho.</p>
    </div>`;
  root.querySelector('#lp-reload')?.addEventListener('click', () => renderLearningPage(root));
}

export async function renderLearningPage(root) {
  if (getRole() !== 'admin') {
    root.innerHTML = '<div class="card"><p>Só administradores.</p></div>';
    return;
  }
  root.innerHTML = `<div class="ez-page wide"><div class="ez-skeleton">Lendo respostas…</div></div>`;
  try {
    const [priv, users, reports, trails] = await Promise.all([
      moderateUser({ action: 'funnelPrivate' }).then((r) => r.data).catch((e) => { console.warn(e); return null; }),
      listDocs(COL.users),
      listDocs(COL.reports).catch(() => []),
      listDocs(COL.trails).catch(() => []),
    ]);
    const titles = Object.fromEntries(trails.map((t) => [t.slug || t.id, t.title || t.name || '']));
    render(root, { priv, users, reports, titles });
  } catch (e) {
    console.error(e);
    root.innerHTML = `<div class="card"><p>Falhou: ${escapeHtml(e.message || String(e))}</p></div>`;
    showToast(e.message || 'Erro', 'error');
  }
}
