/**
 * Marca trilhas já publicadas como "novas" (`announceAt` em
 * content_trails/<slug>, texto ISO) e sobe `content_meta/catalog.version`.
 * O app abre a folha "Trilha nova" para quem estava no app antes dessa data
 * e ainda não começou a trilha (janela de 30 dias), sem versão nova.
 *
 * publish_curated_trail.mjs e o painel (rascunho → publicada) já gravam a
 * data sozinhos; este script serve para trilha publicada por outro caminho,
 * para anunciar de novo ou para tirar o anúncio.
 *
 *   node scripts/announce_trails.mjs gente-falha os-sete-sinais          # só mostra
 *   node scripts/announce_trails.mjs gente-falha --apply                 # grava (agora)
 *   node scripts/announce_trails.mjs gente-falha --at 2026-12-21T18:00:00Z --apply
 *   node scripts/announce_trails.mjs gente-falha --clear --apply         # tira o anúncio
 */
import { createRequire } from 'module';

const require = createRequire(import.meta.url);
const args = process.argv.slice(2);
const APPLY = args.includes('--apply');
const CLEAR = args.includes('--clear');
const atIdx = args.indexOf('--at');
const atRaw = atIdx >= 0 ? args[atIdx + 1] : undefined;
const slugs = args.filter((a, i) => !a.startsWith('--') && (atIdx < 0 || i !== atIdx + 1));

async function firestore() {
  const { Firestore } = await import('@google-cloud/firestore');
  const { getGlobalDefaultAccount } = require('firebase-tools/lib/auth');
  const { getCredentialPathAsync } = require('firebase-tools/lib/defaultCredentials');
  const account = getGlobalDefaultAccount();
  if (!account?.tokens?.refresh_token) throw new Error('Firebase CLI não logado. Rode: firebase login --reauth');
  process.env.GOOGLE_APPLICATION_CREDENTIALS = await getCredentialPathAsync(account);
  return { db: new Firestore({ projectId: process.env.FIREBASE_PROJECT || 'trilha-biblia' }), Firestore };
}

async function main() {
  if (!slugs.length) throw new Error('Passe ao menos um slug de trilha.');
  let at;
  if (!CLEAR) {
    const date = atRaw ? new Date(atRaw) : new Date();
    if (Number.isNaN(date.getTime())) throw new Error(`--at inválido: ${atRaw}`);
    at = date.toISOString();
  }
  const { db, Firestore } = await firestore();
  const refs = slugs.map((s) => db.collection('content_trails').doc(s));
  for (const ref of refs) {
    const snap = await ref.get();
    if (!snap.exists) throw new Error(`content_trails/${ref.id} não existe`);
    const was = snap.get('announceAt') ?? '—';
    const soon = snap.get('comingSoon') === true ? ' (em breve: o app não anuncia)' : '';
    console.log(`${ref.id}: announceAt ${was} → ${CLEAR ? 'removido' : at}${soon}`);
  }
  if (!APPLY) {
    console.log('\nSimulação. Para gravar, acrescente --apply.');
    return;
  }
  for (const ref of refs) {
    await ref.update({ announceAt: CLEAR ? Firestore.FieldValue.delete() : at });
  }
  const version = Date.now();
  await db.collection('content_meta').doc('catalog').set(
    { version, seededAt: Firestore.FieldValue.serverTimestamp(), source: 'announce_trails.mjs' },
    { merge: true },
  );
  console.log(`✓ ${refs.length} trilha(s); catalog.version=${version}`);
}

main().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
