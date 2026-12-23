import '../l10n/l10n_global.dart';
import '../services/bible_service.dart';
import '../services/progress_service.dart';
import '../utils/plus_access.dart';
import 'caravan_profile_extras.dart';
import 'caravan_profile_prefs.dart';
import 'trail.dart';

class CaravanTrailModuleStop {
  final String title;
  final int done;
  final int total;

  const CaravanTrailModuleStop({
    required this.title,
    required this.done,
    required this.total,
  });

  bool get isComplete => total > 0 && done >= total;

  bool get hasStarted => done > 0;

  bool get isCurrent => hasStarted && !isComplete;
}

class CaravanTrailSnapshot {
  final String slug;
  final String title;
  final String description;
  final int missionsDone;
  final int missionsTotal;
  final List<String> clearedModes;
  final List<CaravanTrailModuleStop> modules;
  final String? lastCompletedSlug;

  const CaravanTrailSnapshot({
    this.slug = '',
    required this.title,
    this.description = '',
    required this.missionsDone,
    required this.missionsTotal,
    this.clearedModes = const [],
    this.modules = const [],
    this.lastCompletedSlug,
  });

  double get progress =>
      missionsTotal <= 0 ? 0 : (missionsDone / missionsTotal).clamp(0.0, 1.0);

  bool get isComplete => missionsTotal > 0 && missionsDone >= missionsTotal;
}

/// Perfil público de um peregrino — ranking + jornada (nuvem ou local).
/// Leitura de um livro da Bíblia no perfil público (capítulos lidos de
/// [total]). Montado em [CaravanPilgrimProfile.enriched].
class CaravanBibleBook {
  final String abbrev;
  final String name;
  final int read;
  final int total;
  final bool newTestament;
  final bool complete;

  const CaravanBibleBook({
    required this.abbrev,
    required this.name,
    required this.read,
    required this.total,
    required this.newTestament,
    required this.complete,
  });

  double get progress => total == 0 ? 0 : (read / total).clamp(0.0, 1.0);
}

class CaravanPilgrimProfile {
  final String? uid;
  final String name;
  final int steps;
  final int streak;

  /// Maior sequência já feita (0 em docs antigos — cai na atual).
  final int bestStreak;

  /// Sequência que conta para medalha: a melhor já feita.
  int get streakRecord => bestStreak > streak ? bestStreak : streak;
  final String? lastWalkDate;
  final String? lastSeenDate;
  final List<String> completedMissions;
  final Map<String, List<String>> clearedTrailModes;

  /// Modo gravado por trilha (`trailDifficulties` no doc público).
  final Map<String, String> trailModes;
  final List<String> readBibleChapters;

  /// Livros com o selo de concluído (abreviações), lidos ou pela trilha
  /// capítulo a capítulo.
  final List<String> booksFinished;
  final List<String> perfectMissions;
  final int sharedVerseCount;
  final int memoryMasteredCount;
  final int reflectionCount;
  final String? firstOpenDate;
  final List<String> playDates;

  final int daysAsCaravanLeader;
  final int lifetimeQuestionsCorrect;
  final int lifetimeQuestionsAnswered;
  final String? lastMissionSlug;
  final String? lastMissionCompletedDate;
  final CaravanProfilePrefs prefs;

  final List<CaravanTrailSnapshot> trails;
  final List<String> bibleBooksRead;
  final List<String> completeBibleBooks;
  final List<String> completeBookNames;
  final List<String> completeNtBooks;
  final int bibleChaptersRead;

  /// Livros começados ou concluídos, com capítulos lidos de cada um.
  final List<CaravanBibleBook> bibleBookProgress;

  /// Capítulos de cada Testamento (para "12 de 929").
  final int otChaptersTotal;
  final int ntChaptersTotal;

  /// Meu estudo, Na Palavra, tarefas e selos de grupo (ver [CaravanProfileExtras]).
  final CaravanProfileExtras extras;
  final bool hasDepthsCleared;
  final String? lastMissionTitle;
  final String? lastTrailTitle;
  final String? lastMissionInsight;
  final String? lastMissionRef;
  final String? photoUrl;

