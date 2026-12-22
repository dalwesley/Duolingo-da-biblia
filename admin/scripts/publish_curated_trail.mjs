/**
 * Publica uma trilha costurada (cenas emprestadas de outras trilhas, como
 * A Promessa) a partir de uma especificação em admin/curated/<slug>.json:
 *
 *   - `content_trails/<slug>` em português. Cada cena grava `bankTrailSlug`
 *     + `bankSection` da cena de origem (banco, estudo e pintura vêm de lá) e
 *     copia dela `hookRef` e `hookVerse`;
 *   - inglês e espanhol nos overlays do app (trails_{en,es}.json), que só
 *     chegam ao usuário na próxima versão do app;
 *   - sobe `content_meta/catalog.version` para os apps buscarem o catálogo;
 *   - grava `announceAt` (ISO) na primeira publicação: o app abre a folha
 *     "Trilha nova" para quem já estava no app, sem versão nova. Republicar
 *     com --force mantém a data; --announce anuncia de novo (agora) e
 *     --no-announce publica sem anunciar.
 *
 * Uma cena pode ter banco próprio em vez de origem (`own: { type, hookRef }`,
 * ex.: a Travessia): usa admin/v3/<slug>/questions_v3.json, section = slug da
 * cena, e o texto JFAAL de `hookRef`. Publique esse banco antes, com
 * publish_pilot_v3.mjs --trail <slug>. `unlockAfter` (opcional) passa adiante.
 *
 * Confere antes de gravar: a cena de origem existe no catálogo e tem
 * perguntas nos três modos em admin/v3/<trilha>/questions_v3.json; todo
 * texto existe nas três línguas; nenhum slug de cena já é usado por outra
 * trilha.
 *
 *   node scripts/publish_curated_trail.mjs curated/culpa-e-perdao.json           # só mostra
 *   node scripts/publish_curated_trail.mjs curated/culpa-e-perdao.json --apply   # grava
 *   ... --apply --force   # sobrescreve content_trails/<slug> se já existir
 *   ... --apply --no-announce   # trilha nova sem a folha "Trilha nova"
 */
import { createRequire } from 'module';
import { existsSync, readFileSync, writeFileSync } from 'fs';
import { dirname, join, resolve } from 'path';
import { fileURLToPath } from 'url';
import { passageText } from './_jfaal.mjs';

const require = createRequire(import.meta.url);
const __dirname = dirname(fileURLToPath(import.meta.url));
const admin = join(__dirname, '..');
const app = join(admin, '..', 'trilha_app');
const APPLY = process.argv.includes('--apply');
const FORCE = process.argv.includes('--force');
const ANNOUNCE = process.argv.includes('--announce');
const NO_ANNOUNCE = process.argv.includes('--no-announce');
const specPath = process.argv.slice(2).find((a) => !a.startsWith('--'));
if (!specPath) {
  console.error('Uso: node scripts/publish_curated_trail.mjs curated/<slug>.json [--apply] [--force]');
  process.exit(1);
}

const LANGS = ['pt', 'en', 'es'];
const MODES = ['semente', 'caminhada', 'profundezas'];
const TEXTS = ['title', 'intro', 'hookNote', 'centralInsight', 'objective'];
const readJson = (p) => JSON.parse(readFileSync(p, 'utf8'));

function text(obj, lang, where) {
  const s = obj?.[lang];
  if (typeof s !== 'string' || !s.trim()) throw new Error(`${where}: falta o texto em ${lang}`);
  return s.trim();
}

/** Catálogo local (cópia de content_trails): cena → {trilha, missão}. */
function catalogIndex() {
  const trails = readJson(join(app, 'assets/data/trails.json'));
  const scenes = new Map();
  for (const t of trails) {
    for (const mod of t.modules || []) {
      for (const m of mod.missions || []) scenes.set(`${t.slug}/${m.slug}`, { trail: t.slug, mission: m });
    }
  }
  return { trails, scenes, sceneSlugs: new Set([...scenes.values()].map((s) => s.mission.slug)) };
}

const banks = new Map();
function bankCount(trail, section) {
  if (!banks.has(trail)) {
    const p = join(admin, 'v3', trail, 'questions_v3.json');
    banks.set(trail, existsSync(p) ? readJson(p) : null);
  }
  const qs = banks.get(trail);
  if (!qs) return null;
  return Object.fromEntries(MODES.map((d) => [d, qs.filter((q) => q.section === section && q.difficulty === d).length]));
}

