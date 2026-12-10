import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../data/guided_reading_plans.dart';
import '../data/memory_verses.dart';
import '../data/season_walk_catalog.dart';
import '../data/trail_repository.dart';
import '../l10n/l10n_global.dart';
import '../models/walk_companion.dart';
import '../models/caravan_pilgrim_profile.dart';
import '../models/daily_quest.dart';
import '../models/pilgrim_medals.dart';
import '../models/room_plan.dart';
import '../utils/dust_copy.dart';
import '../utils/quiet_error.dart';
import 'analytics_service.dart';
import 'fornalha_service.dart';
import 'progress_service.dart';
import 'remote_config_service.dart';

/// Isolado de background — precisa ser top-level e registrado antes do runApp.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // A notificação visível é desenhada pelo sistema (payload APNS/Android).
}

/// Ação ao tocar na notificação (deep link leve).
enum ReminderAction {
  home,
  practice,
  memory,
  favorites,
  weekly,
  league,
  weeklyReview,
  readingPlan,
  fornalha,
}

extension ReminderActionX on ReminderAction {
  String get payload => name;

  static ReminderAction? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final a in ReminderAction.values) {
      if (a.name == raw) return a;
    }
    return null;
  }
}

class _ReminderCopy {
  final String title;
  final String body;
  final ReminderAction action;
  final int priority;

  const _ReminderCopy({
    required this.title,
    required this.body,
    required this.action,
    required this.priority,
  });
}

