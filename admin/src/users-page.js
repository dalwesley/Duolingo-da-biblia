/**
 * Suporte (só admin): lista contas com Plus, aparelho, versão do app e último
 * acesso.
 *
 *   Abrir  → modal de leitura (perfil, Plus, relatos, console)
 *   Ficha  → modal de moderação (person-modal); as duas folhas trocam pelas abas do topo
 *
 * O e-mail não fica mais em `users/{uid}` (qualquer peregrino lê esse doc).
 * A coluna vem do login, via `moderateUser` action `emails`. O que sobrou no
 * perfil público entra só se o login não devolver e-mail.
 *
 * Só leitura, menos o Plus manual: o admin dá ou tira Plus no modal de
 * Suporte (`moderateUser` plusOn/plusOff: promocional no RevenueCat + espelho
 * em `users/{uid}`). O script continua para lote:
 *   node scripts/set_plus_active.mjs --uids UID --on --apply
 */
import { getFunctions, httpsCallable } from 'firebase/functions';
import { app } from './firebase.js';
import { COL, formatDate, getAppRelease, getDocById, getUserWithPlus, listDocs, listUsersWithPlus, listWhere } from './db.js';
import { getRole } from './roles.js';
import { bindModalDismiss, callableErrorText, confirmAction, escapeHtml, showModalElement, showToast } from './ui.js';
import { openPersonModal, accountTabsHtml } from './person-modal.js';

const moderateUser = httpsCallable(getFunctions(app, 'us-central1'), 'moderateUser');

const GIFT_CODE = /^[A-Z0-9]{8}$/;

/** Builds até aqui perdem a trilha da cena emprestada no cache (A Promessa). */
const OLD_BUILD_MAX = 39;
const DAY_MS = 24 * 3600 * 1000;

// Filtros rápidos em grupos. Chip com 0 contas some (a não ser o ativo).
const FILTER_GROUPS = [
  {
    label: 'Uso',
    items: [
      { key: 'all', label: 'Todos' },
      { key: 'active7', label: 'Ativos 7 dias' },
      { key: 'gone', label: 'Sumiu', title: 'Ativa 3 dias ou mais (cena ou leitura) e não aparece há mais de 7' },
      { key: 'first', label: 'Parou na 1ª cena', title: 'No máximo 1 cena e conta com mais de 1 dia' },
      { key: 'noIntro', label: 'Sem introdução', title: 'Criou a conta antes de terminar a introdução (ex.: "Já tenho conta") e não concluiu cena' },
      { key: 'noQuiz', label: 'Antes das perguntas', title: 'Fez a introdução, não chegou às perguntas da 1ª cena e não concluiu cena' },
      { key: 'leftScene', label: 'Largou a 1ª cena', title: 'Fez a introdução, chegou às perguntas da 1ª cena e não concluiu nenhuma' },
      { key: 'bible', label: 'Só Bíblia', title: 'Lê a Bíblia no app e nunca fez cena' },
      { key: 'advent', label: 'No Advento' },
      { key: 'fornalha', label: 'Jogou Fornalha', title: 'Jogou a Fornalha ao menos um dia' },
      { key: 'duel', label: 'Jogou Desafio', title: 'Desafiou ou foi desafiada ao menos uma vez' },
      { key: 'challenger', label: 'Desafiou alguém', title: 'Começou ao menos um Desafio' },
    ],
  },
  {
    label: 'Conta',
    items: [
      { key: 'plus', label: 'Plus' },
      { key: 'trial', label: 'Em teste' },
      { key: 'moderated', label: 'Suspensos', title: 'Suspensa ou inativa' },
    ],
  },
  {
    label: 'App',
    items: [
      { key: 'android', label: 'Android' },
      { key: 'ios', label: 'iOS' },
      { key: 'outdated', label: 'Desatualizado', title: 'Build abaixo do mais novo da loja' },
      { key: 'old', label: `Build ≤ ${OLD_BUILD_MAX}`, title: 'Build antigo: perde cenas emprestadas' },
    ],
  },
];

const TIMELINE_ICON = {
  account: '🔑',
  app: '📱',
  scene: '🎬',
  trail: '🧭',
  bible: '📖',
  invite: '✉️',
  plus: '⭐',
  together: '🤝',
  gift: '🎁',
  report: '⚑',
  moderation: '🛡️',
  season: '🕯️',
  fornalha: '🔥',
  duel: '⚔️',
};

const PLATFORM_LABEL = {
  android: 'Android',
  ios: 'iOS',
  web: 'Web',
  macos: 'macOS',
  windows: 'Windows',
  linux: 'Linux',
};

const MAIN_FIELDS = [
  ['name', 'Nome'],
  ['email', 'E-mail'],
  ['platform', 'Aparelho'],
  ['appVersion', 'Versão do app'],
  ['authProvider', 'Login'],
  ['plusActive', 'Peregrino+'],
  ['plusInTrial', 'Em teste grátis'],
  ['supporter', 'Selo de apoiador'],
  ['pioneerCounted', 'Pioneiro contado'],
  ['xp', 'Passos (total)'],
  ['weeklyXp', 'Passos na semana'],
  ['streak', 'Sequência'],
  ['bestStreak', 'Melhor sequência'],
  ['firstOpenDate', 'Criado (1º acesso)'],
  ['lastSeenDate', 'Visto por último'],
  ['updatedAt', 'Atualizado'],
];

const SORT_COLS = [
  { key: 'name', label: 'Nome' },
  { key: 'email', label: 'E-mail' },
  { key: 'appVersion', label: 'App', title: 'Aparelho e versão' },
  { key: 'plus', label: 'Plus' },
  { key: 'scenes', label: 'Cenas', num: true, title: 'Cenas concluídas' },
  { key: 'streak', label: 'Sequência', num: true, title: 'Sequência atual de dias com cena' },
  { key: 'bible', label: 'Bíblia', num: true, title: 'Capítulos da Bíblia lidos no app' },
  { key: 'days', label: 'Dias', num: true, title: 'Dias ativos: com cena ou com leitura da Bíblia' },
  { key: 'accuracy', label: 'Acerto', num: true },
  { key: 'social', label: 'Social' },
  { key: 'created', label: 'Criado' },
  { key: 'seen', label: 'Último acesso' },
];

function displayName(u) {
  return u.userName || u.name || u.displayName || '(sem nome)';
}

/** App grava dias como YYYY-MM-DD; Timestamp também aparece em alguns campos. */
function dayKey(raw) {
  if (raw == null || raw === '') return '';
  if (typeof raw?.toDate === 'function') return raw.toDate().toISOString().slice(0, 10);
  const s = String(raw);
  if (/^\d{4}-\d{2}-\d{2}/.test(s)) return s.slice(0, 10);
  const d = new Date(s);
  return Number.isNaN(d.getTime()) ? '' : d.toISOString().slice(0, 10);
}

function dayLabel(raw) {
  const key = dayKey(raw);
  if (!key) return '—';
  const [y, m, d] = key.split('-');
  return `${d}/${m}/${y}`;
}

function shortDay(ms) {
  const d = new Date(ms);
  return `${String(d.getDate()).padStart(2, '0')}/${String(d.getMonth() + 1).padStart(2, '0')}`;
}

function expiresMs(u) {
  const raw = u.plusExpiresAt;
  if (!raw) return null;
  const ms = typeof raw?.toMillis === 'function' ? raw.toMillis() : Date.parse(raw);
  return Number.isNaN(ms) ? null : ms;
}

/**
 * Estado do Plus para a lista. O webhook grava teste, data e renovação;
 * conta ligada pelo script não tem `plusSource` (sem data, "manual").
 */
