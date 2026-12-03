/**
 * Corrige palavras sem acento nos textos das trilhas (título, subtítulo,
 * intro, hookNote, objetivo, frase-resumo, descrição e título de módulo).
 * Nunca mexe em slug, section, category ou referência. Troca palavra inteira
 * por uma lista fixa (WORDS), então é idempotente.
 *
 * Onde: content_trails (update dos campos `modules`/`title`/`description`),
 * trilha_app/assets/data/trails.json e trilha_app/assets/l10n/content/trails_pt.json.
 *
 *   node scripts/fix_accents.mjs           # só mostra
 *   node scripts/fix_accents.mjs --apply   # grava e sobe catalog.version
 */
import { createRequire } from 'module';
import { readFileSync, writeFileSync } from 'fs';
import { join } from 'path';
import { APP_DATA } from './_v3_paths.mjs';

const require = createRequire(import.meta.url);
const APPLY = process.argv.includes('--apply');

const WORDS = {
  Joao: 'João', nao: 'não', Nao: 'Não',
  Esperanca: 'Esperança', esperanca: 'esperança',
  provacao: 'provação', Revisao: 'Revisão', revisao: 'revisão',
  Fe: 'Fé', fe: 'fé',
  Oracao: 'Oração', oracao: 'oração', paciencia: 'paciência',
  ressurreicao: 'ressurreição', fieis: 'fiéis',
  alianca: 'aliança', Alianca: 'Aliança', coracao: 'coração',
  comunhao: 'comunhão', graca: 'graça', Graca: 'Graça',
  sacrificio: 'sacrifício', unico: 'único', sacerdocio: 'sacerdócio',
  lingua: 'língua', pacificas: 'pacíficas', frutifera: 'frutífera',
  dominio: 'domínio', dependencia: 'dependência', heranca: 'herança',
  apostolica: 'apostólica', apostolos: 'apóstolos',
  misericordia: 'misericórdia', Misericordia: 'Misericórdia', perseveranca: 'perseverança', presenca: 'presença',
  comeca: 'começa', biblica: 'bíblica', obediencia: 'obediência', visivel: 'visível',
  circunstancia: 'circunstância', ambicao: 'ambição', destinatarios: 'destinatários',
  expiacao: 'expiação', justica: 'justiça', cristao: 'cristão', propiciacao: 'propiciação',
  missionarios: 'missionários', geracao: 'geração', leviticos: 'levíticos',
};
// Depois das palavras: "e" que é verbo, e "pratica" que é substantivo.
const PHRASES = [
  ['fé e feita', 'fé é feita'],
  ['não e inventada', 'não é inventada'],
  ['doutrina e pratica', 'doutrina e prática'],
];
const RE = new RegExp(`(?<![\\p{L}-])(${Object.keys(WORDS).join('|')})(?![\\p{L}-])`, 'gu');
const fix = (s) => {
  if (typeof s !== 'string') return s;
  let out = s.replace(RE, (w) => WORDS[w]);
  for (const [a, b] of PHRASES) out = out.split(a).join(b);
  return out;
};

const TEXT = ['title', 'subtitle', 'intro', 'hookNote', 'objective', 'centralInsight', 'description'];
const changes = [];

function fixObj(obj, where) {
  let n = 0;
  for (const k of TEXT) {
    const next = fix(obj[k]);
    if (next !== obj[k]) {
      changes.push(`${where}.${k}: ${obj[k]} → ${next}`);
      obj[k] = next;
      n++;
    }
  }
  return n;
}

function fixTrail(t) {
  let n = fixObj(t, t.slug);
  (t.modules || []).forEach((m, i) => {
    n += fixObj(m, `${t.slug}.modules[${i}]`);
    (m.missions || []).forEach((ms) => { n += fixObj(ms, `${t.slug}.${ms.slug}`); });
  });
  return n;
}

async function firestore() {
  const { Firestore } = await import('@google-cloud/firestore');
  const { getGlobalDefaultAccount } = require('firebase-tools/lib/auth');
  const { getCredentialPathAsync } = require('firebase-tools/lib/defaultCredentials');
  const account = getGlobalDefaultAccount();
  if (!account?.tokens?.refresh_token) throw new Error('Firebase CLI não logado. Rode: firebase login --reauth');
  process.env.GOOGLE_APPLICATION_CREDENTIALS = await getCredentialPathAsync(account);
  return { db: new Firestore({ projectId: process.env.FIREBASE_PROJECT || 'trilha-biblia' }), Firestore };
}

// trails_pt.json: { trails: {slug: {...}}, modules: {...}, missions: {...} } com campos de texto.
function fixOverlay(node, where) {
  let n = 0;
  if (!node || typeof node !== 'object') return 0;
  for (const [k, v] of Object.entries(node)) {
    if (typeof v === 'string' && TEXT.includes(k)) {
      const next = fix(v);
      if (next !== v) {
        changes.push(`trails_pt ${where}.${k}: ${v} → ${next}`);
        node[k] = next;
        n++;
      }
    } else if (v && typeof v === 'object') {
      n += fixOverlay(v, `${where}.${k}`);
    }
  }
  return n;
}

async function main() {
  const catalogPath = join(APP_DATA, 'trails.json');
  const local = JSON.parse(readFileSync(catalogPath, 'utf8'));
  let localN = 0;
  for (const t of local) localN += fixTrail(t);

  const overlayPath = join(APP_DATA, '..', 'l10n', 'content', 'trails_pt.json');
  const overlay = JSON.parse(readFileSync(overlayPath, 'utf8'));
  const overlayN = fixOverlay(overlay, '');

  const { db, Firestore } = await firestore();
  const snaps = await db.collection('content_trails').get();
  const updates = [];
  for (const snap of snaps.docs) {
    const t = { slug: snap.id, title: snap.get('title'), description: snap.get('description'), modules: snap.get('modules') };
    if (fixTrail(t)) updates.push(t);
  }

  console.log(changes.join('\n'));
  console.log(`\ntrails.json ${localN} campos; trails_pt.json ${overlayN}; Firestore ${updates.length} trilhas (${updates.map((u) => u.slug).join(', ')})`);
  if (!APPLY) {
    console.log('Dry run. Para gravar: --apply');
    return;
  }

  if (localN) writeFileSync(catalogPath, `${JSON.stringify(local, null, 2)}\n`);
  if (overlayN) writeFileSync(overlayPath, `${JSON.stringify(overlay, null, 2)}\n`);
  for (const u of updates) {
    const data = { modules: u.modules, updatedAt: Firestore.FieldValue.serverTimestamp() };
    if (u.title !== undefined) data.title = u.title;
    if (u.description !== undefined) data.description = u.description;
    await db.collection('content_trails').doc(u.slug).update(data);
  }
  if (updates.length) {
    const version = Date.now();
    await db.collection('content_meta').doc('catalog').set(
      { version, seededAt: Firestore.FieldValue.serverTimestamp(), source: 'fix_accents.mjs' },
      { merge: true },
    );
    console.log(`✓ ${updates.length} em content_trails, catalog.version=${version}`);
  }
}

main().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
