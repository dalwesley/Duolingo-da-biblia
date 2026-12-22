#!/usr/bin/env node
/**
 * `uid` nos docs de membro dos grupos (rooms/{code}/members/{uid}): o
 * servidor grava em onRoomMemberCreate; os membros de antes ganham aqui.
 * A exclusão de conta e a moderação acham os grupos da pessoa por ele
 * (functions/account.js roomsOf).
 *
 *   node scripts/backfill_member_uid.mjs            # simulação
 *   node scripts/backfill_member_uid.mjs --apply
 *
 * Usa a sessão do Firebase CLI.
 */
import { createRequire } from 'module';
import { Firestore } from '@google-cloud/firestore';

const require = createRequire(import.meta.url);
const { getGlobalDefaultAccount } = require('firebase-tools/lib/auth');
const { getCredentialPathAsync } = require('firebase-tools/lib/defaultCredentials');

const PROJECT_ID = process.env.PROJECT_ID || 'trilha-biblia';
const APPLY = process.argv.includes('--apply');

const account = getGlobalDefaultAccount();
if (!account?.tokens?.refresh_token) throw new Error('Sem sessão do Firebase CLI: rode `firebase login`.');
process.env.GOOGLE_APPLICATION_CREDENTIALS = await getCredentialPathAsync(account);
const db = new Firestore({ projectId: PROJECT_ID });

let missing = 0;
for (const m of (await db.collectionGroup('members').get()).docs) {
  if (m.ref.parent.parent?.parent.id !== 'rooms') continue;
  if (m.get('uid') === m.id) continue;
  missing++;
  if (APPLY) await m.ref.update({ uid: m.id });
}
console.log(`${APPLY ? 'Gravado' : 'Simulação'}: ${missing} membros sem uid.`);
