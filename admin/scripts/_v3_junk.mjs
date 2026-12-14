/**
 * Barra as perguntas de molde que entraram em 19 trilhas -cap (auditoria de
 * 2026-12-09): pergunta que não diz o que procurar, opção feita de palavras
 * do versículo sem os conectivos, e distratores genéricos que se repetem pelo
 * banco inteiro. O validador do formato aceita tudo isso; este filtro não.
 */
import { existsSync, readdirSync } from 'fs';
import { join } from 'path';
import { ADMIN_DIR, readJson } from './_v3_paths.mjs';

const VAGUE_QUESTION = [
  /quem ou o quê o versículo destaca/i,
  /toque a expressão pedida/i,
  /sustenta a leitura (do|da) (texto|episódio|cena|trecho)\s*[.?]?$/i,
  /usa com peso/i,
  /apresenta com clareza/i,
  /nega tudo/i,
  /outra palavra central/i,
  /\[(cam|sem|pro)\]/,
];

const GENERIC_GLOSS = /^(Palavra que carrega o sentido desta cena|Termo literal do trecho desta cena)\.?$/i;

const STOP = new Set(
  'a o as os e de da do das dos em no na nos nas um uma que se para por com ao à aos às pois porque mas porém como eu tu ele ela nós vós eles elas me te lhe vos lhes meu minha teu tua seu sua não mais'.split(
    ' ',
  ),
);

const words = (s) =>
  String(s || '')
    .toLowerCase()
    .normalize('NFC')
    .replace(/[^\p{L}\p{N} ]/gu, ' ')
    .split(/\s+/)
    .filter(Boolean);

/** Referência bíblica trocada por <REF>, para contar o mesmo molde em livros diferentes. */
const canon = (s) =>
  String(s || '')
    .replace(/\b([1-3] )?[A-ZÀ-Ú][a-zà-ú]+ \d+[:\s—–-]*[\d–-]*/g, '<REF>')
    .trim();

