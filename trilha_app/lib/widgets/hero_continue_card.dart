import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../cinematic/cinematic_resolver.dart';
import '../data/trail_art.dart';
import '../models/difficulty.dart';
import '../models/trail.dart';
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

  /// Papel da trilha no carrossel ("Principal", "Secundária", "Presente"):
  /// selo sobre a pintura. Nulo com uma trilha só.
  final String? role;

  const HeroContinueCard({
    super.key,
    required this.mission,
    required this.trailTitle,
    this.trailSlug = 'genesis-1-11',
    this.trailColor = '#1B3A5C',
    this.onTap,
    this.onExploreTrails,
    this.atRisk = false,
    this.plusLocked = false,
    this.actTitle,
    this.sceneNumber,
    this.sceneCount,
    this.showTrail = false,
    this.role,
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

  /// Ato sem o trecho de capítulos ("Criação e queda · cap. 1–5" →
  /// "Criação e queda"): a referência da cena já diz onde ela está.
  static String actName(String? title) => (title ?? '')
      .trim()
      .replaceFirst(
        RegExp(
          r'\s*·\s*(caps?\.|chs?\.|cap[íi]tulos?|chapters?|salmos|psalms)'
          r'\s*\d.*$',
          caseSensitive: false,
        ),
        '',
      )
      .trim();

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
        hasFreeze: p.freezeWillCover,
        walkedToday: p.walkedToday,
        returningAfterGap: p.isReturningAfterGap,
        yesterdayFrozen: p.yesterdayWasFrozen,
        sceneRevealed: p.sceneRevealed(mission.slug),
        lastPlayedDate: p.lastPlayedDate,
        streakRiskCountdown: p.streakRiskCountdown,
        riskUrgent: p.isStreakAtRiskUrgent,
        streak: p.streakNow,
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
    // Pó e contagem só nas últimas horas do dia (o tique de 1 min vira o
    // card na hora certa); antes disso, card limpo.
    final atRisk = widget.atRisk && progress.riskUrgent;
    final mood = locked
        ? HeroCardMood.alive
        : resolveHeroCardMood(
            atRisk: atRisk,
            yesterdayFrozen: progress.yesterdayFrozen,
            walkedToday: walkedToday,
            returningAfterGap: returningAfterGap,
          );
    // O pulso chama para jogar: o card é sempre a próxima cena (sem meta
    // nem "dia fechado"; decisão 2026-12-18).
    if (mood == HeroCardMood.alive && !AppMotion.reduced(context)) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else if (_pulseController.isAnimating) {
      _pulseController.stop();
      if (mood == HeroCardMood.alive) _pulseController.value = 0.55;
    }
    final style = HeroCardMoodStyle.of(mood, a, atRisk: atRisk);

    final l10n = context.l10n;
    final ctaLabel = locked
        ? l10n.heroEndPlusCta
        : switch (mood) {
            HeroCardMood.frozen => l10n.commonContinue,
            HeroCardMood.dusty => l10n.commonContinue,
            HeroCardMood.alive =>
              walkedToday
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
            // Buraco já aberto: o gelo agiria na virada; se não agiu, não cobre.
            ? DustCopy.heroGapLine(hasFreeze: false)
            : DustCopy.heroRiskLine(
                countdown: countdown,
                hasFreeze: hasFreeze,
                streak: progress.streak,
              ),
      HeroCardMood.alive => null,
    };

    // Linha de cima: onde a cena está na história, dita uma vez só —
    // ato e posição nele ("CRIAÇÃO E QUEDA · CENA 2 DE 5"). O livro e os
    // versículos ficam na referência ("Gênesis 2:18–24"): o nome da trilha
    // só entra quando ela não é o próprio livro (Advento, Gênesis 1–11), e
    // o "· cap. 1–5" do ato sai. Sem ato, o nome da trilha segura a linha.
    final ref = (mission.hookRef ?? '').trim();
    final act = HeroContinueCard.actName(widget.actTitle);
    final scenePos = widget.sceneNumber != null && widget.sceneCount != null
        ? l10n.homeHeroSceneOf(widget.sceneNumber!, widget.sceneCount!)
        : null;
    final trailInRef = ref.startsWith('${widget.trailTitle} ');
    final place = act.isEmpty
        ? widget.trailTitle
        : widget.showTrail && !trailInRef
        ? '${widget.trailTitle} · $act'
        : act;
    final eyebrow = [place, ?scenePos].join(' · ');

    final heroHeight = HeroContinueCard.stageHeight(context);
    // Palco baixo (telas ~800dp com header): tudo um pouco mais junto.
    final compact = heroHeight < 400;
    final panel = _panelColor(mood, a);
    final pressed = _pressed;
    final cta = _HeroCta(label: ctaLabel);

    return Semantics(
      button: true,
      label: '$ctaLabel · ${mission.localizedTitle} · ${widget.trailTitle}',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (details) {
          setState(() => _pressed = false);
          _launch(details.globalPosition);
        },
        onTapCancel: () => setState(() => _pressed = false),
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
                            // Topo da pintura: dia fechado, modo da cena,
                            // papel da trilha no carrossel e, na vitrine, o
                            // cadeado.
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
                                // Um selo de cada lado: à esquerda a cena
                                // (dia fechado, modo), à direita a trilha
                                // (papel no carrossel, cadeado do Plus).
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          _Chip(
                                            progress.mode.labelPt,
                                            dot: DifficultyVisuals.accentFor(
                                              progress.mode,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (widget.role != null || locked) ...[
                                      const SizedBox(width: 8),
                                      // Sem flex: o lado da trilha encosta na
                                      // borda direita, com a mesma margem do
                                      // modo à esquerda.
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        spacing: 8,
                                        children: [
                                          if (widget.role case final role?)
                                            _Chip(role),
                                          if (locked)
                                            _Chip(
                                              l10n.paywallTitle,
                                              glyph: CinematicGlyph.lock,
                                            ),
                                        ],
                                      ),
                                    ],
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
                        reference: ref,
                        minutes: l10n.homeHeroMinutes,
                        riskLine: riskLine,
                        // No papel claro o aviso desce até ter contraste.
                        riskColor: a.onDark ? style.label : a.ink(style.label),
                        plusLine: locked ? l10n.homeHeroPlusLine : null,
                        // A vitrine do Plus não promete passos.
                        stakes: locked
                            ? null
                            : _Stakes(done: progress.doneToday),
                        cta: cta,
                        steps: locked ? null : _StepsLine(progress.worth),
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
/// Os passos ficam no card, logo abaixo ([_StepsLine]).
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
  final String reference;
  final String minutes;
  final String? riskLine;
  final Color riskColor;
  final String? plusLine;
  final Widget? stakes;
  final Widget cta;
  final Widget? steps;
  final Widget mascot;

  const _InfoPanel({
    required this.compact,
    required this.eyebrow,
    required this.title,
    required this.reference,
    required this.minutes,
    required this.riskLine,
    required this.riskColor,
    required this.plusLine,
    required this.stakes,
    required this.cta,
    required this.steps,
    required this.mascot,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    // Dois espaços só: [AppSpace.xs] dentro de um grupo (ato, título,
    // referência; aviso e linha do dia) e [AppSpace.sm] entre grupos e em
    // volta do botão.
    const inGroup = SizedBox(height: AppSpace.xs);
    const between = SizedBox(height: AppSpace.sm);
    final metaStyle = AppTypography.body(
      size: 13,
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
              inGroup,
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
              inGroup,
              // Livro e versículos, e o tempo. O modo vai num selo sobre a
              // pintura. Com letra grande quebra em duas linhas em vez de
              // cortar o tempo.
              Text(
                [
                  if (reference.isNotEmpty) reference,
                  // "~3 min" não se separa na quebra.
                  minutes.replaceAll(' ', '\u00A0'),
                ].join(' · '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: metaStyle,
              ),
              between,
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
                if (status != null) inGroup,
                stakes,
              ],
              between,
              cta,
              if (steps case final steps?) ...[between, steps],
            ],
          ),
        ),
        Positioned(top: -30, right: 14, child: mascot),
      ],
    );
  }
}