  /// Selo de Apoiador (apoio avulso), gravado pelo webhook.
  final bool supporter;

  /// Selo de Peregrino (assinatura ativa, `plusActive` do webhook).
  final bool pilgrim;

  /// Selo de Pioneiro: assinatura ativa no plano de lançamento
  /// (`plusPioneer` do servidor; perfil antigo: `plusProductId`).
  /// Substitui o de Peregrino na tela.
  final bool pioneer;

  /// Testou o app antes do lançamento (`desbravador`, só o servidor marca).
  final bool desbravador;

  /// Contas novas que entraram pelo convite desta pessoa (`broughtCount`,
  /// só o servidor soma: functions/referral.js). Medalha Convites.
  final int broughtCount;

  /// Cena escolhida para a capa do perfil (null = a mais recente).
  final String? coverScene;

  const CaravanPilgrimProfile({
    this.uid,
    required this.name,
    required this.steps,
    this.streak = 0,
    this.bestStreak = 0,
    this.lastWalkDate,
    this.lastSeenDate,
    this.completedMissions = const [],
    this.clearedTrailModes = const {},
    this.trailModes = const {},
    this.readBibleChapters = const [],
    this.booksFinished = const [],
    this.perfectMissions = const [],
    this.sharedVerseCount = 0,
    this.memoryMasteredCount = 0,
    this.reflectionCount = 0,
    this.firstOpenDate,
    this.playDates = const [],
    this.daysAsCaravanLeader = 0,
    this.lifetimeQuestionsCorrect = 0,
    this.lifetimeQuestionsAnswered = 0,
    this.lastMissionSlug,
    this.lastMissionCompletedDate,
    this.prefs = const CaravanProfilePrefs(),
    this.trails = const [],
    this.bibleBooksRead = const [],
    this.completeBibleBooks = const [],
    this.completeBookNames = const [],
    this.completeNtBooks = const [],
    this.bibleChaptersRead = 0,
    this.bibleBookProgress = const [],
    this.otChaptersTotal = 0,
    this.ntChaptersTotal = 0,
    this.extras = const CaravanProfileExtras(),
    this.hasDepthsCleared = false,
    this.lastMissionTitle,
    this.lastTrailTitle,
    this.lastMissionInsight,
    this.lastMissionRef,
    this.photoUrl,
    this.supporter = false,
    this.pilgrim = false,
    this.pioneer = false,
    this.desbravador = false,
    this.broughtCount = 0,
    this.coverScene,
  });

  /// Mesmo perfil com outras escolhas de privacidade (prévia do próprio
  /// perfil: o olho muda e a vitrine responde na hora).
  CaravanPilgrimProfile withPrefs(CaravanProfilePrefs next) =>
      CaravanPilgrimProfile(
        uid: uid,
        name: name,
        steps: steps,
        streak: streak,
        bestStreak: bestStreak,
        lastWalkDate: lastWalkDate,
        lastSeenDate: lastSeenDate,
        completedMissions: completedMissions,
        clearedTrailModes: clearedTrailModes,
        trailModes: trailModes,
        readBibleChapters: readBibleChapters,
        booksFinished: booksFinished,
        perfectMissions: perfectMissions,
        sharedVerseCount: sharedVerseCount,
        memoryMasteredCount: memoryMasteredCount,
        reflectionCount: reflectionCount,
        firstOpenDate: firstOpenDate,
        playDates: playDates,
        daysAsCaravanLeader: daysAsCaravanLeader,
        lifetimeQuestionsCorrect: lifetimeQuestionsCorrect,
        lifetimeQuestionsAnswered: lifetimeQuestionsAnswered,
        lastMissionSlug: lastMissionSlug,
        lastMissionCompletedDate: lastMissionCompletedDate,
        prefs: next,
        trails: trails,
        bibleBooksRead: bibleBooksRead,
        completeBibleBooks: completeBibleBooks,
        completeBookNames: completeBookNames,
        completeNtBooks: completeNtBooks,
        bibleChaptersRead: bibleChaptersRead,
        bibleBookProgress: bibleBookProgress,
        otChaptersTotal: otChaptersTotal,
        ntChaptersTotal: ntChaptersTotal,
        extras: extras,
        hasDepthsCleared: hasDepthsCleared,
        lastMissionTitle: lastMissionTitle,
        lastTrailTitle: lastTrailTitle,
        lastMissionInsight: lastMissionInsight,
        lastMissionRef: lastMissionRef,
        photoUrl: photoUrl,
        supporter: supporter,
        pilgrim: pilgrim,
        pioneer: pioneer,
        desbravador: desbravador,
        broughtCount: broughtCount,
        coverScene: coverScene,
      );

