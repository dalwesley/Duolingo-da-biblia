import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_language.dart';
import '../l10n/l10n_global.dart';
import '../models/scene_score.dart';
import '../models/pilgrim_chest.dart';
import '../models/pilgrim_medals.dart';
import '../models/bible_note.dart';
import '../models/bible_reading_plan.dart';
import '../models/caravan_profile_prefs.dart';
import '../models/difficulty.dart';
import '../models/walk_companion.dart';
import '../models/corner_challenge.dart';
import '../utils/appearance.dart';
import '../utils/catalog_access.dart';
import '../utils/content_filter.dart';
import '../utils/plus_access.dart';
import '../utils/reading_growth.dart';
import '../utils/season_walk_debug.dart';
import '../utils/liturgical_calendar.dart';
import '../data/memory_ladder.dart';
import '../data/season_walk_catalog.dart';
import '../utils/tomorrow_hook.dart';
import '../utils/trail_progress.dart';
import '../models/portrait_style.dart';
import '../models/user_intent.dart';
import '../utils/quiet_error.dart';
import 'bible_reading_plan_service.dart';
import 'bible_service.dart';
import 'remote_config_service.dart';
import '../models/steps_rules.g.dart';
import '../models/trail_milestone.dart';
import '../models/streak_goal.dart';

class AppSettings {
  final bool sound;
  final bool notifications;

  /// Compromisso de sequência (3 / 7 / 14 / 30).
  final int streakGoal;

  /// Hora local do lembrete principal (6–22).
  final int reminderHour;
  final AppearanceMode appearanceMode;
  final String bibleTranslationId;

  /// Escala tipográfica global do app (0.85–1.35).
  final double fontScale;

  /// Noite só na página de leitura. `null` segue o visual do app.
  final bool? bibleReadingNight;

  /// Como o retrato aparece na caravana e no perfil.
  final PortraitStyle portraitStyle;

  /// Idioma da interface. [AppLanguage.device] segue o aparelho.
  final AppLanguage language;

  /// "O que te traz aqui?" do onboarding. `null` = ainda não respondeu.
  final UserIntent? intent;

  /// Cena cuja pintura é a capa do perfil. `null` = a mais recente.
  final String? coverScene;

  const AppSettings({
    this.sound = true,
    this.notifications = true,
    this.streakGoal = 7,
    this.reminderHour = 10,
    this.appearanceMode = AppearanceMode.automatic,
    this.bibleTranslationId = BibleService.defaultTranslationId,
    this.fontScale = 1.0,
    this.bibleReadingNight,
    this.portraitStyle = PortraitStyle.photo,
    this.language = AppLanguage.device,
    this.intent,
    this.coverScene,
  });

  /// Compat: true quando o visual preferido é noturno.
  bool get darkMode => appearanceMode == AppearanceMode.night;

  AppSettings copyWith({
    bool? sound,
    bool? notifications,
    int? streakGoal,
    int? reminderHour,
    AppearanceMode? appearanceMode,
    String? bibleTranslationId,
    double? fontScale,
    bool? bibleReadingNight,
    PortraitStyle? portraitStyle,
    AppLanguage? language,
    UserIntent? intent,
    bool clearIntent = false,
    String? coverScene,
    bool clearCoverScene = false,
  }) {
    return AppSettings(
      sound: sound ?? this.sound,
      notifications: notifications ?? this.notifications,
      streakGoal: streakGoal ?? this.streakGoal,
      reminderHour: reminderHour ?? this.reminderHour,
      appearanceMode: appearanceMode ?? this.appearanceMode,
      bibleTranslationId: bibleTranslationId ?? this.bibleTranslationId,
      fontScale: fontScale ?? this.fontScale,
      bibleReadingNight: bibleReadingNight ?? this.bibleReadingNight,
      portraitStyle: portraitStyle ?? this.portraitStyle,
      language: language ?? this.language,
      intent: clearIntent ? null : (intent ?? this.intent),
      coverScene: clearCoverScene ? null : (coverScene ?? this.coverScene),
    );
  }
}

/// O que o cordão da Companhia rendeu agora (cada um ganha o mesmo).
class CordPayout {
  /// Dia do cordão que foi pago.
  final int days;

  /// Passos do dia juntos.
  final int day;

  /// Passos de uma vez só: bônus do mês e marcos (7 · 30 · 100 · 365).
  final int milestone;

  const CordPayout({
    required this.days,
    required this.day,
    required this.milestone,
  });

  int get total => day + milestone;
}

class ProgressService extends ChangeNotifier {
  static const _keySteps = 'xp';
  static const _keyStreak = 'streak';
  static const _keyLastPlayed = 'lastPlayedDate';
  static const _keyCompleted = 'completedMissions';
  static const _keyMissionsToday = 'missionsToday';
  static const _keyHasSeenSplash = 'hasSeenSplash';
  static const _keyHasSeenOnboarding = 'hasSeenOnboarding';
  static const _keyUserName = 'userName';
  static const _keySound = 'sound';
  static const _keyNotifications = 'notifications';
  static const _keyStreakGoal = 'streakGoal';
  static const _keyReminderHour = 'reminderHour';
  static const _keyNextSceneTitle = 'nextSceneTitle';
  static const _keyNextSceneTease = 'nextSceneTease';
  static const _keyLastInsight = 'lastMissionInsightLocal';
  static const _keyLastEchoQuestion = 'lastEchoQuestionLocal';
  static const _keyDarkMode = 'darkMode';
  static const _keyAppearanceMode = 'appearanceMode';
  static const _keyBibleTranslation = 'bibleTranslationId';
  static const _keyFontScale = 'fontScale';
  static const _keyLanguage = 'appLanguage';
  static const _keyBibleReadingNight = 'bibleReadingNight';
  static const _keyPortraitStyle = 'portraitStyle';
  static const _keyIntent = 'intent';
  static const _keyCoverScene = 'coverScene';

  /// Legado — migrado para [_keyFontScale].
  static const _keyBibleFontScale = 'bibleFontScale';
  static const _keyTrailDifficulty = 'trailDifficultyMap';
  static const _keyClearedTrailModes = 'clearedTrailModes';
  static const _keyUsedQuestions = 'usedQuestionIds';
  static const _keyMistakeIds = 'mistakeQuestionIds';
  static const _keyPlayDates = 'playDates';
  static const _keyStreakFreeze = 'streakFreezeAvailable';
  static const _keyFreezeWeek = 'streakFreezeWeek';
  // Tarefas (removidas 12/2026): as chaves ficam só para limpar o aparelho.
  static const _keyQuestDay = 'questDay';
  static const _keyQuestProgress = 'questProgress';
  static const _keyQuestClaimed = 'questClaimed';
  static const _keyWeeklyWeek = 'weeklyQuestWeek';
  static const _keyWeeklyProgress = 'weeklyQuestProgress';
  static const _keyWeeklyClaimed = 'weeklyQuestClaimed';
  static const _keyClaimedChests = 'claimedChests';
  static const _keyReflections = 'missionReflections';
  // Storage keys keep legacy names so existing installs migrate cleanly.
  static const _keyWeeklySteps = 'weeklyXp';
  static const _keyLastWeekSteps = 'lastWeekXp';
  static const _keyLastWeekKey = 'lastWeekKey';
  static const _keyMonthlySteps = 'monthlySteps';
  static const _keyMonthlyMonth = 'monthlyMonth';
  static const _keyReadBibleChapters = 'readBibleChapters';
  static const _keyBibleBookmarks = 'bibleBookmarks';
  static const _keySharedVerses = 'sharedVerses';
  static const _keyLifeChallengesDone = 'lifeChallengesDone';
  static const _keyBibleBrowseOrder = 'bibleBrowseOrder';
  static const _keyLastBibleSpot = 'lastBibleSpot';
  static const _keyBibleSepia = 'bibleSepia';
  static const _keyBibleStrongMarks = 'bibleStrongMarks';
  static const _keyMemoryScores = 'memoryScores';
  static const _keyMemoryMastered = 'memoryMastered';

  /// Espelho local do progresso (escopo por uid; limpo no logout).
  static const _keyProgressCache = 'progressSessionCache';
  static const _keyProgressCacheUid = 'progressSessionCacheUid';

  /// Coorte D7: primeiro open / primeira missão (ISO date YYYY-MM-DD).
  static const _keyFirstOpenDate = 'cohortFirstOpenDate';
  static const _keyDesbravador = 'desbravador';
  static const _keyBroughtCount = 'broughtCount';
  static const _keyFirstLessonDate = 'cohortFirstLessonDate';
  static const _keyFirstLessonTrail = 'cohortFirstLessonTrail';
  static const _keyFirstOpenAtMs = 'cohortFirstOpenAtMs';
  static const _keyNotificationsPrompted = 'notificationsPrompted';
  static const _keyCompanionInviteOffered = 'companionInviteOffered';
  static const _keyStrongTeachOffered = 'strongTeachOffered';
  static const _keyGeloTeachSeen = 'geloTeachSeen';
  static const _keyLampsTeachSeen = 'lampsTeachSeen';
  static const _keyAnanHelpFound = 'ananHelpFound';
  static const _keySceneGuideSeen = 'sceneGuideSeen';

  static const maxLamps = 5;

  /// Lâmpadas de folga além de uma por pergunta: todo erro apaga uma, então
  /// a cena aguenta alguns erros a mais que o número de perguntas.
  static const spareLamps = 2;

  /// Cena comum: 5 gestos + Bônus (um gesto descansa por cena, ver
  /// [SessionComposer.withRestingGesture]).
  static const normalQuestionCount = 5;
  static const bossQuestionCount = 8;

  static int questionCountForMission({required bool isBoss}) =>
      isBoss ? bossQuestionCount : normalQuestionCount;

  /// Dias de caminhada guardados: cobre as 12 semanas da lamparina e uma
  /// Quaresma inteira.
  static const maxPlayDates = 120;
  static const minStreakForRepair = 3;

  /// Dias seguidos, a partir do recomeço, em que o reparo ainda vale —
  /// jogar a cena não obriga a escolher; só soma ao que volta.
  static const streakRepairWindowDays = 3;

  /// Bônus ao host quando o convidado completa a 1ª missão (referral).
  /// Calibrável via [RemoteConfigService], default igual ao valor anterior.
  static int get referralFirstMissionBonus =>
      RemoteConfigService.instance.referralFirstMissionBonus;

  /// Unidade do produto: passos (legado local/cloud ainda usa a chave `xp`).
  int steps = 0;
  int streak = 0;

  /// Maior sequência já alcançada — medalhas do Caminho não somem quando a
  /// sequência atual quebra.
  int bestStreak = 0;
  String? lastPlayedDate;
  List<String> completedMissions = [];
  int missionsToday = 0;
  bool hasSeenSplash = false;
  bool hasSeenOnboarding = false;
  String userName = 'Aprendiz';

  /// Nomes padrão de onboarding/legado — não devem sobrescrever um nome real.
  static const placeholderUserNames = {
    'Aprendiz',
    'Peregrino',
    'Pilgrim',
    'Estudante',
  };

  static bool isPlaceholderUserName(String? name) {
    final trimmed = name?.trim() ?? '';
    return trimmed.isEmpty || placeholderUserNames.contains(trimmed);
  }

  /// Nome para mostrar ou publicar: o provisório vira "Peregrino" na língua
  /// do app — "Aprendiz" cru não aparece para ninguém.
  static String displayName(String? name) =>
      isPlaceholderUserName(name) ? L10n.current.homeDefaultName : name!.trim();

  /// [userName] pronto para a tela e para a nuvem (Caravana, convites...).
  String get publicUserName => displayName(userName);

  /// Nome que a pessoa escolheu, ou vazio se ainda é o provisório.
  String get realUserName =>
      isPlaceholderUserName(userName) ? '' : userName.trim();

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  /// O motivo do onboarding decide a trilha ativa ([TrailProgress]).
  set settings(AppSettings value) {
    _settings = value;
    TrailProgress.preferredTrailSlug = value.intent?.entryTrailSlug;
  }

  String? nextSceneTitle;
  String? nextSceneTease;
  String? lastInsight;

  /// Pergunta aberta plantada ontem — porta do Eco no dia seguinte.
  String? lastEchoQuestion;
  Map<String, String> trailDifficulties = {};

  /// Modo escolhido na tela de dificuldade — não auto-avançar por cima.
  Map<String, String> pinnedTrailDifficulties = {};

  /// Troca de modo só nesta sessão do app — some ao fechar.
  Map<String, String> _sessionTrailDifficulties = {};

  /// Passos da trilha em replay de modo já selado (sessão). Não persiste.
  Map<String, List<String>> _sessionReplayMissionSlugs = {};

  /// Modos (dificuldades) em que a trilha já foi concluída por completo.
  Map<String, List<String>> clearedTrailModes = {};

  /// Camadas (modos) em que cada cena já foi concluída: slug → ids. Cada
  /// cena guarda as suas; trocar o modo da trilha não apaga nada.
  Map<String, List<String>> sceneLayers = {};

  /// Camada escolhida na folha da cena (só esta sessão): slug → modo. Vale
  /// só para aquela cena; o modo da trilha não muda.
  Map<String, String> _sceneLayerPicks = {};

  /// Dias da Caminhada concluídos: `{ campaignId: ['YYYY-MM-DD', ...] }`.
  Map<String, List<String>> seasonWalkDays = {};

  /// Caminhadas em que a pessoa entrou (antes ou durante a temporada).
  List<String> joinedWalks = [];
  List<String> usedQuestionIds = [];
  List<String> mistakeQuestionIds = [];

  /// Texto da marcação, por id da pergunta. Só existe a partir do erro
  /// que a gravou; erros antigos ficam sem.
  Map<String, String> mistakeAnswers = {};
  List<String> playDates = [];
  bool streakFreezeAvailable = true;
  String? streakFreezeWeek;

  /// Dias cobertos pelo congelamento (aparecem com gelo na semana).
  List<String> frozenDates = [];

  /// Dias em branco recuperados pelo reparo (aparecem com chama na semana).
  List<String> repairedDates = [];

  /// Dias em que só o Memorizar segurou a sequência (decisão 2026-12-23):
  /// a chama acende, mas o dia não é caminhado — fica fora de [playDates]
  /// (Companhia, Cordão, grupo, Desafio, medalhas). Dia que depois ganha
  /// cena ou Fornalha entra em [playDates] e deixa de ser só segurado.
  List<String> heldDates = [];
  String? weeklyWeek;
  List<String> claimedChests = [];

  /// Última reflexão por slug de missão.
  Map<String, String> missionReflections = {};

  /// Baú do Dia — dia (YYYY-MM-DD) em que já foi aberto (1x/dia).
  String? dailyChestOpenedDay;

  /// Aberturas desde a última recompensa topo (ouro/mirra) — garante piso.
  int dailyChestPity = 0;

  /// Ids únicos de recompensas do Baú já reveladas (coleção, sem duplicar).
  List<String> dailyChestCollectedIds = [];

  /// Última recompensa revelada — a UI lê para mostrar "hoje você tirou X".
  String? lastDailyChestRewardId;

  /// Dia (YYYY-MM-DD) em que o treino de memória já rendeu passos (1x/dia).
  String? memoryRewardDay;

  /// Refeitas pagas hoje: "YYYY-MM-DD:n" (35% nas 3 primeiras do dia).
  String? replayPaidOn;

  /// Capítulos lidos na Bíblia ("abbrev:capítulo", ex.: "gn:1").
  List<String> readBibleChapters = [];

  /// Último dia (YYYY-MM-DD) em que cada capítulo foi lido ("jo:3").
  /// A leitura da semana do grupo conta só o que foi lido na semana.
  Map<String, String> bibleChapterReadOn = {};

  /// Selos "Fiel na semana" ganhos em grupos ("CÓDIGO@segunda"). Público:
  /// o Perfil mostra a contagem.
  List<String> groupSealWeeks = [];

  /// Junta selos de grupo (do fechamento visto ou de outro aparelho).
  Future<void> addGroupSeals(Iterable<String> keys) async {
    final add = {
      for (final k in keys)
        if (k.trim().isNotEmpty) k.trim(),
    }.difference(groupSealWeeks.toSet());
    if (add.isEmpty) return;
    groupSealWeeks = [...groupSealWeeks, ...add];
    await _save();
  }

  /// Teto de capítulos com data guardada (os mais antigos saem).
  /// A Bíblia tem 1189 capítulos: cabe a leitura inteira, com o dia.
  static const bibleChapterReadOnCap = 1200;

  /// Capítulos [from]..[to] de [bookAbbrev] lidos a partir de [sinceYmd].
  int chaptersReadSince(String bookAbbrev, int from, int to, String sinceYmd) {
    var n = 0;
    for (var c = from; c <= to; c++) {
      final day = bibleChapterReadOn[bibleChapterKey(bookAbbrev, c)];
      if (day != null && day.compareTo(sinceYmd) >= 0) n++;
    }
    return n;
  }

  /// Plano de leitura (canônico ou cronológico) pelo tempo disponível.
  BibleReadingPlan bibleReadingPlan = BibleReadingPlan.inactive;

  /// Preferência da lista de livros na aba Bíblia (não é o plano).
  BibleReadingOrder bibleBrowseOrder = BibleReadingOrder.canonical;

  /// Favoritos ("abbrev:capítulo:versículo", ex.: "gn:1:1").
  List<String> bibleBookmarks = [];

  /// Última mudança de cada item nas listas que se apagam item a item:
  /// `mistakes` (erros + marcações) e `bookmarks`. Valor em ms: positivo =
  /// entrou, negativo = saiu. Ao juntar com a nuvem cada item segue a mudança
  /// mais nova dele; item sem registro (app antigo) soma como antes.
  Map<String, Map<String, int>> listEdits = {};

  /// Dias que o registro de um item fica guardado (o das listas e o das
  /// lápides de anotação).
  static const listEditDays = 120;
  static const _listEditCap = 300;

  void _editList(String list, String item, {required bool added}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    listEdits = {
      ...listEdits,
      list: {...?listEdits[list], item: added ? now : -now},
    };
  }

  /// Junta a lista daqui com a da nuvem item a item. Fica quem está em
  /// alguma das duas, menos o que tem saída mais nova que a entrada.
  List<String> _mergeEditedList(
    String list,
    List<String> local,
    List<String> cloud,
    Map<String, int> cloudEdits,
  ) {
    final edits = <String, int>{...cloudEdits};
    for (final e in (listEdits[list] ?? const <String, int>{}).entries) {
      final c = edits[e.key];
      if (c == null || e.value.abs() >= c.abs()) edits[e.key] = e.value;
    }
    final out = [
      for (final id in _unionStringLists(local, cloud))
        if ((edits[id] ?? 1) > 0) id,
    ];
    listEdits = {...listEdits, list: _pruneListEdits(edits)};
    return out;
  }

  static Map<String, int> _pruneListEdits(Map<String, int> edits) {
    final since =
        DateTime.now().millisecondsSinceEpoch - listEditDays * 86400000;
    final kept = edits.entries.where((e) => e.value.abs() >= since).toList()
      ..sort((a, b) => b.value.abs().compareTo(a.value.abs()));
    return {for (final e in kept.take(_listEditCap)) e.key: e.value};
  }

  static Map<String, Map<String, int>> _asListEdits(dynamic raw) {
    if (raw is! Map) return const {};
    return {
      for (final e in raw.entries)
        if (e.value is Map) e.key.toString(): _asIntMap(e.value),
    };
  }

  /// Favoritos, erros e perguntas vistas de [data] (nuvem ou espelho local)
  /// juntos com os daqui.
  void _mergeItemLists(Map<String, dynamic> data) {
    final cloudEdits = _asListEdits(data['listEdits']);
    if (data.containsKey('bibleBookmarks')) {
      bibleBookmarks = _mergeEditedList(
        'bookmarks',
        bibleBookmarks,
        _asStringList(data['bibleBookmarks']),
        cloudEdits['bookmarks'] ?? const {},
      );
    }
    if (data.containsKey('usedQuestionIds')) {
      final merged = _unionStringLists(
        usedQuestionIds,
        _asStringList(data['usedQuestionIds']),
      );
      usedQuestionIds = merged.length > 400
          ? merged.sublist(merged.length - 400)
          : merged;
    }
    if (data.containsKey('mistakeQuestionIds')) {
      final localEdits = listEdits['mistakes'] ?? const <String, int>{};
      final cloudMistakeEdits = cloudEdits['mistakes'] ?? const <String, int>{};
      var merged = _mergeEditedList(
        'mistakes',
        mistakeQuestionIds,
        _asStringList(data['mistakeQuestionIds']),
        cloudMistakeEdits,
      );
      if (merged.length > 80) merged = merged.sublist(merged.length - 80);
      mistakeQuestionIds = merged;
      final cloudAnswers = _asStringMap(data['mistakeAnswers']);
      final answers = <String, String>{};
      for (final id in merged) {
        final cloudNewer =
            (cloudMistakeEdits[id]?.abs() ?? 0) > (localEdits[id]?.abs() ?? 0);
        final a = cloudNewer
            ? (cloudAnswers[id] ?? mistakeAnswers[id])
            : (mistakeAnswers[id] ?? cloudAnswers[id]);
        if (a != null) answers[id] = a;
      }
      mistakeAnswers = answers;
    }
  }

  /// Na abertura: a nuvem já entrou, mas o espelho local pode ter favorito
  /// ou erro mexido sem rede que não chegou a subir. Só as listas item a
  /// item (o resto o espelho só aplica se for mais rico).
  void mergeItemListsFromCache(Map<String, dynamic> cache) {
    final epoch = (cache['progressEpoch'] as num?)?.toInt() ?? 0;
    if (epoch != progressEpoch) return;
    _mergeItemLists(cache);
  }

  /// Anotações por versículo (mesma chave dos favoritos), com lápides.
  Map<String, BibleNote> bibleNotes = {};

  /// Último capítulo aberto no leitor ("abbrev:capítulo", ex.: "gn:1").
  String? lastBibleSpot;

  /// Papel sépia na leitura (vale quando a página está clara).
  bool bibleSepia = false;

  /// Leitor da Bíblia: palavras ligadas ao original (Strong) ficam marcadas
  /// e abrem o estudo direto na palavra. Desligado por padrão: metade das
  /// palavras sublinhadas cansava a leitura; o Original segue no toque do
  /// versículo.
  bool bibleStrongMarks = false;

  /// Referências compartilhadas ("Lucas 1:1"), mais recentes primeiro.
  List<String> sharedVerses = [];

  /// Total de compartilhamentos (contador persistente).
  int sharedVerseCount = 0;

  /// Slugs de cena em que a prática IRL (`dailyChallenge`) foi marcada.
  List<String> lifeChallengesDone = [];

  /// Missões concluídas com 100% de acertos (slug, 1ª vez).
  List<String> perfectMissions = [];

  /// Cenas que já pagaram no ranking (`slug` ou `slug@modo`). Trocar de modo
  /// zera a trilha, mas cada cena só conta de novo num modo ainda não feito.
  List<String> rankedScenes = [];

  /// Cenas feitas fora da própria trilha: abertas pela Caminhada ou pelo
  /// grupo ([completeMission] `outsideTrail`), ou com o mesmo banco feito em
  /// outra cena (`alsoComplete`). Não entram em [completedMissions]: não
  /// contam nem abrem a trilha de origem até serem jogadas lá. Contam como
  /// cena vivida ([playedMissions]: total, selos, dia da Caminhada).
  List<String> borrowedMissions = [];

  /// Cenas que eram empréstimo e depois foram jogadas na própria trilha.
  /// Lápide do empréstimo: no merge com outro aparelho (que ainda tem a
  /// cena como emprestada), a cena não volta ao empréstimo nem sai da
  /// trilha.
  List<String> trailClaimed = [];

  /// Toda cena vivida, na trilha ou fora dela: contagens e selos.
  List<String> get playedMissions => borrowedMissions.isEmpty
      ? completedMissions
      : {...completedMissions, ...borrowedMissions}.toList();

  /// Cena vivida em qualquer lugar (na trilha ou fora dela).
  bool scenePlayed(String slug) =>
      isMissionCompleted(slug) || borrowedMissions.contains(slug);

  /// Medalhas já exibidas na celebração (ids de [PilgrimMedals.defs]).
  List<String> celebratedMedalIds = [];

  /// Evita popup em massa na 1ª abertura após o recurso existir.
  bool medalCelebrationSeeded = false;

  /// Cofres já celebrados como completos (`journey`, `trail:slug`, …).
  List<String> vaultCompleteCelebratedIds = [];

  /// Legado v1 — migrado para [vaultCompleteCelebratedIds].
  bool medalVaultCompleteCelebrated = false;

  /// Pontuação de memorização por id (0–5).
  Map<String, int> memoryScores = {};

  /// Dias já usados de cada plano guiado (amostra de 3 dias é por plano,
  /// não por tentativa: encerrar e recomeçar não renova a amostra).
  Map<String, int> guidedSampleDays = {};

  /// Versículos considerados firmes (score alto mantido).
  List<String> memoryMastered = [];

  /// Passos acumulados só nesta semana (comunidade / salas).
  int weeklySteps = 0;

  /// Cenas novas concluídas nesta semana — firmam o nível da caravana.
  int weeklyScenes = 0;

  /// Passos finais da semana anterior.
  int lastWeekSteps = 0;
  int lastWeekScenes = 0;
  String? lastWeekKey;

  /// Passos de cenas novas no mês atual (ranking da Caravana).
  int monthlySteps = 0;
  String? monthlyMonth;

  /// Passos do mês antes do 1º passo de [monthDayKey] — a Caravana compara
  /// com eles para mostrar quem subiu hoje.
  String? monthDayKey;
  int monthDayStartSteps = 0;
  bool _loaded = false;

  /// Só persiste na nuvem depois de hidratar com sucesso (ou usuário novo).
  /// Evita sobrescrever `users/{uid}` com zeros se o hydrate falhar.
  bool _cloudReadyToPersist = false;

  /// UID dono do espelho local — impede merge entre contas no mesmo aparelho.
  String? _cacheUid;

  /// Códigos de companhia / sala ativos (sync em `users/{uid}`).
  List<String> companionCodes = [];
  String? activeRoomCode;

  /// Quando [activeRoomCode] mudou neste ou noutro aparelho (ms). Sair do
  /// grupo também marca: no merge vale o lado mais novo, então um aparelho
  /// que ainda tinha o grupo não desfaz a saída feita no outro.
  int activeRoomCodeAt = 0;

  /// O último merge trouxe da nuvem uma marca de grupo mais nova que a
  /// deste aparelho (outro aparelho entrou, trocou ou saiu depois).
  /// [RoomService.followCloudRoom] só segue a nuvem com isto ligado e o
  /// desliga ao tratar. Marca igual (inclusive build antiga, sem marca)
  /// não tira ninguém do grupo em que acabou de entrar.
  bool activeRoomFromCloud = false;

  /// Marca de mudança que sempre sobe: relógio deste aparelho atrás do de
  /// outro não faz a mudança daqui perder para a anterior no merge.
  static int nextStamp(int previous, {int? now}) =>
      math.max(now ?? DateTime.now().millisecondsSinceEpoch, previous + 1);

  /// Códigos de companhia cuja recompensa de referral já foi concedida ao host.
  List<String> claimedReferralRewards = [];

  /// Desafios cuja chegada já entrou na jornada.
  List<String> claimedCornerRewards = [];

  /// Semana (segunda, YYYY-MM-DD) e quantos desafios de Cenas já dobraram a
  /// cena nela. Limite: [cornerSceneDoublesPerWeek].
  String? cornerDoubleWeek;
  int cornerDoubleCount = 0;

  /// Coorte de retenção (D7) — datas locais YYYY-MM-DD + epoch do 1º open.
  String? firstOpenDate;
  String? firstLessonDate;
  String? firstLessonTrailSlug;
  int? firstOpenAtMs;

  /// Perfil público na caravana — o que outros veem ao tocar no card.
  CaravanProfilePrefs caravanProfilePrefs = const CaravanProfilePrefs();

  /// Estatísticas agregadas para o perfil na caravana.
  int lifetimeQuestionsCorrect = 0;
  int lifetimeQuestionsAnswered = 0;

  /// Dia (YYYY-MM-DD) em que cada cena foi feita pela primeira vez.
  Map<String, String> missionCompletedOn = {};

  /// Dia (YYYY-MM-DD) da última vez que cada cena foi feita, refazer
  /// incluído. O grupo usa para saber se a cena marcada foi feita na semana
  /// ou no período do propósito, e não meses antes.
  Map<String, String> sceneLastDoneOn = {};

  /// Cena nova que contou no ranking ("slug@modo") → {d: dia, c: acertos,
  /// t: total, s: passos}. O servidor reconta os passos do mês da Caravana
  /// a partir disto (functions/caravan.js); guarda só os últimos dias.
  Map<String, Map<String, dynamic>> sceneLog = {};
  static const sceneLogKeepDays = 70; // cobre o mês anterior inteiro (servidor)

  /// Cenas terminadas por hora do dia, por ano ("2026.07" → 12). A
  /// retrospectiva usa para dizer quando a pessoa costuma caminhar.
  Map<String, int> sceneHours = {};

  /// A cena foi feita em [sinceYmd] ou depois? Sem a última data (feita
  /// antes de existir o campo), vale a da primeira vez.
  bool sceneDoneSince(String slug, String sinceYmd) {
    final day = sceneLastDoneOn[slug] ?? missionCompletedOn[slug];
    return day != null && day.compareTo(sinceYmd) >= 0;
  }

  /// Minhas trilhas: quando cada uma foi escolhida (ISO). A ordem da
  /// escolha decide a principal, a 1ª ([TrailProgress.myTrails]). Entra
  /// ao abrir a 1ª cena pela própria trilha (Caminhada, grupo e Desafio não
  /// escolhem); sai ao sair da trilha ou ao fechar um modo.
  Map<String, String> trailChosenAt = {};

  /// Quando a pessoa saiu de cada trilha (ISO). A nuvem não devolve
  /// escolha nem cenas apagadas enquanto este marco valer.
  Map<String, String> trailsLeftAt = {};

  /// Cenas zeradas por [leaveTrail]: o merge com a nuvem não as traz de
  /// volta até a pessoa refazer cada uma.
  List<String> leftMissionSlugs = [];

  /// Marca do último "zerar progresso" (ms). Dado da nuvem ou do cache com
  /// marca mais antiga é de antes do reset e não volta; marca mais nova
  /// (outro aparelho zerou) zera este antes de juntar.
  int progressEpoch = 0;

  /// Versão da semente de Minhas trilhas já aplicada. A 1ª perdia as
  /// trilhas antigas quando uma escolha nova chegava antes dela.
  int trailChoicesSeedV = 0;
  static const trailChoicesSeedCurrent = 2;

  /// A lista já recebeu as trilhas começadas antes de haver escolha.
  bool get trailChoicesSeeded => trailChoicesSeedV >= trailChoicesSeedCurrent;

