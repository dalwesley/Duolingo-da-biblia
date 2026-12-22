/**
 * Regras do Conectar novo (docs/PONTE_DE_PALAVRAS.md), sem `fs`: usadas por
 * _v3_rules.mjs (linha de comando e painel).
 *
 * - `link` (Ponte de palavras, cenas): 3 palavras marcadas em cada trecho; a
 *   resposta é o par que ecoa.
 * - `pairs` (Ligar pares, Travessias): 3 pares (4 na Interpretação).
 */

const STOP = new Set(
  (
    'a o os as e é de da do das dos em no na nos nas um uma uns umas que se por para com ' +
    'ao aos à às ou mas como mais não nem lhe lhes me te nos vos seu sua seus suas ' +
    'meu minha teu tua ele ela eles elas eu tu isso isto aquele aquela este esta lo la los las ' +
    // Pronomes e advérbios soltos: ninguém escolhe, então não servem de distrator.
    'você vocês nós vós mim ti si comigo contigo consigo conosco dele dela deles delas ' +
    'nosso nossa nossos nossas vosso vossa vossos vossas aquilo aqui ali lá então pois também ' +
    'mesmo mesma mesmos mesmas todo toda todos todas assim ' +
    // Contrações de "por": ligam a frase, não carregam ideia própria.
    'pelo pela pelos pelas'
  )
    .split(' ')
    // Comparada sem acento, como as palavras do texto (fold): "não" vira "nao".
    .map((w) => w.normalize('NFD').replace(/\p{M}/gu, '')),
);

const letter = /\p{L}/u;

/** Mesma regra do app (buildTapSpans): frase inteira, limite de palavra. */
export function foundAt(text, needle) {
  const h = String(text || '').toLowerCase();
  const n = String(needle || '').trim().toLowerCase();
  if (!n) return -1;
  let from = 0;
  while (true) {
    const i = h.indexOf(n, from);
    if (i < 0) return -1;
    const before = i > 0 ? h[i - 1] : '';
    const after = h[i + n.length] || '';
    if (!letter.test(before) && !letter.test(after)) return i;
    from = i + 1;
  }
}

const fold = (s) =>
  String(s || '')
    .toLowerCase()
    .normalize('NFD')
    .replace(/\p{M}/gu, '')
    .replace(/[^\p{L}\s]/gu, ' ')
    .trim();

const contentWords = (s) => fold(s).split(/\s+/).filter((w) => w && !STOP.has(w));

// Terminações de verbo comuns, da mais longa à mais curta. Tiradas só para
// comparar formas curtas do mesmo verbo ("irar" × "irem", "creu" × "creia"),
// que as 4 primeiras letras não pegam.
const VERB_ENDINGS = ['ariam', 'eriam', 'iriam', 'assem', 'essem', 'issem', 'aram', 'eram', 'iram', 'avam', 'ando', 'endo', 'indo', 'arem', 'erem', 'irem', 'ados', 'idos', 'adas', 'idas', 'ado', 'ido', 'ada', 'ida', 'iam', 'ava', 'ar', 'er', 'ir', 'am', 'em', 'ou', 'eu', 'iu', 'ia', 'ei', 'a', 'e', 'o', 'u'];

function verbStem(w) {
  for (const e of VERB_ENDINGS) if (w.length - e.length >= 2 && w.endsWith(e)) return w.slice(0, -e.length);
  return w;
}

/**
 * Mesma raiz: as 4 primeiras letras iguais (palavra curta: igual inteira),
 * ou, para palavras de 4 a 6 letras, o mesmo radical depois de tirar a
 * terminação verbal.
 */
function sameRootWord(x, y) {
  if (x === y) return true;
  if (Math.min(x.length, y.length) >= 4 && x.slice(0, 4) === y.slice(0, 4)) return true;
  if (Math.max(x.length, y.length) > 6 || Math.min(x.length, y.length) < 4) return false;
  const sx = verbStem(x);
  const sy = verbStem(y);
  return sx.length >= 2 && sx === sy;
}

export function sameRoot(a, b) {
  for (const x of contentWords(a)) for (const y of contentWords(b)) if (sameRootWord(x, y)) return true;
  return false;
}

const wc = (s) => String(s || '').trim().split(/\s+/).filter(Boolean).length;

/**
 * @param q pergunta connect
 * @param mode semente | caminhada | profundezas
 * @param ctx { boss, where, err, warn, passageText, verseCount }
 */
export function checkNewConnect(q, mode, ctx) {
  const { boss, where, err, warn } = ctx;
  if (q.link && q.pairs) err(`${where}: link e pairs juntos`);
  if (boss) {
    if (q.link) err(`${where}: Travessia usa pairs, não link`);
    if (q.pairs) checkPairs(q.pairs, mode, where, err);
    return;
  }
  if (q.pairs) err(`${where}: pairs só na Travessia`);
  if (q.link) checkLink(q, mode, ctx);
}