  int get missionsCompleted => completedMissions.length;

  /// Trilha em foco no perfil — a da última cena, senão a mais avançada.
  CaravanTrailSnapshot? get featuredTrail {
    if (trails.isEmpty) return null;
    final last = lastTrailTitle?.trim();
    if (last != null && last.isNotEmpty) {
      for (final trail in trails) {
        if (trail.title == last) return trail;
      }
    }
    for (final trail in trails) {
      if (!trail.isComplete) return trail;
    }
    return trails.first;
  }

  int get otherOpenTrailCount {
    final featured = featuredTrail?.slug;
    return trails.where((t) => !t.isComplete && t.slug != featured).length;
  }

  /// Trilhas ainda em curso, a do foco primeiro.
  List<CaravanTrailSnapshot> get restOpenTrails {
    final featured = featuredTrail?.slug;
    return [
      for (final trail in trails)
        if (!trail.isComplete && trail.slug != featured) trail,
    ];
  }

  int? get accuracyPercent {
    if (lifetimeQuestionsAnswered <= 0) return null;
    return ((lifetimeQuestionsCorrect / lifetimeQuestionsAnswered) * 100)
        .round()
        .clamp(0, 100);
  }

  factory CaravanPilgrimProfile.fromProgress({
    required ProgressService progress,
    required String uid,
  }) {
    return CaravanPilgrimProfile(
      uid: uid,
      name: progress.publicUserName,
      steps: progress.steps,
      streak: progress.streakNow,
      bestStreak: progress.bestStreak,
      lastWalkDate: progress.lastWalkedDate,
      lastSeenDate: DateTime.now().toIso8601String().substring(0, 10),
      completedMissions: List<String>.from(progress.completedMissions),
      clearedTrailModes: Map<String, List<String>>.from(
        progress.clearedTrailModes.map(
          (k, v) => MapEntry(k, List<String>.from(v)),
        ),
      ),
      trailModes: Map<String, String>.from(progress.trailDifficulties),
      readBibleChapters: List<String>.from(progress.readBibleChapters),
      booksFinished: progress.booksFinishedOn.keys.toList(),
      perfectMissions: List<String>.from(progress.perfectMissions),
      sharedVerseCount: progress.sharedVerseCount,
      memoryMasteredCount: progress.memoryMastered.length,
      reflectionCount: progress.missionReflections.length,
      firstOpenDate: progress.firstOpenDate,
      playDates: List<String>.from(progress.playDates),
      daysAsCaravanLeader: progress.daysAsCaravanLeader,
      lifetimeQuestionsCorrect: progress.lifetimeQuestionsCorrect,
      lifetimeQuestionsAnswered: progress.lifetimeQuestionsAnswered,
      lastMissionSlug: progress.lastMissionSlug,
      lastMissionCompletedDate: progress.lastMissionCompletedDate,
      prefs: progress.caravanProfilePrefs,
      desbravador: progress.desbravador,
      broughtCount: progress.broughtCount,
      coverScene: progress.settings.coverScene,
      extras: CaravanProfileExtras.fromProgress(progress),
    );
  }

  factory CaravanPilgrimProfile.fromRankingCard({
    String? uid,
    required String name,
    required int steps,
    String? lastWalkDate,
    String? lastSeenDate,
    String? photoUrl,
  }) {
    return CaravanPilgrimProfile(
      uid: uid,
      name: name,
      steps: steps,
      lastWalkDate: lastWalkDate,
      lastSeenDate: lastSeenDate,
      photoUrl: photoUrl,
    );
  }

