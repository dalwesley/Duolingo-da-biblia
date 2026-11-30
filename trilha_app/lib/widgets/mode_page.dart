import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../models/difficulty.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/difficulty_visuals.dart';
import '../utils/layout_utils.dart';
import 'act_feel.dart';
import 'anan_speech.dart';
import 'cinematic_icon.dart';
import 'cloud_mascot.dart';
import 'immersive_background.dart';
import 'mode_selector.dart';
import 'ui_primitives.dart';

/// Página "Modo de estudo" — a mesma na primeira entrada da trilha, no
/// mapa e em Ajustes. Tela inteira com X para fechar.
///
/// [placement]: oferta de Compreensão para quem domina Observação — o Anan
/// explica e Compreensão abre selecionada, com selo de recomendado.
Future<void> showModePage(
  BuildContext context, {
  required String trailSlug,
  required String trailTitle,
  List<String> missionSlugs = const [],
  bool placement = false,
}) {
  ActHaptics.tap();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (pageContext) => _ModePage(
        trailSlug: trailSlug,
        trailTitle: trailTitle,
        missionSlugs: missionSlugs,
        placement: placement,
        onCommitted: () => Navigator.of(pageContext).maybePop(),
      ),
    ),
  );
}

class _ModePage extends StatelessWidget {
  final String trailSlug;
  final String trailTitle;
  final List<String> missionSlugs;
  final bool placement;
  final VoidCallback onCommitted;