  /// Quem já tinha trilhas começadas antes da escolha existir: entram na
  /// frente das escolhidas depois, na ordem de [orderedSlugs] (1º dia
  /// jogado). Escolha já gravada fica onde está.
  Future<void> seedTrailChoices(List<String> orderedSlugs) async {
    if (trailChoicesSeeded) return;
    trailChoicesSeedV = trailChoicesSeedCurrent;
    trailChosenAt = {
      for (var i = 0; i < orderedSlugs.length; i++)
        if (!trailChosenAt.containsKey(orderedSlugs[i]) &&
            !trailsLeftAt.containsKey(orderedSlugs[i]))
          orderedSlugs[i]:
              '1970-01-01T00:00:00.${i.toString().padLeft(3, '0')}',
      ...trailChosenAt,
    };
    await _save();
    notifyListeners();
  }

  /// Reserva a vaga ao abrir a cena (antes de completar): trava as outras
  /// trilhas grátis. Refazer depois de [leaveTrail] limpa o túmulo.
  ///
  /// Se a vaga for outra trilha que a porta do motivo, o motivo some: ele
  /// só define a entrada; ficar gravado puxava a porta de novo na Home.
  Future<void> reserveTrailChoice(String trailSlug) async {
    final slug = trailSlug.trim();
    if (slug.isEmpty) return;
    trailsLeftAt = {...trailsLeftAt}..remove(slug);
    if (!trailChosenAt.containsKey(slug)) {
      trailChosenAt = {
        ...trailChosenAt,
        slug: DateTime.now().toIso8601String(),
      };
    }
    final intent = settings.intent;
    final leftEntry = intent != null && intent.entryTrailSlug != slug;
    if (leftEntry) {
      settings = settings.copyWith(clearIntent: true);
      await _persistSettingsLocal();
    }
    await _save();
    notifyListeners();
  }

  /// Postais da caminhada: dia (YYYY-MM-DD) em que cada cena revelou o seu
  /// postal. Não some ao trocar de modo nem ao sair da trilha.
  Map<String, String> postcardsOn = {};

  /// Postais da Caravana: mês (YYYY-MM) → dia em que a pessoa guardou o
  /// postal da meta coletiva daquele mês.
  Map<String, String> caravanPostcards = {};

  /// Retrospectiva: ano ("2026") → dia (YYYY-MM-DD) em que a pessoa abriu a
  /// retrospectiva daquele ano pela 1ª vez. Ela fecha 15 dias depois
  /// ([RemoteConfigService.yearReviewOpenOn]).
  Map<String, String> yearReviewOpenedOn = {};

  /// Dia em que a retrospectiva de [year] foi aberta pela 1ª vez, se foi.
  DateTime? yearReviewOpenedAt(int year) {
    final raw = yearReviewOpenedOn['$year'];
    return raw == null ? null : DateTime.tryParse(raw);
  }

  /// Livros concluídos: abreviação ("rt") → dia (YYYY-MM-DD) em que fechou.
  /// Conta ler todos os capítulos no leitor ou terminar a trilha capítulo a
  /// capítulo do livro, o que vier primeiro. Dia vazio = concluído antes do
  /// campo existir, sem data conhecida.
  Map<String, String> booksFinishedOn = {};

  bool isBookFinished(String abbrev) =>
      booksFinishedOn.containsKey(abbrev.toLowerCase());

  /// Marca o livro como concluído hoje. `true` quando é novidade.
  Future<bool> markBookFinished(String abbrev, {String? day}) async {
    final key = abbrev.trim().toLowerCase();
    if (key.isEmpty || booksFinishedOn.containsKey(key)) return false;
    booksFinishedOn = {...booksFinishedOn, key: day ?? _todayKey()};
    await _save();
    notifyListeners();
    return true;
  }

  /// Todos os capítulos 1..[chapters] de [abbrev] já foram lidos no leitor.
  bool allChaptersRead(String abbrev, int chapters) {
    if (chapters <= 0) return false;
    final read = readBibleChapters.toSet();
    for (var c = 1; c <= chapters; c++) {
      if (!read.contains(bibleChapterKey(abbrev, c))) return false;
    }
    return true;
  }

  /// Livros lidos inteiros antes do selo existir ganham o selo sem festa.
  /// A data é a do último capítulo com dia guardado, ou vazia.
  Future<void> backfillFinishedBooks(
    Iterable<({String abbrev, int chapters})> books,
  ) async {
    final add = <String, String>{};
    for (final b in books) {
      final key = b.abbrev.toLowerCase();
      if (booksFinishedOn.containsKey(key)) continue;
      if (!allChaptersRead(key, b.chapters)) continue;
      var last = '';
      for (var c = 1; c <= b.chapters; c++) {
        final d = bibleChapterReadOn[bibleChapterKey(key, c)] ?? '';
        if (d.compareTo(last) > 0) last = d;
      }
      add[key] = last;
    }
    if (add.isEmpty) return;
    booksFinishedOn = {...booksFinishedOn, ...add};
    await _save();
    notifyListeners();
  }

  /// Referência bíblica de cada postal ("Rute 1:16"), para marcar a Bíblia.
  Map<String, String> postcardRefs = {};

  /// Passes de trilha recebidos: slug da trilha → nome de quem liberou.
  /// A trilha do Peregrino+ fica aberta inteira, para sempre. Espelhado em
  /// [PlusAccess.giftedTrails], que é o que as travas consultam.
  Map<String, String> get giftedTrails => _giftedTrails;
  Map<String, String> _giftedTrails = {};
  set giftedTrails(Map<String, String> value) {
    _giftedTrails = value;
    PlusAccess.giftedTrails = value.keys.toSet();
  }

  /// Guarda o passe de trilha que alguém liberou (já resgatado no servidor).
  Future<void> receiveTrailGift(String trailSlug, String fromName) async {
    if (_giftedTrails.containsKey(trailSlug)) return;
    giftedTrails = {..._giftedTrails, trailSlug: fromName};
    await _save();
  }

  /// A pintura da cena aparece sem véu: o postal já foi revelado (ou a cena
  /// foi feita antes dos postais existirem).
  bool sceneRevealed(String slug) =>
      postcardsOn.containsKey(slug) ||
      missionCompletedOn.containsKey(slug) ||
      scenePlayed(slug);

  /// Acerto de primeira por "modo.gesto" (ex.: `semente.tap`).
  Map<String, int> answerCorrect = {};
  Map<String, int> answerTotal = {};

  /// Acerto de primeira por semana e modo ("SEGUNDA.modo") — a evolução
  /// da leitura no Perfil ([ReadingGrowth]). Guarda 26 semanas.
  Map<String, int> weekAnswerCorrect = {};
  Map<String, int> weekAnswerTotal = {};

  /// Acerto de primeira por trilha (slug). Coleta silenciosa desde
  /// out/2026: é a matéria-prima do futuro mapa de domínio por livro —
  /// sem histórico acumulado, o mapa não existe quando for desenhado.
  Map<String, int> trailAnswerCorrect = {};
  Map<String, int> trailAnswerTotal = {};

  /// Acerto de primeira por "grupo.modo" (ex.: `pentateuco.semente`), com o
  /// grupo canônico do livro da pergunta ([BibleCanonicalGroups]). Base do
  /// Seu mapa: diferente do acerto por trilha, não some quando a trilha é
  /// recomeçada — é a história da caminhada, não o placar da trilha.
  Map<String, int> domainAnswerCorrect = {};
  Map<String, int> domainAnswerTotal = {};

  /// Semanas (segunda YYYY-MM-DD) com a revisão da semana concluída.
  List<String> weeklyReviewsDone = [];

  /// Dias (yyyy-mm-dd) com a Revisão do Dia concluída. Só os últimos dias
  /// importam (o tile de hoje); a lista é podada ao gravar.
  List<String> dailyReviewsDone = [];

  /// Dias em que QUALQUER revisão (dia, semana ou temporada) ocupou o
  /// dia. Regra de produto: no máximo um fluxo de revisão por dia —
  /// as ofertas das outras revisões somem até amanhã.
  List<String> reviewSlotDays = [];

  String? _lastMissionSlug;
  String? get lastMissionSlug => _lastMissionSlug;

  /// A última cena nova decide a trilha do CTA da Home ([TrailProgress]).
  set lastMissionSlug(String? value) {
    _lastMissionSlug = value;
    TrailProgress.lastPlayedMissionSlug = value;
  }

  String? lastMissionCompletedDate;
  String? lastBibleReadDate;

  /// Último dia (Brasília, YYYY-MM-DD) em que a Fornalha pagou passos.
  String? lastFornalhaDay;

  /// Dias da Fornalha já pagos (os últimos [_fornalhaPaidKeep]): a entrega
  /// de ontem que sobe depois de hoje já ter pago ainda paga uma vez.
  List<String> fornalhaPaidDays = [];
  static const _fornalhaPaidKeep = 14;
  static const fornalhaStepsPerCorrect = cornerFornalhaStepsPerCorrect;

  /// Teto de passos de um dia da Fornalha: domingo com tudo certo a 7×
  /// (6 × 20 + 20 × 7).
  static const fornalhaMaxDaySteps = 260;
  bool bibleBeforeMission = false;

  /// Medalha "Sem cheiro de fumaça": 7 domingos seguidos a 7× na Fornalha.
  /// Vem do resultado do servidor (functions/fornalha.js); só vira true.
  /// Mora no perfil como as outras medalhas (cosmética, sem prêmio).
  bool fornalhaMedal = false;

  /// Testou o app antes do lançamento. Vem de `users/{uid}.desbravador`,
  /// que só o servidor grava: o app lê e guarda, nunca envia.
  bool desbravador = false;

  /// Contas novas que entraram pelo seu convite. Vem de
  /// `users/{uid}.broughtCount` (só o servidor soma); medalha Convites.
  int broughtCount = 0;
  int daysAsCaravanLeader = 0;
  String? lastLeaderRankDay;

  /// Primeira abertura neste aparelho (antes do splash marcar visto).
  /// Garante Aparência = Automático em toda instalação nova.
  bool _freshInstall = false;

  /// Reparo de sequência: 1× por mês civil (após faltar exatamente 1 dia).
  bool streakRepairAvailable = true;
  String? streakRepairMonth;
  bool streakRepairPending = false;
  int brokenStreak = 0;

  /// Dia em branco que quebrou a sequência (YYYY-MM-DD), gravado na quebra:
  /// um gelo depois do recomeço desloca a conta `último passo - sequência`.
  String? streakRepairMissedDate;

  /// Sheet de retorno — mostra no máx. 1× por dia civil.
  String? lastComebackShownDate;

  /// Bônus leve na 1ª missão após gap (ativado ao reconhecer o retorno).
  bool comebackBonusPending = false;

  /// Pedido de notificação já aconteceu neste aparelho (depois da 1ª celebração).
  bool notificationsPrompted = false;

  /// Convite de companhia (2º dia seguido) já foi oferecido (aceito ou recusado).
  bool companionInviteOffered = false;

  /// Teach de Strong na 1ª semana já foi mostrado neste aparelho.
  bool strongTeachOffered = false;

  /// Após onboarding: Home abre a 1ª cena sozinha (só em memória).
  bool pendingOpenFirstScene = false;

  /// Fez a demonstração do onboarding: a 1ª cena pula o guia de entrada
  /// (o palco ela já viu) e vai direto ao guia da 1ª pergunta. Uma vez, só
  /// em memória: reabriu o app antes, o guia inteiro volta.
  bool skipSceneIntroGuide = false;

  /// Sheet "o gelo cobriu ontem" já foi mostrado neste aparelho.
  bool geloTeachSeen = false;

  /// Toast "restam N lâmpadas" já foi mostrado neste aparelho.
  bool lampsTeachSeen = false;

  /// A pessoa já tocou no Anan para pedir ajuda numa cena — ele para de
  /// chamar com "Toque em mim".
  bool ananHelpFound = false;

  /// Guia do Anan na cena (entrada + 1ª pergunta) já visto ou pulado.
  /// Vive em users/{uid}: quem não tem o check passa pelo guia uma vez.
  bool sceneGuideSeen = false;

  /// Este aparelho zerou ([resetProgress] sem marca da nuvem): o `false`
  /// sobe uma vez para a nuvem não devolver o guia como visto. Só na
  /// memória; sem isso só o `true` sobe (aparelho que não viu não apaga).
  bool _sceneGuideResetPending = false;

  /// "Rever o guia do Anan" em Configurações: mostra de novo na próxima cena,
  /// sem mexer no check da nuvem (só neste aparelho, até terminar ou pular).
  bool sceneGuideReplay = false;

  /// Gelo acabou de cobrir ontem neste boot — Home consome 1×.
  bool _pendingGeloTeach = false;

  /// Cordão da Companhia: último dia juntos (`lastSharedDate`) já pago na
  /// jornada, de qual dupla e em que dia do cordão. Evita pagar duas vezes
  /// e acha os marcos que ficaram entre um pagamento e outro.
  String? companionCordPaidDay;
  String? companionCordPaidCode;
  int companionCordPaidDays = 0;

  bool get isLoaded => _loaded;
  bool get canPersistCloud => _cloudReadyToPersist;

  void markCloudHydrated() {
    _cloudReadyToPersist = true;
  }

  /// Impede saves até um hydrate bem-sucedido (erro de rede / logout).
  void markCloudNotReady() {
    _cloudReadyToPersist = false;
  }

  /// Dono do espelho local do visitante: a 1ª cena roda antes da conta e
  /// vira da conta nova no login (BackendService.hydrateProgress).
  static const guestCacheUid = '_guest';

  /// Visitante (sem conta): o espelho local passa a guardar o que ele andar.
  void startGuestSession() => bindCacheUid(guestCacheUid);

  /// Uma folha por cena: a celebração usa a vez dela e a Home não empilha
  /// oferta, baú ou medalha na volta. Só na memória — a próxima abertura
  /// (ou a volta ao app) libera de novo.
  bool _postSceneQuiet = false;
  bool get postSceneQuiet => _postSceneQuiet;

  void markPostSceneQuiet() => _postSceneQuiet = true;

  void clearPostSceneQuiet() {
    if (!_postSceneQuiet) return;
    _postSceneQuiet = false;
    notifyListeners();
  }

  /// Dono atual do espelho local (uid, [guestCacheUid] ou null).
  String? get cacheUid => _cacheUid;

  /// Visitante entrando numa conta que já tem nuvem: a marca de "zerar"
  /// do visitante não vale contra a nuvem da conta (marca dele mais nova
  /// faria a nuvem ser ignorada e o andar do visitante gravado por cima;
  /// mais velha zeraria o que ele andou). Fica com a marca da nuvem e o
  /// merge junta os dois.
  void adoptCloudEpoch(Map<String, dynamic> cloud) {
    progressEpoch = (cloud['progressEpoch'] as num?)?.toInt() ?? 0;
  }

  /// Associa o espelho local à conta autenticada.
  void bindCacheUid(String? uid) {
    final next = (uid != null && uid.isNotEmpty) ? uid : null;
    // Espelho pendente pertence à conta anterior — não grava sob a nova.
    if (next != _cacheUid) _cancelPersist();
    _cacheUid = next;
  }

  Timer? _persistTimer;
  bool _persistDirty = false;

  /// Adia o jsonEncode + SharedPreferences para fora do frame do gesto.
  void _schedulePersist() {
    _persistDirty = true;
    _persistTimer ??= Timer(const Duration(milliseconds: 450), () {
      _persistTimer = null;
      if (!_persistDirty) return;
      _persistDirty = false;
      unawaited(persistLocalCache());
    });
  }

  /// Espelho em SharedPreferences — recupera se a nuvem falhar/atrasar.
  void _cancelPersist() {
    _persistTimer?.cancel();
    _persistTimer = null;
    _persistDirty = false;
  }

  Future<void> persistLocalCache() async {
    _cancelPersist();
    final uid = _cacheUid;
    if (uid == null || uid.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyProgressCacheUid, uid);
    await prefs.setString(_keyProgressCache, jsonEncode(toCloudMap()));
  }

