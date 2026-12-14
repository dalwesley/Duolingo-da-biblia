import 'dart:math' as math;

/// Ritmo de leitura a partir dos dias em que houve leitura (yyyy-mm-dd).
///
/// A meta é por semana ([weeklyGoal] dias de 7), não uma sequência que
/// quebra num dia perdido: quem lê 4 dias por semana já muda de hábito, e
/// "atrasado" não aparece em lugar nenhum.
class ReadingRhythm {
  /// Dias com leitura (Bíblia aberta ou porção do plano marcada).
  final Set<String> days;

  const ReadingRhythm(this.days);

  /// Meta da semana, em dias.
  static const weeklyGoal = 4;

  static String ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Segunda-feira da semana de [now].
  static DateTime weekStart(DateTime now) =>
      _day(now).subtract(Duration(days: now.weekday - 1));

  bool readOn(DateTime d) => days.contains(ymd(d));

  /// Segunda a domingo da semana de [now]: leu ou não.
  List<bool> week(DateTime now) {
    final start = weekStart(now);
    return [for (var i = 0; i < 7; i++) readOn(start.add(Duration(days: i)))];
  }

  int daysThisWeek(DateTime now) => week(now).where((r) => r).length;

  /// Dias com leitura no mês de [now].
  int daysThisMonth(DateTime now) {
    final prefix = '${ymd(now).substring(0, 7)}-';
    return days.where((d) => d.startsWith(prefix)).length;
  }

  /// Semanas seguidas, até a de [now], que bateram a meta. A semana em
  /// curso só conta se já bateu; se não, ainda não quebrou nada.
  int goalWeeksInARow(DateTime now) {
    var start = weekStart(now);
    var n = 0;
    bool hit(DateTime s) {
      var c = 0;
      for (var i = 0; i < 7; i++) {
        if (readOn(s.add(Duration(days: i)))) c++;
      }
      return c >= weeklyGoal;
    }

    if (hit(start)) n++;
    while (true) {
      start = start.subtract(const Duration(days: 7));
      if (!hit(start)) break;
      n++;
      if (n > 520) break;
    }
    return n;
  }

  /// Maior número de dias seguidos com leitura (recorde, só para celebrar).
  int bestRun() {
    if (days.isEmpty) return 0;
    final sorted = [
      for (final d in days)
        if (DateTime.tryParse(d) != null) _day(DateTime.parse(d)),
    ]..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < sorted.length; i++) {
      final gap = sorted[i].difference(sorted[i - 1]).inHours;
      // Horário de verão: 23–25 h ainda é o dia seguinte.
      if (gap >= 20 && gap <= 28) {
        run++;
        best = math.max(best, run);
      } else if (gap > 28) {
        run = 1;
      }
    }
    return best;
  }

  /// Dias por semana, na média das últimas [weeks] semanas — mas só desde
  /// [since] (começo do plano), para um plano novo não parecer lento.
  double perWeek(DateTime now, {int weeks = 4, DateTime? since}) {
    final end = _day(now);
    var from = end.subtract(Duration(days: weeks * 7 - 1));
    if (since != null && _day(since).isAfter(from)) from = _day(since);
    final span = end.difference(from).inDays + 1;
    if (span <= 0) return 0;
    var n = 0;
    for (var i = 0; i < span; i++) {
      if (readOn(from.add(Duration(days: i)))) n++;
    }
    // Menos de uma semana de plano: estima pelo que já deu, sem passar de 7.
    return (n * 7 / math.max(span, 7)).clamp(0, 7).toDouble();
  }

  /// Quando termina, lendo [perWeek] dias por semana e faltando
  /// [remainingDays] dias de leitura. null sem ritmo ainda.
  static DateTime? finishDate(
    DateTime now, {
    required int remainingDays,
    required double perWeek,
  }) {
    if (remainingDays <= 0) return _day(now);
    if (perWeek <= 0.25) return null;
    final calendarDays = (remainingDays * 7 / perWeek).ceil();
    return _day(now).add(Duration(days: calendarDays));
  }

  /// Últimas [weeks] semanas, coluna por semana (segunda a domingo), a
  /// mais nova à direita. Dias depois de [now] vêm null.
  List<List<bool?>> heatmap(DateTime now, {int weeks = 17}) {
    final current = weekStart(now);
    final today = _day(now);
    return [
      for (var w = weeks - 1; w >= 0; w--)
        [
          for (var d = 0; d < 7; d++)
            () {
              final day = current.subtract(Duration(days: w * 7 - d));
              return day.isAfter(today) ? null : readOn(day);
            }(),
        ],
    ];
  }
}
