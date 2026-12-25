import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home_lab_screen.dart';
import '../data/season_walk_routes.dart';
import '../data/trail_repository.dart';
import '../l10n/app_language.dart';
import '../data/season_walk_catalog.dart';
import '../models/advent_prize.dart';
import '../models/corner_challenge.dart';
import '../services/scene_checkpoint_service.dart';
import '../services/advent_prize_service.dart';
import '../widgets/journey.dart';
import '../widgets/whats_new_sheet.dart';
import '../widgets/advent_prize_card.dart';
import '../widgets/companion_cord.dart';
import '../services/referral_rewards_service.dart';
import '../services/app_update_service.dart';
import '../services/backend_service.dart';
import '../services/moderation_notice_service.dart';
import '../services/invite_link_service.dart';
import '../services/companion_service.dart';
import '../services/corner_service.dart';
import '../services/home_widget_service.dart';
import '../services/invite_deep_link_service.dart';
import '../services/league_service.dart';
import '../services/medal_engagement_service.dart';
import '../services/notification_service.dart';
import '../services/progress_service.dart';
import '../services/remote_config_service.dart';
import 'fornalha_screen.dart';
import '../services/room_service.dart';
import '../services/subscription_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/day_phase.dart';
import '../utils/guest_gate.dart';
import '../utils/liturgical_calendar.dart';
import '../widgets/juntos_inbox.dart';
import '../widgets/app_update_sheet.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/corner_burst.dart';
import '../widgets/home_brand_backdrop.dart';
import '../widgets/immersive_background.dart';
import '../widgets/main_bottom_nav.dart';
import '../widgets/shell_tab_scope.dart';
import '../widgets/top_bar.dart';
import '../widgets/family_plan.dart';
import '../widgets/plus_code.dart';
import '../widgets/trail_gift.dart';
import '../widgets/ui_primitives.dart';
import '../widgets/set_piece.dart';
import '../services/content_catalog_service.dart';
import '../utils/quiet_error.dart';
import 'bible_screen.dart';
import 'home_screen.dart';
import 'league_screen.dart';
import 'me_screen.dart';
import 'memory_screen.dart';
import 'bible_reading_plan_screen.dart';
import 'practice_screen.dart';
import 'weekly_review_screen.dart';
import 'settings_screen.dart';
import 'trilhas_screen.dart';
import 'trail_map_screen.dart';

class MainShell extends StatefulWidget {
  /// Se definido, abre o mapa dessa trilha após o primeiro frame
  /// (ex.: onboarding → Gênesis).
  final String? initialTrailSlug;

  const MainShell({super.key, this.initialTrailSlug});

  /// Shell ativo — rotas empilhadas usam pra voltar à aba Hoje.
  static _MainShellState? _active;

  /// Fecha rotas acima e mostra a aba Hoje.
  static void goToday() => _active?._goToday();

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  int _index = 0;

  /// Cada toque em Juntos no menu pede a aba Caravana de novo.
  int _caravanaVisit = 0;
  int _desafioVisit = 0;

  /// Sobe a cada ida da Home ao grupo: a aba Juntos abre em Grupos.
  int _gruposVisit = 0;

  /// Sobe a cada ida da Home à dupla: a aba Juntos abre em Companhia.
  int _companionVisit = 0;

  /// Sobe a cada ida da Home aos planos: a aba Bíblia abre em Leitura.
  int _planosVisit = 0;

  /// Abas já montadas. A aberta monta na hora; as demais entram uma por vez
  /// depois que a Home assenta — a 1ª abertura não constrói as cinco juntas.
  final Set<int> _built = {};
  Timer? _warmTimer;
  static const _warmOrder = [1, 3, 2, 4];

  void _warmNextTab() {
    _warmTimer = null;
    if (!mounted) return;
    final next = _warmOrder.where((i) => !_built.contains(i)).firstOrNull;
    if (next == null) return;
    setState(() => _built.add(next));
    _warmTimer = Timer(const Duration(milliseconds: 350), _warmNextTab);
  }

  Widget _lazyTab(int index, Widget Function() build) {
    if (!_built.contains(index)) return const SizedBox.shrink();
    // Trocar o idioma recria as abas guardadas no IndexedStack (textos
    // lidos em initState/L10n.current). Ajustes fica de fora: é onde o
    // idioma muda, e já lê tudo por context.l10n.
    final child = index == 4
        ? build()
        : KeyedSubtree(key: ValueKey(_languageCode), child: build());
    // Coberta por cena / celebração / folha, nenhuma aba está à vista:
    // congela também a do índice (sem rebuild nem ticker por baixo).
    final active = _index == index && _routeCurrent;
    return ShellTabScope(
      active: active,
      child: TickerMode(
        enabled: active,
        child: Appearance(
          style: Appearance.of(context).withPlace(_placeTint(index)),
          mode: context.read<ProgressService>().settings.appearanceMode,
          child: child,
        ),
      ),
    );
  }

