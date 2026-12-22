/**
 * Aplica o Conectar novo (docs/PONTE_DE_PALAVRAS.md) nas cenas V3 a partir de
 * um arquivo de correções revisável:
 *
 *   {
 *     "trails": ["genesis-1-11", "exodo-cap"],
 *     "questions": {
 *       "<id da pergunta>": { "link": {...}, "passageB": {...}, ... },
 *       "<id da Travessia>": { "pairs": [...] }
 *     }
 *   }
 *
 * Cada chave substitui o campo na pergunta; `null` apaga. Só toca perguntas
 * `connect`. Sem --write, só mostra o que mudaria.
 *
 *   node admin/scripts/apply_word_bridge.mjs admin/v3/_bridge/piloto-genesis.json [--write]
 */
import { readdirSync, readFileSync, writeFileSync } from 'fs';
import { join } from 'path';
import { trailDir } from './_v3_paths.mjs';

const file = process.argv[2];
const write = process.argv.includes('--write');
if (!file) {
  console.error('uso: apply_word_bridge.mjs <correções.json> [--write]');
  process.exit(1);
}
const patch = JSON.parse(readFileSync(file, 'utf8'));
const pending = new Map(Object.entries(patch.questions || {}));

let changed = 0;
for (const trail of patch.trails || []) {
  const dir = join(trailDir(trail), 'cenas');
  for (const f of readdirSync(dir).filter((x) => x.endsWith('.json')).sort()) {
    const path = join(dir, f);
    const data = JSON.parse(readFileSync(path, 'utf8'));
    let touched = false;
    for (const q of data.questions || []) {
      const fix = pending.get(q.id);
      if (!fix) continue;
      pending.delete(q.id);
      if (q.type !== 'connect') {
        console.error(`✗ ${q.id}: não é connect (${q.type})`);
        process.exitCode = 1;
        continue;
      }
      const keys = [];
      for (const [k, v] of Object.entries(fix)) {
        if (k === 'id' || k === 'type' || k === 'difficulty' || k === 'section' || k === 'trail') {
          console.error(`✗ ${q.id}: não muda "${k}"`);
          process.exitCode = 1;
          continue;
        }
        if (v === null) delete q[k];
        else q[k] = v;
        keys.push(k);
      }
      // O enunciado mora em três campos; mudar um muda os três.
      if (fix.question && !fix.prompt) q.prompt = fix.question;
      if (fix.question && !fix.cue) q.cue = fix.question;
      if (fix.correctOptionId && !fix.correctAnswer) q.correctAnswer = fix.correctOptionId;
      touched = true;
      changed++;
      console.log(`  ${q.id}: ${keys.join(', ')}`);
    }
    if (touched && write) writeFileSync(path, `${JSON.stringify(data, null, 2)}\n`);
  }
}
for (const id of pending.keys()) {
  console.error(`✗ ${id}: pergunta não encontrada nas trilhas listadas`);
  process.exitCode = 1;
}
console.log(`${write ? '✓ gravado' : '(prévia)'}: ${changed} pergunta(s)`);
