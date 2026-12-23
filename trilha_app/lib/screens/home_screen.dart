import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/memory_ladder.dart';
import '../data/trail_repository.dart';
import '../data/season_walk_catalog.dart';
import '../data/trail_art.dart';
import 'memory_screen.dart';
import '../data/guided_reading_plans.dart';
import '../l10n/app_language.dart';
import '../models/steps_rules.g.dart';
import '../models/bible_reading_plan.dart';
import '../models/difficulty.dart';
import '../models/room_plan.dart';
import '../models/season_walk.dart';
import '../models/trail.dart';
import '../models/walk_companion.dart';
import '../widgets/fornalha_sheet.dart';
import '../services/fornalha_service.dart';
import '../utils/boot_clock.dart';
import '../utils/guest_gate.dart';
import '../widgets/act_feel.dart';
import '../services/analytics_service.dart';
import '../services/bible_reading_plan_service.dart';
import '../services/bible_service.dart';
import '../services/backend_service.dart';
import 'trail_map_screen.dart';
import '../widgets/one_trail_sheet.dart';
import '../utils/panorama_move.dart';
import '../utils/new_trails.dart';
import '../widgets/new_trail_sheet.dart';
import '../services/companion_service.dart';
import '../services/moderation_service.dart';
import '../services/content_catalog_service.dart';
import '../models/corner_challenge.dart';
import '../services/corner_service.dart';
import '../services/league_service.dart';
import '../services/progress_service.dart';
import '../services/month_close_service.dart';
import '../services/remote_config_service.dart';
import '../services/room_service.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_glyphs.dart';
import '../utils/appearance.dart';
import '../utils/layout_utils.dart';
import '../utils/plus_offers.dart';
import '../utils/liturgical_calendar.dart';
import '../utils/plus_access.dart';
import '../utils/trail_progress.dart';
import '../utils/tomorrow_hook.dart';
import '../widgets/app_sheet.dart';
import '../widgets/season_walk_feature_card.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/cloud_mascot.dart';
import '../widgets/comeback_sheet.dart';
import '../widgets/paused_scene_sheet.dart';
import '../services/scene_checkpoint_service.dart';
import '../widgets/daily_chest_sheet.dart';
import '../widgets/hero_continue_card.dart';
import '../widgets/home_path_light.dart';
import '../widgets/home_path_list.dart';
import '../widgets/home_player_header.dart';
import '../widgets/home_word_card.dart';
import '../widgets/immersive_background.dart';
import '../widgets/offline_curriculum_dialog.dart';
import '../widgets/reminder_prompt_sheet.dart';
import '../widgets/shell_tab_scope.dart';
import '../widgets/streak_repair_banner.dart';
import '../widgets/top_bar.dart';
import '../widgets/ui_primitives.dart';
import '../widgets/wave_hands_overlay.dart';
import '../widgets/plus_billing_banner.dart';
import '../widgets/plus_offer_sheet.dart';
import '../widgets/home_support_banner.dart';
import '../widgets/next_step_card.dart';
import '../widgets/year_review_home_card.dart';
import '../widgets/user_avatar.dart';
import 'bible_reading_plan_screen.dart';
import 'bible_screen.dart';
import 'month_close_screen.dart';
import 'paywall_screen.dart';
import 'practice_screen.dart';
import 'season_walk_screen.dart';
import 'weekly_review_screen.dart';

/// Home — um único trabalho: a próxima cena.
class HomeScreen extends StatefulWidget {
  /// Completa quando a Home pinta com o catálogo pela 1ª vez. O shell só
  /// monta as outras abas depois disso.
  static final Completer<void> firstPaint = Completer<void>();

  final TrailRepository repo;
  final void Function(String missionSlug) onOpenMission;
  final VoidCallback onOpenTrilhas;
  final VoidCallback? onOpenLeague;

  /// Juntos → Companhia → Desafio (linha do Desafio em "Ainda pelo caminho").
  final VoidCallback? onOpenDesafio;

  /// Juntos → Grupos.
  final VoidCallback? onOpenGroups;

  /// Juntos → Companhia (a dupla, linha em "Ainda pelo caminho").
  final VoidCallback? onOpenCompanion;

  /// Bíblia → Leitura (escolher um plano).
  final VoidCallback? onOpenPlans;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenBible;