export function plusState(u, now = Date.now()) {
  if (!u.plusActive) return { kind: 'none', label: 'não', tone: '' };
  const exp = expiresMs(u);
  if (u.plusSource !== 'revenuecat' && !exp) {
    return { kind: 'manual', label: 'Plus · manual', tone: 'plus', title: 'Ligado pelo script, sem dados do RevenueCat' };
  }
  if (exp && exp < now) {
    return { kind: 'stale', label: `Plus · venceu ${shortDay(exp)}`, tone: 'bad', title: 'Data passou e nenhum evento desligou o Plus' };
  }
  const until = exp ? ` ${shortDay(exp)}` : '';
  if (u.plusInTrial) {
    const left = exp ? Math.max(0, Math.ceil((exp - now) / DAY_MS)) : null;
    return {
      kind: 'trial',
      label: `Teste · até${until}`,
      tone: 'warn',
      title: left != null ? `${left} dia(s) de teste restantes` : 'Em teste grátis',
    };
  }
  if (u.plusWillRenew === false) {
    return { kind: 'canceled', label: `Cancelou · vence${until}`, tone: 'warn', title: 'Não renova' };
  }
  return { kind: 'paid', label: exp ? `Plus · renova${until}` : 'Plus', tone: 'ok' };
}

function plusCell(u) {
  const st = plusState(u);
  const title = st.title ? ` title="${escapeHtml(st.title)}"` : '';
  return `<span class="rv-pill ${st.tone} sm"${title}>${escapeHtml(st.label)}</span>`;
}

function scenesDone(u) {
  return Array.isArray(u.completedMissions) ? u.completedMissions.length : 0;
}

/** Capítulos da Bíblia marcados como lidos (`readBibleChapters`, perfil público). */
function chaptersRead(u) {
  return Array.isArray(u.readBibleChapters) ? u.readBibleChapters.length : 0;
}

/** Dias em que a pessoa jogou (`playDates`, YYYY-MM-DD). */
function playDayKeys(u) {
  return Array.isArray(u.playDates) ? [...new Set(u.playDates.map(dayKey).filter(Boolean))] : [];
}

/**
 * Dias em que leu ao menos um capítulo. Vem do servidor (`funnelPrivate`,
 * private/data.bibleChapterReadOn) em `u.readDays`; sem ele, só o último dia
 * de leitura do perfil público.
 */
function readDayKeys(u) {
  if (Array.isArray(u.readDays)) return u.readDays.map(dayKey).filter(Boolean);
  const last = dayKey(u.lastBibleReadDate);
  return last && chaptersRead(u) ? [last] : [];
}

/** Dias diferentes com cena ou leitura da Bíblia. */
function activeDays(u) {
  return new Set([...playDayKeys(u), ...readDayKeys(u)]).size;
}

function daysAgo(raw) {
  const key = dayKey(raw);
  if (!key) return null;
  return Math.floor((Date.now() - Date.parse(`${key}T12:00:00Z`)) / DAY_MS);
}

/** Último dia em que a conta apareceu: perfil, senão o último dia jogado. */
function lastSeenKey(u) {
  const seen = dayKey(u.lastSeenDate);
  if (seen) return seen;
  const days = [...playDayKeys(u), ...readDayKeys(u)].sort();
  return days.at(-1) || dayKey(u.lastPlayedDate);
}

/** Acerto de toda a vida, em %. null sem respostas. */
function accuracy(u) {
  const total = Number(u.lifetimeQuestionsAnswered) || 0;
  if (!total) return null;
  return Math.round(((Number(u.lifetimeQuestionsCorrect) || 0) / total) * 100);
}

const DASH = '<span class="us-muted">—</span>';

function daysCell(u) {
  const n = activeDays(u);
  if (!n) return DASH;
  const play = playDayKeys(u).length;
  const read = readDayKeys(u).length;
  const partial = Array.isArray(u.readDays) ? '' : ' (leitura: só o último dia; servidor não respondeu)';
  const title = `${play} dia${play === 1 ? '' : 's'} com cena · ${read} com leitura${partial}`;
  return `<span title="${escapeHtml(title)}">${n}</span>`;
}

function accuracyCell(u) {
  const pct = accuracy(u);
  if (pct == null) return '<span class="us-muted">—</span>';
  const tone = pct >= 80 ? 'ok' : pct < 60 ? 'bad' : 'warn';
  const title = `${Number(u.lifetimeQuestionsCorrect) || 0} de ${Number(u.lifetimeQuestionsAnswered) || 0} respostas`;
  return `<span class="rv-pill ${tone} sm" title="${escapeHtml(title)}">${pct}%</span>`;
}

function inAdvent(u) {
  return Array.isArray(u.joinedWalks) && u.joinedWalks.some((w) => String(w).startsWith('advento'));
}

/** Dias de Fornalha e Desafios, vindos do servidor (`funnelSocial`). */
function fornalhaDays(u) {
  return Array.isArray(u.fornalhaDays) ? u.fornalhaDays.length : 0;
}

function duelCount(u) {
  return Number(u.duels?.n) || 0;
}

function duelStarted(u) {
  return Number(u.duels?.started) || 0;
}

/** Grupo (`activeRoomCode`), Companhia (`companionCodes`), Advento, Fornalha e Desafio. */
function socialTags(u) {
  const out = [];
  const fd = fornalhaDays(u);
  if (fd) out.push([`Fornalha ${fd}`, `Jogou a Fornalha em ${fd} dia(s); último ${u.fornalhaDays[fd - 1]}`]);
  const dn = duelCount(u);
  if (dn) out.push([`Desafio ${dn}`, `${dn} Desafio(s); começou ${duelStarted(u)}, foi desafiada em ${dn - duelStarted(u)}`]);
  if (u.activeRoomCode) out.push(['Grupo', `Grupo ${u.activeRoomCode}`]);
  if (Array.isArray(u.companionCodes) && u.companionCodes.length) out.push(['Companhia', `${u.companionCodes.length} código(s) de Companhia`]);
  if (inAdvent(u)) out.push(['Advento', 'Entrou no Advento']);
  return out;
}

function socialCell(u) {
  const tags = socialTags(u);
  if (!tags.length) return '<span class="us-muted">—</span>';
  return `<span class="us-pills">${tags.map(([label, title]) => `<span class="rv-pill sm" title="${escapeHtml(title)}">${escapeHtml(label)}</span>`).join('')}</span>`;
}

/**
 * Situação de moderação vinda de `moderation/{uid}` e dos avisos em
 * `moderation_log`. Preenchida em loadList como `u.mod`.
 */
function modState(u) {
  const m = u.mod;
  if (!m) return null;
  const until = m.until?.toMillis?.() ?? (m.until ? Date.parse(m.until) : 0);
  if (m.state === 'banned') return { kind: 'banned', label: 'Inativa', tone: 'bad' };
  if (m.state === 'suspended' && (!until || until > Date.now())) {
    return { kind: 'suspended', label: until ? `Suspensa até ${shortDay(until)}` : 'Suspensa', tone: 'warn' };
  }
  if (m.warnings) return { kind: 'warned', label: m.warnings === 1 ? '1 aviso' : `${m.warnings} avisos`, tone: 'warn' };
  return null;
}

function nameCell(u) {
  const st = modState(u);
  const pill = st ? ` <span class="rv-pill ${st.tone} sm">${escapeHtml(st.label)}</span>` : '';
  return `${escapeHtml(displayName(u))}${pill}`;
}

/**
 * Conta sem cena concluída: onde parou antes da 1ª. `hasSeenOnboarding`
 * fica true ao firmar a introdução; `sceneGuideSeen` quando o guia da
 * cena chega às perguntas (ou é pulado). Null = já concluiu cena.
 */