/** Dica sem a palavra entre aspas: "Pense no que combina com “Ester”" e com “Esdras” é o mesmo molde. */
const hintCanon = (s) => canon(String(s || '').replace(/“[^”]*”|"[^"]*"|«[^»]*»/g, '<X>'));

/**
 * Opção que é o versículo picado: as palavras aparecem no palco na mesma
 * ordem, mas os conectivos entre elas sumiram ("Há farás terá trezentos
 * côvados no relato", "Deus disse noé decidi pôr").
 */
export function isChopped(text, verse) {
  const shell = /^Há\s.+\sno relato\.?$/i.test(String(text));
  const w = words(String(text).replace(/^Há\s+/i, '').replace(/\s+no relato\.?$/i, ''));
  const v = words(verse);
  // 5+ palavras sem conectivo; 3+ quando vem na casca "Há … no relato".
  if (w.length < (shell ? 3 : 5) || w.slice(1).some((x) => STOP.has(x))) return false;
  const pos = [];
  let i = 0;
  for (const x of w) {
    while (i < v.length && v[i] !== x) i++;
    if (i === v.length) return false;
    pos.push(i++);
  }
  const span = v.slice(pos[0], pos.at(-1) + 1);
  return span.length > w.length && span.every((y) => w.includes(y) || STOP.has(y));
}

let genericCache;
/** Opções de 3+ palavras que aparecem 25+ vezes no banco: distratores de molde. */
function genericOptions() {
  if (genericCache) return genericCache;
  const root = join(ADMIN_DIR, 'v3');
  const count = new Map();
  for (const t of readdirSync(root)) {
    const f = join(root, t, 'questions_v3.json');
    if (!existsSync(f)) continue;
    for (const q of readJson(f, [])) {
      if (!['choice', 'connect', 'order'].includes(q.type)) continue;
      for (const o of new Set((q.options || []).map((o) => canon(o.text)))) count.set(o, (count.get(o) || 0) + 1);
    }
  }
  genericCache = new Set([...count].filter(([k, n]) => n >= 25 && k.split(/\s+/).length >= 3).map(([k]) => k));
  return genericCache;
}

/** Erros de molde de uma cena já hidratada (study + questions). */
export function junkErrors(cena) {
  const errs = [];
  const generic = genericOptions();
  for (const q of cena.questions || []) {
    const where = `${q.id || q.difficulty + '/' + q.type}`;
    const text = String(q.question || '');
    if (VAGUE_QUESTION.some((r) => r.test(text))) {
      errs.push(`${where}: pergunta de molde ("${text}"); diga o que procurar no versículo, com palavras desta cena`);
    }
    const opts = (q.options || []).map((o) => String(o.text || ''));
    const verse = q.passageText || '';
    const chopped = ['choice', 'connect'].includes(q.type) || (q.type === 'order' && q.difficulty !== 'semente')
      ? opts.filter((o) => isChopped(o, verse))
      : [];
    if (chopped.length) {
      errs.push(`${where}: opção feita de palavras soltas do versículo ("${chopped[0]}"); escreva uma frase com sentido`);
    }
    const gen = ['choice', 'connect', 'order'].includes(q.type) ? opts.filter((o) => generic.has(canon(o))) : [];
    if (gen.length >= 2) {
      errs.push(`${where}: distratores genéricos que servem para qualquer cena ("${gen[0]}", "${gen[1]}"); use erros plausíveis sobre este trecho`);
    }
  }
  const s = cena.study || {};
  const glosses = [s.keywordGloss, ...(s.keyTerms || []).map((k) => k.gloss)].filter(Boolean);
  if (glosses.some((g) => GENERIC_GLOSS.test(String(g).trim()))) {
    errs.push('study: glosa genérica ("Palavra que carrega o sentido desta cena"); explique o termo neste trecho');
  }
  // Fatos sem nenhum conectivo ("Deus disse noé decidi pôr fim.") são o versículo picado.
  // Um fato curto assim pode ser legítimo; três na mesma cena, não.
  const choppedFacts = (s.facts || []).filter((f) => {
    const w = words(f.text);
    return w.length >= 5 && !w.some((x) => STOP.has(x));
  });
  if (choppedFacts.length >= 3) {
    errs.push(`study.facts: fatos sem frase ("${choppedFacts[0].text}"); escreva cada fato como frase completa`);
  }
  return errs;
}

const ENDPOINT_HINT = /\b(do|da|dos|das|desde|de)\b[^.?!]*\baté\b/i;

/**
 * Pistas que entregam a resposta sem ler o versículo (revisão de 2026-12-10,
 * Ester/Esdras/Neemias). Vale para cenas novas; o banco antigo não passa por aqui.
 */
let hintCache;
/** Dicas (com a referência trocada por <REF>) que se repetem 8+ vezes nas cenas do banco. */
function genericHints() {
  if (hintCache) return hintCache;
  const root = join(ADMIN_DIR, 'v3');
  const count = new Map();
  for (const t of readdirSync(root)) {
    const dir = join(root, t, 'cenas');
    if (!existsSync(dir)) continue;
    for (const f of readdirSync(dir).filter((x) => x.endsWith('.json'))) {
      for (const q of readJson(join(dir, f), {}).questions || []) {
        const h = hintCanon(q.hint);
        if (h) count.set(h, (count.get(h) || 0) + 1);
      }
    }
  }
  hintCache = new Set([...count].filter(([, n]) => n >= 8).map(([k]) => k));
  return hintCache;
}

/**
 * Dica do Ordenar em forma de lista ("Repare: sacerdotes, povo, rei", "Pense no
 * trigo, na roupa e na vergonha", "Siga A → B → C") entrega a sequência, mesmo
 * com sinônimos das peças. Também "O sacrifício fecha o trecho", que dá a última.
 */
const LIST_HINT =
  /→|:\s*[\p{L}]+,\s*[\p{L}]+|\b(?:n[oa]s?|em|à|ao) [\p{L} ]{2,25}, (?:(?:n[oa]s?|em|à|ao) )?[\p{L} ]{2,25} e (?:n[oa]s?|em|à|ao) [\p{L}]+|[\p{L}]+, [\p{L}]+,? e [\p{L}]+/u;
const LAST_PIECE =
  /\b(fecha|encerra)m? (o|a) (trecho|cena|fio|movimento|ora[çc][ãa]o|bloco|sequ[êe]ncia|texto|verso|passagem)\b|^(?!.*\babre e fecha\b)[^.?!]{1,45}\b(fecha|encerra)\.?$/iu;
function orderHintListsPieces(q) {
  const hint = String(q.hint || '');
  return LIST_HINT.test(hint) || LAST_PIECE.test(hint);
}

/** Dica em forma de pergunta que não traz nada além da própria pergunta ("Onde ele fica escondido?"). */
const ASK = new Set(['qual', 'quem', 'onde', 'quando', 'quanto', 'como', 'que', 'foi', 'faz', 'fez', 'ele', 'ela', 'eles', 'elas']);
function hintRepeatsQuestion(q) {
  const hint = String(q.hint || '').trim();
  if (!hint.endsWith('?')) return false;
  const content = (s) => words(s).filter((x) => x.length > 2 && !STOP.has(x) && !ASK.has(x));
  const asked = new Set(content(q.question).map((x) => x.slice(0, 5)));
  return content(hint).filter((x) => !asked.has(x.slice(0, 5))).length <= 1;
}

export function qualityErrors(cena) {
  const errs = [];
  const generic = genericHints();
  for (const q of cena.questions || []) {
    const where = `${q.id || q.difficulty + '/' + q.type}`;
    const opts = q.options || [];
    if (q.type === 'order' && q.difficulty !== 'semente' && ENDPOINT_HINT.test(q.hint || '')) {
      errs.push(`${where}: a dica do Ordenar diz onde começa e onde termina ("${q.hint}"), o que entrega a ordem de 3 peças; aponte a lógica ou o versículo`);
    }
    if (hintRepeatsQuestion(q)) {
      errs.push(`${where}: a dica só repete a pergunta ("${q.hint}"); aponte algo do versículo que ajude a achar a resposta`);
    }
    if (q.type === 'order' && orderHintListsPieces(q)) {
      errs.push(`${where}: a dica do Ordenar lista as peças ou diz qual fecha ("${q.hint}"), o que entrega a ordem; aponte a lógica que liga as peças, sem listar nem dizer a primeira ou a última`);
    }
    if (q.type === 'true_false') {
      // "Segundo Gênesis 8:15, então Deus disse a Noé." só repete o palco: não há o que julgar.
      const m = String(q.question || '').match(/^Segundo [^,]+,\s*(.+?)\.?$/);
      const said = m ? words(m[1]).join(' ') : '';
      if (said && words(q.passageText).join(' ').includes(said)) {
        errs.push(`${where}: o V/F só copia o versículo ("${q.question}"); afirme algo que exija ler e entender, com resposta clara`);
      }
    }
    if (generic.has(hintCanon(q.hint))) {
      errs.push(`${where}: dica genérica, que serve para qualquer pergunta ("${q.hint}"); aponte algo deste versículo (uma palavra, uma pessoa, uma ideia), sem entregar a resposta`);
    }
    if (q.type === 'complete') {
      const ans = String(opts.find((o) => o.id === q.correctOptionId)?.text || '').toLowerCase().trim();
      const visible = `${String(q.template || '').replace(/_{3,}/g, ' ')} ${q.question || ''}`.toLowerCase();
      const re = new RegExp(`(?<!\\p{L})${ans.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}(?!\\p{L})`, 'u');
      if (ans && re.test(visible)) {
        errs.push(`${where}: a resposta "${ans}" do Completar aparece em outro ponto da frase ou da pergunta; esconda outra palavra ou corte a frase`);
      }
    }
    if (q.type === 'choice' && opts.length >= 3) {
      const lens = opts.map((o) => ({ id: o.id, n: String(o.text || '').length })).sort((a, b) => b.n - a.n);
      if (lens[0].id === q.correctOptionId && lens[0].n >= 1.3 * lens[1].n) {
        errs.push(`${where}: a opção certa da Escolha é bem mais longa que as outras (${lens[0].n} contra ${lens[1].n} caracteres); escreva distratores do mesmo tamanho`);
      }
    }
  }
  return errs;
}
