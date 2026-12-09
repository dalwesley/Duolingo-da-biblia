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
