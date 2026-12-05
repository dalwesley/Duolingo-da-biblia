/**
 * Funil e retenção a partir do doc público `users/{uid}` (sem Analytics).
 *
 * Datas do app são o dia local do aparelho (YYYY-MM-DD):
 *  - `firstOpenDate`   1º acesso com conta
 *  - `firstLessonDate` 1ª cena terminada (`firstLessonTrailSlug` = trilha)
 *  - `playDates`       dias com cena (o app guarda só os últimos 120)
 *  - `plusActive` / `plusInTrial` / `plusProductId` vêm do webhook RevenueCat
 *
 * Retenção conta a partir da 1ª cena. Cada janela só entra na conta para
 * quem já tem idade para ela (quem começou ontem não pesa no D7).
 */

export const WINDOWS = [
  { key: 'd1', label: 'D1', hint: 'voltou no dia seguinte', from: 1, to: 1 },
  { key: 'w2', label: 'D7', hint: 'fez cena entre o 7º e o 13º dia', from: 7, to: 13 },
  { key: 'd30', label: 'D30', hint: 'fez cena entre o 28º e o 34º dia', from: 28, to: 34 },
];

// Vitalício de lançamento e o anual antigo dos testadores (mesmos ids do
// webhook, functions/revenuecat.js).
const PIONEER_PRODUCTS = ['plus_pioneer_lifetime', 'plus_founder_annual'];

/** Planos de loja → rótulo e valor mensal aproximado (R$; null = sem preço cadastrado). */
export const PLANS = {
  monthly: { label: 'Mensal', mrr: 9.9 },
  annual: { label: 'Anual', mrr: 89.9 / 12 },
  lifetime: { label: 'Vitalício (Pioneiro)', mrr: 0 },
  founder: { label: 'Anual fundador', mrr: null },
  casal: { label: 'Casal', mrr: null },
  familia: { label: 'Família', mrr: null },
  other: { label: 'Outro', mrr: null },
};

function planOf(product) {
  const id = product.split(':')[0];
  if (id === 'plus_monthly') return 'monthly';
  if (id === 'plus_annual') return 'annual';
  if (id === 'plus_pioneer_lifetime') return 'lifetime';
  if (id === 'plus_founder_annual') return 'founder';
  if (id === 'plus_casal_annual') return 'casal';
  if (id.startsWith('plus_familia')) return 'familia';
  return 'other';
}

const MODE_LABEL = { semente: 'Observação', caminhada: 'Compreensão', profundezas: 'Interpretação' };

function topMode(map) {
  const count = {};
  for (const v of Object.values(map || {})) count[v] = (count[v] || 0) + 1;
  const best = Object.entries(count).sort((a, b) => b[1] - a[1])[0];
  return best ? MODE_LABEL[best[0]] || best[0] : '(sem escolha)';
}

export function dayKey(raw) {
  if (raw == null || raw === '') return '';
  if (typeof raw?.toDate === 'function') return localKey(raw.toDate());
  const s = String(raw);
  if (/^\d{4}-\d{2}-\d{2}/.test(s)) return s.slice(0, 10);
  const d = new Date(s);
  return Number.isNaN(d.getTime()) ? '' : localKey(d);
}

