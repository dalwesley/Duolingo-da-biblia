/**
 * Põe "· capítulo a capítulo" no título das trilhas `<livro>-cap`, para não
 * confundir "Gênesis" (livro inteiro) com "Gênesis 1–11" na lista do app.
 * Também tira o "<Livro> capítulo a capítulo: " do começo da descrição, que
 * repetiria o título. Só mexe em `title` e `description`: plano.json,
 * trail.json, trails.json do app e content_trails (update dos campos, sem
 * sobrescrever o doc). Idempotente.
 *
 *   node scripts/rename_cap_trail_titles.mjs           # só mostra
 *   node scripts/rename_cap_trail_titles.mjs --apply   # grava e sobe catalog.version
 */
import { createRequire } from 'module';
import { readdirSync, readFileSync, writeFileSync, existsSync } from 'fs';
import { join } from 'path';
import { ADMIN_DIR, APP_DATA } from './_v3_paths.mjs';

const require = createRequire(import.meta.url);
const APPLY = process.argv.includes('--apply');
const SUFFIX = ' · capítulo a capítulo';
const V3 = join(ADMIN_DIR, 'v3');

const withSuffix = (t) => (t.endsWith(SUFFIX) ? t : `${t}${SUFFIX}`);
const PREFIX = / capítulo a capítulo: (.+)$/s;
const tidyDescription = (d) => {
  const m = typeof d === 'string' && d.match(PREFIX);
  return m ? m[1][0].toUpperCase() + m[1].slice(1) : d;
};
const tidy = (doc) => ({ title: withSuffix(doc.title), description: tidyDescription(doc.description) });

// Troca só as linhas do topo, sem reformatar o resto do arquivo.
function editJson(path) {
  if (!existsSync(path)) return null;
  const raw = readFileSync(path, 'utf8');
  const doc = JSON.parse(raw);
  const next = tidy(doc);
  if (APPLY && (next.title !== doc.title || next.description !== doc.description)) {
    const out = raw
      .replace(/^( {2}"title": )"[^"]*"/m, `$1${JSON.stringify(next.title)}`)
      .replace(/^( {2}"description": )"(?:[^"\\]|\\.)*"/m, `$1${JSON.stringify(next.description)}`);
    const check = JSON.parse(out);
    if (check.title !== next.title || check.description !== next.description) {
      throw new Error(`${path}: título/descrição não trocados`);
    }
    writeFileSync(path, out);
  }
  return { before: doc, after: next };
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

async function main() {
  const slugs = readdirSync(V3).filter((d) => d.endsWith('-cap')).sort();

  for (const slug of slugs) {
    editJson(join(V3, slug, 'plano.json'));
    const r = editJson(join(V3, slug, 'trail.json'));
    console.log(`${slug.padEnd(22)} ${r.after.title} | ${r.after.description}`);
  }

  const catalogPath = join(APP_DATA, 'trails.json');
  const local = JSON.parse(readFileSync(catalogPath, 'utf8'));
  let localChanged = 0;
  for (const t of local) {
    if (!slugs.includes(t.slug)) continue;
    const next = tidy(t);
    if (next.title !== t.title || next.description !== t.description) localChanged++;
    Object.assign(t, next);
  }

  const { db, Firestore } = await firestore();
  const updates = [];
  for (const slug of slugs) {
    const snap = await db.collection('content_trails').doc(slug).get();
    if (!snap.exists) {
      console.log(`  ✗ content_trails/${slug} não existe`);
      continue;
    }
    const cur = { title: snap.get('title'), description: snap.get('description') };
    const next = tidy(cur);
    if (next.title !== cur.title || next.description !== cur.description) updates.push({ slug, ...next });
  }
  console.log(`\n${slugs.length} trilhas; trails.json muda ${localChanged}; Firestore muda ${updates.length}`);

  if (!APPLY) {
    console.log('Dry run. Para gravar: --apply');
    return;
  }

  writeFileSync(catalogPath, `${JSON.stringify(local, null, 2)}\n`);
  for (let i = 0; i < updates.length; i += 20) {
    const batch = db.batch();
    for (const u of updates.slice(i, i + 20)) {
      batch.update(db.collection('content_trails').doc(u.slug), {
        title: u.title,
        description: u.description,
        updatedAt: Firestore.FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
  if (updates.length || localChanged) {
    const version = Date.now();
    await db.collection('content_meta').doc('catalog').set(
      { version, seededAt: Firestore.FieldValue.serverTimestamp(), source: 'rename_cap_trail_titles.mjs' },
      { merge: true },
    );
    console.log(`✓ ${updates.length} em content_trails, trails.json gravado, catalog.version=${version}`);
  }
}

main().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
