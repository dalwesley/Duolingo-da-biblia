#!/usr/bin/env node
/**
 * Roda à mão o que a função agendada `fornalhaTick` faz: grava a Fornalha
 * de hoje e de amanhã (Brasília) se ainda não existirem.
 * Usa a mesma lógica de functions/fornalha.js e a sessão do Firebase CLI.
 *
 * Uso: node admin/scripts/fornalha_ensure_days.mjs
 */
import { createRequire } from 'module';
import { Firestore, FieldValue } from '@google-cloud/firestore';

const require = createRequire(import.meta.url);
const { getGlobalDefaultAccount } = require('firebase-tools/lib/auth');
const { getCredentialPathAsync } = require('firebase-tools/lib/defaultCredentials');
const fornalha = require('../../functions/fornalha.js');

const PROJECT_ID = process.env.PROJECT_ID || 'trilha-biblia';

const account = getGlobalDefaultAccount();
if (!account?.tokens?.refresh_token) {
  throw new Error('Sem sessão do Firebase CLI: rode `firebase login`.');
}
process.env.GOOGLE_APPLICATION_CREDENTIALS = await getCredentialPathAsync(account);
const db = new Firestore({ projectId: PROJECT_ID });

const logger = { info: console.log, warn: console.warn, error: console.error };
const created = await fornalha.ensureDays(db, FieldValue, Date.now(), logger);
console.log(created.length ? `Dias gravados: ${created.join(', ')}` : 'Hoje e amanhã já existiam.');
for (const day of [fornalha.brDay(Date.now()), fornalha.addDays(fornalha.brDay(Date.now()), 1)]) {
  const d = (await db.doc(`fornalha/${day}`).get()).data();
  if (!d) continue;
  console.log(`${day}: ${d.trail} · ${d.section} · ${d.passageRef}`);
  for (const q of d.questions) console.log(`  [${q.difficulty}/${q.type}] ${q.prompt || q.question}`);
}
