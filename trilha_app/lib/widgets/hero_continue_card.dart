import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../cinematic/cinematic_resolver.dart';
import '../data/trail_art.dart';
import '../models/difficulty.dart';
import '../models/trail.dart';
import '../services/analytics_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/dust_copy.dart';
import '../utils/layout_utils.dart';
import '../utils/difficulty_visuals.dart';
import 'act_feel.dart';
import 'cinematic_backdrop.dart';
import 'cinematic_icon.dart';
import 'hero_card_atmosphere.dart';
import 'immersive_background.dart';
import 'postcard.dart';
import 'cloud_mascot.dart';
import 'ui_primitives.dart';
import '../l10n/app_language.dart';

/// Próxima cena — CTA único. Pintura da cena em cima (selo "Cena N de M"),
/// painel escuro embaixo (ato, título, modo · referência · tempo, o que falta
/// hoje e o que a cena paga, botão) e o Anan na emenda. Três humores: em risco
/// = poeira, gelo usado = congelado, em dia = limpo. Pó e gelo ficam na
/// pintura; o painel é de leitura.
class HeroContinueCard extends StatefulWidget {
  final Mission? mission;
  final String trailTitle;
  final String trailSlug;
  final String trailColor;
  final VoidCallback? onTap;
  final VoidCallback? onExploreTrails;
  final bool goalMet;
  final bool atRisk;

  /// Vitrine do Peregrino+: a próxima cena da trilha pede o Plus. O card
  /// fica em dia (sem poeira nem gelo), com cadeado, e o CTA chama o Plus.
  final bool plusLocked;

  /// Ato da cena ("A Promessa") e a posição dela no ato ("Cena 4 de 12").
  final String? actTitle;
  final int? sceneNumber;
  final int? sceneCount;

  /// Há mais de uma trilha no carrossel: o nome dela entra antes do ato.
  final bool showTrail;

  const HeroContinueCard({
    super.key,
    required this.mission,
    required this.trailTitle,
    this.trailSlug = 'genesis-1-11',
    this.trailColor = '#1B3A5C',
    this.onTap,
    this.onExploreTrails,
    this.goalMet = false,
    this.atRisk = false,
    this.plusLocked = false,
    this.actTitle,
    this.sceneNumber,
    this.sceneCount,
    this.showTrail = false,
  });

  /// Altura estimada do header da Home acima do hero (saudação + pulso +
  /// semana). Usada só para caber o CTA acima do menu flutuante.
  static const homeHeaderReserve = 128.0;

  /// Menor palco que ainda comporta título + CTA sem cortar.
  static const minStageHeight = 360.0;

  /// Palco adaptativo: o ideal de [AppMetrics.heroStageHeight], mas nunca
  /// empurrando o CTA para trás do menu flutuante no primeiro viewport.
  static double stageHeight(BuildContext context) {
    final screen = MediaQuery.sizeOf(context).height;
    final ideal = AppMetrics.heroStageHeight(screen);
    final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4);
    final above =
        MediaQuery.viewPaddingOf(context).top +
        AppSpace.sm +
        homeHeaderReserve * textScale +
        AppSpace.lg;
    final room = screen - above - scrollPaddingBelowNav(context);
    // Letra grande pede mais painel: sem isto, em tela pequena o texto subia
    // por cima do selo da pintura.
    final floor = minStageHeight + (textScale - 1) * 300;
    return math.max(math.min(ideal, math.max(minStageHeight, room)), floor);
  }

  @override
  State<HeroContinueCard> createState() => _HeroContinueCardState();
}

