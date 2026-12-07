import 'package:flutter/material.dart';

/// Cores de marca e UI compartilhada do STWAY.
///
/// Use **só** estes tokens em telas/chrome/CTAs.
/// Atmosferas de trilha, fase do dia e pintura de cena ficam
/// nos arquivos que as consomem — evita misturar paleta de cena com botão.
///
/// Âncora: logo (navy → glow → path) + “A” dourado do wordmark.
/// Regra de tela: no máx. 2 cromáticos — (modo **ou** presença) + ouro.
/// Norte: ouro avança · glow vive · branco só no toque da cena · chrome o resto.
///
/// Chrome (regra):
/// - Fundo: Appearance / DayPhase / night*
/// - Texto: textOnDark / Appearance.text|textMuted
/// - Ouro sólido: [accent] (#F4A80C) — CTA / recompensa / seleção na cena
/// - Modos: Observação [sprout], Compreensão [coral], Interpretação [orchid]
/// - Presença / sucesso: [glow] — path aceso da splash
/// - CTA: [accent] chapado + inkOnAccent
/// - Borda accent: alpha ≥ 0.55 (senão vira “dourado”)
class AppColors {
  AppColors._();

  // Marca — camadas da logo (navy → rim #4288D8) + “A” âmbar (#F4A80C).
  static const primary = Color(0xFF3E86D6);
  static const primaryLight = Color(0xFF7AACE4);
  static const primaryDark = Color(0xFF060C16);

  /// CTA / conquista — âmbar do “A” no wordmark (#F4A80C), chapado.
  static const accent = Color(0xFFE9A53A);
  static const accentDark = Color(0xFFA8721F);
  static const accentSoft = Color(0xFFD4B06A);

  /// Variante mais clara do accent — nunca como ouro sólido de UI.
  static const accentBright = Color(0xFFF6C24A);
  static const inkOnAccent = Color(0xFF140E00);

  /// Azul da nuvem e da borda acesa da logo — presença, acerto, vida.
  static const glow = Color(0xFF6FA8CF);

  /// Alias legado — preferir [glow].
  static const teal = glow;

  /// Sequência — o mesmo ouro do botão. Um metal só, não um segundo laranja.
  static const streak = accent;

  /// Observação — mint frio, vizinho do glow (não disputa o ouro).
  static const sprout = Color(0xFF8CBF8F);
  static const inkOnSprout = Color(0xFF0A160C);

  /// Versões escuras dos modos — só sobre placa clara (marfim da cena),
  /// onde o tom do céu some (≥4.5:1 no marfim).
  static const sproutDeep = Color(0xFF2F6B3A);
  static const coralDeep = Color(0xFF8F4A28);
  static const orchidDeep = Color(0xFF3D4A9E);

  /// Compreensão — coral soft, único quente de modo (abaixo do ouro).
  static const coral = Color(0xFFD98F6B);
  static const coralBright = Color(0xFFE0B098);
  static const inkOnCoral = Color(0xFF1A0A04);

  /// Interpretação — lilac-azul da família navy (não magenta).
  static const orchid = Color(0xFF9AA3E0);
  static const orchidBright = Color(0xFFA8B4FF);
  static const inkOnOrchid = Color(0xFF0C0E1C);
  static const ice = Color(0xFF4E96DE);
  static const iceSoft = Color(0xFF9EC4EA);
  static const iceDeep = Color(0xFF102840);

  static const error = Color(0xFFE0606A);

  /// Curtida — vermelho chapado do coração. Não é [error] (resposta errada).
  static const heart = Color(0xFFE23B4A);

  /// Poeira — quem está parado há dias (dupla, semente, aceno).
  static const dust = Color(0xFFC4A070);

  /// Sombra projetada de palco (cartas, faixas de versículo).
  static const dropShadow = Color(0x59000000);

  /// Véu atrás de sheets e diálogos — o mesmo em todo o app.
  /// Opacidade alta: nas telas escuras, ~60% quase não se nota.
  static const scrim = Color(0xCC000000);