export function localKey(d) {
  const p = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`;
}

function toUtc(key) {
  const [y, m, d] = key.split('-').map(Number);
  return Date.UTC(y, m - 1, d);
}

export function daysBetween(a, b) {
  return Math.round((toUtc(b) - toUtc(a)) / 86400000);
}

export function addDays(key, n) {
  const d = new Date(toUtc(key) + n * 86400000);
  return d.toISOString().slice(0, 10);
}

/** Segunda-feira da semana do dia (chave da coorte semanal). */
export function weekOf(key) {
  const dow = new Date(toUtc(key)).getUTCDay(); // 0 = domingo
  return addDays(key, -((dow + 6) % 7));
}

/** Normaliza um doc de usuário no que o funil usa. */
export function summarize(u) {
  const plays = [...new Set((Array.isArray(u.playDates) ? u.playDates : []).map(dayKey).filter(Boolean))].sort();
  const firstLesson = dayKey(u.firstLessonDate) || plays[0] || '';
  const firstOpen = dayKey(u.firstOpenDate) || firstLesson;
  const scenes = Array.isArray(u.completedMissions) ? u.completedMissions.length : 0;
  const product = String(u.plusProductId || '');
  const plus = u.plusActive === true;
  return {
    id: u.id,
    firstOpen,
    firstLesson,
    plays,
    scenes,
    entryTrail: String(u.firstLessonTrailSlug || '') || '(sem registro)',
    tester: u.desbravador === true,
    trial: plus && u.plusInTrial === true,
    paid: plus && u.plusInTrial !== true && u.plusSource === 'revenuecat',
    pioneer: plus && PIONEER_PRODUCTS.includes(product.split(':')[0]),
    manual: plus && u.plusSource !== 'revenuecat',
    plan: plus && u.plusSource === 'revenuecat' ? planOf(product) : '',
    name: String(u.displayName || u.name || ''),
    platform: String(u.platform || '') || '?',
    lang: String(u.settings?.language || '') || 'device',
    build: Number(u.buildNumber) || 0,
    push: u.settings?.notifications !== false,
    dailyGoal: Number(u.settings?.dailyGoal) || 1,
    streak: Number(u.streak) || 0,
    lastSeen: dayKey(u.lastSeenDate) || plays[plays.length - 1] || '',
    mode: topMode(u.trailDifficulties),
    froze: (u.frozenDates || []).length > 0,
    repaired: (u.repairedDates || []).length > 0,
    advent: (u.joinedWalks || []).length > 0,
    reads: (u.readBibleChapters || []).length > 0,
    comeback: !!u.lastComebackShownDate,
    quests: (u.questClaimed || []).length > 0 || (u.weeklyClaimed || []).length > 0,
    chest: !!u.dailyChestOpenedDay,
    league: Number(u.leagueTier) > 0,
  };
}

function playedBetween(s, from, to) {
  return s.plays.some((d) => {
    const n = daysBetween(s.firstLesson, d);
    return n >= from && n <= to;
  });
}

/** { eligible, kept } de uma janela para um grupo de pessoas. */
export function retention(list, win, today) {
  let eligible = 0;
  let kept = 0;
  for (const s of list) {
    if (!s.firstLesson || daysBetween(s.firstLesson, today) < win.to) continue;
    eligible += 1;
    if (playedBetween(s, win.from, win.to)) kept += 1;
  }
  return { eligible, kept };
}

function activeWithin(list, today, days) {
  return list.filter((s) => s.plays.some((d) => {
    const n = daysBetween(d, today);
    return n >= 0 && n < days;
  })).length;
}

/**
 * @param users docs de `users` (com `id`)
 * @param opts.today YYYY-MM-DD
 * @param opts.includeTesters inclui desbravadores (testers de antes do lançamento)
 * @param opts.since só contas com 1º acesso a partir deste dia ('' = todas)
 */
export function computeFunnel(users, opts = {}) {
  const { today, includeTesters = false, since = '' } = opts;
  const priv = opts.priv?.people || null;
  const all = users.map(summarize).filter((s) => s.firstOpen).map((s) => {
    const p = priv?.[s.id];
    if (!p) return { ...s, push: null, dailyGoal: null, lang: null, companion: null, auth: '' };
    return { ...s, push: p.push, dailyGoal: p.dailyGoal, lang: p.lang, companion: p.companion, auth: p.auth, reminderHour: p.reminderHour, readingPlan: p.readingPlan };
  });
  const people = all.filter((s) => (includeTesters || !s.tester) && (!since || s.firstOpen >= since));
  const started = people.filter((s) => s.firstLesson);
  const committed = started.filter((s) => s.scenes >= 7);

  const steps = [
    { label: 'Contas', n: people.length, hint: 'abriram o app com login' },
    { label: 'Fizeram a 1ª cena', n: started.length },
    { label: 'Voltaram em outro dia', n: started.filter((s) => s.plays.length >= 2).length },
    { label: '7+ cenas', n: committed.length },
    { label: 'Teste grátis agora', n: people.filter((s) => s.trial).length },
    { label: 'Pagando agora', n: people.filter((s) => s.paid).length, hint: 'Plus ativo fora do teste' },
  ];

  const ret = Object.fromEntries(WINDOWS.map((w) => [w.key, retention(started, w, today)]));
  // Métrica-norte: quem chegou a 7 cenas ainda caminha um mês depois?
  const north = retention(committed, WINDOWS[2], today);

  const cohortMap = new Map();
  for (const s of started) {
    const k = weekOf(s.firstLesson);
    if (!cohortMap.has(k)) cohortMap.set(k, []);
    cohortMap.get(k).push(s);
  }
  const cohorts = [...cohortMap.entries()]
    .sort((a, b) => b[0].localeCompare(a[0]))
    .map(([week, list]) => ({
      week,
      n: list.length,
      committed: list.filter((s) => s.scenes >= 7).length,
      plus: list.filter((s) => s.trial || s.paid).length,
      ...Object.fromEntries(WINDOWS.map((w) => [w.key, retention(list, w, today)])),
    }));

  const trailMap = new Map();
  for (const s of started) {
    if (!trailMap.has(s.entryTrail)) trailMap.set(s.entryTrail, []);
    trailMap.get(s.entryTrail).push(s);
  }
  const entryTrails = [...trailMap.entries()]
    .map(([trail, list]) => ({
      trail,
      title: opts.trailTitles?.[trail] || '',
      plus: list.filter((s) => s.trial || s.paid).length,
      n: list.length,
      returned: list.filter((s) => s.plays.length >= 2).length,
      w2: retention(list, WINDOWS[1], today),
    }))
    .sort((a, b) => b.n - a.n);

  // Novas contas e 1ªs cenas por dia, últimos 30 dias.
  const daily = [];
  for (let i = 29; i >= 0; i -= 1) {
    const d = addDays(today, -i);
    daily.push({
      day: d,
      signups: people.filter((s) => s.firstOpen === d).length,
      firsts: started.filter((s) => s.firstLesson === d).length,
      active: people.filter((s) => s.plays.includes(d)).length,
    });
  }

  // ---- extras ----
  const retRow = (label, list) => ({
    label,
    n: list.length,
    returned: list.filter((x) => x.plays.length >= 2).length,
    w2: retention(list, WINDOWS[1], today),
    d30: retention(list, WINDOWS[2], today),
    plus: list.filter((x) => x.trial || x.paid).length,
  });
  const splitBy = (fn, labelOf = (k) => k) => {
    const m = new Map();
    for (const x of started) {
      const k = fn(x);
      if (!m.has(k)) m.set(k, []);
      m.get(k).push(x);
    }
    return [...m.entries()].map(([k, list]) => retRow(labelOf(k), list)).sort((a, b) => b.n - a.n);
  };

  // 1. Conta → 1ª cena: quanto demora e quantos travaram.
  const noScene = people.filter((x) => !x.firstLesson);
  const gaps = started.map((x) => Math.max(0, daysBetween(x.firstOpen, x.firstLesson)));
  const activation = {
    sameDay: gaps.filter((g) => g === 0).length,
    week: gaps.filter((g) => g >= 1 && g <= 7).length,
    later: gaps.filter((g) => g > 7).length,
    stuck: noScene.length,
    stuckRecent: noScene.filter((x) => daysBetween(x.firstOpen, today) <= 7).length,
  };

  // 2/3. Planos e origem do Plus.
  const planCount = {};
  for (const x of people) if (x.paid) planCount[x.plan] = (planCount[x.plan] || 0) + 1;
  const plans = Object.entries(planCount).map(([k, n]) => ({ key: k, label: PLANS[k].label, n, mrr: PLANS[k].mrr == null ? null : PLANS[k].mrr * n }))
    .sort((a, b) => b.n - a.n);
  const mrr = plans.reduce((t, p) => t + (p.mrr || 0), 0);
  const unpriced = plans.filter((p) => p.mrr == null).reduce((t, p) => t + p.n, 0);

  // 4. Sumindo: fizeram 7+ cenas e não aparecem há 7+ dias.
  const fading = committed
    .map((x) => ({ ...x, away: x.lastSeen ? daysBetween(x.lastSeen, today) : 999 }))
    .filter((x) => x.away >= 7)
    .sort((a, b) => a.away - b.away);

  // 6. Social (precisa da lista do servidor).
  let social = null;
  if (opts.social) {
    const S = opts.social;
    const pair = new Set(priv ? started.filter((x) => x.companion).map((x) => x.id) : S.pair);
    const group = new Set(S.group);
    const duel = new Set(S.duel);
    const invited = new Set(S.invited);
    social = [
      retRow('Sozinho (sem Companhia, grupo ou Desafio)', started.filter((x) => !pair.has(x.id) && !group.has(x.id) && !duel.has(x.id))),
      retRow('Com Companhia', started.filter((x) => pair.has(x.id))),
      retRow('Em grupo', started.filter((x) => group.has(x.id))),
      retRow('Já jogou Desafio', started.filter((x) => duel.has(x.id))),
      ...(S.invitedOk ? [
        retRow('Entrou por convite', started.filter((x) => invited.has(x.id))),
        retRow('Entrou sozinho', started.filter((x) => !invited.has(x.id))),
      ] : []),
    ];
  }

  // 7. Hábito.
  const known = started.filter((x) => x.push != null);
  const hourBand = (h) => (h == null ? 'Sem lembrete' : h < 9 ? 'Lembrete de manhã cedo (até 8h)' : h < 12 ? 'Lembrete de manhã (9–11h)' : h < 18 ? 'Lembrete à tarde' : 'Lembrete à noite');
  const habit = priv ? [
    retRow('Push ligado', known.filter((x) => x.push)),
    retRow('Push desligado', known.filter((x) => !x.push)),
    ...[1, 2, 3].map((g) => retRow(`Meta ${g === 3 ? '3+' : g} cena(s)/dia`, known.filter((x) => (g === 3 ? x.dailyGoal >= 3 : x.dailyGoal === g)))),
    ...['Lembrete de manhã cedo (até 8h)', 'Lembrete de manhã (9–11h)', 'Lembrete à tarde', 'Lembrete à noite'].map((b) => retRow(b, known.filter((x) => x.push && hourBand(x.reminderHour) === b))),
    retRow('Login Google', known.filter((x) => x.auth === 'google')),
    retRow('Login Apple', known.filter((x) => x.auth === 'apple')),
  ].filter((r) => r.n) : null;
  const streaks = [
    { label: '0', n: people.filter((x) => x.streak === 0).length },
    { label: '1–2', n: people.filter((x) => x.streak >= 1 && x.streak <= 2).length },
    { label: '3–6', n: people.filter((x) => x.streak >= 3 && x.streak <= 6).length },
    { label: '7–29', n: people.filter((x) => x.streak >= 7 && x.streak <= 29).length },
    { label: '30+', n: people.filter((x) => x.streak >= 30).length },
  ];

  // 3. Recursos: retenção de quem usou vs quem não usou.
  const FEATURES = [
    ['froze', 'Sequência congelada (proteção usada)'],
    ['repaired', 'Sequência reparada'],
    ['advent', 'Entrou no Advento'],
    ['reads', 'Leu a Bíblia no app'],
    ['comeback', 'Viu o bônus de volta'],
    ['quests', 'Resgatou missão do dia ou meta da semana'],
    ['chest', 'Abriu o baú diário'],
    ['league', 'Subiu de liga'],
  ];
  const features = FEATURES.map(([k, label]) => {
    const yes = retRow(label, started.filter((x) => x[k]));
    const no = retRow('', started.filter((x) => !x[k]));
    return { label, yes, no };
  }).filter((f) => f.yes.n);

  // Que número de cenas prevê Plus?
  const thresholds = [1, 3, 5, 7, 10, 20].map((t) => {
    const list = started.filter((x) => x.scenes >= t);
    return { t, n: list.length, plus: list.filter((x) => x.trial || x.paid).length, d30: retention(list, WINDOWS[2], today) };
  });

  // 5. Recortes.
  const LANG = { pt: 'Português', en: 'Inglês', es: 'Espanhol', device: 'Idioma do aparelho' };
  const slices = {
    platform: splitBy((x) => (x.platform === '?' ? 'sem registro' : x.platform)),
    lang: priv ? splitBy((x) => x.lang || 'sem registro', (k) => LANG[k] || k) : null,
    mode: splitBy((x) => x.mode),
    build: splitBy((x) => (x.build ? String(x.build) : 'sem registro')).sort((a, b) => (Number(b.label) || -1) - (Number(a.label) || -1)),
  };

  return {
    activation,
    features,
    plans,
    mrr,
    unpriced,
    manualPlus: people.filter((x) => x.manual).length,
    fading,
    social,
    habit,
    streaks,
    thresholds,
    slices,
    total: all.length,
    testersHidden: includeTesters ? 0 : all.filter((s) => s.tester).length,
    steps,
    active: {
      dau: activeWithin(people, today, 1),
      wau: activeWithin(people, today, 7),
      mau: activeWithin(people, today, 30),
    },
    retention: ret,
    north,
    plus: {
      trial: people.filter((s) => s.trial).length,
      paid: people.filter((s) => s.paid).length,
      pioneer: people.filter((s) => s.pioneer && !s.trial).length,
    },
    cohorts,
    entryTrails,
    daily,
  };
}
