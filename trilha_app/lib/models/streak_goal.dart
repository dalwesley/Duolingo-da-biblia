/// Compromisso de sequência que segue sozinho. Cumprida a meta, o próximo
/// marco vira a meta no dia seguinte, sem pergunta nem ajuste: a pessoa só
/// segue caminhando. Quebrou a sequência, volta ao compromisso escolhido
/// (onboarding ou Ajustes).
class StreakGoal {
  StreakGoal._();

  /// Os mesmos números das medalhas e dos momentos de sequência.
  static const marks = [7, 14, 30, 50, 100, 200, 365];

  /// Meta de agora para [streak], partindo do compromisso [base]. No dia em
  /// que a meta fecha ela ainda vale (a festa é dela); no dia seguinte o
  /// próximo marco assume.
  static int current({required int base, required int streak}) {
    if (streak <= base) return base;
    for (final mark in marks) {
      if (mark > base && mark >= streak) return mark;
    }
    // Depois de um ano, um ano a mais por vez.
    return ((streak + 364) ~/ 365) * 365;
  }
}
