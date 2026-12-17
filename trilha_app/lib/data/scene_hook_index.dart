import 'package:flutter/foundation.dart';

import '../models/trail.dart';
import '../services/bible_service.dart';
import '../services/progress_service.dart';
import '../utils/trail_progress.dart';
import 'trail_repository.dart';

/// Onde o `hookRef` de uma cena cai na Bíblia.
///
/// [verseStart] nulo: o gancho vale para o capítulo (citação que muda de
/// capítulo, só o capítulo, ou mais de um trecho). Não entra na folha do
/// versículo.
class SceneHookPlace {
  final int bookIndex;
  final int chapter;
  final int? verseStart;
  final int? verseEnd;

  const SceneHookPlace({
    required this.bookIndex,
    required this.chapter,
    this.verseStart,
    this.verseEnd,
  });

  bool get marksVerse => verseStart != null;
}

/// Cena ainda não feita, oferecida a partir do trecho que a pessoa lê.
class SceneHook {
  final String slug;
  final String title;
  final String insight;
  final String refText;
  final String trailSlug;
  final int bookIndex;
  final int chapter;
  final int? verseStart;
  final int? verseEnd;
  final bool boss;
  final bool chapterTrail;

  /// Posição da cena dentro da trilha (0 = a primeira).
  final int trailOrder;

  /// Ordem em que a cena entrou no índice, seguindo o catálogo.
  final int catalogOrder;

  const SceneHook({
    required this.slug,
    required this.title,
    required this.insight,
    required this.refText,
    required this.trailSlug,
    required this.bookIndex,
    required this.chapter,
    required this.verseStart,
    required this.verseEnd,
    required this.boss,
    required this.chapterTrail,
    required this.trailOrder,
    required this.catalogOrder,
  });

  bool covers(int verse) {
    final start = verseStart;
    if (start == null) return false;
    final end = verseEnd ?? start;
    return verse >= start && verse <= end;
  }

  /// Largura do trecho. Capítulo inteiro fica por último na escolha do versículo.
  int get span {
    final start = verseStart;
    if (start == null) return 1 << 20;
    return (verseEnd ?? start) - start;
  }

  /// Frase curta do card. A frase "Hoje" quando ela não repete o título.
  String get tease {
    final line = insight.trim();
    if (line.isNotEmpty && line != title.trim()) return line;
    return refText;
  }
}

/// A cena do card e quantas outras ainda abertas há no mesmo capítulo.
class SceneHookPick {
  final SceneHook hook;
  final int more;

  const SceneHookPick(this.hook, this.more);
}

/// Capítulo → cenas cujo `hookRef` passa por ele. Montado uma vez por sessão.
class SceneHookIndex {
  final Map<(int, int), List<SceneHook>> _byChapter;
  final List<Trail> trails;

  const SceneHookIndex._(this._byChapter, this.trails);

  static const empty = SceneHookIndex._({}, []);

  static Future<SceneHookIndex>? _cache;

  static Future<SceneHookIndex> load() => _cache ??= () async {
    try {
      final index = await fromTrails(await TrailRepository().getTrails());
      if (index._byChapter.isEmpty) _cache = null;
      return index;
    } catch (_) {
      _cache = null;
      return empty;
    }
  }();

  @visibleForTesting
  static void debugSetCache(SceneHookIndex? index) =>
      _cache = index == null ? null : Future.value(index);

  static Future<SceneHookIndex> fromTrails(List<Trail> trails) async {
    final byChapter = <(int, int), List<SceneHook>>{};
    final seen = <String>{};
    var catalogOrder = 0;
    for (final trail in trails) {
      if (trail.comingSoon) continue;
      final chapterTrail = trail.slug.endsWith('-cap');
      var trailOrder = 0;
      for (final mod in trail.modules) {
        for (final mission in mod.missions) {
          final order = trailOrder++;
          final refText = (mission.hookRef ?? '').trim();
          final place = await placeSceneHook(refText);
          if (place == null || !seen.add(mission.slug)) continue;
          final hook = SceneHook(
            slug: mission.slug,
            title: mission.localizedTitle,
            insight: (mission.localizedCentralInsight ?? '').trim(),
            refText: refText,
            trailSlug: trail.slug,
            bookIndex: place.bookIndex,
            chapter: place.chapter,
            verseStart: place.verseStart,
            verseEnd: place.verseEnd,
            boss: mission.isBoss,
            chapterTrail: chapterTrail,
            trailOrder: order,
            catalogOrder: catalogOrder++,
          );
          (byChapter[(place.bookIndex, place.chapter)] ??= []).add(hook);
        }
      }
    }
    for (final hooks in byChapter.values) {
      hooks.sort((a, b) => a.catalogOrder.compareTo(b.catalogOrder));
    }
    return SceneHookIndex._(byChapter, trails);
  }

  List<SceneHook> of(int bookIndex, int chapter) =>
      _byChapter[(bookIndex, chapter)] ?? const [];

  /// Trilha em que a pessoa está andando. A cena dela ganha o gancho quando
  /// o trecho bate. O paywall continua na abertura da cena.
  String? activeTrailSlug(ProgressService progress) =>
      TrailProgress.findActiveTrail(
        trails,
        progress.completedMissions,
        clearedTrailModes: progress.clearedTrailModes,
        trailModes: progress.activeTrailModes,
        pinnedModes: progress.pinnedTrailDifficulties,
        borrowed: progress.borrowedMissions,
      )?.slug;

  SceneHook? pickVerse(
    int bookIndex,
    int chapter,
    int verse, {
    required bool Function(String slug) done,
    String? trailSlug,
  }) => chooseVerse(
    of(bookIndex, chapter),
    verse,
    done: done,
    trailSlug: trailSlug,
  );