  /// Ouro, mint, coral, lilac e o vermelho da curtida — chrome chapado,
  /// sem misturar branco no glifo.
  static bool isSolidChrome(Color color) {
    final v = color.toARGB32();
    return v == accent.toARGB32() ||
        v == sprout.toARGB32() ||
        v == accentBright.toARGB32() ||
        v == coral.toARGB32() ||
        v == coralBright.toARGB32() ||
        v == orchid.toARGB32() ||
        v == orchidBright.toARGB32() ||
        v == heart.toARGB32();
  }

  /// Tinta de glifo que punciona no céu pintado e nos cards.
  ///
  /// Ouro/mint/coral/lilac ficam chapados. Ciano/azul do céu (cedar, slate,
  /// ice, primary, glow) sobem rumo ao branco. Pretos de CTA não sobem.
  static Color glyphInk(Color color) {
    if (isSolidChrome(color)) return color;
    final l = color.computeLuminance();
    if (l < 0.08) return color;

    const target = 0.52;
    if (l >= target) return color;

    final hue = HSLColor.fromColor(color).hue;
    final skyFamily = hue >= 165 && hue <= 235;
    final maxLift = skyFamily ? 0.55 : 0.34;
    final t = ((target - l) * (skyFamily ? 1.2 : 0.85)).clamp(0.0, maxLift);
    return Color.lerp(color, Colors.white, t)!;
  }

  /// Par de [glyphInk] para papel claro: pastéis de modo viram a versão
  /// escura; tons claros descem até ler no #F3F7FB. Ouro fica chapado.
  static Color glyphInkOnLight(Color color) {
    final v = color.toARGB32();
    if (v == accent.toARGB32() || v == accentDark.toARGB32()) return color;
    if (v == heart.toARGB32()) return color;
    if (v == sprout.toARGB32()) return sproutDeep;
    if (v == coral.toARGB32() || v == coralBright.toARGB32()) return coralDeep;
    if (v == orchid.toARGB32() || v == orchidBright.toARGB32()) {
      return orchidDeep;
    }
    final hsl = HSLColor.fromColor(color);
    if (hsl.lightness <= 0.46) return color;
    return hsl.withLightness(0.42).toColor();
  }

  // HUD — camadas do ícone: void, papel escuro, papel médio.
  static const night = Color(0xFF0E131E);
  static const nightMid = Color(0xFF161D2B);
  static const nightLight = Color(0xFF1F2838);
  static const nightElevated = Color(0xFF253044);
  static const sheet = nightMid;

  /// Papel por aparência (Appearance.cardFill). Família da logo:
  /// caminho claro, azul do meio, vale.
  static const cardMorning = Color(0xFFECEAE4);
  static const cardMorningSoft = Color(0xFFF5F3EE);
  static const cardAfternoon = Color(0xFF1E2A3B);
  static const cardAfternoonSoft = Color(0xFF263447);
  static const cardNight = Color(0xFF171E2B);
  static const cardNightSoft = Color(0xFF1E2636);

  static const surface = Color(0xFFE8ECF2);
  static const card = Colors.white;
  static const text = Color(0xFF0E1620);
  static const textOnDark = Color(0xFFF2F5FA);
  static const textMuted = Color(0xFF5A6878);
  static const textMutedDark = Color(0xFF9AADC0);

  static const medalGold = Color(0xFFE0B868);
  static const medalSilver = Color(0xFFB0B6C4);
  static const medalBronze = Color(0xFFC97B4A);
  static const medalIron = Color(0xFF8B939E);
  static const medalPlatinum = Color(0xFFC4CAD6);
  static const medalDiamond = Color(0xFF7AB4C4);
  static const medalMirra = Color(0xFFB88A5A);

  /// Pioneiro — violeta, fora do ouro das raras e da orquídea dos modos.
  static const medalAurora = Color(0xFF7C4DFF);
  static const medalInk = Color(0xFF4A3400);