function noSceneStage(u) {
  if (scenesDone(u)) return null;
  if (u.hasSeenOnboarding === false) return 'noIntro';
  if (u.hasSeenOnboarding !== true) return null;
  return u.sceneGuideSeen === true ? 'leftScene' : 'noQuiz';
}

const NO_SCENE_TITLE = {
  noIntro: 'Criou a conta antes de terminar a introdução',
  noQuiz: 'Fez a introdução e não chegou às perguntas da 1ª cena',
  leftScene: 'Chegou às perguntas da 1ª cena e não concluiu',
};

function scenesCell(u) {
  const n = scenesDone(u);
  if (!n) {
    const stage = noSceneStage(u);
    return stage ? `<span title="${escapeHtml(NO_SCENE_TITLE[stage])}">${DASH}</span>` : DASH;
  }
  const title = u.lastMissionSlug ? ` title="Última cena: ${escapeHtml(u.lastMissionSlug)}"` : '';
  return `<span${title}>${n}</span>`;
}

function streakCell(u) {
  const n = Number(u.streak) || 0;
  return n ? `🔥 ${n}` : DASH;
}

/** Mês corrente em Brasília ("YYYY-MM"), o mesmo do placar da Caravana. */
function brtMonth() {
  return new Date().toLocaleDateString('sv-SE', { timeZone: 'America/Sao_Paulo' }).slice(0, 7);
}

function bibleCell(u) {
  const n = chaptersRead(u);
  if (!n) return DASH;
  const last = dayKey(u.lastBibleReadDate);
  const tips = [];
  if (last) tips.push(`Última leitura: ${dayLabel(last)}`);
  // Placar Leitura do mês: só capítulo com data (ficou o tempo mínimo aberto
  // ou foi ouvido). Servidor antigo não manda readMonths: mostra só o total.
  let board = '';
  if (u.readMonths && typeof u.readMonths === 'object') {
    const m = Number(u.readMonths[brtMonth()]) || 0;
    board = ` <span style="color: var(--muted)">· ${m} no placar</span>`;
    tips.push('Placar Leitura do mês conta só capítulo lido com calma ou ouvido; marcado rápido demais fica de fora.');
  }
  const title = tips.length ? ` title="${escapeHtml(tips.join(' — '))}"` : '';
  return `<span${title}>${n} cap.${board}</span>`;
}

/** Aparelho e versão juntos: `Android 1.1.1`. */
function appCell(u, latestBuild) {
  const hasPlatform = !!platformKey(u);
  const hasVersion = !!versionLabel(u);
  if (!hasPlatform && !hasVersion) return DASH;
  return `<span class="us-app">${hasPlatform ? platformCell(u) : ''}${hasVersion ? versionCell(u, latestBuild) : ''}</span>`;
}

function buildOf(u) {
  const b = Number(String(u.buildNumber || '').trim());
  const raw = b || Number(String(u.appVersion || '').match(/\((\d+)\)/)?.[1] || 0);
  // iOS usa 1000 + build (1051 = build 51): compara tudo na mesma régua.
  return raw >= 1000 ? raw - 1000 : raw;
}

/** Marcas que os filtros rápidos usam (uma string por linha). */
function rowTags(u, latestBuild) {
  const tags = [];
  const st = plusState(u);
  if (st.kind !== 'none') tags.push('plus');
  if (st.kind === 'trial') tags.push('trial');
  const seen = dayKey(u.lastSeenDate);
  if (seen && Date.now() - Date.parse(`${seen}T12:00:00Z`) <= 7 * DAY_MS) tags.push('active7');
  const away = daysAgo(lastSeenKey(u));
  if (activeDays(u) >= 3 && away != null && away > 7) tags.push('gone');
  const age = daysAgo(createdKey(u));
  if (scenesDone(u) <= 1 && age != null && age >= 1) tags.push('first');
  const stage = noSceneStage(u);
  if (stage) tags.push(stage);
  if (!scenesDone(u) && chaptersRead(u)) tags.push('bible');
  if (inAdvent(u)) tags.push('advent');
  if (fornalhaDays(u)) tags.push('fornalha');
  if (duelCount(u)) tags.push('duel');
  if (duelStarted(u)) tags.push('challenger');
  const mod = modState(u)?.kind;
  if (mod === 'suspended' || mod === 'banned') tags.push('moderated');
  const pk = platformKey(u);
  if (pk) tags.push(pk);
  const b = buildOf(u);
  if (b && latestBuild && b < latestBuild) tags.push('outdated');
  if (b && b <= OLD_BUILD_MAX) tags.push('old');
  return tags.join(' ');
}

function platformKey(u) {
  return String(u.platform || '').toLowerCase();
}

function platformCell(u) {
  const key = platformKey(u);
  if (!key) return '—';
  const label = PLATFORM_LABEL[key] || key;
  const tone = key === 'ios' ? 'ok' : key === 'android' ? 'warn' : '';
  return `<span class="rv-pill ${tone} sm">${escapeHtml(label)}</span>`;
}

/** Ex.: `1.4.2` — versão do perfil do app, sem o build. */
function versionLabel(u) {
  return String(u?.appVersion || '').trim();
}

function versionCell(u, latestBuild = 0) {
  const label = versionLabel(u);
  if (!label) return '—';
  const b = buildOf(u);
  const tone = b && b <= OLD_BUILD_MAX ? ' is-old' : b && latestBuild && b < latestBuild ? ' is-outdated' : '';
  const title = tone === ' is-old'
    ? ' title="Build antigo: perde cenas emprestadas. Peça para atualizar."'
    : tone ? ` title="Já existe o build ${latestBuild}"` : '';
  return `<code class="us-uid${tone}"${title}>${escapeHtml(label)}</code>`;
}

function fmt(v, key, u = null) {
  if (key === 'platform') return platformCell({ platform: v });
  if (key === 'appVersion') return versionCell(u || { appVersion: v });
  if (v === true) return '<span class="rv-pill ok sm">sim</span>';
  if (v === false) return '<span class="rv-pill sm">não</span>';
  if (v == null || v === '') return '—';
  if (typeof v?.toDate === 'function') return escapeHtml(formatDate(v));
  if (typeof v === 'object') return `<code>${escapeHtml(JSON.stringify(v).slice(0, 140))}</code>`;
  return escapeHtml(String(v));
}

function sortValue(u, key) {
  switch (key) {
    case 'name':
      return displayName(u).toLowerCase();
    case 'email':
      return String(u.email || '').toLowerCase();
    case 'platform':
      return platformKey(u);
    case 'appVersion':
      return versionLabel(u).toLowerCase();
    case 'plus': {
      const order = { none: 0, stale: 1, manual: 2, trial: 3, canceled: 4, paid: 5 };
      return order[plusState(u).kind] ?? 0;
    }
    case 'scenes':
      return scenesDone(u);
    case 'streak':
      return Number(u.streak) || 0;
    case 'bible':
      return chaptersRead(u);
    case 'days':
      return activeDays(u);
    case 'accuracy':
      return accuracy(u) ?? '';
    case 'social':
      return socialTags(u).length;
    case 'created':
      return dayKey(createdKey(u));
    case 'seen':
      return dayKey(u.lastSeenDate);
    default:
      return '';
  }
}

// firstOpenDate stays null until the first scene; fall back to the first seen day.
function createdKey(u) {
  return u.firstOpenDate || u.lastSeenDate || null;
}

function sortUsers(users, key, dir) {
  const mult = dir === 'asc' ? 1 : -1;
  return [...users].sort((a, b) => {
    const av = sortValue(a, key);
    const bv = sortValue(b, key);
    if (av === '' && bv !== '') return 1;
    if (bv === '' && av !== '') return -1;
    if (typeof av === 'number' && typeof bv === 'number') return (av - bv) * mult;
    return String(av).localeCompare(String(bv), 'pt-BR') * mult;
  });
}

