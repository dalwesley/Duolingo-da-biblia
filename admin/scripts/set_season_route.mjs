#!/usr/bin/env node
/**
 * Grava `campaigns/{id}.route` (troca de cenas da Caminhada sazonal, lida
 * pelo app a partir da 1.0.50). Não mexe nos outros campos do doc.
 *
 *   node scripts/set_season_route.mjs advento-2026 ../marketing/advento-2026/route.json           # dry-run
 *   node scripts/set_season_route.mjs advento-2026 ../marketing/advento-2026/route.json --apply
 *   node scripts/set_season_route.mjs advento-2026 --clear --apply   # volta ao roteiro do código
 *
 * Usa a sessão do Firebase CLI.
 */
import { createRequire } from 'module';
import { readFileSync } from 'fs';
import { Firestore, FieldValue } from '@google-cloud/firestore';

const require = createRequire(import.meta.url);
const { getGlobalDefaultAccount } = require('firebase-tools/lib/auth');
const { getCredentialPathAsync } = require('firebase-tools/lib/defaultCredentials');

const PROJECT_ID = process.env.PROJECT_ID || 'trilha-biblia';
const APPLY = process.argv.includes('--apply');
const CLEAR = process.argv.includes('--clear');
const [campaign, file] = process.argv.slice(2).filter((a) => !a.startsWith('--'));
if (!campaign || (!CLEAR && !file)) {
  console.error('uso: set_season_route.mjs <campanha> <route.json> [--apply] | <campanha> --clear [--apply]');
  process.exit(1);
}

const account = getGlobalDefaultAccount();
if (!account?.tokens?.refresh_token) throw new Error('Firebase CLI não logado. Rode: firebase login --reauth');
process.env.GOOGLE_APPLICATION_CREDENTIALS = await getCredentialPathAsync(account);
const db = new Firestore({ projectId: PROJECT_ID });
const ref = db.doc(`campaigns/${campaign}`);

const before = (await ref.get()).get('route');
console.log(`antes: ${before ? Object.keys(before).length + ' dias trocados' : 'sem route'}`);

if (CLEAR) {
  if (APPLY) await ref.set({ route: FieldValue.delete() }, { merge: true });
  console.log(APPLY ? 'route removido' : 'dry-run: removeria route (use --apply)');
  process.exit(0);
}

const route = JSON.parse(readFileSync(file, 'utf8'));
for (const [day, o] of Object.entries(route)) {
  const n = Number(day);
  if (!Number.isInteger(n) || n < 1 || n > 40 || !o.slug || !o.trail) throw new Error(`dia inválido: ${day}`);
  const trail = await db.doc(`content_trails/${o.trail}`).get();
  const slugs = (trail.get('modules') || []).flatMap((m) => (m.missions || []).map((x) => x.slug));
  if (!slugs.includes(o.slug)) throw new Error(`dia ${day}: ${o.slug} não está em content_trails/${o.trail}`);
  console.log(`dia ${day}: ${o.slug} (${o.trail}) ok`);
}
// Substitui o route inteiro (update troca o campo, não mescla dias antigos).
if (APPLY) {
  if ((await ref.get()).exists) await ref.update({ route });
  else await ref.set({ route });
}
console.log(APPLY ? `gravado: ${Object.keys(route).length} dias` : 'dry-run (use --apply)');