  const HomeScreen({
    super.key,
    required this.repo,
    required this.onOpenMission,
    required this.onOpenTrilhas,
    this.onOpenLeague,
    this.onOpenDesafio,
    this.onOpenGroups,
    this.onOpenCompanion,
    this.onOpenPlans,
    this.onOpenProfile,
    this.onOpenBible,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();

  /// Home montada: a festa da cena pede a folha "Outros caminhos" a ela.
  static _HomeScreenState? _active;

  /// O último build tinha modos de jogo para hoje (Fornalha, grupo,
  /// Desafio, estação). Sem eles, a festa não oferece "Outros caminhos".
  static bool _hasGamePaths = false;
  static bool get hasGamePaths => _active != null && _hasGamePaths;

  /// Abre "Ainda pelo caminho" numa folha sobre a Home (depois de a festa
  /// voltar para ela).
  static void showGamePaths() {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _active?._showGamePaths(),
    );
  }
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin, ShellTabFreezeMixin {
  List<Trail>? _trails;
  late final AnimationController _fadeIn;
  bool _comebackChecked = false;
  bool _pausedSceneBusy = false;
  bool _reminderChecked = false;
  bool _plusOfferChecked = false;
  bool _firstSceneChecked = false;
  bool _geloTeachChecked = false;
  bool _panoramaMoveChecked = false;
  bool _panoramaMovePending = false;

  /// Revisão do catálogo já olhada para "Trilha nova" (catálogo que chega
  /// depois, no meio da visita, ganha nova olhada).
  int? _newTrailsCheckedRev;
  bool _newTrailsPending = false;
  bool _chestOfferPending = false;
  bool _fornalhaOfferPending = false;
  bool _monthCloseChecked = false;
  bool _monthClosePending = false;
  String? _fornalhaWarmDay;
  String? _fornalhaOfferDay;
  DateTime? _fornalhaFlushAt;
  static const _fornalhaFlushEvery = Duration(minutes: 2);

  /// Uma folha automática por visita à Home: o baú, se veio, segura a
  /// Fornalha para a próxima.
  bool _autoSheetShown = false;
  bool _retryingCatalog = false;

  /// Leitura de hoje no plano, já em texto, e para qual estado do plano ela
  /// foi calculada.
  ({String title, int minutes})? _planReading;
  String? _planReadingKey;
  bool _offlineDialogShown = false;

  /// Monta os modos de jogo no contexto de quem pede (a folha).
  List<HomePathItem> Function(BuildContext)? _gamePaths;

  Future<void> _showGamePaths() async {
    final build = _gamePaths;
    if (!mounted || build == null) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) return;
    final progress = context.read<ProgressService>();
    await showAppSheet<void>(
      context,
      builder: (sheet) => AppSheetPanel(
        child: Builder(
          builder: (context) {
            final items = [
              for (final i in build(context))
                i.withTap(() {
                  Navigator.of(sheet).pop();
                  i.onTap();
                }),
            ];
            if (items.isEmpty) return const SizedBox.shrink();
            return HomePathList(
              items: items,
              sceneDone: progress.daySceneDone,
              underHero: true,
            );
          },
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    HomeScreen._active = this;
    _fadeIn = AnimationController(vsync: this, duration: AppMotion.slow)
      ..forward();
    BootClock.mark('home montada');
    ContentCatalogService.instance.trailsRevision.addListener(
      _onTrailsRevision,
    );
    _load();
  }

  @override
  void dispose() {
    ContentCatalogService.instance.trailsRevision.removeListener(
      _onTrailsRevision,
    );
    if (HomeScreen._active == this) HomeScreen._active = null;
    _fadeIn.dispose();
    super.dispose();
  }

  bool _trailsReloadQueued = false;

  /// Catálogo novo chegou da rede depois da lista do disco: a Home pede de
  /// novo. Sem isso, a próxima cena e o cartão da trilha ficavam na ordem
  /// antiga (ex.: cenas reordenadas no painel) e a cena aberta dali caía
  /// em "bloqueada" na trava, que já olha a ordem nova.
  void _onTrailsRevision() {
    if (_trails == null || _trailsReloadQueued) return;
    _trailsReloadQueued = true;
    Future<void>.delayed(const Duration(milliseconds: 300), () async {
      _trailsReloadQueued = false;
      if (!mounted) return;
      final fresh = await widget.repo.getTrails();
      if (!mounted || _sameTrails(_trails, fresh)) return;
      await _load();
    });
  }

  static bool _sameTrails(List<Trail>? a, List<Trail> b) {
    if (a == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].slug != b[i].slug) return false;
      final x = a[i].missionSlugs, y = b[i].missionSlugs;
      if (x.length != y.length) return false;
      for (var j = 0; j < x.length; j++) {
        if (x[j] != y[j]) return false;
      }
    }
    return true;
  }

  Future<void> _load({bool forceRefresh = false}) async {
    if (forceRefresh) {
      setState(() {
        _retryingCatalog = true;
        _trails = null;
      });
    }
    final trails = await widget.repo.getTrails(forceRefresh: forceRefresh);
    if (mounted) {
      setState(() {
        _trails = trails;
        _retryingCatalog = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        BootClock.mark('home pintada (${trails.length} trilhas)');
        if (!HomeScreen.firstPaint.isCompleted) {
          HomeScreen.firstPaint.complete();
        }
      });
      AnalyticsService.instance.logHomeView();
      if (trails.isEmpty) {
        _maybeShowOfflineDialog();
      } else {
        _offlineDialogShown = false;
        final progress = context.read<ProgressService>();
        final plusOpen = context.read<SubscriptionService>().plusFeaturesOpen;
        final hook = TomorrowHook.resolve(
          trails: trails,
          completed: progress.completedMissions,
          clearedTrailModes: progress.clearedTrailModes,
          trailModes: progress.activeTrailModes,
          pinnedModes: progress.pinnedTrailDifficulties,
          chosenAt: progress.trailChosenAt,
          seeded: progress.trailChoicesSeeded,
          completedOn: progress.missionCompletedOn,
          borrowed: progress.borrowedMissions,
          plusOpen: plusOpen,
        );
        if (hook != null) {
          unawaited(() async {
            final hydrated = await hook.withReaderVerse();
            await progress.setNextScene(
              title: hydrated.title,
              tease: hydrated.trailer,
            );
          }());
          // Banco da trilha ativa em background — abrir cena não espera Firestore.
          final active = TrailProgress.findActiveTrail(
            trails,
            progress.completedMissions,
            clearedTrailModes: progress.clearedTrailModes,
            trailModes: progress.activeTrailModes,
            pinnedModes: progress.pinnedTrailDifficulties,
            borrowed: progress.borrowedMissions,
            plusOpen: plusOpen,
          );
          if (active != null) {
            unawaited(
              ContentCatalogService.instance.ensureTrailBank(active.slug),
            );
          }
        } else {
          // Sem cena para prometer: o lembrete e o widget não ficam com a
          // promessa antiga (ex.: cena do Advento fora da vaga).
          unawaited(progress.setNextScene(title: '', tease: ''));
        }
      }
    }
  }

  void _maybeShowOfflineDialog() {
    if (_offlineDialogShown || !mounted) return;
    _offlineDialogShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || (_trails?.isNotEmpty ?? false)) return;
      final ok = await showOfflineCurriculumDialog(
        context,
        onRetry: () async {
          final trails = await widget.repo.getTrails(forceRefresh: true);
          if (mounted) {
            setState(() {
              _trails = trails;
              _retryingCatalog = false;
            });
          }
          return trails.isNotEmpty;
        },
      );
      if (!mounted) return;
      if (!ok) {
        // Permite reabrir o diálogo no próximo retry da card.
        _offlineDialogShown = false;
      }
    });
  }

  /// Voltou ao app com uma cena parada no meio: a folha do Anan lembra
  /// onde parou e leva de volta. 1× por abertura do app (ou depois de
  /// [SceneCheckpointService.nudgeAfterAway] fora); cede a vez à 1ª cena e
  /// à folha de retorno, que já leva à cena parada.
  void _maybeShowPausedScene(ProgressService progress) {
    final svc = SceneCheckpointService.instance;
    if (!svc.nudgeDue || _pausedSceneBusy) return;
    if (progress.pendingOpenFirstScene || progress.postSceneQuiet) return;
    if (progress.shouldShowComeback) {
      svc.markNudged();
      return;
    }
    _pausedSceneBusy = true;
    unawaited(() async {
      try {
        final cp = await svc.refreshLatest();
        if (cp == null) {
          svc.markNudged();
          return;
        }
        final mission = await widget.repo.getMissionBySlug(cp.missionSlug);
        final trailSlug = await widget.repo.getTrailSlugForMission(
          cp.missionSlug,
        );
        final trail = trailSlug == null
            ? null
            : await widget.repo.getTrailBySlug(trailSlug);
        if (!mounted || mission == null || !svc.nudgeDue) return;
        final route = ModalRoute.of(context);
        if (route == null || !route.isCurrent) return;
        svc.markNudged();
        final total = cp.exerciseIds.length.clamp(1, 999);
        await showPausedSceneSheet(
          context,
          missionSlug: cp.missionSlug,
          trailSlug: trailSlug,
          sceneTitle: mission.localizedTitle,
          trailTitle: trail?.localizedTitle ?? '',
          act: (cp.index + 1).clamp(1, total),
          total: total,
          onContinue: () => widget.onOpenMission(cp.missionSlug),
        );
      } finally {
        _pausedSceneBusy = false;
      }
    }());
  }

  void _maybeShowComeback(ProgressService progress, {String? missionSlug}) {
    if (_comebackChecked) return;
    if (!progress.shouldShowComeback) {
      _comebackChecked = true;
      return;
    }
    _comebackChecked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showComebackSheet(
        context,
        onContinue: () {
          if (missionSlug != null) {
            widget.onOpenMission(missionSlug);
          } else {
            widget.onOpenTrilhas();
          }
        },
      );
    });
  }

  void _maybePromptReminders(ProgressService progress) {
    if (_reminderChecked) return;
    if (progress.notificationsPrompted) {
      _reminderChecked = true;
      return;
    }
    if (progress.postSceneQuiet) return;
    final first = progress.firstLessonDate;
    if (first == null || first.isEmpty) return;
    if (progress.shouldShowComeback) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (progress.notificationsPrompted) {
        _reminderChecked = true;
        return;
      }
      final route = ModalRoute.of(context);
      if (route == null || !route.isCurrent) return;
      if (_reminderChecked) return;
      _reminderChecked = true;
      showReminderPromptSheet(context, source: 'home');
    });
  }

  /// Oferta do Peregrino+ (1×/semana, cada uma uma vez), só sem outra folha.
  void _maybeOfferPlus(ProgressService progress) {
    if (_plusOfferChecked) return;
    if (progress.shouldShowComeback || !progress.notificationsPrompted) return;
    if (progress.postSceneQuiet) return;
    _plusOfferChecked = true;
    final sub = context.read<SubscriptionService>();
    unawaited(() async {
      final state = await loadPlusOfferState();
      final week = LeagueService.weekKey();
      final kind = PlusOffers.pick(
        today: DateTime.now(),
        paid: sub.isPeregrinoPlus,
        storeReady: sub.canPurchase,
        scenesDone: progress.playedMissions.length,
        accountAgeDays: progress.accountAgeDays,
        promoUntil: sub.launchPromoDate,
        shown: state.shown,
        lastOfferWeek: state.lastWeek,
        thisWeek: week,
        plusEndedAt: sub.lastPlusEndedAt,
      );
      if (kind == null || !mounted) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isCurrent) return;
      await showPlusOfferSheet(
        context,
        kind: kind,
        week: week,
        promoUntil: sub.launchPromoDate,
      );
    }());
  }

  /// Pós-onboarding: abre a 1ª cena sem esperar o toque no herói.
  void _maybeOpenFirstScene(ProgressService progress, String? missionSlug) {
    if (_firstSceneChecked) return;
    if (!progress.pendingOpenFirstScene) {
      _firstSceneChecked = true;
      return;
    }
    final slug = (missionSlug ?? '').trim();
    // Catálogo ainda carregando — tenta de novo no próximo frame.
    if (slug.isEmpty) return;
    if (!progress.takePendingOpenFirstScene()) {
      _firstSceneChecked = true;
      return;
    }
    _firstSceneChecked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isCurrent) return;
      widget.onOpenMission(slug);
    });
  }

  /// Principal / secundária / presente — os rótulos só quando há mais de
  /// uma das minhas no carrossel (uma só não precisa de rótulo). [principal]
  /// vem sempre, para o carrossel abrir nela.
  ({Map<String, String> labels, String? principal}) _trailRoles(
    ProgressService progress,
    List<Trail> trails,
    List<Trail> shown,
  ) {
    final l10n = context.l10n;
    final mine = TrailProgress.myTrails(
      trails,
      progress.completedMissions,
      chosenAt: progress.trailChosenAt,
      seeded: progress.trailChoicesSeeded,
      clearedTrailModes: progress.clearedTrailModes,
      trailModes: progress.activeTrailModes,
      pinnedModes: progress.pinnedTrailDifficulties,
      completedOn: progress.missionCompletedOn,
      borrowed: progress.borrowedMissions,
    );
    final roles = <String, String>{};
    String? principal;
    for (final t in mine) {
      if (!shown.any((s) => s.slug == t.slug)) continue;
      if (PlusAccess.giftedTrails.contains(t.slug)) {
        roles[t.slug] = l10n.myTrailsGift;
      } else if (principal == null && !TrailProgress.outsideFreeSlot(t)) {
        principal = t.slug;
        roles[t.slug] = l10n.myTrailsPrincipal;
      } else {
        roles[t.slug] = l10n.myTrailsSecondary;
      }
    }
    return (
      labels: roles.length > 1 ? roles : const <String, String>{},
      principal: principal,
    );
  }

  /// Quem já usava o app ganha Minhas trilhas a partir das trilhas que
  /// já tinha começado, na ordem do 1º dia jogado em cada uma.
  void _maybeSeedTrailChoices(ProgressService progress, List<Trail> trails) {
    if (progress.trailChoicesSeeded) return;
    // Conta nova (sem cenas): ainda grava a versão da semente. Sem isso,
    // a 1ª reserva (ex.: Advento numa janela estreita) corre sem semente
    // e pode virar principal na frente do motivo do onboarding.
    final order = progress.completedMissions.isEmpty
        ? const <String>[]
        : TrailProgress.legacyChoices(
            trails,
            progress.completedMissions,
            clearedTrailModes: progress.clearedTrailModes,
            trailModes: progress.activeTrailModes,
            pinnedModes: progress.pinnedTrailDifficulties,
            completedOn: progress.missionCompletedOn,
            borrowed: progress.borrowedMissions,
          );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(progress.seedTrailChoices(order));
    });
  }

  void _maybeTeachGelo(ProgressService progress) {
    if (_geloTeachChecked) return;
    if (progress.shouldShowComeback || progress.postSceneQuiet) return;
    if (!progress.takePendingGeloTeach()) {
      _geloTeachChecked = true;
      return;
    }
    _geloTeachChecked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isCurrent) return;
      showAppSheet<void>(
        context,
        builder: (ctx) {
          return AppSheetPanel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSheetHeader(
                  title: ctx.l10n.homeFreezeSheetTitle,
                  subtitle: ctx.l10n.homeFreezeSheetBody,
                  center: true,
                ),
                const SizedBox(height: AppSpace.xl),
                CopperCta(
                  label: ctx.l10n.commonGotIt,
                  onTap: () => Navigator.pop(ctx),
                  trailing: null,
                  dense: true,
                ),
                SizedBox(height: MediaQuery.viewPaddingOf(ctx).bottom),
              ],
            ),
          );
        },
      );
    });
  }

  /// Panorama virou Peregrino+: quem estava no meio de uma trilha dele e
  /// não tem o Plus (nunca teve ou perdeu — fim do teste, assinatura
  /// vencida) recebe o aviso uma vez por trilha, com o cap do mesmo livro.
  /// Liga ao acesso, não à versão: quem assina e depois sai também vê.
  void _maybeShowPanoramaMove(ProgressService progress, List<Trail> trails) {
    if (_panoramaMoveChecked || _autoSheetShown) return;
    if (progress.shouldShowComeback || progress.postSceneQuiet) return;
    final sub = context.read<SubscriptionService>();
    // Sem resposta da loja (nem cache), o Plus pode estar só carregando.
    if (sub.plusFeaturesOpen || !sub.storeAnswered) return;
    final uid = context.read<BackendService>().uid;
    if (uid == null || GuestGate.isGuest(context)) return;
    _panoramaMoveChecked = true;
    // Segura baú e Fornalha enquanto lê o aparelho: sem isto as duas
    // folhas automáticas podiam abrir uma por cima da outra.
    _panoramaMovePending = true;
    final principal = TrailProgress.freePrincipal(
      TrailProgress.myTrails(
        trails,
        progress.completedMissions,
        chosenAt: progress.trailChosenAt,
        seeded: progress.trailChoicesSeeded,
        clearedTrailModes: progress.clearedTrailModes,
        trailModes: progress.activeTrailModes,
        pinnedModes: progress.pinnedTrailDifficulties,
        completedOn: progress.missionCompletedOn,
        borrowed: progress.borrowedMissions,
      ),
    );
    final openPrincipal =
        principal != null &&
            !TrailProgress.isTrailCompleted(
              principal,
              progress.completedMissions,
              clearedTrailModes: progress.clearedTrailModes,
            )
        ? principal
        : null;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await _showPanoramaMove(progress, trails, uid, openPrincipal);
      } finally {
        _panoramaMovePending = false;
        // Baú e Fornalha esperaram: nova chance sem aguardar outro build.
        if (mounted) setState(() {});
      }
    });
  }

  Future<void> _showPanoramaMove(
    ProgressService progress,
    List<Trail> trails,
    String uid,
    Trail? principal,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'panorama_move_noticed_$uid';
    final noticed = (prefs.getStringList(key) ?? const <String>[]).toSet();
    final moves = PanoramaMove.pending(
      trails: trails,
      completed: progress.completedMissions,
      clearedTrailModes: progress.clearedTrailModes,
      noticed: noticed,
      borrowed: progress.borrowedMissions,
      principal: principal,
    );
    if (moves.isEmpty || !mounted || _autoSheetShown) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    // Uma folha só: a 1ª trilha; as outras ficam avisadas junto.
    await prefs.setStringList(key, [
      ...noticed,
      for (final m in moves) m.from.slug,
    ]);
    if (!mounted) return;
    _autoSheetShown = true;
    final move = moves.first;
    final choice = await showPanoramaMoveSheet(
      context,
      plusTrail: move.from,
      freeTrail: move.to,
    );
    if (!mounted || choice == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => choice == PanoramaMoveChoice.plus
            ? const PaywallScreen(source: 'panorama_move')
            : TrailMapScreen(slug: move.to.slug),
      ),
    );
  }

  /// O baú do dia chega sozinho (1×/dia) quando fica pronto, sem disputar
  /// a tela com outra folha; depois espera em "Ainda pelo caminho".
  /// O mês da Caravana fechou (dia 2 a 15): uma folha, uma vez por mês,
  /// antes do baú e da Fornalha. O botão abre o resumo em stories.
  void _maybeOfferMonthClose(ProgressService progress) {
    if (_monthCloseChecked || _autoSheetShown) return;
    if (progress.shouldShowComeback || !progress.notificationsPrompted) return;
    if (progress.postSceneQuiet) return;
    _monthCloseChecked = true;
    final month = MonthCloseService.monthToShow();
    if (month == null) return;
    final backend = context.read<BackendService>();
    if (!backend.isActive || GuestGate.isGuest(context)) return;
    _monthClosePending = true;
    () async {
      try {
        final service = MonthCloseService.instance;
        if (await service.wasOpened(month, backend.uid ?? '')) return;
        final close = await service.fetch(month);
        if (close == null || close.isEmpty || !mounted || _autoSheetShown) {
          return;
        }
        final route = ModalRoute.of(context);
        if (route == null || !route.isCurrent) {
          _monthCloseChecked = false; // algo por cima: tenta na próxima
          return;
        }
        _autoSheetShown = true;
        await showMonthCloseSheet(context, close);
      } finally {
        _monthClosePending = false;
      }
    }();
  }

  /// Trilha que foi ao ar depois que a pessoa chegou (`announceAt` no
  /// catálogo, sem versão nova do app): uma folha, uma vez por trilha,
  /// depois do fechamento do mês e antes do baú e da Fornalha.
  void _maybeAnnounceNewTrails(ProgressService progress, List<Trail> trails) {
    final rev = ContentCatalogService.instance.trailsRevision.value;
    if (_newTrailsCheckedRev == rev || _newTrailsPending) return;
    if (_autoSheetShown || _panoramaMovePending || _monthClosePending) return;
    if (progress.shouldShowComeback || !progress.notificationsPrompted) return;
    if (progress.postSceneQuiet) return;
    // Conta nova ainda na primeira cena: o aviso espera.
    final first = progress.firstLessonDate;
    if (first == null || first.isEmpty) return;
    _newTrailsCheckedRev = rev;
    final now = DateTime.now();
    final since = NewTrails.since(
      firstOpenAtMs: progress.firstOpenAtMs,
      firstOpenDate: progress.firstOpenDate,
      now: now,
    );
    _newTrailsPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final fresh = NewTrails.pending(
          trails: trails,
          now: now,
          since: since,
          seen: await NewTrails.loadSeen(),
          completed: progress.completedMissions,
        );
        if (fresh.isEmpty || !mounted || _autoSheetShown) return;
        final route = ModalRoute.of(context);
        if (route == null || !route.isCurrent) {
          _newTrailsCheckedRev = null; // algo por cima: tenta na próxima
          return;
        }
        // Avisadas todas de uma vez: a folha cita as outras.
        await NewTrails.markSeen(fresh.map((t) => t.slug));
        if (!mounted) return;
        _autoSheetShown = true;
        final trail = await showNewTrailSheet(context, trails: fresh);
        if (trail == null || !mounted) return;
        unawaited(ContentCatalogService.instance.ensureTrailBank(trail.slug));
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TrailMapScreen(slug: trail.slug),
          ),
        );
      } finally {
        _newTrailsPending = false;
        // Baú e Fornalha esperaram: nova chance sem aguardar outro build.
        if (mounted) setState(() {});
      }
    });
  }

  void _maybeOfferChest(ProgressService progress) {
    if (_chestOfferPending || !progress.dailyChestAvailable) return;
    if (_fornalhaOfferPending || _autoSheetShown) return;
    if (_panoramaMovePending || _monthClosePending || _newTrailsPending) {
      return;
    }
    if (progress.shouldShowComeback || !progress.notificationsPrompted) return;
    if (progress.postSceneQuiet) return;
    _chestOfferPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final route = mounted ? ModalRoute.of(context) : null;
      if (route == null || !route.isCurrent) {
        _chestOfferPending = false;
        return;
      }
      if (_autoSheetShown) {
        _chestOfferPending = false;
        return;
      }
      if (await takeDailyChestOffer() && mounted) {
        _autoSheetShown = true;
        await showDailyChestSheet(context);
      }
      _chestOfferPending = false;
    });
  }

  /// Lê o resultado de hoje uma vez por dia (aparelho ou servidor) para a
  /// linha de "Ainda pelo caminho" saber se a Fornalha já foi feita.
  /// Entrega que ficou no aparelho (sem internet na hora) é tentada de novo
  /// a cada volta à Home, no máximo a cada [_fornalhaFlushEvery] — sem
  /// esperar o dia seguinte nem a pessoa abrir a Fornalha.
  void _warmFornalha() {
    final backend = context.read<BackendService>();
    if (!backend.isActive || GuestGate.isGuest(context)) return;
    final service = FornalhaService.instance;
    final now = DateTime.now();
    final last = _fornalhaFlushAt;
    if (last == null || now.difference(last) >= _fornalhaFlushEvery) {
      _fornalhaFlushAt = now;
      final uid = backend.uid;
      service.flushPending(uid).then((flush) async {
        // Entrega que subiu agora com passos pendentes (resposta sem
        // conferir na hora): passos e Desafio do dia, como na tela.
        for (final e in flush.toRecord.entries) {
          if (!mounted) return;
          await service.recordArrival(
            day: e.key,
            uid: uid,
            result: e.value,
            progress: context.read<ProgressService>(),
            corners: context.read<CornerService>(),
          );
        }
        _syncFornalhaMedal();
        if (flush.sent && mounted) setState(() {});
      });
    }
    final day = FornalhaService.dayKey();
    if (_fornalhaWarmDay == day) return;
    _fornalhaWarmDay = day;
    service.myResult(day, backend.uid).then((r) {
      _syncFornalhaMedal();
      if (r != null && mounted) setState(() {});
    });
  }

  /// Medalha que veio do servidor (entrega atrasada, outro aparelho) entra
  /// no progresso e no Cofre.
  void _syncFornalhaMedal() {
    if (!mounted || !FornalhaService.instance.medalSeen) return;
    final progress = context.read<ProgressService>();
    if (!progress.fornalhaMedal) progress.markFornalhaMedal();
  }

  /// A Fornalha chega sozinha numa folha 1×/dia, enquanto não foi feita,
  /// sem disputar a tela com outra folha; depois espera em "Ainda pelo caminho".
  void _maybeOfferFornalha(ProgressService progress, {required bool on}) {
    if (!on) return;
    _warmFornalha();
    if (_fornalhaOfferPending || _autoSheetShown) return;
    if (_chestOfferPending ||
        _panoramaMovePending ||
        _monthClosePending ||
        _newTrailsPending) {
      return;
    }
    final today = FornalhaService.dayKey();
    // Um teste por dia: sem isso, cada build relia o servidor.
    if (_fornalhaOfferDay == today) return;
    if (progress.shouldShowComeback || !progress.notificationsPrompted) return;
    if (progress.postSceneQuiet) return;
    final backend = context.read<BackendService>();
    if (!backend.isActive || GuestGate.isGuest(context)) return;
    final day = FornalhaService.dayKey();
    if (FornalhaService.instance.knownResult(day, backend.uid) != null) {
      return;
    }
    _fornalhaOfferPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final route = mounted ? ModalRoute.of(context) : null;
        if (route == null || !route.isCurrent || _autoSheetShown) return;
        final FornalhaResult? done;
        try {
          done = await FornalhaService.instance.myResult(
            day,
            backend.uid,
            throwOnError: true,
          );
        } catch (_) {
          // Sem saber se já jogou: não oferece (tenta na próxima visita).
          return;
        }
        _fornalhaOfferDay = day;
        if (done != null || !mounted || _autoSheetShown) return;
        if (_chestOfferPending) return;
        if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
        if (!await takeFornalhaOffer(backend.uid) || !mounted) return;
        _autoSheetShown = true;
        await showFornalhaSheet(context, onChallenge: _fornalhaChallenge());
        if (mounted) setState(() {});
      } finally {
        _fornalhaOfferPending = false;
      }
    });
  }

  void _openBible([String? reference]) {
    if ((reference == null || reference.isEmpty) &&
        widget.onOpenBible != null) {
      widget.onOpenBible!();
      return;
    }
    if (reference != null && reference.isNotEmpty) {
      BibleReaderScreen.open(context, reference);
      return;
    }
    final mode = context.read<ProgressService>().settings.appearanceMode;
    final appearance = AppearanceStyle.resolve(mode);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => Appearance(
          mode: mode,
          style: appearance,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: ImmersiveBackground(
              appearance: appearance,
              frameChild: false,
              child: BibleScreen(
                topBarBuilder: (search) => TopBar(
                  inline: true,
                  immersive: true,
                  dark: appearance.onDark,
                  title: ctx.l10n.navBible,
                  subtitle: ctx.l10n.homeBibleOfflineSubtitle,
                  leadingGlyph: CinematicGlyph.book,
                  onBack: () => Navigator.pop(ctx),
                  trailing: search,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Só grupo de verdade: formado, aberto e liberado.
  RoomService? _formedRooms(BuildContext context) {
    final svc = context.watch<RoomService>();
    final groupsFlag = context.select(
      (RemoteConfigService r) => r.groupsEnabled,
    );
    final room = svc.activeRoom;
    return room != null &&
            !room.isClosed &&
            svc.isFormed &&
            svc.groupsOpen(groupsFlag)
        ? svc
        : null;
  }

  Widget _reveal(int index, Widget child) {
    // Mesma árvore antes e depois da entrada: devolver o filho sem o
    // wrapper no fim remontava o card inteiro (estado e animações dele).
    // drive() não prende listener no controller (CurvedAnimation prenderia
    // um por build).
    final start = (0.1 * index).clamp(0.0, 0.65);
    final end = (start + 0.38).clamp(0.0, 1.0);
    final curve = _fadeIn.drive(
      CurveTween(curve: Interval(start, end, curve: AppMotion.enter)),
    );
    // Só fade+slide — ScaleTransition no 1º paint competia com o hero animado.
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: curve.drive(
          Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }

  /// Passos que a cena [slug] ainda paga no modo da pessoa, por escrito.
  String? _sceneSteps(
    ProgressService progress,
    List<Trail> trails,
    String slug,
  ) {
    for (final trail in trails) {
      for (final module in trail.modules) {
        for (final mission in module.missions) {
          if (mission.slug != slug) continue;
          return context.l10n.homeHeroSteps(
            progress.sceneWorth(
              trail.slug,
              slug,
              progress.difficultyForScene(trail.slug, slug) ??
                  TrailDifficulty.semente.id,
              travessia: mission.isBoss,
            ),
          );
        }
      }
    }
    return null;
  }

  /// Máximo da Fornalha de hoje. Domingo conta o multiplicador da semana que
  /// o aparelho já conhece, com o próprio domingo aceso.
  int _fornalhaMax(String? uid) {
    final day = FornalhaService.dayKey();
    if (FornalhaWeek.weekdayOf(day) != 6) {
      return FornalhaWeek.weekdayQuestions * FornalhaWeek.stepsPerCorrect;
    }
    final monday = FornalhaWeek.mondayOf(day);
    final heat = FornalhaWeek.heatOf([
      for (var i = 0; i < 6; i++)
        FornalhaService.instance
            .knownResult(FornalhaWeek.addDays(monday, i), uid)
            ?.grid,
      '1' * FornalhaWeek.sundayQuestions,
    ]);
    return FornalhaWeek.dayStepsOf(
      '1' * FornalhaWeek.sundayQuestions,
      sunday: true,
      heat: heat,
    );
  }

  /// O dia de hoje na estação aberta (Advento, Quaresma).
  HomePathItem? _seasonItem(
    BuildContext context,
    ProgressService progress,
    List<Trail> trails,
  ) {
    final l10n = context.l10n;
    final today = progress.seasonToday;
    final campaign = SeasonWalkCatalog.current(today);
    final index = campaign.dayIndexOn(today);
    final day = index == null ? null : campaign.dayAt(index);
    if (index == null || day == null) return null;
    final done = progress.isWalkDateDone(campaign.id, planYmd(today));
    final advent = campaign.kind == SeasonWalkKind.advent;
    final dayOf = l10n.walkTogetherDayOf(index, campaign.length);
    return HomePathItem(
      id: 'season',
      daily: true,
      glow: advent ? PathGlow.stars : PathGlow.motes,
      glyph: CinematicGlyph.star,
      kind: advent ? l10n.liturgyAdvent : l10n.liturgyLent,
      title: day.title,
      caption: done ? '${l10n.questDone} • $dayOf' : dayOf,
      steps: _sceneSteps(progress, trails, day.missionSlug),
      color: LiturgicalCalendar.accentOf(
        advent ? LiturgicalSeason.advent : LiturgicalSeason.lent,
      ),
      art:
          TrailArt.ofScene(day.trailSlug, day.missionSlug) ??
          SeasonWalkCatalog.artAsset(campaign.kind),
      hot: !done,
      done: done,
      onTap: () => openSeasonWalk(context),
    );
  }

  /// O que o grupo tem para hoje: o dia do propósito, ou o estudo/leitura
  /// da semana. Nada marcado: sem linha (os rostos ficam no bloco Grupo).
  HomePathItem? _groupItem(
    BuildContext context,
    ProgressService progress,
    List<Trail> trails,
    RoomService rooms,
  ) {
    final l10n = context.l10n;
    final plan = rooms.plan;
    final planDay = plan?.phase() == PlanPhase.active ? plan!.today() : null;
    final me = rooms.members.where((m) => m.isUser).firstOrNull;
    String? title;
    String? scene;
    var caption = '';
    var done = false;
    if (plan != null && planDay != null) {
      scene = planDay.scene?.slug;
      title =
          planDay.reading?.label ?? planDay.scene?.title ?? planDay.question;
      title ??= plan.title;
      caption = l10n.walkTogetherDayOf(planDay.n, plan.total);
      final mine = rooms.myPlan;
      done =
          mine != null &&
          RoomService.dayComplete(plan, planDay, mine, progress);
    } else if (plan == null) {
      final study = rooms.currentStudy;
      final reading = rooms.currentReading;
      final studied = study == null || (me?.didStudy(study) ?? false);
      final read =
          reading == null ||
          (me?.readingDoneFor(reading) ?? 0) >= reading.chapters;
      // A leitura primeiro, como no grupo; lida, o estudo toma a linha.
      final showStudy = study != null && (reading == null || read);
      title = showStudy ? study.title : reading?.label;
      scene = showStudy ? study.missionSlug : null;
      caption = l10n.homeGroupWeek;
      done = studied && read;
    }
    if (title == null || title.trim().isEmpty) return null;
    final name = rooms.activeRoom?.name ?? '';
    return HomePathItem(
      id: 'group',
      daily: true,
      glyph: CinematicGlyph.people,
      kind: l10n.homeGroupYours,
      title: title.trim(),
      caption: done
          ? l10n.questDone
          : caption.isEmpty
          ? name
          : caption,
      steps: scene == null ? null : _sceneSteps(progress, trails, scene),
      color: AppColors.cedar,
      // A pintura da cena do grupo; dia só de leitura fica com a padrão.
      art: (scene == null ? null : TrailArt.ofScene('', scene)) ?? _artSalmos,
      hot: !done,
      done: done,
      onTap: () => widget.onOpenGroups?.call(),
    );
  }

  static const _artReading = 'assets/art/journey_entenderABiblia.jpg';

  /// Capítulos de hoje no plano. Ler a Bíblia do aparelho é caro: só depois
  /// que a Home pintou, e só quando o plano ou a leitura mudam.
  void _warmPlanReading(ProgressService progress) {
    final plan = progress.bibleReadingPlan;
    if (!plan.active || plan.doneToday) return;
    final translation = progress.settings.bibleTranslationId;
    final key =
        '${plan.guidedId}|${plan.order.name}|${plan.cursor}|'
        '${plan.minutesPerDay}|${progress.readBibleChapters.length}|'
        '$translation';
    if (_planReadingKey == key) return;
    _planReadingKey = key;
    final read = progress.readBibleChapters.toSet();
    unawaited(() async {
      try {
        await HomeScreen.firstPaint.future;
        await Future<void>.delayed(const Duration(milliseconds: 600));
        await BibleService.instance.setTranslation(translation);
        final portion = await BibleReadingPlanService.instance.portionFor(
          plan: plan,
          readKeys: read,
        );
        if (!mounted || _planReadingKey != key) return;
        setState(() {
          _planReading = portion.chapters.isEmpty
              ? null
              : (
                  title: _portionTitle(portion.chapters),
                  minutes: portion.estimatedMinutes.round().clamp(1, 999),
                );
        });
      } catch (e) {
        // Sem a Bíblia carregada, a linha segue com o nome do plano.
        debugPrint('[STWAY:Home] plan reading failed: $e');
        if (_planReadingKey == key) _planReadingKey = null;
      }
    }());
  }

  /// "João 1–3" no mesmo livro; "Rute 4 – 1 Samuel 2" entre livros.
  static String _portionTitle(List<PlanChapterRef> chapters) {
    final first = chapters.first;
    final last = chapters.last;
    if (chapters.length == 1) return first.label;
    return first.bookIndex == last.bookIndex
        ? '${first.label}–${last.chapter}'
        : '${first.label} – ${last.label}';
  }

  /// A leitura de hoje no plano ativo. Plano terminado: sem linha.
  HomePathItem? _planItem(BuildContext context, ProgressService progress) {
    final plan = progress.bibleReadingPlan;
    if (!plan.active) return null;
    final l10n = context.l10n;
    final guided = GuidedReadingPlan.byId(plan.guidedId);
    final done = plan.doneToday;
    if (guided != null && plan.cursor >= guided.days && !done) return null;
    final name = guided?.title(l10n) ?? l10n.plansWholeBibleTitle;
    final locked = plan.lockedToday(
      plusOpen: context.read<SubscriptionService>().plusFeaturesOpen,
    );
    final reading = done ? null : _planReading;
    return HomePathItem(
      id: 'plan',
      daily: true,
      glyph: CinematicGlyph.book,
      kind: reading == null ? null : l10n.homePlanKind,
      title: reading?.title ?? name,
      caption: done
          ? l10n.planCardDoneToday
          : [
              if (locked)
                l10n.paywallTitle
              else ...[
                if (guided != null)
                  l10n.guidedPlanDayOf(plan.cursor + 1, guided.days),
                if (reading != null) l10n.planApproxMinutes(reading.minutes),
              ],
              // Antes de a leitura carregar, o nome já está no título.
              if (reading != null) name else if (guided == null) l10n.planTitle,
            ].join(' • '),
      color: AppRoles.presence,
      art: _artReading,
      hot: !done && !locked,
      done: done,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const BibleReadingPlanScreen()),
      ),
    );
  }

  static const _artSalmos =
      'assets/art/scene_salmos-louvor-02-o-senhor-e-o-meu-pas.jpg';

  /// Os modos de jogo do dia ("Ainda pelo caminho": estação, grupo,
  /// Desafio, Fornalha) e o cuidado do dia ("Também para hoje": leitura,
  /// baú, revisões, Memorizar). Decisão 2026-12-18.
  static const _gameIds = {
    'season',
    'group',
    'companion',
    'desafio',
    'fornalha',
  };

  ({List<HomePathItem> games, List<HomePathItem> care}) _moreToday(
    BuildContext context, {
    required ProgressService progress,
    required List<Trail> trails,
    required String? missionSlug,
    bool fornalhaOn = false,
    CornerChallenge? corner,
    WalkCompanion? companion,
    RoomService? rooms,
  }) {
    final l10n = context.l10n;
    final a = Appearance.of(context);
    final backend = context.read<BackendService>();
    final fornalha =
        fornalhaOn && backend.isActive && !GuestGate.isGuest(context);
    final fornalhaDone = fornalha
        ? FornalhaService.instance.knownResult(
            FornalhaService.dayKey(),
            backend.uid,
          )
        : null;
    final mistakes = progress.mistakeQuestionIds.length;
    final memoryDue = MemoryDeckPlan.dueCount(progress);
    final memorySteps = MemoryDeckPlan.build(
      progress,
    ).maxSteps.clamp(0, progress.memoryStepsLeftToday);
    final reviewScenes = progress.weeklyReviewReady
        ? progress
              .missionsCompletedInWeek(progress.weeklyReviewWeekKey())
              .length
        : 0;
    // Hierarquia da revisão (1 fluxo de revisão por dia): fechamento da
    // temporada pendente silencia a oferta da semana; qualquer revisão
    // feita hoje encerra as ofertas até amanhã.
    final now = progress.seasonToday;
    final campaign = SeasonWalkCatalog.current(now);
    final liturgy = LiturgicalCalendar.momentFor(now);
    String ymdOf(DateTime d) => d.toIso8601String().substring(0, 10);
    final seasonReviewPending = SeasonWalkAccess.weekReviewPending(
      campaign: campaign,
      today: now,
      isDayDone: (d) =>
          progress.isWalkDateDone(campaign.id, ymdOf(d.dateOn(campaign.start))),
      isReviewDone: (w) => progress.isSeasonReviewDone(campaign.id, w),
    );
    final weeklyReview =
        reviewScenes > 0 && !seasonReviewPending && !progress.isReviewDoneToday;
    final desafio = corner == null ? null : _desafioTile(context, corner);
    final dupla = companion == null ? null : _companionTile(context, companion);
    final plan = _planItem(context, progress);
    final tiles = [
      ?_seasonItem(context, progress, trails),
      if (rooms != null) ?_groupItem(context, progress, trails, rooms),
      ?plan,
      // Companhia: a dupla do cordão, enquanto houver uma.
      ?dupla,
      // Desafio: só aqui na Home (o card completo abre em folha).
      ?desafio,
      // Fornalha do dia: sobe até entrar; depois mostra o placar.
      if (fornalha)
        HomePathItem(
          id: 'fornalha',
          daily: true,
          glow: PathGlow.embers,
          glyph: CinematicGlyph.flame,
          kind: fornalhaDone == null ? l10n.fornalhaTitle : null,
          title: fornalhaDone == null
              ? l10n.fornalhaIntroHeadline
              : l10n.fornalhaCardTitle,
          caption: fornalhaDone == null
              ? l10n.fornalhaCardBody
              : '${fornalhaDone.score}/${fornalhaDone.total} • '
                    '${l10n.fornalhaRowTomorrow}',
          steps: l10n.homeHeroSteps(_fornalhaMax(backend.uid)),
          // Brasa, não o amarelo de ação: a linha fala a cor da Fornalha.
          color: AppColors.ember,
          art: 'assets/art/scene_daniel-palacio-02-a-fornalha.jpg',
          hot: fornalhaDone == null,
          done: fornalhaDone != null,
          onTap: () async {
            await showFornalhaSheet(context, onChallenge: _fornalhaChallenge());
            if (mounted) setState(() {});
          },
        ),
      if (weeklyReview)
        HomePathItem(
          id: 'weekly',
          glyph: CinematicGlyph.scroll,
          title: l10n.weeklyReviewTitle,
          art: 'assets/art/journey_hermeneutica.jpg',
          caption: l10n.homeWeeklyReviewCaption(reviewScenes),
          color: a.chrome,
          hot: DateTime.now().weekday == DateTime.sunday,
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const WeeklyReviewScreen())),
        ),
      if (progress.dailyChestAvailable)
        HomePathItem(
          id: 'chest',
          glyph: CinematicGlyph.gem,
          title: l10n.chestDailyTitle,
          art: 'assets/art/journey_sabedoria.jpg',
          caption: l10n.chestReadyShort,
          color: AppRoles.presence,
          hot: true,
          onTap: () => showDailyChestSheet(context),
        ),
      // A fila de erros é grátis para todo mundo — inclusive assinante.
      // Uma revisão por vez: com a da semana na lista, os erros esperam.
      if (mistakes > 0 && !weeklyReview)
        HomePathItem(
          id: 'mistakes',
          glyph: CinematicGlyph.refresh,
          title: l10n.homeReviewTitle,
          art: 'assets/art/journey_panorama.jpg',
          caption: l10n.homeReviewMistakesCaption(mistakes),
          // Revisar erros paga por acerto (12 por dia): o valor aparece.
          steps: progress.reviewAnswersLeftToday > 0
              ? l10n.homeHeroSteps(
                  (mistakes < progress.reviewAnswersLeftToday
                          ? mistakes
                          : progress.reviewAnswersLeftToday) *
                      StepsRules.reviewPerRight,
                )
              : null,
          color: a.chrome,
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const PracticeScreen())),
        ),
      // Memorizar: cada versículo do baralho paga (até o teto do dia).
      if (!progress.memoryDeckDoneToday &&
          memorySteps > 0 &&
          !GuestGate.isGuest(context))
        HomePathItem(
          id: 'memory',
          glyph: CinematicGlyph.book,
          title: l10n.memoryTitle,
          art: 'assets/art/journey_sabedoria.jpg',
          caption: memoryDue > 0
              ? l10n.memoryEntryDue(memoryDue)
              : l10n.memoryEntrySubtitle,
          steps: l10n.memoryEntryReward(memorySteps),
          color: AppRoles.presence,
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const MemoryScreen())),
        ),
      // Sem plano, o lugar da leitura: fora da Caminhada, a leitura da
      // estação do calendário cristão; com ela aberta (o dia dela já está
      // nos modos de jogo), o convite para escolher um plano.
      if (plan == null && !campaign.contains(now))
        HomePathItem(
          id: 'liturgy',
          glyph: CinematicGlyph.calendar,
          title: liturgy.title,
          art: 'assets/art/journey_oracao.jpg',
          caption: l10n.homeLiturgyReadCaption(liturgy.focusRef),
          color: LiturgicalCalendar.accentOf(liturgy.season),
          onTap: () => _openBible(liturgy.focusRef),
        ),
      if (plan == null &&
          !progress.bibleReadingPlan.active &&
          campaign.contains(now))
        HomePathItem(
          id: 'plan',
          glyph: CinematicGlyph.book,
          title: l10n.planTitle,
          art: _artReading,
          caption: l10n.homePlanPick,
          color: AppRoles.presence,
          onTap: () => widget.onOpenPlans?.call(),
        ),
    ];
    // O que pede atenção sobe, o feito desce; o resto mantém a ordem acima.
    List<HomePathItem> ordered(Iterable<HomePathItem> list) => [
      ...list.where((t) => t.hot),
      ...list.where((t) => !t.hot && !t.done),
      ...list.where((t) => t.done),
    ];
    return (
      games: ordered(tiles.where((t) => _gameIds.contains(t.id))),
      care: ordered(tiles.where((t) => !_gameIds.contains(t.id))),
    );
  }

  /// Linha do Desafio em "Ainda pelo caminho": com quem, e de quem é a vez.
  /// Sobe (acesa) quando pede algo de mim: convite chegando ou minha vez.
  HomePathItem? _desafioTile(BuildContext context, CornerChallenge c) {
    final uid = context.read<BackendService>().uid ?? '';
    if (uid.isEmpty) return null;
    final them = c.peerName(uid);
    final first = CornerCopy.firstName(them);
    final incoming = c.status == CornerStatus.pending && c.iAmOpponent(uid);
    final waiting = c.status == CornerStatus.pending && c.iAmChallenger(uid);
    final live = c.status == CornerStatus.active;
    final myTurn = live && !c.iDone(uid) && !c.iLeft(uid);
    final days = LeagueService.daysLeft();
    final when = c.isFornalha
        ? c.baseTitleFor(uid)
        : days <= 1
        ? CornerCopy.closesToday
        : CornerCopy.daysLeft(days);
    final caption = incoming
        ? CornerCopy.incomingFrom(them)
        : waiting
        ? CornerCopy.waitingOn(them)
        : myTurn && c.theyDone(uid)
        ? c.subline(uid)
        : myTurn
        ? '${CornerCopy.yourTurn} · $when'
        : c.subline(uid);
    final hot = incoming || myTurn;
    // Cor própria do duelo, mesmo na Fornalha: a linha da Fornalha do dia
    // fica logo abaixo e as duas não podem se confundir.
    const tone = AppRoles.duel;
    return HomePathItem(
      id: 'desafio',
      glyph: AppGlyphs.desafio,
      kind: c.revenge ? CornerCopy.revenge : null,
      title: context.l10n.cornerChallengeWith(first.isEmpty ? them : first),
      caption: caption,
      art: 'assets/art/scene_samuel-davi-02-davi-e-golias.jpg',
      // Os dois retratos no lugar da pintura: o Desafio é entre pessoas.
      portrait: _DuelFaces(
        me: (
          name: context.read<ProgressService>().publicUserName,
          photo: context.read<BackendService>().userPhotoUrl,
          seed: uid,
        ),
        them: (name: them, photo: c.peerPhoto(uid), seed: c.peerId(uid)),
        style: context.read<ProgressService>().settings.portraitStyle,
        tone: tone,
      ),
      color: tone,
      hot: hot,
      onTap: () => widget.onOpenDesafio?.call(),
    );
  }

  /// Linha da Companhia em "Ainda pelo caminho": a dupla e como está o
  /// cordão hoje. Sobe (acesa) quando o outro já caminhou e falta eu, ou
  /// quando chegou um aceno. Os dois caminharam: apaga e desce.
  HomePathItem _companionTile(BuildContext context, WalkCompanion c) {
    final l10n = context.l10n;
    final progress = context.read<ProgressService>();
    final backend = context.read<BackendService>();
    final done = c.bothWalkedToday;
    const tone = AppRoles.presence;
    return HomePathItem(
      id: 'companion',
      glyph: CinematicGlyph.link,
      kind: l10n.juntosTabCompanion,
      title: l10n.homeCompanionWith(c.partnerFirstName),
      caption: c.statusLine,
      art: 'assets/art/scene_samuel-davi-02-davi-e-golias.jpg',
      // Os dois retratos no lugar da pintura: a Companhia é entre pessoas.
      portrait: _DuelFaces(
        me: (
          name: progress.publicUserName,
          photo: backend.userPhotoUrl,
          seed: backend.uid,
        ),
        them: (name: c.displayName, photo: null, seed: c.partnerUid ?? c.code),
        style: progress.settings.portraitStyle,
        tone: tone,
      ),
      // O cordão paga a cada dia que os dois caminham (passos sempre à vista).
      steps: done ? null : l10n.homeCompanionSteps(c.cordRewardToday()),
      color: tone,
      hot: c.waitingOnMe || c.hasIncomingNudge,
      done: done,
      onTap: () => widget.onOpenCompanion?.call(),
    );
  }

  /// "Desafiar alguém" na folha da Fornalha: só com o Desafio ligado.
  VoidCallback? _fornalhaChallenge() =>
      context.read<RemoteConfigService>().challengeEnabled
      ? widget.onOpenDesafio
      : null;

  @override
  Widget build(BuildContext context) {
    return freezeTab(() => _buildHome(context));
  }

  Widget _buildHome(BuildContext context) {
    final listen = tabListens;
    final progress = context.read<ProgressService>();
    // Assina só o que muda o layout da Home. Header/hero/banners fazem
    // select próprio — sync de streak/cloud não reconstrói a ListView.
    if (listen) {
      context.select(
        (ProgressService p) => (
          completedLen: p.completedMissions.length,
          completedTail: p.completedMissions.isEmpty
              ? ''
              : p.completedMissions.last,
          clearedSig: Object.hashAll(
            p.clearedTrailModes.entries.map(
              (e) => Object.hash(e.key, e.value.length),
            ),
          ),
          atRisk: p.isStreakAtRisk,
          streakRepair: p.showStreakRepairOffer,
          pendingFirst: p.pendingOpenFirstScene,
          comeback: p.shouldShowComeback,
          notif: p.notificationsPrompted,
          chest: p.dailyChestAvailable,
          weeklyReview: p.weeklyReviewReady,
          reviewDoneToday: p.isReviewDoneToday,
          mistakes: p.mistakeQuestionIds.length,
          missionsToday: p.missionsToday,
          walkedToday: p.walkedToday,
          plan: p.bibleReadingPlan,
          chaptersRead: p.readBibleChapters.length,
          seasonDays: p.seasonWalkDays.values.fold(0, (n, d) => n + d.length),
          scenesToday: p.scenesToday,
          reviewLeft: p.reviewAnswersLeftToday,
          memoryDone: p.memoryDeckDoneToday,
        ),
      );
    }

    if (_trails == null) {
      return const _HomeSkeleton();
    }

    if (_trails!.isEmpty) {
      return _CatalogUnavailable(
        retrying: _retryingCatalog,
        onShowDialog: _maybeShowOfflineDialog,
      );
    }

    final trails = _trails!;
    // Sem Plus, o herói não oferece cena que abre o paywall.
    final plusOpen = listen
        ? context.select((SubscriptionService s) => s.plusFeaturesOpen)
        : context.read<SubscriptionService>().plusFeaturesOpen;
    // Carrossel do herói: Minhas trilhas (a 1ª é a principal); sem
    // nenhuma, uma sugestão — o mesmo que a folha da aba Trilhas.
    // Sem Plus, uma trilha por vez no herói — não o catálogo inteiro em 0.
    final openTrails = plusOpen
        ? TrailProgress.plusMyOpenTrails(
            trails,
            progress.completedMissions,
            chosenAt: progress.trailChosenAt,
            seeded: progress.trailChoicesSeeded,
            clearedTrailModes: progress.clearedTrailModes,
            trailModes: progress.activeTrailModes,
            pinnedModes: progress.pinnedTrailDifficulties,
            completedOn: progress.missionCompletedOn,
            borrowed: progress.borrowedMissions,
          )
        : TrailProgress.freeOpenTrails(
            trails,
            progress.completedMissions,
            chosenAt: progress.trailChosenAt,
            seeded: progress.trailChoicesSeeded,
            clearedTrailModes: progress.clearedTrailModes,
            trailModes: progress.activeTrailModes,
            pinnedModes: progress.pinnedTrailDifficulties,
            completedOn: progress.missionCompletedOn,
            borrowed: progress.borrowedMissions,
          );
    // A principal abre o carrossel; secundárias e presentes vêm depois, na
    // ordem em que já estavam.
    final heroRoles = _trailRoles(progress, trails, openTrails);
    final heroTrails = [
      ...openTrails.where((t) => t.slug == heroRoles.principal),
      ...openTrails.where((t) => t.slug != heroRoles.principal),
    ];
    // Sem Plus, a trilha começada que parou no Plus vira o último card,
    // com cadeado: a vitrine nunca toma o lugar do que dá para andar.
    final plusTeasers = plusOpen || heroTrails.isEmpty
        ? const <Trail>[]
        : TrailProgress.plusTeaserTrails(
            trails,
            progress.completedMissions,
            clearedTrailModes: progress.clearedTrailModes,
            trailModes: progress.activeTrailModes,
            pinnedModes: progress.pinnedTrailDifficulties,
            completedOn: progress.missionCompletedOn,
            borrowed: progress.borrowedMissions,
          );
    final active = heroTrails.firstOrNull;
    final current = active != null
        ? TrailProgress.getCurrentMission(active, progress.completedMissions)
        : null;

    if (listen) {
      _warmPlanReading(progress);
      _maybeSeedTrailChoices(progress, trails);
      _maybeOpenFirstScene(progress, current?.slug);
      _maybeShowPausedScene(progress);
      // Cena parada no meio: o "continuar" da volta leva direto a ela.
      _maybeShowComeback(
        progress,
        missionSlug:
            SceneCheckpointService.instance.latest.value?.missionSlug ??
            current?.slug,
      );
      _maybePromptReminders(progress);
      _maybeOfferPlus(progress);
      _maybeTeachGelo(progress);
      _maybeShowPanoramaMove(progress, trails);
      _maybeOfferMonthClose(progress);
      _maybeAnnounceNewTrails(progress, trails);
      _maybeOfferChest(progress);
    }

    final nudge = listen
        ? context.select((CompanionService c) => c.incomingNudge)
        : context.read<CompanionService>().incomingNudge;
    final challengeOn = listen
        ? context.select((RemoteConfigService r) => r.challengeEnabled)
        : context.read<RemoteConfigService>().challengeEnabled;
    final fornalhaOn = listen
        ? context.select((RemoteConfigService r) => r.fornalhaEnabled)
        : context.read<RemoteConfigService>().fornalhaEnabled;
    if (listen) _maybeOfferFornalha(progress, on: fornalhaOn);
    final cornerFace = !challengeOn
        ? null
        : listen
        ? context.select((CornerService c) => c.face)
        : context.read<CornerService>().face;
    // A dupla da Companhia (uma só; quem foi bloqueado não aparece). Com o
    // convite ainda aberto não há dupla: fica para a aba Juntos.
    final companionOn = listen
        ? context.select((RemoteConfigService r) => r.companionEnabled)
        : context.read<RemoteConfigService>().companionEnabled;
    final companions = listen
        ? context.select((CompanionService c) => c.companions)
        : context.read<CompanionService>().companions;
    final companion =
        !companionOn ||
            GuestGate.isGuest(context) ||
            !context.read<BackendService>().isActive
        ? null
        : companions
              .where(
                (c) =>
                    !c.awaitingPartner &&
                    !ModerationService.instance.isBlocked(c.partnerUid),
              )
              .firstOrNull;
    final seasonOpen = SeasonWalkCatalog.current(
      progress.seasonToday,
    ).contains(progress.seasonToday);

    // "Ainda pelo caminho" (modos de jogo) e "Também para hoje" (cuidado do
    // dia). Têm entrada própria: o caminho se acende quando chega à tela. O
    // herói é sempre a cena da trilha.
    ({List<HomePathItem> games, List<HomePathItem> care}) dayTiles(
      BuildContext context,
    ) => _moreToday(
      context,
      progress: progress,
      trails: trails,
      missionSlug: current?.slug,
      fornalhaOn: fornalhaOn,
      corner: cornerFace,
      companion: companion,
      rooms: _formedRooms(context),
    );
    // A festa da cena abre "Ainda pelo caminho" numa folha ("Outros
    // caminhos"): ela monta os mesmos cards no próprio contexto.
    _gamePaths = (context) => dayTiles(context).games;

    Widget pathList() => Builder(
      builder: (context) {
        final tiles = dayTiles(context);
        HomeScreen._hasGamePaths = tiles.games.isNotEmpty;
        if (tiles.games.isEmpty && tiles.care.isEmpty) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (tiles.games.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.section),
                child: HomePathList(
                  items: tiles.games,
                  // A lanterna da cena acende com a cena do dia.
                  sceneDone: progress.daySceneDone,
                  underHero: heroTrails.isNotEmpty,
                ),
              ),
            if (tiles.care.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.section),
                child: HomePathList(
                  items: tiles.care,
                  title: context.l10n.homeAlsoToday,
                  lanterns: false,
                  underHero: true,
                  compact: true,
                ),
              ),
          ],
        );
      },
    );

    // Fundo = céu do shell. A pintura da trilha vive só no card herói
    // (com gelo/poeira por cima).
    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final gutter = contentGutterOf(constraints.maxWidth);
            return ListView(
              padding: EdgeInsets.fromLTRB(
                0,
                MediaQuery.viewPaddingOf(context).top + AppSpace.sm,
                0,
                scrollPaddingBelowNav(context),
              ),
              physics: const ClampingScrollPhysics(),
              children: [
                // Header: saudação + pulso do dia.
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.screen,
                  ),
                  child: _reveal(
                    0,
                    HomePlayerHeader(
                      onProfileTap: widget.onOpenProfile,
                      onTapMission: current != null
                          ? () => widget.onOpenMission(current.slug)
                          : widget.onOpenTrilhas,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                // CTA dominante: missão pronta. O carrossel vai de borda a
                // borda (os cards vizinhos entram de fora da tela); o resto
                // fica na coluna do conteúdo.
                _reveal(
                  1,
                  heroTrails.isEmpty
                      ? Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpace.screen + gutter,
                          ),
                          child: HeroEndCard(
                            trails: trails,
                            plusOpen: plusOpen,
                            onOpenMission: widget.onOpenMission,
                            onExploreTrails: widget.onOpenTrilhas,
                          ),
                        )
                      : _HeroCarousel(
                          trails: [...heroTrails, ...plusTeasers],
                          plusLocked: {for (final t in plusTeasers) t.slug},
                          completed: progress.completedMissions,
                          roles: heroRoles.labels,
                          side: AppSpace.screen + gutter,
                          onOpenMission: widget.onOpenMission,
                          onExploreTrails: widget.onOpenTrilhas,
                          atRisk: progress.isStreakAtRisk,
                        ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpace.screen + gutter,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Colada no herói: o resto do dia, um card por item.
                      if (heroTrails.isNotEmpty) pathList(),
                      // Seu próximo passo: aprofundar ou reforçar (some
                      // sozinho, com o espaço, quando não há o que sugerir).
                      _reveal(
                        2,
                        NextStepCard(
                          trails: trails,
                          onOpenMission: widget.onOpenMission,
                          topGap: AppSpace.section,
                        ),
                      ),
                      // Retrospectiva do ano (28/12–31/01), acima da Estação;
                      // fora da janela não ocupa espaço.
                      _reveal(
                        2,
                        YearReviewHomeCard(
                          trails: trails,
                          topGap: AppSpace.section,
                        ),
                      ),
                      // Estação fechada: a contagem até a próxima. Aberta, o
                      // dia dela é uma linha de "Ainda pelo caminho".
                      if (!seasonOpen) ...[
                        const SizedBox(height: AppSpace.section),
                        _reveal(2, SeasonWalkFeatureCard(trails: trails)),
                      ],
                      // Uma coisa só abaixo da missão: o reparo da sequência, se houver.
                      if (progress.showStreakRepairOffer) ...[
                        const SizedBox(height: AppSpace.section),
                        _reveal(2, const StreakRepairBanner()),
                      ],
                      // Cobrança do Peregrino+ falhou, venceu na graça ou
                      // acabou nesta semana: o banner decide se aparece
                      // (e carrega o próprio espaçamento — dispensar não
                      // deixa buraco na Home).
                      _reveal(2, const PlusBillingBanner()),
                      // O resto vive em "Ainda pelo caminho" (abre em folha) e na aba
                      // Juntos — nada some, só deixa de disputar com a missão.
                      // Sem trilha no herói, a lista vem aqui.
                      if (heroTrails.isEmpty) pathList(),
                      if (current == null) ...[
                        const SizedBox(height: AppSpace.section),
                        _reveal(
                          4,
                          HomeWordCard(
                            mission: current,
                            onOpen: (ref) => _openBible(ref),
                          ),
                        ),
                      ],
                      // Apoio: 1×/semana; apoiador espera o cooldown e
                      // volta com "Volte a apoiar". Some sozinho se a loja
                      // não tiver o offering.
                      _reveal(4, const HomeSupportBanner()),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        WaveHandsOverlay(active: nudge != null),
      ],
    );
  }
}