function checkLink(q, mode, { where, err, warn, passageText, verseCount }) {
  const link = q.link;
  const A = q.passageA || {};
  const B = q.passageB || {};
  if (!Array.isArray(link.a) || !Array.isArray(link.b)) {
    err(`${where}: link.a/link.b ausentes`);
    return;
  }
  if (link.a.length !== 3 || link.b.length !== 3) err(`${where}: link precisa de 3 palavras de cada lado`);
  const [i, j] = Array.isArray(link.answer) ? link.answer : [];
  if (!Number.isInteger(i) || !Number.isInteger(j) || i < 0 || j < 0 || i >= link.a.length || j >= link.b.length) {
    err(`${where}: link.answer fora do intervalo`);
    return;
  }
  // Lado B real em todos os modos (a Observação deixa o "Contexto").
  const bt = passageText(B.ref);
  if (!bt) err(`${where}: link pede passageB com referência real (tem "${B.ref}")`);
  else if (verseCount && verseCount(B.ref) > 2) err(`${where}: passageB com mais de 2 versículos`);
  if (A.ref && A.ref === B.ref) err(`${where}: passageB igual a passageA`);

  for (const [side, list, text] of [
    ['A', link.a, A.text],
    ['B', link.b, B.text],
  ]) {
    const spans = [];
    const seen = new Set();
    for (const w of list) {
      const t = String(w || '').trim();
      if (!t) {
        err(`${where}: palavra vazia em ${side}`);
        continue;
      }
      if (wc(t) > 3) err(`${where}: "${t}" tem mais de 3 palavras`);
      if (wc(t) === 1 && STOP.has(fold(t))) err(`${where}: "${t}" é palavra vazia`);
      const k = t.toLowerCase();
      if (seen.has(k)) err(`${where}: "${t}" repetida em ${side}`);
      seen.add(k);
      const at = foundAt(text, t);
      if (at < 0) err(`${where}: "${t}" não está no trecho ${side}`);
      else {
        const end = at + t.length;
        if (spans.some(([s, e]) => at < e && end > s)) err(`${where}: "${t}" sobrepõe outra palavra em ${side}`);
        spans.push([at, end]);
      }
    }
  }

  // Um eco só: a Observação liga pela raiz; nos outros modos, nenhum par
  // errado pode ecoar pela raiz (viraria segunda resposta).
  const right = sameRoot(link.a[i], link.b[j]);
  if (mode === 'semente' && !right) err(`${where}: Observação liga pela mesma raiz ("${link.a[i]}" × "${link.b[j]}")`);
  // Compreensão e Interpretação ligam pela ideia, não pelo eco: com a mesma
  // palavra dos dois lados, o par vira Observação. Na Interpretação o eco às
  // vezes é o ponto (Sou eu × EU SOU), então lá é só aviso.
  if (right && mode === 'caminhada') err(`${where}: Compreensão liga pela ideia, não pela mesma raiz ("${link.a[i]}" × "${link.b[j]}")`);
  if (right && mode === 'profundezas') warn(`${where}: par certo ecoa pela raiz ("${link.a[i]}" × "${link.b[j]}"); confira se a ligação é de sentido`);
  for (let x = 0; x < link.a.length; x++) {
    for (let y = 0; y < link.b.length; y++) {
      if (x === i && y === j) continue;
      if (sameRoot(link.a[x], link.b[y])) err(`${where}: par errado ecoa pela raiz ("${link.a[x]}" × "${link.b[y]}")`);
    }
  }
  // Raiz repetida dentro do mesmo lado confunde o toque.
  for (const list of [link.a, link.b]) {
    for (let x = 0; x < list.length; x++) {
      for (let y = x + 1; y < list.length; y++) {
        if (sameRoot(list[x], list[y])) warn(`${where}: "${list[x]}" e "${list[y]}" têm a mesma raiz no mesmo trecho`);
      }
    }
  }

  const why = String(link.why || '').trim();
  if (!why) err(`${where}: link.why vazio`);
  else {
    if (why.length > 110) err(`${where}: link.why > 110 caracteres (${why.length})`);
    if (wc(why) < 6) err(`${where}: link.why curto demais, explique a ligação`);
  }

  if (mode === 'profundezas' && link.ask !== true) err(`${where}: Interpretação pede link.ask (passo 2)`);
  if (mode !== 'profundezas' && link.ask) err(`${where}: link.ask só na Interpretação`);
}

function checkPairs(pairs, mode, where, err) {
  if (!Array.isArray(pairs)) {
    err(`${where}: pairs precisa ser lista`);
    return;
  }
  const want = mode === 'profundezas' ? 4 : 3;
  if (pairs.length !== want) err(`${where}: ${want} pares neste modo (tem ${pairs.length})`);
  const lefts = new Set();
  const rights = new Set();
  for (const p of pairs) {
    const l = String(p?.left || '').trim();
    const r = String(p?.right || '').trim();
    if (!l || !r) {
      err(`${where}: par sem left/right`);
      continue;
    }
    if (wc(l) > 3) err(`${where}: esquerda "${l}" > 3 palavras`);
    if (wc(r) > 6) err(`${where}: direita "${r}" > 6 palavras`);
    if (lefts.has(l.toLowerCase())) err(`${where}: esquerda repetida "${l}"`);
    if (rights.has(r.toLowerCase())) err(`${where}: direita repetida "${r}"`);
    lefts.add(l.toLowerCase());
    rights.add(r.toLowerCase());
    if (sameRoot(l, r)) err(`${where}: "${l}" e "${r}" se entregam pela raiz`);
  }
}
