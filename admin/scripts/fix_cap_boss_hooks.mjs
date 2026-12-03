/**
 * Travessias das trilhas `-cap` foram publicadas com o título no hookRef
 * ("Travessia: …") e um resumo no hookVerse, então a abertura mostrava o
 * resumo como se fosse texto bíblico e o postal saía com o título como
 * referência. Aqui a Travessia ganha o versículo-chave da última cena do
 * mesmo módulo: o "hook" da cena, ou o 1º e 2º versos do trecho dela (a mesma
 * regra de v3_plan_trail.mjs), com o texto da JFAAL.
 *
 * Grava: plano.json (campo "hook" da Travessia, para o gerador não voltar
 * atrás), trail.json, trails.json do app e content_trails (só hookRef e
 * hookVerse das Travessias). Idempotente: Travessia que já tem referência
 * de verdade fica como está.
 *
 *   node scripts/fix_cap_boss_hooks.mjs           # só mostra
 *   node scripts/fix_cap_boss_hooks.mjs --apply   # grava e sobe catalog.version
 */
import { createRequire } from 'module';
import { readdirSync, readFileSync, writeFileSync, existsSync } from 'fs';
import { join } from 'path';
import { ADMIN_DIR, APP_DATA } from './_v3_paths.mjs';
import { BOOK_NAMES, parseRef, passageText } from './_jfaal.mjs';

const require = createRequire(import.meta.url);
const APPLY = process.argv.includes('--apply');
const V3 = join(ADMIN_DIR, 'v3');

const isRealRef = (ref) => {
  const r = parseRef(String(ref || ''));
  return Boolean(r && r.start !== null);
};

function sceneHook(scene) {
  if (scene.hook) return scene.hook;
  const r = parseRef(scene.ref);
  if (!r || r.start === null) return null;
  const end = Math.min(r.start + 1, r.end);
  const head = `${BOOK_NAMES[r.book]} ${r.chapter}:${r.start}`;
  return end === r.start ? head : `${head}–${end}`;
}

/** slug da Travessia (trail.json) → { hookRef, hookVerse }, para um plano. */
function hooksFor(slug) {
  const plan = JSON.parse(readFileSync(join(V3, slug, 'plano.json'), 'utf8'));
  const trail = JSON.parse(readFileSync(join(V3, slug, 'trail.json'), 'utf8'));
  const out = new Map();
  plan.modules.forEach((m, i) => {
    const boss = (trail.modules[i]?.missions || []).find((x) => x.type === 'boss');
    if (!boss || !m.boss) return;
    // Travessia que já tem referência de verdade fica com ela (o plano só copia).
    const hookRef = m.boss.hook
      || (isRealRef(boss.hookRef) ? boss.hookRef : sceneHook(m.scenes[m.scenes.length - 1]));
    const hookVerse = hookRef && passageText(hookRef);
    if (!hookVerse) throw new Error(`${slug} módulo ${i + 1}: sem versículo para a Travessia`);
    out.set(boss.slug, {
      hookRef, hookVerse, bossTitle: m.boss.title, bossInsight: m.boss.insight, planHasHook: Boolean(m.boss.hook),
    });
  });
  return out;
}

/** Põe "hook" depois do "insight" da Travessia, sem reformatar o plano. */
function addPlanHooks(slug, hooks) {
  const path = join(V3, slug, 'plano.json');
  let raw = readFileSync(path, 'utf8');
  let pos = 0;
  for (const h of hooks.values()) {
    if (h.planHasHook) continue;
    const title = raw.indexOf(JSON.stringify(h.bossTitle), pos);
    const key = `"insight": ${JSON.stringify(h.bossInsight)}`;
    const at = title < 0 ? -1 : raw.indexOf(key, title);
    if (at < 0) throw new Error(`${slug}: Travessia "${h.bossTitle}" não achada no plano`);
    const end = at + key.length;
    const lead = raw.slice(raw.lastIndexOf('\n', at) + 1, at);
    const hook = `"hook": ${JSON.stringify(h.hookRef)}`;
    const ins = lead.trim() === '' ? `,\n${lead}${hook}` : `, ${hook}`;
    raw = raw.slice(0, end) + ins + raw.slice(end);
    pos = end + ins.length;
  }
  const check = JSON.parse(raw);
  for (const [i, m] of check.modules.entries()) {
    if (m.boss && !m.boss.hook) throw new Error(`${slug} módulo ${i + 1}: hook não entrou no plano`);
  }
  writeFileSync(path, raw);
}

/** Troca hookRef/hookVerse das Travessias de um doc de trilha; devolve quantas. */
function patchTrail(trail, hooks) {
  let n = 0;
  for (const m of trail.modules || []) {
    for (const ms of m.missions || []) {
      const h = hooks.get(ms.slug);
      if (!h || isRealRef(ms.hookRef)) continue;
      ms.hookRef = h.hookRef;
      ms.hookVerse = h.hookVerse;
      n++;
    }
  }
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

async function main() {
  const slugs = readdirSync(V3).filter((d) => d.endsWith('-cap') && existsSync(join(V3, d, 'plano.json'))).sort();
  const all = new Map(slugs.map((s) => [s, hooksFor(s)]));

  const catalogPath = join(APP_DATA, 'trails.json');
  const local = JSON.parse(readFileSync(catalogPath, 'utf8'));
  let localN = 0;
  for (const t of local) if (all.has(t.slug)) localN += patchTrail(t, all.get(t.slug));

  const trailFiles = [];
  for (const s of slugs) {
    const path = join(V3, s, 'trail.json');
    const t = JSON.parse(readFileSync(path, 'utf8'));
    if (patchTrail(t, all.get(s))) trailFiles.push({ path, t });
  }

  const { db, Firestore } = await firestore();
  const updates = [];
  for (const s of slugs) {
    const snap = await db.collection('content_trails').doc(s).get();
    if (!snap.exists) continue;
    const t = { modules: snap.get('modules') };
    const n = patchTrail(t, all.get(s));
    if (n) updates.push({ slug: s, modules: t.modules, n });
  }

  for (const [s, hooks] of all) {
    for (const [boss, h] of hooks) console.log(`${s.padEnd(20)} ${boss.padEnd(14)} ${h.hookRef}`);
  }
  const total = updates.reduce((a, u) => a + u.n, 0);
  console.log(`\nTravessias: trails.json ${localN}; trail.json ${trailFiles.length} arquivo(s); Firestore ${total} em ${updates.length} trilha(s)`);
  if (!APPLY) {
    console.log('Dry run. Para gravar: --apply');
    return;
  }

  for (const s of slugs) addPlanHooks(s, all.get(s));
  for (const { path, t } of trailFiles) writeFileSync(path, `${JSON.stringify(t, null, 2)}\n`);
  if (localN) writeFileSync(catalogPath, `${JSON.stringify(local, null, 2)}\n`);
  for (const u of updates) {
    await db.collection('content_trails').doc(u.slug).update({
      modules: u.modules,
      updatedAt: Firestore.FieldValue.serverTimestamp(),
    });
  }
  if (updates.length) {
    const version = Date.now();
    await db.collection('content_meta').doc('catalog').set(
      { version, seededAt: Firestore.FieldValue.serverTimestamp(), source: 'fix_cap_boss_hooks.mjs' },
      { merge: true },
    );
    console.log(`✓ ${updates.length} trilha(s) em content_trails, catalog.version=${version}`);
  }
}

main().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