  // Acentos de reino (UI, não céu de cena) — um pouco mais saturados
  static const clay = Color(0xFFFFA898);
  static const clayDeep = Color(0xFFB06858);
  static const cedar = Color(0xFF3DCFBE);
  static const cedarDeep = Color(0xFF1A6A5C);
  static const slate = Color(0xFF6E9ED0);
  static const slateDeep = Color(0xFF244868);
  static const sand = Color(0xFFE0B878);
  static const sandDeep = Color(0xFF8A5E30);
  static const ember = Color(0xFFFF7A45);
  static const emberDeep = Color(0xFFB84820);
  static const sky = Color(0xFF6AB0D8);
}

/// Papéis de cor. Telas pedem o **papel**, nunca o tom (`AppColors.clay`).
///
/// Um papel, uma cor:
/// - [action] — botão principal e o que se toca para avançar;
/// - [reward] — passos, medalha, baú, meta cumprida;
/// - [chrome] — nav, TopBar, ícone de aba (neutro, igual em todas);
/// - [selected] — escolha no chrome escuro (contorno claro);
/// - [success] / [presence] — vivo / "estudou hoje" / social (Hoje + Juntos);
/// - [streak] — sequência, o mesmo ouro de [action];
/// - [risk] / [error] — o flash da resposta errada dentro da cena, e a
///   ação destrutiva (sair, apagar). Não pinta borda nem título de aviso;
/// - modos: [observation] · [comprehension] · [interpretation];
/// - áreas: [areaOldTestament] · [areaNewTestament] · [areaChristianLife] ·
///   [areaTheology] — só dentro de Trilhas.
///
/// Na cena: idle escuro · seleção branca · acerto ouro · erro vermelho.
/// Cor de modo = luz do palco (borda, rótulo, lacuna, progresso), nunca
/// na placa de resposta.
/// Glow ([presence]) = home / orbs, não gestos.
class AppRoles {
  AppRoles._();

  static const action = AppColors.accent;
  static const onAction = AppColors.inkOnAccent;
  static const reward = AppColors.accent;
  static const onReward = AppColors.inkOnAccent;

  /// Aço frio — distinto do branco de [selected], para o chrome não
  /// competir com a pílula de seleção (senão a tela vira tudo branco).
  static const chrome = Color(0xFF9EB0C4);
  static const selected = Color(0xFFF2F5FA);

  /// Seleção sobre placa clara (respostas marfim da cena): contorno escuro
  /// (legado). Preferir fill [action] nas placas de resposta.
  static const selectedOnLight = Color(0xCC081018);

  static const success = AppColors.glow;
  static const presence = success;
  static const streak = AppColors.streak;
  static const risk = AppColors.error;
  static const error = AppColors.error;

  /// Coração de curtida em medalha e selo.
  static const heart = AppColors.heart;

  /// Chama e brilho da lâmpada acesa (vidas da cena): âmbar quente dentro
  /// da lanterna, que segue no azul de presença.
  static const lamp = Color(0xFFFFB547);

  /// Desafio (duelo entre duas pessoas): o cedro da aba Juntos, onde o
  /// Desafio mora — longe da brasa da Fornalha, mesmo quando o duelo é nela.
  static const duel = navTogether;

  /// Tom de cada aba da nav inferior — só acende na aba ativa; as inativas
  /// ficam em [AppearanceStyle.iconMuted]. Nenhum tom é azul — azul é o
  /// fundo do app, e uma aba azul parece apagada.
  static const navToday = lamp;
  static const navTrails = Color(0xFFFF7062);
  static const navBible = Color(0xFFB592FF);
  static const navTogether = AppColors.cedar;
  static const navSettings = Color(0xFF9BDB6A);

  static const observation = AppColors.sprout;
  static const comprehension = AppColors.coral;
  static const interpretation = AppColors.orchid;

  static const areaOldTestament = AppColors.sand;
  static const areaNewTestament = AppColors.clay;
  static const areaChristianLife = AppColors.cedar;
  static const areaTheology = AppColors.slate;
}