  factory CaravanPilgrimProfile.fromCloudMap({
    required String uid,
    required Map<String, dynamic> data,
    String? fallbackName,
    String? fallbackPhotoUrl,
  }) {
    final name =
        _asName(data['userName']) ??
        _asName(data['name']) ??
        (fallbackName?.trim().isNotEmpty == true
            ? fallbackName!.trim()
            : L10n.current.pilgrimFallbackName);
    return CaravanPilgrimProfile(
      uid: uid,
      name: name,
      steps: _asInt(data['steps']) ?? _asInt(data['xp']) ?? 0,
      streak: _liveStreakOf(
        _asInt(data['streak']) ?? 0,
        _asDateKey(data['lastWalkDate']) ?? _asDateKey(data['lastPlayedDate']),
      ),
      bestStreak: _asInt(data['bestStreak']) ?? 0,
      lastWalkDate:
          _asDateKey(data['lastWalkDate']) ??
          _asDateKey(data['lastPlayedDate']),
      lastSeenDate: _asDateKey(data['lastSeenDate']),
      completedMissions: _asStringList(data['completedMissions']),
      clearedTrailModes: _asStringListMap(data['clearedTrailModes']),
      trailModes: _asStringMap(data['trailDifficulties']),
      readBibleChapters: _asStringList(data['readBibleChapters']),
      booksFinished: _asStringMap(data['booksFinishedOn']).keys.toList(),
      perfectMissions: _asStringList(data['perfectMissions']),
      sharedVerseCount:
          _asInt(data['sharedVerseCount']) ??
          _asStringList(data['sharedVerses']).length,
      memoryMasteredCount: _asStringList(data['memoryMastered']).length,
      reflectionCount:
          _asInt(data['reflectionCount']) ??
          _asStringMap(data['missionReflections']).length,
      firstOpenDate: _asDateKey(data['firstOpenDate']),
      playDates: _asStringList(data['playDates']),
      daysAsCaravanLeader: _asInt(data['daysAsCaravanLeader']) ?? 0,
      lifetimeQuestionsCorrect: _asInt(data['lifetimeQuestionsCorrect']) ?? 0,
      lifetimeQuestionsAnswered: _asInt(data['lifetimeQuestionsAnswered']) ?? 0,
      lastMissionSlug: _asName(data['lastMissionSlug']),
      lastMissionCompletedDate: _asDateKey(data['lastMissionCompletedDate']),
      prefs: CaravanProfilePrefs.fromMap(data['caravanProfilePrefs']),
      photoUrl: _asName(data['photoUrl']) ?? _asName(fallbackPhotoUrl),
      supporter: data['supporter'] == true,
      pilgrim: data['plusActive'] == true,
      pioneer:
          data['plusActive'] == true &&
          (data['plusPioneer'] == true ||
              PlusAccess.isPioneerProduct(data['plusProductId'] as String?)),
      desbravador: data['desbravador'] == true,
      broughtCount: _asInt(data['broughtCount']) ?? 0,
      coverScene:
          (data['coverScene'] is String &&
              (data['coverScene'] as String).trim().isNotEmpty)
          ? (data['coverScene'] as String).trim()
          : null,
      extras: CaravanProfileExtras.fromCloudMap(data),
    );
  }