  const _ModePage({
    required this.trailSlug,
    required this.trailTitle,
    required this.missionSlugs,
    required this.placement,
    required this.onCommitted,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progress = context.watch<ProgressService>();
    final mode = progress.settings.appearanceMode;
    final a = AppearanceStyle.resolve(mode);
    final top = MediaQuery.viewPaddingOf(context).top;
    final answers = progress.observationAnswers;
    final pct = answers.total <= 0
        ? 0
        : (answers.correct * 100 / answers.total).floor();

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (placement) ...[
          AnanSideSpeech(
            face: CloudFace.feliz,
            child: Text(
              l10n.modePlacementLine(pct),
              style: AppTypography.body(
                size: 15,
                height: 1.4,
                color: AnanSpeechBubble.ink,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.xl),
        ],
        Text(
          l10n.modeSheetTitle,
          style: AppTypography.display(size: 24, height: 1.1, color: a.text),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.modeRuleFootnote,
          style: AppTypography.body(
            size: 13,
            height: 1.4,
            color: a.textSecondary,
          ),
        ),
      ],
    );

    return ImmersiveScaffold(
      mode: mode,
      style: a,
      frameBody: false,
      background: AmbientAtmosphere(phase: a.phase),
      body: ContentFrame(
        child: Padding(
          padding: EdgeInsets.only(top: top + AppSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Título à esquerda, X à direita.
              Padding(
                padding: const EdgeInsets.only(
                  left: AppSpace.screen,
                  right: AppSpace.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.modeSheetEyebrow,
                            style: AppTypography.title(size: 22, color: a.text),
                          ),
                          if (trailTitle.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              trailTitle,
                              style: AppTypography.body(
                                size: 14,
                                color: a.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.commonClose,
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: CinematicIcon(
                        glyph: CinematicGlyph.close,
                        size: AppMetrics.iconLg,
                        accent: a.textSecondary,
                        framed: false,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ModeDescent(
                  trailSlug: trailSlug,
                  missionSlugs: missionSlugs,
                  recommended: placement ? TrailDifficulty.caminhada : null,
                  header: header,
                  onCommitted: (_) => onCommitted(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// A descida
// ─────────────────────────────────────────────────────────────────────────

/// Os três modos como camadas de uma descida no mesmo texto: Observação
/// em cima, Interpretação no fundo, ligados por um caminho que acende até
/// onde a pessoa chegou. Todos à vista; o escolhido se abre com a cena
/// viva, o que treina e um exemplo de pergunta sobre o mesmo versículo —
/// a diferença entre as leituras fica concreta.
///
/// O botão fica preso embaixo; [header] rola junto com as camadas.
class ModeDescent extends StatefulWidget {
  final String trailSlug;
  final List<String> missionSlugs;
  final TrailDifficulty? recommended;
  final Widget? header;
  final ValueChanged<TrailDifficulty>? onCommitted;

  const ModeDescent({
    super.key,
    required this.trailSlug,
    this.missionSlugs = const [],
    this.recommended,
    this.header,
    this.onCommitted,
  });

  @override
  State<ModeDescent> createState() => _ModeDescentState();
}

class _ModeDescentState extends State<ModeDescent>
    with TickerProviderStateMixin {
  late TrailDifficulty _selected;
  late final AnimationController _life;
  late final AnimationController _enter;
  late final AnimationController _nudge;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final progress = context.read<ProgressService>();
    final statuses = ModeStatus.forTrail(progress, widget.trailSlug);
    _selected =
        widget.recommended ??
        statuses
            .firstWhere((s) => s.current, orElse: () => statuses.first)
            .difficulty;
    _life = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
    _enter = AnimationController(vsync: this, duration: AppMotion.scene)
      ..forward();
    _nudge = AnimationController(vsync: this, duration: AppMotion.slow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Movimento reduzido: a cena fica parada.
    final still = MediaQuery.of(context).disableAnimations;
    if (still) {
      _life.stop();
    } else if (!_life.isAnimating) {
      _life.repeat();
    }
  }

  @override
  void dispose() {
    _life.dispose();
    _enter.dispose();
    _nudge.dispose();
    super.dispose();
  }

  void _select(TrailDifficulty d) {
    if (d == _selected) return;
    ActHaptics.tap();
    setState(() => _selected = d);
  }

  Future<void> _confirm(ModeStatus s) async {
    if (_busy) return;
    if (s.locked) {
      ActHaptics.tap();
      _nudge.forward(from: 0);
      return;
    }
    setState(() => _busy = true);
    final ok = await ModeSwitch.select(
      context,
      trailSlug: widget.trailSlug,
      d: s.difficulty,
      missionSlugs: widget.missionSlugs,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    ActHaptics.confirm();
    widget.onCommitted?.call(s.difficulty);
  }

  String _ctaLabel(ModeStatus s, bool firstPick) {
    final name = s.difficulty.labelPt;
    if (s.locked) return s.lockHint;
    final l10n = context.l10n;
    if (firstPick) return l10n.modeCtaStart(name);
    if (s.current) return l10n.modeCtaContinue(name);
    if (s.cleared) return l10n.modeCtaReview(name);
    return l10n.modeCtaStudy(name);
  }

  /// Até onde o caminho acende: o modo mais fundo já concluído ou em curso.
  int _reach(List<ModeStatus> statuses) {
    var reach = 0;
    for (final s in statuses) {
      if (s.cleared || s.current) reach = s.difficulty.index;
    }
    return reach;
  }

  Widget _staggered(int i, Widget child) {
    final start = (0.12 * i).clamp(0.0, 0.6);
    final anim = CurvedAnimation(
      parent: _enter,
      curve: Interval(start, start + 0.4, curve: AppMotion.enter),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final progress = context.watch<ProgressService>();
    final statuses = ModeStatus.forTrail(
      progress,
      widget.trailSlug,
      missionSlugs: widget.missionSlugs,
    );
    final firstPick = !progress.hasDifficultyForTrail(widget.trailSlug);
    final status = statuses[_selected.index];
    final accent = DifficultyVisuals.accentFor(_selected);
    final reach = _reach(statuses);
    final bottom = MediaQuery.viewPaddingOf(context).bottom;

    return Stack(
      children: [
        // Brilho do modo escolhido atrás das camadas: a página toma a cor.
        Positioned.fill(
          child: IgnorePointer(
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: accent),
              duration: AppMotion.slow,
              curve: AppMotion.enter,
              builder: (context, c, _) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, 0.2),
                    radius: 1.1,
                    colors: [
                      (c ?? accent).withValues(alpha: 0.16),
                      (c ?? accent).withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.screen,
                  AppSpace.md,
                  AppSpace.screen,
                  AppSpace.lg,
                ),
                children: [
                  if (widget.header != null) ...[
                    _staggered(0, widget.header!),
                    const SizedBox(height: AppSpace.lg),
                  ],
                  for (final s in statuses)
                    _staggered(
                      s.difficulty.index + 1,
                      _Stratum(
                        status: s,
                        selected: s.difficulty == _selected,
                        recommended: widget.recommended == s.difficulty,
                        quiet: widget.recommended != null && firstPick,
                        isFirst: s.difficulty.index == 0,
                        isLast:
                            s.difficulty.index ==
                            TrailDifficulty.values.length - 1,
                        railLitAbove: s.difficulty.index <= reach,
                        railLitBelow: s.difficulty.index < reach,
                        life: _life,
                        nudge: _nudge,
                        onTap: () => _select(s.difficulty),
                      ),
                    ),
                ],
              ),
            ),
            // Botão preso embaixo, sobre um véu da cor da página.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_veil(a).withValues(alpha: 0), _veil(a)],
                  stops: const [0, 0.35],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpace.screen,
                  AppSpace.md,
                  AppSpace.screen,
                  AppSpace.md + bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedSwitcher(
                      duration: AppMotion.quick,
                      child: status.locked
                          ? GhostCta(
                              key: ValueKey('lock-${_selected.id}'),
                              label: _ctaLabel(status, firstPick),
                              leading: CinematicGlyph.lock,
                              expanded: true,
                              matchCopper: true,
                              onTap: _busy ? null : () => _confirm(status),
                            )
                          : CopperCta(
                              key: ValueKey('go-${_selected.id}'),
                              label: _ctaLabel(status, firstPick),
                              busy: _busy,
                              expanded: true,
                              onTap: () => _confirm(status),
                            ),
                    ),
                    if (progress.hasSessionDifficulty(widget.trailSlug)) ...[
                      const SizedBox(height: AppSpace.sm),
                      Text(
                        ModeSwitch.footnote(progress, widget.trailSlug),
                        textAlign: TextAlign.center,
                        style: AppTypography.label(
                          size: 11,
                          color: a.textFaint,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Cor do véu sob o botão: o fundo da página no visual atual.
Color _veil(AppearanceStyle a) =>
    a.onDark ? AppColors.night.withValues(alpha: 0.92) : a.cardFill;

// ─────────────────────────────────────────────────────────────────────────
// Uma camada
// ─────────────────────────────────────────────────────────────────────────

class _Stratum extends StatelessWidget {
  final ModeStatus status;
  final bool selected;
  final bool recommended;
  final bool quiet;
  final bool isFirst;
  final bool isLast;
  final bool railLitAbove;
  final bool railLitBelow;
  final Animation<double> life;
  final Animation<double> nudge;
  final VoidCallback onTap;

  const _Stratum({
    required this.status,
    required this.selected,
    required this.recommended,
    required this.quiet,
    required this.isFirst,
    required this.isLast,
    required this.railLitAbove,
    required this.railLitBelow,
    required this.life,
    required this.nudge,
    required this.onTap,
  });

  static const _railWidth = 40.0;
  static const _nodeSize = 34.0;
  static const _nodeTop = 10.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = status.difficulty;
    final accent = DifficultyVisuals.accentFor(d);
    final badge = recommended
        ? l10n.modeBadgeRecommended
        : quiet
        ? null
        : status.badge;

    final rail = SizedBox(
      width: _railWidth,
      child: Column(
        children: [
          SizedBox(
            height: _nodeTop,
            child: isFirst ? null : _RailLine(lit: railLitAbove, color: accent),
          ),
          _Node(status: status, selected: selected, life: life),
          Expanded(
            child: isLast
                ? const SizedBox.shrink()
                : _RailLine(
                    lit: railLitBelow,
                    color: DifficultyVisuals.accentFor(d.next ?? d),
                  ),
          ),
        ],
      ),
    );

    final card = AnimatedBuilder(
      animation: nudge,
      builder: (context, child) {
        var shake = 0.0;
        if (selected && nudge.isAnimating) {
          final t = nudge.value;
          shake = math.sin(t * math.pi * 6) * 7 * (1 - t);
        }
        return Transform.translate(offset: Offset(shake, 0), child: child);
      },
      child: _StratumCard(
        status: status,
        selected: selected,
        badge: badge,
        badgeSolid: recommended || (status.current && !quiet),
        life: life,
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: l10n.modeDescentSemantics(
        d.labelPt,
        d.ordinalPt,
        d.taglinePt,
        badge ?? '',
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.zero,
          // O cartão dá a altura; o trilho acompanha (Positioned top/bottom).
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: _railWidth + AppSpace.sm,
                  bottom: isLast ? 0 : AppSpace.sm,
                ),
                child: card,
              ),
              Positioned(left: 0, top: 0, bottom: 0, child: rail),
            ],
          ),
        ),
      ),
    );
  }
}

/// Trecho do caminho entre dois modos: aceso até onde a pessoa chegou.
class _RailLine extends StatelessWidget {
  final bool lit;
  final Color color;

  const _RailLine({required this.lit, required this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedContainer(
        duration: AppMotion.slow,
        curve: AppMotion.enter,
        width: lit ? 3 : 2,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          color: lit
              ? color.withValues(alpha: 0.85)
              : AppRoles.chrome.withValues(alpha: 0.16),
          boxShadow: lit
              ? [BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 6)]
              : null,
        ),
      ),
    );
  }
}

/// Marco do modo no caminho: glifo do modo, cadeado ou check. O escolhido
/// cresce e respira.
class _Node extends StatelessWidget {
  final ModeStatus status;
  final bool selected;
  final Animation<double> life;

  const _Node({
    required this.status,
    required this.selected,
    required this.life,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final d = status.difficulty;
    final accent = DifficultyVisuals.accentFor(d);
    final locked = status.locked;
    final glyph = locked
        ? CinematicGlyph.lock
        : status.cleared
        ? CinematicGlyph.check
        : DifficultyVisuals.glyphFor(d);
    final size = _Stratum._nodeSize;

    Widget node(double breathe) => AnimatedScale(
      scale: selected ? 1.12 : 1,
      duration: AppMotion.standard,
      curve: AppMotion.enter,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: status.cleared
              ? accent
              : Color.lerp(AppColors.night, accent, selected ? 0.28 : 0.12),
          border: Border.all(
            color: locked
                ? AppRoles.chrome.withValues(alpha: 0.3)
                : accent.withValues(alpha: selected ? 1 : 0.7),
            width: selected ? 2 : 1.4,
          ),
          boxShadow: selected && !locked
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.35 + 0.25 * breathe),
                    blurRadius: 10 + 8 * breathe,
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: CinematicIcon(
          glyph: glyph,
          size: size * 0.5,
          accent: status.cleared
              ? DifficultyVisuals.inkOn(d)
              : locked
              ? a.textFaint
              : DifficultyVisuals.onSky(accent),
          framed: false,
        ),
      ),
    );

    if (!selected || locked) return node(0);
    return AnimatedBuilder(
      animation: life,
      builder: (context, _) =>
          node(0.5 + 0.5 * math.sin(life.value * math.pi * 2 * 2)),
    );
  }
}

/// O cartão da camada: fechado mostra nome, pergunta-guia e estado; aberto
/// ganha a cena viva, o que treina, o exemplo e o progresso.
class _StratumCard extends StatelessWidget {
  final ModeStatus status;
  final bool selected;
  final String? badge;
  final bool badgeSolid;
  final Animation<double> life;

  const _StratumCard({
    required this.status,
    required this.selected,
    required this.badge,
    required this.badgeSolid,
    required this.life,
  });

  @override
  Widget build(BuildContext context) {
    // Camada = noite fixa: tinta clara em todos os visuais, cena legível.
    final a = AppearanceStyle.resolve(AppearanceMode.night);
    final l10n = context.l10n;
    final d = status.difficulty;
    final accent = DifficultyVisuals.accentFor(d);
    final onSky = DifficultyVisuals.onSky(accent);
    final locked = status.locked;
    // Quanto mais fundo o modo, mais escura a camada.
    final depth = 0.10 - 0.025 * d.index;

    final head = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (selected) ...[
                Text(
                  l10n.modeOrdinal(d.ordinalPt).toUpperCase(),
                  style: AppTypography.label(
                    size: 10,
                    letterSpacing: 2,
                    color: onSky.withValues(alpha: locked ? 0.45 : 0.85),
                  ),
                ),
                const SizedBox(height: 4),
              ],
              AnimatedDefaultTextStyle(
                duration: AppMotion.standard,
                curve: AppMotion.enter,
                style: AppTypography.display(
                  size: selected ? 26 : 19,
                  height: 1.05,
                  color: locked && !selected ? a.textSecondary : a.text,
                ),
                child: Text(d.labelPt),
              ),
              const SizedBox(height: 2),
              Text(
                d.taglinePt,
                style: AppTypography.body(
                  size: 13,
                  weight: FontWeight.w800,
                  color: locked
                      ? a.textFaint
                      : onSky.withValues(alpha: selected ? 1 : 0.8),
                ),
              ),
            ],
          ),
        ),
        if (badge != null) ...[
          const SizedBox(width: AppSpace.sm),
          _Badge(
            text: badge!,
            accent: accent,
            solid: badgeSolid,
            glyph: locked
                ? CinematicGlyph.lock
                : status.cleared
                ? CinematicGlyph.check
                : null,
          ),
        ],
      ],
    );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.sm),
        Text(
          d.blurbPt,
          style: AppTypography.body(
            size: 13.5,
            height: 1.4,
            color: locked ? a.textSecondary : a.text,
          ),
        ),
        const SizedBox(height: AppSpace.md),
        _Example(difficulty: d, accent: accent),
        if (status.progressLine != null) ...[
          const SizedBox(height: AppSpace.md),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: status.fraction),
            duration: AppMotion.scene,
            curve: AppMotion.enter,
            builder: (context, v, _) => AppProgressBar(
              value: v,
              color: locked && d.previous != null
                  ? DifficultyVisuals.accentFor(d.previous!)
                  : accent,
              height: 5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            status.progressLine!,
            style: AppTypography.label(
              size: 11,
              letterSpacing: 0.2,
              color: a.textSecondary,
            ),
          ),
        ],
      ],
    );

    Widget scene(double t) => CustomPaint(
      painter: ModeScenePainter(
        difficulty: d,
        color: accent,
        t: t,
        intensity: selected ? 0.9 : 0.35,
        parallax: 0,
        locked: locked,
      ),
    );

    return Appearance(
      style: a,
      mode: AppearanceMode.night,
      child: AnimatedContainer(
        duration: AppMotion.standard,
        curve: AppMotion.enter,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppMetrics.heroRadius),
          color: Color.lerp(AppColors.night, accent, depth),
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: locked ? 0.5 : 0.9)
                : onSky.withValues(alpha: 0.16),
            width: selected ? 1.6 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: locked ? 0.08 : 0.28),
                    blurRadius: 30,
                    spreadRadius: -8,
                    offset: const Offset(0, 12),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppMetrics.heroRadius - 1),
          child: Stack(
            children: [
              // A cena viva só no escolhido; os outros ficam num sopro dela.
              Positioned.fill(
                child: RepaintBoundary(
                  child: selected && !locked
                      ? AnimatedBuilder(
                          animation: life,
                          builder: (context, _) => scene(life.value),
                        )
                      : scene(0),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0, 0.55, 1],
                      colors: [
                        AppColors.night.withValues(alpha: 0.25),
                        AppColors.night.withValues(alpha: 0.7),
                        AppColors.night.withValues(alpha: 0.9),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  selected ? 14 : 12,
                  14,
                  selected ? 16 : 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    head,
                    AnimatedSize(
                      duration: AppMotion.gentle,
                      curve: AppMotion.enter,
                      alignment: Alignment.topCenter,
                      child: AnimatedSwitcher(
                        duration: AppMotion.standard,
                        child: selected
                            ? KeyedSubtree(
                                key: const ValueKey('open'),
                                child: body,
                              )
                            : const SizedBox(
                                key: ValueKey('closed'),
                                width: double.infinity,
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
    );
  }
}

/// Exemplo de pergunta deste modo sobre Gn 1:3 — o mesmo versículo nas
/// três camadas, para a diferença de leitura saltar aos olhos.
class _Example extends StatelessWidget {
  final TrailDifficulty difficulty;
  final Color accent;

  const _Example({required this.difficulty, required this.accent});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: AppRoles.chrome.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.modeExampleLabel.toUpperCase(),
            style: AppTypography.label(
              size: 10,
              letterSpacing: 1.6,
              color: DifficultyVisuals.onSky(accent),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            difficulty.examplePt,
            style: AppTypography.display(size: 17, height: 1.3, color: a.text),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color accent;
  final bool solid;
  final CinematicGlyph? glyph;

  const _Badge({
    required this.text,
    required this.accent,
    required this.solid,
    this.glyph,
  });

  @override
  Widget build(BuildContext context) {
    final ink = solid ? AppColors.night : Appearance.of(context).text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: solid ? accent : AppRoles.chrome.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: solid
            ? null
            : Border.all(color: AppRoles.chrome.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph != null) ...[
            CinematicIcon(
              glyph: glyph!,
              size: AppMetrics.chipIcon,
              accent: ink,
              framed: false,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: AppTypography.label(
              size: 10,
              letterSpacing: 0.4,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}
