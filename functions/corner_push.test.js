'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { langOf, inviteCopy } = require('./corner_push');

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