  SceneHookPick? pickChapter(
    int bookIndex,
    int chapter, {
    required bool Function(String slug) done,
    String? trailSlug,
  }) => chooseChapter(of(bookIndex, chapter), done: done, trailSlug: trailSlug);

  /// Uma cena para o versículo tocado.
  ///
  /// Cena já feita fica de fora (ela já tem postal). Entre as abertas: a
  /// trilha em que a pessoa está, o trecho mais curto, a cena comum antes
  /// da Travessia, a trilha temática antes da trilha capítulo a capítulo.
  static SceneHook? chooseVerse(
    List<SceneHook> hooks,
    int verse, {
    required bool Function(String slug) done,
    String? trailSlug,
  }) {
    final open = [
      for (final hook in hooks)
        if (hook.covers(verse) && !done(hook.slug)) hook,
    ];
    if (open.isEmpty) return null;
    open.sort((a, b) {
      final onTrail = _prefer(
        a.trailSlug == trailSlug,
        b.trailSlug == trailSlug,
      );
      if (onTrail != 0) return onTrail;
      final span = a.span.compareTo(b.span);
      if (span != 0) return span;
      final boss = _prefer(!a.boss, !b.boss);
      if (boss != 0) return boss;
      final thematic = _prefer(!a.chapterTrail, !b.chapterTrail);
      if (thematic != 0) return thematic;
      return a.catalogOrder.compareTo(b.catalogOrder);
    });
    return open.first;
  }

  /// Uma cena para o fim do capítulo, e quantas outras ainda abertas há ali.
  ///
  /// Na trilha da pessoa, a próxima ainda não feita. Sem cena dessa trilha
  /// no capítulo, a primeira temática que não é Travessia.
  static SceneHookPick? chooseChapter(
    List<SceneHook> hooks, {
    required bool Function(String slug) done,
    String? trailSlug,
  }) {
    final open = [
      for (final hook in hooks)
        if (!done(hook.slug)) hook,
    ];
    if (open.isEmpty) return null;
    final onTrail = trailSlug == null
        ? const <SceneHook>[]
        : [
            for (final hook in open)
              if (hook.trailSlug == trailSlug) hook,
          ];
    final SceneHook primary;
    if (onTrail.isNotEmpty) {
      primary = _firstByTrail(onTrail);
    } else {
      final thematic = [
        for (final hook in open)
          if (!hook.chapterTrail && !hook.boss) hook,
      ];
      final lessons = [
        for (final hook in open)
          if (!hook.boss) hook,
      ];
      final pool = thematic.isNotEmpty
          ? thematic
          : (lessons.isNotEmpty ? lessons : open);
      primary = _firstByCatalog(pool);
    }
    return SceneHookPick(primary, open.length - 1);
  }

  static SceneHook _firstByTrail(List<SceneHook> hooks) {
    var best = hooks.first;
    for (final hook in hooks.skip(1)) {
      if (hook.trailOrder < best.trailOrder) best = hook;
    }
    return best;
  }

  static SceneHook _firstByCatalog(List<SceneHook> hooks) {
    var best = hooks.first;
    for (final hook in hooks.skip(1)) {
      if (hook.catalogOrder < best.catalogOrder) best = hook;
    }
    return best;
  }

  /// -1 se o primeiro ganha, 1 se o segundo ganha, 0 se empatam.
  static int _prefer(bool aWins, bool bWins) {
    if (aWins == bWins) return 0;
    return aWins ? -1 : 1;
  }
}

final _crossChapter = RegExp(r':(\d+)\s*[-–—]\s*(\d+):(\d+)');
final _sameChapter = RegExp(r':(\d+)(?:\s*[-–—]\s*(\d+))?');
final _head = RegExp(r'^(.+?)\s+(\d+)');

/// Resolve o `hookRef` no primeiro capítulo que a citação alcança.
///
/// Intervalo no mesmo capítulo marca versículo. "Gênesis 1:1–2:3",
/// "Gênesis 2–3" e "Gênesis 6:5–9; 9:12–13" ficam só no card do capítulo.
Future<SceneHookPlace?> placeSceneHook(String? raw) async {
  final text = (raw ?? '').trim();
  if (text.isEmpty || !BibleService.looksLikeReference(text)) return null;
  final semi = text.indexOf(';');
  final first = (semi < 0 ? text : text.substring(0, semi)).trim();
  final multi = semi >= 0;
  final head = _head.firstMatch(first);
  if (head == null) return null;
  final resolved = await BibleService.instance.resolve(
    '${head.group(1)} ${head.group(2)}',
    translationId: BibleService.palcoTranslationId,
  );
  if (resolved == null) return null;
  if (multi || !first.contains(':') || _crossChapter.hasMatch(first)) {
    return SceneHookPlace(
      bookIndex: resolved.bookIndex,
      chapter: resolved.chapter,
    );
  }
  final same = _sameChapter.firstMatch(first);
  if (same == null) {
    return SceneHookPlace(
      bookIndex: resolved.bookIndex,
      chapter: resolved.chapter,
    );
  }
  final start = int.parse(same.group(1)!);
  final end = same.group(2) == null ? start : int.parse(same.group(2)!);
  if (end < start) {
    return SceneHookPlace(
      bookIndex: resolved.bookIndex,
      chapter: resolved.chapter,
    );
  }
  return SceneHookPlace(
    bookIndex: resolved.bookIndex,
    chapter: resolved.chapter,
    verseStart: start,
    verseEnd: end,
  );
}