class _HeroContinueCardState extends State<HeroContinueCard>
    with TickerProviderStateMixin {
  Timer? _tick;
  late final AnimationController _pulseController;
  late final AnimationController _burst;
  final _stageKey = GlobalKey();
  Offset _burstOrigin = Offset.zero;
  bool _launching = false;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _syncTick(widget.atRisk);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _burst = AnimationController(vsync: this, duration: AppMotion.slow);
  }

  /// Toque vira gesto: o pó sopra / o gelo trinca / a luz abre — e só então
  /// a cena abre. Curto o bastante para não parecer atraso.
  Future<void> _launch(Offset globalPosition) async {
    if (_launching) return;
    _launching = true;
    final box = _stageKey.currentContext?.findRenderObject() as RenderBox?;
    _burstOrigin = box != null
        ? box.globalToLocal(globalPosition)
        : Offset.zero;
    ActHaptics.confirm();
    unawaited(_burst.forward(from: 0));
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    widget.onTap?.call();
    // Timer, não o ticker: sob a rota nova o ticker fica mudo e a rajada
    // reapareceria na volta.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _burst.stop();
    _burst.value = 0;
    _launching = false;
  }

  /// Botão de "seguir caminhando" (dia fechado): a rajada sai do centro do
  /// palco, já que o toque não traz posição.
  void _launchFromCenter() {
    unawaited(
      AnalyticsService.instance.logEvent('extra_scene_start', {
        'trail': widget.trailSlug,
      }),
    );
    final box = _stageKey.currentContext?.findRenderObject() as RenderBox?;
    final center = box == null
        ? Offset.zero
        : box.localToGlobal(box.size.center(Offset.zero));
    _launch(center);
  }

  /// Dia em que o card de dia fechado já foi registrado (um evento por dia).
  static String? _closedLoggedOn;

  void _logDayClosed() {
    final now = DateTime.now();
    final day = '${now.year}-${now.month}-${now.day}';
    if (_closedLoggedOn == day) return;
    _closedLoggedOn = day;
    unawaited(AnalyticsService.instance.logEvent('home_day_closed_view'));
  }

  static String _fold(String? s) => (s ?? '').trim().toLowerCase();

  static bool _sameTitle(String? a, String b) =>
      _fold(a).isNotEmpty && _fold(a) == _fold(b);

  @override
  void didUpdateWidget(covariant HeroContinueCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.atRisk != widget.atRisk) {
      _syncTick(widget.atRisk);
    }
  }

  void _syncTick(bool atRisk) {
    _tick?.cancel();
    _tick = null;
    if (!atRisk) return;
    _tick = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _pulseController.dispose();
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mission = widget.mission;
    if (mission == null) return _completedState(context);

    // Painel no chão do tema. Foto da cena fica fora do ArtLift (cores
    // naturais); só o mundo pintado sobe com o azul do look.
    final a = Appearance.of(context);
    final page = a;
    final progress = context.select(
      (ProgressService p) => (
        hasFreeze: p.hasStreakFreeze,
        walkedToday: p.walkedToday,
        returningAfterGap: p.isReturningAfterGap,
        yesterdayFrozen: p.yesterdayWasFrozen,
        sceneRevealed: p.sceneRevealed(mission.slug),
        lastPlayedDate: p.lastPlayedDate,
        streakRiskCountdown: p.streakRiskCountdown,
        streak: p.streak,
        nextTitle: p.nextSceneTitle,
        nextTease: p.nextSceneTease,
        dailyGoal: p.settings.dailyGoal,
        doneToday: p.walkedToday ? p.missionsToday : 0,
        mode:
            TrailDifficulty.fromId(
              p.difficultyForScene(widget.trailSlug, mission.slug),
            ) ??
            TrailDifficulty.semente,
        worth: p.sceneWorth(
          widget.trailSlug,
          mission.slug,
          p.difficultyForScene(widget.trailSlug, mission.slug) ??
              TrailDifficulty.semente.id,
          travessia: mission.isBoss,
        ),
      ),
    );
    final hasFreeze = progress.hasFreeze;
    final walkedToday = progress.walkedToday;
    final returningAfterGap = progress.returningAfterGap;
    final locked = widget.plusLocked;
    final mood = locked
        ? HeroCardMood.alive
        : resolveHeroCardMood(
            atRisk: widget.atRisk,
            yesterdayFrozen: progress.yesterdayFrozen,
            walkedToday: walkedToday,
            returningAfterGap: returningAfterGap,
          );
    // Dia fechado: o Anan descansa (o pulso chama para jogar).
    final dayClosed = !locked && widget.goalMet && mood == HeroCardMood.alive;
    if (mood == HeroCardMood.alive &&
        !dayClosed &&
        !AppMotion.reduced(context)) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else if (_pulseController.isAnimating) {
      _pulseController.stop();
      if (mood == HeroCardMood.alive) _pulseController.value = 0.55;
    }
    final style = HeroCardMoodStyle.of(mood, a, atRisk: widget.atRisk);

    // Meta cumprida: o dia fecha. O card mostra "Hoje feito", a cena vira a
    // de amanhã e a cena a mais fica num botão secundário (só ele abre).
    final resting = dayClosed;
    if (resting) _logDayClosed();
    final l10n = context.l10n;
    // A prévia guardada (lembrete e widget) é da trilha ativa: só entra no
    // card cuja cena é a mesma.
    final isTomorrow =
        resting && _sameTitle(progress.nextTitle, mission.localizedTitle);
    final tomorrowTease = isTomorrow ? (progress.nextTease ?? '').trim() : '';
    final ctaLabel = locked
        ? l10n.heroEndPlusCta
        : resting
        ? l10n.homeDayClosedCta
        : switch (mood) {
            HeroCardMood.frozen => l10n.commonContinue,
            HeroCardMood.dusty => l10n.commonContinue,
            HeroCardMood.alive =>
              resting || walkedToday
                  ? l10n.commonNextScene
                  : progress.lastPlayedDate == null
                  ? l10n.commonStart
                  : l10n.commonContinue,
          };
    // Mesma pintura do card da cena no mapa; sem arte de cena, a da trilha.
    final sceneArt = TrailArt.ofScene(widget.trailSlug, mission.slug);
    final world = sceneArt == null
        ? CinematicResolver.ambientForHome(
            trailSlug: widget.trailSlug,
            missionTitle: mission.localizedTitle,
            missionSlug: mission.slug,
          )
        : null;

    final countdown = progress.streakRiskCountdown;
    final riskLine = switch (mood) {
      HeroCardMood.frozen => l10n.homeHeroFrozenLine,
      HeroCardMood.dusty =>
        returningAfterGap
            ? DustCopy.heroGapLine(hasFreeze: hasFreeze)
            : DustCopy.heroRiskLine(
                countdown: countdown,
                hasFreeze: hasFreeze,
                streak: progress.streak,
              ),
      HeroCardMood.alive => null,
    };

    // Ato da cena no painel ("A PROMESSA"); a posição nele ("CENA 4 DE 12")
    // vai num selo no topo da pintura. Sem ato (trilha de um bloco só), o
    // nome da trilha segura a linha.
    final act = (widget.actTitle ?? '').trim();
    final scenePos = resting
        ? null
        : widget.sceneNumber != null && widget.sceneCount != null
        ? l10n.homeHeroSceneOf(widget.sceneNumber!, widget.sceneCount!)
        : null;
    final place = act.isEmpty
        ? widget.trailTitle
        : widget.showTrail
        ? '${widget.trailTitle} · $act'
        : act;
    // Amanhã já toma o lugar do ato quando a trilha também está na linha.
    final eyebrow = isTomorrow
        ? '${l10n.homeHeroTomorrow} · '
              '${widget.showTrail ? widget.trailTitle : place}'
        : place;
    final ref = (mission.hookRef ?? '').trim();

    final heroHeight = HeroContinueCard.stageHeight(context);
    // Palco baixo (telas ~800dp com header): tudo um pouco mais junto.
    final compact = heroHeight < 400;
    final panel = _panelColor(mood, a);
    final pressed = _pressed && !resting;
    // Dia fechado: a cena a mais é escolha, não o chamado do dia — botão
    // secundário.
    final cta = resting
        ? GhostCta(
            label: ctaLabel,
            expanded: true,
            matchCopper: true,
            onTap: _launchFromCenter,
          )
        : _HeroCta(label: ctaLabel);

    return Semantics(
      // Dia fechado: só o botão abre a cena; o card não é botão.
      button: !resting,
      label: resting
          ? '${mission.localizedTitle} · ${widget.trailTitle}'
          : '$ctaLabel · ${mission.localizedTitle} · ${widget.trailTitle}',
      child: GestureDetector(
        onTapDown: resting ? null : (_) => setState(() => _pressed = true),
        onTapUp: resting
            ? null
            : (details) {
                setState(() => _pressed = false);
                _launch(details.globalPosition);
              },
        onTapCancel: resting ? null : () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: pressed ? 0.986 : 1.0,
          duration: AppMotion.instant,
          curve: AppMotion.enter,
          child: SizedBox(
            height: heroHeight,
            child: _ground(
              panel: panel,
              border: style.border,
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Faixa da pintura: fica com o que sobra do palco.
                      Expanded(
                        child: Stack(
                          // O véu da emenda passa um ponto para baixo.
                          clipBehavior: Clip.none,
                          fit: StackFit.expand,
                          children: [
                            if (sceneArt != null)
                              _veiledIf(
                                !progress.sceneRevealed,
                                Image.asset(
                                  sceneArt,
                                  fit: BoxFit.cover,
                                  alignment: const Alignment(0, -0.2),
                                  gaplessPlayback: true,
                                  filterQuality: FilterQuality.medium,
                                  // Postal ainda não revelado: pintura
                                  // velada, decodificada pequena.
                                  cacheWidth: progress.sceneRevealed
                                      ? (MediaQuery.sizeOf(context).width *
                                                MediaQuery.devicePixelRatioOf(
                                                  context,
                                                ))
                                            .round()
                                      : sceneTeaseDecodeWidth,
                                  // Já em cache: aparece direto. Primeira
                                  // vez: entra suave sobre o chão escuro.
                                  frameBuilder: (context, child, frame, sync) =>
                                      sync
                                      ? child
                                      : AnimatedOpacity(
                                          opacity: frame == null ? 0 : 1,
                                          duration: AppMotion.slow,
                                          curve: AppMotion.enter,
                                          child: child,
                                        ),
                                ),
                              )
                            else
                              ArtLift(
                                page: page,
                                child: HeroCardColorGrade(
                                  mood: mood,
                                  child: CinematicBackdrop(world: world!),
                                ),
                              ),
                            // Pó e gelo sob o véu da emenda: somem antes do
                            // texto e nunca passam por cima do botão. O
                            // recorte segura o brilho borrado da beirada,
                            // que vazava para o painel.
                            ClipRect(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  HeroCardAtmosphere(
                                    mood: mood,
                                    layer: HeroAtmosphereLayer.back,
                                  ),
                                  if (mood != HeroCardMood.alive)
                                    HeroCardAtmosphere(
                                      mood: mood,
                                      layer: HeroAtmosphereLayer.front,
                                    ),
                                ],
                              ),
                            ),
                            // Emenda: a pintura se desfaz no painel. Fecha
                            // antes do fim e passa um ponto da beirada, para
                            // o arredondamento de pixel não deixar risco.
                            Positioned(
                              left: 0,
                              top: 0,
                              right: 0,
                              bottom: -1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      panel.withValues(alpha: 0),
                                      panel.withValues(alpha: 0),
                                      panel,
                                      panel,
                                    ],
                                    stops: const [0.0, 0.5, 0.97, 1.0],
                                  ),
                                ),
                              ),
                            ),
                            // Topo da pintura: posição da cena no ato
                            // ("Cena 1 de 5") e, na vitrine, o cadeado.
                            if (locked || resting || scenePos != null)
                              Positioned(
                                left: 16,
                                top: 16,
                                right: 16,
                                // Sobre a pintura: selos com a tinta da
                                // noite em qualquer tema.
                                child: Appearance(
                                  style: AppearanceStyle.resolve(
                                    AppearanceMode.night,
                                  ),
                                  mode: AppearanceMode.night,
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      if (resting)
                                        _Chip(
                                          l10n.homeDayClosedChip,
                                          glyph: CinematicGlyph.check,
                                          accent: AppRoles.reward,
                                        ),
                                      if (scenePos != null) _Chip(scenePos),
                                      if (locked)
                                        _Chip(
                                          l10n.paywallTitle,
                                          glyph: CinematicGlyph.lock,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      _InfoPanel(
                        compact: compact,
                        eyebrow: eyebrow,
                        title: mission.localizedTitle,
                        mode: progress.mode,
                        reference: ref,
                        minutes: l10n.homeHeroMinutes,
                        riskLine: riskLine,
                        // No papel claro o aviso desce até ter contraste.
                        riskColor: a.onDark ? style.label : a.ink(style.label),
                        plusLine: locked
                            ? l10n.homeHeroPlusLine
                            : tomorrowTease.isNotEmpty
                            ? tomorrowTease
                            : null,
                        // A vitrine do Plus não promete passos.
                        stakes: locked
                            ? null
                            : _Stakes(
                                done: progress.doneToday,
                                goal: progress.dailyGoal,
                                steps: progress.worth,
                                extra: resting,
                              ),
                        cta: cta,
                        mascot: RepaintBoundary(
                          // Pulso isolado: sem isso cada frame repinta o
                          // card inteiro.
                          child: AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) => Transform.scale(
                              scale: mood == HeroCardMood.alive
                                  ? 1.0 + _pulseController.value * 0.05
                                  : 1.0,
                              child: child,
                            ),
                            child: CloudMascot(
                              face: switch (mood) {
                                HeroCardMood.alive => CloudFace.feliz,
                                HeroCardMood.dusty => CloudFace.triste,
                                HeroCardMood.frozen => CloudFace.carregando,
                              },
                              size: 54,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _burst,
                        builder: (context, _) => CustomPaint(
                          painter: HeroTapBurstPainter(
                            mood: mood,
                            progress: _burst.value,
                            origin: _burstOrigin,
                          ),
                        ),
                      ),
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

  /// Chão do cartão: o card padrão do app (GlassCard: raio único, borda HUD,
  /// sombra) com a borda na cor do humor.
  Widget _ground({
    required Color panel,
    required Color border,
    required Widget child,
  }) {
    return GlassCard(
      padding: EdgeInsets.zero,
      elevated: true,
      color: panel,
      borderColor: border,
      child: ClipRRect(
        key: _stageKey,
        borderRadius: BorderRadius.circular(
          AppMetrics.cardRadius - _borderWidth,
        ),
        child: child,
      ),
    );
  }

  /// Borda do [GlassCard] com cor explícita: a recorte por dentro casa com
  /// ela.
  static const _borderWidth = AppMetrics.cardBorderWidth + 0.25;

  /// Fundo do painel de texto: o chão do tema ([AppearanceStyle.artGround]),
  /// puxado para o gelo ou para a poeira conforme o humor.
  static Color _panelColor(HeroCardMood mood, AppearanceStyle a) {
    final base = a.artGround;
    return switch (mood) {
      HeroCardMood.alive => base,
      HeroCardMood.frozen =>
        a.onDark
            ? Color.lerp(base, AppColors.iceDeep, 0.35)!
            : Color.lerp(base, AppColors.iceSoft, 0.3)!,
      HeroCardMood.dusty =>
        a.onDark
            ? Color.lerp(base, const Color(0xFF2A1A0C), 0.6)!
            : Color.lerp(base, const Color(0xFFE2C9A0), 0.45)!,
    };
  }

  Widget _completedState(BuildContext context) {
    final a = Appearance.of(context);
    return GlassCard(
      onTap: widget.onExploreTrails,
      glow: 0.3,
      tint: AppRoles.presence,
      radius: AppMetrics.heroRadius,
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          const CinematicIcon(
            glyph: CinematicGlyph.crown,
            size: AppMetrics.iconHero,
            accent: AppRoles.presence,
            glowing: false,
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.homeTrailDoneTitle,
            style: AppTypography.display(size: 28, color: a.text),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.homeTrailDoneBody,
            textAlign: TextAlign.center,
            style: AppTypography.body(color: a.textSecondary),
          ),
          if (widget.onExploreTrails != null) ...[
            const SizedBox(height: 20),
            // Antes vinha sem onTap e aparecia apagado (parecia desligado).
            CopperCta(
              label: context.l10n.homeSeeTrails,
              expanded: false,
              onTap: widget.onExploreTrails,
            ),
          ],
        ],
      ),
    );
  }
}

/// CTA do herói: o botão principal do app, na versão grande, só com o verbo.
/// Os passos ficam no card, logo acima ([_Stakes]).
class _HeroCta extends StatelessWidget {
  final String label;

  const _HeroCta({required this.label});

  @override
  Widget build(BuildContext context) {
    return CopperCta(
      label: label,
      large: true,
      decorative: true,
      showArrow: false,
      trailing: null,
    );
  }
}

/// Metade de baixo do herói: ato, título, modo · referência · tempo, o aviso
/// de risco/gelo (ou a prévia de amanhã), a linha do dia e o botão. O Anan
/// senta na emenda com a pintura, à direita.
class _InfoPanel extends StatelessWidget {
  final bool compact;
  final String eyebrow;
  final String title;
  final TrailDifficulty mode;
  final String reference;
  final String minutes;
  final String? riskLine;
  final Color riskColor;
  final String? plusLine;
  final Widget? stakes;
  final Widget cta;
  final Widget mascot;

  const _InfoPanel({
    required this.compact,
    required this.eyebrow,
    required this.title,
    required this.mode,
    required this.reference,
    required this.minutes,
    required this.riskLine,
    required this.riskColor,
    required this.plusLine,
    required this.stakes,
    required this.cta,
    required this.mascot,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final gap = compact ? 12.0 : 16.0;
    // No papel claro a cor do modo desce até ter contraste.
    final modeColor = a.onDark
        ? DifficultyVisuals.accentFor(mode)
        : a.ink(DifficultyVisuals.accentFor(mode));
    final metaStyle = AppTypography.body(
      size: 12.5,
      weight: FontWeight.w700,
      color: a.textSecondary,
    );
    final status = riskLine ?? plusLine;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpace.lg,
            compact ? 10 : 14,
            AppSpace.lg,
            AppSpace.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // O ato inteiro, em até duas linhas — sem cortar palavra. O
              // respiro à direita é o lugar do Anan.
              Padding(
                padding: const EdgeInsets.only(right: 56),
                child: SectionLabel(
                  eyebrow,
                  size: 10,
                  maxLines: 2,
                  color: a.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.display(
                  size: compact ? 24 : 28,
                  height: 1.08,
                  weight: FontWeight.w900,
                  color: a.text,
                ),
              ),
              SizedBox(height: compact ? 6 : 8),
              // Corrido, não em colunas: com letra grande quebra em duas
              // linhas em vez de cortar o tempo.
              Text.rich(
                TextSpan(
                  children: [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 1, right: 7),
                        child: Transform.rotate(
                          angle: math.pi / 4,
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: modeColor,
                              borderRadius: BorderRadius.circular(1.5),
                            ),
                          ),
                        ),
                      ),
                    ),
                    TextSpan(
                      text: mode.labelPt,
                      style: TextStyle(color: modeColor),
                    ),
                    TextSpan(
                      text: [
                        if (reference.isNotEmpty) reference,
                        // "~3 min" não se separa na quebra.
                        minutes.replaceAll(' ', '\u00A0'),
                      ].map((t) => ' · $t').join(),
                    ),
                  ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: metaStyle,
              ),
              SizedBox(height: gap),
              if (status != null)
                Text(
                  status,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    size: 13,
                    weight: FontWeight.w700,
                    height: 1.3,
                    color: riskLine != null ? riskColor : a.textSecondary,
                  ),
                ),
              if (stakes case final stakes?) ...[
                if (status != null) const SizedBox(height: AppSpace.sm),
                stakes,
              ],
              SizedBox(height: compact ? 10 : 12),
              cta,
            ],
          ),
        ),
        Positioned(top: -30, right: 14, child: mascot),
      ],
    );
  }
}