/// Lembretes estilo Duolingo — slots recorrentes + lost-learner D+1/D+2.
class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  /// Plus aberto agora (assinatura ou nada para comprar). Ligado no main;
  /// sem ligação, nada trava.
  bool Function() plusOpen = () => true;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _available = true;
  bool _permissionAsked = false;

  /// Última ação pendente (lida pelo MainShell ao abrir).
  ReminderAction? pendingAction;
  void Function(ReminderAction action)? onAction;

  /// Token FCM atual, se já obtido.
  String? remoteToken;
  void Function(String token)? onRemoteToken;
  bool _remoteInitialized = false;
  bool _remotePermissionAsked = false;

  /// Aceno de companhia chegou (push em primeiro plano ou toque).
  VoidCallback? onRemoteNudge;

  /// Assinatura discreta — dá identidade consistente sem inventar personagem visual novo.
  static String get _signature => L10n.current.notifSignature;
  static const _channelId = 'trilha_habits';
  static String get _channelName => L10n.current.notifChannelName;
  static String get _channelDesc => L10n.current.notifChannelDesc;

  static const _idMorning = 100;
  static const _idAfternoon = 101;
  static const _idEvening = 102;
  static const _idWeekly = 103;
  static const _idSoft = 104;
  static const _idLost1 = 105;
  static const _idLost2 = 106;
  static const _idRemote = 107;
  static const _idTrialEnding = 108;
  static const _idWeeklyReview = 109;
  static const _idReadingPlan = 110;
  static const _idWalkStart = 111;
  static const _legacyDaily = 1;

  static const _allIds = [
    _legacyDaily,
    _idMorning,
    _idAfternoon,
    _idEvening,
    _idWeekly,
    _idSoft,
    _idLost1,
    _idLost2,
    _idWeeklyReview,
    _idReadingPlan,
    _idWalkStart,
  ];

  Future<void> init({bool requestPermission = false}) async {
    if (_initialized || !_available) return;
    tz_data.initializeTimeZones();
    await _configureLocalTimezone();

    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        const InitializationSettings(android: android, iOS: ios),
        onDidReceiveNotificationResponse: _onTap,
      );

      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp == true) {
        final payload = launch!.notificationResponse?.payload;
        pendingAction = ReminderActionX.tryParse(payload);
        _logOpen('local', payload);
      }

      _initialized = true;
      if (requestPermission) await _askPermission();
    } on MissingPluginException {
      _available = false;
    } catch (_) {
      _available = false;
    }
  }

  /// Pede a permissão uma vez por processo. Devolve a resposta do SO, ou
  /// null quando não perguntou agora (já perguntou / sem plugin / o SO calou).
  Future<bool?> _askPermission() async {
    if (_permissionAsked || !_available || !_initialized) return null;
    _permissionAsked = true;
    bool? granted;
    try {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final android = await androidPlugin?.requestNotificationsPermission();
      final iosPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final ios = await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      granted = android ?? ios;
    } catch (_) {}
    return granted;
  }

  void _logOpen(String kind, String? action) {
    unawaited(
      AnalyticsService.instance.logNotificationOpen(
        kind: kind,
        action: (action == null || action.isEmpty) ? 'none' : action,
      ),
    );
  }

  /// Registra push remoto (FCM): permissão, token e escuta.
  /// O envio do aceno é a Cloud Function `onCompanionNudge`.
  /// [requestPermission] depois de firmar o onboarding, da 1ª celebração
  /// ou do toggle em Ajustes.
  Future<void> initRemote({bool requestPermission = false}) async {
    try {
      final messaging = FirebaseMessaging.instance;
      if (requestPermission && !_remotePermissionAsked) {
        _remotePermissionAsked = true;
        await messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        final token = await messaging.getToken();
        if (token != null) {
          remoteToken = token;
          onRemoteToken?.call(token);
        }
        messaging.onTokenRefresh.listen((t) {
          remoteToken = t;
          onRemoteToken?.call(t);
        });
      }

      if (_remoteInitialized) return;
      _remoteInitialized = true;

      FirebaseMessaging.onMessage.listen(_showRemoteForeground);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteTap);
      final initial = await messaging.getInitialMessage();
      if (initial != null) _handleRemoteTap(initial);
    } catch (e) {
      debugPrint('NotificationService.initRemote falhou: $e');
    }
  }

  /// Pedido explícito (onboarding / celebração / Ajustes) — local + FCM.
  /// [source] vai para o evento `notification_permission`. Devolve a resposta
  /// do sistema (null se já foi pedida nesta sessão ou não deu para saber).
  Future<bool?> requestOsPermission({String source = 'other'}) async {
    await init();
    final asked = _permissionAsked;
    final granted = await _askPermission();
    if (!asked && _permissionAsked) {
      unawaited(
        AnalyticsService.instance.logNotificationPermission(
          source: source,
          result: switch (granted) {
            true => 'granted',
            false => 'denied',
            null => 'unknown',
          },
        ),
      );
    }
    await initRemote(requestPermission: true);
    return granted;
  }

  /// Reemite o token atual (login depois do 1º frame).
  void emitRemoteToken() {
    final token = remoteToken;
    if (token != null) onRemoteToken?.call(token);
  }

  bool _isAceno(RemoteMessage message) => message.data['type'] == 'aceno';

  Future<void> _showRemoteForeground(RemoteMessage message) async {
    if (_isAceno(message)) {
      onRemoteNudge?.call();
    }
    final notif = message.notification;
    if (notif == null || !_initialized) return;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        subText: _signature,
      ),
      iOS: DarwinNotificationDetails(subtitle: _signature),
    );
    await _plugin.show(
      _idRemote,
      notif.title,
      notif.body,
      details,
      payload: message.data['action'] as String?,
    );
  }

  void _handleRemoteTap(RemoteMessage message) {
    _logOpen(
      'remote',
      _isAceno(message) ? 'aceno' : message.data['action'] as String?,
    );
    if (_isAceno(message)) {
      pendingAction = ReminderAction.home;
      onRemoteNudge?.call();
      onAction?.call(ReminderAction.home);
      return;
    }
    final action = ReminderActionX.tryParse(message.data['action'] as String?);
    if (action == null) return;
    pendingAction = action;
    onAction?.call(action);
  }

  void _onTap(NotificationResponse response) {
    _logOpen('local', response.payload);
    final action = ReminderActionX.tryParse(response.payload);
    if (action == null) return;
    pendingAction = action;
    onAction?.call(action);
  }

  ReminderAction? takePendingAction() {
    final a = pendingAction;
    pendingAction = null;
    return a;
  }

  /// Reagenda lembretes conforme o progresso atual.
  Future<void> syncFromProgress(ProgressService progress) async {
    await init();
    if (progress.notificationsPrompted && progress.settings.notifications) {
      await _askPermission();
    }
    if (!_available || !_initialized) return;

    final enabled =
        progress.notificationsPrompted && progress.settings.notifications;
    await _cancelAll();
    // O cordão tem id próprio (fora de [_allIds]); desligado, sai também.
    if (!enabled) await cancelCompanionCord();
    // O aviso do fim do teste não é lembrete de estudo: o paywall promete
    // ("lembramos 1 dia antes da cobrança") e ele fica mesmo com os
    // lembretes desligados. Quem cancela é a assinatura (SubscriptionService).
    if (!enabled) return;

    final hooks = _buildHooks(progress, medal: await _nearMedal(progress));
    if (hooks.isEmpty) {
      await _schedule(
        id: _idMorning,
        when: _nextSlot(progress.settings.reminderHour.clamp(6, 22), 0),
        copy: _ReminderCopy(
          title: (progress.nextSceneTitle ?? '').trim().isEmpty
              ? L10n.current.notifSceneWaitingTitle
              : L10n.current.notifTomorrowTitle,
          body: (progress.nextSceneTitle ?? '').trim().isEmpty
              ? L10n.current.notifSceneWaitingBody
              : '${progress.nextSceneTitle}. ${progress.nextSceneTease ?? ''}'
                    .trim(),
          action: ReminderAction.home,
          priority: 1,
        ),
        daily: true,
      );
      await _scheduleWeeklyReview(progress);
      await _scheduleReadingPlan(progress);
      await _scheduleLostLearner(progress);
      await _scheduleWalkStart(progress);
      return;
    }

    hooks.sort((a, b) => b.priority.compareTo(a.priority));

    final slots = <(int id, tz.TZDateTime when)>[
      (_idMorning, _nextSlot(progress.settings.reminderHour.clamp(6, 22), 0)),
      (_idAfternoon, _nextSlot(15, 0)),
      (_idEvening, _nextSlot(19, 0)),
    ];

    if (hooks.length >= 4) {
      slots.add((_idSoft, _nextSlot(20, 30)));
    }

    for (var i = 0; i < slots.length && i < hooks.length; i++) {
      final (id, at) = slots[i];
      // Slots principais repetem diariamente — não morrem se o app não abrir.
      final daily = id == _idMorning || id == _idAfternoon || id == _idEvening;
      await _schedule(id: id, when: at, copy: hooks[i], daily: daily);
    }

    final weeklyIncomplete =
        progress.weeklyQuestsCompleted < WeeklyQuestDefs.all.length;
    if (weeklyIncomplete) {
      await _schedule(
        id: _idWeekly,
        when: _nextWeekday(DateTime.saturday, 11, 0),
        copy: _ReminderCopy(
          title: L10n.current.notifWeeklyStepsTitle,
          body: L10n.current.notifWeeklyStepsBody,
          action: ReminderAction.weekly,
          priority: 4,
        ),
      );
    }

    await _scheduleWeeklyReview(progress);
    await _scheduleReadingPlan(progress);
    await _scheduleLostLearner(progress);
    await _scheduleWalkStart(progress);
  }

  /// Lembrete diário do plano de leitura, na hora escolhida. Se o dia já foi
  /// lido, começa amanhã.
  Future<void> _scheduleReadingPlan(ProgressService progress) async {
    final plan = progress.bibleReadingPlan;
    final hour = plan.reminderHour;
    if (!plan.active || hour == null) return;
    // Dias grátis gastos e sem Plus: nada de lembrete para um dia travado.
    if (plan.isGuided && !plusOpen()) return;
    var when = _nextSlot(hour, 0);
    final now = tz.TZDateTime.now(tz.local);
    final isToday =
        when.year == now.year && when.month == now.month && when.day == now.day;
    if (plan.doneToday && isToday) when = _plusDays(when, 1);
    final guided = GuidedReadingPlan.byId(plan.guidedId);
    final l = L10n.current;
    await _schedule(
      id: _idReadingPlan,
      when: when,
      copy: _ReminderCopy(
        title: l.notifReadingPlanTitle,
        body: guided == null
            ? l.notifReadingPlanBody
            : l.notifReadingPlanGuidedBody(
                (plan.cursor + 1).clamp(1, guided.days),
                guided.title(l),
              ),
        action: ReminderAction.readingPlan,
        priority: 3,
      ),
      daily: true,
    );
  }

  /// Domingo 18h: revisão da semana pronta (cenas suficientes, ainda não feita).
  Future<void> _scheduleWeeklyReview(ProgressService progress) async {
    final when = _nextWeekday(DateTime.sunday, 18, 0);
    final week = progress.weeklyReviewWeekKey(when);
    if (progress.isWeeklyReviewDone(week)) return;
    if (progress.missionsCompletedInWeek(week).length <
        ProgressService.weeklyReviewMinScenes) {
      return;
    }
    await _schedule(
      id: _idWeeklyReview,
      when: when,
      copy: _ReminderCopy(
        title: L10n.current.notifWeeklyReviewTitle,
        body: L10n.current.notifWeeklyReviewBody,
        action: ReminderAction.weeklyReview,
        priority: 4,
      ),
    );
  }

  /// Quem entrou na Caminhada coletiva antes do início: aviso no 1º dia,
  /// na hora do lembrete.
  Future<void> _scheduleWalkStart(ProgressService progress) async {
    final walk = SeasonWalkCatalog.current();
    if (!progress.joinedWalks.contains(walk.id)) return;
    final hour = progress.settings.reminderHour.clamp(6, 22);
    final when = tz.TZDateTime(
      tz.local,
      walk.start.year,
      walk.start.month,
      walk.start.day,
      hour,
    );
    if (!when.isAfter(tz.TZDateTime.now(tz.local))) return;
    await _schedule(
      id: _idWalkStart,
      when: when,
      copy: _ReminderCopy(
        title: L10n.current.notifWalkStartsTitle(walk.title),
        body: L10n.current.notifWalkStartsBody(walk.length),
        action: ReminderAction.home,
        priority: 0,
      ),
    );
  }

  /// D+1 / D+2 — copy de ausência mesmo sem reabrir o app.
  Future<void> _scheduleLostLearner(ProgressService progress) async {
    if (progress.walkedToday) return;
    if (progress.lastPlayedDate == null) return;

    final daysAway = progress.daysSinceLastPlayed;
    final name = progress.publicUserName.split(' ').first;
    final streak = progress.streak;

    // Já ausente ≥1 dia: agenda amanhã (D+1 a partir de agora) e depois.
    if (daysAway >= 1) {
      await _schedule(
        id: _idLost1,
        when: _daysFromNow(1, 10, 15),
        copy: _ReminderCopy(
          title: DustCopy.lostAwayTitle(daysAway: daysAway),
          body: DustCopy.lostAwayBody(
            name: name,
            streak: streak,
            daysAway: daysAway,
            hasFreeze: progress.hasStreakFreeze,
          ),
          action: ReminderAction.home,
          priority: 110,
        ),
      );
    }

    if (daysAway >= 1) {
      await _schedule(
        id: _idLost2,
        when: _daysFromNow(2, 19, 0),
        copy: _ReminderCopy(
          title: DustCopy.lostAwayTitle(daysAway: daysAway + 1),
          body: DustCopy.lostAwayBody(
            name: name,
            streak: streak,
            daysAway: daysAway + 1,
            hasFreeze: progress.hasStreakFreeze,
          ),
          action: ReminderAction.home,
          priority: 105,
        ),
      );
    }

    // Ainda no dia em risco (jogou ontem): reforço noturno one-shot.
    if (progress.isStreakAtRisk && daysAway == 1) {
      await _schedule(
        id: _idSoft,
        when: _nextSlot(20, 30),
        copy: _ReminderCopy(
          title: DustCopy.atRiskTitle(lateEvening: true),
          body: DustCopy.eveningSoftBody(
            name: name,
            countdown: progress.streakRiskCountdown,
            hasFreeze: progress.hasStreakFreeze,
          ),
          action: ReminderAction.home,
          priority: 130,
        ),
      );
    }
  }

  /// Medalha a 1–3 passos de distância (a mesma linha do Hoje).
  Future<PilgrimTrackProximity?> _nearMedal(ProgressService progress) async {
    try {
      final catalog = await TrailRepository().getTrails();
      if (catalog.isEmpty) return null;
      final near = PilgrimMedals.nearestLocked(
        profile: CaravanPilgrimProfile.fromProgress(
          progress: progress,
          uid: '',
        ),
        catalog: catalog,
        ctx: PilgrimMedalEvalContext.fromProgress(progress),
      );
      return near != null && near.isNearMiss ? near : null;
    } catch (e) {
      debugPrint('Lembrete de medalha falhou: $e');
      return null;
    }
  }

  List<_ReminderCopy> _buildHooks(
    ProgressService progress, {
    PilgrimTrackProximity? medal,
  }) {
    final hooks = <_ReminderCopy>[];
    final l = L10n.current;
    final name = progress.publicUserName.split(' ').first;
    final goal = progress.settings.dailyGoal;
    final done = progress.walkedToday ? progress.missionsToday : 0;
    final streak = progress.streak;
    final mistakes = progress.mistakeQuestionIds.length;
    final memoryPending = MemoryVerseCatalog.curated
        .where((v) => !progress.isMemoryMastered(v.id))
        .length;
    final favs = progress.parseBookmarks().length;

    if (!progress.dailyGoalMet) {
      final left = (goal - done).clamp(1, goal);
      final atRisk = progress.isStreakAtRisk;
      final returning = progress.isReturningAfterGap;
      hooks.add(
        _ReminderCopy(
          title: atRisk
              ? DustCopy.atRiskTitle(lateEvening: DateTime.now().hour >= 19)
              : returning
              ? l.notifResumeTitle
              : streak > 0
              ? l.notifContinueTitle
              : l.notifTodayGoalTitle,
          body: atRisk
              ? DustCopy.atRiskBody(
                  name: name,
                  countdown: progress.streakRiskCountdown,
                  hasFreeze: progress.hasStreakFreeze,
                  streak: streak,
                )
              : returning
              ? l.notifReturningBody(name, progress.daysSinceLastPlayed)
              : (progress.nextSceneTitle ?? '').trim().isNotEmpty
              ? l.notifSceneWaitsBody(name, progress.nextSceneTitle!)
              : streak > 0
              ? l.notifStreakLeftBody(name, streak, left)
              : l.notifGoalLeftBody(left),
          action: ReminderAction.home,
          priority: atRisk
              ? 120
              : returning
              ? 115
              : 100,
        ),
      );
    }

    final questsLeft =
        DailyQuestDefs.all.length - progress.questsCompletedToday;
    if (questsLeft > 0) {
      hooks.add(
        _ReminderCopy(
          title: l.notifDailyTitle,
          body: l.notifQuestsLeftBody(questsLeft),
          action: ReminderAction.home,
          priority: 80,
        ),
      );
    }

    // Fornalha do dia ainda não feita (só com conta; a entrega pede login).
    // Entra entre os ganchos do dia, sem push próprio: um aviso a mais por
    // dia faria a pessoa desligar tudo.
    if (RemoteConfigService.instance.fornalhaEnabled &&
        FirebaseAuth.instance.currentUser != null &&
        progress.lastFornalhaDay != FornalhaService.dayKey()) {
      hooks.add(
        _ReminderCopy(
          title: l.notifFornalhaTitle,
          body: l.notifFornalhaBody,
          action: ReminderAction.fornalha,
          priority: 95,
        ),
      );
    }

    if (mistakes > 0) {
      hooks.add(
        _ReminderCopy(
          title: l.notifPracticeTitle,
          body: l.notifMistakesBody(mistakes),
          action: ReminderAction.practice,
          priority: 70,
        ),
      );
    }

    if (memoryPending > 0) {
      hooks.add(
        _ReminderCopy(
          title: l.memoryTitle,
          body: l.notifMemoryBody(memoryPending),
          action: ReminderAction.memory,
          priority: 55,
        ),
      );
    }

    if (favs > 0) {
      hooks.add(
        _ReminderCopy(
          title: l.notifFavoritesTitle,
          body: l.notifFavoritesBody(favs),
          action: ReminderAction.favorites,
          priority: 40,
        ),
      );
    }

    if (progress.weeklyQuestsCompleted < WeeklyQuestDefs.all.length) {
      final left = WeeklyQuestDefs.all.length - progress.weeklyQuestsCompleted;
      hooks.add(
        _ReminderCopy(
          title: l.notifWeeklyStepsTitle,
          body: l.notifWeeklyLeftBody(left),
          action: ReminderAction.weekly,
          priority: 50,
        ),
      );
    }

    if (medal != null) {
      hooks.add(
        _ReminderCopy(
          title: l.notifMedalNearTitle,
          body: medal.message,
          action: medal.ctaKind == MedalCtaKind.memory
              ? ReminderAction.memory
              : ReminderAction.home,
          priority: 85,
        ),
      );
    }

    if (progress.dailyGoalMet) {
      final title = (progress.nextSceneTitle ?? '').trim();
      hooks.add(
        _ReminderCopy(
          title: title.isEmpty ? l.notifSeeYouTomorrowTitle : title,
          body: (progress.nextSceneTease ?? '').trim().isEmpty
              ? l.notifGoalDoneBody
              : progress.nextSceneTease!.trim(),
          action: ReminderAction.home,
          priority: 90,
        ),
      );
    }

    return hooks;
  }

  Future<void> _schedule({
    required int id,
    required tz.TZDateTime when,
    required _ReminderCopy copy,
    bool daily = false,
  }) async {
    await _plugin.zonedSchedule(
      id,
      copy.title,
      copy.body,
      when,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          styleInformation: BigTextStyleInformation(copy.body),
          subText: _signature,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          subtitle: _signature,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: daily ? DateTimeComponents.time : null,
      payload: copy.action.payload,
    );
  }

  /// Avisa 24h antes do fim de um trial pago — mitiga cobrança-surpresa
  /// (a reclamação nº1 de apps concorrentes com assinatura).
  Future<void> scheduleTrialEndingReminder(DateTime trialEndsAt) async {
    await init();
    if (!_available) return;
    final when = trialEndsAt.subtract(const Duration(days: 1));
    if (when.isBefore(DateTime.now())) return;
    try {
      await _schedule(
        id: _idTrialEnding,
        when: tz.TZDateTime.from(when, tz.local),
        copy: _ReminderCopy(
          title: L10n.current.notifTrialEndingTitle,
          body: L10n.current.notifTrialEndingBody,
          action: ReminderAction.home,
          priority: 0,
        ),
      );
    } catch (e, st) {
      quietError(e, st, 'notify:trial-ending');
    }
  }

  Future<void> cancelTrialEndingReminder() async {
    if (!_available) return;
    try {
      await _plugin.cancel(_idTrialEnding);
    } catch (e, st) {
      quietError(e, st, 'notify:trial-ending-cancel');
    }
  }

  /// Cordão da Companhia: às 20h, se ontem foi junto (ou arrebentou ontem e
  /// dá para reatar) e você ainda não fez a cena hoje. Id próprio (fora de
  /// [_allIds]): o sync geral não apaga.
  static const _idCord = 120;

  /// Tira o lembrete do cordão (saiu da dupla, desligou lembretes).
  Future<void> cancelCompanionCord() async {
    await init();
    if (!_available || !_initialized) return;
    try {
      await _plugin.cancel(_idCord);
    } catch (e, st) {
      quietError(e, st, 'notify:cord-cancel');
    }
  }

  /// [walkedToday]: a cena de hoje no aparelho. A nuvem pode ainda não ter
  /// recebido (sync falhou): sem isso o lembrete toca depois da cena.
  Future<void> syncCompanionCord({
    required WalkCompanion? companion,
    required bool enabled,
    bool walkedToday = false,
  }) async {
    await cancelCompanionCord();
    if (!_available || !_initialized) return;
    final c = companion;
    if (c == null || !enabled || walkedToday || c.iWalkedToday) return;
    final clock = DateTime.now();
    final state = c.cordState(clock);
    if (state != CordState.waiting &&
        state != CordState.fraying &&
        state != CordState.repairable) {
      return;
    }
    final now = tz.TZDateTime.now(tz.local);
    final when = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      CompanionCord.frayHour,
    );
    if (!when.isAfter(now)) return;
    final l = L10n.current;
    final steps = c.cordRewardToday(clock);
    try {
      await _schedule(
        id: _idCord,
        when: when,
        copy: _ReminderCopy(
          title: state == CordState.repairable
              ? l.notifCordRepairTitle(c.partnerFirstName)
              : l.notifCordFrayTitle(c.partnerFirstName),
          body: l.notifCordBody(steps),
          action: ReminderAction.league,
          priority: 2,
        ),
      );
    } catch (e, st) {
      quietError(e, st, 'notify:cord');
    }
  }

  /// Propósito do grupo: 7h no dia que abre e 19h se o dia de hoje ainda
  /// falta. Ids próprios (fora de [_allIds]): o sync geral não apaga.
  static const _idPlanBase = 112;
  static const _planSlots = 4;

  Future<void> syncGroupPlan({
    required RoomPlan? plan,
    required Set<int> done,
    required bool enabled,
  }) async {
    await init();
    if (!_available || !_initialized) return;
    for (var i = 0; i < _planSlots; i++) {
      try {
        await _plugin.cancel(_idPlanBase + i);
      } catch (e, st) {
        quietError(e, st, 'notify:plan-cancel');
      }
    }
    if (plan == null || !enabled) return;
    final l = L10n.current;
    final now = tz.TZDateTime.now(tz.local);
    final today = planYmd(DateTime.now());
    var slot = 0;
    try {
      final t = plan.today();
      if (t != null && !done.contains(t.n)) {
        final evening = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          19,
        );
        if (evening.isAfter(now)) {
          await _schedule(
            id: _idPlanBase + slot++,
            when: evening,
            copy: _ReminderCopy(
              title: l.notifPlanEveningTitle(t.n),
              body: l.notifPlanEveningBody(plan.title),
              action: ReminderAction.league,
              priority: 2,
            ),
          );
        }
      }
      for (final d in plan.days) {
        if (slot >= _planSlots) break;
        if (d.date.compareTo(today) <= 0) continue;
        final date = parsePlanYmd(d.date)!;
        await _schedule(
          id: _idPlanBase + slot++,
          when: tz.TZDateTime(tz.local, date.year, date.month, date.day, 7),
          copy: _ReminderCopy(
            title: l.notifPlanDayTitle(d.n, plan.total),
            body: l.notifPlanDayBody(plan.title),
            action: ReminderAction.league,
            priority: 2,
          ),
        );
      }
    } catch (e) {
      debugPrint('Lembrete do propósito: $e');
    }
  }

  Future<void> _cancelAll() async {
    for (final id in _allIds) {
      await _plugin.cancel(id);
    }
  }

  /// Mesmo relógio local, [days] dias depois. Somar `Duration(days: 1)`
  /// soma 24 h e, na virada do horário de verão (EUA, Europa), o lembrete
  /// cairia uma hora antes ou depois — e o diário repetiria na hora errada.
  static tz.TZDateTime _plusDays(tz.TZDateTime t, int days) =>
      tz.TZDateTime(tz.local, t.year, t.month, t.day + days, t.hour, t.minute);

  tz.TZDateTime _nextSlot(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now.add(const Duration(minutes: 2)))) {
      scheduled = _plusDays(scheduled, 1);
    }
    return scheduled;
  }

  tz.TZDateTime _daysFromNow(int days, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day + days,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now.add(const Duration(minutes: 2)))) {
      scheduled = _plusDays(scheduled, 1);
    }
    return scheduled;
  }

  tz.TZDateTime _nextWeekday(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    while (scheduled.weekday != weekday ||
        !scheduled.isAfter(now.add(const Duration(minutes: 2)))) {
      scheduled = _plusDays(scheduled, 1);
    }
    return scheduled;
  }

  /// Alinha lembretes ao fuso do aparelho (mesmo critério do progresso diário).
  Future<void> _configureLocalTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
      return;
    } catch (_) {
      /* tenta fallback */
    }
    try {
      tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));
    } catch (_) {
      /* tz.local permanece o padrão */
    }
  }
}
