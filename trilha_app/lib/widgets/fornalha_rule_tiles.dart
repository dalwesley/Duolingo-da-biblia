import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../services/fornalha_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'cinematic_icon.dart';
import 'juntos_stage.dart';

/// Regras da Fornalha em fichas ([StageSteps]), nas três cores da Companhia
/// (azul, coral, ouro), sem repetir na fileira. Usadas na folha de todo dia
/// e na apresentação (Ato 1), para as duas falarem igual.
typedef FornalhaTile = (CinematicGlyph, String, Color);

class FornalhaRules {
  const FornalhaRules(this.tiles, this.details);

  final List<FornalhaTile> tiles;
  final List<String> details;

  bool get isEmpty => tiles.isEmpty;

  /// Para o leitor de tela: "Título: detalhe" por ficha.
  List<String> get spoken => [
    for (var i = 0; i < tiles.length; i++) '${tiles[i].$2}: ${details[i]}',
  ];

  /// O dia. Comum: perguntas, meta, passos. Domingo: perguntas e meta,
  /// passos, pergunta de fogo (azul, como o fogo de domingo).
  static FornalhaRules day(
    AppLocalizations l10n, {
    required bool hot,
    required int count,
  }) {
    final goal = hot ? FornalhaWeek.sundayMin : 2;
    if (hot) {
      return FornalhaRules(
        [
          (
            CinematicGlyph.target,
            l10n.fornalhaTileQuestions(count),
            AppRoles.navTrails,
          ),
          (CinematicGlyph.spark, l10n.fornalhaTileSteps, AppRoles.reward),
          (CinematicGlyph.flame, l10n.fornalhaTileFire, AppRoles.presence),
        ],
        [
          l10n.fornalhaTileGoalLine(goal),
          l10n.fornalhaTileStepsDetail(FornalhaWeek.sundayStepsPerCorrect),
          l10n.fornalhaTileFireDetail(FornalhaWeek.fireStepsPerX),
        ],
      );
    }
    return FornalhaRules(
      [
        (
          CinematicGlyph.target,
          l10n.fornalhaTileQuestions(count),
          AppRoles.presence,
        ),
        (CinematicGlyph.flame, l10n.fornalhaTileGoal(goal), AppRoles.navTrails),
        (CinematicGlyph.spark, l10n.fornalhaTileSteps, AppRoles.reward),
      ],
      [
        l10n.fornalhaTileQuestionsDetail,
        l10n.fornalhaTileGoalDetail,
        l10n.fornalhaTileStepsDetail(FornalhaWeek.stepsPerCorrect),
      ],
    );
  }

  /// A semana: cada dia aceso sobe o multiplicador e o domingo paga por
  /// ele. No domingo a ficha de fogo do dia já diz isso: fileira vazia.
  static FornalhaRules week(AppLocalizations l10n, {required bool hot}) {
    if (hot) return const FornalhaRules([], []);
    return FornalhaRules(
      [
        (CinematicGlyph.flame, l10n.fornalhaWeekTileLit, AppRoles.navTrails),
        (
          CinematicGlyph.calendar,
          l10n.fornalhaWeekTileSunday,
          AppRoles.presence,
        ),
        (CinematicGlyph.crown, l10n.fornalhaWeekTileFull, AppRoles.reward),
      ],
      [
        l10n.fornalhaWeekTileLitDetail,
        l10n.fornalhaWeekTileSundayDetail(FornalhaWeek.fireStepsPerX),
        l10n.fornalhaWeekTileFullDetail(
          FornalhaWeek.fireStepsPerX * FornalhaWeek.maxHeat,
        ),
      ],
    );
  }
}

/// Uma fileira de [FornalhaRules]. Sempre noite: a fornalha é escura mesmo
/// com o app no claro.
class FornalhaRuleTiles extends StatelessWidget {
  const FornalhaRuleTiles(this.rules, {super.key});

  final FornalhaRules rules;

