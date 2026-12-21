'use strict';

/**
 * Texto do push de convite de Desafio (Esquina). Idioma do app da pessoa
 * convidada (`settings.language`: pt/en/es; "device" ou vazio cai no pt).
 */
function langOf(privateData) {
  const raw = privateData?.settings?.language;
  return raw === 'en' || raw === 'es' ? raw : 'pt';
}

/**
 * Nome limpo para o título do push: sem caracteres de controle nem de
 * direção de texto, espaços juntados, no máximo 40 caracteres.
 */
function cleanName(raw) {
  return String(raw || '')
    // eslint-disable-next-line no-control-regex
    .replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u2028-\u202e\u2060-\u2069\ufeff]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim()
    .slice(0, 40);
}

function firstName(name, lang) {
  const fallback = { pt: 'Alguém', en: 'Someone', es: 'Alguien' }[lang] || 'Alguém';
  return cleanName(name).split(' ')[0] || fallback;
}

/** No máximo um push de convite por par (quem chama → quem é chamado) a cada 6 h. */
const PUSH_GAP_MS = 6 * 3600 * 1000;

/** Id do doc `cornerPushLog/{id}` (só o servidor lê e grava). */
function pushPairKey(fromId, toId) {
  return `${fromId}_${toId}`;
}

/** Pode mandar o push agora? [lastMs] = último push desse par (ou nada). */
function pushAllowed(lastMs, nowMs) {
  return !(typeof lastMs === 'number' && nowMs - lastMs < PUSH_GAP_MS);
}

/**
 * @param {object} corner doc de `corners/{id}` (kind, revenge, challengerName)
 * @param {string} lang pt | en | es
 * @param {string} [name] nome de quem chamou pelo perfil (`users/{uid}`);
 *   vale no lugar do `challengerName` do doc, que o aparelho escreve.
 */
function inviteCopy(corner, lang, name) {
  const who = firstName(name !== undefined ? name : corner?.challengerName, lang);
  const fornalha = corner?.kind === 'fornalha';
  const revenge = corner?.revenge === true;
  const copy = {
    pt: {
      title: revenge ? `${who} pediu revanche` : `${who} te desafiou`,
      body: fornalha
        ? 'Na Fornalha de amanhã: quem acertar mais vence. Aceite no app.'
        : 'Cada um na sua cena, até domingo. Aceite no app.',
    },
    en: {
      title: revenge ? `${who} wants a rematch` : `${who} challenged you`,
      body: fornalha
        ? "In tomorrow's Furnace: most right answers wins. Accept in the app."
        : 'Each in your own scene, until Sunday. Accept in the app.',
    },
    es: {
      title: revenge ? `${who} pidió revancha` : `${who} te desafió`,
      body: fornalha
        ? 'En el Horno de mañana: gana quien acierte más. Acepta en la app.'
        : 'Cada uno en su escena, hasta el domingo. Acepta en la app.',
    },
  };
  return copy[lang] || copy.pt;
}

module.exports = { langOf, inviteCopy, cleanName, pushAllowed, pushPairKey, PUSH_GAP_MS };