/// Herói em carrossel: uma página por trilha com próxima cena. A principal
/// vem primeiro, depois secundárias e presentes; ao mudar a primeira (cena
/// feita), o carrossel volta ao começo. Vai de borda a borda: o card central
/// fica alinhado à coluna do conteúdo ([side]) e o vizinho aparece cortado
/// pela tela. Só a pessoa passa os cards; a faixa tem começo e fim.
class _HeroCarousel extends StatefulWidget {
  final List<Trail> trails;

  /// Trilhas de vitrine: a próxima cena pede o Peregrino+.
  final Set<String> plusLocked;
  final List<String> completed;

  /// Papel de cada trilha em Minhas trilhas (principal, secundária,
  /// presente), ao lado do nome no card.
  final Map<String, String> roles;

  /// Margem lateral da coluna do conteúdo.
  final double side;
  final void Function(String missionSlug) onOpenMission;
  final VoidCallback? onExploreTrails;
  final bool atRisk;

  const _HeroCarousel({
    required this.trails,
    this.plusLocked = const {},
    required this.completed,
    this.roles = const {},
    required this.side,
    required this.onOpenMission,
    required this.onExploreTrails,
    required this.atRisk,
  });

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  static const _maxDots = 7;

  /// Espaço entre os cards.
  static const _gap = AppSpace.sm;