  /// Lê o espelho só se pertencer a [forUid] (ou ao uid ligado).
  Future<Map<String, dynamic>?> readLocalCache({String? forUid}) async {
    final uid = forUid ?? _cacheUid;
    if (uid == null || uid.isEmpty) return null;
    final prefs = await SharedPreferences.getInstance();
    final cachedUid = prefs.getString(_keyProgressCacheUid);
    // Cache legado sem uid — descarta (evita contaminação entre contas).
    if (cachedUid == null || cachedUid.isEmpty) {
      await prefs.remove(_keyProgressCache);
      return null;
    }
    if (cachedUid != uid) return null;
    final raw = prefs.getString(_keyProgressCache);
    if (raw == null || raw.isEmpty) return null;
    try {
      final data = jsonDecode(raw);
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);
    } catch (e, st) {
      quietError(e, st, 'sync:local-cache');
    }
    return null;
  }

  Future<void> clearLocalCache() async {
    _cancelPersist();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyProgressCache);
    await prefs.remove(_keyProgressCacheUid);
  }

  String _todayKey() => DateTime.now().toIso8601String().substring(0, 10);

  /// Dia civil [n] dias depois de [d] (negativo = antes). Aritmética de
  /// calendário: `Duration(days:)` erra um dia na troca de horário.
  static DateTime addCivilDays(DateTime d, int n) =>
      DateTime(d.year, d.month, d.day + n);

  /// Dias civis de [from] até [to] — só a data conta (UTC, sem horário de
  /// verão no meio).
  static int civilDaysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  String _yesterdayKey() =>
      addCivilDays(DateTime.now(), -1).toIso8601String().substring(0, 10);

  String _dayAfterKey(String yyyyMmDd) {
    final parts = yyyyMmDd.split('-');
    final d = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]) + 1,
    );
    return d.toIso8601String().substring(0, 10);
  }

  /// Slug da cena sintética da revisão da semana: `weekly-review-<segunda>`.
  static const weeklyReviewSlugPrefix = 'weekly-review-';
  static const dailyReviewSlugPrefix = 'daily-review-';

  /// Slug da revisão de fechamento de semana da Caminhada sazonal:
  /// `walk-review-<campanha>-<semana>`.
  static const seasonReviewSlugPrefix = 'walk-review-';

  /// Mínimo de cenas novas na semana para haver revisão.
  static const weeklyReviewMinScenes = 2;

  /// Segunda (YYYY-MM-DD) da semana que a revisão cobre hoje: no domingo, a
  /// semana que termina; de segunda a sábado, a semana anterior.
  String weeklyReviewWeekKey([DateTime? now]) {
    final d = now ?? DateTime.now();
    final ref = d.weekday == DateTime.sunday ? d : addCivilDays(d, -7);
    return _weekMondayKey(ref);
  }

  /// Cenas feitas pela primeira vez na semana de [mondayKey], em ordem.
  List<String> missionsCompletedInWeek(String mondayKey) {
    final monday = DateTime.tryParse(mondayKey);
    if (monday == null) return const [];
    final sunday = DateTime(
      monday.year,
      monday.month,
      monday.day + 6,
    ).toIso8601String().substring(0, 10);
    final hits =
        missionCompletedOn.entries
            .where(
              (e) =>
                  e.value.compareTo(mondayKey) >= 0 &&
                  e.value.compareTo(sunday) <= 0,
            )
            .toList()
          ..sort((a, b) => a.value.compareTo(b.value));
    return [for (final e in hits) e.key];
  }

  bool isWeeklyReviewDone(String mondayKey) =>
      weeklyReviewsDone.contains(mondayKey);

  /// Revisão do Dia (Peregrino+) já concluída hoje.
  bool get isDailyReviewDoneToday => dailyReviewsDone.contains(_todayKey());

  /// Alguma revisão já ocupou o dia de hoje (regra: 1 revisão/dia).
  bool get isReviewDoneToday => reviewSlotDays.contains(_todayKey());

  /// O fechamento da semana [weekIndex] da Caminhada [campaignId] foi feito.
  bool isSeasonReviewDone(String campaignId, int weekIndex) => completedMissions
      .contains('$seasonReviewSlugPrefix$campaignId-$weekIndex');

  /// Ocupa o "slot" de revisão de hoje para todas as revisões.
  void _markReviewSlotToday() {
    final today = _todayKey();
    if (reviewSlotDays.contains(today)) return;
    reviewSlotDays = [...reviewSlotDays, today]..sort();
    if (reviewSlotDays.length > 14) {
      reviewSlotDays = reviewSlotDays.sublist(reviewSlotDays.length - 14);
    }
  }

  /// Laboratório (debug): põe [slugs] na semana da revisão (seg, qua, sex),
  /// reabre a revisão dessa semana e soma respostas de mentira por modo e
  /// gesto. Não mexe em cenas concluídas, passos nem sequência.
  /// Laboratório: marca [slugs] como feitas, sem passos nem ranking (para
  /// chegar ao fim de uma trilha sem jogar cada cena). [undo] desmarca.
  Future<void> debugMarkScenes(List<String> slugs, {bool undo = false}) async {
    if (!kDebugMode) return;
    completedMissions = undo
        ? completedMissions.where((s) => !slugs.contains(s)).toList()
        : {...completedMissions, ...slugs}.toList();
    await _save();
  }

  Future<void> debugSeedReviewWeek(List<String> slugs) async {
    if (!kDebugMode) return;
    final week = weeklyReviewWeekKey();
    final monday = DateTime.parse(week);
    final seeded = Map<String, String>.from(missionCompletedOn);
    for (var i = 0; i < slugs.length; i++) {
      final day = DateTime(monday.year, monday.month, monday.day + i * 2);
      seeded.putIfAbsent(
        slugs[i],
        () => day.toIso8601String().substring(0, 10),
      );
    }
    missionCompletedOn = seeded;
    weeklyReviewsDone = weeklyReviewsDone.where((w) => w != week).toList();
    _debugFreeReviewSlotToday();
    const fake = {
      'semente.true_false': (8, 10),
      'semente.tap': (6, 8),
      'caminhada.choice': (5, 9),
      'caminhada.order': (2, 6),
      'profundezas.connect': (3, 7),
      'profundezas.complete': (4, 5),
    };
    final c = Map<String, int>.from(answerCorrect);
    final t = Map<String, int>.from(answerTotal);
    for (final e in fake.entries) {
      c[e.key] = (c[e.key] ?? 0) + e.value.$1;
      t[e.key] = (t[e.key] ?? 0) + e.value.$2;
    }
    answerCorrect = c;
    answerTotal = t;
    await _save();
  }

  /// Laboratório (debug): tira todas as datas da semana da revisão (é ali
  /// que "Criar semana" põe as cenas), zera o acerto por modo/gesto e reabre
  /// a revisão. Só para conta de teste.
  Future<void> debugClearLab() async {
    if (!kDebugMode) return;
    final week = weeklyReviewWeekKey();
    final inWeek = missionsCompletedInWeek(week).toSet();
    missionCompletedOn = {
      for (final e in missionCompletedOn.entries)
        if (!inWeek.contains(e.key)) e.key: e.value,
    };
    answerCorrect = {};
    answerTotal = {};
    weekAnswerCorrect = {};
    weekAnswerTotal = {};
    trailAnswerCorrect = {};
    trailAnswerTotal = {};
    domainAnswerCorrect = {};
    domainAnswerTotal = {};
    weeklyReviewsDone = weeklyReviewsDone.where((w) => w != week).toList();
    _debugFreeReviewSlotToday();
    await _save();
  }

  /// Uma revisão feita hoje ocupa o dia e a Home esconde a da semana até
  /// amanhã — o laboratório libera o dia para a revisão reaparecer já.
  void _debugFreeReviewSlotToday() {
    final today = _todayKey();
    reviewSlotDays = reviewSlotDays.where((d) => d != today).toList();
  }

  /// Laboratório (debug): deixa o baú de hoje pronto de novo — marca a
  /// cena de hoje (sem dar passos) e esquece a abertura de hoje.
  Future<void> debugRearmDailyChest() async {
    if (!kDebugMode) return;
    lastMissionCompletedDate = _todayKey();
    dailyChestOpenedDay = null;
    await _save();
    notifyListeners();
  }

  static const _keyLabSeasonToday = 'labSeasonToday';

  /// Dia civil usado pela Caminhada (respeita o relógio do laboratório).
  DateTime get seasonToday => SeasonWalkDebug.today();

  bool get debugSeasonTodayActive => SeasonWalkDebug.active;

  /// Laboratório: força a data da Caminhada (card na home, calendário).
  /// `null` volta ao relógio real. Fica salvo no aparelho.
  Future<void> debugSetSeasonToday(DateTime? day) async {
    if (!kDebugMode) return;
    SeasonWalkDebug.bind(day);
    final prefs = await SharedPreferences.getInstance();
    if (day == null) {
      await prefs.remove(_keyLabSeasonToday);
    } else {
      final d = DateTime(day.year, day.month, day.day);
      await prefs.setString(
        _keyLabSeasonToday,
        d.toIso8601String().substring(0, 10),
      );
    }
    notifyListeners();
  }

  Future<void> _debugRestoreSeasonToday(SharedPreferences prefs) async {
    if (!kDebugMode) return;
    final raw = prefs.getString(_keyLabSeasonToday);
    final parsed = raw == null ? null : DateTime.tryParse(raw);
    SeasonWalkDebug.bind(
      parsed == null ? null : DateTime(parsed.year, parsed.month, parsed.day),
    );
  }

  /// Há revisão da semana pendente hoje.
  bool get weeklyReviewReady {
    final week = weeklyReviewWeekKey();
    return !isWeeklyReviewDone(week) &&
        missionsCompletedInWeek(week).length >= weeklyReviewMinScenes;
  }

  String _weekMondayKey([DateTime? now]) {
    final d = now ?? DateTime.now();
    final monday = addCivilDays(d, -(d.weekday - 1));
    return monday.toIso8601String().substring(0, 10);
  }

  String _monthKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  /// Passos do mês corrente (0 se o contador ainda é de um mês anterior).
  int get currentMonthSteps => monthlyMonth == _monthKey() ? monthlySteps : 0;

  /// Passos do mês no começo de hoje (sem passo hoje = o placar atual).
  int get monthStartOfToday =>
      monthDayKey == _todayKey() && monthlyMonth == _monthKey()
      ? monthDayStartSteps
      : currentMonthSteps;

  /// Passos e cenas novas desta semana (0 se o contador ainda é da passada).
  int get currentWeekSteps => weeklyWeek == _weekMondayKey() ? weeklySteps : 0;
  int get currentWeekScenes =>
      weeklyWeek == _weekMondayKey() ? weeklyScenes : 0;

  /// Cenas novas concluídas neste mês (pela data de conclusão de cada
  /// cena). Alimenta a meta coletiva da Caravana.
  int get currentMonthScenes => monthScenesIn(_monthKey());

  /// Cenas novas concluídas no mês [month] ("YYYY-MM").
  int monthScenesIn(String month) {
    final prefix = '$month-';
    return missionCompletedOn.values.where((d) => d.startsWith(prefix)).length;
  }

  /// Marca a 1ª abertura da retrospectiva de [year] em [day] (uma vez).
  Future<void> markYearReviewOpened(int year, DateTime day) async {
    if (yearReviewOpenedOn.containsKey('$year')) return;
    yearReviewOpenedOn = {
      ...yearReviewOpenedOn,
      '$year': day.toIso8601String().substring(0, 10),
    };
    await _save();
    notifyListeners();
  }

  /// Guarda o postal da Caravana do mês [month] (uma vez).
  Future<void> saveCaravanPostcard(String month) async {
    if (caravanPostcards.containsKey(month)) return;
    caravanPostcards = {...caravanPostcards, month: _todayKey()};
    await _save();
    notifyListeners();
  }

  Future<void> load() async {
    // Progresso vive no Firebase após o login. Cold start usa defaults em memória.
    // Splash + onboarding + aparência: gates/prefs de aparelho.
    final prefs = await SharedPreferences.getInstance();
    hasSeenSplash = prefs.getBool(_keyHasSeenSplash) ?? false;
    hasSeenOnboarding = prefs.getBool(_keyHasSeenOnboarding) ?? false;
    firstOpenDate = prefs.getString(_keyFirstOpenDate);
    desbravador = prefs.getBool(_keyDesbravador) ?? false;
    broughtCount = prefs.getInt(_keyBroughtCount) ?? 0;
    firstLessonDate = prefs.getString(_keyFirstLessonDate);
    firstLessonTrailSlug = prefs.getString(_keyFirstLessonTrail);
    firstOpenAtMs = prefs.getInt(_keyFirstOpenAtMs);
    _freshInstall = !hasSeenSplash;
    settings = _settingsFromPrefs(prefs);
    L10n.setLocale(L10n.resolve(settings.language));
    if (prefs.containsKey(_keyNotificationsPrompted)) {
      notificationsPrompted = prefs.getBool(_keyNotificationsPrompted) ?? false;
    } else {
      // Instalações antigas já tomavam o prompt no boot. Só herda se já
      // completou uma missão — senão o novo fluxo pede após a celebração.
      final firstLesson = prefs.getString(_keyFirstLessonDate);
      notificationsPrompted = firstLesson != null && firstLesson.isNotEmpty;
    }
    companionInviteOffered = prefs.getBool(_keyCompanionInviteOffered) ?? false;
    strongTeachOffered = prefs.getBool(_keyStrongTeachOffered) ?? false;
    geloTeachSeen = prefs.getBool(_keyGeloTeachSeen) ?? false;
    lampsTeachSeen = prefs.getBool(_keyLampsTeachSeen) ?? false;
    ananHelpFound = prefs.getBool(_keyAnanHelpFound) ?? false;
    sceneGuideSeen = prefs.getBool(_keySceneGuideSeen) ?? false;
    nextSceneTitle = prefs.getString(_keyNextSceneTitle);
    nextSceneTease = prefs.getString(_keyNextSceneTease);
    lastInsight = prefs.getString(_keyLastInsight);
    lastEchoQuestion = prefs.getString(_keyLastEchoQuestion);
    await prefs.setBool(_keyNotificationsPrompted, notificationsPrompted);
    await prefs.setBool(_keyCompanionInviteOffered, companionInviteOffered);
    await prefs.setBool(_keyStrongTeachOffered, strongTeachOffered);
    bibleBrowseOrder = BibleReadingOrder.fromStorage(
      prefs.getString(_keyBibleBrowseOrder),
    );
    lastBibleSpot = prefs.getString(_keyLastBibleSpot);
    bibleSepia = prefs.getBool(_keyBibleSepia) ?? false;
    bibleStrongMarks = prefs.getBool(_keyBibleStrongMarks) ?? false;
    await _debugRestoreSeasonToday(prefs);
    // Instalação nova sem preferência salva → Automático (segue o horário).
    if (_freshInstall && prefs.getString(_keyAppearanceMode) == null) {
      settings = settings.copyWith(appearanceMode: AppearanceMode.automatic);
      await prefs.setString(
        _keyAppearanceMode,
        AppearanceMode.automatic.storageKey,
      );
    }
    _loaded = true;
    notifyListeners();
  }

  AppSettings _settingsFromPrefs(SharedPreferences prefs) {
    return AppSettings(
      sound: prefs.getBool(_keySound) ?? true,
      notifications: prefs.getBool(_keyNotifications) ?? true,
      streakGoal: (prefs.getInt(_keyStreakGoal) ?? 7).clamp(3, 30),
      reminderHour: (prefs.getInt(_keyReminderHour) ?? 10).clamp(6, 22),
      appearanceMode: AppearanceModeX.fromStorage(
        prefs.getString(_keyAppearanceMode),
        legacyDarkMode: prefs.getBool(_keyDarkMode),
      ),
      bibleTranslationId:
          prefs.getString(_keyBibleTranslation) ??
          BibleService.defaultTranslationId,
      fontScale:
          (prefs.getDouble(_keyFontScale) ??
                  prefs.getDouble(_keyBibleFontScale) ??
                  1.0)
              .clamp(0.85, 1.35),
      bibleReadingNight: prefs.containsKey(_keyBibleReadingNight)
          ? prefs.getBool(_keyBibleReadingNight)
          : null,
      portraitStyle: PortraitStyleX.fromStorage(
        prefs.getString(_keyPortraitStyle),
      ),
      language: AppLanguageX.fromStorage(prefs.getString(_keyLanguage)),
      intent: UserIntentX.tryParse(prefs.getString(_keyIntent)),
      coverScene: _nonEmpty(prefs.getString(_keyCoverScene)),
    );
  }

  Future<void> _persistSettingsLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySound, settings.sound);
    await prefs.setBool(_keyNotifications, settings.notifications);
    await prefs.setBool(_keyNotificationsPrompted, notificationsPrompted);
    await prefs.setBool(_keyCompanionInviteOffered, companionInviteOffered);
    await prefs.setBool(_keyStrongTeachOffered, strongTeachOffered);
    await prefs.setBool(_keySceneGuideSeen, sceneGuideSeen);
    await prefs.setInt(_keyStreakGoal, settings.streakGoal);
    await prefs.setInt(_keyReminderHour, settings.reminderHour);
    await prefs.setString(
      _keyAppearanceMode,
      settings.appearanceMode.storageKey,
    );
    await prefs.setString(_keyBibleTranslation, settings.bibleTranslationId);
    await prefs.setDouble(_keyFontScale, settings.fontScale);
    if (settings.bibleReadingNight == null) {
      await prefs.remove(_keyBibleReadingNight);
    } else {
      await prefs.setBool(_keyBibleReadingNight, settings.bibleReadingNight!);
    }
    await prefs.setString(_keyPortraitStyle, settings.portraitStyle.storageKey);
    await prefs.setString(_keyLanguage, settings.language.storageKey);
    if (settings.coverScene == null) {
      await prefs.remove(_keyCoverScene);
    } else {
      await prefs.setString(_keyCoverScene, settings.coverScene!);
    }
    if (settings.intent == null) {
      await prefs.remove(_keyIntent);
    } else {
      await prefs.setString(_keyIntent, settings.intent!.storageKey);
    }
    await prefs.setString(_keyBibleBrowseOrder, bibleBrowseOrder.storageKey);
  }

  /// Lê snapshot legado em SharedPreferences (migração única → nuvem).
  Future<Map<String, dynamic>?> readLegacyLocalSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final steps = prefs.getInt(_keySteps) ?? 0;
    final completed = prefs.getStringList(_keyCompleted) ?? const <String>[];
    final streak = prefs.getInt(_keyStreak) ?? 0;
    final name = prefs.getString(_keyUserName);
    final hasSeenOnboarding = prefs.getBool(_keyHasSeenOnboarding) ?? false;
    final hasAnything =
        steps > 0 ||
        completed.isNotEmpty ||
        streak > 0 ||
        hasSeenOnboarding ||
        (name != null && !isPlaceholderUserName(name));
    if (!hasAnything) return null;

    AppearanceMode appearance = AppearanceMode.automatic;
    appearance = AppearanceModeX.fromStorage(
      prefs.getString(_keyAppearanceMode),
      legacyDarkMode: prefs.getBool(_keyDarkMode),
    );

    Map<String, String> diffs = {};
    final diffRaw = prefs.getString(_keyTrailDifficulty);
    if (diffRaw != null && diffRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(diffRaw) as Map<String, dynamic>;
        diffs = decoded.map((k, v) => MapEntry(k, v.toString()));
      } catch (e, st) {
        quietError(e, st, 'progress:load-difficulty');
      }
    }

    Map<String, List<String>> clearedModes = {};
    final clearedRaw = prefs.getString(_keyClearedTrailModes);
    if (clearedRaw != null && clearedRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(clearedRaw) as Map<String, dynamic>;
        clearedModes = decoded.map(
          (k, v) => MapEntry(k, [
            for (final e in (v as List? ?? const [])) e.toString(),
          ]),
        );
      } catch (e, st) {
        quietError(e, st, 'progress:load-cleared-modes');
      }
    }

    Map<String, int> memScores = {};
    final memRaw = prefs.getString(_keyMemoryScores);
    if (memRaw != null && memRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(memRaw) as Map<String, dynamic>;
        memScores = decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
      } catch (e, st) {
        quietError(e, st, 'progress:load-memory');
      }
    }

    Map<String, String> reflections = {};
    final reflRaw = prefs.getString(_keyReflections);
    if (reflRaw != null && reflRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(reflRaw) as Map<String, dynamic>;
        reflections = decoded.map((k, v) => MapEntry(k, v.toString()));
      } catch (e, st) {
        quietError(e, st, 'progress:load-reflections');
      }
    }

    return {
      'version': 2,
      'userName': name ?? 'Aprendiz',
      'xp': steps,
      'steps': steps,
      'streak': streak,
      'lastPlayedDate': prefs.getString(_keyLastPlayed),
      'completedMissions': completed,
      'missionsToday': prefs.getInt(_keyMissionsToday) ?? 0,
      'hasSeenOnboarding': hasSeenOnboarding,
      'weeklyXp': prefs.getInt(_keyWeeklySteps) ?? 0,
      'weeklySteps': prefs.getInt(_keyWeeklySteps) ?? 0,
      'lastWeekXp': prefs.getInt(_keyLastWeekSteps) ?? 0,
      'lastWeekSteps': prefs.getInt(_keyLastWeekSteps) ?? 0,
      'lastWeekKey': prefs.getString(_keyLastWeekKey),
      'weeklyWeek': prefs.getString(_keyWeeklyWeek),
      'monthlySteps': prefs.getInt(_keyMonthlySteps) ?? 0,
      'monthlyMonth': prefs.getString(_keyMonthlyMonth),
      'streakFreezeAvailable': prefs.getBool(_keyStreakFreeze) ?? true,
      'streakFreezeWeek': prefs.getString(_keyFreezeWeek),
      'claimedChests':
          prefs.getStringList(_keyClaimedChests) ?? const <String>[],
      'readBibleChapters':
          prefs.getStringList(_keyReadBibleChapters) ?? const <String>[],
      'bibleBookmarks':
          prefs.getStringList(_keyBibleBookmarks) ?? const <String>[],
      'sharedVerses': prefs.getStringList(_keySharedVerses) ?? const <String>[],
      'lifeChallengesDone':
          prefs.getStringList(_keyLifeChallengesDone) ?? const <String>[],
      'memoryScores': memScores,
      'memoryMastered':
          prefs.getStringList(_keyMemoryMastered) ?? const <String>[],
      'usedQuestionIds':
          prefs.getStringList(_keyUsedQuestions) ?? const <String>[],
      'mistakeQuestionIds':
          prefs.getStringList(_keyMistakeIds) ?? const <String>[],
      'playDates': prefs.getStringList(_keyPlayDates) ?? const <String>[],
      'trailDifficulties': diffs,
      'clearedTrailModes': clearedModes,
      'missionReflections': reflections,
      'settings': {
        'sound': prefs.getBool(_keySound) ?? true,
        'notifications': prefs.getBool(_keyNotifications) ?? true,
        'appearanceMode': appearance.storageKey,
        'bibleTranslationId':
            prefs.getString(_keyBibleTranslation) ??
            BibleService.defaultTranslationId,
        'fontScale':
            prefs.getDouble(_keyFontScale) ??
            prefs.getDouble(_keyBibleFontScale) ??
            1.0,
        if (prefs.containsKey(_keyBibleReadingNight))
          'bibleReadingNight': prefs.getBool(_keyBibleReadingNight),
      },
    };
  }

  /// Remove chaves de progresso locais (após migrar/hidratar da nuvem).
  /// Mantém gates de aparelho e preferências de UI (aparência, som, etc.).
  Future<void> clearLegacyLocalPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    const keys = [
      _keySteps,
      _keyStreak,
      _keyLastPlayed,
      _keyCompleted,
      _keyMissionsToday,
      _keyUserName,
      // settings (sound/notifications/appearance/…) ficam no aparelho
      _keyTrailDifficulty,
      _keyClearedTrailModes,
      _keyUsedQuestions,
      _keyMistakeIds,
      _keyPlayDates,
      _keyStreakFreeze,
      _keyFreezeWeek,
      _keyQuestDay,
      _keyQuestProgress,
      _keyQuestClaimed,
      _keyWeeklyWeek,
      _keyWeeklyProgress,
      _keyWeeklyClaimed,
      _keyClaimedChests,
      _keyReflections,
      _keyWeeklySteps,
      _keyLastWeekSteps,
      _keyLastWeekKey,
      _keyMonthlySteps,
      _keyMonthlyMonth,
      _keyReadBibleChapters,
      _keyBibleBookmarks,
      _keyLastBibleSpot,
      _keyMemoryScores,
      _keyMemoryMastered,
    ];
    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  /// Zera memória da sessão (logout) — não toca na nuvem.
  /// Limpa o gate local de onboarding (é por aparelho+conta na prática).
  Future<void> resetMemoryToDefaults() async {
    steps = 0;
    streak = 0;
    bestStreak = 0;
    lastPlayedDate = null;
    completedMissions = [];
    missionCompletedOn = {};
    sceneLastDoneOn = {};
    sceneLog = {};
    sceneHours = {};
    trailChosenAt = {};
    trailsLeftAt = {};
    leftMissionSlugs = [];
    trailChoicesSeedV = 0;
    postcardsOn = {};
    caravanPostcards = {};
    yearReviewOpenedOn = {};
    booksFinishedOn = {};
    postcardRefs = {};
    giftedTrails = {};
    answerCorrect = {};
    answerTotal = {};
    weekAnswerCorrect = {};
    weekAnswerTotal = {};
    trailAnswerCorrect = {};
    trailAnswerTotal = {};
    domainAnswerCorrect = {};
    domainAnswerTotal = {};
    weeklyReviewsDone = [];
    dailyReviewsDone = [];
    reviewSlotDays = [];
    missionsToday = 0;
    hasSeenOnboarding = false;
    userName = 'Aprendiz';
    _cloudReadyToPersist = false;
    _cancelPersist();
    _cacheUid = null;
    // A marca de "zerar" era da conta que saiu: com ela, a nuvem da próxima
    // conta (marca mais antiga) seria ignorada e o vazio gravado por cima.
    progressEpoch = 0;
    companionCodes = [];
    activeRoomCode = null;
    activeRoomCodeAt = 0;
    activeRoomFromCloud = false;
    firstOpenDate = null;
    firstLessonDate = null;
    firstLessonTrailSlug = null;
    firstOpenAtMs = null;
    settings = const AppSettings();
    trailDifficulties = {};
    pinnedTrailDifficulties = {};
    _sessionTrailDifficulties = {};
    _sessionReplayMissionSlugs = {};
    clearedTrailModes = {};
    sceneLayers = {};
    _sceneLayerPicks = {};
    seasonWalkDays = {};
    joinedWalks = [];
    usedQuestionIds = [];
    mistakeQuestionIds = [];
    mistakeAnswers = {};
    listEdits = {};
    playDates = [];
    frozenDates = [];
    repairedDates = [];
    heldDates = [];
    streakFreezeAvailable = true;
    streakFreezeWeek = null;
    weeklyWeek = null;
    claimedChests = [];
    dailyChestOpenedDay = null;
    dailyChestPity = 0;
    dailyChestCollectedIds = [];
    lastDailyChestRewardId = null;
    memoryRewardDay = null;
    replayPaidOn = null;
    missionReflections = {};
    readBibleChapters = [];
    bibleChapterReadOn = {};
    groupSealWeeks = [];
    bibleBookmarks = [];
    bibleNotes = {};
    lastBibleSpot = null;
    sharedVerses = [];
    sharedVerseCount = 0;
    lifeChallengesDone = [];
    perfectMissions = [];
    rankedScenes = [];
    borrowedMissions = [];
    trailClaimed = [];
    celebratedMedalIds = [];
    claimedReferralRewards = [];
    claimedCornerRewards = [];
    cornerDoubleWeek = null;
    cornerDoubleCount = 0;
    companionCordPaidDay = null;
    companionCordPaidCode = null;
    companionCordPaidDays = 0;
    medalCelebrationSeeded = false;
    vaultCompleteCelebratedIds = [];
    medalVaultCompleteCelebrated = false;
    bibleReadingPlan = BibleReadingPlan.inactive;
    guidedSampleDays = {};
    memoryScores = {};
    memoryMastered = [];
    weeklySteps = 0;
    weeklyScenes = 0;
    lastWeekSteps = 0;
    lastWeekScenes = 0;
    lastWeekKey = null;
    monthlySteps = 0;
    monthlyMonth = null;
    monthDayKey = null;
    monthDayStartSteps = 0;
    streakRepairAvailable = true;
    streakRepairMonth = null;
    streakRepairPending = false;
    brokenStreak = 0;
    streakRepairMissedDate = null;
    lastComebackShownDate = null;
    comebackBonusPending = false;
    notificationsPrompted = false;
    companionInviteOffered = false;
    strongTeachOffered = false;
    sceneGuideSeen = false;
    _sceneGuideResetPending = false;
    pendingOpenFirstScene = false;
    skipSceneIntroGuide = false;
    nextSceneTitle = null;
    nextSceneTease = null;
    lastInsight = null;
    lastEchoQuestion = null;
    lastBibleReadDate = null;
    lastFornalhaDay = null;
    fornalhaPaidDays = [];
    bibleBeforeMission = false;
    fornalhaMedal = false;
    desbravador = false;
    broughtCount = 0;
    lifetimeQuestionsCorrect = 0;
    lifetimeQuestionsAnswered = 0;
    daysAsCaravanLeader = 0;
    lastLeaderRankDay = null;
    // O setter também zera TrailProgress.lastPlayedMissionSlug (CTA da Home).
    lastMissionSlug = null;
    lastMissionCompletedDate = null;
    caravanProfilePrefs = const CaravanProfilePrefs();
    _pendingGeloTeach = false;
    _dropOrphanedWalkStats();
    final prefs = await SharedPreferences.getInstance();
    // A próxima conta neste aparelho também passa por esta mudança.
    await prefs.remove(_keyWalkScenesMoved);
    await prefs.remove(_keyHasSeenOnboarding);
    await prefs.remove(_keyFirstOpenDate);
    await prefs.remove(_keyDesbravador);
    await prefs.remove(_keyBroughtCount);
    await prefs.remove(_keyFirstLessonDate);
    await prefs.remove(_keyFirstLessonTrail);
    await prefs.remove(_keyFirstOpenAtMs);
    await prefs.remove(_keyNotificationsPrompted);
    await prefs.remove(_keyCompanionInviteOffered);
    await clearLocalCache();
    notifyListeners();
  }

  /// Zera as cenas do dia quando o calendário virou e ainda não houve passo hoje.
  void _ensureMissionsDay() {
    if (lastPlayedDate == _todayKey()) return;
    if (missionsToday == 0) return;
    missionsToday = 0;
  }

  void _ensureWeeklyWeek() {
    final week = _weekMondayKey();
    if (weeklyWeek == week) {
      _ensureStreakFreezeWeek();
      return;
    }
    if (weeklyWeek == null) {
      // Primeira atribuição (doc antigo / sessão nova): não zera passos
      // já carregados da nuvem ou ganhos nesta sessão.
      weeklyWeek = week;
    } else {
      // Virada real de semana civil.
      lastWeekSteps = weeklySteps;
      lastWeekScenes = weeklyScenes;
      lastWeekKey = weeklyWeek;
      weeklyWeek = week;
      weeklySteps = 0;
      weeklyScenes = 0;
    }
    _ensureStreakFreezeWeek();
  }

  /// 1 congelamento por semana civil (estilo Duolingo).
  void _ensureStreakFreezeWeek() {
    final week = _weekMondayKey();
    // Dia congelado nesta semana é a prova de consumo — mesmo se a nuvem
    // perdeu streakFreezeWeek e tentou devolver o gelo.
    if (_hasFrozenDateInCurrentWeek()) {
      streakFreezeAvailable = false;
      streakFreezeWeek = week;
      return;
    }
    if (streakFreezeAvailable) return;
    // Sem registro de consumo, ou consumo de outra semana → concede de novo.
    // Evita “Gelo usado” preso quando streakFreezeWeek veio null da nuvem.
    if (streakFreezeWeek == null || streakFreezeWeek != week) {
      streakFreezeAvailable = true;
    }
  }

  bool _hasFrozenDateInCurrentWeek() {
    if (frozenDates.isEmpty) return false;
    final monday = _weekMondayKey();
    final parts = monday.split('-');
    if (parts.length != 3) return false;
    final sunday = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]) + 6,
    ).toIso8601String().substring(0, 10);
    for (final day in frozenDates) {
      if (day.compareTo(monday) >= 0 && day.compareTo(sunday) <= 0) {
        return true;
      }
    }
    return false;
  }

  /// Cobre ontem com gelo ao virar o dia — não espera a próxima missão.
  /// Não conta como passo caminhado (o orbe da semana fica congelado).
  bool _applyPendingStreakFreeze() {
    _ensureStreakFreezeWeek();
    if (lastPlayedDate == null) return false;
    if (lastPlayedDate == _todayKey()) return false;
    if (!missedExactlyOneDay) return false;
    // Gelo não encadeia: se o último dia já foi coberto pelo gelo, uma
    // segunda falta seguida quebra (antes, gelo + gelo + reparo seguravam
    // três dias sem cena). Sequência de 1 dia não gasta o gelo da semana.
    if (frozenDates.contains(lastPlayedDate)) return false;
    if (streak < 2) return false;

    final gap = _yesterdayKey();
    // O gelo é da semana do dia que faltou: a falta de domingo, coberta na
    // segunda, gasta o gelo da semana que acabou (se ele ainda havia), não o
    // da semana nova.
    final gapDay = DateTime.parse(gap);
    final gapWeek = _weekMondayKey(gapDay);
    final thisWeek = _weekMondayKey();
    if (gapWeek == thisWeek) {
      if (!streakFreezeAvailable) return false;
      streakFreezeAvailable = false;
      streakFreezeWeek = thisWeek;
    } else {
      final gapSunday = addCivilDays(
        DateTime.parse(gapWeek),
        6,
      ).toIso8601String().substring(0, 10);
      final usedThen = frozenDates.any(
        (d) => d.compareTo(gapWeek) >= 0 && d.compareTo(gapSunday) <= 0,
      );
      if (usedThen) return false;
    }
    if (!frozenDates.contains(gap)) {
      frozenDates = [...frozenDates, gap];
      if (frozenDates.length > 30) {
        frozenDates = frozenDates.sublist(frozenDates.length - 30);
      }
    }
    // O gelo manteve a sequência até ontem; hoje ainda precisa caminhar.
    lastPlayedDate = gap;
    return true;
  }

  /// Dia que um aparelho cobriu com gelo antes de sincronizar, mas que
  /// foi jogado em outro aparelho: sai do gelo (o calendário mostra jogado)
  /// e, se era o gelo desta semana, ele volta. Roda a cada merge: a união
  /// das listas entre aparelhos traria o dia de volta, e o [playDates]
  /// (também unido) o tira de novo; todos chegam ao mesmo estado.
  void _unfreezePlayedDays() {
    if (frozenDates.isEmpty || playDates.isEmpty) return;
    final played = playDates.toSet();
    if (!frozenDates.any(played.contains)) return;
    frozenDates = [
      for (final d in frozenDates)
        if (!played.contains(d)) d,
    ];
    final week = _weekMondayKey();
    if (!_hasFrozenDateInCurrentWeek() && streakFreezeWeek == week) {
      streakFreezeAvailable = true;
      streakFreezeWeek = null;
    }
  }

  /// 1 reparo de sequência por mês civil.
  void _ensureStreakRepairMonth() {
    final month = _monthKey();
    if (streakRepairAvailable) return;
    if (streakRepairMonth == null || streakRepairMonth != month) {
      streakRepairAvailable = true;
    }
  }

  /// Faltou exatamente 1 dia civil (ontem sem passo, último jogo anteontem).
  bool get missedExactlyOneDay {
    if (lastPlayedDate == null) return false;
    return _dayAfterKey(lastPlayedDate!) == _yesterdayKey();
  }

  /// Dias civis desde a primeira abertura (0 = hoje). Sem data, 0:
  /// conta nova é o caso conservador para ofertas e gatilhos.
  int get accountAgeDays {
    final raw = firstOpenDate;
    if (raw == null || raw.isEmpty) return 0;
    final parts = raw.split('-');
    if (parts.length != 3) return 0;
    final first = DateTime(
      int.tryParse(parts[0]) ?? 0,
      int.tryParse(parts[1]) ?? 1,
      int.tryParse(parts[2]) ?? 1,
    );
    return civilDaysBetween(first, DateTime.now()).clamp(0, 9999);
  }

  /// Dias civis desde o último passo (0 = hoje).
  int get daysSinceLastPlayed {
    if (lastPlayedDate == null) return 999;
    final parts = lastPlayedDate!.split('-');
    if (parts.length != 3) return 999;
    final last = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    return civilDaysBetween(last, DateTime.now()).clamp(0, 999);
  }

  void _ensureMonthlyMonth() {
    final month = _monthKey();
    if (monthlyMonth == month) return;
    if (monthlyMonth == null) {
      // Primeira atribuição (doc antigo): não zera passos já carregados.
      monthlyMonth = month;
      return;
    }
    monthlyMonth = month;
    monthlySteps = 0;
  }

  /// Passos de estudo (cena nova concluída): somam no total, no mês e na
  /// semana — só eles contam no ranking da Caravana.
  ///
  /// [scene] false: passos de ranking que não são cena (Fornalha) — somam
  /// no mês e na semana sem contar cena.
  void _gainSceneSteps(int amount, {bool scene = true}) {
    _ensureWeeklyWeek();
    _ensureMonthlyMonth();
    final today = _todayKey();
    if (monthDayKey != today) {
      monthDayKey = today;
      monthDayStartSteps = monthlySteps;
    }
    steps += amount;
    monthlySteps += amount;
    weeklySteps += amount;
    if (scene) weeklyScenes += 1;
  }

  /// Primeiro dia em que o servidor conta prêmio de constância e revisar
  /// erros no ranking (functions/caravan.js `DAY_RULES_FROM`).
  static const dayRulesFrom = '2027-01-01';

  /// Prêmio de constância e revisar erros: no ranking só a partir de
  /// [dayRulesFrom] (antes, só na jornada), para o placar do app bater com
  /// o do servidor.
  void _gainDayRuleSteps(int amount) {
    if (_todayKey().compareTo(dayRulesFrom) >= 0) {
      _gainSceneSteps(amount, scene: false);
    } else {
      _gainSteps(amount);
    }
  }

  /// Passos de participação (missões, baús, bônus sociais, replay): somam
  /// só na jornada (total), nunca no ranking da Caravana.
  void _gainSteps(int amount) {
    steps += amount;
  }

  /// Bônus avulso (ex.: prêmio ao subir de nível). Não conta no ranking.
  Future<void> grantBonusSteps(int amount) async {
    _gainSteps(amount);
    await _save();
    notifyListeners();
  }

  /// Já fechou um baralho do Memorizar hoje (a Hoje recolhe a entrada).
  bool get memoryDeckDoneToday => memoryRewardDay == _todayKey();

  /// Prefixo dos versículos do Memorizar no `sceneLog` (ver caravan.js):
  /// "memory:YYYY-MM-DD:n" = { d, s, m (1 = ficou firme agora) }.
  static const memoryLogPrefix = 'memory:';

  /// Versículos do Memorizar pagos hoje e a soma dos passos deles.
  ({int verses, int steps}) _memoryPaidToday() {
    final today = _todayKey();
    var verses = 0;
    var steps = 0;
    for (final e in sceneLog.entries) {
      if (e.key.startsWith(memoryLogPrefix) && e.value['d'] == today) {
        verses++;
        steps += (e.value['s'] as num?)?.toInt() ?? 0;
      }
    }
    return (verses: verses, steps: steps);
  }

  /// Passos que o Memorizar ainda paga hoje: até [StepsRules.memoryPaidPerDay]
  /// nos primeiros [StepsRules.memoryVersesPerDay] versículos (caravan.js).
  int get memoryStepsLeftToday {
    final paid = _memoryPaidToday();
    if (paid.verses >= StepsRules.memoryVersesPerDay) return 0;
    return (StepsRules.memoryPaidPerDay - paid.steps).clamp(
      0,
      StepsRules.memoryPaidPerDay,
    );
  }

  /// Passos de um versículo: novo (nível 0 antes) ou revisão, firmou ou
  /// não; [firm] = chegou a firme agora pela primeira vez.
  static int memoryVerseSteps({
    required bool fresh,
    required bool passed,
    bool firm = false,
  }) =>
      (fresh
          ? (passed ? StepsRules.memoryPerNewPass : StepsRules.memoryPerNewTry)
          : (passed
                ? StepsRules.memoryPerReviewPass
                : StepsRules.memoryPerReviewTry)) +
      (firm ? StepsRules.memoryFirmBonus : 0);

  /// Entrada de cena no `sceneLog` (nem revisão nem Memorizar): só ela
  /// conta cena do dia, ritmo e constância.
  static bool _isSceneLogKey(String key) =>
      !key.startsWith(reviewLogPrefix) && !key.startsWith(memoryLogPrefix);

  /// Prefixo das sessões de revisar erros no `sceneLog` (ver caravan.js):
  /// "review:YYYY-MM-DD:n" = { d, c (acertos pagos), s }.
  static const reviewLogPrefix = 'review:';

  /// Chave nova do dia para revisão e Memorizar: a hora em ms. Contador
  /// (1, 2, …) repetia a chave entre dois aparelhos offline, e o servidor
  /// aceita cada chave uma vez só (o segundo aparelho pagava a mais).
  String _dayLogKey(String prefix, String today) {
    var ms = DateTime.now().millisecondsSinceEpoch;
    while (sceneLog.containsKey('$prefix$today:$ms')) {
      ms++;
    }
    return '$prefix$today:$ms';
  }

  /// Cena sintética de "Revisar erros" (PracticeScreen).
  static const practiceMistakesSlug = 'practice-mistakes';

  /// Multiplicador do modo da revisão em curso: média dos modos das trilhas
  /// das perguntas (a pergunta não guarda o modo; a trilha guarda).
  double _reviewMultiplier = 1;

  /// Chamada pela tela de revisar erros com as perguntas da sessão.
  void beginMistakeReview(Iterable<String> questionIds) {
    final ids = questionIds.toList();
    if (ids.isEmpty) {
      _reviewMultiplier = 1;
      return;
    }
    var sum = 0.0;
    for (final id in ids) {
      String? mode;
      for (final e in trailDifficulties.entries) {
        if (id.startsWith('${e.key}-')) {
          mode = e.value;
          break;
        }
      }
      sum += StepsRules.modeMultipliers[mode] ?? 1;
    }
    _reviewMultiplier = sum / ids.length;
  }

  /// Acertos de revisão já pagos hoje (sessões `review:` do `sceneLog`).
  int _reviewPaidToday() {
    final today = _todayKey();
    var n = 0;
    for (final e in sceneLog.entries) {
      if (e.key.startsWith(reviewLogPrefix) && e.value['d'] == today) {
        n += (e.value['c'] as num?)?.toInt() ?? 0;
      }
    }
    return n;
  }

  /// Acertos de revisão que ainda pagam hoje.
  int get reviewAnswersLeftToday =>
      (StepsRules.reviewPaidPerDay - _reviewPaidToday()).clamp(
        0,
        StepsRules.reviewPaidPerDay,
      );

  /// Passos de uma revisão com [correct] acertos, pelo limite de hoje.
  int reviewAward(int correct) {
    final paid = correct.clamp(0, reviewAnswersLeftToday);
    return (paid * StepsRules.reviewPerRight * _reviewMultiplier).round();
  }

  /// Máximo que a revisão ainda paga hoje (para "até +N passos").
  int get reviewMaxToday =>
      (reviewAnswersLeftToday * StepsRules.reviewPerRight * _reviewMultiplier)
          .round();

  static int _replayCount(String? v, String today) {
    if (v == null || !v.startsWith('$today:')) return 0;
    return int.tryParse(v.substring(today.length + 1)) ?? 0;
  }

  int _replaysPaidToday() => _replayCount(replayPaidOn, _todayKey());

  void _countReplayPaid() {
    final today = _todayKey();
    replayPaidOn = '$today:${_replayCount(replayPaidOn, today) + 1}';
  }

  /// Refeitas que ainda pagam hoje (35%).
  int get replaysLeftToday =>
      (StepsRules.replayPaidPerDay - _replaysPaidToday()).clamp(
        0,
        StepsRules.replayPaidPerDay,
      );

  /// Fim de um baralho do Memorizar (os passos já foram por versículo).
  Future<void> finishMemoryDeck() async {
    memoryRewardDay = _todayKey();
    await _save();
  }

  /// Concede o bônus de referral ao host uma única vez por [code] de companhia.
  /// Retorna `true` se concedeu agora (idempotente entre chamadas repetidas).
  Future<bool> claimReferralReward(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty || claimedReferralRewards.contains(normalized)) {
      return false;
    }
    claimedReferralRewards = [...claimedReferralRewards, normalized];
    _gainSteps(referralFirstMissionBonus);
    await _save();
    notifyListeners();
    return true;
  }

  /// Cordão da Companhia: paga na jornada o último dia juntos ainda não
  /// pago (o maior cordão, se houver mais de uma dupla) e os marcos que ele
  /// cruzou. O outro ganha o mesmo ao sincronizar. Null se nada novo.
  Future<CordPayout?> claimCompanionCord(
    Iterable<WalkCompanion> companions,
  ) async {
    WalkCompanion? best;
    for (final c in companions) {
      final day = c.lastSharedDate;
      if (c.awaitingPartner || c.sharedDays <= 0 || day == null) continue;
      if (companionCordPaidDay != null &&
          day.compareTo(companionCordPaidDay!) <= 0) {
        continue;
      }
      // Só o dia de hoje ou de ontem: cordão velho no doc não paga. A
      // mesma dupla já paga antes ainda recebe um dia que ficou para trás
      // (abriu o app dois dias depois do último dia juntos), até 7 dias.
      final recent = day == _todayKey() || day == _yesterdayKey();
      final sameCordLate =
          companionCordPaidCode == c.code &&
          day.compareTo(
                addCivilDays(
                  DateTime.now(),
                  -7,
                ).toIso8601String().substring(0, 10),
              ) >=
              0;
      if (!recent && !sameCordLate) continue;
      if (best == null || c.sharedDays > best.sharedDays) best = c;
    }
    if (best == null) return null;
    final days = best.sharedDays;
    final pay = CompanionCord.payout(
      day: days,
      paidDays: companionCordPaidCode == best.code
          ? companionCordPaidDays
          : null,
    );
    companionCordPaidDay = best.lastSharedDate;
    companionCordPaidCode = best.code;
    companionCordPaidDays = days;
    _gainSteps(pay.day + pay.milestone);
    await _save();
    notifyListeners();
    return CordPayout(days: days, day: pay.day, milestone: pay.milestone);
  }

  /// Ainda há dobro de cena no Desafio nesta semana ([week], segunda).
  bool cornerDoubleLeft([String? week]) {
    final w = week ?? cornerWeekStart();
    final used = cornerDoubleWeek == w ? cornerDoubleCount : 0;
    return used < cornerSceneDoublesPerWeek;
  }

  /// [cornerArrivalBonusSteps] na jornada ao fechar a cena do desafio (ou
  /// [amount]: o dobro da cena, ou a aposta da Fornalha — negativo tira).
  /// 1× por desafio. [usesDouble]: gasta o dobro da semana. O total nunca
  /// fica abaixo de zero; o ranking da Caravana não muda.
  Future<bool> claimCornerArrivalBonus(
    String cornerId, {
    int? amount,
    bool usesDouble = false,
  }) async {
    final id = cornerId.trim();
    if (id.isEmpty || claimedCornerRewards.contains(id)) return false;
    claimedCornerRewards = [...claimedCornerRewards, id];
    if (usesDouble) {
      final week = cornerWeekStart();
      cornerDoubleCount = cornerDoubleWeek == week ? cornerDoubleCount + 1 : 1;
      cornerDoubleWeek = week;
    }
    final delta = amount ?? cornerArrivalBonusSteps;
    if (delta >= 0) {
      _gainSteps(delta);
    } else {
      steps = (steps + delta).clamp(0, steps);
    }
    await _save();
    notifyListeners();
    return true;
  }

  /// Fornalha do dia terminada: conta como dia caminhado (sequência), sem
  /// passos e sem cena. Devolve `true` quando foi ela que marcou o dia.
  /// Passos de um dia da Fornalha ([daySteps], a conta do servidor em
  /// functions/fornalha.js): total e ranking da Caravana. Uma vez por dia
  /// ([day]); devolve os passos dados.
  Future<void> markFornalhaMedal() async {
    if (fornalhaMedal) return;
    fornalhaMedal = true;
    await _save();
    notifyListeners();
  }

  /// Fornalha de hoje jogada: o dia conta na sequência já, antes de a
  /// entrega subir (os passos esperam o servidor, [recordFornalhaDay]).
  Future<void> markFornalhaPlayed() async {
    final before = lastPlayedDate;
    final walkedBefore = walkedToday;
    _recordSession();
    if (lastPlayedDate == before && walkedToday == walkedBefore) return;
    await _save();
    notifyListeners();
  }

  ///
  /// [session] false: não marca hoje como dia caminhado (entrega de ontem
  /// que só subiu hoje: o dia de hoje não foi caminhado por ela).
  Future<int> recordFornalhaDay(
    String day,
    int daySteps, {
    bool medal = false,
    bool session = true,
  }) async {
    if (medal && !fornalhaMedal) {
      fornalhaMedal = true;
      await _save();
      notifyListeners();
    }
    if (!fornalhaDayPayable(day, lastFornalhaDay, fornalhaPaidDays)) {
      return 0;
    }
    if (lastFornalhaDay == null || day.compareTo(lastFornalhaDay!) > 0) {
      lastFornalhaDay = day;
    }
    fornalhaPaidDays = _keepPaidDays({...fornalhaPaidDays, day});
    final steps = daySteps.clamp(0, fornalhaMaxDaySteps);
    if (session) _recordSession();
    if (steps > 0) _gainSceneSteps(steps, scene: false);
    await _save();
    notifyListeners();
    return steps;
  }

  /// O dia [day] da Fornalha ainda paga? Depois do último pago, sempre;
  /// antes dele (entrega atrasada), só se a lista [paid] já cobre aquele
  /// trecho e o dia não está nela. Lista vazia (dados de antes dela): só
  /// depois do último, como era.
  @visibleForTesting
  static bool fornalhaDayPayable(String day, String? last, List<String> paid) {
    if (paid.contains(day)) return false;
    if (last == null || day.compareTo(last) > 0) return true;
    if (paid.isEmpty) return false;
    final oldest = paid.reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
    return day.compareTo(oldest) > 0;
  }

  static List<String> _keepPaidDays(Iterable<String> days) {
    final list = days.where((d) => d.length == 10).toSet().toList()..sort();
    return list.length > _fornalhaPaidKeep
        ? list.sublist(list.length - _fornalhaPaidKeep)
        : list;
  }

  /// Registra a leitura de um capítulo da Bíblia (missão diária "Palavra viva").
  /// [attentive] false (concluído rápido demais, sem ouvir): conta para a
  /// missão e o histórico, mas não para a leitura da semana do grupo.
  ///
  /// Com [bookChapters] (total de capítulos do livro), devolve `true` quando
  /// este capítulo fechou o livro inteiro (selo do livro concluído).
  Future<bool> recordBibleReading(
    String bookAbbrev,
    int chapter, {
    bool attentive = true,
    int? bookChapters,
  }) async {
    final key = bibleChapterKey(bookAbbrev, chapter);
    if (!readBibleChapters.contains(key)) {
      readBibleChapters = [...readBibleChapters, key];
    }
    final today = _todayKey();
    final readOn = {...bibleChapterReadOn};
    if (attentive && keepsReadDay(readOn[key], today)) {
      // Leitura de um mês que ainda não fechou fica nele (ver keepsReadDay).
    } else if (attentive) {
      readOn[key] = today;
    }
    if (readOn.length > bibleChapterReadOnCap) {
      final oldest = readOn.entries.toList()
        ..sort((a, b) => a.value.compareTo(b.value));
      for (final e in oldest.take(readOn.length - bibleChapterReadOnCap)) {
        readOn.remove(e.key);
      }
    }
    bibleChapterReadOn = readOn;
    lastBibleReadDate = today;
    await _save();
    notifyListeners();
    if (bookChapters != null &&
        !isBookFinished(bookAbbrev) &&
        allChaptersRead(bookAbbrev, bookChapters)) {
      return markBookFinished(bookAbbrev);
    }
    return false;
  }

  /// Releitura no dia 1: o capítulo guarda uma data só, e o mês anterior
  /// só fecha no dia 2 (Guardião, `month_close.js`). Trocar a data no dia 1
  /// tiraria o capítulo do mês que está fechando. Do dia 2 em diante a
  /// releitura passa para o mês novo.
  @visibleForTesting
  static bool keepsReadDay(String? previous, String today) {
    if (previous == null || previous.length < 10 || today.length < 10) {
      return false;
    }
    return today.endsWith('-01') &&
        previous.substring(0, 7) == _monthBefore(today.substring(0, 7));
  }

  static String _monthBefore(String month) {
    final y = int.parse(month.substring(0, 4));
    final m = int.parse(month.substring(5, 7));
    return m == 1 ? '${y - 1}-12' : '$y-${(m - 1).toString().padLeft(2, '0')}';
  }

  /// Guarda onde a leitura parou — a aba Bíblia abre o "Continuar" aqui.
  /// [notify] false: o leitor grava a cada capítulo sem acordar as abas;
  /// avisa uma vez ao fechar ([commitBibleSpot]).
  Future<void> setLastBibleSpot(
    String bookAbbrev,
    int chapter, {
    bool notify = true,
  }) async {
    final key = bibleChapterKey(bookAbbrev, chapter);
    if (lastBibleSpot == key) return;
    lastBibleSpot = key;
    if (!notify) _bibleSpotDirty = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastBibleSpot, key);
    if (notify) notifyListeners();
  }

  bool _bibleSpotDirty = false;

  /// Seguro no dispose de uma rota: notifica depois do frame atual.
  void commitBibleSpot() {
    if (!_bibleSpotDirty) return;
    _bibleSpotDirty = false;
    scheduleMicrotask(notifyListeners);
  }

  ({String abbrev, int chapter})? get lastBibleSpotParts {
    final parts = lastBibleSpot?.split(':');
    if (parts == null || parts.length != 2) return null;
    final chapter = int.tryParse(parts[1]);
    if (chapter == null) return null;
    return (abbrev: parts[0], chapter: chapter);
  }

  Future<void> setBibleSepia(bool value) async {
    if (bibleSepia == value) return;
    bibleSepia = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyBibleSepia, value);
    notifyListeners();
  }

  Future<void> setBibleStrongMarks(bool value) async {
    if (bibleStrongMarks == value) return;
    bibleStrongMarks = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyBibleStrongMarks, value);
    notifyListeners();
  }

  Future<void> setBibleBrowseOrder(BibleReadingOrder order) async {
    if (bibleBrowseOrder == order) return;
    bibleBrowseOrder = order;
    await _persistSettingsLocal();
    notifyListeners();
  }

  /// Marca a mudança do plano (ver [BibleReadingPlan.changedAt]). Sempre
  /// acima da marca anterior ([previousAt]; plano trocado inteiro perde a
  /// dele, quem chama passa).
  void _stampPlan([int? previousAt]) {
    bibleReadingPlan = bibleReadingPlan.copyWith(
      changedAt: nextStamp(previousAt ?? bibleReadingPlan.changedAt),
    );
  }

  Future<void> startBibleReadingPlan({
    required BibleReadingOrder order,
    required int minutesPerDay,
  }) async {
    final today = _todayKey();
    final seq = await BibleReadingPlanService.instance.buildSequence(order);
    final readKeys = readBibleChapters.toSet();
    final cursor = BibleReadingPlanService.instance.firstUnreadCursor(
      seq,
      readKeys,
    );
    final previousAt = bibleReadingPlan.changedAt;
    bibleReadingPlan = BibleReadingPlan(
      active: true,
      order: order,
      minutesPerDay: minutesPerDay.clamp(
        BibleReadingPlan.minMinutesPerDay,
        BibleReadingPlan.maxMinutesPerDay,
      ),
      cursor: cursor,
      lastCompletedDay: null,
      completedDays: 0,
      startedAt: today,
      reminderHour: bibleReadingPlan.reminderHour,
    );
    _stampPlan(previousAt);
    await _save();
    notifyListeners();
  }

  /// Plano guiado: começa no dia 1 — ou retoma de onde a amostra deste
  /// plano parou. Encerrar e recomeçar **não** renova os dias grátis:
  /// [guidedSampleDays] guarda quanto de cada plano já foi usado.
  /// Mantém o lembrete que já estava ligado.
  Future<void> startGuidedReadingPlan(String guidedId) async {
    final used = (guidedSampleDays[guidedId] ?? 0).clamp(0, 100000);
    final previousAt = bibleReadingPlan.changedAt;
    bibleReadingPlan = BibleReadingPlan(
      active: true,
      order: BibleReadingOrder.canonical,
      minutesPerDay: bibleReadingPlan.minutesPerDay,
      cursor: used,
      lastCompletedDay: null,
      completedDays: used,
      startedAt: _todayKey(),
      guidedId: guidedId,
      reminderHour: bibleReadingPlan.reminderHour,
    );
    _stampPlan(previousAt);
    await _save();
    notifyListeners();
  }

  /// Lembrete diário do plano (grátis). null desliga.
  Future<void> setBibleReadingReminder(int? hour) async {
    bibleReadingPlan = hour == null
        ? bibleReadingPlan.copyWith(clearReminder: true)
        : bibleReadingPlan.copyWith(reminderHour: hour.clamp(0, 23));
    _stampPlan();
    await _save();
    notifyListeners();
  }

  /// Avança o cursor do plano por cima de capítulos já lidos na Bíblia.
  /// No plano guiado o dia é fixo: nada é pulado.
  Future<int> syncBibleReadingPlanWithReadChapters() async {
    if (!bibleReadingPlan.active || bibleReadingPlan.isGuided) return 0;
    final seq = await BibleReadingPlanService.instance.buildSequence(
      bibleReadingPlan.order,
    );
    final next = BibleReadingPlanService.instance.firstUnreadCursor(
      seq,
      readBibleChapters.toSet(),
      from: bibleReadingPlan.cursor,
    );
    final skipped = next - bibleReadingPlan.cursor;
    if (skipped <= 0) return 0;
    bibleReadingPlan = bibleReadingPlan.copyWith(cursor: next);
    _stampPlan();
    await _save();
    notifyListeners();
    return skipped;
  }

  Future<void> updateBibleReadingPlanMinutes(int minutesPerDay) async {
    if (!bibleReadingPlan.active) return;
    bibleReadingPlan = bibleReadingPlan.copyWith(
      minutesPerDay: minutesPerDay.clamp(
        BibleReadingPlan.minMinutesPerDay,
        BibleReadingPlan.maxMinutesPerDay,
      ),
    );
    _stampPlan();
    await _save();
    notifyListeners();
  }

  /// Avança o cursor após concluir a porção do dia.
  Future<void> completeBibleReadingPortion({
    required int toCursor,
    required List<({String abbrev, int chapter})> chapters,
  }) async {
    if (!bibleReadingPlan.active) return;
    for (final c in chapters) {
      final key = bibleChapterKey(c.abbrev, c.chapter);
      if (!readBibleChapters.contains(key)) {
        readBibleChapters = [...readBibleChapters, key];
      }
    }
    final today = _todayKey();
    lastBibleReadDate = today;
    final already = bibleReadingPlan.lastCompletedDay == today;
    final history = bibleReadingPlan.history;
    bibleReadingPlan = bibleReadingPlan.copyWith(
      cursor: toCursor,
      lastCompletedDay: today,
      completedDays: already
          ? bibleReadingPlan.completedDays
          : bibleReadingPlan.completedDays + 1,
      history: history.contains(today)
          ? history
          : [
              ...history.skip(
                math.max(0, history.length + 1 - BibleReadingPlan.historyCap),
              ),
              today,
            ],
    );
    // Amostra por plano: quanto deste guiado já foi usado fica gravado
    // fora do plano ativo, para recomeçar não renovar os dias grátis.
    final guidedId = bibleReadingPlan.guidedId;
    if (guidedId != null &&
        bibleReadingPlan.completedDays > (guidedSampleDays[guidedId] ?? 0)) {
      guidedSampleDays = {
        ...guidedSampleDays,
        guidedId: bibleReadingPlan.completedDays,
      };
    }
    _stampPlan();
    await _save();
    notifyListeners();
  }

  /// Porquê do plano ativo: um dos motivos do catálogo e, se quiser, uma
  /// frase própria. [why] vazio apaga a frase.
  Future<void> setBibleReadingPlanWhy({String? motive, String? why}) async {
    if (!bibleReadingPlan.active) return;
    final note = why?.trim();
    bibleReadingPlan = bibleReadingPlan.copyWith(
      motive: motive,
      why: note == null || note.isEmpty
          ? null
          : note.substring(0, math.min(note.length, 120)),
      clearWhy: why != null && note!.isEmpty,
    );
    _stampPlan();
    await _save();
    notifyListeners();
  }

  Future<void> clearBibleReadingPlan() async {
    final previousAt = bibleReadingPlan.changedAt;
    bibleReadingPlan = BibleReadingPlan.inactive;
    _stampPlan(previousAt);
    await _save();
    notifyListeners();
  }

  static String bibleChapterKey(String bookAbbrev, int chapter) =>
      '${bookAbbrev.toLowerCase()}:$chapter';

  static String bibleBookmarkKey(String bookAbbrev, int chapter, int verse) =>
      '${bookAbbrev.toLowerCase()}:$chapter:$verse';

  bool hasReadBibleChapter(String bookAbbrev, int chapter) {
    _syncReadIndex();
    return _readIndexSet.contains(bibleChapterKey(bookAbbrev, chapter));
  }

  int readChaptersInBook(String bookAbbrev) {
    _syncReadIndex();
    return _readIndexPerBook[bookAbbrev.toLowerCase()] ?? 0;
  }

  // Índice de [readBibleChapters] para as grades/listas da Bíblia (que
  // perguntam por capítulo e por livro dezenas de vezes por build). A lista
  // é sempre trocada por outra ao mudar; refaz quando a referência ou o
  // tamanho mudam.
  List<String>? _readIndexSource;
  int _readIndexLength = -1;
  Set<String> _readIndexSet = const {};
  Map<String, int> _readIndexPerBook = const {};

  void _syncReadIndex() {
    final src = readBibleChapters;
    if (identical(src, _readIndexSource) && src.length == _readIndexLength) {
      return;
    }
    _readIndexSource = src;
    _readIndexLength = src.length;
    _readIndexSet = src.toSet();
    final perBook = <String, int>{};
    for (final k in src) {
      // Só "livro:capítulo" (exatamente um ':').
      final colon = k.indexOf(':');
      if (colon < 0 || k.indexOf(':', colon + 1) >= 0) continue;
      final book = k.substring(0, colon);
      perBook[book] = (perBook[book] ?? 0) + 1;
    }
    _readIndexPerBook = perBook;
  }

  bool isVerseBookmarked(String bookAbbrev, int chapter, int verse) =>
      bibleBookmarks.contains(bibleBookmarkKey(bookAbbrev, chapter, verse));

  Future<bool> toggleBibleBookmark(
    String bookAbbrev,
    int chapter,
    int verse,
  ) async {
    final key = bibleBookmarkKey(bookAbbrev, chapter, verse);
    if (bibleBookmarks.contains(key)) {
      bibleBookmarks = [
        for (final k in bibleBookmarks)
          if (k != key) k,
      ];
      _editList('bookmarks', key, added: false);
      await _save();
      notifyListeners();
      return false;
    }
    bibleBookmarks = [key, ...bibleBookmarks];
    _editList('bookmarks', key, added: true);
    await _save();
    notifyListeners();
    return true;
  }

  BibleNote? verseNote(String bookAbbrev, int chapter, int verse) {
    final note = bibleNotes[bibleBookmarkKey(bookAbbrev, chapter, verse)];
    return note == null || note.deleted ? null : note;
  }

  /// Grava (ou troca) a anotação; [tag] nulo e texto vazio apagam.
  Future<void> setVerseNote(
    String bookAbbrev,
    int chapter,
    int verse, {
    required BibleNoteTag? tag,
    required String text,
  }) async {
    final key = bibleBookmarkKey(bookAbbrev, chapter, verse);
    final trimmed = text.trim();
    if (tag == null && trimmed.isEmpty && bibleNotes[key] == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    // Lápide velha já cumpriu o papel (os aparelhos sincronizaram): sai,
    // para o doc privado não crescer sem fim.
    final keepTombsSince = now - listEditDays * 86400000;
    bibleNotes = {
      for (final e in bibleNotes.entries)
        if (!e.value.deleted || e.value.updatedAtMs >= keepTombsSince)
          e.key: e.value,
      key: BibleNote(
        tag: tag,
        text: tag == null ? '' : trimmed,
        updatedAtMs: now,
      ),
    };
    await _save();
    notifyListeners();
  }

  /// Anotações vivas, mais recentes primeiro.
  List<({String abbrev, int chapter, int verse, BibleNote note})> parseNotes() {
    final out = <({String abbrev, int chapter, int verse, BibleNote note})>[];
    for (final e in bibleNotes.entries) {
      if (e.value.deleted) continue;
      final parts = e.key.split(':');
      if (parts.length != 3) continue;
      final chapter = int.tryParse(parts[1]);
      final verse = int.tryParse(parts[2]);
      if (chapter == null || verse == null) continue;
      out.add((
        abbrev: parts[0],
        chapter: chapter,
        verse: verse,
        note: e.value,
      ));
    }
    out.sort((a, b) => b.note.updatedAtMs.compareTo(a.note.updatedAtMs));
    return out;
  }

  /// Por chave, a edição mais recente vence (lápides inclusive).
  static Map<String, BibleNote> _mergeBibleNotes(
    Map<String, BibleNote> local,
    dynamic cloud,
  ) {
    if (cloud is! Map) return local;
    final out = Map<String, BibleNote>.from(local);
    for (final e in cloud.entries) {
      final note = BibleNote.fromJson(e.value);
      if (note == null) continue;
      final key = e.key.toString();
      final mine = out[key];
      if (mine == null || note.updatedAtMs > mine.updatedAtMs) out[key] = note;
    }
    return out;
  }

  /// Favoritos recentes primeiro (já ordenados).
  List<({String abbrev, int chapter, int verse})> parseBookmarks() {
    final out = <({String abbrev, int chapter, int verse})>[];
    for (final k in bibleBookmarks) {
      final parts = k.split(':');
      if (parts.length != 3) continue;
      final chapter = int.tryParse(parts[1]);
      final verse = int.tryParse(parts[2]);
      if (chapter == null || verse == null) continue;
      out.add((abbrev: parts[0], chapter: chapter, verse: verse));
    }
    return out;
  }

  /// Registra um versículo compartilhado (ex.: "Lucas 1:1"). Mais recente primeiro.
  Future<void> recordSharedVerse(String reference) async {
    final ref = reference.trim();
    if (ref.isEmpty) return;
    sharedVerses = [
      ref,
      for (final r in sharedVerses)
        if (r.toLowerCase() != ref.toLowerCase()) r,
    ];
    if (sharedVerses.length > 24) {
      sharedVerses = sharedVerses.sublist(0, 24);
    }
    sharedVerseCount = sharedVerseCount + 1;
    await _save();
    notifyListeners();
  }

  bool didLifeChallenge(String missionSlug) =>
      lifeChallengesDone.contains(missionSlug);

  /// Check-in da prática IRL desta cena. Sem moeda / XP.
  Future<void> markLifeChallenge(String missionSlug) async {
    final slug = missionSlug.trim();
    if (slug.isEmpty || lifeChallengesDone.contains(slug)) return;
    lifeChallengesDone = [slug, ...lifeChallengesDone];
    if (lifeChallengesDone.length > 120) {
      lifeChallengesDone = lifeChallengesDone.sublist(0, 120);
    }
    await _save();
    notifyListeners();
  }

  int memoryScore(String id) => memoryScores[id] ?? 0;

  bool isMemoryMastered(String id) =>
      memoryMastered.contains(id) || memoryScore(id) >= 5;

  /// Data da próxima revisão de cada versículo, no mesmo mapa da nota
  /// (`memoryScores`, campo privado já sincronizado): chave `due:<id>`,
  /// valor = dia corrido ([MemoryLadder.dayNumber]). Mesclar pelo maior
  /// vale para os dois: nível mais alto e revisão mais adiante.
  static const _memoryDuePrefix = 'due:';

  /// Hora (ms) da última passada de cada verso (`at:<id>`): no merge entre
  /// aparelhos vale a passada mais nova, inteira (nível + revisão). O maior
  /// nível desfazia a revisão que escorregou em outro aparelho.
  static const _memoryAtPrefix = 'at:';

  /// Junta [memoryScores] de dois aparelhos: por verso, o lado com a
  /// passada mais nova (`at:`); lado sem hora (build antigo) perde para o
  /// que tem; nenhum com hora: o maior nível e a revisão mais longe.
  @visibleForTesting
  static Map<String, int> mergeMemoryScores(
    Map<String, int> local,
    Map<String, int> cloud,
  ) {
    final ids = <String>{
      for (final k in [...local.keys, ...cloud.keys])
        if (k.startsWith(_memoryDuePrefix))
          k.substring(_memoryDuePrefix.length)
        else if (k.startsWith(_memoryAtPrefix))
          k.substring(_memoryAtPrefix.length)
        else
          k,
    };
    final out = <String, int>{};
    for (final id in ids) {
      final due = '$_memoryDuePrefix$id';
      final at = '$_memoryAtPrefix$id';
      final la = local[at];
      final ca = cloud[at];
      Map<String, int>? winner;
      if (la != null && (ca == null || la >= ca)) {
        winner = local;
      } else if (ca != null) {
        winner = cloud;
      }
      if (winner != null) {
        for (final k in [id, due, at]) {
          final v = winner[k];
          if (v != null) out[k] = v;
        }
        continue;
      }
      for (final k in [id, due]) {
        final a = local[k];
        final b = cloud[k];
        if (a == null && b == null) continue;
        out[k] = math.max(a ?? b!, b ?? a!);
      }
    }
    return out;
  }

  int? memoryDueDay(String id) => memoryScores['$_memoryDuePrefix$id'];

  /// Já passou pela escada (ou tem nota do baralho antigo).
  bool memorySeen(String id) =>
      memoryScores.containsKey(id) ||
      memoryScores.containsKey('$_memoryDuePrefix$id');

  /// Visto e com a revisão vencida. Nota antiga sem data: vence já.
  bool isMemoryDue(String id, {required int today}) {
    if (!memorySeen(id)) return false;
    final due = memoryDueDay(id);
    return due == null || due <= today;
  }

  /// Fecha uma passada da escada: sobe ou desce o nível e marca a próxima
  /// revisão. Firme (nível 5) entra em [memoryMastered] e fica lá — é o
  /// "versos guardados" das medalhas e do ano.
  ///
  /// Paga o versículo (até o teto do dia) no ranking, como revisar erros, e
  /// segura a sequência. Devolve o nível novo e os passos pagos.
  Future<({int level, int steps})> recordMemoryLadder(
    String id, {
    required bool passed,
  }) async {
    final level = memoryScore(id);
    final next = MemoryLadder.nextLevel(level, passed: passed);
    final days = MemoryLadder.intervalDays(level, next, passed: passed);
    memoryScores = {
      ...memoryScores,
      id: next,
      '$_memoryDuePrefix$id': MemoryLadder.today() + days,
      '$_memoryAtPrefix$id': DateTime.now().millisecondsSinceEpoch,
    };
    final firm = next >= MemoryLadder.maxLevel && !memoryMastered.contains(id);
    if (firm) memoryMastered = [...memoryMastered, id];

    final pay = math.min(
      memoryVerseSteps(fresh: level == 0, passed: passed, firm: firm),
      memoryStepsLeftToday,
    );
    if (pay > 0) {
      final today = _todayKey();
      _gainDayRuleSteps(pay);
      sceneLog = _pruneSceneLog({
        ...sceneLog,
        _dayLogKey(memoryLogPrefix, today): {
          'd': today,
          's': pay,
          if (firm) 'm': 1,
        },
      });
    }
    // Memorizar segura a sequência, mas não é dia caminhado (não conta
    // cena, constância, Companhia, Cordão nem grupo).
    _holdStreakOnly();
    await _save();
    notifyListeners();
    return (level: next, steps: pay);
  }

  /// Persiste espelho local; a nuvem segue via listeners (MainShell / saveNow).
  bool _batching = false;
  Timer? _notifyTimer;
  bool _disposed = false;

  /// Junta os vários notify de uma ação (_save, o do chamador —
  /// muitas vezes separados por await) num só, no fim da fila de eventos.
  /// Cada notify reconstrói ~50 widgets que escutam o serviço inteiro.
  @override
  void notifyListeners() {
    if (_batching || _notifyTimer != null) return;
    _notifyTimer = Timer(Duration.zero, () {
      _notifyTimer = null;
      if (!_disposed) super.notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _notifyTimer?.cancel();
    super.dispose();
  }

  Future<void> _save({bool notify = true}) async {
    if (streak > bestStreak) bestStreak = streak;
    // Espelho local adiado: uma ação chama _save várias vezes; um só
    // jsonEncode depois do gesto. Pausa do app força o flush (MainShell).
    _schedulePersist();
    if (notify) notifyListeners();
  }

  /// Agrupa várias mutações num único [notifyListeners].
  Future<T> _batch<T>(Future<T> Function() fn) async {
    _batching = true;
    try {
      return await fn();
    } finally {
      _batching = false;
      notifyListeners();
    }
  }

  /// Segura a sequência de hoje sem marcar o dia como caminhado
  /// (Memorizar). Ver [heldDates].
  void _holdStreakOnly() {
    final today = _todayKey();
    if (lastPlayedDate == today) return;
    _recordSession();
    playDates = [
      for (final d in playDates)
        if (d != today) d,
    ];
    if (!heldDates.contains(today)) {
      heldDates = [...heldDates, today];
      if (heldDates.length > 30) {
        heldDates = heldDates.sublist(heldDates.length - 30);
      }
    }
  }

  /// [day] teve só o Memorizar: segura a sequência, não é passo caminhado.
  bool _heldOnly(String? day) =>
      day != null && heldDates.contains(day) && !playDates.contains(day);

  void _addPlayDate(String day) {
    if (playDates.contains(day)) return;
    playDates = [...playDates, day];
    if (playDates.length > maxPlayDates) {
      playDates = playDates.sublist(playDates.length - maxPlayDates);
    }
  }

  void _recordSession() {
    final today = _todayKey();
    if (lastPlayedDate == today) {
      // Dia que o Memorizar só segurou: agora caminhou de fato.
      if (_heldOnly(today)) _addPlayDate(today);
      return;
    }

    _ensureStreakFreezeWeek();
    _ensureStreakRepairMonth();
    _applyPendingStreakFreeze();

    if (lastPlayedDate == _yesterdayKey()) {
      streak = streak + 1;
      if (streak > streakRepairWindowDays) {
        streakRepairPending = false;
        brokenStreak = 0;
        streakRepairMissedDate = null;
      }
    } else if (lastPlayedDate != null &&
        missedExactlyOneDay &&
        // Dia anterior coberto pelo gelo: duas faltas seguidas, sem reparo.
        !frozenDates.contains(lastPlayedDate) &&
        streak >= minStreakForRepair &&
        streakRepairAvailable) {
      // Sem gelo: oferece reparo 1×/mês em vez de zerar na cara.
      brokenStreak = streak;
      streakRepairPending = true;
      streakRepairMissedDate = _yesterdayKey();
      streak = 1;
    } else {
      streak = 1;
      streakRepairPending = false;
      brokenStreak = 0;
      streakRepairMissedDate = null;
    }

    // Bônus de volta (+15) saiu em 2026-12-17: pagava por sumir. A
    // constância agora é paga pelo prêmio de constância.
    comebackBonusPending = false;

    lastPlayedDate = today;
    missionsToday = 0;
    _addPlayDate(today);
  }

  bool playedOnDate(DateTime date) {
    final key = date.toIso8601String().substring(0, 10);
    // Dia coberto pelo gelo não é passo caminhado. Dia que o Memorizar
    // segurou acende (é dia da sequência).
    if (frozenDates.contains(key)) return false;
    return playDates.contains(key) ||
        lastPlayedDate == key ||
        heldDates.contains(key);
  }

  bool wasFrozenOnDate(DateTime date) {
    final key = date.toIso8601String().substring(0, 10);
    return frozenDates.contains(key);
  }

  bool wasRepairedOnDate(DateTime date) {
    final key = date.toIso8601String().substring(0, 10);
    return repairedDates.contains(key);
  }

  /// O gelo cobriu ontem — o card congelado só vale para este buraco.
  bool get yesterdayWasFrozen {
    return wasFrozenOnDate(addCivilDays(DateTime.now(), -1));
  }

  /// De fato caminhou neste dia civil (não usa missionsToday residual de ontem).
  bool get walkedToday {
    _ensureMissionsDay();
    final today = _todayKey();
    return lastPlayedDate == today && !_heldOnly(today);
  }

  /// O dia está garantido: pelo menos uma cena nova hoje (sequência e
  /// prêmio de constância).
  bool get daySceneDone {
    _ensureMissionsDay();
    return walkedToday && missionsToday >= 1;
  }

  /// Hoje já chegou ao ritmo da pessoa: a Home e a festa passam a sugerir
  /// outros caminhos (a cena continua valendo cheio).
  bool get rhythmReached {
    _ensureMissionsDay();
    return walkedToday && missionsToday >= rhythm;
  }

  /// Sequência viva, mas ainda sem passo hoje — risco de quebrar à meia-noite.
  bool get isStreakAtRisk {
    if (streak <= 0) return false;
    if (walkedToday) return false;
    return lastPlayedDate == _yesterdayKey();
  }

  /// Janela do aviso no card da Home: só nas últimas horas do dia.
  static const streakWarnWindow = Duration(hours: 6);

  /// Risco que o card da Home mostra (pó + contagem). De manhã o card fica
  /// limpo: o aviso só vem nas últimas [streakWarnWindow] e só com sequência
  /// de 2+ dias — perder 1 dia não pede alarme.
  bool get isStreakAtRiskUrgent =>
      isStreakAtRisk && streak >= 2 && timeUntilStreakBreak <= streakWarnWindow;

  /// Tempo restante até a sequência quebrar (meia-noite local).
  Duration get timeUntilStreakBreak {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    return midnight.difference(now);
  }

  String get streakRiskCountdown {
    final d = timeUntilStreakBreak;
    if (d.isNegative) return '0min';
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h <= 0) return '${m}min';
    return '${h}h ${m.toString().padLeft(2, '0')}min';
  }

  /// Congelamento disponível nesta semana.
  /// Meta de sequência de agora: o compromisso escolhido até ser cumprido,
  /// depois o próximo marco ([StreakGoal]). É o que a tela mostra.
  int get streakGoalNow =>
      StreakGoal.current(base: settings.streakGoal, streak: streakNow);

  /// Sequência que a tela mostra: a gravada só vale se o último dia
  /// (caminhado ou coberto pelo gelo) foi hoje ou ontem. Quem sumiu vê 0
  /// até voltar; a gravada fica para a oferta de reparo da volta.
  int get streakNow {
    if (streak <= 0) return 0;
    final last = lastPlayedDate;
    if (last == _todayKey() || last == _yesterdayKey()) return streak;
    return 0;
  }

  bool get hasStreakFreeze {
    _ensureStreakFreezeWeek();
    return streakFreezeAvailable;
  }

  /// Último dia em que a pessoa caminhou de fato (o gelo move o
  /// [lastPlayedDate] para o dia coberto; o público mostra o dia real).
  String? get lastWalkedDate {
    final last = lastPlayedDate;
    if (last != null && !frozenDates.contains(last) && !_heldOnly(last)) {
      return last;
    }
    if (playDates.isEmpty) return _heldOnly(last) ? null : last;
    return playDates.reduce((a, b) => a.compareTo(b) >= 0 ? a : b);
  }

  /// O gelo da semana cobre de fato a próxima falta: há gelo, a sequência
  /// tem 2 dias ou mais e o último dia não foi ele mesmo coberto pelo gelo
  /// (gelo não encadeia). A tela só promete o gelo quando isto vale.
  bool get freezeWillCover =>
      hasStreakFreeze &&
      streakNow >= 2 &&
      !frozenDates.contains(lastPlayedDate);

  /// Só é “usado” se consumiu de fato nesta semana (protegeu 1 falta).
  bool get streakFreezeUsedThisWeek {
    _ensureStreakFreezeWeek();
    return !streakFreezeAvailable && streakFreezeWeek == _weekMondayKey();
  }

  /// Ausente por mais de um dia (a graça não funciona como streak).
  bool get isReturningAfterGap {
    if (lastPlayedDate == null) return false;
    final today = _todayKey();
    if (lastPlayedDate == today || lastPlayedDate == _yesterdayKey()) {
      return false;
    }
    return true;
  }

  /// Mostrar sheet de retorno (no máx. 1× por dia).
  bool get shouldShowComeback {
    if (!isReturningAfterGap) return false;
    return lastComebackShownDate != _todayKey();
  }

  /// Oferta de reparo ativa após a missão que “reiniciou” a sequência —
  /// vale enquanto a nova sequência segue viva, por até
  /// [streakRepairWindowDays] dias; cair de novo encerra a oferta.
  bool get showStreakRepairOffer =>
      streakRepairPending &&
      brokenStreak >= minStreakForRepair &&
      streak <= streakRepairWindowDays &&
      (lastPlayedDate == _todayKey() || lastPlayedDate == _yesterdayKey());

  /// Sequência depois do reparo: a quebrada + os dias desde o recomeço.
  int get streakRepairRestored => brokenStreak + (streak < 1 ? 1 : streak);

  /// O dia que ficou em branco: o gravado na quebra; sem ele (legado),
  /// véspera do recomeço (a cena mais recente menos os dias caminhados).
  DateTime? get streakRepairMissedDay {
    final recorded = streakRepairMissedDate;
    final saved = recorded == null ? null : DateTime.tryParse(recorded);
    if (saved != null) return saved;
    final key = lastPlayedDate;
    if (key == null) return null;
    final d = DateTime.tryParse(key);
    return d == null ? null : addCivilDays(d, -(streak < 1 ? 1 : streak));
  }

  /// Marca o retorno como visto.
  Future<void> acknowledgeComeback() async {
    lastComebackShownDate = _todayKey();
    await _save();
  }

  /// Restaura a sequência quebrada (+ os dias desde o recomeço). Consome o
  /// reparo do mês. Vale antes ou depois da cena de hoje.
  Future<bool> claimStreakRepair() async {
    _ensureStreakRepairMonth();
    if (!showStreakRepairOffer) return false;
    final missed = streakRepairMissedDay;
    if (missed != null) {
      final key = missed.toIso8601String().substring(0, 10);
      if (!repairedDates.contains(key)) {
        repairedDates = [...repairedDates, key];
        if (repairedDates.length > 12) {
          repairedDates = repairedDates.sublist(repairedDates.length - 12);
        }
      }
    }
    streak = streakRepairRestored;
    streakRepairPending = false;
    streakRepairAvailable = false;
    streakRepairMonth = _monthKey();
    brokenStreak = 0;
    streakRepairMissedDate = null;
    await _save();
    return true;
  }

  Future<void> dismissStreakRepair() async {
    if (!streakRepairPending) return;
    streakRepairPending = false;
    brokenStreak = 0;
    streakRepairMissedDate = null;
    await _save();
  }

  Future<void> markNotificationsPrompted({required bool enabled}) async {
    notificationsPrompted = true;
    settings = settings.copyWith(notifications: enabled);
    await _persistSettingsLocal();
    await _save();
  }

  Future<void> markCompanionInviteOffered() async {
    if (companionInviteOffered) return;
    companionInviteOffered = true;
    await _persistSettingsLocal();
    await _save();
    notifyListeners();
  }

  /// Configurações: rever o guia do Anan na próxima cena.
  void requestSceneGuideReplay() {
    sceneGuideReplay = true;
    notifyListeners();
  }

  /// Guia do Anan na cena: visto ou pulado. Sobe para users/{uid}.
  Future<void> markSceneGuideSeen() async {
    sceneGuideReplay = false;
    if (sceneGuideSeen) return;
    sceneGuideSeen = true;
    await _persistSettingsLocal();
    await _save();
    notifyListeners();
  }

  Future<void> markStrongTeachOffered() async {
    if (strongTeachOffered) return;
    strongTeachOffered = true;
    await _persistSettingsLocal();
    await _save();
    notifyListeners();
  }

  /// Marca para a Home abrir a 1ª cena após onboarding (não persiste).
  /// [afterDemo]: a pessoa já fez a demonstração; a cena pula o guia de
  /// entrada.
  void requestOpenFirstScene({bool afterDemo = false}) {
    pendingOpenFirstScene = true;
    if (afterDemo) skipSceneIntroGuide = true;
    notifyListeners();
  }

  /// Lê e apaga [skipSceneIntroGuide].
  bool takeSkipSceneIntroGuide() {
    if (!skipSceneIntroGuide) return false;
    skipSceneIntroGuide = false;
    return true;
  }

  bool takePendingOpenFirstScene() {
    if (!pendingOpenFirstScene) return false;
    pendingOpenFirstScene = false;
    return true;
  }

  Future<void> setNextScene({
    required String title,
    required String tease,
    String? todayInsight,
    String? echoQuestion,
    bool saveInsight = false,
  }) async {
    final t = title.trim();
    final s = tease.trim();
    final insight = (todayInsight ?? '').trim();
    final echo = (echoQuestion ?? '').trim();
    if (t == (nextSceneTitle ?? '') &&
        s == (nextSceneTease ?? '') &&
        (!saveInsight ||
            (insight == (lastInsight ?? '') &&
                echo == (lastEchoQuestion ?? '')))) {
      return;
    }
    nextSceneTitle = t.isEmpty ? null : t;
    nextSceneTease = s.isEmpty ? null : s;
    if (saveInsight) {
      lastInsight = insight.isEmpty ? null : insight;
      lastEchoQuestion = echo.isEmpty ? null : echo;
    }
    final prefs = await SharedPreferences.getInstance();
    if (nextSceneTitle == null) {
      await prefs.remove(_keyNextSceneTitle);
    } else {
      await prefs.setString(_keyNextSceneTitle, nextSceneTitle!);
    }
    if (nextSceneTease == null) {
      await prefs.remove(_keyNextSceneTease);
    } else {
      await prefs.setString(_keyNextSceneTease, nextSceneTease!);
    }
    if (saveInsight) {
      if (lastInsight == null) {
        await prefs.remove(_keyLastInsight);
      } else {
        await prefs.setString(_keyLastInsight, lastInsight!);
      }
      if (lastEchoQuestion == null) {
        await prefs.remove(_keyLastEchoQuestion);
      } else {
        await prefs.setString(_keyLastEchoQuestion, lastEchoQuestion!);
      }
    }
    notifyListeners();
  }

  /// Limpa o Eco quando a pessoa entra na missão prometida.
  Future<void> clearEchoIfArrived(String missionTitle) async {
    final arrived = TomorrowHook.promisedArrived(
      promisedTitle: nextSceneTitle,
      currentTitle: missionTitle,
    );
    if (!arrived && (lastEchoQuestion ?? '').trim().isEmpty) return;
    if (!arrived) return;
    lastEchoQuestion = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLastEchoQuestion);
    notifyListeners();
  }

  /// Modo efetivo: sessão (se houver) ou o modo atual da trilha.
  /// Modo em uso por trilha: o desta sessão por cima do gravado.
  Map<String, String> get activeTrailModes => {
    ...trailDifficulties,
    for (final e in _sessionTrailDifficulties.entries)
      if (e.value.isNotEmpty) e.key: e.value,
  };

  /// Seu próximo passo › Aprofundar: grava e fixa o modo seguinte da trilha
  /// (as cenas recomeçam nele), por cima de uma troca só desta sessão.
  Future<void> deepenTrail(
    String trailSlug,
    String difficultyId, {
    required List<String> missionSlugs,
  }) async {
    _sessionTrailDifficulties = {..._sessionTrailDifficulties}
      ..remove(trailSlug);
    await setTrailDifficulty(
      trailSlug,
      difficultyId,
      missionSlugs: missionSlugs,
      pin: true,
    );
    // Sem modo gravado antes (ou já gravado pelo avanço automático), a
    // troca não zera: a trilha seguiria toda feita, sem cena para dar.
    final drop = missionSlugs.toSet();
    if (drop.isNotEmpty && drop.every(completedMissions.contains)) {
      completedMissions = [
        for (final s in completedMissions)
          if (!drop.contains(s)) s,
      ];
      await _save();
      notifyListeners();
    }
  }

  String? difficultyForTrail(String trailSlug) {
    final session = _sessionTrailDifficulties[trailSlug];
    if (session != null && session.isNotEmpty) return session;
    final stored = trailDifficulties[trailSlug];
    if (stored == null && clearedModesFor(trailSlug).isEmpty) return stored;
    return canonicalDifficultyId(trailSlug);
  }

  String? storedDifficultyForTrail(String trailSlug) =>
      trailDifficulties[trailSlug];

  bool hasSessionDifficulty(String trailSlug) =>
      _sessionTrailDifficulties.containsKey(trailSlug);

  /// Modo atual da trilha: o gravado, ou o próximo se aquele já foi selado.
  String canonicalDifficultyId(String trailSlug) {
    return TrailProgress.openDifficultyId(
          activeDifficultyId:
              trailDifficulties[trailSlug] ?? TrailDifficulty.semente.id,
          clearedModes: clearedModesFor(trailSlug),
        ) ??
        TrailDifficulty.semente.id;
  }

  bool hasDifficultyForTrail(String trailSlug) =>
      trailDifficulties.containsKey(trailSlug);

  /// Progresso visível na cena: replay de modo selado mostra a trilha limpa.
  List<String> completedMissionsForTrail({
    required String trailSlug,
    required List<String> missionSlugs,
  }) {
    if (_sessionReplayMissionSlugs.containsKey(trailSlug)) {
      return {...completedMissions, ...missionSlugs}.toList();
    }
    return completedMissions;
  }

  bool isSessionReplayMission(String slug) {
    for (final slugs in _sessionReplayMissionSlugs.values) {
      if (slugs.contains(slug)) return true;
    }
    return false;
  }

  /// Respostas mínimas em Observação antes de oferecer Compreensão de saída.
  static const placementMinAnswers = 40;

  /// Acerto de primeira mínimo em Observação para a oferta.
  static const placementMinRate = 0.9;

  /// Acerto de primeira em Observação, somando todos os gestos e trilhas.
  ({int correct, int total}) get observationAnswers {
    const prefix = 'semente.';
    var c = 0;
    var t = 0;
    for (final e in answerTotal.entries) {
      if (!e.key.startsWith(prefix)) continue;
      t += e.value;
      c += answerCorrect[e.key] ?? 0;
    }
    return (correct: c, total: t);
  }

  /// Leitor que já domina Observação: 40+ respostas com 90%+ de acerto de
  /// primeira. Numa trilha nova, Compreensão fica liberada de saída.
  bool get observationMastered {
    final a = observationAnswers;
    return a.total >= placementMinAnswers &&
        a.correct >= a.total * placementMinRate;
  }

  /// Compreensão liberada sem ter concluído Observação: trilha ainda sem
  /// modo escolhido (oferta na entrada) ou já gravada em Compreensão.
  /// Nunca libera no meio de uma trilha em Observação.
  bool _placementUnlocks(String trailSlug) {
    final stored = trailDifficulties[trailSlug];
    if (stored == TrailDifficulty.caminhada.id) return true;
    return stored == null && observationMastered;
  }

  /// Compreensão liberada pela oferta, não por Observação concluída.
  bool isPlacementOffer(String trailSlug) =>
      !hasClearedMode(trailSlug, TrailDifficulty.semente.id) &&
      !hasDifficultyForTrail(trailSlug) &&
      observationMastered;

  /// Semente sempre liberada. Demais modos exigem ter concluído o anterior.
  /// Exceção: Compreensão para quem domina Observação ([observationMastered]).
  bool isDifficultyUnlocked(String trailSlug, TrailDifficulty d) {
    if (CatalogAccess.openAllForTesting) return true;
    if (d == TrailDifficulty.semente) return true;
    if (d == TrailDifficulty.caminhada && _placementUnlocks(trailSlug)) {
      return true;
    }
    final prev = switch (d) {
      TrailDifficulty.caminhada => TrailDifficulty.semente,
      TrailDifficulty.profundezas => TrailDifficulty.caminhada,
      TrailDifficulty.semente => null,
    };
    return prev != null && hasClearedMode(trailSlug, prev.id);
  }

  List<TrailDifficulty> unlockedDifficulties(String trailSlug) => [
    for (final d in TrailDifficulty.values)
      if (isDifficultyUnlocked(trailSlug, d)) d,
  ];

  /// Troca o modo da trilha. Se já havia outro modo e [missionSlugs] for
  /// passado, zera o progresso desses passos — cada modo recomeça do início.
  ///
  /// [pin] = escolha explícita (picker). O auto-avanço não sobrescreve.
  Future<void> setTrailDifficulty(
    String trailSlug,
    String difficultyId, {
    List<String> missionSlugs = const [],
    bool pin = false,
  }) async {
    final d = TrailDifficulty.fromId(difficultyId) ?? TrailDifficulty.semente;
    if (!isDifficultyUnlocked(trailSlug, d)) return;
    final prev = trailDifficulties[trailSlug];
    trailDifficulties = {...trailDifficulties, trailSlug: difficultyId};
    if (pin) {
      pinnedTrailDifficulties = {
        ...pinnedTrailDifficulties,
        trailSlug: difficultyId,
      };
    }
    if (prev != null && prev != difficultyId && missionSlugs.isNotEmpty) {
      _swapTrailLayer(prev, difficultyId, missionSlugs);
    }
    await _save();
    notifyListeners();
  }

  /// Troca a camada visível da trilha sem perder nada: guarda as cenas
  /// feitas em [from] nas camadas de cada cena e traz de volta as que já
  /// foram feitas em [to].
  void _swapTrailLayer(String from, String to, List<String> missionSlugs) {
    for (final s in missionSlugs) {
      if (completedMissions.contains(s)) _addSceneLayer(s, from);
    }
    final scope = missionSlugs.toSet();
    completedMissions = [
      for (final s in completedMissions)
        if (!scope.contains(s)) s,
      for (final s in missionSlugs)
        if ((sceneLayers[s] ?? const []).contains(to)) s,
    ];
  }

  void _addSceneLayer(String missionSlug, String modeId) {
    final have = sceneLayers[missionSlug] ?? const <String>[];
    if (have.contains(modeId)) return;
    sceneLayers = {
      ...sceneLayers,
      missionSlug: [...have, modeId],
    };
  }

  /// Camadas já concluídas nesta cena, na ordem dos modos.
  /// Quanto a cena ainda pode render em [modeId], pela mesma regra de
  /// `completeMission`: camada já feita rende 35% (mín. 5) e não entra no
  /// ritmo; camada nova vale cheia.
  int sceneWorth(
    String trailSlug,
    String missionSlug,
    String modeId, {
    bool travessia = false,
  }) {
    final full = SceneScore.maxSteps(
      travessia ? SceneScore.travessiaQuestions : SceneScore.sceneQuestions,
      modeId,
    );
    if (layersForScene(trailSlug, missionSlug).contains(modeId)) {
      return SceneScore.replay(full);
    }
    return full;
  }

  /// Chave de ranking: "slug@modo" (ou só o slug, sem modo).
  static String _rankKey(String slug, String? mode) =>
      mode == null ? slug : '$slug@$mode';

  /// Cenas novas de hoje (cena nova ou camada nova). Refeita não entra.
  int _paidScenesToday() => _scenesOn(_todayKey());

  /// Cenas novas registradas no dia [day] (sem as sessões de revisão).
  int _scenesOn(String day) => sceneLog.entries
      .where((e) => _isSceneLogKey(e.key) && e.value['d'] == day)
      .length;

  /// Ritmo da pessoa: quantas cenas novas ela costuma fazer num dia (a
  /// mediana dos últimos [SceneScore.rhythmWindowDays] dias de jogo, sem
  /// hoje), entre 2 e 3. Ninguém escolhe e a tela não mostra o número: ele
  /// só diz quando sugerir outros caminhos.
  int get rhythm {
    final today = _todayKey();
    final perDay = <String, int>{};
    for (final e in sceneLog.entries) {
      if (!_isSceneLogKey(e.key)) continue;
      final d = e.value['d'];
      if (d is! String || d == today) continue;
      perDay[d] = (perDay[d] ?? 0) + 1;
    }
    final days = perDay.keys.toList()..sort();
    final recent = days.length > SceneScore.rhythmWindowDays
        ? days.sublist(days.length - SceneScore.rhythmWindowDays)
        : days;
    return SceneScore.rhythmOf([for (final d in recent) perDay[d]!]);
  }

  /// Cenas novas feitas hoje.
  int get scenesToday => _paidScenesToday();

  /// Dias seguidos com cena nova no mês, até hoje (inclusive, se hoje já
  /// teve). Mesma conta do servidor (caravan.js `constancyPrize`).
  /// Fornalha, leitura e refeita não entram.
  int sceneRunDays() {
    final today = _todayKey();
    final month = today.substring(0, 7);
    final days = {
      for (final e in sceneLog.entries)
        if (_isSceneLogKey(e.key) && e.value['d'] is String)
          e.value['d'] as String,
    };
    var run = 0;
    var day = today;
    while (day.startsWith(month) && days.contains(day)) {
      run++;
      day = addCivilDays(
        DateTime.parse(day),
        -1,
      ).toIso8601String().substring(0, 10);
    }
    return run;
  }

  /// Prêmio de constância da última cena (0 se não foi a primeira cena nova
  /// do dia) e os dias seguidos com cena que ele pagou: a festa mostra os
  /// dois.
  int lastConstancyPrize = 0;
  int lastConstancyRun = 0;

  /// Passos que a cena já rendeu em [modeId] (registro do ranking), ou null.
  int? sceneEarned(String missionSlug, String modeId) {
    final e = sceneLog['$missionSlug@$modeId'] ?? sceneLog[missionSlug];
    final v = e?['s'];
    return v is num ? v.round() : null;
  }

  List<String> layersForScene(String trailSlug, String missionSlug) {
    final have = <String>{
      ...?sceneLayers[missionSlug],
      ...clearedModesFor(trailSlug),
      if (completedMissions.contains(missionSlug))
        canonicalDifficultyId(trailSlug),
    };
    return [
      for (final d in TrailDifficulty.values)
        if (have.contains(d.id)) d.id,
    ];
  }

  /// A camada abre na cena quando a anterior foi feita nela (ou o modo já
  /// está aberto na trilha inteira).
  bool isSceneLayerOpen(
    String trailSlug,
    String missionSlug,
    TrailDifficulty d,
  ) {
    if (isDifficultyUnlocked(trailSlug, d)) return true;
    final prev = d.previous;
    return prev != null &&
        layersForScene(trailSlug, missionSlug).contains(prev.id);
  }

  /// Próxima camada aberta e ainda não feita nesta cena.
  TrailDifficulty? nextSceneLayer(String trailSlug, String missionSlug) {
    final done = layersForScene(trailSlug, missionSlug);
    for (final d in TrailDifficulty.values) {
      if (done.contains(d.id)) continue;
      return isSceneLayerOpen(trailSlug, missionSlug, d) ? d : null;
    }
    return null;
  }

  /// Folha da cena: joga esta cena numa camada (null = a da trilha).
  void pickSceneLayer(String missionSlug, String? modeId) {
    if (modeId == null) {
      if (_sceneLayerPicks.remove(missionSlug) == null) return;
      _sceneLayerPicks = {..._sceneLayerPicks};
    } else {
      _sceneLayerPicks = {..._sceneLayerPicks, missionSlug: modeId};
    }
    notifyListeners();
  }

  /// Camada escolhida na folha para esta cena, se houver.
  String? sceneLayerPick(String missionSlug) => _sceneLayerPicks[missionSlug];

  /// Modo desta cena: a camada escolhida na folha, senão o da trilha.
  String? difficultyForScene(String trailSlug, String? missionSlug) =>
      (missionSlug == null ? null : _sceneLayerPicks[missionSlug]) ??
      difficultyForTrail(trailSlug);

  /// Abandona a trilha: zera cenas, modos, baús, postais, celebrações de
  /// medalha/selo desta trilha e o modo gravado. Passos e sequência do app
  /// permanecem. [rankedScenes] fica: refazer a trilha não paga a Caravana
  /// de novo. Medalhas e selos de personagem são derivados do progresso —
  /// ao zerar as cenas, somem; limpar [celebratedMedalIds] evita que a
  /// celebração fique engolida se a pessoa refizer a trilha.
  Future<void> leaveTrail({
    required String trailSlug,
    required List<String> missionSlugs,
  }) async {
    final drop = missionSlugs.toSet();
    final leftAt = DateTime.now().toIso8601String();
    trailChosenAt = {...trailChosenAt}..remove(trailSlug);
    trailsLeftAt = {...trailsLeftAt, trailSlug: leftAt};
    leftMissionSlugs = {...leftMissionSlugs, ...drop}.toList();

    completedMissions = [
      for (final s in completedMissions)
        if (!drop.contains(s)) s,
    ];
    sceneLayers = {
      for (final e in sceneLayers.entries)
        if (!drop.contains(e.key)) e.key: e.value,
    };
    missionCompletedOn = {
      for (final e in missionCompletedOn.entries)
        if (!drop.contains(e.key)) e.key: e.value,
    };
    perfectMissions = [
      for (final s in perfectMissions)
        if (!drop.contains(s)) s,
    ];
    borrowedMissions = [
      for (final s in borrowedMissions)
        if (!drop.contains(s)) s,
    ];
    trailClaimed = [
      for (final s in trailClaimed)
        if (!drop.contains(s)) s,
    ];
    missionReflections = {
      for (final e in missionReflections.entries)
        if (!drop.contains(e.key)) e.key: e.value,
    };
    postcardsOn = {
      for (final e in postcardsOn.entries)
        if (!drop.contains(e.key)) e.key: e.value,
    };
    postcardRefs = {
      for (final e in postcardRefs.entries)
        if (!drop.contains(e.key)) e.key: e.value,
    };

    final chestIds = {for (final m in TrailMilestone.all) m.chestId(trailSlug)};
    claimedChests = [
      for (final id in claimedChests)
        if (!chestIds.contains(id)) id,
    ];

    final trailVault = PilgrimMedalCatalog.trailVaultId(trailSlug);
    final trailTrack = PilgrimMedalCatalog.trailTrackId(trailSlug);
    bool medalOfTrail(String id) =>
        id == trailVault ||
        id.startsWith('$trailVault:') ||
        id.startsWith('$trailTrack:');
    celebratedMedalIds = [
      for (final id in celebratedMedalIds)
        if (!medalOfTrail(id)) id,
    ];
    vaultCompleteCelebratedIds = [
      for (final id in vaultCompleteCelebratedIds)
        if (id != trailVault) id,
    ];

    clearedTrailModes = {...clearedTrailModes}..remove(trailSlug);
    trailDifficulties = {...trailDifficulties}..remove(trailSlug);
    pinnedTrailDifficulties = {...pinnedTrailDifficulties}..remove(trailSlug);
    _sessionTrailDifficulties = {..._sessionTrailDifficulties}
      ..remove(trailSlug);
    _sessionReplayMissionSlugs = {..._sessionReplayMissionSlugs}
      ..remove(trailSlug);

    trailAnswerCorrect = {...trailAnswerCorrect}..remove(trailSlug);
    trailAnswerTotal = {...trailAnswerTotal}..remove(trailSlug);

    if (lastMissionSlug != null && drop.contains(lastMissionSlug)) {
      lastMissionSlug = null;
    }

    await _save();
    notifyListeners();
  }

  /// Troca de modo só enquanto o app estiver aberto.
  /// Fecha o app → volta ao [canonicalDifficultyId]. Não zera o progresso gravado.
  void setSessionTrailDifficulty(
    String trailSlug,
    String difficultyId, {
    List<String> missionSlugs = const [],
  }) {
    final d = TrailDifficulty.fromId(difficultyId) ?? TrailDifficulty.semente;
    if (!isDifficultyUnlocked(trailSlug, d)) return;
    final canonical = canonicalDifficultyId(trailSlug);
    if (difficultyId == canonical) {
      _sessionTrailDifficulties = {..._sessionTrailDifficulties}
        ..remove(trailSlug);
      _sessionReplayMissionSlugs = {..._sessionReplayMissionSlugs}
        ..remove(trailSlug);
    } else {
      _sessionTrailDifficulties = {
        ..._sessionTrailDifficulties,
        trailSlug: difficultyId,
      };
      if (hasClearedMode(trailSlug, difficultyId) && missionSlugs.isNotEmpty) {
        _sessionReplayMissionSlugs = {
          ..._sessionReplayMissionSlugs,
          trailSlug: List<String>.from(missionSlugs),
        };
      } else {
        _sessionReplayMissionSlugs = {..._sessionReplayMissionSlugs}
          ..remove(trailSlug);
      }
    }
    notifyListeners();
  }

  /// Se o modo gravado já foi selado, avança para o próximo aberto.
  /// Observação concluída → Compreensão, com o progresso do novo modo zerado.
  /// Respeita troca de sessão (não sobrescreve enquanto o app está aberto).
  Future<bool> advancePastClearedMode(
    String trailSlug, {
    List<String> missionSlugs = const [],
  }) async {
    if (_sessionTrailDifficulties.containsKey(trailSlug)) return false;
    final stored = trailDifficulties[trailSlug] ?? TrailDifficulty.semente.id;
    final open = TrailProgress.openDifficultyId(
      activeDifficultyId: stored,
      clearedModes: clearedModesFor(trailSlug),
    );
    if (open == null || open == stored) return false;
    final next = TrailDifficulty.fromId(open);
    if (next == null || !isDifficultyUnlocked(trailSlug, next)) return false;
    await setTrailDifficulty(trailSlug, open, missionSlugs: missionSlugs);
    return true;
  }

  List<String> clearedModesFor(String trailSlug) =>
      List<String>.from(clearedTrailModes[trailSlug] ?? const []);

  bool hasClearedMode(String trailSlug, String difficultyId) =>
      clearedModesFor(trailSlug).contains(difficultyId);

  Future<void> markTrailModeCleared(
    String trailSlug,
    String difficultyId,
  ) async {
    final current = clearedModesFor(trailSlug);
    if (current.contains(difficultyId)) return;
    clearedTrailModes = {
      ...clearedTrailModes,
      trailSlug: [...current, difficultyId],
    };
    // Modo fechado: a trilha sai de Minhas trilhas. Aprofundar é escolher
    // de novo, no fim da fila.
    trailChosenAt = {...trailChosenAt}..remove(trailSlug);
    if (pinnedTrailDifficulties[trailSlug] == difficultyId) {
      pinnedTrailDifficulties = {...pinnedTrailDifficulties}..remove(trailSlug);
    }
    await _save();
    notifyListeners();
  }

  Future<void> markQuestionsUsed(List<String> ids) async {
    if (ids.isEmpty) return;
    final next = {...usedQuestionIds, ...ids}.toList();
    // Cap generoso: cobre várias trilhas × modos sem “esquecer” IDs cedo
    // e reintroduzir perguntas já vistas no meio do progresso.
    usedQuestionIds = next.length > 400
        ? next.sublist(next.length - 400)
        : next;
    await _save();
  }

  /// Livro de erros da sessão — não notifica a Home/IndexedStack no meio do ato.
  /// [answer] é o texto da marcação, para a página de erros.
  Future<void> recordMistake(String questionId, {String? answer}) async {
    final text = answer?.trim() ?? '';
    var changed = false;
    if (!mistakeQuestionIds.contains(questionId)) {
      mistakeQuestionIds = [...mistakeQuestionIds, questionId];
      if (mistakeQuestionIds.length > 80) {
        mistakeQuestionIds = mistakeQuestionIds.sublist(
          mistakeQuestionIds.length - 80,
        );
      }
      changed = true;
    }
    final kept = mistakeQuestionIds.toSet();
    if (mistakeAnswers.keys.any((id) => !kept.contains(id))) {
      mistakeAnswers = {
        for (final e in mistakeAnswers.entries)
          if (kept.contains(e.key)) e.key: e.value,
      };
      changed = true;
    }
    if (text.isNotEmpty && mistakeAnswers[questionId] != text) {
      mistakeAnswers = {...mistakeAnswers, questionId: text};
      changed = true;
    }
    if (changed) {
      _editList('mistakes', questionId, added: true);
      _schedulePersist();
    }
  }

  /// Acerto de primeira por modo e gesto — base de Minha caminhada.
  /// Com [trailSlug], alimenta também o acerto por trilha (domínio).
  void recordAnswer({
    required String mode,
    required String type,
    required bool correct,
    String? trailSlug,
  }) {
    final key = '$mode.$type';
    answerTotal = {...answerTotal, key: (answerTotal[key] ?? 0) + 1};
    if (correct) {
      answerCorrect = {...answerCorrect, key: (answerCorrect[key] ?? 0) + 1};
    }
    final wk = ReadingGrowth.key(ReadingGrowth.weekKey(DateTime.now()), mode);
    weekAnswerTotal = ReadingGrowth.prune({
      ...weekAnswerTotal,
      wk: (weekAnswerTotal[wk] ?? 0) + 1,
    });
    weekAnswerCorrect = ReadingGrowth.prune({
      ...weekAnswerCorrect,
      if (correct) wk: (weekAnswerCorrect[wk] ?? 0) + 1,
    });
    final trail = trailSlug?.trim() ?? '';
    if (trail.isNotEmpty) {
      trailAnswerTotal = {
        ...trailAnswerTotal,
        trail: (trailAnswerTotal[trail] ?? 0) + 1,
      };
      if (correct) {
        trailAnswerCorrect = {
          ...trailAnswerCorrect,
          trail: (trailAnswerCorrect[trail] ?? 0) + 1,
        };
      }
    }
    _schedulePersist();
  }

  /// Acerto de primeira no grupo canônico [group] (ver [domainAnswerCorrect]).
  void recordDomainAnswer({
    required String group,
    required String mode,
    required bool correct,
  }) {
    if (group.isEmpty || mode.isEmpty) return;
    final key = '$group.$mode';
    domainAnswerTotal = {
      ...domainAnswerTotal,
      key: (domainAnswerTotal[key] ?? 0) + 1,
    };
    if (correct) {
      domainAnswerCorrect = {
        ...domainAnswerCorrect,
        key: (domainAnswerCorrect[key] ?? 0) + 1,
      };
    }
    _schedulePersist();
  }

  /// Acerto (0–100) numa trilha, ou null se ainda não há respostas nela.
  int? trailAccuracyPercent(String trailSlug) {
    final total = trailAnswerTotal[trailSlug] ?? 0;
    if (total <= 0) return null;
    return (((trailAnswerCorrect[trailSlug] ?? 0) / total) * 100).round();
  }

  Future<void> clearMistake(String questionId) async {
    if (!mistakeQuestionIds.contains(questionId)) return;
    mistakeQuestionIds = mistakeQuestionIds
        .where((id) => id != questionId)
        .toList();
    if (mistakeAnswers.containsKey(questionId)) {
      mistakeAnswers = {...mistakeAnswers}..remove(questionId);
    }
    _editList('mistakes', questionId, added: false);
    _schedulePersist();
  }

  int get daysPlayedThisWeek {
    _ensureWeeklyWeek();
    final now = DateTime.now();
    final monday = addCivilDays(now, -(now.weekday - 1));
    var count = 0;
    for (var i = 0; i < 7; i++) {
      if (playedOnDate(addCivilDays(monday, i))) count++;
    }
    return count;
  }

  bool isChestClaimed(String chestId) => claimedChests.contains(chestId);

  Future<bool> claimChest(String chestId, int stepsReward) async {
    if (claimedChests.contains(chestId)) return false;
    claimedChests = [...claimedChests, chestId];
    _gainSteps(stepsReward);
    await _save();
    notifyListeners();
    return true;
  }

  /// Baú do Dia: liberado pela cena nova de hoje, 1 abertura por dia
  /// civil. Cosmético — nunca soma passos/XP, então não interfere no
  /// ranking nem disputa prestígio com o Cofre de medalhas.
  bool get dailyChestAvailable {
    final today = _todayKey();
    return lastMissionCompletedDate == today && dailyChestOpenedDay != today;
  }

  /// Sorteia e revela a recompensa do dia (piso garantido via pity).
  Future<PilgrimChestReward> openDailyChest() async {
    final result = PilgrimChestRoll.rollDaily(dailyChestPity);
    dailyChestOpenedDay = _todayKey();
    dailyChestPity = result.nextPity;
    lastDailyChestRewardId = result.reward.id;
    if (!dailyChestCollectedIds.contains(result.reward.id)) {
      dailyChestCollectedIds = [...dailyChestCollectedIds, result.reward.id];
    }
    await _save();
    notifyListeners();
    return result.reward;
  }

  /// Mesma regra de [completeMission]: a cena paga só 35% quando é
  /// refeita e não é uma camada nova escolhida na folha. A lição usa isso
  /// para mostrar os passos já com o desconto desde a primeira pergunta.
  bool paysReplayRate(
    String slug, {
    required bool isReplay,
    String? mode,
    String? seasonDay,
  }) {
    if (slug == practiceMistakesSlug) return false;
    // Dia da Caminhada ainda não pago: vale cheio, mesmo cena já feita.
    if (seasonDay != null &&
        !rankedScenes.contains(_rankKey(seasonDay, mode))) {
      return false;
    }
    // Cena já paga neste modo (trilha zerada e refeita): rende como refeita.
    if (!isReplay) {
      return !completedMissions.contains(slug) &&
          rankedScenes.contains(mode == null ? slug : '$slug@$mode');
    }
    final deeperLayer =
        mode != null &&
        _sceneLayerPicks[slug] == mode &&
        !rankedScenes.contains('$slug@$mode');
    return !deeperLayer;
  }

  /// Fração que a cena vai pagar agora, pela regra de [completeMission]:
  /// refeita 35%; senão cheia.
  double sceneRate(
    String slug, {
    required bool isReplay,
    String? mode,
    String? seasonDay,
  }) {
    if (slug == practiceMistakesSlug) return 1;
    if (paysReplayRate(
      slug,
      isReplay: isReplay,
      mode: mode,
      seasonDay: seasonDay,
    )) {
      return StepsRules.replayFactor;
    }
    return 1;
  }

  /// Passos que [completeMission] vai dar por [steps] cheios.
  int sceneAward(
    String slug,
    int steps, {
    required bool isReplay,
    String? mode,
    int correct = 0,
    String? seasonDay,
  }) {
    if (slug == practiceMistakesSlug) return reviewAward(correct);
    if (paysReplayRate(
      slug,
      isReplay: isReplay,
      mode: mode,
      seasonDay: seasonDay,
    )) {
      return replaysLeftToday == 0 ? 0 : SceneScore.replay(steps);
    }
    return steps <= 0 ? 0 : steps;
  }

  /// Retorna os passos efetivamente concedidos (já com fator de replay).
  ///
  /// [alsoComplete]: cenas com o mesmo banco de perguntas (trilha de entrada
  /// ↔ cena de origem). Ficam concluídas junto, sem passos nem quests — senão
  /// a pessoa reencontra as mesmas perguntas e ganha a cena duas vezes.
  ///
  /// [seasonDay]: registro do dia da Caminhada (Advento, Quaresma) quando a
  /// cena foi feita por dentro dela ([SeasonWalkCatalog.dayKeyFor]). Vale
  /// como cena nova uma vez por dia da campanha, mesmo já feita na trilha:
  /// paga cheio, conta no ritmo e no prêmio do dia, e sobe para o servidor
  /// com a chave do dia ("advento-2026:d02@modo"), que paga uma vez só.
  ///
  /// [outsideTrail]: cena aberta fora da própria trilha (Caminhada, grupo).
  /// Vai para [borrowedMissions], não para [completedMissions]: conta onde
  /// foi feita, não na trilha de origem. Na Caminhada a chave do dia paga;
  /// a da cena fica livre para quando ela for feita na trilha.
  Future<int> completeMission(
    String slug,
    int rewardSteps, {
    bool isReplay = false,
    int correct = 0,
    int total = 0,
    Iterable<String> alsoComplete = const [],
    String? mode,
    String? postcardRef,
    String? chooseTrail,
    bool layerDone = false,
    String? seasonDay,
    bool outsideTrail = false,
  }) async {
    var awarded = 0;
    // A camada conta mesmo em replay: reler a cena mais fundo é progresso.
    if (layerDone && mode != null) {
      _addSceneLayer(slug, mode);
      for (final s in alsoComplete) {
        _addSceneLayer(s, mode);
      }
    }
    final picked = _sceneLayerPicks[slug];
    // Camada nova escolhida na folha (ou no "Descer mais fundo"): é cena
    // nova para passos e Caravana. A chave slug@modo paga uma vez só —
    // aqui e no servidor (caravan.js) —, então reler não vira farm.
    final deeperLayer =
        layerDone &&
        mode != null &&
        picked == mode &&
        !rankedScenes.contains('$slug@$mode');
    if (picked != null) {
      _sceneLayerPicks = {..._sceneLayerPicks}..remove(slug);
    }
    // 1ª cena pela própria trilha (ou reserva na abertura): Minhas trilhas.
    if (!isReplay && chooseTrail != null && chooseTrail.isNotEmpty) {
      trailsLeftAt = {...trailsLeftAt}..remove(chooseTrail);
      if (!trailChosenAt.containsKey(chooseTrail)) {
        trailChosenAt = {
          ...trailChosenAt,
          chooseTrail: DateTime.now().toIso8601String(),
        };
      }
    }
    // Só a cena feita na própria trilha volta a contar nela: a de fora e as
    // ligadas ficam em [borrowedMissions] e não precisam sair da lápide.
    if (leftMissionSlugs.isNotEmpty && !outsideTrail) {
      final clear = {slug};
      leftMissionSlugs = [
        for (final s in leftMissionSlugs)
          if (!clear.contains(s)) s,
      ];
    }
    var ranked = false;
    var paidBefore = false;
    await _batch(() async {
      if (slug.startsWith(weeklyReviewSlugPrefix)) {
        final week = slug.substring(weeklyReviewSlugPrefix.length);
        if (!weeklyReviewsDone.contains(week)) {
          weeklyReviewsDone = [...weeklyReviewsDone, week];
        }
      }
      // Qualquer revisão concluída ocupa o dia: as outras ofertas de
      // revisão somem até amanhã (1 fluxo de revisão por dia).
      if (slug.startsWith(weeklyReviewSlugPrefix) ||
          slug.startsWith(dailyReviewSlugPrefix) ||
          slug.startsWith(seasonReviewSlugPrefix)) {
        _markReviewSlotToday();
      }
      if (slug.startsWith(dailyReviewSlugPrefix)) {
        final day = slug.substring(dailyReviewSlugPrefix.length);
        if (!dailyReviewsDone.contains(day)) {
          dailyReviewsDone = [...dailyReviewsDone, day]
            ..sort()
            ..removeRange(
              0,
              dailyReviewsDone.length > 14 ? dailyReviewsDone.length - 14 : 0,
            );
        }
      }
      final today = _todayKey();
      final alreadyToday = lastPlayedDate == today;
      final hadSceneToday = alreadyToday && _paidScenesToday() > 0;

      if (!isReplay) {
        if (isSessionReplayMission(slug) ||
            completedMissions.contains(slug) ||
            (outsideTrail && borrowedMissions.contains(slug))) {
          // Replay de modo selado (sessão), passo já limpo ou cena de fora
          // já feita por fora: não grava progresso.
          isReplay = true;
        } else {
          // Cenas ligadas (mesmo banco) ficam feitas por empréstimo: não
          // contam na trilha delas até serem jogadas lá.
          final linked = [
            for (final s in alsoComplete)
              if (s != slug && !completedMissions.contains(s)) s,
          ];
          final wasBorrowed = borrowedMissions.contains(slug);
          if (outsideTrail) {
            borrowedMissions = {...borrowedMissions, slug, ...linked}.toList();
          } else {
            completedMissions = [...completedMissions, slug];
            // Jogada na própria trilha deixa de ser empréstimo.
            borrowedMissions = {
              ...borrowedMissions.where((s) => s != slug),
              ...linked,
            }.toList();
            if (wasBorrowed && !trailClaimed.contains(slug)) {
              trailClaimed = [...trailClaimed, slug];
            }
          }
          missionCompletedOn = {
            for (final s in [slug, ...linked]) s: today,
            ...missionCompletedOn,
            // Feita antes fora: na trilha, ela conta a partir de hoje.
            if (!outsideTrail && wasBorrowed) slug: today,
          };
          if (postcardRef != null && !postcardsOn.containsKey(slug)) {
            postcardsOn = {...postcardsOn, slug: today};
            final ref = postcardRef.trim();
            if (ref.isNotEmpty) postcardRefs = {...postcardRefs, slug: ref};
          }
          // Mesma cena não paga duas vezes: a ligada fica marcada e rende
          // como refeita quando for jogada na trilha dela.
          for (final s in linked) {
            final key = mode == null ? s : '$s@$mode';
            if (!rankedScenes.contains(key)) {
              rankedScenes = [...rankedScenes, key];
            }
          }
          final rankKey = mode == null ? slug : '$slug@$mode';
          if (outsideTrail && seasonDay != null) {
            // Dia da Caminhada: paga pela chave do dia (abaixo). A da cena
            // fica livre, como quando a trilha vem antes do Advento.
          } else if (!rankedScenes.contains(rankKey)) {
            rankedScenes = [...rankedScenes, rankKey];
            ranked = true;
          } else {
            // Já pagou neste modo (trilha zerada e refeita): progresso
            // volta, passos só de refeita e fora do ritmo do dia.
            paidBefore = true;
          }
        }
      }

      if (deeperLayer && !ranked) {
        rankedScenes = [...rankedScenes, '$slug@$mode'];
        ranked = true;
      }
      // Dia da Caminhada: a chave do dia paga uma vez. Cena já feita na
      // trilha vira cena nova por ela; cena nova de qualquer jeito só
      // guarda a chave (refazer o dia não paga de novo).
      String? seasonRankKey;
      if (seasonDay != null) {
        final key = _rankKey(seasonDay, mode);
        if (!rankedScenes.contains(key)) {
          rankedScenes = [...rankedScenes, key];
          if (!ranked) {
            ranked = true;
            seasonRankKey = key;
          }
        }
      }
      final asReplay =
          seasonRankKey == null && ((isReplay && !deeperLayer) || paidBefore);
      final review = slug == practiceMistakesSlug;
      awarded = review
          ? reviewAward(correct)
          : asReplay
          ? SceneScore.replay(rewardSteps)
          : rewardSteps;
      if (!review && asReplay) {
        // Refeita: 35% nas [StepsRules.replayPaidPerDay] primeiras do dia.
        if (_replaysPaidToday() >= StepsRules.replayPaidPerDay) {
          awarded = 0;
        } else if (awarded > 0) {
          _countReplayPaid();
        }
      }
      // Replay e cena refeita num modo já pago rendem só na jornada — o
      // ranking mede cena nova, não repetição.
      if (ranked) {
        _gainSceneSteps(awarded);
        final rankKey = seasonRankKey ?? _rankKey(slug, mode);
        sceneLog = _pruneSceneLog({
          ...sceneLog,
          // v: 2 = conta nova da cena (functions/caravan.js usa só o teto
          // novo para esta entrada).
          // o = hora do fim (ordem do dia no servidor).
          rankKey: {
            'd': today,
            'c': correct,
            't': total,
            's': awarded,
            'v': 2,
            'o': DateTime.now().millisecondsSinceEpoch,
          },
        });
      } else if (review) {
        // Revisar erros: conta no ranking (12 acertos pagos por dia; o
        // servidor confere em caravan.js `judgeReview`).
        final paid = correct.clamp(0, reviewAnswersLeftToday);
        if (paid > 0) {
          _gainDayRuleSteps(awarded);
          sceneLog = _pruneSceneLog({
            ...sceneLog,
            _dayLogKey(reviewLogPrefix, today): {
              'd': today,
              'c': paid,
              's': awarded,
            },
          });
        }
      } else {
        _gainSteps(awarded);
      }

      // Ritmo do dia: só cena nova (ou camada nova) conta. Refeita e
      // revisões (revisar erros, revisão da semana/da Caminhada) seguram a
      // sequência, mas não contam cena.
      if (!alreadyToday) {
        _recordSession();
        missionsToday = ranked ? 1 : 0;
      } else {
        if (ranked) missionsToday = missionsToday + 1;
        if (!playDates.contains(today)) {
          playDates = [...playDates, today];
        }
      }

      // Prêmio de constância: na primeira cena nova do dia, 10 × dias
      // seguidos com cena no mês (sem teto, zera no dia 1). Conta no ranking.
      lastConstancyPrize = 0;
      if (ranked && !hadSceneToday) {
        lastConstancyRun = sceneRunDays();
        lastConstancyPrize = SceneScore.constancyPrize(lastConstancyRun);
        _gainDayRuleSteps(lastConstancyPrize);
      }

      // Revisões não contam como cena feita (estatística, baú do dia).
      // Camada nova de uma cena conta como cena nova.
      if (!isReplay || deeperLayer) {
        if (total > 0) {
          lifetimeQuestionsCorrect += correct;
          lifetimeQuestionsAnswered += total;
        }
        if (!bibleBeforeMission &&
            lastBibleReadDate == today &&
            lastMissionCompletedDate != today) {
          bibleBeforeMission = true;
        }
        lastMissionSlug = slug;
        lastMissionCompletedDate = today;
      }

      if (total > 0 && correct >= total && !perfectMissions.contains(slug)) {
        perfectMissions = [...perfectMissions, slug];
      }

      await _save();
    });
    // Espelho local imediato — não depende do save na nuvem.
    await persistLocalCache();
    return awarded;
  }

  List<String> walkDatesFor(String campaignId) =>
      List<String>.from(seasonWalkDays[campaignId] ?? const []);

  bool isWalkDateDone(String campaignId, String ymd) =>
      walkDatesFor(campaignId).contains(ymd);

  /// Está na Caminhada coletiva: entrou pelo convite ou já caminhou um dia.
  bool hasJoinedWalk(String campaignId) =>
      joinedWalks.contains(campaignId) || walkDatesFor(campaignId).isNotEmpty;

  Future<void> joinWalk(String campaignId) async {
    if (joinedWalks.contains(campaignId)) return;
    joinedWalks = [...joinedWalks, campaignId];
    await _save();
    notifyListeners();
  }

  /// Cena terminada (não falhada), primeira vez ou refeita: guarda o dia.
  Future<void> markSceneDone(Iterable<String> slugs) async {
    final today = _todayKey();
    sceneLastDoneOn = {...sceneLastDoneOn, for (final s in slugs) s: today};
    final now = DateTime.now();
    final hourKey = '${now.year}.${now.hour.toString().padLeft(2, '0')}';
    sceneHours = {...sceneHours, hourKey: (sceneHours[hourKey] ?? 0) + 1};
    await _save();
    notifyListeners();
  }

  Future<void> markWalkDate(String campaignId, String ymd) async {
    final cur = walkDatesFor(campaignId);
    if (cur.contains(ymd)) return;
    seasonWalkDays = {
      ...seasonWalkDays,
      campaignId: [...cur, ymd],
    };
    await _save();
    notifyListeners();
  }

  /// Conta um dia em 1º no ranking geral da caravana (máx. 1 por dia).
  Future<void> recordLeaderDay() async {
    final today = _todayKey();
    if (lastLeaderRankDay == today) return;
    daysAsCaravanLeader += 1;
    lastLeaderRankDay = today;
    await _save();
    notifyListeners();
  }

  Future<void> markMedalCelebrated(String medalId) async {
    final expanded = PilgrimMedalCatalog.expandCelebratedIds([medalId]);
    var changed = false;
    for (final id in expanded) {
      if (celebratedMedalIds.contains(id)) continue;
      celebratedMedalIds = [...celebratedMedalIds, id];
      changed = true;
    }
    if (!changed) return;
    await _save();
    notifyListeners();
  }

  /// Na 1ª abertura após o recurso, não celebra medalhas antigas em massa.
  Future<void> seedMedalCelebrationsIfNeeded({
    required Iterable<String> currentlyUnlockedIds,
  }) async {
    if (medalCelebrationSeeded) return;
    final migrated = PilgrimMedalCatalog.expandCelebratedIds([
      ...celebratedMedalIds.map(PilgrimMedalCatalog.migrateMedalId),
      ...currentlyUnlockedIds.map(PilgrimMedalCatalog.migrateMedalId),
    ]);
    celebratedMedalIds = migrated.toList();
    medalCelebrationSeeded = true;
    if (medalVaultCompleteCelebrated &&
        !vaultCompleteCelebratedIds.contains(
          PilgrimMedalCatalog.journeyVaultId,
        )) {
      vaultCompleteCelebratedIds = [
        ...vaultCompleteCelebratedIds,
        PilgrimMedalCatalog.journeyVaultId,
      ];
    }
    await _save();
    notifyListeners();
  }

  Future<void> markVaultCompleteCelebrated(String vaultId) async {
    if (vaultCompleteCelebratedIds.contains(vaultId)) return;
    vaultCompleteCelebratedIds = [...vaultCompleteCelebratedIds, vaultId];
    medalVaultCompleteCelebrated = vaultCompleteCelebratedIds.contains(
      PilgrimMedalCatalog.journeyVaultId,
    );
    await _save();
    notifyListeners();
  }

  Set<String> get celebratedVaultIds => vaultCompleteCelebratedIds.toSet();

  Future<void> updateCaravanProfilePrefs(CaravanProfilePrefs prefs) async {
    caravanProfilePrefs = prefs;
    await _save();
    notifyListeners();
  }

  Future<void> setHasSeenOnboarding(bool value) async {
    hasSeenOnboarding = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHasSeenOnboarding, value);
    await _save();
    notifyListeners();
  }

  /// Preenche [firstOpenDate] vazio com o dia (local) de [createdAt] ou hoje.
  /// Devolve true se mudou.
  bool ensureFirstOpenDate(DateTime? createdAt) {
    if (firstOpenDate != null && firstOpenDate!.isNotEmpty) return false;
    final at = (createdAt ?? DateTime.now()).toLocal();
    firstOpenDate = at.toIso8601String().substring(0, 10);
    firstOpenAtMs ??= at.millisecondsSinceEpoch;
    SharedPreferences.getInstance().then((prefs) {
      prefs.setString(_keyFirstOpenDate, firstOpenDate!);
      prefs.setInt(_keyFirstOpenAtMs, firstOpenAtMs!);
    });
    return true;
  }

  /// Garante coorte D0 (primeiro open) e devolve métricas para `retention_pulse`.
  Future<
    ({int daysSinceFirstOpen, int? daysSinceFirstLesson, String? cohortTrail})
  >
  ensureCohortAndPulse() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    var changed = false;
    if (firstOpenDate == null || firstOpenDate!.isEmpty) {
      firstOpenDate = prefs.getString(_keyFirstOpenDate) ?? today;
      firstOpenAtMs =
          prefs.getInt(_keyFirstOpenAtMs) ??
          DateTime.now().millisecondsSinceEpoch;
      changed = true;
    }
    if (firstLessonDate == null || firstLessonDate!.isEmpty) {
      firstLessonDate = prefs.getString(_keyFirstLessonDate);
      firstLessonTrailSlug = prefs.getString(_keyFirstLessonTrail);
    }
    await prefs.setString(_keyFirstOpenDate, firstOpenDate!);
    if (firstOpenAtMs != null) {
      await prefs.setInt(_keyFirstOpenAtMs, firstOpenAtMs!);
    }
    if (changed) await _save();
    return (
      daysSinceFirstOpen: _daysBetween(firstOpenDate!, today),
      daysSinceFirstLesson: firstLessonDate == null || firstLessonDate!.isEmpty
          ? null
          : _daysBetween(firstLessonDate!, today),
      cohortTrail: firstLessonTrailSlug,
    );
  }

  /// Marca a 1ª missão da conta. Retorna TTV em segundos se for a primeira.
  Future<int?> markFirstLessonIfNeeded({
    required String trailSlug,
    required String missionSlug,
  }) async {
    if (firstLessonDate != null && firstLessonDate!.isNotEmpty) return null;
    final today = _todayKey();
    firstLessonDate = today;
    firstLessonTrailSlug = trailSlug;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFirstLessonDate, today);
    await prefs.setString(_keyFirstLessonTrail, trailSlug);
    await _save();
    notifyListeners();
    final openMs = firstOpenAtMs ?? DateTime.now().millisecondsSinceEpoch;
    final ttv = ((DateTime.now().millisecondsSinceEpoch - openMs) / 1000)
        .round()
        .clamp(0, 86400);
    return ttv;
  }

  static int _daysBetween(String fromYmd, String toYmd) {
    DateTime parse(String s) {
      final p = s.split('-');
      return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
    }

    return civilDaysBetween(parse(fromYmd), parse(toYmd));
  }

  /// Snapshot completo para Firebase (fonte da verdade).
  Map<String, dynamic> toCloudMap() {
    return {
      'version': 2,
      'userName': userName,
      'xp': steps,
      'steps': steps,
      'streak': streak,
      'bestStreak': bestStreak,
      'lastPlayedDate': lastPlayedDate,
      'completedMissions': completedMissions,
      'missionsToday': missionsToday,
      'hasSeenOnboarding': hasSeenOnboarding,
      // Só o true sobe: um aparelho que ainda não viu nunca apaga o check.
      if (sceneGuideSeen)
        'sceneGuideSeen': true
      else if (_sceneGuideResetPending)
        'sceneGuideSeen': false,
      'weeklyXp': weeklySteps,
      'weeklySteps': weeklySteps,
      'weeklyScenes': weeklyScenes,
      'lastWeekXp': lastWeekSteps,
      'lastWeekSteps': lastWeekSteps,
      'lastWeekScenes': lastWeekScenes,
      'lastWeekKey': lastWeekKey,
      'weeklyWeek': weeklyWeek,
      'monthlySteps': monthlySteps,
      'monthlyMonth': monthlyMonth,
      'monthDayKey': monthDayKey,
      'monthDayStartSteps': monthDayStartSteps,
      'streakFreezeAvailable': streakFreezeAvailable,
      'streakFreezeWeek': streakFreezeWeek,
      'frozenDates': frozenDates,
      'repairedDates': repairedDates,
      'heldDates': heldDates,
      'streakRepairAvailable': streakRepairAvailable,
      'streakRepairMonth': streakRepairMonth,
      'streakRepairPending': streakRepairPending,
      'brokenStreak': brokenStreak,
      'streakRepairMissedDate': streakRepairMissedDate,
      'lastComebackShownDate': lastComebackShownDate,
      'comebackBonusPending': comebackBonusPending,
      'claimedChests': claimedChests,
      'dailyChestOpenedDay': dailyChestOpenedDay,
      'dailyChestPity': dailyChestPity,
      'dailyChestCollectedIds': dailyChestCollectedIds,
      'lastDailyChestRewardId': lastDailyChestRewardId,
      'memoryRewardDay': memoryRewardDay,
      'replayPaidOn': replayPaidOn,
      'readBibleChapters': readBibleChapters,
      'bibleChapterReadOn': bibleChapterReadOn,
      'groupSealWeeks': groupSealWeeks,
      'bibleBookmarks': bibleBookmarks,
      'bibleNotes': {
        for (final e in bibleNotes.entries) e.key: e.value.toJson(),
      },
      'sharedVerses': sharedVerses,
      'sharedVerseCount': sharedVerseCount,
      'lifeChallengesDone': lifeChallengesDone,
      'perfectMissions': perfectMissions,
      'rankedScenes': rankedScenes,
      'borrowedMissions': borrowedMissions,
      'trailClaimed': trailClaimed,
      'celebratedMedalIds': celebratedMedalIds,
      'medalCelebrationSeeded': medalCelebrationSeeded,
      'medalVaultCompleteCelebrated': medalVaultCompleteCelebrated,
      'vaultCompleteCelebratedIds': vaultCompleteCelebratedIds,
      'bibleReadingPlan': bibleReadingPlan.toMap(),
      'guidedSampleDays': guidedSampleDays,
      'memoryScores': memoryScores,
      'memoryMastered': memoryMastered,
      'usedQuestionIds': usedQuestionIds,
      'mistakeQuestionIds': mistakeQuestionIds,
      'mistakeAnswers': mistakeAnswers,
      'playDates': playDates,
      'trailDifficulties': trailDifficulties,
      'pinnedTrailDifficulties': pinnedTrailDifficulties,
      'clearedTrailModes': clearedTrailModes,
      'sceneLayers': sceneLayers,
      'seasonWalkDays': seasonWalkDays,
      'joinedWalks': joinedWalks,
      'missionReflections': missionReflections,
      'companionCodes': companionCodes,
      'activeRoomCode': activeRoomCode,
      'activeRoomCodeAt': activeRoomCodeAt,
      'claimedReferralRewards': claimedReferralRewards,
      'claimedCornerRewards': claimedCornerRewards,
      'cornerDoubleWeek': cornerDoubleWeek,
      'cornerDoubleCount': cornerDoubleCount,
      'companionCordPaidDay': companionCordPaidDay,
      'companionCordPaidCode': companionCordPaidCode,
      'companionCordPaidDays': companionCordPaidDays,
      'firstOpenDate': firstOpenDate,
      'firstLessonDate': firstLessonDate,
      'firstLessonTrailSlug': firstLessonTrailSlug,
      'firstOpenAtMs': firstOpenAtMs,
      'caravanProfilePrefs': caravanProfilePrefs.toMap(),
      'lifetimeQuestionsCorrect': lifetimeQuestionsCorrect,
      'lifetimeQuestionsAnswered': lifetimeQuestionsAnswered,
      'missionCompletedOn': missionCompletedOn,
      'sceneLastDoneOn': sceneLastDoneOn,
      'sceneLog': sceneLog,
      'sceneHours': sceneHours,
      'trailChosenAt': trailChosenAt,
      'trailsLeftAt': trailsLeftAt,
      'leftMissionSlugs': leftMissionSlugs,
      'progressEpoch': progressEpoch,
      'listEdits': listEdits,
      'trailChoicesSeedV': trailChoicesSeedV,
      'postcardsOn': postcardsOn,
      'caravanPostcards': caravanPostcards,
      'yearReviewOpenedOn': yearReviewOpenedOn,
      'booksFinishedOn': booksFinishedOn,
      'postcardRefs': postcardRefs,
      'giftedTrails': giftedTrails,
      'answerCorrect': answerCorrect,
      'answerTotal': answerTotal,
      'weekAnswerCorrect': weekAnswerCorrect,
      'weekAnswerTotal': weekAnswerTotal,
      'trailAnswerCorrect': trailAnswerCorrect,
      'trailAnswerTotal': trailAnswerTotal,
      'domainAnswerCorrect': domainAnswerCorrect,
      'domainAnswerTotal': domainAnswerTotal,
      'weeklyReviewsDone': weeklyReviewsDone,
      'dailyReviewsDone': dailyReviewsDone,
      'reviewSlotDays': reviewSlotDays,
      'lastMissionSlug': lastMissionSlug,
      'lastMissionCompletedDate': lastMissionCompletedDate,
      'lastBibleReadDate': lastBibleReadDate,
      'lastFornalhaDay': lastFornalhaDay,
      'fornalhaPaidDays': fornalhaPaidDays,
      'bibleBeforeMission': bibleBeforeMission,
      'fornalhaMedal': fornalhaMedal,
      'daysAsCaravanLeader': daysAsCaravanLeader,
      'lastLeaderRankDay': lastLeaderRankDay,
      'settings': {
        'sound': settings.sound,
        'notifications': settings.notifications,
        'streakGoal': settings.streakGoal,
        'reminderHour': settings.reminderHour,
        'appearanceMode': settings.appearanceMode.storageKey,
        'bibleTranslationId': settings.bibleTranslationId,
        'fontScale': settings.fontScale,
        'language': settings.language.storageKey,
        if (settings.bibleReadingNight != null)
          'bibleReadingNight': settings.bibleReadingNight,
        'portraitStyle': settings.portraitStyle.storageKey,
        // Sempre grava ('' = limpo): omitir a chave fazia o merge
        // devolver o motivo antigo; null some no Firestore.
        'intent': settings.intent?.storageKey ?? '',
        // '' = capa automática (a cena mais recente).
        'coverScene': settings.coverScene ?? '',
      },
    };
  }

  static String? _nonEmpty(String? v) {
    final t = v?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  static List<String> _asStringList(dynamic v) => [
    for (final e in (v as List? ?? const [])) e.toString(),
  ];

  static Map<String, int> _asIntMap(dynamic v) {
    if (v is! Map) return {};
    final out = <String, int>{};
    for (final entry in v.entries) {
      final val = entry.value;
      if (val is num) {
        out[entry.key.toString()] = val.toInt();
      } else if (val is String) {
        final parsed = int.tryParse(val);
        if (parsed != null) out[entry.key.toString()] = parsed;
      }
      // Ignora tipos inesperados (ex.: string de semana misturada no mapa).
    }
    return out;
  }

  static Map<String, Map<String, dynamic>> _asSceneLog(dynamic v) {
    if (v is! Map) return {};
    return {
      for (final e in v.entries)
        if (e.value is Map && (e.value as Map)['d'] is String)
          e.key.toString(): Map<String, dynamic>.from(e.value as Map),
    };
  }

  /// Tira as entradas mais velhas que [sceneLogKeepDays] (o servidor já
  /// registrou; no doc só pesariam).
  Map<String, Map<String, dynamic>> _pruneSceneLog(
    Map<String, Map<String, dynamic>> log,
  ) {
    final cutoff = addCivilDays(
      DateTime.now(),
      -sceneLogKeepDays,
    ).toIso8601String().substring(0, 10);
    return {
      for (final e in log.entries)
        if ((e.value['d'] as String).compareTo(cutoff) >= 0) e.key: e.value,
    };
  }

  static Map<String, String> _asStringMap(dynamic v) {
    if (v is! Map) return {};
    return {
      for (final e in v.entries)
        if (e.value != null) e.key.toString(): e.value.toString(),
    };
  }

  static Map<String, List<String>> _asStringListMap(dynamic v) {
    if (v is! Map) return {};
    final out = <String, List<String>>{};
    for (final e in v.entries) {
      final val = e.value;
      if (val is List) {
        out[e.key.toString()] = [for (final x in val) x.toString()];
      }
    }
    return out;
  }

  static Map<String, int> _mergeIntMapsMax(
    Map<String, int> local,
    Map<String, int> cloud,
  ) {
    if (cloud.isEmpty) return local;
    if (local.isEmpty) return cloud;
    final out = Map<String, int>.from(local);
    for (final e in cloud.entries) {
      final cur = out[e.key] ?? 0;
      if (e.value > cur) out[e.key] = e.value;
    }
    return out;
  }

  static List<String> _unionStringLists(List<String> a, List<String> b) {
    if (b.isEmpty) return a;
    if (a.isEmpty) return b;
    return {...a, ...b}.toList();
  }

  static final _dayKeyPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static final _monthKeyPattern = RegExp(r'^\d{4}-\d{2}$');

  static String? _validPeriodKey(String? key, {required bool month}) {
    if (key == null) return null;
    final pattern = month ? _monthKeyPattern : _dayKeyPattern;
    return pattern.hasMatch(key) ? key : null;
  }

  /// Merge entre aparelhos de contadores por período (dia/semana/mês):
  /// >0 a nuvem tem o período mais novo, <0 o local, 0 o mesmo período.
  /// Sem chave válida de um lado (doc antigo) conta como o mesmo período.
  static int comparePeriodKeys(
    String? local,
    String? cloud, {
    bool month = false,
  }) {
    final l = _validPeriodKey(local, month: month);
    final c = _validPeriodKey(cloud, month: month);
    if (l == null || c == null) return 0;
    return c.compareTo(l).sign;
  }

  /// Chave do período no empate: a válida, preferindo a da nuvem.
  static String? _tiePeriodKey(
    String? local,
    String? cloud, {
    bool month = false,
  }) =>
      _validPeriodKey(cloud, month: month) ??
      _validPeriodKey(local, month: month) ??
      cloud ??
      local;

  static int _maxInt(int a, int? b) => b != null && b > a ? b : a;

  /// Grupo ativo no merge: vale o lado com a marca mais nova — inclusive
  /// a saída (código vazio). Marcas iguais com marca (> 0): fica o local
  /// (o save deste aparelho é que leva a mudança). Sem marca dos dois
  /// lados (versão antiga): o código da nuvem, se houver, senão o local.
  /// [fromCloud]: a nuvem era estritamente mais nova antes do merge.
  static ({String? code, int at, bool fromCloud}) mergeActiveRoom({
    required String? local,
    required int localAt,
    required String? cloud,
    required int cloudAt,
  }) {
    String? clean(String? c) {
      final t = c?.trim().toUpperCase();
      return t == null || t.isEmpty ? null : t;
    }

    if (cloudAt > localAt) {
      return (code: clean(cloud), at: cloudAt, fromCloud: true);
    }
    if (localAt > cloudAt || localAt > 0) {
      return (code: clean(local), at: localAt, fromCloud: false);
    }
    return (code: clean(cloud) ?? clean(local), at: localAt, fromCloud: false);
  }

  /// Aplica documento da nuvem (v1 parcial ou v2 completo) na memória da sessão.
  Future<void> applyFromCloud(Map<String, dynamic> data) async {
    final cloudEpoch = (data['progressEpoch'] as num?)?.toInt() ?? 0;
    if (cloudEpoch < progressEpoch) {
      debugPrint('applyFromCloud: dado de antes do reset, ignorado');
      return;
    }
    if (cloudEpoch > progressEpoch) {
      // Outro aparelho zerou depois: este zera e fica com o que veio.
      await resetProgress(epoch: cloudEpoch);
    }
    // Lápides: cena ou trilha que este aparelho deixou não volta pela
    // nuvem (ela só some lá no próximo save). O que já estava aqui fica.
    final before = (
      completedOn: missionCompletedOn.keys.toSet(),
      lastDone: sceneLastDoneOn.keys.toSet(),
      postcards: postcardsOn.keys.toSet(),
      refs: postcardRefs.keys.toSet(),
      reflections: missionReflections.keys.toSet(),
      perfect: perfectMissions.toSet(),
      borrowed: borrowedMissions.toSet(),
      cleared: clearedTrailModes.keys.toSet(),
      difficulty: trailDifficulties.keys.toSet(),
      pinned: pinnedTrailDifficulties.keys.toSet(),
      answers: trailAnswerTotal.keys.toSet(),
    );
    await _applyFromCloudData(data);
    await _moveWalkScenesOutside();
    _splitBorrowed();
    final left = leftMissionSlugs.toSet();
    final leftTrails = trailsLeftAt.keys.toSet();
    if (left.isEmpty && leftTrails.isEmpty) return;
    Map<String, V> keep<V>(
      Map<String, V> m,
      Set<String> tomb,
      Set<String> had,
    ) => {
      for (final e in m.entries)
        if (!tomb.contains(e.key) || had.contains(e.key)) e.key: e.value,
    };
    List<String> keepList(List<String> l, Set<String> had) => [
      for (final s in l)
        if (!left.contains(s) || had.contains(s)) s,
    ];
    missionCompletedOn = keep(missionCompletedOn, left, before.completedOn);
    sceneLastDoneOn = keep(sceneLastDoneOn, left, before.lastDone);
    postcardsOn = keep(postcardsOn, left, before.postcards);
    postcardRefs = keep(postcardRefs, left, before.refs);
    missionReflections = keep(missionReflections, left, before.reflections);
    perfectMissions = keepList(perfectMissions, before.perfect);
    borrowedMissions = keepList(borrowedMissions, before.borrowed);
    clearedTrailModes = keep(clearedTrailModes, leftTrails, before.cleared);
    trailDifficulties = keep(trailDifficulties, leftTrails, before.difficulty);
    pinnedTrailDifficulties = keep(
      pinnedTrailDifficulties,
      leftTrails,
      before.pinned,
    );
    trailAnswerCorrect = keep(trailAnswerCorrect, leftTrails, before.answers);
    trailAnswerTotal = keep(trailAnswerTotal, leftTrails, before.answers);
  }

  /// Cena nas duas listas (cliente antigo punha a ligada em ambas; nuvem
  /// atrasada devolve a cena que saiu da trilha): o empréstimo vale e ela
  /// sai da trilha. Jogar a cena na trilha a tira do empréstimo.
  void _splitBorrowed() {
    if (borrowedMissions.isEmpty) return;
    final borrowed = borrowedMissions.toSet();
    if (!completedMissions.any(borrowed.contains)) return;
    completedMissions = [
      for (final s in completedMissions)
        if (!borrowed.contains(s)) s,
    ];
  }

  static const _keyWalkScenesMoved = 'walkScenesMovedOutside';

  /// Uma vez por aparelho: cena feita pela Caminhada antes da regra
  /// "conta só onde foi feita" (2026-12-18) sai da trilha de origem. Vale
  /// só para dia marcado na Caminhada, cena feita pela 1ª vez a partir
  /// daquele dia e trilha ainda não escolhida até então.
  Future<void> _moveWalkScenesOutside() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_keyWalkScenesMoved) ?? false) return;
    if (completedMissions.isEmpty) return;
    final now = DateTime.now();
    final move = <String>{};
    for (final year in [now.year - 1, now.year]) {
      final c = SeasonWalkCatalog.advent(LiturgicalCalendar.adventStart(year));
      final walked = walkDatesFor(c.id).toSet();
      if (walked.isEmpty) continue;
      for (final d in c.days) {
        final ymd = d.dateOn(c.start).toIso8601String().substring(0, 10);
        final first = missionCompletedOn[d.missionSlug];
        if (!walked.contains(ymd) ||
            trailClaimed.contains(d.missionSlug) ||
            first == null ||
            first.compareTo(ymd) < 0 ||
            !completedMissions.contains(d.missionSlug)) {
          continue;
        }
        final chosen = trailChosenAt[d.trailSlug];
        if (chosen != null && chosen.substring(0, 10).compareTo(first) <= 0) {
          continue;
        }
        move.add(d.missionSlug);
      }
    }
    if (move.isNotEmpty) {
      borrowedMissions = {...borrowedMissions, ...move}.toList();
      completedMissions = [
        for (final s in completedMissions)
          if (!move.contains(s)) s,
      ];
      debugPrint('walk scenes moved outside: ${move.join(', ')}');
      // Espelho local antes da marca: sem ele, fechar o app agora traria a
      // nuvem antiga de volta e a migração, já marcada, não rodaria mais.
      // Não roda de novo sem a marca: cena jogada depois na trilha sairia
      // dela outra vez.
      await persistLocalCache();
    }
    await prefs.setBool(_keyWalkScenesMoved, true);
  }

  Future<void> _applyFromCloudData(Map<String, dynamic> data) async {
    final version = (data['version'] as num?)?.toInt() ?? 1;

    // Marca do servidor: só liga. O cache local (sem o campo) não desliga.
    if (data['desbravador'] == true && !desbravador) {
      desbravador = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyDesbravador, true);
    }
    // Pessoas trazidas: o servidor só soma, então só sobe aqui.
    final brought = (data['broughtCount'] as num?)?.toInt() ?? 0;
    if (brought > broughtCount) {
      broughtCount = brought;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyBroughtCount, brought);
    }

    if (data.containsKey('xp') || data.containsKey('steps')) {
      final cloudSteps =
          (data['steps'] as num?)?.toInt() ?? (data['xp'] as num?)?.toInt();
      if (cloudSteps != null) {
        // Nunca regride passos locais se a nuvem veio atrasada/zerada.
        steps = cloudSteps > steps ? cloudSteps : steps;
      }
    }
    // Sequência, último passo, cenas do dia e oferta de reparo descrevem o
    // mesmo estado: vêm juntos do lado com o último passo mais novo. No
    // mesmo dia, a maior sequência (e o reparo desse lado). null/vazio na
    // nuvem não apaga.
    final cloudLastRaw = (data['lastPlayedDate'] as String?)?.trim();
    final cloudLast = (cloudLastRaw?.isEmpty ?? true) ? null : cloudLastRaw;
    final localLastRaw = lastPlayedDate?.trim();
    final localLast = (localLastRaw?.isEmpty ?? true) ? null : localLastRaw;
    final cloudStreak = (data['streak'] as num?)?.toInt();
    final cloudToday = (data['missionsToday'] as num?)?.toInt();
    final streakSide = cloudLast == null
        ? (localLast == null ? 0 : -1)
        : localLast == null
        ? 1
        : cloudLast.compareTo(localLast).sign;
    final takeCloudStreak =
        streakSide > 0 ||
        (streakSide == 0 && cloudStreak != null && cloudStreak >= streak);
    if (streakSide > 0) {
      lastPlayedDate = cloudLast;
      if (cloudStreak != null) streak = cloudStreak;
      if (cloudToday != null) missionsToday = cloudToday;
    } else if (streakSide == 0) {
      streak = _maxInt(streak, cloudStreak);
      missionsToday = _maxInt(missionsToday, cloudToday);
    }
    if (takeCloudStreak) {
      streakRepairPending =
          data['streakRepairPending'] as bool? ?? streakRepairPending;
      brokenStreak = (data['brokenStreak'] as num?)?.toInt() ?? brokenStreak;
      if (data.containsKey('streakRepairPending')) {
        streakRepairMissedDate = data['streakRepairMissedDate'] as String?;
      }
    }
    final cloudBest = (data['bestStreak'] as num?)?.toInt() ?? 0;
    bestStreak = [
      bestStreak,
      cloudBest,
      streak,
    ].reduce((a, b) => a > b ? a : b);
    if (data.containsKey('trailsLeftAt')) {
      final merged = Map<String, String>.from(trailsLeftAt);
      for (final e in _asStringMap(data['trailsLeftAt']).entries) {
        final cur = merged[e.key];
        if (cur == null || e.value.compareTo(cur) > 0) {
          merged[e.key] = e.value;
        }
      }
      trailsLeftAt = merged;
    }
    if (data.containsKey('leftMissionSlugs')) {
      leftMissionSlugs = {
        ...leftMissionSlugs,
        ..._asStringList(data['leftMissionSlugs']),
      }.toList();
    }
    if (data.containsKey('completedMissions')) {
      final cloudMissions = _asStringList(data['completedMissions']);
      final suppressed = leftMissionSlugs.toSet();
      final local = completedMissions.toSet();
      // Túmulo: a nuvem não devolve cena que o leave apagou, até refazer.
      final accepted = [
        for (final s in cloudMissions)
          if (!suppressed.contains(s) || local.contains(s)) s,
      ];
      if (accepted.isEmpty && completedMissions.isNotEmpty) {
        // mantém local
      } else if (completedMissions.isEmpty) {
        completedMissions = accepted;
      } else {
        completedMissions = {...completedMissions, ...accepted}.toList();
      }
    }
    if (data.containsKey('userName')) {
      final name = (data['userName'] as String?)?.trim();
      if (name != null && name.isNotEmpty) {
        // Placeholder na nuvem (race antiga) não apaga um nome real em memória.
        if (!isPlaceholderUserName(name) || isPlaceholderUserName(userName)) {
          userName = name;
        }
      }
    }
    // Contadores da semana valem com a sua semana: mesma semana, máximo;
    // senão, os contadores vêm junto com a semana mais nova.
    final localWeek = weeklyWeek;
    final localWeekSteps = weeklySteps;
    final localWeekScenes = weeklyScenes;
    final cloudWeekKey = data['weeklyWeek'] as String?;
    final weekSide = comparePeriodKeys(localWeek, cloudWeekKey);
    final cloudWeekly =
        (data['weeklySteps'] as num?)?.toInt() ??
        (data['weeklyXp'] as num?)?.toInt();
    final cloudWeekScenes = (data['weeklyScenes'] as num?)?.toInt();
    if (weekSide > 0) {
      weeklyWeek = cloudWeekKey;
      weeklySteps = cloudWeekly ?? 0;
      weeklyScenes = cloudWeekScenes ?? 0;
    } else if (weekSide == 0) {
      weeklySteps = _maxInt(weeklySteps, cloudWeekly);
      weeklyScenes = _maxInt(weeklyScenes, cloudWeekScenes);
      weeklyWeek = _tiePeriodKey(localWeek, cloudWeekKey);
    }
    if (data.containsKey('playDates')) {
      final cloudDates = _asStringList(data['playDates']);
      // União — evita perder dias locais se a nuvem veio atrasada/vazia.
      if (cloudDates.isEmpty && playDates.isNotEmpty) {
        // mantém local
      } else if (playDates.isEmpty) {
        playDates = cloudDates;
      } else {
        final merged = {...playDates, ...cloudDates}.toList()..sort();
        playDates = merged.length > maxPlayDates
            ? merged.sublist(merged.length - maxPlayDates)
            : merged;
      }
    }

    // Guia da cena: visto em qualquer aparelho vale para todos.
    if (data['sceneGuideSeen'] == true && !sceneGuideSeen) {
      sceneGuideSeen = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keySceneGuideSeen, true);
    }

    // Onboarding: qualquer versão. False + progresso = race antiga na splash
    // (save assíncrono gravava false depois do finish) — recupera.
    if (data.containsKey('hasSeenOnboarding')) {
      final cloudSeen = data['hasSeenOnboarding'] == true;
      if (cloudSeen) {
        hasSeenOnboarding = true;
      } else if (completedMissions.isNotEmpty || steps > 0) {
        hasSeenOnboarding = true;
      } else {
        hasSeenOnboarding = false;
      }
    } else if (!hasSeenOnboarding &&
        (completedMissions.isNotEmpty || steps > 0)) {
      hasSeenOnboarding = true;
    }

    if (version >= 2) {
      // Semana passada: mesma regra (a semana fechada mais nova vence).
      final cloudLastWeekKey = data['lastWeekKey'] as String?;
      final cloudLastWeekSteps =
          (data['lastWeekSteps'] as num?)?.toInt() ??
          (data['lastWeekXp'] as num?)?.toInt();
      final cloudLastWeekScenes = (data['lastWeekScenes'] as num?)?.toInt();
      final lastWeekSide = comparePeriodKeys(lastWeekKey, cloudLastWeekKey);
      if (lastWeekSide > 0) {
        lastWeekKey = cloudLastWeekKey;
        lastWeekSteps = cloudLastWeekSteps ?? 0;
        lastWeekScenes = cloudLastWeekScenes ?? 0;
      } else if (lastWeekSide == 0) {
        lastWeekSteps = _maxInt(lastWeekSteps, cloudLastWeekSteps);
        lastWeekScenes = _maxInt(lastWeekScenes, cloudLastWeekScenes);
        lastWeekKey = _tiePeriodKey(lastWeekKey, cloudLastWeekKey);
      }
      // A semana local ficou para trás e a nuvem já a fechou: o que este
      // aparelho caminhou nela entra na semana passada.
      if (weekSide > 0 && localWeek != null && localWeek == lastWeekKey) {
        lastWeekSteps = _maxInt(lastWeekSteps, localWeekSteps);
        lastWeekScenes = _maxInt(lastWeekScenes, localWeekScenes);
      }

      // Passos do mês valem com o seu mês (mesma regra da semana).
      final cloudMonthly = (data['monthlySteps'] as num?)?.toInt();
      final cloudMonth = data['monthlyMonth'] as String?;
      final monthSide = comparePeriodKeys(
        monthlyMonth,
        cloudMonth,
        month: true,
      );
      if (monthSide > 0) {
        monthlyMonth = cloudMonth;
        monthlySteps = cloudMonthly ?? 0;
      } else if (monthSide == 0) {
        monthlySteps = _maxInt(monthlySteps, cloudMonthly);
        monthlyMonth = _tiePeriodKey(monthlyMonth, cloudMonth, month: true);
      }
      // Âncora mais nova vence; no mesmo dia, a mais baixa (a do 1º passo).
      final cloudDay = data['monthDayKey'] as String?;
      final cloudDayStart = (data['monthDayStartSteps'] as num?)?.toInt();
      if (cloudDay != null && cloudDayStart != null) {
        final local = monthDayKey;
        if (local == null || cloudDay.compareTo(local) > 0) {
          monthDayKey = cloudDay;
          monthDayStartSteps = cloudDayStart;
        } else if (cloudDay == local && cloudDayStart < monthDayStartSteps) {
          monthDayStartSteps = cloudDayStart;
        }
      }
      // Gelo: semana de consumo mais nova vence; na mesma semana, gasto em
      // qualquer aparelho é gasto.
      final cloudFreezeWeek = data['streakFreezeWeek'] as String?;
      final cloudFreeze = data['streakFreezeAvailable'] as bool?;
      final freezeSide = comparePeriodKeys(streakFreezeWeek, cloudFreezeWeek);
      if (freezeSide > 0) {
        streakFreezeWeek = cloudFreezeWeek;
        streakFreezeAvailable = cloudFreeze ?? streakFreezeAvailable;
      } else if (freezeSide == 0) {
        streakFreezeAvailable = streakFreezeAvailable && (cloudFreeze ?? true);
        streakFreezeWeek = _tiePeriodKey(streakFreezeWeek, cloudFreezeWeek);
      }
      if (data.containsKey('frozenDates')) {
        frozenDates = _unionStringLists(
          frozenDates,
          _asStringList(data['frozenDates']),
        );
      }
      _unfreezePlayedDays();
      if (data.containsKey('heldDates')) {
        heldDates = _unionStringLists(
          heldDates,
          _asStringList(data['heldDates']),
        );
      }
      if (data.containsKey('repairedDates')) {
        repairedDates = _unionStringLists(
          repairedDates,
          _asStringList(data['repairedDates']),
        );
      }
      // Reparo do mês: mesma regra do gelo, por mês civil.
      final cloudRepairMonth = data['streakRepairMonth'] as String?;
      final cloudRepair = data['streakRepairAvailable'] as bool?;
      final repairSide = comparePeriodKeys(
        streakRepairMonth,
        cloudRepairMonth,
        month: true,
      );
      if (repairSide > 0) {
        streakRepairMonth = cloudRepairMonth;
        streakRepairAvailable = cloudRepair ?? streakRepairAvailable;
      } else if (repairSide == 0) {
        streakRepairAvailable = streakRepairAvailable && (cloudRepair ?? true);
        streakRepairMonth = _tiePeriodKey(
          streakRepairMonth,
          cloudRepairMonth,
          month: true,
        );
      }
      lastComebackShownDate =
          data['lastComebackShownDate'] as String? ?? lastComebackShownDate;
      comebackBonusPending =
          data['comebackBonusPending'] as bool? ?? comebackBonusPending;

      final today = _todayKey();
      if (data.containsKey('claimedChests')) {
        claimedChests = _unionStringLists(
          claimedChests,
          _asStringList(data['claimedChests']),
        );
      }
      // Baú do Dia: nuvem "ganha" o dia aberto (evita 2 aberturas no mesmo
      // dia entre aparelhos); pity nunca regride.
      final cloudChestDay = data['dailyChestOpenedDay'] as String?;
      if (cloudChestDay == today) {
        dailyChestOpenedDay = today;
      } else if (dailyChestOpenedDay != today) {
        dailyChestOpenedDay = cloudChestDay ?? dailyChestOpenedDay;
      }
      final cloudReplay = data['replayPaidOn'] as String?;
      if (cloudReplay != null &&
          _replayCount(cloudReplay, today) >
              _replayCount(replayPaidOn, today)) {
        replayPaidOn = cloudReplay;
      }
      final cloudMemoryDay = data['memoryRewardDay'] as String?;
      if (cloudMemoryDay == today) {
        memoryRewardDay = today;
      } else if (memoryRewardDay != today) {
        memoryRewardDay = cloudMemoryDay ?? memoryRewardDay;
      }
      if (data.containsKey('dailyChestPity')) {
        final cloudPity = (data['dailyChestPity'] as num?)?.toInt() ?? 0;
        dailyChestPity = dailyChestPity > cloudPity
            ? dailyChestPity
            : cloudPity;
      }
      if (data.containsKey('dailyChestCollectedIds')) {
        dailyChestCollectedIds = _unionStringLists(
          dailyChestCollectedIds,
          _asStringList(data['dailyChestCollectedIds']),
        );
      }
      lastDailyChestRewardId =
          data['lastDailyChestRewardId'] as String? ?? lastDailyChestRewardId;
      if (data.containsKey('readBibleChapters')) {
        readBibleChapters = _unionStringLists(
          readBibleChapters,
          _asStringList(data['readBibleChapters']),
        );
      }
      if (data.containsKey('groupSealWeeks')) {
        groupSealWeeks = _unionStringLists(
          groupSealWeeks,
          _asStringList(data['groupSealWeeks']),
        );
      }
      if (data.containsKey('bibleChapterReadOn')) {
        final cloud = _asStringMap(data['bibleChapterReadOn']);
        final merged = {...bibleChapterReadOn};
        for (final e in cloud.entries) {
          final mine = merged[e.key];
          if (mine == null || e.value.compareTo(mine) > 0) {
            merged[e.key] = e.value;
          }
        }
        bibleChapterReadOn = merged;
      }
      if (data.containsKey('bibleNotes')) {
        bibleNotes = _mergeBibleNotes(bibleNotes, data['bibleNotes']);
      }
      if (data.containsKey('lifeChallengesDone')) {
        lifeChallengesDone = _unionStringLists(
          lifeChallengesDone,
          _asStringList(data['lifeChallengesDone']),
        );
      }
      if (data.containsKey('sharedVerses')) {
        sharedVerses = _unionStringLists(
          sharedVerses,
          _asStringList(data['sharedVerses']),
        );
      }
      if (data.containsKey('sharedVerseCount')) {
        final cloud = (data['sharedVerseCount'] as num?)?.toInt() ?? 0;
        sharedVerseCount = [
          sharedVerseCount,
          cloud,
          sharedVerses.length,
        ].reduce((a, b) => a > b ? a : b);
      } else if (sharedVerses.isNotEmpty) {
        sharedVerseCount = [
          sharedVerseCount,
          sharedVerses.length,
        ].reduce((a, b) => a > b ? a : b);
      }
      if (data.containsKey('rankedScenes')) {
        rankedScenes = {
          ...rankedScenes,
          ..._asStringList(data['rankedScenes']),
        }.toList();
      }
      if (data.containsKey('perfectMissions')) {
        final cloudPerfect = _asStringList(data['perfectMissions']);
        if (perfectMissions.isEmpty) {
          perfectMissions = cloudPerfect;
        } else if (cloudPerfect.isNotEmpty) {
          perfectMissions = {...perfectMissions, ...cloudPerfect}.toList();
        }
      }
      if (data.containsKey('trailClaimed')) {
        trailClaimed = {
          ...trailClaimed,
          ..._asStringList(data['trailClaimed']),
        }.toList();
      }
      if (data.containsKey('borrowedMissions')) {
        // A lápide só vale enquanto a cena está na trilha: depois de deixar
        // a trilha, a cena jogada de novo por fora volta a ser empréstimo.
        final inTrail = completedMissions.toSet();
        final claimed = trailClaimed.where(inTrail.contains).toSet();
        borrowedMissions = {
          ...borrowedMissions,
          ..._asStringList(data['borrowedMissions']),
        }.where((s) => !claimed.contains(s)).toList();
      }
      if (data.containsKey('celebratedMedalIds')) {
        final cloudCelebrated = _asStringList(data['celebratedMedalIds']);
        celebratedMedalIds = {
          ...celebratedMedalIds,
          ...cloudCelebrated,
        }.toList();
      }
      if (data.containsKey('claimedReferralRewards')) {
        claimedReferralRewards = {
          ...claimedReferralRewards,
          ..._asStringList(data['claimedReferralRewards']),
        }.toList();
      }
      if (data.containsKey('claimedCornerRewards')) {
        claimedCornerRewards = {
          ...claimedCornerRewards,
          ..._asStringList(data['claimedCornerRewards']),
        }.toList();
      }
      if (data.containsKey('cornerDoubleWeek')) {
        final cloudWeek = (data['cornerDoubleWeek'] as String?)?.trim() ?? '';
        final cloudCount = (data['cornerDoubleCount'] as num?)?.toInt() ?? 0;
        final localWeek = cornerDoubleWeek ?? '';
        final cmp = cloudWeek.compareTo(localWeek);
        if (cloudWeek.isNotEmpty && cmp > 0) {
          cornerDoubleWeek = cloudWeek;
          cornerDoubleCount = cloudCount;
        } else if (cloudWeek.isNotEmpty && cmp == 0) {
          cornerDoubleCount = math.max(cornerDoubleCount, cloudCount);
        }
      }
      // Cordão: vale o pagamento mais recente (nunca volta para trás).
      final cloudCordDay = (data['companionCordPaidDay'] as String?)?.trim();
      if (cloudCordDay != null &&
          cloudCordDay.isNotEmpty &&
          (companionCordPaidDay == null ||
              cloudCordDay.compareTo(companionCordPaidDay!) > 0)) {
        companionCordPaidDay = cloudCordDay;
        companionCordPaidCode = data['companionCordPaidCode'] as String?;
        companionCordPaidDays =
            (data['companionCordPaidDays'] as num?)?.toInt() ?? 0;
      }
      if (data.containsKey('medalCelebrationSeeded')) {
        medalCelebrationSeeded =
            medalCelebrationSeeded || data['medalCelebrationSeeded'] == true;
      }
      if (data.containsKey('vaultCompleteCelebratedIds')) {
        vaultCompleteCelebratedIds = {
          ...vaultCompleteCelebratedIds,
          ..._asStringList(data['vaultCompleteCelebratedIds']),
        }.toList();
      }
      if (data.containsKey('medalVaultCompleteCelebrated')) {
        medalVaultCompleteCelebrated =
            medalVaultCompleteCelebrated ||
            data['medalVaultCompleteCelebrated'] == true;
      }
      if (medalVaultCompleteCelebrated &&
          !vaultCompleteCelebratedIds.contains(
            PilgrimMedalCatalog.journeyVaultId,
          )) {
        vaultCompleteCelebratedIds = [
          ...vaultCompleteCelebratedIds,
          PilgrimMedalCatalog.journeyVaultId,
        ];
      }
      if (data.containsKey('bibleReadingPlan')) {
        bibleReadingPlan = BibleReadingPlan.merge(
          bibleReadingPlan,
          BibleReadingPlan.fromMap(data['bibleReadingPlan']),
        );
      }
      if (data.containsKey('guidedSampleDays')) {
        guidedSampleDays = _mergeIntMapsMax(
          guidedSampleDays,
          _asIntMap(data['guidedSampleDays']),
        );
      }
      if (data.containsKey('memoryScores')) {
        memoryScores = mergeMemoryScores(
          memoryScores,
          _asIntMap(data['memoryScores']),
        );
      }
      if (data.containsKey('memoryMastered')) {
        memoryMastered = _unionStringLists(
          memoryMastered,
          _asStringList(data['memoryMastered']),
        );
      }
      _mergeItemLists(data);
      if (mistakeAnswers.keys.any((id) => !mistakeQuestionIds.contains(id))) {
        mistakeAnswers = {
          for (final e in mistakeAnswers.entries)
            if (mistakeQuestionIds.contains(e.key)) e.key: e.value,
        };
      }
      if (data.containsKey('trailDifficulties')) {
        trailDifficulties = {
          ...trailDifficulties,
          ..._asStringMap(data['trailDifficulties']),
        };
      }
      if (data.containsKey('pinnedTrailDifficulties')) {
        pinnedTrailDifficulties = {
          ...pinnedTrailDifficulties,
          ..._asStringMap(data['pinnedTrailDifficulties']),
        };
      }
      if (data.containsKey('sceneLayers')) {
        final cloud = _asStringListMap(data['sceneLayers']);
        final merged = Map<String, List<String>>.from(sceneLayers);
        for (final e in cloud.entries) {
          merged[e.key] = _unionStringLists(merged[e.key] ?? const [], e.value);
        }
        sceneLayers = merged;
      }
      if (data.containsKey('clearedTrailModes')) {
        final cloudModes = _asStringListMap(data['clearedTrailModes']);
        if (clearedTrailModes.isEmpty) {
          clearedTrailModes = cloudModes;
        } else {
          final merged = Map<String, List<String>>.from(clearedTrailModes);
          for (final e in cloudModes.entries) {
            merged[e.key] = _unionStringLists(
              merged[e.key] ?? const [],
              e.value,
            );
          }
          clearedTrailModes = merged;
        }
      }
      if (data.containsKey('joinedWalks')) {
        joinedWalks = _unionStringLists(
          joinedWalks,
          _asStringList(data['joinedWalks']),
        );
      }
      if (data.containsKey('seasonWalkDays')) {
        final cloudWalk = _asStringListMap(data['seasonWalkDays']);
        if (seasonWalkDays.isEmpty) {
          seasonWalkDays = cloudWalk;
        } else {
          final merged = Map<String, List<String>>.from(seasonWalkDays);
          for (final e in cloudWalk.entries) {
            merged[e.key] = _unionStringLists(
              merged[e.key] ?? const [],
              e.value,
            );
          }
          seasonWalkDays = merged;
        }
      }
      if (data.containsKey('missionReflections')) {
        missionReflections = {
          ...missionReflections,
          ..._asStringMap(data['missionReflections']),
        };
      }
      if (data.containsKey('companionCodes')) {
        companionCodes = _unionStringLists(
          companionCodes,
          _asStringList(data['companionCodes']),
        );
      }
      if (data.containsKey('activeRoomCode') ||
          data.containsKey('activeRoomCodeAt')) {
        final room = mergeActiveRoom(
          local: activeRoomCode,
          localAt: activeRoomCodeAt,
          cloud: data['activeRoomCode'] as String?,
          cloudAt: (data['activeRoomCodeAt'] as num?)?.toInt() ?? 0,
        );
        activeRoomCode = room.code;
        activeRoomCodeAt = room.at;
        if (room.fromCloud) activeRoomFromCloud = true;
      }
      if (data.containsKey('firstOpenDate')) {
        final v = data['firstOpenDate'] as String?;
        if (v != null && v.isNotEmpty) {
          if (firstOpenDate == null ||
              firstOpenDate!.isEmpty ||
              v.compareTo(firstOpenDate!) < 0) {
            firstOpenDate = v;
          }
        }
      }
      if (data.containsKey('firstLessonDate')) {
        final v = data['firstLessonDate'] as String?;
        if (v != null && v.isNotEmpty) {
          if (firstLessonDate == null ||
              firstLessonDate!.isEmpty ||
              v.compareTo(firstLessonDate!) < 0) {
            firstLessonDate = v;
            firstLessonTrailSlug =
                data['firstLessonTrailSlug'] as String? ?? firstLessonTrailSlug;
          }
        }
      }
      if (data.containsKey('firstOpenAtMs')) {
        final ms = (data['firstOpenAtMs'] as num?)?.toInt();
        if (ms != null && (firstOpenAtMs == null || ms < firstOpenAtMs!)) {
          firstOpenAtMs = ms;
        }
      }
      if (data.containsKey('caravanProfilePrefs')) {
        caravanProfilePrefs = CaravanProfilePrefs.fromMap(
          data['caravanProfilePrefs'],
        );
      }
      if (data.containsKey('lifetimeQuestionsCorrect')) {
        final cloud = (data['lifetimeQuestionsCorrect'] as num?)?.toInt() ?? 0;
        if (cloud > lifetimeQuestionsCorrect) {
          lifetimeQuestionsCorrect = cloud;
        }
      }
      if (data.containsKey('lifetimeQuestionsAnswered')) {
        final cloud = (data['lifetimeQuestionsAnswered'] as num?)?.toInt() ?? 0;
        if (cloud > lifetimeQuestionsAnswered) {
          lifetimeQuestionsAnswered = cloud;
        }
      }
      if (data.containsKey('missionCompletedOn')) {
        // Fica a data mais antiga: a primeira vez que a cena foi feita.
        final merged = Map<String, String>.from(missionCompletedOn);
        for (final e in _asStringMap(data['missionCompletedOn']).entries) {
          final cur = merged[e.key];
          if (cur == null || e.value.compareTo(cur) < 0) {
            merged[e.key] = e.value;
          }
        }
        missionCompletedOn = merged;
      }
      if (data.containsKey('sceneLastDoneOn')) {
        // Fica a data mais nova: a última vez que a cena foi feita.
        final merged = Map<String, String>.from(sceneLastDoneOn);
        for (final e in _asStringMap(data['sceneLastDoneOn']).entries) {
          final cur = merged[e.key];
          if (cur == null || e.value.compareTo(cur) > 0) {
            merged[e.key] = e.value;
          }
        }
        sceneLastDoneOn = merged;
      }
      if (data.containsKey('sceneLog')) {
        // União: a entrada que já existe aqui fica (o servidor só aceita a
        // primeira de cada chave).
        sceneLog = _pruneSceneLog({
          ..._asSceneLog(data['sceneLog']),
          ...sceneLog,
        });
      }
      if (data.containsKey('sceneHours')) {
        sceneHours = _mergeIntMapsMax(
          sceneHours,
          _asIntMap(data['sceneHours']),
        );
      }
      if (data.containsKey('postcardsOn')) {
        // Como a cena: fica o dia em que o postal foi revelado pela 1ª vez.
        final merged = Map<String, String>.from(postcardsOn);
        for (final e in _asStringMap(data['postcardsOn']).entries) {
          final cur = merged[e.key];
          if (cur == null || e.value.compareTo(cur) < 0) {
            merged[e.key] = e.value;
          }
        }
        postcardsOn = merged;
      }
      if (data.containsKey('caravanPostcards')) {
        caravanPostcards = {
          ..._asStringMap(data['caravanPostcards']),
          ...caravanPostcards,
        };
      }
      if (data.containsKey('yearReviewOpenedOn')) {
        // Fica a 1ª abertura conhecida (a mais antiga entre os aparelhos).
        final merged = Map<String, String>.from(yearReviewOpenedOn);
        for (final e in _asStringMap(data['yearReviewOpenedOn']).entries) {
          final cur = merged[e.key];
          if (cur == null || e.value.compareTo(cur) < 0) {
            merged[e.key] = e.value;
          }
        }
        yearReviewOpenedOn = merged;
      }
      if (data.containsKey('booksFinishedOn')) {
        // Fica a data conhecida mais antiga (vazia só se não houver outra).
        final merged = Map<String, String>.from(booksFinishedOn);
        for (final e in _asStringMap(data['booksFinishedOn']).entries) {
          final cur = merged[e.key];
          if (cur == null ||
              cur.isEmpty ||
              (e.value.isNotEmpty && e.value.compareTo(cur) < 0)) {
            merged[e.key] = e.value;
          }
        }
        booksFinishedOn = merged;
      }
      if (data.containsKey('postcardRefs')) {
        postcardRefs = {..._asStringMap(data['postcardRefs']), ...postcardRefs};
      }
      if (data.containsKey('trailChosenAt')) {
        // Fica a escolha mais antiga: a ordem da principal não pula.
        // Leave depois da escolha: a nuvem não a ressuscita.
        final merged = Map<String, String>.from(trailChosenAt);
        for (final e in _asStringMap(data['trailChosenAt']).entries) {
          final leftAt = trailsLeftAt[e.key];
          if (leftAt != null && leftAt.compareTo(e.value) >= 0) continue;
          final cur = merged[e.key];
          if (cur == null || e.value.compareTo(cur) < 0) {
            merged[e.key] = e.value;
          }
        }
        for (final slug in trailsLeftAt.keys) {
          final chosen = merged[slug];
          final leftAt = trailsLeftAt[slug]!;
          if (chosen != null && leftAt.compareTo(chosen) >= 0) {
            merged.remove(slug);
          }
        }
        trailChosenAt = merged;
      }
      final seedV = (data['trailChoicesSeedV'] as num?)?.toInt() ?? 0;
      if (seedV > trailChoicesSeedV) trailChoicesSeedV = seedV;
      if (data.containsKey('giftedTrails')) {
        giftedTrails = {..._asStringMap(data['giftedTrails']), ...giftedTrails};
      }
      if (data.containsKey('answerCorrect')) {
        answerCorrect = _mergeIntMapsMax(
          answerCorrect,
          _asIntMap(data['answerCorrect']),
        );
      }
      if (data.containsKey('dailyReviewsDone')) {
        dailyReviewsDone = _unionStringLists(
          dailyReviewsDone,
          _asStringList(data['dailyReviewsDone']),
        );
      }
      if (data.containsKey('reviewSlotDays')) {
        reviewSlotDays = _unionStringLists(
          reviewSlotDays,
          _asStringList(data['reviewSlotDays']),
        );
      }
      if (data.containsKey('weeklyReviewsDone')) {
        weeklyReviewsDone = _unionStringLists(
          weeklyReviewsDone,
          _asStringList(data['weeklyReviewsDone']),
        );
      }
      if (data.containsKey('answerTotal')) {
        answerTotal = _mergeIntMapsMax(
          answerTotal,
          _asIntMap(data['answerTotal']),
        );
      }
      if (data.containsKey('weekAnswerCorrect')) {
        weekAnswerCorrect = _mergeIntMapsMax(
          weekAnswerCorrect,
          _asIntMap(data['weekAnswerCorrect']),
        );
      }
      if (data.containsKey('weekAnswerTotal')) {
        weekAnswerTotal = _mergeIntMapsMax(
          weekAnswerTotal,
          _asIntMap(data['weekAnswerTotal']),
        );
      }
      if (data.containsKey('trailAnswerCorrect')) {
        trailAnswerCorrect = _mergeIntMapsMax(
          trailAnswerCorrect,
          _asIntMap(data['trailAnswerCorrect']),
        );
      }
      if (data.containsKey('trailAnswerTotal')) {
        trailAnswerTotal = _mergeIntMapsMax(
          trailAnswerTotal,
          _asIntMap(data['trailAnswerTotal']),
        );
      }
      if (data.containsKey('domainAnswerCorrect')) {
        domainAnswerCorrect = _mergeIntMapsMax(
          domainAnswerCorrect,
          _asIntMap(data['domainAnswerCorrect']),
        );
      }
      if (data.containsKey('domainAnswerTotal')) {
        domainAnswerTotal = _mergeIntMapsMax(
          domainAnswerTotal,
          _asIntMap(data['domainAnswerTotal']),
        );
      }
      if (data.containsKey('lastMissionSlug')) {
        final slug = data['lastMissionSlug'] as String?;
        if (slug != null && slug.isNotEmpty) {
          lastMissionSlug = slug;
        }
      }
      if (data.containsKey('lastMissionCompletedDate')) {
        final d = data['lastMissionCompletedDate'] as String?;
        if (d != null && d.isNotEmpty) {
          final local = lastMissionCompletedDate;
          if (local == null || d.compareTo(local) >= 0) {
            lastMissionCompletedDate = d;
          }
        }
      }
      if (data.containsKey('lastFornalhaDay')) {
        final d = data['lastFornalhaDay'] as String?;
        final local = lastFornalhaDay;
        if (d != null && (local == null || d.compareTo(local) > 0)) {
          lastFornalhaDay = d;
        }
      }
      if (data['fornalhaPaidDays'] is List) {
        fornalhaPaidDays = _keepPaidDays({
          ...fornalhaPaidDays,
          ...(data['fornalhaPaidDays'] as List).whereType<String>(),
        });
      }
      if (data.containsKey('lastBibleReadDate')) {
        final d = data['lastBibleReadDate'] as String?;
        if (d != null && d.isNotEmpty) {
          final local = lastBibleReadDate;
          if (local == null || d.compareTo(local) >= 0) {
            lastBibleReadDate = d;
          }
        }
      }
      if (data['bibleBeforeMission'] == true) {
        bibleBeforeMission = true;
      }
      if (data['fornalhaMedal'] == true) {
        fornalhaMedal = true;
      }
      if (data.containsKey('daysAsCaravanLeader')) {
        final cloud = (data['daysAsCaravanLeader'] as num?)?.toInt() ?? 0;
        if (cloud > daysAsCaravanLeader) {
          daysAsCaravanLeader = cloud;
        }
      }
      if (data.containsKey('lastLeaderRankDay')) {
        final d = data['lastLeaderRankDay'] as String?;
        if (d != null && d.isNotEmpty) {
          final local = lastLeaderRankDay;
          if (local == null || d.compareTo(local) >= 0) {
            lastLeaderRankDay = d;
          }
        }
      }
      final s = data['settings'];
      if (s is Map) {
        settings = AppSettings(
          sound: s['sound'] as bool? ?? settings.sound,
          notifications: s['notifications'] as bool? ?? settings.notifications,
          streakGoal:
              ((s['streakGoal'] as num?)?.toInt() ?? settings.streakGoal).clamp(
                3,
                30,
              ),
          reminderHour:
              ((s['reminderHour'] as num?)?.toInt() ?? settings.reminderHour)
                  .clamp(6, 22),
          appearanceMode: AppearanceModeX.fromStorage(
            s['appearanceMode'] as String?,
            legacyDarkMode: s['darkMode'] as bool?,
          ),
          bibleTranslationId:
              s['bibleTranslationId'] as String? ?? settings.bibleTranslationId,
          fontScale:
              ((s['fontScale'] as num?)?.toDouble() ??
                      (s['bibleFontScale'] as num?)?.toDouble() ??
                      settings.fontScale)
                  .clamp(0.85, 1.35),
          bibleReadingNight: s.containsKey('bibleReadingNight')
              ? s['bibleReadingNight'] as bool?
              : settings.bibleReadingNight,
          portraitStyle:
              PortraitStyleX.tryParse(s['portraitStyle'] as String?) ??
              settings.portraitStyle,
          language: s.containsKey('language')
              ? AppLanguageX.fromStorage(s['language'] as String?)
              : settings.language,
          intent: s.containsKey('intent')
              ? UserIntentX.tryParse(s['intent'] as String?)
              : settings.intent,
          coverScene: s.containsKey('coverScene')
              ? _nonEmpty(s['coverScene'] as String?)
              : settings.coverScene,
        );
      }
    }

    // Preferência local de aparência vence a nuvem neste aparelho (já lida em
    // [load]). Só força Automático na 1ª abertura sem chave salva.
    final prefs = await SharedPreferences.getInstance();
    final localAppearance = prefs.getString(_keyAppearanceMode);
    if (localAppearance != null) {
      settings = settings.copyWith(
        appearanceMode: AppearanceModeX.fromStorage(localAppearance),
      );
    } else if (_freshInstall) {
      settings = settings.copyWith(appearanceMode: AppearanceMode.automatic);
    }
    if (prefs.containsKey(_keyBibleReadingNight)) {
      settings = settings.copyWith(
        bibleReadingNight: prefs.getBool(_keyBibleReadingNight),
      );
    }
    _freshInstall = false;
    await _persistSettingsLocal();

    // Espelha o gate no aparelho (sobrevive a falha de rede no próximo boot).
    await prefs.setBool(_keyHasSeenOnboarding, hasSeenOnboarding);

    _dropOrphanedWalkStats();
    _ensureMissionsDay();
    _ensureWeeklyWeek();
    _ensureMonthlyMonth();
    // Repara gelo preso (false sem semana), cobre ontem se couber, persiste.
    final freezeBefore = streakFreezeAvailable;
    final lastPlayedBefore = lastPlayedDate;
    _ensureStreakFreezeWeek();
    final freezeApplied = _applyPendingStreakFreeze();
    if (freezeApplied && !geloTeachSeen) {
      _pendingGeloTeach = true;
    }
    final repairBefore = streakRepairAvailable;
    _ensureStreakRepairMonth();
    // Fixa a tradução na hora, sem o texto (~4 MB): carregar no boot
    // disputava CPU com o catálogo e segurava a Home. Quem lê aguarda
    // books(); a aba Bíblia aquece depois que a Home pinta.
    BibleService.instance.selectTranslation(settings.bibleTranslationId);
    _loaded = true;
    if (freezeApplied ||
        freezeBefore != streakFreezeAvailable ||
        lastPlayedBefore != lastPlayedDate ||
        repairBefore != streakRepairAvailable) {
      await _save();
    }
    notifyListeners();
  }

  /// Volta do background: aplica a virada de dia, semana e mês como no
  /// load, sem esperar a próxima cena (app aberto ontem, retomado hoje).
  /// Só salva e notifica se algo virou.
  Future<void> rolloverIfNeeded() async {
    if (!_loaded) return;
    final before = (
      missionsToday,
      weeklyWeek,
      monthlyMonth,
      streakFreezeAvailable,
      lastPlayedDate,
      streakRepairAvailable,
    );
    _ensureMissionsDay();
    _ensureWeeklyWeek();
    _ensureMonthlyMonth();
    _ensureStreakFreezeWeek();
    final freezeApplied = _applyPendingStreakFreeze();
    if (freezeApplied && !geloTeachSeen) {
      _pendingGeloTeach = true;
    }
    _ensureStreakRepairMonth();
    final after = (
      missionsToday,
      weeklyWeek,
      monthlyMonth,
      streakFreezeAvailable,
      lastPlayedDate,
      streakRepairAvailable,
    );
    if (before == after) return;
    await _save();
  }

  /// Home: explica o gelo uma vez depois que ele cobre ontem.
  bool takePendingGeloTeach() {
    if (!_pendingGeloTeach || geloTeachSeen) return false;
    _pendingGeloTeach = false;
    geloTeachSeen = true;
    unawaited(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyGeloTeachSeen, true);
    }());
    return true;
  }

  /// Lição: explica lâmpadas = vidas no primeiro erro que apaga uma.
  bool takeLampsTeach() {
    if (lampsTeachSeen) return false;
    lampsTeachSeen = true;
    unawaited(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLampsTeachSeen, true);
    }());
    return true;
  }

  /// Lição: primeiro toque no Anan — some o convite da primeira vez.
  void markAnanHelpFound() {
    if (ananHelpFound) return;
    ananHelpFound = true;
    unawaited(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyAnanHelpFound, true);
    }());
  }

  Future<void> setSyncedCompanionCodes(List<String> codes) async {
    companionCodes = List<String>.from(codes);
    await _save();
  }

  Future<void> setSyncedRoomCode(String? code) async {
    final next = (code == null || code.isEmpty)
        ? null
        : code.trim().toUpperCase();
    if (activeRoomCode == next) return;
    activeRoomCode = next;
    activeRoomCodeAt = nextStamp(activeRoomCodeAt);
    // A mudança daqui é a mais nova: não há nuvem a seguir.
    activeRoomFromCloud = false;
    await _save();
  }

  /// Duplas que acabaram (sem doc, encerradas ou de que saí): saem também
  /// do progresso, senão a união com a nuvem as traz de volta.
  Future<void> dropCompanionCodes(Iterable<String> dead) async {
    final gone = {for (final c in dead) c.trim().toUpperCase()};
    final kept = [
      for (final c in companionCodes)
        if (!gone.contains(c.trim().toUpperCase())) c,
    ];
    if (kept.length == companionCodes.length) return;
    companionCodes = kept;
    await _save();
  }

  bool isMissionCompleted(String slug) {
    // Chamado por passo em cada build de mapa/lista: Set em vez de List.
    final list = completedMissions;
    if (!identical(_completedFor, list) || _completedLen != list.length) {
      _completedFor = list;
      _completedLen = list.length;
      _completedSet = list.toSet();
    }
    return _completedSet.contains(slug);
  }

  List<String>? _completedFor;
  int _completedLen = -1;
  Set<String> _completedSet = const {};

  Future<void> setHasSeenSplash(bool value) async {
    hasSeenSplash = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHasSeenSplash, value);
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    userName = name.trim().isEmpty ? 'Aprendiz' : name.trim();
    await _save();
    notifyListeners();
  }

  /// Se o apelido ainda é placeholder, usa o nome da conta Google.
  /// Recupera casos em que a nuvem gravou "Aprendiz" por race de sync.
  Future<bool> ensureUserNameFromAuth(String? displayName) async {
    if (!isPlaceholderUserName(userName)) return false;
    final raw = displayName?.trim();
    if (raw == null || raw.isEmpty) return false;
    if (!ContentFilter.isAllowed(raw)) return false;
    // Primeiro nome — mesmo critério do onboarding.
    final preferred = raw.split(RegExp(r'\s+')).first.trim();
    if (preferred.isEmpty || isPlaceholderUserName(preferred)) return false;
    await setUserName(preferred);
    return true;
  }

  /// Escala tipográfica na hora, sem gravar. O arraste persiste no soltar
  /// com [updateSettings].
  void previewFontScale(double scale) {
    final next = scale.clamp(0.85, 1.35);
    if ((settings.fontScale - next).abs() < 0.0001) return;
    settings = settings.copyWith(fontScale: next);
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    final translationChanged =
        newSettings.bibleTranslationId != settings.bibleTranslationId;
    settings = newSettings;
    L10n.setLocale(L10n.resolve(settings.language));
    if (translationChanged) {
      await BibleService.instance.setTranslation(settings.bibleTranslationId);
    }
    await _persistSettingsLocal();
    await _save();
    notifyListeners();
  }

  /// [epoch]: marca de outro aparelho que zerou (ver [progressEpoch]).
  Future<void> resetProgress({int? epoch}) async {
    progressEpoch = epoch ?? DateTime.now().millisecondsSinceEpoch;
    _sceneGuideResetPending = epoch == null;
    sceneLastDoneOn = {};
    sceneLog = {};
    steps = 0;
    streak = 0;
    bestStreak = 0;
    lastPlayedDate = null;
    completedMissions = [];
    missionCompletedOn = {};
    sceneHours = {};
    trailChosenAt = {};
    trailsLeftAt = {};
    leftMissionSlugs = [];
    trailChoicesSeedV = 0;
    postcardsOn = {};
    caravanPostcards = {};
    yearReviewOpenedOn = {};
    booksFinishedOn = {};
    postcardRefs = {};
    answerCorrect = {};
    answerTotal = {};
    weekAnswerCorrect = {};
    weekAnswerTotal = {};
    trailAnswerCorrect = {};
    trailAnswerTotal = {};
    domainAnswerCorrect = {};
    domainAnswerTotal = {};
    weeklyReviewsDone = [];
    dailyReviewsDone = [];
    reviewSlotDays = [];
    missionsToday = 0;
    hasSeenOnboarding = false;
    usedQuestionIds = [];
    mistakeQuestionIds = [];
    mistakeAnswers = {};
    listEdits = {};
    playDates = [];
    frozenDates = [];
    repairedDates = [];
    heldDates = [];
    seasonWalkDays = {};
    joinedWalks = [];
    streakFreezeAvailable = true;
    streakFreezeWeek = null;
    streakRepairAvailable = true;
    streakRepairMonth = null;
    streakRepairPending = false;
    brokenStreak = 0;
    streakRepairMissedDate = null;
    lastComebackShownDate = null;
    comebackBonusPending = false;
    notificationsPrompted = false;
    companionInviteOffered = false;
    strongTeachOffered = false;
    sceneGuideSeen = false;
    pendingOpenFirstScene = false;
    skipSceneIntroGuide = false;
    nextSceneTitle = null;
    nextSceneTease = null;
    lastInsight = null;
    lastEchoQuestion = null;
    lastBibleReadDate = null;
    lastFornalhaDay = null;
    fornalhaPaidDays = [];
    bibleBeforeMission = false;
    fornalhaMedal = false;
    claimedChests = [];
    dailyChestOpenedDay = null;
    dailyChestPity = 0;
    dailyChestCollectedIds = [];
    lastDailyChestRewardId = null;
    memoryRewardDay = null;
    replayPaidOn = null;
    missionReflections = {};
    readBibleChapters = [];
    bibleChapterReadOn = {};
    groupSealWeeks = [];
    bibleBookmarks = [];
    bibleNotes = {};
    sharedVerses = [];
    sharedVerseCount = 0;
    lifeChallengesDone = [];
    perfectMissions = [];
    rankedScenes = [];
    borrowedMissions = [];
    trailClaimed = [];
    celebratedMedalIds = [];
    claimedReferralRewards = [];
    claimedCornerRewards = [];
    cornerDoubleWeek = null;
    cornerDoubleCount = 0;
    companionCordPaidDay = null;
    companionCordPaidCode = null;
    companionCordPaidDays = 0;
    medalCelebrationSeeded = false;
    vaultCompleteCelebratedIds = [];
    medalVaultCompleteCelebrated = false;
    bibleReadingPlan = BibleReadingPlan.inactive;
    guidedSampleDays = {};
    memoryScores = {};
    memoryMastered = [];
    weeklySteps = 0;
    weeklyScenes = 0;
    lastWeekSteps = 0;
    lastWeekScenes = 0;
    lastWeekKey = null;
    monthlySteps = 0;
    monthlyMonth = _monthKey();
    monthDayKey = null;
    monthDayStartSteps = 0;
    _dropOrphanedWalkStats();
    await _persistSettingsLocal();
    await _save();
    notifyListeners();
  }

  /// Jornada zerada não guarda medalha. Só o Desbravador fica, via [desbravador].
  /// Datas soltas não contam: um reset antigo apagava missões e deixava
  /// acertos, liderança, modos e dias — e as descobertas continuavam.
  void _dropOrphanedWalkStats() {
    final journeyGone =
        steps == 0 &&
        streak == 0 &&
        completedMissions.isEmpty &&
        perfectMissions.isEmpty &&
        readBibleChapters.isEmpty &&
        sharedVerseCount == 0 &&
        memoryMastered.isEmpty &&
        missionReflections.isEmpty;
    if (!journeyGone) return;
    playDates = [];
    frozenDates = [];
    repairedDates = [];
    heldDates = [];
    lastPlayedDate = null;
    lifetimeQuestionsCorrect = 0;
    lifetimeQuestionsAnswered = 0;
    answerCorrect = {};
    answerTotal = {};
    weekAnswerCorrect = {};
    weekAnswerTotal = {};
    trailAnswerCorrect = {};
    trailAnswerTotal = {};
    domainAnswerCorrect = {};
    domainAnswerTotal = {};
    daysAsCaravanLeader = 0;
    lastLeaderRankDay = null;
    lastMissionSlug = null;
    lastMissionCompletedDate = null;
    lastBibleReadDate = null;
    lastFornalhaDay = null;
    fornalhaPaidDays = [];
    bibleBeforeMission = false;
    fornalhaMedal = false;
    clearedTrailModes = {};
    seasonWalkDays = {};
    joinedWalks = [];
    trailDifficulties = {};
    pinnedTrailDifficulties = {};
    _sessionTrailDifficulties = {};
    _sessionReplayMissionSlugs = {};
    sceneLayers = {};
    _sceneLayerPicks = {};
  }
}
