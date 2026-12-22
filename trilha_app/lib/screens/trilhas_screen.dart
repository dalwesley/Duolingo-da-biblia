import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/trail_repository.dart';
import '../l10n/app_language.dart';
import '../models/trail.dart';
import '../models/trail_catalog.dart';
import '../models/user_intent.dart';
import '../services/backend_service.dart';
import '../services/league_service.dart';
import '../services/progress_service.dart';
import '../services/analytics_service.dart';
import '../services/scene_checkpoint_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/layout_utils.dart';
import '../utils/plus_access.dart';
import '../utils/realm_visuals.dart';
import '../utils/trail_progress.dart';
import '../utils/trail_visuals.dart';
import '../widgets/act_feel.dart';
import '../widgets/anan_speech.dart';
import '../widgets/app_sheet.dart';
import '../widgets/author_suggestion_sheet.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/cloud_mascot.dart';
import '../widgets/coming_soon_trails_card.dart';
import '../widgets/home_brand_backdrop.dart';
import '../widgets/immersive_background.dart';
import '../widgets/top_bar.dart';
import '../widgets/offline_curriculum_dialog.dart';
import '../widgets/path_card.dart';
import '../widgets/path_preview_sheet.dart';
import '../widgets/reset_progress_sheet.dart';
import '../widgets/shell_tab_scope.dart';
import '../widgets/trail_suggestion_sheet.dart';
import '../widgets/ui_primitives.dart';
import '../services/subscription_service.dart';
import 'paywall_screen.dart';
import 'realm_journey_screen.dart';
import 'trail_map_screen.dart';
import 'support_screen.dart';

/// Seleção de trilhas — linhas por grupo, um card por caminho.
class TrilhasScreen extends StatefulWidget {
  final TrailRepository repo;
  final bool asPushedPage;
  final Widget? topBar;

  /// Quando false (aba oculta no IndexedStack), pausa animações dos portais.
  final bool portalsActive;

  const TrilhasScreen({
    super.key,
    required this.repo,
    this.asPushedPage = false,
    this.topBar,
    this.portalsActive = true,
  });

  @override
  State<TrilhasScreen> createState() => _TrilhasScreenState();
}