  /// O card central entra este tanto além da coluna, para o vizinho aparecer
  /// com folga na borda da tela: é ele que diz que há mais para o lado.
  static const _peek = 10.0;

  // Só a pessoa passa os cards: nada de passar sozinho, e a faixa tem
  // começo e fim — a principal é a primeira, sem vizinho à esquerda.
  PageController? _controller;
  double _fraction = 1;
  int _page = 0;

  /// Controller para a largura atual; recriado se a fração mudar (giro da
  /// tela) ou a lista mudar ([didUpdateWidget] o descarta).
  PageController _controllerFor(double fraction) {
    final current = _controller;
    if (current != null && fraction == _fraction) return current;
    current?.dispose();
    _fraction = fraction;
    return _controller = PageController(
      viewportFraction: fraction,
      initialPage: _page,
    );
  }

  @override
  void didUpdateWidget(covariant _HeroCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final restart =
        oldWidget.trails.first.slug != widget.trails.first.slug ||
        oldWidget.trails.length != widget.trails.length;
    if (restart) {
      _controller?.dispose();
      _controller = null;
      _page = 0;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Widget _card(Trail trail) {
    final mission = TrailProgress.getCurrentMission(trail, widget.completed);
    final locked = widget.plusLocked.contains(trail.slug);
    // Ato da cena e a posição dela nele ("A Promessa · Cena 4 de 12").
    final module = mission == null
        ? null
        : trail.modules
              .where((m) => m.missions.any((x) => x.slug == mission.slug))
              .firstOrNull;
    final sceneIndex = module?.missions.indexWhere(
      (x) => x.slug == mission?.slug,
    );
    return HeroContinueCard(
      mission: mission,
      actTitle: trail.modules.length > 1 ? module?.localizedTitle : null,
      sceneNumber: sceneIndex == null || sceneIndex < 0 ? null : sceneIndex + 1,
      sceneCount: module?.missions.length,
      showTrail: widget.trails.length > 1,
      trailTitle: trail.shortTitle,
      role: widget.roles[trail.slug],
      trailSlug: trail.slug,
      trailColor: trail.color,
      plusLocked: locked,
      onTap: locked
          ? () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PaywallScreen(source: 'home_hero_plus'),
              ),
            )
          : mission != null
          ? () => widget.onOpenMission(mission.slug)
          : null,
      onExploreTrails: widget.onExploreTrails,
      atRisk: widget.atRisk,
    );
  }