  /// Tom de cada aba dentro da tela — o mesmo da pílula ativa do nav.
  /// Hoje fica neutro: a lâmpada é vizinha do ouro de ação e recompensa.
  static Color? _placeTint(int index) => switch (index) {
    1 => AppRoles.navTrails,
    2 => AppRoles.navBible,
    3 => AppRoles.navTogether,
    4 => AppRoles.navSettings,
    _ => null,
  };

  String _languageCode = 'pt';
  bool _routeCurrent = true;
  bool _medalCheckPending = false;

  /// Presente do Advento subiu com uma cena por cima: celebra ao voltar.
  bool _adventCheckPending = false;

  void _onAdventPrize() {
    if (!mounted) return;
    if (!_routeCurrent) {
      _adventCheckPending = true;
      return;
    }
    unawaited(
      maybeCelebrateAdventPrize(context, SeasonWalkCatalog.current().id),
    );
  }

  /// Já avisou que o passe de trilha espera o login (uma vez por sessão).
  bool _trailGiftWaitShown = false;

  /// Visitante já foi levado a salvar a caminhada (uma vez por shell).
  bool _guestSaveShown = false;

  /// Visitante que terminou a 1ª cena (ou voltou ao app depois dela): uma
  /// vez por shell, a tela de salvar abre por cima. "Agora não" volta para
  /// a Home; cena nova pede a conta de novo (GuestGate).
  void _maybeAskGuestToSave() {
    if (_guestSaveShown || !mounted || !_routeCurrent) return;
    final backend = context.read<BackendService>();
    if (backend.isSignedIn ||
        backend.isInitializing ||
        !backend.isFirebaseReady) {
      return;
    }
    final progress = context.read<ProgressService>();
    if (!GuestGate.walked(progress)) return;
    _guestSaveShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      unawaited(progress.persistLocalCache());
      // Sozinha, no máximo 1×/dia — depois só quando ele pedir (cena nova,
      // assinar, Juntos, Ajustes).
      if (!await GuestGate.takeDailyPrompt()) return;
      if (!mounted) return;
      Navigator.of(
        context,
        rootNavigator: true,
      ).push(GuestGate.saveRoute(context, reason: 'first_scene'));
    });
  }

  final _repo = TrailRepository();
  Timer? _phaseTimer;
  Timer? _presenceTimer;
  bool _presenceSyncing = false;
  AppearanceLook? _lastLook;
  DayPhase? _lastClockPhase;

  ProgressService? _progressRef;
  BackendService? _backendRef;
  CornerService? _cornerRef;

  /// Evita fetch duplicado se o SO dispara vários `resumed` em sequência.
  bool _resumeHydrateInFlight = false;
  DateTime? _lastResumeHydrateAt;
  static const _resumeHydrateMinInterval = Duration(seconds: 20);

  /// Virada da estação litúrgica: a primeira abertura depois dela abre
  /// como um grande momento (luz da estação, nome e frase).
  Future<void> _maybeSeasonTurn() async {
    final moment = LiturgicalCalendar.momentFor();
    if (!await SetPieceMemory.seasonTurned(moment.season.name)) return;
    await Future<void>.delayed(AppMotion.slow);
    if (!mounted) return;
    await showSetPiece(
      context,
      SetPiece(
        eyebrow: context.l10n.setPieceSeasonEyebrow,
        title: moment.title,
        line: moment.subtitle,
        glyph: CinematicGlyph.calendar,
        light: LiturgicalCalendar.accentOf(moment.season),
        cta: context.l10n.commonContinue,
        sound: SetPieceSound.complete,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    MainShell._active = this;
    WidgetsBinding.instance.addObserver(this);
    // Cena parada no meio: Hoje e Explorar leem daqui.
    unawaited(SceneCheckpointService.instance.refreshLatest());
    AdventPrizeService.instance.addListener(_onAdventPrize);
    _lastClockPhase = DayPhaseHelper.current();
    _phaseTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      final mode = context.read<ProgressService>().settings.appearanceMode;
      final look = AppearanceStyle.resolve(mode).look;
      final clockPhase = DayPhaseHelper.current();
      // Look (tema) ou fase do relógio (saudação) mudou.
      if (look != _lastLook || clockPhase != _lastClockPhase) {
        setState(() {
          _lastLook = look;
          _lastClockPhase = clockPhase;
        });
      }
    });
    InviteDeepLinkService.instance.addListener(_onInviteDeepLink);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Estação nova primeiro; depois, uma vez por versão, as novidades.
      unawaited(
        _maybeSeasonTurn().then((_) {
          if (mounted) return WhatsNew.maybeShow(context);
        }),
      );
      _progressRef = context.read<ProgressService>();
      _progressRef!.addListener(_onProgressChanged);
      _backendRef = context.read<BackendService>();
      _backendRef!.addListener(_onBackendChanged);
      _cornerRef = context.read<CornerService>();
      _cornerRef!.addListener(_onCornerChanged);
      _flushCloudSave();
      _syncReminders();
      // As outras abas só depois que a Home pinta: montar Explorar (todas
      // as trilhas) e Bíblia (~4 MB) junto com o catálogo segurava o
      // esqueleto da Home em aparelho fraco. Sem Home (abriu noutra aba),
      // o prazo libera.
      unawaited(
        HomeScreen.firstPaint.future
            .timeout(const Duration(seconds: 8), onTimeout: () {})
            .then((_) {
              if (!mounted || _warmTimer != null) return;
              _warmTimer = Timer(
                const Duration(milliseconds: 800),
                _warmNextTab,
              );
            }),
      );
      NotificationService.instance.onAction = _handleReminderAction;
      NotificationService.instance.onRemoteToken = (token) {
        context.read<BackendService>().saveFcmToken(token);
      };
      NotificationService.instance.onRemoteNudge = () {
        unawaited(context.read<CompanionService>().refresh());
        unawaited(context.read<CornerService>().refresh());
      };
      unawaited(
        NotificationService.instance.initRemote(
          requestPermission:
              _progressRef?.notificationsPrompted == true &&
              _progressRef?.settings.notifications == true,
        ),
      );
      unawaited(RemoteConfigService.instance.init());
      _onBackendChanged();
      unawaited(_checkReferralReward());
      final pending = NotificationService.instance.takePendingAction();
      if (pending != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _handleReminderAction(pending);
        });
      }
      final trail = widget.initialTrailSlug;
      if (trail != null && trail.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openTrail(trail);
        });
      }
      unawaited(_maybePromptAppUpdate());
      _openJuntosIfInvitePending();
      _openFornalhaIfPending();
      unawaited(_redeemWebPurchaseIfPending());
      unawaited(_joinFamilyIfPending());
      MedalEngagementService.instance.scheduleCheck(context);
    });
  }

  void _onBackendChanged() {
    final backend = _backendRef;
    if (backend == null || !backend.isActive) return;
    NotificationService.instance.emitRemoteToken();
    // Roteiro da Caminhada: o banco pode trocar a cena de um dia.
    unawaited(
      SeasonWalkRoutes.instance.refresh([
        for (final c in SeasonWalkCatalog.all()) c.id,
      ]),
    );
    // Passe aberto antes do login (ou na partida a frio) espera a conta.
    unawaited(_redeemTrailGiftIfPending());
    unawaited(_redeemPlusCodeIfPending());
    unawaited(_joinFamilyIfPending());
    unawaited(_claimInviteLinkIfPending());
    // Aviso da equipe ou nome trocado pela moderação (uma vez por sessão).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ModerationNoticeService.instance.showPending(context));
      }
    });
  }

  void _onInviteDeepLink() {
    if (!mounted) return;
    _openJuntosIfInvitePending();
    _openFornalhaIfPending();
    unawaited(_redeemWebPurchaseIfPending());
    unawaited(_redeemTrailGiftIfPending());
    unawaited(_redeemPlusCodeIfPending());
    unawaited(_joinFamilyIfPending());
    unawaited(_claimInviteLinkIfPending());
  }

  bool _inviteLinkClaiming = false;

  /// Link pessoal de convite (deep link ou Install Referrer). Sem conta, o
  /// código fica no disco e o resgate roda depois do login, sem aviso.
  Future<void> _claimInviteLinkIfPending() async {
    final links = InviteDeepLinkService.instance;
    final code = links.pendingInviteLinkCode;
    if (code == null || _inviteLinkClaiming) return;
    final backend = context.read<BackendService>();
    if (!backend.isActive || GuestGate.isGuest(context)) return;
    _inviteLinkClaiming = true;
    try {
      final (result, name) = await InviteLinkService.instance.claim(code);
      if (result == InviteLinkClaim.retryLater) return;
      links.clearInviteLinkCode(code);
      if (result == InviteLinkClaim.attributed && name.isNotEmpty && mounted) {
        await showAppToastFor(
          context,
          message: context.l10n.inviteLinkJoined(name),
          glyph: CinematicGlyph.people,
        );
      }
    } finally {
      _inviteLinkClaiming = false;
    }
    // Chegou outro link durante o resgate: resgata agora.
    final next = links.pendingInviteLinkCode;
    if (next != null && next != code && mounted) {
      unawaited(_claimInviteLinkIfPending());
    }
  }

  /// Já avisou que o convite de família espera o login (uma vez por sessão).
  bool _familyWaitShown = false;

  /// Convite para o Casal/Família de alguém. Sem conta, espera o login.
  Future<void> _joinFamilyIfPending() async {
    final links = InviteDeepLinkService.instance;
    if (links.pendingFamilyCode == null) return;
    final backend = context.read<BackendService>();
    if (!backend.isActive || GuestGate.isGuest(context)) {
      if (!backend.isInitializing && !_familyWaitShown) {
        _familyWaitShown = true;
        await showAppToastFor(
          context,
          message: context.l10n.familyErrorNeedsAccount,
          glyph: CinematicGlyph.people,
          tone: AppToastTone.warn,
        );
      }
      return;
    }
    final code = links.takePendingFamilyCode();
    if (code == null) return;
    await joinFamilyByCode(context, code);
  }

  /// Passe de trilha: alguém com o Peregrino+ liberou uma trilha. Sem
  /// conta, o código fica guardado e o resgate roda depois do login.
  Future<void> _redeemTrailGiftIfPending() async {
    final links = InviteDeepLinkService.instance;
    if (links.pendingTrailGiftCode == null) return;
    final backend = context.read<BackendService>();
    if (!backend.isActive) {
      if (!backend.isInitializing && !_trailGiftWaitShown) {
        _trailGiftWaitShown = true;
        await showAppToastFor(
          context,
          message: context.l10n.trailGiftNeedsAccount,
          glyph: CinematicGlyph.gift,
          tone: AppToastTone.warn,
        );
      }
      return;
    }
    final code = links.takePendingTrailGiftCode();
    if (code == null) return;
    await redeemTrailGiftLink(context, code);
  }

  /// Código de Peregrino+ digitado como visitante: resgata com a conta.
  Future<void> _redeemPlusCodeIfPending() async {
    final links = InviteDeepLinkService.instance;
    if (links.pendingPlusCode == null) return;
    final backend = context.read<BackendService>();
    if (!backend.isActive || GuestGate.isGuest(context)) return;
    final code = links.takePendingPlusCode();
    if (code == null) return;
    await redeemPlusCode(context, code);
  }

  /// Peregrino+ comprado no site: o link de resgate liga a compra à conta.
  Future<void> _redeemWebPurchaseIfPending() async {
    // Visitante: o link fica guardado e a tela de salvar abre; depois do
    // login o shell novo resgata.
    if (GuestGate.isGuest(context)) {
      if (!InviteDeepLinkService.instance.hasPendingWebPurchaseLink) return;
      await GuestGate.requireAccount(context, reason: 'web_purchase');
      return;
    }
    final link = InviteDeepLinkService.instance.takePendingWebPurchaseLink();
    if (link == null) return;
    final outcome = await context.read<SubscriptionService>().redeemWebPurchase(
      link,
    );
    if (!mounted) return;
    final l10n = context.l10n;
    final ok = outcome == WebRedeemOutcome.success;
    showAppToastFor(
      context,
      message: switch (outcome) {
        WebRedeemOutcome.success => l10n.webRedeemDone,
        WebRedeemOutcome.needsAccount => l10n.webRedeemNeedsAccount,
        WebRedeemOutcome.otherAccount => l10n.webRedeemOtherAccount,
        WebRedeemOutcome.invalid => l10n.webRedeemInvalid,
        WebRedeemOutcome.expired => l10n.webRedeemExpired(
          context.read<SubscriptionService>().lastRedeemEmail ?? '',
        ),
        WebRedeemOutcome.failed => l10n.webRedeemFailed,
      },
      glyph: ok ? CinematicGlyph.gift : CinematicGlyph.lamp,
      tone: ok ? AppToastTone.accent : AppToastTone.warn,
    );
  }

  /// Link da Fornalha: abre a do dia (com a Fornalha ligada; senão fica na
  /// Home, sem erro).
  void _openFornalhaIfPending() {
    if (!InviteDeepLinkService.instance.takeWantFornalha()) return;
    if (!RemoteConfigService.instance.fornalhaEnabled) return;
    setState(() => _index = 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) openFornalha(context);
    });
  }

  void _openJuntosIfInvitePending() {
    final links = InviteDeepLinkService.instance;
    final openTab = links.takeWantJuntosTab();
    if (!openTab &&
        links.pendingCompanionCode == null &&
        links.pendingRoomCode == null) {
      return;
    }
    setState(() {
      _index = 3;
    });
  }

  Future<void> _maybePromptAppUpdate() async {
    final status = await AppUpdateService.checkForPrompt();
    if (!mounted || status == null) return;
    await showAppUpdateSheet(context, status);
  }

  void _syncReminders() {
    final progress = _progressRef;
    if (progress == null) return;
    if (!progress.isLoaded) {
      void once() {
        if (!progress.isLoaded) return;
        progress.removeListener(once);
        NotificationService.instance.syncFromProgress(progress);
        HomeWidgetService.syncFromProgress(progress);
        unawaited(JourneyMemory.seed(progress.steps));
      }

      progress.addListener(once);
      return;
    }
    NotificationService.instance.syncFromProgress(progress);
    HomeWidgetService.syncFromProgress(progress, immediate: true);
    unawaited(JourneyMemory.seed(progress.steps));
  }

  void _flushCloudSave() {
    if (!mounted) return;
    final progress = _progressRef;
    if (progress == null) return;
    context.read<BackendService>().saveNow(
      progress,
      LeagueService.weekKey(),
      roomCode: context.read<RoomService>().activeCode,
      league: context.read<LeagueService>(),
    );
  }

  void _onProgressChanged() {
    if (!mounted) return;
    final progress = _progressRef;
    if (progress == null) return;
    _maybeAskGuestToSave();
    context.read<BackendService>().scheduleSave(
      progress,
      LeagueService.weekKey(),
      roomCode: context.read<RoomService>().activeCode,
      league: context.read<LeagueService>(),
    );
    if (progress.walkedToday) {
      // Uma ação dispara vários notify; junta num só sync (Firestore +
      // refresh da companhia) em vez de um por notify.
      _presenceTimer?.cancel();
      _presenceTimer = Timer(const Duration(milliseconds: 1500), () {
        if (!mounted || _presenceSyncing) return;
        _presenceSyncing = true;
        unawaited(
          _syncCompanionAndCelebrateReferral(
            progress,
          ).whenComplete(() => _presenceSyncing = false),
        );
      });
    }
    HomeWidgetService.syncFromProgress(progress);
    if (context.read<BackendService>().isSignedIn &&
        progress.hasSeenOnboarding &&
        !progress.postSceneQuiet) {
      // Com cena / festa por cima, cada resposta refazia o perfil inteiro
      // na UI thread. Guarda e confere uma vez ao voltar ao shell.
      if (_routeCurrent) {
        MedalEngagementService.instance.scheduleCheck(context);
      } else {
        _medalCheckPending = true;
      }
    }
  }

  /// Alguém assinou o Peregrino+ por um convite desta pessoa: avisa uma
  /// vez por mês ganho (functions/referral.js grava o saldo).
  Future<void> _checkReferralReward() async {
    // Presente do Advento: a prova da cena chega segundos depois; ao voltar
    // ao shell, relê e celebra uma vez cada subida.
    final adventId = SeasonWalkCatalog.current().id;
    if (AdventPrizeConfig.forCampaign(adventId) != null) {
      await AdventPrizeService.instance.refresh(adventId);
      if (!mounted) return;
      await maybeCelebrateAdventPrize(context, adventId);
      if (!mounted) return;
    }
    final uid = context.read<BackendService>().uid;
    final reward = await ReferralRewardsService.instance.refresh(uid);
    if (!mounted || reward == null) return;
    final l10n = context.l10n;
    final named = reward.name.trim().isNotEmpty;
    final message = reward.kept
        ? (named
              ? l10n.referralRewardKept(reward.name)
              : l10n.referralRewardKeptAnon)
        : (named
              ? l10n.referralRewardGranted(reward.name)
              : l10n.referralRewardGrantedAnon);
    if (!reward.kept) {
      // O mês promocional entra pelo RevenueCat: relê o entitlement.
      unawaited(context.read<SubscriptionService>().refreshCustomerInfo());
    }
    showAppToastFor(context, message: message, glyph: CinematicGlyph.gift);
  }

  Future<void> _syncCompanionAndCelebrateReferral(
    ProgressService progress,
  ) async {
    final result = await context.read<CompanionService>().syncPresence(
      progress,
    );
    if (!mounted || !result.hasFeedback) return;
    final messages = <String>[
      if (result.referralCodes.isNotEmpty)
        context.l10n.shellReferralBonus(
          result.referralCodes.length,
          result.referralCodes.length *
              ProgressService.referralFirstMissionBonus,
        ),
      if (result.cord case final cord?) cordPayoutMessage(context, cord),
    ];
    if (messages.isEmpty) return;
    showAppToastFor(
      context,
      message: messages.join(' · '),
      glyph: CinematicGlyph.gift,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      unawaited(TtsService.instance.stop());
      SceneCheckpointService.instance.noteAppPaused();
      _flushCloudSave();
      _syncReminders();
      final progress = _progressRef;
      if (progress != null) {
        unawaited(progress.persistLocalCache());
        HomeWidgetService.syncFromProgress(progress, immediate: true);
      }
    }
    if (state == AppLifecycleState.resumed) {
      // Volta ao app: a vez da Home (oferta, baú, medalha) reabre.
      _progressRef?.clearPostSceneQuiet();
      SceneCheckpointService.instance.noteAppResumed();
      // App ficou aberto na virada do dia/semana: vira antes de mostrar.
      final progress = _progressRef;
      if (progress != null) unawaited(progress.rolloverIfNeeded());
      final pending = NotificationService.instance.takePendingAction();
      if (pending != null) _handleReminderAction(pending);
      _syncReminders();
      // Outro aparelho pode ter avançado na nuvem enquanto este ficou aberto.
      unawaited(_syncCloudOnResume());
      // Se a 1ª busca de configuração falhou (sem rede), tenta de novo.
      unawaited(RemoteConfigService.instance.init());
      unawaited(_checkReferralReward());
    }
  }

  /// Re-lê `users/{uid}` e só depois fecha a semana da liga.
  Future<void> _syncCloudOnResume() async {
    if (!mounted) return;
    final progress = _progressRef;
    if (progress == null || !progress.isLoaded) return;

    final now = DateTime.now();
    final last = _lastResumeHydrateAt;
    if (_resumeHydrateInFlight ||
        (last != null && now.difference(last) < _resumeHydrateMinInterval)) {
      return;
    }

    _resumeHydrateInFlight = true;
    try {
      final backend = context.read<BackendService>();
      final league = context.read<LeagueService>();
      final rooms = context.read<RoomService>();
      if (!backend.isActive) return;

      // Sem o grupo no save do pull: se saí ou troquei de grupo noutro
      // aparelho, ele recriaria meu membro no grupo antigo. O grupo entra
      // no save reagendado depois de seguir a nuvem.
      final pulled = await backend.pullLatestProgress(progress, league: league);
      if (!mounted) return;
      _lastResumeHydrateAt = DateTime.now();
      await rooms.followCloudRoom(progress);
      if (!mounted) return;
      if (pulled == BackendService.hydrateFromCloud ||
          pulled == BackendService.hydrateFromLegacy) {
        backend.scheduleSave(
          progress,
          LeagueService.weekKey(),
          roomCode: rooms.activeCode,
          league: league,
        );
      }

      unawaited(_syncCompanionAndCelebrateReferral(progress));
      final cornerSvc = context.read<CornerService>();
      unawaited(
        cornerSvc.refresh().then(
          (_) => cornerSvc.claimFornalhaResults(progress),
        ),
      );
      rooms.ensureInviteListener();
      context.read<CompanionService>().ensureInviteListener();

      await backend.settleAndSyncLeague(
        progress,
        league,
        roomCode: rooms.activeCode,
      );
    } finally {
      _resumeHydrateInFlight = false;
    }
  }

  /// Quem convidou vê a travessia começar quando descobre que o outro aceitou.
  void _onCornerChanged() {
    final corners = _cornerRef;
    final uid = _backendRef?.uid;
    if (!mounted || corners == null || uid == null) return;
    final reveal = corners.takeAcceptReveal();
    if (reveal == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showCornerBurst(
        context,
        peerName: reveal.peerName(uid),
        peerPhoto: reveal.peerPhoto(uid),
        caption: CornerCopy.acceptedBy(reveal.peerName(uid)),
        kicker: reveal.titleFor(reveal.challengerId),
      );
    });
  }

  void _handleReminderAction(ReminderAction action) {
    if (!mounted) return;
    switch (action) {
      case ReminderAction.home:
        setState(() {
          _index = 0;
        });
      case ReminderAction.league:
        setState(() {
          _index = 3;
        });
      case ReminderAction.practice:
        setState(() {
          _index = 0;
        });
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PracticeScreen()));
      case ReminderAction.memory:
        setState(() {
          _index = 0;
        });
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const MemoryScreen()));
      case ReminderAction.favorites:
      case ReminderAction.weekly:
        _openProfile();
      case ReminderAction.weeklyReview:
        setState(() {
          _index = 0;
        });
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const WeeklyReviewScreen()));
      case ReminderAction.readingPlan:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const BibleReadingPlanScreen()),
        );
      case ReminderAction.fornalha:
        setState(() => _index = 0);
        if (RemoteConfigService.instance.fornalhaEnabled) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) openFornalha(context);
          });
        }
    }
  }

  @override
  void dispose() {
    if (MainShell._active == this) MainShell._active = null;
    WidgetsBinding.instance.removeObserver(this);
    AdventPrizeService.instance.removeListener(_onAdventPrize);
    _phaseTimer?.cancel();
    _presenceTimer?.cancel();
    _warmTimer?.cancel();
    _progressRef?.removeListener(_onProgressChanged);
    InviteDeepLinkService.instance.removeListener(_onInviteDeepLink);
    NotificationService.instance.onAction = null;
    NotificationService.instance.onRemoteNudge = null;
    NotificationService.instance.onRemoteToken = null;
    _backendRef?.removeListener(_onBackendChanged);
    _cornerRef?.removeListener(_onCornerChanged);
    super.dispose();
  }

  void _goToday() {
    if (!mounted) return;
    setState(() => _index = 0);
  }

  void _openTrail(String slug) {
    unawaited(ContentCatalogService.instance.ensureTrailBank(slug));
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => TrailMapScreen(slug: slug)));
  }

  void _openMission(String missionSlug) {
    unawaited(_prefetchMissionBank(missionSlug));
    Navigator.of(context).pushNamed('/lesson', arguments: missionSlug);
  }

  Future<void> _prefetchMissionBank(String missionSlug) async {
    try {
      final trailSlug = await _repo.getTrailSlugForMission(missionSlug);
      if (trailSlug == null || trailSlug.isEmpty) return;
      await ContentCatalogService.instance.ensureTrailBank(trailSlug);
    } catch (e, st) {
      quietError(e, st, 'content:prefetch-bank', report: false);
    }
  }

  void _openProfile() => openMeProfile(context);

  void _goToTrilhas() => setState(() {
    _index = 1;
  });

  Widget _tabTopBar({
    required int index,
    required String userName,
    required String? photoUrl,
    required AppearanceStyle appearance,
    Widget? trailing,
  }) {
    return TopBar(
      trailing: trailing,
      inline: true,
      immersive: true,
      dark: appearance.onDark,
      personalGreeting: index == 0,
      photoUrl: photoUrl,
      onProfileTap: index == 0 ? _openProfile : null,
      showLeading: true,
      // Marca da aba = mesmo tom da aba ativa no nav (MainBottomNav).
      chromeAccent: switch (index) {
        0 => appearance.ink(AppRoles.navToday),
        1 => appearance.ink(AppRoles.navTrails),
        2 => appearance.ink(AppRoles.navBible),
        3 => appearance.ink(AppRoles.navTogether),
        _ => appearance.ink(AppRoles.navSettings),
      },
      leadingGlyph: switch (index) {
        0 => CinematicGlyph.home,
        1 => CinematicGlyph.compass,
        2 => CinematicGlyph.book,
        3 => CinematicGlyph.people,
        _ => CinematicGlyph.tune,
      },
      title: switch (index) {
        0 => userName,
        1 => context.l10n.navTrails,
        2 => context.l10n.navBible,
        3 => context.l10n.navTogether,
        _ => context.l10n.settingsTitle,
      },
      subtitle: switch (index) {
        0 => DayPhaseHelper.greeting(), // relógio — não o tema de aparência
        1 => context.l10n.shellTrailsSubtitle,
        2 => LiturgicalCalendar.momentFor().subtitle,
        3 => context.l10n.shellTogetherSubtitle,
        _ => context.l10n.settingsSubtitle,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Só o que muda o chrome do shell — evita rebuild de todas as abas
    // a cada passo/quest.
    final mode = context.select(
      (ProgressService p) => p.settings.appearanceMode,
    );
    final userName = context.select((ProgressService p) => p.userName);
    final photoUrl = context.select((BackendService b) => b.userPhotoUrl);
    final appearance = AppearanceStyle.resolve(mode);
    _lastLook = appearance.look;
    _built.add(_index);
    // Reconstrói quando uma rota entra ou sai por cima do shell.
    _routeCurrent = ModalRoute.isCurrentOf(context) ?? true;
    _maybeAskGuestToSave();
    if (_routeCurrent && _adventCheckPending) {
      _adventCheckPending = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onAdventPrize();
      });
    }
    if (_routeCurrent && _medalCheckPending) {
      _medalCheckPending = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) MedalEngagementService.instance.scheduleCheck(context);
      });
    }
    // Depende do idioma: o shell reconstrói (e recria as abas) ao trocar.
    _languageCode = Localizations.localeOf(context).languageCode;

    Widget tabBar(int index) => _tabTopBar(
      index: index,
      userName: userName,
      photoUrl: photoUrl,
      appearance: appearance,
    );

    return ImmersiveScaffold(
      mode: mode,
      style: appearance,
      extendBody: true,
      frameBody: false,
      // Trilha STWAY velada sobre o céu, igual em todas as abas — fica
      // fora do _TabFade para não piscar na troca.
      background: Stack(
        fit: StackFit.expand,
        children: [
          AmbientAtmosphere(phase: appearance.phase),
          HomeBrandBackdrop(style: appearance),
        ],
      ),
      body: _TabFade(
        index: _index,
        child: IndexedStack(
          index: _index,
          children: [
            _lazyTab(
              0,
              () => HomeLab.active
                  ? HomeLabScreen(
                      onOpenLeague: () => setState(() => _index = 3),
                      onOpenDesafio: () => setState(() {
                        _desafioVisit++;
                        _index = 3;
                      }),
                    )
                  : HomeScreen(
                      repo: _repo,
                      onOpenMission: _openMission,
                      onOpenTrilhas: _goToTrilhas,
                      onOpenProfile: _openProfile,
                      onOpenBible: () => setState(() => _index = 2),
                      onOpenLeague: () => setState(() => _index = 3),
                      onOpenDesafio: () => setState(() {
                        _desafioVisit++;
                        _index = 3;
                      }),
                      onOpenGroups: () => setState(() {
                        _gruposVisit++;
                        _index = 3;
                      }),
                      onOpenCompanion: () => setState(() {
                        _companionVisit++;
                        _index = 3;
                      }),
                      onOpenPlans: () => setState(() {
                        _planosVisit++;
                        _index = 2;
                      }),
                    ),
            ),
            _lazyTab(
              1,
              () => TrilhasScreen(
                repo: _repo,
                topBar: tabBar(1),
                portalsActive: _index == 1,
              ),
            ),
            _lazyTab(
              2,
              () => CardTopLightScope(
                child: BibleScreen(
                  plansVisit: _planosVisit,
                  topBarBuilder: (search) => _tabTopBar(
                    index: 2,
                    userName: userName,
                    photoUrl: photoUrl,
                    appearance: appearance,
                    trailing: search,
                  ),
                ),
              ),
            ),
            _lazyTab(
              3,
              () => CardTopLightScope(
                child: LeagueScreen(
                  topBar: tabBar(3),
                  active: _index == 3,
                  caravanaVisit: _caravanaVisit,
                  desafioVisit: _desafioVisit,
                  gruposVisit: _gruposVisit,
                  companionVisit: _companionVisit,
                  onOpenOwnProfile: _openProfile,
                  onOpenMission: _openMission,
                  onGoToday: () => setState(() => _index = 0),
                ),
              ),
            ),
            _lazyTab(
              4,
              () => CardTopLightScope(
                child: SettingsScreen(
                  topBar: tabBar(4),
                  onOpenProfile: _openProfile,
                ),
              ),
            ),
          ],
        ),
      ),
      // Builder isola os watch de Juntos: uma novidade só redesenha a barra,
      // não as cinco abas.
      bottomNavigationBar: Builder(
        builder: (context) => MainBottomNav(
          alerts: {if (JuntosInbox.pending(context) > 0) 3},
          currentIndex: _index,
          onTap: (i) => setState(() {
            if (_index == 2 && i != 2) unawaited(TtsService.instance.stop());
            if (i == 3) _caravanaVisit++;
            _index = i;
          }),
          immersive: true,
          dark: appearance.onDark,
          appearance: appearance,
        ),
      ),
    );
  }
}

/// Troca de aba com um fade curto e leve subida — sem recriar as abas
/// (o [IndexedStack] por baixo mantém o estado de cada uma).
class _TabFade extends StatefulWidget {
  final int index;
  final Widget child;

  const _TabFade({required this.index, required this.child});

  @override
  State<_TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<_TabFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppMotion.gentle,
    value: 1,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: AppMotion.enter,
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.15,
    end: 1,
  ).animate(_t);
  late final Animation<Offset> _lift = Tween<Offset>(
    begin: const Offset(0, 10),
    end: Offset.zero,
  ).animate(_t);

  @override
  void didUpdateWidget(covariant _TabFade old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index &&
        !MediaQuery.of(context).disableAnimations) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // FadeTransition não reconstrói as abas a cada frame do fade.
    return FadeTransition(
      opacity: _opacity,
      child: AnimatedBuilder(
        animation: _lift,
        builder: (context, child) =>
            Transform.translate(offset: _lift.value, child: child),
        child: widget.child,
      ),
    );
  }
}