  /// Enriquece com nomes de trilhas/livros/cenas a partir do catálogo local.
  Future<CaravanPilgrimProfile> enriched({
    required List<Trail> catalog,
    required List<BibleBook> bibleBooks,
  }) async {
    final trails = <CaravanTrailSnapshot>[];
    final missionBySlug = <String, ({Mission mission, Trail trail})>{};
    // Catálogo × passos concluídos: Set evita O(n·m) com List.contains.
    final completedSet = completedMissions.toSet();

    for (final trail in catalog) {
      if (trail.missionSlugs.isEmpty || trail.comingSoon) continue;

      for (final mod in trail.modules) {
        for (final mission in mod.missions) {
          missionBySlug[mission.slug] = (mission: mission, trail: trail);
        }
      }

      final slugs = trail.missionSlugs;
      final done = slugs.where(completedSet.contains).length;
      if (done == 0 && !(clearedTrailModes[trail.slug]?.isNotEmpty ?? false)) {
        continue;
      }
      String? lastDone;
      for (final slug in slugs) {
        if (completedSet.contains(slug)) lastDone = slug;
      }
      trails.add(
        CaravanTrailSnapshot(
          slug: trail.slug,
          title: trail.localizedTitle,
          description: trail.localizedDescription,
          missionsDone: done,
          missionsTotal: slugs.length,
          clearedModes: List<String>.from(
            clearedTrailModes[trail.slug] ?? const [],
          ),
          modules: _moduleStops(trail, completedMissions),
          lastCompletedSlug: lastDone,
        ),
      );
    }
    trails.sort((a, b) {
      final byProgress = b.progress.compareTo(a.progress);
      if (byProgress != 0) return byProgress;
      return a.title.compareTo(b.title);
    });

    final resolvedSlug =
        lastMissionSlug ?? trails.firstOrNull?.lastCompletedSlug;
    String? missionTitle;
    String? trailTitle;
    String? missionInsight;
    String? missionRef;
    final hit = resolvedSlug == null ? null : missionBySlug[resolvedSlug];
    if (hit != null) {
      missionTitle = hit.mission.localizedTitle;
      trailTitle = hit.trail.localizedTitle;
      missionInsight = hit.mission.localizedCentralInsight;
      missionRef = hit.mission.hookRef;
    }

    final abbrevToName = {
      for (final b in bibleBooks) b.abbrev.toLowerCase(): b.name,
    };
    final byBook = <String, int>{};
    for (final key in readBibleChapters) {
      final parts = key.split(':');
      if (parts.isEmpty) continue;
      byBook[parts.first.toLowerCase()] =
          (byBook[parts.first.toLowerCase()] ?? 0) + 1;
    }

    final sealed = {for (final b in booksFinished) b.toLowerCase()};
    final completeBooks = <String>[];
    final completeNt = <String>[];
    final bookProgress = <CaravanBibleBook>[];
    var otTotal = 0, ntTotal = 0;
    for (var i = 0; i < bibleBooks.length; i++) {
      final book = bibleBooks[i];
      final abbrev = book.abbrev.toLowerCase();
      final total = book.chapters.length;
      final read = byBook[abbrev] ?? 0;
      final nt = i >= BibleService.oldTestamentCount;
      if (nt) {
        ntTotal += total;
      } else {
        otTotal += total;
      }
      final complete = (total > 0 && read >= total) || sealed.contains(abbrev);
      if (complete) {
        completeBooks.add(abbrev);
        if (nt) completeNt.add(abbrev);
      }
      if (read > 0 || complete) {
        bookProgress.add(
          CaravanBibleBook(
            abbrev: book.abbrev,
            name: book.name,
            read: complete ? total : read.clamp(0, total),
            total: total,
            newTestament: nt,
            complete: complete,
          ),
        );
      }
    }

    final books =
        byBook.entries
            .where((e) => e.value > 0)
            .map((e) => abbrevToName[e.key] ?? e.key.toUpperCase())
            .toList()
          ..sort();

    final depthsCleared = clearedTrailModes.values.any(
      (modes) => modes.contains('profundezas'),
    );

    final completeNames = [
      for (final abbrev in completeBooks)
        abbrevToName[abbrev] ?? abbrev.toUpperCase(),
    ]..sort();

    return CaravanPilgrimProfile(
      uid: uid,
      name: name,
      steps: steps,
      streak: streak,
      bestStreak: bestStreak,
      lastWalkDate: lastWalkDate,
      lastSeenDate: lastSeenDate,
      completedMissions: completedMissions,
      clearedTrailModes: clearedTrailModes,
      trailModes: trailModes,
      readBibleChapters: readBibleChapters,
      booksFinished: booksFinished,
      perfectMissions: perfectMissions,
      sharedVerseCount: sharedVerseCount,
      memoryMasteredCount: memoryMasteredCount,
      reflectionCount: reflectionCount,
      firstOpenDate: firstOpenDate,
      playDates: playDates,
      daysAsCaravanLeader: daysAsCaravanLeader,
      lifetimeQuestionsCorrect: lifetimeQuestionsCorrect,
      lifetimeQuestionsAnswered: lifetimeQuestionsAnswered,
      lastMissionSlug: lastMissionSlug,
      lastMissionCompletedDate: lastMissionCompletedDate,
      prefs: prefs,
      trails: trails,
      bibleBooksRead: books,
      completeBibleBooks: completeBooks,
      completeBookNames: completeNames,
      completeNtBooks: completeNt,
      bibleChaptersRead: readBibleChapters.length,
      bibleBookProgress: bookProgress,
      otChaptersTotal: otTotal,
      ntChaptersTotal: ntTotal,
      extras: extras,
      hasDepthsCleared: depthsCleared,
      lastMissionTitle: missionTitle,
      lastTrailTitle: trailTitle,
      lastMissionInsight: missionInsight,
      lastMissionRef: missionRef,
      photoUrl: photoUrl,
      supporter: supporter,
      pilgrim: pilgrim,
      pioneer: pioneer,
      desbravador: desbravador,
      broughtCount: broughtCount,
      coverScene: coverScene,
    );
  }