  void _onPage(int i) {
    final trails = widget.trails;
    setState(() => _page = i);
    ActHaptics.tick();
    AnalyticsService.instance.logEvent('home_hero_page', {
      'trail': trails[i].slug,
      'index': i,
      'count': trails.length,
    });
  }

  /// Marcador da página: pontos, ou "2 de 9" quando são muitas.
  Widget _dots(BuildContext context) {
    final a = Appearance.of(context);
    final trails = widget.trails;
    return Semantics(
      label: context.l10n.homeCarouselPosition(_page + 1, trails.length),
      excludeSemantics: true,
      child: trails.length > _maxDots
          ? Text(
              context.l10n.homeCarouselPosition(_page + 1, trails.length),
              style: AppTypography.body(size: 12, color: a.textSecondary),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < trails.length; i++)
                  AnimatedContainer(
                    duration: AppMotion.quick,
                    curve: AppMotion.enter,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _page ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? a.text
                          : a.text.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trails = widget.trails;
    if (trails.length == 1) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: widget.side),
        child: _card(trails.single),
      );
    }
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            // Página = card (largura da coluna menos o respiro) + o vão.
            final card = width - 2 * (widget.side + _peek);
            final fraction = ((card + _gap) / width).clamp(0.5, 1.0);
            final controller = _controllerFor(fraction);
            return SizedBox(
              height: HeroContinueCard.stageHeight(context),
              child: PageView.builder(
                controller: controller,
                itemCount: trails.length,
                onPageChanged: _onPage,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _gap / 2),
                  child: _card(trails[i]),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpace.sm),
        _dots(context),
      ],
    );
  }
}