/// A linha do dia, acima do botão: "Falta a cena de hoje" ou quantas já
/// foram.
class _Stakes extends StatelessWidget {
  final int done;

  const _Stakes({required this.done});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    // Sem meta a escolher: antes da 1ª cena, "falta a cena de hoje";
    // depois, quantas já foram (o dia está garantido).
    return Text(
      done <= 0 ? l10n.homeHeroSceneLeft : l10n.homeHeroScenesToday(done),
      style: AppTypography.body(
        size: 13,
        weight: FontWeight.w700,
        color: a.text,
      ),
    );
  }
}

/// O que a cena paga, logo abaixo do botão: o prêmio de quem aperta.
class _StepsLine extends StatelessWidget {
  final int steps;

  const _StepsLine(this.steps);

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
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
          context.l10n.homeHeroSteps(steps),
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
    );
  }
}

/// Etiqueta sobre a pintura: véu escuro para ler, borda neutra do chrome.
class _Chip extends StatelessWidget {
  final String label;
  final CinematicGlyph? glyph;

  /// Losango na cor do modo (Observação, Compreensão, Interpretação).
  final Color? dot;

  const _Chip(this.label, {this.glyph, this.dot});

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
              accent: AppRoles.chrome,
              glowing: false,
              framed: false,
            ),
            const SizedBox(width: 6),
          ],
          if (dot case final dot?) ...[
            Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dot,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
            ),
            const SizedBox(width: 7),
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