function sortTh(col, sort) {
  const active = sort.key === col.key;
  const arrow = active ? (sort.dir === 'asc' ? ' ↑' : ' ↓') : '';
  const aria = active ? ` aria-sort="${sort.dir === 'asc' ? 'ascending' : 'descending'}"` : '';
  const title = `${col.title ? `${col.title}. ` : ''}Ordenar por ${col.label.toLowerCase()}`;
  return `<th class="sortable${col.num ? ' us-num' : ''}${active ? ' is-sorted' : ''}" data-sort="${col.key}"${aria} title="${escapeHtml(title)}">${escapeHtml(col.label)}${arrow}</th>`;
}

function rawJson(obj) {
  return JSON.stringify(
    obj,
    (k, v) => (v && typeof v === 'object' && typeof v.toDate === 'function' ? v.toDate().toISOString() : v),
    2,
  );
}

function copyBtn(text, label = 'Copiar') {
  return `<button type="button" class="btn btn-ghost btn-sm" data-copy="${escapeHtml(text)}">${escapeHtml(label)}</button>`;
}

async function reportsFor(uid) {
  const tag = (kind) => (list) => list.map((r) => ({ ...r, kind }));
  const parts = await Promise.all([
    listWhere(COL.userReports, 'targetUid', uid).then(tag('denunciada')).catch(() => []),
    listWhere(COL.userReports, 'reporterUid', uid).then(tag('denunciou')).catch(() => []),
    listWhere(COL.appReports, 'uid', uid).then(tag('problema no app')).catch(() => []),
    listWhere(COL.reports, 'uid', uid).then(tag('erro em pergunta')).catch(() => []),
  ]);
  return parts.flat();
}

/**
 * Modal de suporte (só leitura): perfil, aparelho, Plus, relatos.
 * Diferente da Ficha, que é moderação.
 */
async function openSupportModal({ uid, user: known, onOpenFicha } = {}) {
  const modal = document.getElementById('modal');
  if (!modal || !uid) return;

  modal.innerHTML = `
    <div class="modal-backdrop qs-backdrop">
      <div class="modal-card card qs-modal us-modal" role="dialog" aria-modal="true">
        <header class="qs-head">
          <div>
            <p class="simple-kicker">Suporte</p>
            <h2>Carregando…</h2>
          </div>
          <button type="button" class="modal-close" aria-label="Fechar">×</button>
        </header>
        <div class="ez-skeleton">Buscando conta…</div>
      </div>
    </div>`;
  showModalElement(modal);
  let closed = false;
  const close = bindModalDismiss(modal, () => {
    closed = true;
  });
  // Cada render troca o innerHTML: religa fechar (Esc já está no document).
  const wireClose = () => {
    modal.querySelector('.modal-close')?.addEventListener('click', close);
    modal.querySelector('.modal-backdrop')?.addEventListener('click', (e) => {
      if (e.target.classList.contains('modal-backdrop')) close();
    });
  };

  try {
    let u = known;
    if (!u || u.id !== uid) {
      u = await getUserWithPlus(uid);
      if (closed) return;
      if (!u) {
        modal.innerHTML = `
          <div class="modal-backdrop qs-backdrop">
            <div class="modal-card card qs-modal us-modal" role="dialog" aria-modal="true">
              <header class="qs-head">
                <div>
                  <p class="simple-kicker">Suporte</p>
                  <h2>Conta não encontrada</h2>
                  <p class="pm-sub"><code>${escapeHtml(uid)}</code></p>
                </div>
                <button type="button" class="modal-close" aria-label="Fechar">×</button>
              </header>
              <p class="ez-hint">Não há perfil em <code>users</code> com este uid. A conta pode ter sido excluída.</p>
            </div>
          </div>`;
        wireClose();
        return;
      }
      if (known?.email) u.email = known.email;
      if (known?.platform && !u.platform) u.platform = known.platform;
      if (known?.appVersion && !u.appVersion) {
        u.appVersion = known.appVersion;
        u.buildNumber = known.buildNumber || u.buildNumber;
      }
    }
    const reports = await reportsFor(uid);
    if (closed) return;
    const name = displayName(u);
    const rest = Object.fromEntries(
      Object.entries(u).filter(
        ([k]) => k !== 'id' && k !== 'buildNumber' && !MAIN_FIELDS.some(([f]) => f === k),
      ),
    );
    modal.innerHTML = `
      <div class="modal-backdrop qs-backdrop">
        <div class="modal-card card qs-modal us-modal" role="dialog" aria-modal="true">
          <header class="qs-head">
            <div>
              <p class="simple-kicker">Suporte</p>
              <h2>${escapeHtml(name)}</h2>
              <p class="pm-sub"><code>${escapeHtml(uid)}</code> ${copyBtn(uid, 'Copiar uid')}</p>
            </div>
            ${onOpenFicha ? accountTabsHtml('support') : ''}
            <button type="button" class="modal-close" aria-label="Fechar">×</button>
          </header>
          <ul class="db-list us-fields">
            <li><span>Situação do Plus</span><strong>${plusCell(u)}</strong></li>
            ${MAIN_FIELDS.map(([k, label]) => `<li><span>${escapeHtml(label)}</span><strong>${fmt(u[k], k, u)}</strong></li>`).join('')}
            <li><span>Cenas concluídas</span><strong>${scenesDone(u)}</strong></li>
          </ul>
          <div class="us-actions">
            ${getRole() === 'admin'
              ? `<p class="ez-hint">Plus de cortesia ou teste: abre o Plus no aparelho (promocional no RevenueCat) e fica no histórico. Tirar não mexe em assinatura paga.</p>
            <select data-plus-days aria-label="Prazo do Plus">
              <option value="7">7 dias</option>
              <option value="30" selected>30 dias</option>
              <option value="90">90 dias</option>
              <option value="365">1 ano</option>
            </select>
            <input class="us-plus-reason" data-plus-reason placeholder="Motivo (ex.: teste no Redmi)" maxlength="200" />
            <button type="button" class="btn btn-primary btn-sm" data-plus="on">Dar Plus</button>
            <button type="button" class="btn btn-ghost btn-sm" data-plus="off">Tirar Plus</button>
            <p class="ez-hint">Pastor / missionário (grátis, por contato): Plus por 1 ano, renovável. Uma bolsa por igreja.</p>
            <input data-pastor="church" placeholder="Igreja" maxlength="120" />
            <input data-pastor="city" placeholder="Cidade / UF" maxlength="80" />
            <input data-pastor="link" placeholder="Link (Instagram, site ou CNPJ)" maxlength="300" />
            <button type="button" class="btn btn-primary btn-sm" data-pastor-btn="on">Dar bolsa pastoral</button>
            <button type="button" class="btn btn-ghost btn-sm" data-pastor-btn="off">Tirar bolsa</button>`
              : '<p class="ez-hint">Plus vem do webhook RevenueCat. Só admin dá ou tira Plus manual.</p>'}
            <a class="btn btn-ghost btn-sm" target="_blank" rel="noopener" href="https://console.firebase.google.com/project/${escapeHtml(import.meta.env.VITE_FIREBASE_PROJECT_ID || 'trilha-biblia')}/firestore/data/~2Fusers~2F${encodeURIComponent(uid)}">Abrir no Console ↗</a>
          </div>
          <h4 class="us-sub">Linha do tempo</h4>
          <div id="us-timeline"><p class="ez-hint">Carregando…</p></div>
          <h4 class="us-sub">Relatos</h4>
          ${reports.length
            ? `<ul class="db-list">${reports.map((r) => `<li><span>${escapeHtml(r.kind)} · ${escapeHtml(r.reason || r.category || '')} ${r.comment ? `— ${escapeHtml(String(r.comment).slice(0, 120))}` : ''}</span><strong>${escapeHtml(r.status || 'open')} · ${escapeHtml(formatDate(r.createdAt, { time: false }))}</strong></li>`).join('')}</ul>`
            : '<p class="ez-hint">Nenhum relato feito por esta conta ou contra ela.</p>'}
          <details class="qs-advanced">
            <summary>Todos os campos</summary>
            <pre class="us-raw">${escapeHtml(rawJson(rest))}</pre>
          </details>
        </div>
      </div>`;
    wireClose();
    modal.querySelectorAll('[data-copy]').forEach((btn) => {
      btn.addEventListener('click', async () => {
        try {
          await navigator.clipboard.writeText(btn.dataset.copy);
          showToast('Copiado');
        } catch {
          showToast(btn.dataset.copy, 'info');
        }
      });
    });
    modal.querySelectorAll('[data-plus]').forEach((btn) => {
      btn.addEventListener('click', async () => {
        const on = btn.dataset.plus === 'on';
        const reason = modal.querySelector('[data-plus-reason]')?.value.trim() || '';
        if (reason.length < 3) {
          showToast('Escreva o motivo (fica no histórico).', 'error');
          modal.querySelector('[data-plus-reason]')?.focus();
          return;
        }
        const days = Number(modal.querySelector('[data-plus-days]')?.value || 30);
        if (!on && !confirm(`Tirar o Plus manual de ${name}?`)) return;
        modal.querySelectorAll('[data-plus]').forEach((b) => { b.disabled = true; });
        try {
          const { data } = await moderateUser({ uid, action: on ? 'plusOn' : 'plusOff', days, reason });
          const rc = data?.details?.revenueCat;
          showToast(
            rc
              ? (on ? `Plus ligado por ${days} dias` : 'Plus manual desligado')
              : `Gravado no banco, mas o RevenueCat falhou: ${data?.details?.revenueCatError || '?'}`,
            rc ? 'success' : 'error',
          );
          close();
          openSupportModal({ uid, onOpenFicha });
        } catch (e) {
          showToast(e.message || String(e), 'error');
          modal.querySelectorAll('[data-plus]').forEach((b) => { b.disabled = false; });
        }
      });
    });
    modal.querySelectorAll('[data-pastor-btn]').forEach((btn) => {
      btn.addEventListener('click', async () => {
        const on = btn.dataset.pastorBtn === 'on';
        const val = (k) => modal.querySelector(`[data-pastor="${k}"]`)?.value.trim() || '';
        const payload = { uid, action: on ? 'pastorOn' : 'pastorOff', church: val('church'), city: val('city'), link: val('link') };
        if (on && (payload.church.length < 2 || payload.city.length < 2 || payload.link.length < 5)) {
          showToast('Preencha igreja, cidade e link.', 'error');
          return;
        }
        if (!on && !confirm(`Tirar a bolsa pastoral de ${name}?`)) return;
        const send = async (force) => {
          const { data } = await moderateUser({ ...payload, ...(force ? { force: true } : {}) });
          const rc = data?.details?.revenueCat;
          showToast(
            rc ? (on ? 'Bolsa pastoral ligada por 1 ano' : 'Bolsa pastoral desligada') : `Gravado, mas o RevenueCat falhou: ${data?.details?.revenueCatError || '?'}`,
            rc ? 'success' : 'error',
          );
        };
        modal.querySelectorAll('[data-pastor-btn]').forEach((b) => { b.disabled = true; });
        try {
          try {
            await send(false);
          } catch (e) {
            // Igreja que já tem bolsa: pergunta antes de dar a segunda.
            if (!String(e.code || '').includes('already-exists') || !confirm(`${e.message}`)) throw e;
            await send(true);
          }
          close();
          openSupportModal({ uid, onOpenFicha });
        } catch (e) {
          showToast(e.message || String(e), 'error');
          modal.querySelectorAll('[data-pastor-btn]').forEach((b) => { b.disabled = false; });
        }
      });
    });
    modal.querySelector('[data-account-tab="ficha"]')?.addEventListener('click', () => {
      close();
      onOpenFicha?.(uid, name);
    });
    loadTimeline(modal.querySelector('#us-timeline'), uid, () => closed, (other) => {
      close();
      openSupportModal({ uid: other, onOpenFicha });
    });
  } catch (e) {
    close();
    showToast(e.message || String(e), 'error');
  }
}