function build(spec, idx) {
  const seen = new Set();
  const out = {};
  for (const lang of LANGS) {
    out[lang] = {
      slug: spec.slug,
      title: text(spec.title, lang, 'trilha.title'),
      description: text(spec.description, lang, 'trilha.description'),
      icon: spec.icon,
      order: spec.order,
      comingSoon: false,
      color: spec.color,
      realm: spec.realm,
      category: spec.category,
      ...(spec.unlockAfter ? { unlockAfter: spec.unlockAfter } : {}),
      isActive: true,
      modules: spec.modules.map((mod, i) => ({
        title: text(mod.title, lang, `etapa ${i + 1}`),
        icon: mod.icon,
        missions: mod.scenes.map((sc) => {
          const where = `${sc.slug}`;
          if (lang === 'pt') {
            if (seen.has(sc.slug)) throw new Error(`${where}: slug repetido na especificação`);
            seen.add(sc.slug);
            if (idx.sceneSlugs.has(sc.slug) && idx.scenes.get(`${spec.slug}/${sc.slug}`) === undefined) {
              throw new Error(`${where}: slug já usado por outra trilha`);
            }
          }
          let scene;
          if (sc.own) {
            const verse = passageText(sc.own.hookRef);
            if (!verse) throw new Error(`${where}: hookRef sem texto JFAAL "${sc.own.hookRef}"`);
            scene = {
              slug: sc.slug,
              type: sc.own.type || 'lesson',
              stepsReward: sc.stepsReward ?? 60,
              hookRef: sc.own.hookRef,
              hookVerse: verse,
              bankSection: sc.slug,
              bankTrailSlug: spec.slug,
            };
          } else {
            const origin = idx.scenes.get(`${sc.from.trail}/${sc.from.section}`);
            if (!origin) throw new Error(`${where}: cena de origem ${sc.from.trail}/${sc.from.section} não está no catálogo`);
            const m = origin.mission;
            scene = {
              slug: sc.slug,
              type: 'lesson',
              stepsReward: sc.stepsReward ?? 60,
              hookRef: m.hookRef,
              bankSection: sc.from.section,
              bankTrailSlug: sc.from.trail,
            };
            if (m.hookVerse) scene.hookVerse = m.hookVerse;
          }
          for (const k of TEXTS) scene[k] = text(sc[k], lang, `${where}.${k}`);
          return scene;
        }),
      })),
    };
  }
  return out;
}

function writeOverlay(lang, doc) {
  const path = join(app, `assets/l10n/content/trails_${lang}.json`);
  const o = readJson(path);
  o.trails = { ...(o.trails || {}), [doc.slug]: { title: doc.title, description: doc.description } };
  o.modules = { ...(o.modules || {}) };
  o.missions = { ...(o.missions || {}) };
  doc.modules.forEach((mod, i) => {
    o.modules[`${doc.slug}:${i}`] = { title: mod.title };
    for (const m of mod.missions) {
      o.missions[m.slug] = Object.fromEntries(TEXTS.map((k) => [k, m[k]]));
    }
  });
  if (APPLY) writeFileSync(path, `${JSON.stringify(o, null, 2)}\n`);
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
  const spec = readJson(resolve(admin, specPath));
  for (const k of ['slug', 'realm', 'category', 'color', 'icon']) {
    if (!spec[k]) throw new Error(`especificação sem ${k}`);
  }
  if (!Number.isInteger(spec.order)) throw new Error('especificação sem order inteiro');
  const idx = catalogIndex();
  const docs = build(spec, idx);
  const pt = docs.pt;

  console.log(`${pt.title} (${spec.slug}) · ${spec.realm}/${spec.category} · order ${spec.order}${spec.unlockAfter ? ` · abre depois de ${spec.unlockAfter}` : ''}`);
  let problems = 0;
  for (const mod of pt.modules) {
    console.log(`\n${mod.icon} ${mod.title}`);
    for (const m of mod.missions) {
      const n = bankCount(m.bankTrailSlug, m.bankSection);
      const counts = n ? MODES.map((d) => n[d]).join('/') : 'sem banco local';
      const low = !n || MODES.some((d) => n[d] < 6);
      if (low) problems++;
      console.log(`  ${m.slug} [${m.type}] ${m.title} ← ${m.bankTrailSlug}/${m.bankSection} · ${m.hookRef} · banco ${counts}${low ? '  ⚠' : ''}`);
    }
  }
  if (problems) throw new Error(`${problems} cena(s) sem 6 perguntas em cada modo`);

  for (const lang of ['en', 'es']) writeOverlay(lang, docs[lang]);
  console.log(`\noverlays en/es: ${pt.modules.flatMap((m) => m.missions).length} cenas${APPLY ? ' gravadas' : ''}`);

  if (!APPLY) {
    console.log(`\nSimulação. Para gravar: node scripts/publish_curated_trail.mjs ${specPath} --apply`);
    return;
  }
  const { db, Firestore } = await firestore();
  const ref = db.collection('content_trails').doc(spec.slug);
  const prev = await ref.get();
  if (prev.exists && !FORCE) {
    throw new Error(`content_trails/${spec.slug} já existe (use --force para sobrescrever)`);
  }
  // Primeira publicação anuncia; republicar mantém a data que já havia.
  const kept = prev.exists ? prev.get('announceAt') : undefined;
  const announceAt = NO_ANNOUNCE
    ? undefined
    : ANNOUNCE || !prev.exists
      ? new Date().toISOString()
      : kept;
  await ref.set({
    ...pt,
    ...(announceAt ? { announceAt } : {}),
    updatedAt: Firestore.FieldValue.serverTimestamp(),
  });
  console.log(`✓ content_trails/${spec.slug}${announceAt ? ` (announceAt ${announceAt})` : ''}`);
  const version = Date.now();
  await db.collection('content_meta').doc('catalog').set(
    { version, seededAt: Firestore.FieldValue.serverTimestamp(), source: 'publish_curated_trail.mjs' },
    { merge: true },
  );
  console.log(`✓ catalog.version=${version}`);
}

main().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
