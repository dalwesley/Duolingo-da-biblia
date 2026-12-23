/**
 * Traduz o Atlas (pessoas e lugares do TIPNR) para português.
 *
 * Lê trilha_app/scripts/.atlas_todo.json (gerado por build_atlas.py) e grava
 * trilha_app/scripts/atlas_pt.json: { id: { n, a?, b, s } }.
 * O nome sai da grafia dos versículos JFAAL mandados junto, não do inglês.
 * Retomável: o que já está em atlas_pt.json não é pedido de novo.
 *
 *   node scripts/translate_atlas.mjs [--limit N] [--batch 40] [--model claude-sonnet-5-5] [--jobs 4]
 *
 * Depois: python3 trilha_app/scripts/build_atlas.py
 */
import { readFileSync, writeFileSync, existsSync } from 'fs';
import { dirname, resolve } from 'path';
import { fileURLToPath } from 'url';
import { complete, parseJsonReply } from './_llm.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const APP = resolve(here, '../../trilha_app/scripts');
const TODO = resolve(APP, '.atlas_todo.json');
const OUT = resolve(APP, 'atlas_pt.json');

const arg = (name, fallback) => {
  const i = process.argv.indexOf(`--${name}`);
  return i > 0 ? process.argv[i + 1] : fallback;
};
const LIMIT = Number(arg('limit', Infinity));
const BATCH = Number(arg('batch', 40));
const MODEL = arg('model', 'claude-sonnet-5-5');
const JOBS = Number(arg('jobs', 4));

const SYSTEM = `Você traduz fichas de pessoas e lugares da Bíblia para o português do Brasil, para um app de leitura bíblica.

Para cada item você recebe: id, tipo (man, woman, place), nome em inglês, outras formas do nome, uma descrição curta (brief) e um resumo (short) em inglês, e até 4 versículos da Bíblia JFAAL em português onde o nome aparece.

Devolva SÓ um objeto JSON: { "<id>": { "n": "...", "a": ["..."], "b": "...", "s": "..." }, ... } com todos os ids recebidos.

Regras:
- n: o nome como está escrito nos versículos em português, letra por letra (acentos incluídos). Se os versículos mostram mais de uma forma, n é a forma do nome principal (a que corresponde ao nome em inglês) e as outras vão em a. Ex.: Abraham com versículos "Abrão" e "Abraão" → n "Abraão", a ["Abrão"]. Se o nome não aparece nos versículos, use a grafia tradicional da Almeida.
- a: outras formas que aparecem nos versículos ou nomes alternativos conhecidos em português. Omita se não houver.
- b: até 8 palavras, sem ponto final, começa com maiúscula. Ex.: "Patriarca chamado por Deus", "Cidade no centro de Canaã", "Filho de Hamor".
- s: uma frase de até 30 palavras, com ponto final. Fiel ao resumo em inglês, sem acrescentar fatos. Sem referências bíblicas. Nomes de outras pessoas e lugares na grafia tradicional da Almeida (Terá, Ló, Siquém, Harã, Canaã, Jacó, Moisés, Josué, Davi, Salomão).
- Tom neutro, informativo, sem linguagem de nenhuma denominação. Nunca use a palavra "estudo".
- "LORD" = "SENHOR"; "God" = "Deus".
- Se o resumo em inglês estiver vazio, escreva s a partir do brief e dos versículos, sem inventar.`;

function load(path, fallback) {
  return existsSync(path) ? JSON.parse(readFileSync(path, 'utf8')) : fallback;
}

const todo = load(TODO, []);
const done = load(OUT, {});
const pending = todo.filter((x) => !done[x.id]).slice(0, LIMIT);
console.log(`a traduzir: ${pending.length} de ${todo.length} (modelo ${MODEL}, lotes de ${BATCH})`);

const batches = [];
for (let i = 0; i < pending.length; i += BATCH) batches.push(pending.slice(i, i + BATCH));

let usage = { input: 0, output: 0, cached: 0 };
let next = 0;
let saved = 0;

function save() {
  const sorted = Object.fromEntries(Object.entries(done).sort(([a], [b]) => a.localeCompare(b)));
  writeFileSync(OUT, JSON.stringify(sorted, null, 1) + '\n');
}

async function run(batch, tries = 0) {
  const items = batch.map((x) => ({
    id: x.id,
    tipo: x.kind,
    en: x.en,
    outras: x.alt,
    brief: x.brief,
    short: x.short,
    versiculos: x.verses,
  }));
  try {
    const res = await complete({
      provider: 'anthropic',
      model: MODEL,
      system: SYSTEM,
      user: JSON.stringify(items),
      maxTokens: 16000,
      effort: 'low',
    });
    usage.input += res.usage.input;
    usage.output += res.usage.output;
    usage.cached += res.usage.cached;
    const obj = parseJsonReply(res.text);
    let got = 0;
    for (const x of batch) {
      const t = obj?.[x.id];
      if (t && typeof t.n === 'string' && t.n && typeof t.s === 'string') {
        const entry = { n: t.n.trim(), b: String(t.b || '').trim(), s: t.s.trim() };
        const alt = (Array.isArray(t.a) ? t.a : []).map((s) => String(s).trim()).filter((s) => s && s !== entry.n);
        if (alt.length) entry.a = alt;
        done[x.id] = entry;
        got++;
      }
    }
    if (got < batch.length && tries < 2) {
      const missing = batch.filter((x) => !done[x.id]);
      return run(missing, tries + 1);
    }
  } catch (e) {
    if (tries < 2) return run(batch, tries + 1);
    console.error(`lote falhou: ${batch[0].id}…: ${e.message}`);
  }
}

async function worker() {
  while (next < batches.length) {
    const batch = batches[next++];
    await run(batch);
    saved++;
    save();
    process.stdout.write(`\r${saved}/${batches.length} lotes · ${Object.keys(done).length} prontos`);
  }
}

await Promise.all(Array.from({ length: Math.min(JOBS, batches.length) }, worker));
save();
console.log(`\ntokens: entrada ${usage.input}, cache ${usage.cached}, saída ${usage.output}`);
