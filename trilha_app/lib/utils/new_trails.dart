import 'package:shared_preferences/shared_preferences.dart';

import '../models/trail.dart';

/// Trilha que foi ao ar depois que a pessoa chegou: a Home abre uma folha
/// avisando. Vem só do dado (`announceAt` em `content_trails`), então cada
/// trilha nova aparece sem versão nova do app.
class NewTrails {
  NewTrails._();

  /// Trilha anunciada há mais tempo que isto não é mais novidade.
  static const window = Duration(days: 30);

  static const _seenKey = 'new_trails_seen';

  /// Trilhas novas para avisar, a mais recente primeiro.
  ///
  /// Fica de fora: sem [Trail.announceAt]; em breve; anunciada antes de
  /// [since] (a pessoa chegou depois, para ela não é novidade) ou há mais
  /// de [window]; com data no futuro (agendada); já avisada ([seen]); já
  /// começada (alguma cena em [completed]).
  static List<Trail> pending({
    required List<Trail> trails,
    required DateTime now,
    required DateTime since,
    required Set<String> seen,
    required Iterable<String> completed,
  }) {
    final done = completed.toSet();
    final oldest = now.subtract(window);
    final out =
        [
          for (final trail in trails)
            if (trail.announceAt case final at?)
              if (!trail.comingSoon &&
                  !seen.contains(trail.slug) &&
                  !at.isAfter(now) &&
                  at.isAfter(oldest) &&
                  at.isAfter(since) &&
                  trail.missionSlugs.isNotEmpty &&
                  !trail.missionSlugs.any(done.contains))
                trail,
        ]..sort((a, b) {
          // Mesma data (anunciadas juntas): a ordem do catálogo desempata.
          final byDate = b.announceAt!.compareTo(a.announceAt!);
          return byDate != 0 ? byDate : a.order.compareTo(b.order);
        });
    return out;
  }

  /// Desde quando a pessoa está no app: a primeira abertura (ms), senão o
  /// dia da primeira abertura, senão agora (conta nova não vê aviso).
  static DateTime since({
    int? firstOpenAtMs,
    String? firstOpenDate,
    required DateTime now,
  }) {
    if (firstOpenAtMs != null && firstOpenAtMs > 0) {
      return DateTime.fromMillisecondsSinceEpoch(firstOpenAtMs);
    }
    final day = firstOpenDate == null ? null : DateTime.tryParse(firstOpenDate);
    return day ?? now;
  }

  static Future<Set<String>> loadSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_seenKey) ?? const <String>[]).toSet();
  }

  static Future<void> markSeen(Iterable<String> slugs) async {
    final prefs = await SharedPreferences.getInstance();
    final seen = (prefs.getStringList(_seenKey) ?? const <String>[]).toSet()
      ..addAll(slugs);
    await prefs.setStringList(_seenKey, seen.toList());
  }

  /// Laboratório: esquece as avisadas neste aparelho.
  static Future<void> resetSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_seenKey);
  }
}
