import 'steps_rules.g.dart';

/// Passos de uma cena (modelo "Constância", dez/2026).
///
/// - Acerto de primeira: +10 (e o multiplicador da bônus sobe 1).
/// - Errou e acertou depois: +5 (a lâmpada daquela pergunta apagou).
/// - Lâmpada ainda acesa no fim: +5 cada.
/// - Pergunta bônus: 10 × acertos de primeira (mín. 10); um erro, metade;
///   dois ou mais (ou a única lacuna errada), nada.
/// - Tudo × o modo: Observação ×1, Compreensão ×1,5, Interpretação ×2.
///
/// O servidor confere o teto com a mesma conta (functions/caravan.js
/// `maxSceneStepsV2`). Os números vêm de functions/steps_rules.json
/// ([StepsRules]); mude lá, não aqui.
/// Como terminou a pergunta bônus (completar o versículo).
enum BonusResult {
  /// Todas as lacunas certas: paga tudo.
  right,

  /// Uma lacuna errada (de duas ou mais): paga metade.
  almost,

  /// Duas ou mais erradas, a única errada, ou pulou: não paga.
  wrong;

  /// [misses] lacunas erradas de [blanks].
  static BonusResult of({required int misses, required int blanks}) =>
      misses == 0
      ? right
      : misses == 1 && blanks >= 2
      ? almost
      : wrong;
}

class SceneScore {
  const SceneScore({
    required this.firstTry,
    required this.late,
    required this.lampsLit,
    this.bonus,
    this.mode,
    this.rate = 1,
  });

  static const perFirstTry = StepsRules.scenePerFirstTry;
  static const perLate = StepsRules.scenePerLate;
  static const perLamp = StepsRules.scenePerLamp;

  /// Perguntas de uma cena comum (a Travessia tem 8).
  static const sceneQuestions = StepsRules.sceneQuestions;
  static const travessiaQuestions = StepsRules.sceneTravessiaQuestions;
  static const bonusPerFirstTry = StepsRules.sceneBonusPerFirstTry;

  /// Acertos de primeira (sobem o multiplicador da bônus).
  final int firstTry;

  /// Acertos depois de errar (lâmpada apagada).
  final int late;

  /// Lâmpadas ainda acesas no fim da cena.
  final int lampsLit;

  /// Como foi a pergunta bônus; null = não apareceu.
  final BonusResult? bonus;

  /// Id do modo (`semente`, `caminhada`, `profundezas`) ou null (×1).
  final String? mode;

  /// Fração que a cena paga: 0,35 refeita, 0,5 ou 0,1 depois da meta do
  /// dia. Entra em tudo desde a primeira pergunta, então o que a tela
  /// mostra já é o que entra.
  final double rate;

  /// Multiplicador de passos do modo.
  static double modeMultiplier(String? mode) =>
      StepsRules.modeMultipliers[mode] ?? 1;

  /// Modo × fração paga.
  static double _scale(String? mode, double rate) =>
      modeMultiplier(mode) * rate;

  /// Quanto a bônus vale cheia (antes do modo): 10 × acertos de primeira.
  static int bonusFull(int firstTry) {
    final v = bonusPerFirstTry * firstTry;
    return v < bonusPerFirstTry ? bonusPerFirstTry : v;
  }

  /// Bônus cheia já com o modo (o que a tela mostra: "valendo N").
  static int bonusValue(int firstTry, String? mode, {double rate = 1}) =>
      (bonusFull(firstTry) * _scale(mode, rate)).round();

  /// Teto de uma cena com [questions] perguntas: todas de primeira,
  /// todas as lâmpadas acesas e a bônus certa, já com o modo.
  /// Mesma conta do servidor (`maxSceneStepsV2`).
  static int maxSteps(int questions, String? mode) =>
      (((perFirstTry + perLamp) * questions + bonusFull(questions)) *
              modeMultiplier(mode))
          .round();

  double get _m => _scale(mode, rate);

  int get questionSteps =>
      ((firstTry * perFirstTry + late * perLate) * _m).round();

  int get lampSteps => (lampsLit * perLamp * _m).round();

  /// Bônus com um erro (metade), já com o modo.
  static int bonusHalfValue(int firstTry, String? mode, {double rate = 1}) =>
      (bonusFull(firstTry) ~/ 2 * _scale(mode, rate)).round();

  /// Passos da bônus antes do modo.
  int get _bonusRaw => switch (bonus) {
    BonusResult.right => bonusFull(firstTry),
    BonusResult.almost => bonusFull(firstTry) ~/ 2,
    _ => 0,
  };

  int get bonusSteps => (_bonusRaw * _m).round();

  /// Cena refeita num modo já pago: 35% (mín. 5) de [steps].
  static int replay(int steps) =>
      (steps * StepsRules.replayFactor).round().clamp(
        StepsRules.replayMin < steps ? StepsRules.replayMin : steps,
        steps,
      );

  /// Arredonda uma vez só, no fim (como `maxSceneStepsV2` no servidor):
  /// somar as partes já arredondadas passava 1 passo do teto em ×1,5.
  int get total {
    final raw =
        firstTry * perFirstTry +
        late * perLate +
        lampsLit * perLamp +
        _bonusRaw;
    return (raw * _m).round();
  }

  /// Valor das cenas no dia pela meta (o ritmo, 1 a 5): até a meta valem
  /// tudo, até o dobro metade, depois 10%. [position] = esta cena no dia
  /// (1 = a primeira).
  static double goalFactor(int position, int goal) {
    final g = goal.clamp(1, maxDailyGoal);
    if (position <= g) return StepsRules.dailyGoalUpToGoal;
    if (position <= g * 2) return StepsRules.dailyGoalUpToDoubleGoal;
    return StepsRules.dailyGoalBeyond;
  }

  /// Meta do dia: no máximo 5 cenas.
  static const maxDailyGoal = StepsRules.dailyGoalMax;
}
