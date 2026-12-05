import '../models/trail.dart';
import '../models/trail_catalog.dart';
import 'plus_access.dart';
import 'trail_progress.dart';

/// Quem estava no meio de uma trilha do Panorama e não tem o Peregrino+:
/// a trilha do Panorama e o livro capítulo a capítulo por onde seguir de
/// graça. O progresso do Panorama fica guardado (volta com o Plus).
class PanoramaMove {
  const PanoramaMove({required this.from, required this.to});

  /// Trilha do Panorama começada e não terminada.
  final Trail from;

  /// Trilha capítulo a capítulo do mesmo livro, ou a que a trava (o cap
  /// abre em ordem dentro de cada Testamento).
  final Trail to;

  static const _capSuffix = '-cap';

  /// Trilhas do Panorama que pedem o Plus, começadas e abertas, ainda não
  /// avisadas ([noticed]), cada uma com o seu cap. Vazio com o Plus.
  ///
  /// Cena feita por empréstimo ([borrowed], mesmo banco feito no cap) não
  /// conta como começar o Panorama. [principal]: a trilha grátis que já
  /// ocupa a vaga do grátis — o aviso manda para ela, não para outro cap
  /// (senão o mapa pediria "uma trilha por vez" logo depois).
  static List<PanoramaMove> pending({
    required List<Trail> trails,
    required List<String> completed,
    required Map<String, List<String>> clearedTrailModes,
    required Set<String> noticed,
    Iterable<String> borrowed = const [],
    Trail? principal,
  }) {
    final lent = borrowed.toSet();
    final out = <PanoramaMove>[];
    for (final trail in trails) {
      if (noticed.contains(trail.slug)) continue;
      if (trail.journey.name != TrailJourney.panorama.name) continue;
      if (!PlusAccess.trailIsPlus(trail)) continue;
      if (!trail.missionSlugs.any(
        (s) => completed.contains(s) && !lent.contains(s),
      )) {
        continue;
      }
      if (TrailProgress.isTrailCompleted(
        trail,
        completed,
        clearedTrailModes: clearedTrailModes,
      )) {
        continue;
      }
      final cap =
          principal ??
          capFor(
            trail,
            trails,
            completed,
            clearedTrailModes: clearedTrailModes,
          );
      if (cap != null) out.add(PanoramaMove(from: trail, to: cap));
    }
    return out;
  }

  /// O cap do livro em que a pessoa parou em [panorama]: o da próxima
  /// cena (pelo `hookRef`), senão o da última feita. Se esse cap ainda
  /// está trancado, a trilha que o trava.
  static Trail? capFor(
    Trail panorama,
    List<Trail> trails,
    List<String> completed, {
    Map<String, List<String>> clearedTrailModes = const {},
  }) {
    final next = TrailProgress.getCurrentMission(panorama, completed);
    final missions = [for (final m in panorama.modules) ...m.missions];
    final done = missions.where((m) => completed.contains(m.slug));
    final ref = next?.hookRef ?? (done.isEmpty ? null : done.last.hookRef);
    final book = bookOf(ref);
    if (book == null) return null;
    Trail? cap;
    for (final t in trails) {
      if (!t.slug.endsWith(_capSuffix) || t.comingSoon) continue;
      final books = [
        for (final m in t.modules)
          for (final s in m.missions) bookOf(s.hookRef),
      ];
      if (books.contains(book)) {
        cap = t;
        break;
      }
    }
    // Cap trancado: a trilha que falta antes dele (no máximo um livro por
    // volta, então o laço é curto).
    for (var i = 0; cap != null && i < 80; i++) {
      if (TrailProgress.isTrailUnlocked(
        cap,
        trails,
        completed,
        clearedTrailModes: clearedTrailModes,
      )) {
        return cap;
      }
      cap = TrailProgress.blockingTrail(
        cap,
        trails,
        completed,
        clearedTrailModes: clearedTrailModes,
      );
    }
    return cap;
  }

  /// Livro de uma referência ("1 Coríntios 13:2" → "1 corintios"), sem
  /// acento e em minúsculas (o banco tem "Oseias" e "Oséias").
  static String? bookOf(String? ref) {
    if (ref == null) return null;
    final m = RegExp(r'^(.+?)\s+\d').firstMatch(ref.trim());
    if (m == null) return null;
    return _fold(m.group(1)!);
  }

  static String _fold(String s) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const to = 'aaaaaeeeeiiiiooooouuuuc';
    final b = StringBuffer();
    for (final ch in s.toLowerCase().split('')) {
      final i = from.indexOf(ch);
      b.write(i < 0 ? ch : to[i]);
    }
    return b.toString();
  }
}