class _TrilhasScreenState extends State<TrilhasScreen>
    with SingleTickerProviderStateMixin, ShellTabFreezeMixin {
  List<Trail>? _trails;
  late final AnimationController _enter;
  bool _retryingCatalog = false;
  bool _offlineDialogShown = false;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
    _load();
    unawaited(SceneCheckpointService.instance.refreshLatest());
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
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
      if (trails.isEmpty) {
        _maybeShowOfflineDialog();
      } else {
        _offlineDialogShown = false;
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
      if (!ok) _offlineDialogShown = false;
    });
  }

  Widget _reveal(int index, Widget child) {
    // Mesma árvore antes e depois da entrada: devolver o filho sem o
    // wrapper no fim remontava o card inteiro (estado e animações dele).
    // drive() não prende listener no controller (CurvedAnimation prenderia
    // um por build).
    final start = (0.08 * index).clamp(0.0, 0.55);
    final end = (start + 0.42).clamp(0.0, 1.0);
    final curve = _enter.drive(
      CurveTween(curve: Interval(start, end, curve: AppMotion.enter)),
    );
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: curve.drive(
          Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }

  void _openJourney(TrailJourney journey) {
    final trails = _trails!;
    final playable = trails
        .where(
          (t) =>
              t.journey == journey &&
              t.missionSlugs.isNotEmpty &&
              !t.comingSoon,
        )
        .toList();
    // Um tema com uma só trilha: pula o mapa do caminho e abre as cenas.
    if (playable.length == 1) {
      final trail = playable.single;
      final progress = context.read<ProgressService>();
      final plusOpen = context.read<SubscriptionService>().plusFeaturesOpen;
      if (!plusOpen &&
          TrailProgress.nextSceneNeedsPlus(trail, progress.completedMissions)) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const PaywallScreen(source: 'trail'),
          ),
        );
        return;
      }
      final reduced = MediaQuery.disableAnimationsOf(context);
      Navigator.of(context).push(
        PageRouteBuilder<void>(
          transitionDuration: reduced ? Duration.zero : AppMotion.standard,
          reverseTransitionDuration: reduced ? Duration.zero : AppMotion.quick,
          pageBuilder: (_, _, _) => TrailMapScreen(slug: trail.slug),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
      return;
    }
    final reduced = MediaQuery.disableAnimationsOf(context);
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: reduced ? Duration.zero : AppMotion.standard,
        reverseTransitionDuration: reduced ? Duration.zero : AppMotion.quick,
        pageBuilder: (_, _, _) =>
            RealmJourneyScreen(journey: journey, allTrails: trails),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  void _openHub(_TrailHub hub) {
    final trails = _trails;
    if (trails == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _TrailDoorScreen(
          hub: hub,
          trails: trails,
          onOpenJourney: _openJourney,
          onSoon: _showSoonSheet,
        ),
      ),
    );
  }

  Future<void> _suggestTrail() async {
    final ok = await showTrailSuggestionSheet(context);
    if (!mounted || !ok) return;
    showAppToastFor(
      context,
      message: context.l10n.suggestionTrailSent,
      glyph: CinematicGlyph.spark,
    );
  }

  Future<void> _suggestAuthor() async {
    final ok = await showAuthorSuggestionSheet(context);
    if (!mounted || !ok) return;
    showAppToastFor(
      context,
      message: context.l10n.suggestionAuthorSent,
      glyph: CinematicGlyph.people,
    );
  }

  Future<void> _openDonate() => openSupport(context);

  void _showSoonSheet(TrailJourney journey) {
    final visuals = RealmVisuals.of(journey.realm);
    final whole = journey.categories.length > 1;
    final description = journey.description.trim().isEmpty
        ? context.l10n.trailsJourneySoonBody
        : journey.description;
    showPathPreviewSheet(
      context,
      title: journey.label,
      description: description,
      art: journey.art,
      accent: visuals.accent,
      eyebrow: visuals.eyebrow,
      statusLabel: context.l10n.commonComingSoon,
      glyph: whole
          ? visuals.glyph
          : TrailVisuals.forCategory(journey.categories.single.id),
      outline: [for (final category in journey.categories) category.label],
    );
  }

  _HubTile _hubTile(
    _TrailHub hub, {
    required List<({TrailShelf shelf, List<_JourneyInfo> cards})> shelves,
    required TrailJourney? activeJourney,
  }) {
    final copy = _hubCopy(context, hub);
    final cards = shelves.firstWhere((row) => row.shelf == hub.shelf).cards;
    final trails = cards.fold(0, (sum, card) => sum + card.trailCount);
    final done = cards.fold(0, (sum, card) => sum + card.completedCount);
    final locked = cards.isEmpty || cards.every((card) => card.locked);
    return _HubTile(
      hub: hub,
      title: copy.title,
      subtitle: copy.subtitle,
      trailCount: trails,
      completedCount: done,
      locked: locked,
      plus: hub.plus,
      featured: activeJourney?.shelf == hub.shelf,
      onTap: () => _openHub(hub),
    );
  }

  /// Folha das trilhas abertas — escolhe uma e abre o mapa dela.
  void _showOpenTrails(List<Trail> trails, ProgressService progress) {
    ActHaptics.tap();
    showAppSheet<void>(
      context,
      builder: (sheetContext) => AppSheetPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // O Anan apresenta a escolha, como na abertura da cena.
            AnanSideSpeech(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    sheetContext.l10n.trailsOpenTitle,
                    style: AppTypography.title(
                      size: 18,
                      height: 1.15,
                      color: AnanSpeechBubble.ink,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    sheetContext.l10n.trailsOpenSubtitle,
                    style: AppTypography.body(
                      size: 14,
                      color: AnanSpeechBubble.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Flexible(
              child: SingleChildScrollView(
                child: _OpenTrailsList(
                  trails: trails,
                  completed: progress.completedMissions,
                  intentSlug: progress.settings.intent?.entryTrailSlug,
                  plusOpen: context
                      .read<SubscriptionService>()
                      .plusFeaturesOpen,
                  onOpen: (trail) {
                    Navigator.of(sheetContext).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TrailMapScreen(slug: trail.slug),
                      ),
                    );
                  },
                ),
              ),
            ),
            if (_leavableSlugs(trails, progress).isNotEmpty) ...[
              const SizedBox(height: AppSpace.sm),
              Center(
                child: TextCta(
                  label: sheetContext.l10n.trailsLeaveAllCta,
                  danger: true,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _leaveAllTrails(trails);
                  },
                ),
              ),
            ],
            SizedBox(height: MediaQuery.viewPaddingOf(sheetContext).bottom),
          ],
        ),
      ),
    );
  }

  /// Trilhas que "Sair de todas" zera: as da folha com cena feita ou modo
  /// selado, mais as escolhidas (Minhas trilhas). As só desbloqueadas,
  /// sem nada feito, não têm o que perder.
  Set<String> _leavableSlugs(List<Trail> shown, ProgressService progress) => {
    for (final t in shown)
      if (TrailProgress.getLiveProgress(t, progress.completedMissions).done >
              0 ||
          (progress.clearedTrailModes[t.slug] ?? const []).isNotEmpty)
        t.slug,
    ...progress.trailChosenAt.keys,
  };

  Future<void> _leaveAllTrails(List<Trail> shown) async {
    final progress = context.read<ProgressService>();
    final slugs = _leavableSlugs(shown, progress);
    if (slugs.isEmpty) return;
    if (!await showLeaveAllTrailsSheet(context)) return;
    if (!mounted) return;
    for (final t in _trails ?? const <Trail>[]) {
      if (!slugs.contains(t.slug)) continue;
      await progress.leaveTrail(
        trailSlug: t.slug,
        missionSlugs: t.missionSlugs,
      );
    }
    if (!mounted) return;
    final backend = context.read<BackendService>();
    final league = context.read<LeagueService>();
    await backend.saveNow(progress, LeagueService.weekKey(), league: league);
    if (!mounted) return;
    await showAppToastFor(
      context,
      message: context.l10n.trailsLeaveAllDone,
      glyph: CinematicGlyph.check,
    );
  }

  @override
  Widget build(BuildContext context) {
    return freezeTab(() => _buildTrilhas(context));
  }

  Widget _buildTrilhas(BuildContext context) {
    final progress = tabListens
        ? context.watch<ProgressService>()
        : context.read<ProgressService>();
    final topInset = MediaQuery.viewPaddingOf(context).top;

    if (_trails == null) {
      return const AppSpinner();
    }

    if (_trails!.isEmpty) {
      return ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.screen + contentGutterOf(MediaQuery.sizeOf(context).width),
          topInset + AppSpace.xxl,
          AppSpace.screen + contentGutterOf(MediaQuery.sizeOf(context).width),
          scrollPaddingBelowNav(context),
        ),
        children: [
          EmptyState(
            mark: CloudMascot(
              face: _retryingCatalog ? CloudFace.carregando : CloudFace.erro,
              size: 120,
            ),
            title: context.l10n.trailsEmptyTitle,
            body: context.l10n.trailsEmptyBody,
            action: CopperCta(
              label: _retryingCatalog
                  ? context.l10n.trailsDownloading
                  : context.l10n.commonTryAgain,
              onTap: _retryingCatalog ? null : _maybeShowOfflineDialog,
              showArrow: false,
            ),
          ),
        ],
      );
    }

    final trails = _trails!;
    final plusOpen = tabListens
        ? context.select((SubscriptionService s) => s.plusFeaturesOpen)
        : context.read<SubscriptionService>().plusFeaturesOpen;
    // Trilhas abertas: com Plus, Minhas trilhas (sem as só sugeridas —
    // "Sair de todas" esvazia a folha); nenhuma escolhida, a 1ª sugestão.
    // Sem Plus, uma só (a da vaga ou a ativa) + no fim as começadas que
    // pararam no Plus.
    final freeTrails = plusOpen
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
    final openTrails = [
      ...freeTrails,
      if (!plusOpen)
        ...TrailProgress.plusTeaserTrails(
          trails,
          progress.completedMissions,
          clearedTrailModes: progress.clearedTrailModes,
          trailModes: progress.activeTrailModes,
          pinnedModes: progress.pinnedTrailDifficulties,
          completedOn: progress.missionCompletedOn,
          borrowed: progress.borrowedMissions,
        ),
    ];
    final active = freeTrails.firstOrNull;
    final current = active == null
        ? null
        : TrailProgress.getCurrentMission(active, progress.completedMissions);
    final activeJourney = active?.journey;
    // Todo card aparece; sem trilha publicada ainda, fica "Em breve"
    // (como Teologia hoje) e vai para o fim da linha — o que já dá para
    // andar vem primeiro, na ordem do catálogo.
    final shelves = [
      for (final shelf in TrailShelf.values)
        (
          shelf: shelf,
          cards: () {
            final all = [
              for (final journey in TrailJourney.forShelf(shelf))
                _infoFor(journey, trails, progress),
            ];
            return [
              ...all.where((info) => !info.locked),
              ...all.where((info) => info.locked),
            ];
          }(),
        ),
    ];

    final topPad = widget.topBar != null
        ? topInset + AppSpace.sm
        : widget.asPushedPage
        ? AppSpace.md
        : AppSpace.sm;
    final bottomPad = widget.asPushedPage
        ? 32 + MediaQuery.viewPaddingOf(context).bottom
        : scrollPaddingBelowNav(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = contentGutterOf(constraints.maxWidth);
        return ListView(
          padding: EdgeInsets.fromLTRB(0, topPad, 0, bottomPad),
          physics: const BouncingScrollPhysics(),
          children: [
            if (widget.topBar != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.screen,
                ),
                child: widget.topBar!,
              ),
              const SizedBox(height: AppSpace.afterTopBar),
            ],
            // Cena parada no meio: vem antes de tudo, com o Anan chamando.
            ValueListenableBuilder<SceneCheckpoint?>(
              valueListenable: SceneCheckpointService.instance.latest,
              builder: (context, cp, _) {
                final found = cp == null
                    ? null
                    : _pausedSceneIn(trails, cp.missionSlug);
                if (cp == null || found == null) return const SizedBox.shrink();
                final total = cp.exerciseIds.length.clamp(1, 999);
                return _reveal(
                  0,
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpace.screen + gutter,
                      0,
                      AppSpace.screen + gutter,
                      AppSpace.section,
                    ),
                    child: _PausedSceneCard(
                      sceneTitle: found.mission.localizedTitle,
                      trailTitle: found.trail.localizedTitle,
                      act: (cp.index + 1).clamp(1, total),
                      total: total,
                      onTap: () {
                        unawaited(
                          AnalyticsService.instance.logEvent(
                            'paused_scene_resume',
                            {'mission': cp.missionSlug, 'source': 'explore'},
                          ),
                        );
                        Navigator.of(
                          context,
                        ).pushNamed('/lesson', arguments: cp.missionSlug);
                      },
                    ),
                  ),
                );
              },
            ),
            if (active != null && current != null)
              _reveal(
                0,
                TickerMode(
                  enabled: widget.portalsActive,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpace.screen + gutter,
                      0,
                      AppSpace.screen + gutter,
                      AppSpace.section,
                    ),
                    child: _NowPlayingStrip(
                      trail: active,
                      mission: current,
                      progress: TrailProgress.getLiveProgress(
                        active,
                        progress.completedMissions,
                      ),
                      openCount: openTrails.length,
                      suggestion:
                          !progress.trailChosenAt.containsKey(active.slug) &&
                          !PlusAccess.giftedTrails.contains(active.slug) &&
                          TrailProgress.getLiveProgress(
                                active,
                                progress.completedMissions,
                              ).done ==
                              0,
                      // Mais de uma aberta: escolhe na folha; senão, o mapa.
                      onTap: openTrails.length > 1
                          ? () => _showOpenTrails(openTrails, progress)
                          : () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      TrailMapScreen(slug: active.slug),
                                ),
                              );
                            },
                    ),
                  ),
                ),
              ),
            _reveal(
              1,
              _TrailHubGrid(
                inset: AppSpace.screen + gutter,
                animate: widget.portalsActive,
                tiles: [
                  for (final hub in _TrailHub.values)
                    _hubTile(
                      hub,
                      shelves: shelves,
                      activeJourney: activeJourney,
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpace.screen + gutter,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _reveal(
                    2,
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpace.sm),
                      child: ComingSoonTrailsCard(
                        onSuggest: _suggestTrail,
                        onSuggestAuthor: _suggestAuthor,
                      ),
                    ),
                  ),
                  if (context.watch<SubscriptionService>().supportConfigured)
                    _reveal(
                      3,
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.section),
                        child: DonateCard(onDonate: _openDonate),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Porta da aba: uma linha ([TrailShelf]). As fixas têm arte e textos no
/// app; as do painel trazem os textos e o ícone ([ExploreShelf]).
@immutable
class _TrailHub {
  const _TrailHub(this.shelf);

  final TrailShelf shelf;

  /// Portas na ordem da aba. Linha do painel sem nenhum card não aparece.
  static List<_TrailHub> get values => [
    for (final shelf in TrailShelf.values)
      if (!shelf.isExtra || TrailJourney.forShelf(shelf).isNotEmpty)
        _TrailHub(shelf),
  ];

  /// Céu do card. Temas usa o do Novo Testamento para não repetir o da Bíblia.
  TrailRealm get sky =>
      shelf.extra?.sky ??
      switch (shelf.name) {
        'biblia' => TrailRealm.antigoTestamento,
        'tematicos' => TrailRealm.novoTestamento,
        'vidaCrista' => TrailRealm.vidaCrista,
        _ => TrailRealm.teologia,
      };

  CinematicGlyph get glyph {
    final extra = shelf.extra;
    if (extra != null) {
      return CinematicGlyph.values.asNameMap()[extra.glyph] ??
          RealmVisuals.of(extra.sky).glyph;
    }
    return switch (shelf.name) {
      'biblia' => CinematicGlyph.book,
      'tematicos' => CinematicGlyph.path,
      'vidaCrista' => CinematicGlyph.seed,
      _ => CinematicGlyph.scroll,
    };
  }

  /// Paisagem pintada do card: esquerda vazia para o texto, luz à direita.
  /// Linha do painel ainda não tem: usa o céu animado.
  String? get art => shelf.isExtra
      ? null
      : switch (shelf.name) {
          'biblia' => 'assets/art/hub_biblia.jpg',
          'tematicos' => 'assets/art/hub_temas.jpg',
          'vidaCrista' => 'assets/art/hub_vida_crista.jpg',
          _ => 'assets/art/hub_estudo.jpg',
        };

  /// Temas hospeda os motivos do onboarding (grátis); Bíblia é grátis.
  bool get plus =>
      shelf.extra?.plus ??
      (shelf != TrailShelf.biblia && shelf != TrailShelf.tematicos);
}

({String title, String subtitle}) _hubCopy(
  BuildContext context,
  _TrailHub hub,
) {
  final l10n = context.l10n;
  final extra = hub.shelf.extra;
  if (extra != null) {
    return (title: extra.localizedTitle, subtitle: extra.localizedSubtitle);
  }
  return (
    title: switch (hub.shelf.name) {
      'biblia' => l10n.trailsShelfBible,
      'tematicos' => l10n.trailsHubThemes,
      'vidaCrista' => TrailRealm.vidaCrista.label,
      _ => l10n.trailsHubStudy,
    },
    subtitle: switch (hub.shelf.name) {
      'biblia' => l10n.trailsHubBibleBody,
      'tematicos' => l10n.trailsHubThemesBody,
      'vidaCrista' => RealmVisuals.of(TrailRealm.vidaCrista).tagline,
      _ => l10n.trailsHubStudyBody,
    },
  );
}

/// O que há na porta, no card de apresentação acima dos caminhos.
String _hubIntro(BuildContext context, _TrailHub hub) {
  final l10n = context.l10n;
  final extra = hub.shelf.extra;
  if (extra != null) {
    final intro = extra.localizedIntro;
    return intro.isNotEmpty ? intro : extra.localizedSubtitle;
  }
  return switch (hub.shelf.name) {
    'biblia' => l10n.trailsDoorIntroBible,
    'tematicos' => l10n.trailsDoorIntroThemes,
    'vidaCrista' => l10n.trailsDoorIntroLife,
    _ => l10n.trailsDoorIntroStudy,
  };
}

_JourneyInfo _infoFor(
  TrailJourney journey,
  List<Trail> trails,
  ProgressService progress,
) {
  final journeyTrails = trails.where((t) => t.journey == journey).toList();
  final unlocked = journeyTrails
      .where(
        (t) =>
            TrailProgress.isTrailUnlocked(
              t,
              trails,
              progress.completedMissions,
              clearedTrailModes: progress.clearedTrailModes,
            ) &&
            t.missionSlugs.isNotEmpty &&
            !t.comingSoon,
      )
      .length;
  final completed = journeyTrails
      .where(
        (t) => TrailProgress.isTrailCompleted(
          t,
          progress.completedMissions,
          clearedTrailModes: progress.clearedTrailModes,
        ),
      )
      .length;
  return _JourneyInfo(
    journey: journey,
    trailCount: journeyTrails.length,
    unlockedCount: unlocked,
    completedCount: completed,
    locked: journeyTrails.every((t) => t.comingSoon || t.missionSlugs.isEmpty),
  );
}

class _HubTile {
  final _TrailHub hub;
  final String title;
  final String subtitle;
  final int trailCount;
  final int completedCount;
  final bool locked;
  final bool plus;
  final bool featured;
  final VoidCallback onTap;

  const _HubTile({
    required this.hub,
    required this.title,
    required this.subtitle,
    required this.trailCount,
    required this.completedCount,
    required this.locked,
    required this.plus,
    required this.featured,
    required this.onTap,
  });
}

/// Quatro portas em faixa: Bíblia, Temas, Vida Cristã, Estudo.
class _TrailHubGrid extends StatelessWidget {
  final double inset;
  final bool animate;
  final List<_HubTile> tiles;

  const _TrailHubGrid({
    required this.inset,
    required this.animate,
    required this.tiles,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(inset, 0, inset, AppSpace.lg),
      child: Column(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpace.md),
            PathCard(
              sky: tiles[i].hub.sky,
              art: tiles[i].hub.art,
              glyph: tiles[i].hub.glyph,
              title: tiles[i].title,
              subtitle: tiles[i].subtitle,
              trailCount: tiles[i].trailCount,
              completedCount: tiles[i].completedCount,
              locked: tiles[i].locked,
              plus: tiles[i].plus,
              featured: tiles[i].featured,
              animate: animate,
              onTap: tiles[i].onTap,
            ),
          ],
        ],
      ),
    );
  }
}

