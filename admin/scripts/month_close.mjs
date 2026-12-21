#!/usr/bin/env node
/**
 * Fechamento do mês da Caravana à mão (mesma conta de functions/month_close.js).
 *
 *   node scripts/month_close.mjs 2026-12            # simulação: só mostra
 *   node scripts/month_close.mjs 2026-12 --apply    # grava (se ainda não fechou)
 *   node scripts/month_close.mjs 2026-12 --apply --force   # refaz um mês fechado
 *
 * Não manda push (isso é só a função agendada). Usa a sessão do Firebase CLI.
 */
import { createRequire } from 'module';
import { FieldValue, Firestore } from '@google-cloud/firestore';

const require = createRequire(import.meta.url);
const { getGlobalDefaultAccount } = require('firebase-tools/lib/auth');
const { getCredentialPathAsync } = require('firebase-tools/lib/defaultCredentials');
const monthClose = require('../../functions/month_close.js');

const PROJECT_ID = process.env.PROJECT_ID || 'trilha-biblia';
const args = process.argv.slice(2);
const month = args.find((a) => /^\d{4}-\d{2}$/.test(a));
const APPLY = args.includes('--apply');
const FORCE = args.includes('--force');

if (!month) {
  console.error('Uso: node scripts/month_close.mjs YYYY-MM [--apply] [--force]');
  process.exit(1);
}

const account = getGlobalDefaultAccount();
if (!account?.tokens?.refresh_token) {
  throw new Error('Firebase CLI não logado. Rode: firebase login --reauth');
}
process.env.GOOGLE_APPLICATION_CREDENTIALS = await getCredentialPathAsync(account);
const db = new Firestore({ projectId: PROJECT_ID });

const res = await monthClose.settleMonth(db, FieldValue, month, { apply: APPLY, force: FORCE });
if (res.skipped) {
  console.log(`${month} já está fechado. Use --force para refazer.`);
}
const { close } = res;
const who = (e) => `${e.name || '(sem nome)'}`;
console.log(`\nCaravana ${month} — ${close.walkers} pessoas caminharam\n`);
if (close.journey) {
  const j = close.journey;
  const hit = j.goalDay ? `batida no dia ${j.goalDay}` : 'não batida';
  console.log(`Meta: ${j.scenes} de ${j.goal} cenas (${hit})`);
  console.log(`Por dia: ${j.daily.join(' ')}\n`);
}
for (const [mode, list] of Object.entries(close.podium)) {
  console.log(`Pódio ${mode}:`);
  for (const e of list) console.log(`  ${e.place}º ${who(e)} — ${e.steps} passos`);
  if (!list.length) console.log('  (vazio)');
}
const t = close.titles;
const line = (label, title, unit, extra = () => '') =>
  console.log(
    `${label}: ${title ? `${title.winners.map((w) => who(w) + extra(w)).join(', ')} — ${title.value} ${unit}` : '(ninguém)'}`,
  );
console.log('');
line('Constante', t.constante, 'dias');
line('Guardião', t.guardiao, 'capítulos', (w) => ` [${w.book}${w.hidden ? ', Bíblia escondida' : ''}]`);
console.log(
  `Companheiro: ${t.companheiro ? `${t.companheiro.pairs.map((p) => monthClose.pairMembers(p).map(who).join(' + ')).join('; ')} — ${t.companheiro.value} dias juntos` : '(ninguém)'}`,
);
line('Desafiante', t.desafiante, 'desafios');
console.log(`\n${APPLY && !res.skipped ? 'Gravado.' : 'Simulação: nada foi gravado.'}`);