function timelineHtml(events) {
  if (!events.length) return '<p class="ez-hint">Nada registrado para esta conta.</p>';
  return `<ol class="us-timeline">
    ${events.map((e) => {
      const when = new Date(e.at);
      const date = Number.isNaN(when.getTime()) ? '' : when.toLocaleDateString('pt-BR', { day: '2-digit', month: '2-digit', year: '2-digit' })
        + (e.timed ? ` ${when.toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit', timeZone: 'America/Sao_Paulo' })}` : '');
      const link = e.uid ? ` <button type="button" class="us-tl-link" data-tl-uid="${escapeHtml(e.uid)}" title="Abrir esta conta">${escapeHtml(e.uid.slice(0, 6))}…</button>` : '';
      return `<li class="us-tl-${escapeHtml(e.kind)}">
        <time>${escapeHtml(date)}</time>
        <span class="us-tl-icon" aria-hidden="true">${TIMELINE_ICON[e.kind] || '•'}</span>
        <span>${escapeHtml(e.text)}${e.detail ? ` <small>${escapeHtml(e.detail)}</small>` : ''}${link}</span>
      </li>`;
    }).join('')}
  </ol>`;
}

async function loadTimeline(el, uid, isClosed, openOther) {
  if (!el) return;
  try {
    const { data } = await moderateUser({ action: 'timeline', uid });
    if (isClosed()) return;
    el.innerHTML = timelineHtml(data?.events || []);
    el.querySelectorAll('[data-tl-uid]').forEach((b) => b.addEventListener('click', () => openOther(b.dataset.tlUid)));
  } catch (e) {
    if (isClosed()) return;
    el.innerHTML = `<p class="ez-hint">Linha do tempo indisponível (${escapeHtml(e.message || String(e))}). A função <code>moderateUser</code> precisa do deploy novo.</p>`;
  }
}

function giftCard(g) {
  const used = Boolean(g.toUid);
  return `
    <section class="db-card wide ${used ? '' : 'ok'}">
      <header>
        <h3>Passe <code>${escapeHtml(g.id)}</code></h3>
        <span>
          <span class="rv-pill ${used ? '' : 'ok'}">${used ? 'resgatado' : 'livre'}</span>
          <button type="button" class="btn btn-ghost btn-sm" data-clear-results>Fechar</button>
        </span>
      </header>
      <ul class="db-list">
        <li><span>De</span><strong>${escapeHtml(g.fromName || '—')} <code>${escapeHtml(g.fromUid || '')}</code></strong></li>
        <li><span>Trilha</span><strong>${escapeHtml(g.trailSlug || '(quem recebe escolhe)')}</strong></li>
        <li><span>Mês</span><strong>${escapeHtml(g.month || '—')}</strong></li>
        <li><span>Criado</span><strong>${fmt(g.createdAt)}</strong></li>
        <li><span>Para</span><strong>${used ? `${escapeHtml(g.toName || '')} <code>${escapeHtml(g.toUid)}</code>` : '—'}</strong></li>
        <li><span>Resgatado</span><strong>${fmt(g.redeemedAt)}</strong></li>
      </ul>
      ${used
        ? `<p class="us-actions"><button type="button" class="btn btn-secondary btn-sm" data-ficha="${escapeHtml(g.toUid)}" data-ficha-name="${escapeHtml(g.toName || '')}">Ficha de quem resgatou</button></p>`
        : ''}
    </section>`;
}

/** Texto inicial da mensagem por filtro (o admin edita antes de mandar). */
const MESSAGE_PRESET = {
  first: {
    title: 'Sua próxima cena te espera',
    body: 'Leva uns 3 minutos. Volte para o caminho e veja o que vem depois.',
  },
  gone: {
    title: 'O caminho continua aqui',
    body: 'Sua sequência pode recomeçar hoje. Uma cena basta.',
  },
};
const MESSAGE_TITLE_MAX = 60;
const MESSAGE_BODY_MAX = 180;

/**
 * Push da equipe para as contas visíveis na lista (`moderateUser` action
 * `message`). Primeiro conta quem recebe (dryRun), depois manda.
 */
function openMessageModal({ uids, segment, filterKey }) {
  const modal = document.getElementById('modal');
  if (!modal || !uids.length) return;
  const preset = MESSAGE_PRESET[filterKey] || { title: '', body: '' };
  modal.innerHTML = `
    <div class="modal-backdrop qs-backdrop">
      <div class="modal-card card qs-modal us-modal" role="dialog" aria-modal="true">
        <header class="qs-head">
          <div>
            <p class="simple-kicker">Mensagem da equipe</p>
            <h2>${uids.length} conta${uids.length === 1 ? '' : 's'} · ${escapeHtml(segment)}</h2>
          </div>
          <button type="button" class="modal-close" aria-label="Fechar">×</button>
        </header>
        <p class="ez-hint">Chega como notificação no celular. O toque abre o início do app. Fica de fora: equipe, conta suspensa ou inativa, quem já recebeu mensagem nos últimos 7 dias e quem não tem aparelho registrado.</p>
        <label class="us-msg-field">Título <small data-count="title"></small>
          <input data-msg="title" maxlength="${MESSAGE_TITLE_MAX}" value="${escapeHtml(preset.title)}" autocomplete="off" />
        </label>
        <label class="us-msg-field">Texto <small data-count="body"></small>
          <textarea data-msg="body" rows="3" maxlength="${MESSAGE_BODY_MAX}">${escapeHtml(preset.body)}</textarea>
        </label>
        <p class="ez-hint" data-msg-reach>Contando quem recebe…</p>
        <div class="us-actions">
          <button type="button" class="btn btn-primary" data-msg-send disabled>Mandar</button>
          <button type="button" class="btn btn-ghost" data-msg-cancel>Cancelar</button>
        </div>
      </div>
    </div>`;
  showModalElement(modal);
  const close = bindModalDismiss(modal);
  modal.querySelector('[data-msg-cancel]')?.addEventListener('click', close);

  const field = (k) => modal.querySelector(`[data-msg="${k}"]`);
  const sendBtn = modal.querySelector('[data-msg-send]');
  const reachEl = modal.querySelector('[data-msg-reach]');
  let ready = 0;
  const paintCount = () => {
    for (const [k, max] of [['title', MESSAGE_TITLE_MAX], ['body', MESSAGE_BODY_MAX]]) {
      modal.querySelector(`[data-count="${k}"]`).textContent = `${field(k).value.trim().length}/${max}`;
    }
  };
  field('title').addEventListener('input', paintCount);
  field('body').addEventListener('input', paintCount);
  paintCount();

  const reachText = (d) => {
    const out = [
      d.team ? `${d.team} da equipe` : '',
      d.moderated ? `${d.moderated} suspensa(s)/inativa(s)` : '',
      d.recent ? `${d.recent} já recebeu(ram) nos últimos 7 dias` : '',
      d.noToken ? `${d.noToken} sem aparelho registrado` : '',
    ].filter(Boolean).join(' · ');
    return `<strong>${d.ready}</strong> de ${d.total} recebem${out ? ` · fora: ${out}` : ''}`;
  };

  moderateUser({ action: 'message', uids, dryRun: true })
    .then(({ data }) => {
      ready = data.ready || 0;
      reachEl.innerHTML = reachText(data);
      sendBtn.textContent = `Mandar para ${ready}`;
      sendBtn.disabled = !ready;
    })
    .catch((e) => {
      console.error(e);
      reachEl.textContent = `Não deu para contar: ${callableErrorText(e)}`;
    });

  sendBtn.addEventListener('click', async () => {
    const title = field('title').value.trim();
    const body = field('body').value.trim();
    if (title.length < 3) {
      showToast('Escreva o título', 'error');
      field('title').focus();
      return;
    }
    if (body.length < 5) {
      showToast('Escreva o texto', 'error');
      field('body').focus();
      return;
    }
    const ok = await confirmAction(`Mandar “${title}” para ${ready} conta${ready === 1 ? '' : 's'}?`, {
      confirmLabel: 'Mandar',
      danger: false,
    });
    if (!ok) return;
    sendBtn.disabled = true;
    sendBtn.textContent = 'Mandando…';
    try {
      const { data } = await moderateUser({ action: 'message', uids, title, body, segment });
      const dead = data.deadTokens ? ` · ${data.deadTokens} aparelho(s) sem app limpo(s)` : '';
      const failed = data.failed ? ` · ${data.failed} falharam (${Object.entries(data.errors || {}).map(([k, v]) => `${k}: ${v}`).join(', ') || 'erro'})${dead}` : '';
      showToast(`Mensagem enviada a ${data.sent} conta${data.sent === 1 ? '' : 's'}${failed}`, data.failed ? 'info' : 'success');
      close();
    } catch (e) {
      console.error(e);
      reachEl.textContent = `Falhou ao mandar: ${callableErrorText(e)}`;
      showToast(callableErrorText(e), 'error');
      sendBtn.disabled = false;
      sendBtn.textContent = `Mandar para ${ready}`;
    }
  });
}

function usersTable(users, sort, latestBuild, filter) {
  if (!users.length) return '<p class="ez-hint">Nenhuma conta em <code>users</code>.</p>';
  const tagged = users.map((u) => ({ u, tags: rowTags(u, latestBuild) }));
  const count = (k) => (k === 'all' ? users.length : tagged.filter((x) => x.tags.split(' ').includes(k)).length);
  const chip = (f) => {
    const n = count(f.key);
    if (!n && filter !== f.key) return '';
    return `<button type="button" class="ez-chip${filter === f.key ? ' active' : ''}" data-filter-key="${f.key}"${f.title ? ` title="${escapeHtml(f.title)}"` : ''}>${escapeHtml(f.label)} <small>${n}</small></button>`;
  };
  const groups = FILTER_GROUPS.map((g) => ({ ...g, html: g.items.map(chip).join('') })).filter((g) => g.html);
  return `
    <div class="us-filters" role="group" aria-label="Filtros rápidos">
      ${groups.map((g) => `<div class="us-filter-group"><span class="us-filter-label">${escapeHtml(g.label)}</span>${g.html}</div>`).join('')}
    </div>
    <p class="us-bulk" id="us-bulk" hidden>
      <button type="button" class="btn btn-secondary btn-sm" data-msg-open>Mandar mensagem</button>
    </p>
    <p class="db-lead"><span id="us-count">${users.length}</span> contas · clique no cabeçalho para ordenar${latestBuild ? ` · loja no build ${latestBuild}` : ''}</p>
    <div class="table-wrap">
      <table class="data-table" id="us-table">
        <thead>
          <tr>
            ${SORT_COLS.map((c) => sortTh(c, sort)).join('')}
          </tr>
        </thead>
        <tbody>
          ${tagged.map(({ u, tags }) => {
            const name = displayName(u);
            const email = u.email || '';
            const hay = `${name} ${email} ${u.id}`.toLowerCase();
            return `
              <tr class="us-row" tabindex="0" title="Abrir conta" data-abrir="${escapeHtml(u.id)}" data-abrir-name="${escapeHtml(name)}" data-filter="${escapeHtml(hay)}" data-tags="${tags}">
                <td class="us-name">${nameCell(u)}</td>
                <td>${email ? escapeHtml(email) : '—'}</td>
                <td>${appCell(u, latestBuild)}</td>
                <td>${plusCell(u)}</td>
                <td class="us-num">${scenesCell(u)}</td>
                <td class="us-num">${streakCell(u)}</td>
                <td class="us-num">${bibleCell(u)}</td>
                <td class="us-num">${daysCell(u)}</td>
                <td class="us-num">${accuracyCell(u)}</td>
                <td>${socialCell(u)}</td>
                <td>${escapeHtml(dayLabel(createdKey(u)))}</td>
                <td>${escapeHtml(dayLabel(u.lastSeenDate))}</td>
              </tr>`;
          }).join('')}
        </tbody>
      </table>
    </div>`;
}

export async function renderUsersPage(root) {
  if (getRole() !== 'admin') {
    root.innerHTML = '<div class="card"><p>Só administradores.</p></div>';
    return;
  }
  let allUsers = [];
  let sort = { key: 'seen', dir: 'desc' };
  let emailsReady = true;
  let latestBuild = 0;
  let filter = 'all';

  root.innerHTML = `
    <div class="ez-page wide">
      <header class="ez-hero">
        <div>
          <h1>Suporte</h1>
          <p class="ez-lead">Clique numa conta para ver conta e Plus; a aba Moderação fica na mesma folha. Busque por e-mail, uid ou código de passe.</p>
        </div>
      </header>
      <form class="ez-toolbar" id="us-form">
        <input type="search" id="us-q" class="ez-search" placeholder="Filtrar lista ou buscar e-mail · uid · ABCD1234" autocomplete="off" />
        <button type="submit" class="btn btn-primary">Buscar</button>
      </form>
      <details class="qs-advanced" id="us-room-plus">
        <summary>Plus para um grupo inteiro (Igreja piloto)</summary>
        <p class="ez-hint">Dá ou tira o Plus manual de todos os membros atuais do grupo. Quem entrar depois não ganha sozinho: rode de novo.</p>
        <div class="us-actions">
          <input data-room-code placeholder="Código do grupo (ex.: D9MFJW)" maxlength="12" autocomplete="off" />
          <select data-room-days aria-label="Prazo">
            <option value="30">30 dias</option>
            <option value="90">90 dias</option>
            <option value="365" selected>1 ano</option>
          </select>
          <input class="us-plus-reason" data-room-reason placeholder="Motivo (ex.: Igreja X, Pix 24/11)" maxlength="200" />
          <button type="button" class="btn btn-primary btn-sm" data-room-plus="on">Dar Plus ao grupo</button>
          <button type="button" class="btn btn-ghost btn-sm" data-room-plus="off">Tirar Plus do grupo</button>
        </div>
      </details>
      <div id="us-list"><div class="ez-skeleton">Carregando contas…</div></div>
      <div id="us-results"></div>
    </div>`;

  const roomBox = root.querySelector('#us-room-plus');
  roomBox.querySelectorAll('[data-room-plus]').forEach((btn) => {
    btn.addEventListener('click', async () => {
      const on = btn.dataset.roomPlus === 'on';
      const code = roomBox.querySelector('[data-room-code]').value.trim().toUpperCase();
      const reason = roomBox.querySelector('[data-room-reason]').value.trim();
      const days = Number(roomBox.querySelector('[data-room-days]').value || 365);
      if (!code) {
        showToast('Escreva o código do grupo.', 'error');
        return;
      }
      if (reason.length < 3) {
        showToast('Escreva o motivo (fica no histórico).', 'error');
        return;
      }
      const ask = on
        ? `Dar ${days} dias de Plus a todos os membros do grupo ${code}?`
        : `Tirar o Plus manual de todos os membros do grupo ${code}?`;
      if (!confirm(ask)) return;
      roomBox.querySelectorAll('[data-room-plus]').forEach((b) => { b.disabled = true; });
      try {
        const { data } = await moderateUser({ action: on ? 'roomPlusOn' : 'roomPlusOff', code, days, reason });
        const label = data.name ? `${data.name} (${code})` : code;
        const problems = [
          data.failed?.length ? `${data.failed.length} falharam` : '',
          data.rcFailed?.length ? `${data.rcFailed.length} sem RevenueCat` : '',
        ].filter(Boolean).join(' · ');
        showToast(
          `${label}: ${data.done} de ${data.members} ${on ? 'com Plus' : 'sem Plus manual'}${problems ? ` · ${problems}` : ''}`,
          problems ? 'error' : 'success',
        );
        loadList();
      } catch (e) {
        showToast(e.message || String(e), 'error');
      } finally {
        roomBox.querySelectorAll('[data-room-plus]').forEach((b) => { b.disabled = false; });
      }
    });
  });

  const listEl = root.querySelector('#us-list');
  const out = root.querySelector('#us-results');
  const input = root.querySelector('#us-q');

  function clearResults() {
    out.innerHTML = '';
  }

  function applyFilter() {
    const q = (input?.value || '').trim().toLowerCase();
    let shown = 0;
    listEl.querySelectorAll('#us-table tbody tr').forEach((tr) => {
      const hay = tr.dataset.filter || '';
      const tags = (tr.dataset.tags || '').split(' ');
      tr.hidden = (Boolean(q) && !hay.includes(q)) || (filter !== 'all' && !tags.includes(filter));
      if (!tr.hidden) shown += 1;
    });
    const countEl = listEl.querySelector('#us-count');
    if (countEl) countEl.textContent = shown === allUsers.length ? String(shown) : `${shown} de ${allUsers.length}`;
    // Mensagem só para um recorte (filtro ou busca), nunca para a base toda.
    const bulk = listEl.querySelector('#us-bulk');
    if (bulk) {
      const narrowed = shown > 0 && shown < allUsers.length && (filter !== 'all' || Boolean(q));
      bulk.hidden = !narrowed;
      const btn = bulk.querySelector('[data-msg-open]');
      if (btn) btn.textContent = `Mandar mensagem para ${shown} conta${shown === 1 ? '' : 's'}`;
    }
  }

  function visibleUids() {
    return [...listEl.querySelectorAll('#us-table tbody tr')]
      .filter((tr) => !tr.hidden)
      .map((tr) => tr.dataset.abrir)
      .filter(Boolean);
  }

  function segmentLabel() {
    const q = (input?.value || '').trim();
    const f = FILTER_GROUPS.flatMap((g) => g.items).find((x) => x.key === filter);
    return [filter !== 'all' ? f?.label : '', q ? `busca “${q}”` : ''].filter(Boolean).join(' · ') || 'lista';
  }

  function openFicha(uid, name = '') {
    clearResults();
    openPersonModal({ uid, name, onChanged: loadList, onOpenSupport: openAbrir });
  }

  function openAbrir(uid, name = '') {
    const known = allUsers.find((x) => x.id === uid) || { id: uid, userName: name };
    openSupportModal({
      uid,
      user: known,
      onOpenFicha: openFicha,
    });
  }

  function wireRowActions(el) {
    el.querySelectorAll('[data-abrir]').forEach((row) => {
      const open = () => openAbrir(row.dataset.abrir, row.dataset.abrirName);
      row.addEventListener('click', (e) => {
        if (e.target.closest('a, button, input')) return;
        open();
      });
      row.addEventListener('keydown', (e) => {
        if (e.target !== row || (e.key !== 'Enter' && e.key !== ' ')) return;
        e.preventDefault();
        open();
      });
    });
    el.querySelectorAll('[data-ficha]').forEach((btn) => {
      btn.addEventListener('click', () => openFicha(btn.dataset.ficha, btn.dataset.fichaName));
    });
  }

  function renderList() {
    const sorted = sortUsers(allUsers, sort.key, sort.dir);
    const note = emailsReady
      ? ''
      : '<p class="ez-hint">E-mails do login não carregaram. A lista mostra só o que ainda está no perfil público.</p>';
    listEl.innerHTML = note + usersTable(sorted, sort, latestBuild, filter);
    wireRowActions(listEl);
    listEl.querySelector('[data-msg-open]')?.addEventListener('click', () => {
      const uids = visibleUids();
      if (uids.length > 500) {
        showToast('No máximo 500 contas por mensagem. Filtre mais.', 'error');
        return;
      }
      openMessageModal({ uids, segment: segmentLabel(), filterKey: filter });
    });
    listEl.querySelectorAll('[data-filter-key]').forEach((btn) => {
      btn.addEventListener('click', () => {
        filter = btn.dataset.filterKey;
        listEl.querySelectorAll('[data-filter-key]').forEach((b) => b.classList.toggle('active', b === btn));
        applyFilter();
      });
    });
    listEl.querySelectorAll('th[data-sort]').forEach((th) => {
      th.addEventListener('click', () => {
        const key = th.dataset.sort;
        if (sort.key === key) sort = { key, dir: sort.dir === 'asc' ? 'desc' : 'asc' };
        else {
          const ascFirst = key === 'name' || key === 'email' || key === 'appVersion';
          sort = { key, dir: ascFirst ? 'asc' : 'desc' };
        }
        renderList();
      });
    });
    applyFilter();
  }

  async function loadList() {
    listEl.innerHTML = '<div class="ez-skeleton">Carregando contas…</div>';
    try {
      // Sem orderBy: users não tem campo `order` — listCollection devolveria [].
      const [users, reports, release, modStates, modLog, priv, social] = await Promise.all([
        listUsersWithPlus(),
        listDocs(COL.appReports).catch(() => []),
        getAppRelease().catch(() => null),
        listDocs('moderation').catch(() => []),
        listDocs('moderation_log').catch(() => []),
        // Dias de leitura moram no private/data, que o painel não lê direto.
        moderateUser({ action: 'funnelPrivate' }).then((r) => r.data).catch((e) => { console.warn(e); return null; }),
        // Fornalha e Desafio por conta (fornalha/{dia}/players e corners).
        moderateUser({ action: 'funnelSocial' }).then((r) => r.data).catch((e) => { console.warn(e); return null; }),
      ]);
      const mods = {};
      for (const m of modStates) mods[m.id] = { ...m, warnings: 0 };
      for (const l of modLog) {
        if (l.action !== 'warn' || !l.uid) continue;
        mods[l.uid] = mods[l.uid] || { warnings: 0 };
        mods[l.uid].warnings += 1;
      }
      // O app 1.0.50+ não usa mais o painel para o aviso: o build mais novo é o
      // maior visto entre as contas (o do painel só vale se for maior).
      latestBuild = Math.max(Number(release?.latestBuild) || 0, ...users.map(buildOf));
      // Último relato com cada campo — cobre contas sem sync recente do perfil.
      const fromReport = {};
      for (const r of reports) {
        if (!r.uid) continue;
        const ms = r.createdAt?.toMillis?.() ?? (r.createdAt ? new Date(r.createdAt).getTime() : 0);
        const cur = fromReport[r.uid] || {
          platformMs: -1,
          versionMs: -1,
          platform: '',
          appVersion: '',
          buildNumber: '',
        };
        if (r.platform && ms >= cur.platformMs) {
          cur.platformMs = ms;
          cur.platform = String(r.platform).toLowerCase();
        }
        if (r.appVersion && ms >= cur.versionMs) {
          cur.versionMs = ms;
          cur.appVersion = String(r.appVersion);
          cur.buildNumber = r.buildNumber ? String(r.buildNumber) : '';
        }
        fromReport[r.uid] = cur;
      }
      let authEmails = null;
      try {
        const { data } = await moderateUser({ action: 'emails', uids: users.map((u) => u.id) });
        if (data?.emails && typeof data.emails === 'object') authEmails = data.emails;
      } catch (e) {
        console.warn(e);
      }
      emailsReady = authEmails != null;
      allUsers = users.map((u) => {
        const rep = fromReport[u.id];
        return {
          ...u,
          email: (authEmails && authEmails[u.id]) || u.email || '',
          // Perfil (sync do app) tem prioridade; relato do app cobre contas antigas.
          platform: u.platform || rep?.platform || '',
          appVersion: u.appVersion || rep?.appVersion || '',
          buildNumber: u.buildNumber || rep?.buildNumber || '',
          mod: mods[u.id] || null,
          // Servidor antigo (sem readDays) ou falha: readDayKeys cai no perfil público.
          readDays: priv?.people?.[u.id]?.readDays,
          readMonths: priv?.people?.[u.id]?.readMonths,
          fornalhaDays: social?.fornalha?.[u.id] || null,
          duels: social?.duels?.[u.id] || null,
        };
      });
      renderList();
    } catch (e) {
      listEl.innerHTML = `<p class="ez-hint">Falhou ao listar: ${escapeHtml(e.message || String(e))}</p>`;
    }
  }

  async function search() {
    const q = (input?.value || '').trim();
    if (!q) {
      clearResults();
      return;
    }
    out.innerHTML = '<div class="ez-skeleton">Buscando…</div>';
    try {
      if (q.includes('@')) {
        const want = q.toLowerCase();
        const users = allUsers.filter((u) => String(u.email || '').toLowerCase() === want);
        if (!users.length) {
          out.innerHTML = emailsReady
            ? '<p class="ez-hint">Nenhuma conta com este e-mail.</p>'
            : '<p class="ez-hint">Nenhuma conta com este e-mail no perfil público. O e-mail do login não carregou.</p>';
          return;
        }
        if (users.length === 1) {
          clearResults();
          openAbrir(users[0].id, displayName(users[0]));
          return;
        }
        out.innerHTML = `
          <p class="db-lead">${users.length} contas com este e-mail</p>
          <ul class="db-list">${users.map((u) => `
            <li class="us-row" tabindex="0" title="Abrir conta" data-abrir="${escapeHtml(u.id)}" data-abrir-name="${escapeHtml(displayName(u))}">
              <span><span class="us-name">${escapeHtml(displayName(u))}</span> <code>${escapeHtml(u.id)}</code></span>
            </li>`).join('')}</ul>`;
        wireRowActions(out);
        return;
      }

      const code = q.toUpperCase();
      const [u, g] = await Promise.all([
        getUserWithPlus(q).catch(() => null),
        GIFT_CODE.test(code) ? getDocById(COL.trailGifts, code).catch(() => null) : null,
      ]);
      if (u) {
        const known = allUsers.find((x) => x.id === u.id);
        if (known?.email) u.email = known.email;
        if (known?.platform && !u.platform) u.platform = known.platform;
        clearResults();
        openSupportModal({ uid: u.id, user: { ...u, ...known }, onOpenFicha: openFicha });
        if (g) {
          out.innerHTML = giftCard(g);
          out.querySelector('[data-clear-results]')?.addEventListener('click', clearResults);
          wireRowActions(out);
        }
        return;
      }
      if (g) {
        out.innerHTML = giftCard(g);
        out.querySelector('[data-clear-results]')?.addEventListener('click', clearResults);
        wireRowActions(out);
        return;
      }
      out.innerHTML = '<p class="ez-hint">Nada encontrado com este uid ou código.</p>';
    } catch (e) {
      out.innerHTML = `<p class="ez-hint">Falhou: ${escapeHtml(e.message || String(e))}</p>`;
    }
  }

  root.querySelector('#us-form')?.addEventListener('submit', (e) => {
    e.preventDefault();
    search();
  });
  input?.addEventListener('input', applyFilter);

  await loadList();
}