  static List<CaravanTrailModuleStop> _moduleStops(
    Trail trail,
    List<String> completed,
  ) {
    if (trail.modules.length >= 2) {
      return [
        for (final mod in trail.modules)
          if (mod.missions.isNotEmpty)
            CaravanTrailModuleStop(
              title: mod.localizedTitle,
              done: mod.missions
                  .where((m) => completed.contains(m.slug))
                  .length,
              total: mod.missions.length,
            ),
      ];
    }

    final missions = [for (final mod in trail.modules) ...mod.missions];
    if (missions.length < 2) return const [];
    return [
      for (final mission in missions.take(6))
        CaravanTrailModuleStop(
          title: mission.localizedTitle,
          done: completed.contains(mission.slug) ? 1 : 0,
          total: 1,
        ),
    ];
  }

  static String? _asName(dynamic raw) {
    if (raw is! String) return null;
    final t = raw.trim();
    return t.isEmpty ? null : t;
  }

  static int? _asInt(dynamic raw) {
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw.trim());
    return null;
  }

  /// Sequência de outra pessoa: o número gravado só vale se a última
  /// caminhada foi há no máximo 2 dias (fuso e gelo de quem vê e de quem é
  /// visto). Quem parou não segue com "12 dias" para sempre.
  static int _liveStreakOf(int streak, String? lastWalk) {
    if (streak <= 0 || lastWalk == null) return 0;
    final day = DateTime.tryParse(lastWalk);
    if (day == null) return 0;
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final gap = today.difference(DateTime.utc(day.year, day.month, day.day)).inDays;
    return gap <= 2 ? streak : 0;
  }

  static String? _asDateKey(dynamic raw) {
    if (raw == null) return null;
    if (raw is String) {
      final t = raw.trim();
      if (t.isEmpty) return null;
      return t.length >= 10 ? t.substring(0, 10) : t;
    }
    if (raw is DateTime) {
      return raw.toIso8601String().substring(0, 10);
    }
    try {
      final dated = (raw as dynamic).toDate();
      if (dated is DateTime) {
        return dated.toIso8601String().substring(0, 10);
      }
    } catch (_) {}
    return null;
  }

  static Map<String, String> _asStringMap(dynamic raw) {
    if (raw is! Map) return const {};
    return {
      for (final e in raw.entries)
        if (e.value != null) e.key.toString(): e.value.toString(),
    };
  }

  static List<String> _asStringList(dynamic raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is String && item.trim().isNotEmpty) item.trim(),
    ];
  }

  static Map<String, List<String>> _asStringListMap(dynamic raw) {
    if (raw is! Map) return const {};
    final out = <String, List<String>>{};
    raw.forEach((key, value) {
      if (key is! String) return;
      out[key] = _asStringList(value);
    });
    return out;
  }
}