/// Porta de um card da aba: os caminhos da linha, um por card, em lista.
class _TrailDoorScreen extends StatelessWidget {
  final _TrailHub hub;
  final List<Trail> trails;
  final ValueChanged<TrailJourney> onOpenJourney;
  final ValueChanged<TrailJourney> onSoon;

  const _TrailDoorScreen({
    required this.hub,
    required this.trails,
    required this.onOpenJourney,
    required this.onSoon,
  });

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();
    final mode = progress.settings.appearanceMode;
    final appearance = AppearanceStyle.resolve(mode);
    final copy = _hubCopy(context, hub);
    final active = TrailProgress.findActiveTrail(
      trails,
      progress.completedMissions,
      clearedTrailModes: progress.clearedTrailModes,
      plusOpen: context.select((SubscriptionService s) => s.plusFeaturesOpen),
    );
    final activeJourney = active?.journey;
    final shelfCards = () {
      final all = [
        for (final journey in TrailJourney.forShelf(hub.shelf))
          _infoFor(journey, trails, progress),
      ];
      return [
        ...all.where((info) => !info.locked),
        ...all.where((info) => info.locked),
      ];
    }();

    return ImmersiveScaffold(
      mode: mode,
      style: appearance,
      frameBody: false,
      background: Stack(
        fit: StackFit.expand,
        children: [
          AmbientAtmosphere(phase: appearance.phase),
          HomeBrandBackdrop(style: appearance),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.screen,
              MediaQuery.viewPaddingOf(context).top + AppSpace.sm,
              AppSpace.screen,
              0,
            ),
            child: TopBar(
              inline: true,
              immersive: true,
              title: copy.title,
              subtitle: copy.subtitle,
              onBack: () => Navigator.pop(context),
              leadingGlyph: hub.glyph,
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final inset =
                    AppSpace.screen + contentGutterOf(constraints.maxWidth);
                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    inset,
                    AppSpace.lg,
                    inset,
                    32 + MediaQuery.viewPaddingOf(context).bottom,
                  ),
                  physics: const BouncingScrollPhysics(),
                  // O primeiro item é a apresentação da porta; depois, os cards.
                  itemCount: shelfCards.length + 1,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpace.md),
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return _DoorIntroCard(
                        body: _hubIntro(context, hub),
                        locked:
                            shelfCards.isEmpty ||
                            shelfCards.every((card) => card.locked),
                        trailCount: shelfCards.fold(
                          0,
                          (sum, card) => sum + card.trailCount,
                        ),
                        completedCount: shelfCards.fold(
                          0,
                          (sum, card) => sum + card.completedCount,
                        ),
                      );
                    }
                    final info = shelfCards[i - 1];
                    final journey = info.journey;
                    final visuals = RealmVisuals.of(journey.realm);
                    // AT e NT juntam categorias: falam como a área.
                    final whole = journey.categories.length > 1;
                    return PathCard(
                      sky: journey.realm,
                      art: journey.art,
                      glyph: whole
                          ? visuals.glyph
                          : TrailVisuals.forCategory(
                              journey.categories.single.id,
                            ),
                      eyebrow: whole ? visuals.eyebrow : null,
                      title: journey.label,
                      subtitle: journey.description,
                      trailCount: info.trailCount,
                      completedCount: info.completedCount,
                      locked: info.locked,
                      plus: journey.requiresPlus,
                      featured: journey == activeJourney,
                      animate: true,
                      detailed: true,
                      onTap: () => info.locked
                          ? onSoon(journey)
                          : onOpenJourney(journey),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Apresentação da porta: o tema, como as trilhas funcionam e quantas são.
/// Não abre nada — é só leitura, por isso fica sem a atmosfera dos cards.
/// É a fala do Anan ([AnanSpeech]) — carregando quando a porta toda ainda é
/// "Em breve".
class _DoorIntroCard extends StatelessWidget {
  final String body;
  final bool locked;
  final int trailCount;
  final int completedCount;

  const _DoorIntroCard({
    required this.body,
    required this.locked,
    required this.trailCount,
    required this.completedCount,
  });

  @override
  Widget build(BuildContext context) {
    final countLabel = locked
        ? context.l10n.commonComingSoon
        : completedCount > 0
        ? context.l10n.trailsRealmTrailsDone(completedCount, trailCount)
        : context.l10n.trailsRealmTrailCount(trailCount);
    return AnanSpeech(
      face: locked ? CloudFace.carregando : CloudFace.feliz,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionLabel(
            context.l10n.trailsDoorIntroLabel,
            size: 10,
            maxLines: 1,
            color: AnanSpeechBubble.muted,
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            body,
            style: AppTypography.body(size: 15, color: AnanSpeechBubble.ink),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            context.l10n.trailsDoorIntroHowItWorks,
            style: AppTypography.body(size: 13, color: AnanSpeechBubble.muted),
          ),
          if (trailCount > 0) ...[
            const SizedBox(height: AppSpace.md),
            Text(
              countLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(
                size: 13,
                weight: FontWeight.w700,
                color: locked ? AnanSpeechBubble.muted : AnanSpeechBubble.ink,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _JourneyInfo {
  final TrailJourney journey;
  final int trailCount;
  final int unlockedCount;
  final int completedCount;
  final bool locked;

  const _JourneyInfo({
    required this.journey,
    required this.trailCount,
    required this.unlockedCount,
    required this.completedCount,
    required this.locked,
  });

  double get ratio =>
      trailCount <= 0 ? 0 : (completedCount / trailCount).clamp(0.0, 1.0);
}

/// Próxima cena da trilha ativa — faixa compacta; o palco grande fica na Home.
/// Cena e trilha da cena parada, se ainda estão no catálogo.
({Trail trail, Mission mission})? _pausedSceneIn(
  List<Trail> trails,
  String missionSlug,
) {
  for (final trail in trails) {
    for (final mod in trail.modules) {
      for (final mission in mod.missions) {
        if (mission.slug == missionSlug) {
          return (trail: trail, mission: mission);
        }
      }
    }
  }
  return null;
}

/// Card do Explorar: a cena que ficou no meio, com o Anan chamando de
/// volta para a mesma pergunta.
class _PausedSceneCard extends StatelessWidget {
  final String sceneTitle;
  final String trailTitle;
  final int act;
  final int total;
  final VoidCallback onTap;

  const _PausedSceneCard({
    required this.sceneTitle,
    required this.trailTitle,
    required this.act,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.pausedSceneCardSemantics(sceneTitle),
      child: GlassCard(
        radius: AppMetrics.heroRadius,
        elevated: true,
        tint: AppRoles.action,
        padding: AppMetrics.cardPadding,
        onTap: () {
          ActHaptics.confirm();
          onTap();
        },
        child: Row(
          children: [
            const CloudMascot(face: CloudFace.triste, size: 56, react: false),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SectionLabel(
                    l10n.pausedSceneEyebrow,
                    size: 10,
                    color: AppRoles.action,
                    maxLines: 1,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sceneTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.title(size: 16, color: a.text),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.pausedSceneCardSubtitle(act, total, trailTitle),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(size: 12, color: a.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  AppProgressBar(
                    value: (act - 1) / total,
                    height: 6,
                    color: AppRoles.action,
                    trackColor: AppRoles.action.withValues(alpha: 0.18),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppRoles.action,
              ),
              child: SizedBox(
                width: 46,
                height: 46,
                child: Center(
                  child: CinematicIcon(
                    glyph: CinematicGlyph.forward,
                    size: AppMetrics.iconMd,
                    accent: AppRoles.onAction,
                    framed: false,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NowPlayingStrip extends StatefulWidget {
  final Trail trail;
  final Mission mission;
  final ({int done, int total, int pct}) progress;
  final VoidCallback onTap;

  /// Trilhas abertas (com esta). Com 2 ou mais o card vira "Suas trilhas
  /// abertas" e o toque abre a escolha.
  final int openCount;

  /// A trilha não é sua (nem começada nem escolhida): o app só sugere.
  final bool suggestion;

  const _NowPlayingStrip({
    required this.trail,
    required this.mission,
    required this.progress,
    this.openCount = 1,
    this.suggestion = false,
    required this.onTap,
  });

  @override
  State<_NowPlayingStrip> createState() => _NowPlayingStripState();
}

class _NowPlayingStripState extends State<_NowPlayingStrip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  late final Animation<double> _glow = _pulse.drive(
    Tween<double>(begin: 0.4, end: 1).chain(CurveTween(curve: AppMotion.move)),
  );
  bool _pressed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = AppMotion.reduced(context);
    final tickersOn = TickerMode.valuesOf(context).enabled;
    if (reduced || !tickersOn) {
      _pulse.stop();
      _pulse.value = 0.7;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    // Cartão "continuar" tem identidade própria (caminho, azul-luz): não
    // repete glifo/cor do cartão de jornada logo abaixo (ex.: Bíblia).
    const accent = AppColors.glow;
    final many = widget.openCount > 1;
    final label = many
        ? context.l10n.trailsOpenTitle
        : widget.suggestion
        ? context.l10n.trailsSuggestedStart
        : context.l10n.trailsInProgress;
    final p = widget.progress;
    final title = many
        ? context.l10n.trailsOpenMore(
            widget.trail.localizedTitle,
            widget.openCount - 1,
          )
        : widget.mission.localizedTitle;
    final subtitle = many
        ? context.l10n.trailsOpenSubtitle
        : context.l10n.trailsLabeledScenesOf(
            widget.trail.localizedTitle,
            p.done,
            p.total,
          );

    return Semantics(
      button: true,
      label: many
          ? context.l10n.trailsOpenTitle
          : context.l10n.trailsContinueSemantics(widget.mission.localizedTitle),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          ActHaptics.confirm();
          widget.onTap();
        },
        child: AnimatedScale(
          scale: _pressed ? 0.985 : 1,
          duration: AppMotion.quick,
          curve: AppMotion.enter,
          child: GlassCard(
            radius: AppMetrics.heroRadius,
            elevated: true,
            tint: accent,
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                AppMetrics.heroRadius - AppMetrics.cardBorderWidth,
              ),
              child: Stack(
                children: [
                  // Paisagem da trilha à direita, véu da esquerda para o texto.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Image.asset(
                        'assets/art/journey_${widget.trail.journey.name}.jpg',
                        fit: BoxFit.cover,
                        alignment: Alignment.centerRight,
                        cacheWidth:
                            (MediaQuery.sizeOf(context).width *
                                    MediaQuery.devicePixelRatioOf(context))
                                .round(),
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              a.cardFill.withValues(alpha: 0.97),
                              a.cardFill.withValues(alpha: 0.88),
                              a.cardFill.withValues(alpha: 0.25),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Halo do glifo — luz da trilha vazando pelo canto.
                  Positioned(
                    left: -40,
                    top: -50,
                    child: IgnorePointer(
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              accent.withValues(alpha: 0.28),
                              accent.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: AppMetrics.cardPadding,
                    child: Row(
                      children: [
                        CinematicIcon(
                          glyph: CinematicGlyph.path,
                          size: AppMetrics.iconHero,
                          accent: accent,
                          glowing: true,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SectionLabel(
                                label,
                                size: 10,
                                color: accent,
                                maxLines: 1,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.title(
                                  size: 16,
                                  color: a.text,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.body(
                                  size: 12,
                                  color: a.textSecondary,
                                ),
                              ),
                              // Várias trilhas: o progresso fica na folha.
                              if (!many) ...[
                                const SizedBox(height: 10),
                                AppProgressBar(
                                  value: p.total == 0 ? 0 : p.done / p.total,
                                  height: 6,
                                  color: accent,
                                  trackColor: accent.withValues(alpha: 0.18),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        RepaintBoundary(
                          child: SizedBox(
                            width: 50,
                            height: 50,
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: [
                                const Positioned.fill(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: accent,
                                    ),
                                  ),
                                ),
                                FadeTransition(
                                  opacity: _glow,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: accent.withValues(alpha: 0.46),
                                          blurRadius: 18,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: const SizedBox(
                                      width: 50,
                                      height: 50,
                                    ),
                                  ),
                                ),
                                const Center(
                                  child: CinematicIcon(
                                    glyph: CinematicGlyph.forward,
                                    size: AppMetrics.iconMd,
                                    accent: AppColors.primaryDark,
                                    framed: false,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Trilhas abertas na folha: uma linha por trilha, com o progresso; toque
/// abre o mapa dela.
class _OpenTrailsList extends StatelessWidget {
  final List<Trail> trails;
  final List<String> completed;
  final ValueChanged<Trail> onOpen;

  /// Trilha do motivo do onboarding — ganha o selo "Seu motivo".
  final String? intentSlug;

  /// Sem Plus, a trilha cuja próxima cena pede o Plus ganha o selo dele.
  final bool plusOpen;

  const _OpenTrailsList({
    required this.trails,
    required this.completed,
    required this.onOpen,
    this.intentSlug,
    this.plusOpen = true,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    // Direto na folha, sem card: o painel já é a superfície.
    return Column(
      children: [
        for (var i = 0; i < trails.length; i++) ...[
          if (i > 0)
            const ListDivider(indent: AppMetrics.leadingIcon + AppSpace.md),
          _row(context, a, trails[i]),
        ],
      ],
    );
  }

  Widget _row(BuildContext context, AppearanceStyle a, Trail trail) {
    final visuals = TrailVisuals.forTrail(trail);
    final p = TrailProgress.getLiveProgress(trail, completed);
    final plusTag =
        !plusOpen && TrailProgress.nextSceneNeedsPlus(trail, completed);
    // Coleção na frente: separa "Gênesis 1–11" (Panorama) de "Gênesis"
    // (Antigo Testamento). Some quando repete o nome ("Conhecer a Deus").
    final title = trail.shortTitle;
    final label = trail.journey.label;
    final collection = label.toLowerCase() == title.toLowerCase()
        ? null
        : label;
    final scenes = context.l10n.trailsScenesOf(p.done, p.total);
    return Semantics(
      button: true,
      label: plusTag ? context.l10n.paywallTitle : null,
      child: InkWell(
        onTap: () {
          ActHaptics.tap();
          onOpen(trail);
        },
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
          child: Row(
            children: [
              CinematicIcon(
                glyph: visuals.glyph,
                size: AppMetrics.leadingIcon,
                accent: visuals.accent,
                glowing: false,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.title(size: 14, color: a.text),
                          ),
                        ),
                        if (trail.slug == intentSlug) ...[
                          const SizedBox(width: AppSpace.sm),
                          SoftBadge(
                            text: context.l10n.settingsIntentLabel,
                            accent: visuals.accent,
                          ),
                        ],
                        if (plusTag) ...[
                          const SizedBox(width: AppSpace.xs),
                          const CinematicIcon(
                            glyph: CinematicGlyph.plus,
                            size: 18,
                            framed: false,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      collection == null ? scenes : '$collection · $scenes',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(
                        size: 12,
                        color: a.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    AppProgressBar(
                      value: p.total == 0 ? 0 : p.done / p.total,
                      height: 4,
                      color: visuals.accent,
                      trackColor: visuals.accent.withValues(alpha: 0.18),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.md),
              ListChevron(color: a.textFaint),
            ],
          ),
        ),
      ),
    );
  }
}
