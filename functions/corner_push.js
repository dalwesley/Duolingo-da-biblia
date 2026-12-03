'use strict';

/**
 * Texto do push de convite de Desafio (Esquina). Idioma do app da pessoa
 * convidada (`settings.language`: pt/en/es; "device" ou vazio cai no pt).
 */
function langOf(privateData) {
  const raw = privateData?.settings?.language;
  return raw === 'en' || raw === 'es' ? raw : 'pt';
}

function firstName(name, lang) {
  const fallback = { pt: 'Alguém', en: 'Someone', es: 'Alguien' }[lang];
  return String(name || '').trim().split(/\s+/)[0] || fallback;
}

/**
 * @param {object} corner doc de `corners/{id}` (kind, revenge, challengerName)
 * @param {string} lang pt | en | es
 */
function inviteCopy(corner, lang) {
  const who = firstName(corner?.challengerName, lang);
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

module.exports = { langOf, inviteCopy };