/// A linha do dia, colada no botão: à esquerda o que falta hoje ("1 de 3
/// cenas hoje"), à direita o que a cena paga. Meta de mais de uma cena ganha
/// um gomo por cena; a de uma só já está dita no texto. Dia fechado: a cena a
/// mais é "Extra de hoje".
class _Stakes extends StatelessWidget {
  final int done;
  final int goal;
  final int steps;
  final bool extra;

  const _Stakes({
    required this.done,
    required this.goal,
    required this.steps,
    required this.extra,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final safeGoal = goal < 1 ? 1 : goal;
    final shown = done.clamp(0, safeGoal);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Sem espaço para os dois lado a lado, os passos descem inteiros.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpace.md,
          runSpacing: 2,
          children: [
            Text(
              extra
                  ? l10n.homeHeroExtraLabel
                  : l10n.homeHeroGoalToday(shown, safeGoal),
              style: AppTypography.body(
                size: 13,
                weight: FontWeight.w700,
                color: a.text,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CinematicIcon(
                  glyph: CinematicGlyph.sneaker,
                  size: 15,
                  accent: AppRoles.reward,
                  glowing: false,
                  framed: false,
                ),
                const SizedBox(width: 5),
                Text(
                  l10n.homeHeroSteps(steps),
                  style: AppTypography.body(
                    size: 13,
                    weight: FontWeight.w800,
                    // No papel claro o ouro puro some: desce até ter contraste.
                    color: a.onDark
                        ? AppRoles.reward
                        : Color.lerp(AppRoles.reward, Colors.black, 0.45)!,
                  ),
                ),
              ],
            ),
          ],
        ),
        if (safeGoal > 1 && !extra) ...[
          const SizedBox(height: 6),
          Row(
            spacing: 4,
            children: [
              for (var i = 0; i < safeGoal; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: AppMotion.of(context, AppMotion.slow),
                    curve: AppMotion.enter,
                    height: 4,
                    decoration: BoxDecoration(
                      color: i < shown
                          ? AppRoles.presence
                          : a.text.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadii.hair),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Etiqueta sobre a pintura: véu escuro para ler, borda neutra do chrome.
class _Chip extends StatelessWidget {
  final String label;
  final CinematicGlyph? glyph;
  final Color accent;

  const _Chip(this.label, {this.glyph, this.accent = AppRoles.chrome});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(width: 1.5, color: a.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph case final glyph?) ...[
            CinematicIcon(
              glyph: glyph,
              size: AppMetrics.iconSm,
              accent: accent,
              glowing: false,
              framed: false,
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: SectionLabel(label, size: 10, maxLines: 1, color: a.text),
          ),
        ],
      ),
    );
  }
}

/// Postal ainda não revelado: véu leve (cor quase inteira, pintura em
/// baixa), para o herói não virar mancha escura.
Widget _veiledIf(bool veiled, Widget child) =>
    veiled ? ColorFiltered(colorFilter: sceneTeaseFilter, child: child) : child;