  @override
  Widget build(BuildContext context) {
    return Appearance(
      style: AppearanceStyle.resolve(AppearanceMode.night),
      mode: AppearanceMode.night,
      child: StageSteps(steps: rules.tiles, details: rules.details),
    );
  }
}

/// Um card da apresentação: glifo, título curto e a regra numa frase.
/// Em [detail], `*trecho*` sai em negrito na cor do card.
typedef FornalhaIntroCard = ({
  CinematicGlyph glyph,
  String title,
  String detail,
  Color color,
});

/// As regras da apresentação (Ato 1) em três cards: perguntas, meta e
/// recompensas. A meta já conta o multiplicador e as recompensas o domingo,
/// então a fileira da semana não aparece aqui.
List<FornalhaIntroCard> fornalhaIntroCards(
  AppLocalizations l10n, {
  required bool hot,
  required int count,
}) {
  final goal = hot ? FornalhaWeek.sundayMin : 2;
  return [
    (
      glyph: CinematicGlyph.target,
      title: l10n.fornalhaCardQuestions(count),
      detail: l10n.fornalhaCardQuestionsDetail,
      color: AppRoles.presence,
    ),
    (
      glyph: CinematicGlyph.flame,
      title: l10n.fornalhaCardGoal(goal),
      detail: l10n.fornalhaCardGoalDetail,
      color: AppRoles.navTrails,
    ),
    (
      glyph: CinematicGlyph.spark,
      title: l10n.fornalhaCardRewards,
      detail: hot
          ? l10n.fornalhaCardRewardsDetailHot(
              FornalhaWeek.sundayStepsPerCorrect,
              FornalhaWeek.fireStepsPerX,
            )
          : l10n.fornalhaCardRewardsDetail(
              FornalhaWeek.stepsPerCorrect,
              FornalhaWeek.fireStepsPerX,
            ),
      color: AppRoles.reward,
    ),
  ];
}

/// Fileira dos [FornalhaIntroCard]: cards escuros com contorno na cor,
/// glifo num selo quadrado aceso e os números da regra na cor do card.
class FornalhaIntroCards extends StatelessWidget {
  const FornalhaIntroCards(this.cards, {super.key});

  final List<FornalhaIntroCard> cards;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpace.sm),
            Expanded(child: _IntroCard(cards[i])),
          ],
        ],
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard(this.card);

  final FornalhaIntroCard card;

  static const _base = Color(0xFF15100D);

  /// `*trecho*`: o que a regra destaca ("1 tentativa", "+10 passos").
  static final _mark = RegExp(r'\*([^*]+)\*');

  @override
  Widget build(BuildContext context) {
    final ink = AppearanceStyle.resolve(AppearanceMode.night);
    final color = card.color;
    final detail = card.detail;
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in _mark.allMatches(detail)) {
      if (m.start > last) {
        spans.add(TextSpan(text: detail.substring(last, m.start)));
      }
      spans.add(
        TextSpan(
          text: m.group(1),
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
      );
      last = m.end;
    }
    if (last < detail.length) spans.add(TextSpan(text: detail.substring(last)));

    return Semantics(
      container: true,
      label: '${card.title}: ${detail.replaceAll('*', '')}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.md),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(_base, color, 0.10)!, _base],
          ),
          border: Border.all(color: color.withValues(alpha: 0.38)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.32),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.sm),
                color: color.withValues(alpha: 0.16),
                border: Border.all(color: color.withValues(alpha: 0.45)),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.30),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: CinematicIcon(
                glyph: card.glyph,
                size: 16,
                accent: Color.lerp(color, Colors.white, 0.15)!,
                framed: false,
              ),
            ),
            const SizedBox(height: 10),
            // Título nunca cortado: card estreito, a palavra encolhe.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                card.title,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: AppTypography.body(
                  size: 15,
                  height: 1.2,
                  weight: FontWeight.w800,
                  color: ink.text,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                style: AppTypography.body(
                  size: 12,
                  height: 1.3,
                  weight: FontWeight.w600,
                  color: ink.textSecondary,
                ),
                children: spans,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