class _CatalogUnavailable extends StatelessWidget {
  final bool retrying;
  final VoidCallback onShowDialog;

  const _CatalogUnavailable({
    required this.retrying,
    required this.onShowDialog,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.screen + contentGutterOf(MediaQuery.sizeOf(context).width),
        MediaQuery.viewPaddingOf(context).top + AppSpace.xxl,
        AppSpace.screen + contentGutterOf(MediaQuery.sizeOf(context).width),
        scrollPaddingBelowNav(context),
      ),
      children: [
        GlassCard(
          padding: const EdgeInsets.all(AppSpace.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CloudMascot(
                face: retrying ? CloudFace.carregando : CloudFace.erro,
                size: 120,
              ),
              const SizedBox(height: AppSpace.lg),
              Text(
                context.l10n.homeCatalogEmptyTitle,
                textAlign: TextAlign.center,
                style: AppTypography.title(size: 18, color: a.text),
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                context.l10n.homeCatalogEmptyBody,
                textAlign: TextAlign.center,
                style: AppTypography.body(size: 14, color: a.textSecondary),
              ),
              const SizedBox(height: AppSpace.xxl),
              CopperCta(
                label: retrying
                    ? context.l10n.homeCatalogDownloading
                    : context.l10n.commonTryAgain,
                onTap: retrying ? null : onShowDialog,
                showArrow: false,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Carregando o catálogo: só o Anan, no lugar do herói. Reserva as mesmas
/// alturas do conteúdo real para a nuvem não pular quando a home chega.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top:
            MediaQuery.viewPaddingOf(context).top +
            AppSpace.sm +
            HeroContinueCard.homeHeaderReserve +
            AppSpace.lg,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          height: HeroContinueCard.stageHeight(context),
          child: const Center(
            child: CloudMascot(face: CloudFace.carregando, size: 112),
          ),
        ),
      ),
    );
  }
}

/// Os dois do Desafio, lado a lado e encostados, no lugar da pintura.
class _DuelFaces extends StatelessWidget {
  final ({String name, String? photo, String? seed}) me;
  final ({String name, String? photo, String? seed}) them;
  final PortraitStyle style;
  final Color tone;

  const _DuelFaces({
    required this.me,
    required this.them,
    required this.style,
    required this.tone,
  });

  static const _radius = 20.0;

  @override
  Widget build(BuildContext context) {
    Widget face(({String name, String? photo, String? seed}) p) => UserAvatar(
      name: p.name,
      photoUrl: p.photo,
      seed: p.seed,
      style: style,
      radius: _radius,
      borderColor: tone,
    );
    return SizedBox(
      width: _radius * 3.4,
      height: _radius * 2,
      child: Stack(
        children: [
          Positioned(left: 0, child: face(me)),
          Positioned(right: 0, child: face(them)),
        ],
      ),
    );
  }
}
