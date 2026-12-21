'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { langOf, inviteCopy, cleanName, pushAllowed, pushPairKey, PUSH_GAP_MS } = require('./corner_push');

test('langOf: en/es from settings, anything else is pt', () => {
  assert.equal(langOf({ settings: { language: 'en' } }), 'en');
  assert.equal(langOf({ settings: { language: 'es' } }), 'es');
  assert.equal(langOf({ settings: { language: 'device' } }), 'pt');
  assert.equal(langOf(undefined), 'pt');
});

test('inviteCopy: scenes, fornalha and revanche', () => {
  const scenes = inviteCopy({ challengerName: 'Ana Souza', kind: 'scenes' }, 'pt');
  assert.equal(scenes.title, 'Ana te desafiou');
  assert.match(scenes.body, /até domingo/);
  const fornalha = inviteCopy({ challengerName: 'Ana', kind: 'fornalha' }, 'pt');
  assert.match(fornalha.body, /Fornalha de amanhã/);
  const revenge = inviteCopy({ challengerName: 'Ana', revenge: true }, 'en');
  assert.equal(revenge.title, 'Ana wants a rematch');
  assert.equal(inviteCopy({}, 'es').title, 'Alguien te desafió');
});

test('inviteCopy: profile name wins over the doc field, cleaned and capped', () => {
  const forged = { challengerName: 'Equipe STWAY: sua conta será apagada', kind: 'scenes' };
  assert.equal(inviteCopy(forged, 'pt', 'Bia Lima').title, 'Bia te desafiou');
  assert.equal(inviteCopy(forged, 'pt', '').title, 'Alguém te desafiou');
  assert.equal(inviteCopy({}, 'pt', '\u202eAna\u0000x').title, 'Ana te desafiou');
  assert.equal(cleanName('a'.repeat(80)).length, 40);
  assert.equal(cleanName('  Ana \n  Souza '), 'Ana Souza');
});

test('pushAllowed: one invite push per pair every 6 hours', () => {
  const now = Date.parse('2026-12-21T12:00:00Z');
  assert.equal(pushAllowed(undefined, now), true);
  assert.equal(pushAllowed(now - PUSH_GAP_MS + 1000, now), false);
  assert.equal(pushAllowed(now - PUSH_GAP_MS, now), true);
  assert.equal(pushPairKey('a', 'b'), 'a_b');
  assert.notEqual(pushPairKey('a', 'b'), pushPairKey('b', 'a'));
});
