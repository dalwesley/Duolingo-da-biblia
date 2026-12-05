import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_language.dart';
import '../screens/fornalha_screen.dart';
import '../services/fornalha_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'cinematic_icon.dart';
import 'crossing_burst.dart';
import 'esh_mascot.dart';
import 'fire_takeover.dart';
import 'furnace_painter.dart';
import 'ui_primitives.dart';

/// Ato 1 da Fornalha: a primeira vez que ela chega, em tela cheia. Conta o
/// que é, o que está em jogo e desafia ("Você aguenta o calor?"). Entrar é
/// segurar o botão (igual ao Desafio): o fogo cresce enquanto segura e, no
/// fim, toma a tela inteira e a Fornalha nasce do clarão.
///
/// Termina quando a pessoa sai dela ou, se entrou, da própria Fornalha.
Future<void> showFornalhaIntro(BuildContext context) async {
  final next = await Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<Route<void>>(
      opaque: true,
      transitionDuration: AppMotion.gentle,
      reverseTransitionDuration: AppMotion.standard,
      pageBuilder: (_, _, _) => const FornalhaIntroScreen(),
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.enter,
          reverseCurve: AppMotion.exit,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
  // Entrou: a Fornalha ocupou o lugar desta tela; espera ela fechar.
  if (next != null) await next.popped;
}

class FornalhaIntroScreen extends StatefulWidget {
  const FornalhaIntroScreen({super.key});

  @override
  State<FornalhaIntroScreen> createState() => _FornalhaIntroScreenState();
}

class _FornalhaIntroScreenState extends State<FornalhaIntroScreen>
    with TickerProviderStateMixin {
  static const _coal = Color(0xFF0B0605);
  static const _hotAccent = Color(0xFF9CC4FF);

  /// Brasas e chamas (laço contínuo).
  late final AnimationController _fire = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );

  /// Abertura: o fogo sobe do zero e o texto entra em cascata.
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  /// Entrada: o fogo toma a tela toda e clareia.
  late final AnimationController _takeover = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  /// Quanto o botão de segurar já encheu (0–1).
  final ValueNotifier<double> _hold = ValueNotifier(0);

  final String _day = FornalhaService.dayKey();
  FornalhaDay? _today;
  bool _entering = false;

  @override
  void initState() {
    super.initState();
    _takeover.addStatusListener((s) {
      if (s == AnimationStatus.completed) _handOff();
    });
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _fire.stop();
      _open.value = 1;
    } else {
      if (!_fire.isAnimating) _fire.repeat();
      if (_open.value == 0 && !_open.isAnimating) _open.forward();
    }
  }

  @override
  void dispose() {
    _fire.dispose();
    _open.dispose();
    _takeover.dispose();
    _hold.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final day = await FornalhaService.instance.loadDay(_day);
    if (!mounted) return;
    setState(() => _today = day);
  }

  bool get _hot =>
      _today?.hot ??
      (FornalhaWeek.weekdayOf(_day) == 6 || FornalhaService.debugForceHot);

  void _onHold(double p) {
    // Encheu: daqui só sai pela entrada (o botão zera antes de avisar).
    if (_entering || _hold.value >= 1) return;
    _hold.value = p;
  }

  void _enter() {
    if (_entering) return;
    setState(() => _entering = true);
    _hold.value = 1;
    if (MediaQuery.disableAnimationsOf(context)) {
      _takeover.duration = AppMotion.standard;
    }
    _takeover.forward(from: 0);
  }

  void _handOff() {
    if (!mounted) return;
    final route = fornalhaRouteFromFire();
    Navigator.of(context).pushReplacement(route, result: route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = AppearanceStyle.resolve(AppearanceMode.night);
    final hot = _hot;
    final accent = hot ? _hotAccent : AppRoles.lamp;
    final size = MediaQuery.sizeOf(context);

    return PopScope(
      canPop: !_entering,
      child: Scaffold(
        backgroundColor: _coal,
        body: Stack(
          children: [
            // Boca da fornalha: carvão, calor por baixo.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: hot
                        ? const [_coal, Color(0xFF0C1230)]
                        : const [_coal, Color(0xFF1C0A04)],
                  ),
                ),
              ),
            ),
            // O fogo: sobe na abertura, cresce ao segurar, toma tudo ao entrar.
            AnimatedBuilder(
              animation: Listenable.merge([_open, _hold, _takeover]),
              builder: (context, _) {
                final opened = Curves.easeOutCubic.transform(_open.value);
                final hold = _hold.value;
                final take = Curves.easeInCubic.transform(_takeover.value);
                final frac = 0.36 + 0.14 * hold + 1.5 * take;
                return Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: size.height * frac,
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: FurnacePainter(
                          _fire,
                          intensity: opened * (1 + 0.5 * hold) + 0.6 * take,
                          hot: hot,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            // Conteúdo: some no calor quando a pessoa entra.
            AnimatedBuilder(
              animation: _takeover,
              builder: (context, child) {
                final t = _takeover.value;
                return Opacity(
                  opacity: (1 - t * 2.2).clamp(0.0, 1.0),
                  child: Transform.scale(scale: 1 + 0.04 * t, child: child),
                );
              },
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 8, 12, 0),
                        child: _CloseButton(ink: ink),
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          // Telas baixas (iPhone SE e afins): Esh e título menores.
                          final compact = box.maxHeight < 600;
                          return SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpace.screen + 4,
                              AppSpace.sm,
                              AppSpace.screen + 4,
                              AppSpace.md,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight:
                                    (box.maxHeight - AppSpace.sm - AppSpace.md)
                                        .clamp(0.0, double.infinity),
                              ),
                              child: IntrinsicHeight(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _rise(
                                      0,
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: _LitKicker(
                                          fire: _fire,
                                          badge: l10n.fornalhaNewBadge,
                                          text: l10n.fornalhaNewKicker,
                                          accent: accent,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    // Esh, a coluna de fogo, faz a pergunta.
                                    _rise(
                                      1,
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          EshMascot(
                                            face: EshFace.sorriso,
                                            flame: hot
                                                ? EshFlame.azul
                                                : EshFlame.vermelho,
                                            size: compact ? 64 : 80,
                                            fire: _fire,
                                            semanticLabel: 'Esh',
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              hot
                                                  ? l10n.fornalhaIntroHeadlineHot
                                                  : l10n.fornalhaIntroHeadline,
                                              style: AppTypography.display(
                                                size: compact ? 31 : 36,
                                                color: ink.text,
                                                height: 1.02,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    _rise(
                                      2,
                                      _EshSays(
                                        text: l10n.fornalhaEshHello,
                                        accent: accent,
                                        ink: ink,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    _rise(
                                      2,
                                      Text(
                                        hot
                                            ? l10n.fornalhaIntroLeadHot
                                            : l10n.fornalhaIntroLead,
                                        style: AppTypography.body(
                                          size: 15,
                                          height: 1.35,
                                          color: ink.textSecondary,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: compact ? 12 : 16),
                                    // Sobra de altura dividida igual: acima dos cards e
                                    // abaixo da semana.
                                    const Spacer(),
                                    // Tela baixa: os cards falam por si.
                                    if (!compact) ...[
                                      _rise(
                                        3,
                                        SectionLabel(
                                          l10n.fornalhaStakesLabel,
                                          size: 10,
                                          color: ink.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                    ],
                                    _rise(
                                      4,
                                      _StakeRow(
                                        glyph: CinematicGlyph.spark,
                                        value: l10n.fornalhaStakeStepsValue,
                                        title: l10n.fornalhaStakeStepsCaption,
                                        detail: l10n.fornalhaStakeStepsDetail,
                                        accent: AppRoles.lamp,
                                        ink: ink,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _rise(
                                      5,
                                      _StakeRow(
                                        glyph: CinematicGlyph.flame,
                                        value: l10n.fornalhaStakeDayValue,
                                        title: l10n.fornalhaStakeDayCaption,
                                        detail: l10n.fornalhaStakeDayDetail,
                                        accent: const Color(0xFFFF7A2F),
                                        ink: ink,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _rise(
                                      6,
                                      _StakeRow(
                                        glyph: CinematicGlyph.star,
                                        value: l10n.fornalhaStakeSundayValue,
                                        title: l10n.fornalhaStakeSundayCaption,
                                        detail: l10n.fornalhaStakeSundayDetail,
                                        accent: _hotAccent,
                                        ink: ink,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    _rise(
                                      7,
                                      _WeekDemo(
                                        day: _day,
                                        accent: accent,
                                        ink: ink,
                                        label: l10n.fornalhaWeekDemoLabel,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Spacer(),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.screen,
                        AppSpace.sm,
                        AppSpace.screen,
                        AppSpace.lg,
                      ),
                      child: _rise(
                        8,
                        HoldToConfirmCta(
                          label: l10n.fornalhaHoldEnter,
                          leading: CinematicGlyph.flame,
                          onProgress: _onHold,
                          onConfirm: _entering ? null : _enter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Clarão final: a tela vira fogo e a Fornalha nasce dele.
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _takeover,
                  builder: (context, _) =>
                      FireFlash(t: _takeover.value, hot: hot),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Cascata da abertura: cada bloco sobe e aparece 60 ms depois do anterior.
  Widget _rise(int i, Widget child) {
    const total = 1200;
    final interval = Interval(
      (i * 60) / total,
      (((i * 60) + 480) / total).clamp(0.0, 1.0),
      curve: AppMotion.enter,
    );
    return AnimatedBuilder(
      animation: _open,
      builder: (context, child) {
        final v = interval.transform(_open.value);
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - v)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// O selo do topo, aceso: pílula "Novo" que respira com o fogo, uma chama
/// tremendo e o nome com um reflexo de calor passando uma vez a cada volta.
/// Movimento reduzido: o laço do fogo fica parado e o selo, estático.
class _LitKicker extends StatelessWidget {
  const _LitKicker({
    required this.fire,
    required this.badge,
    required this.text,
    required this.accent,
  });

  final Animation<double> fire;
  final String badge;
  final String text;
  final Color accent;

  static const _ink = Color(0xFF1A0C05);

  @override
  Widget build(BuildContext context) {
    final shine = Color.lerp(accent, Colors.white, 0.8)!;
    return MergeSemantics(
      child: AnimatedBuilder(
        animation: fire,
        builder: (context, _) {
          final t = fire.value;
          // Frequências inteiras: o laço fecha sem salto.
          final breath = 0.5 + 0.5 * math.sin(t * 2 * math.pi * 3);
          final flicker =
              math.sin(t * 2 * math.pi * 9) * 0.6 +
              math.sin(t * 2 * math.pi * 23) * 0.4;
          // Reflexo: atravessa nos primeiros 30% da volta, depois descansa.
          final p = t < 0.3 ? -0.25 + 1.5 * (t / 0.3) : -0.25;
          double s(double v) => v.clamp(0.0, 1.0);

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(9, 4, 9, 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color.lerp(accent, Colors.white, 0.35)!, accent],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.30 + 0.30 * breath),
                      blurRadius: 10 + 8 * breath,
                      spreadRadius: 0.5,
                    ),
                  ],
                ),
                child: Text(
                  badge.toUpperCase(),
                  style: AppTypography.label(
                    size: 10,
                    letterSpacing: 1.4,
                    color: _ink,
                  ).copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 10),
              Opacity(
                opacity: 0.85 + 0.15 * flicker.abs(),
                child: Transform.scale(
                  scale: 1 + 0.08 * flicker,
                  alignment: Alignment.bottomCenter,
                  child: CinematicIcon(
                    glyph: CinematicGlyph.flame,
                    size: 15,
                    accent: accent,
                    framed: false,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (rect) => LinearGradient(
                    colors: [accent, shine, accent],
                    stops: [s(p - 0.18), s(p), s(p + 0.18)],
                  ).createShader(rect),
                  child: Text(
                    text.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label(
                      size: 11,
                      letterSpacing: 1.6,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// O Esh se apresenta: balão com a ponta virada para ele, logo acima.
class _EshSays extends StatelessWidget {
  const _EshSays({required this.text, required this.accent, required this.ink});

  final String text;
  final Color accent;
  final AppearanceStyle ink;

  static const _fill = Color(0xFF1A0E08);

  @override
  Widget build(BuildContext context) {
    final border = accent.withValues(alpha: 0.38);
    // A ponta vem por cima do balão para cobrir a borda sob ela.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(13, 9, 13, 10),
            decoration: BoxDecoration(
              color: _fill,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Text(
              text,
              style: AppTypography.body(
                size: 14,
                height: 1.35,
                color: ink.text,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
          ),
        ),
        // Ponta centrada sob o Esh (96 de largura).
        Positioned(
          left: 32,
          top: 0,
          child: CustomPaint(
            size: const Size(16, 9),
            painter: _BubbleTail(fill: _fill, border: border),
          ),
        ),
      ],
    );
  }
}

class _BubbleTail extends CustomPainter {
  const _BubbleTail({required this.fill, required this.border});

  final Color fill;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    // Desce 1 px para cobrir a borda do balão sob a ponta.
    final path = Path()
      ..moveTo(0, size.height + 1)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height + 1)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height)
        ..lineTo(size.width / 2, 0)
        ..lineTo(size.width, size.height),
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_BubbleTail old) =>
      old.fill != fill || old.border != border;
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.ink});

  final AppearanceStyle ink;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).closeButtonTooltip,
      excludeSemantics: true,
      child: Material(
        color: ink.text.withValues(alpha: 0.06),
        shape: CircleBorder(
          side: BorderSide(color: ink.text.withValues(alpha: 0.12)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).maybePop(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: CinematicIcon(
                glyph: CinematicGlyph.close,
                size: 16,
                accent: ink.textSecondary,
                framed: false,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Uma linha do "o que está em jogo": o número grande à esquerda, o que ele
/// vale à direita. Fundo escuro por baixo para ler bem sobre o fogo.
class _StakeRow extends StatelessWidget {
  const _StakeRow({
    required this.glyph,
    required this.value,
    required this.title,
    required this.detail,
    required this.accent,
    required this.ink,
  });

  final CinematicGlyph glyph;
  final String value;
  final String title;
  final String detail;
  final Color accent;
  final AppearanceStyle ink;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 9, 12, 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color.alphaBlend(
                accent.withValues(alpha: 0.18),
                const Color(0xE60B0605),
              ),
              const Color(0xD90B0605),
            ],
          ),
          border: Border.all(color: accent.withValues(alpha: 0.32)),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.10),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Número à esquerda, texto encostado na direita.
            Text(
              value,
              maxLines: 1,
              style:
                  AppTypography.display(
                    size: 34,
                    color: Color.lerp(accent, Colors.white, 0.18)!,
                    height: 1,
                  ).copyWith(
                    // Algarismos alinhados: "+10" não vira "+IO".
                    fontFeatures: const [FontFeature.liningFigures()],
                    shadows: [
                      Shadow(
                        color: accent.withValues(alpha: 0.55),
                        blurRadius: 14,
                      ),
                    ],
                  ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      CinematicIcon(
                        glyph: glyph,
                        size: 14,
                        accent: accent,
                        framed: false,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          textAlign: TextAlign.end,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body(
                            size: 15,
                            height: 1.2,
                            color: ink.text,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    maxLines: 2,
                    textAlign: TextAlign.end,
                    style: AppTypography.body(
                      size: 12.5,
                      height: 1.3,
                      color: ink.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A semana ensinada por animação: segunda a sábado acendem um a um, o
/// domingo vira fogo azul e o número sobe até 7×; pausa e recomeça.
/// Movimento reduzido: a semana já aparece acesa.
class _WeekDemo extends StatefulWidget {
  const _WeekDemo({
    required this.day,
    required this.accent,
    required this.ink,
    required this.label,
  });

  final String day;
  final Color accent;
  final AppearanceStyle ink;
  final String label;

  @override
  State<_WeekDemo> createState() => _WeekDemoState();
}

class _WeekDemoState extends State<_WeekDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _loop.stop();
      _loop.value = 0.8;
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  /// Quantas casas estão acesas neste ponto do laço.
  static int _litAt(double t) {
    if (t >= 0.92) return 0;
    var n = 0;
    for (var i = 0; i < FornalhaWeek.maxHeat; i++) {
      final at = 0.1 + i * 0.075 + (i == 6 ? 0.06 : 0);
      if (t >= at) n++;
    }
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final ink = widget.ink;
    final letter = DateFormat.EEEEE(context.l10n.localeName);
    final monday = FornalhaWeek.mondayOf(widget.day);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _loop,
        builder: (context, _) {
          final lit = _litAt(_loop.value);
          final heatColor = lit == FornalhaWeek.maxHeat
              ? const Color(0xFF9CC4FF)
              : widget.accent;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      widget.label,
                      style: AppTypography.body(
                        size: 12,
                        weight: FontWeight.w700,
                        color: ink.textSecondary,
                      ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: AppMotion.quick,
                    transitionBuilder: (child, a) => ScaleTransition(
                      scale: Tween(begin: 0.7, end: 1.0).animate(
                        CurvedAnimation(parent: a, curve: AppMotion.pop),
                      ),
                      child: FadeTransition(opacity: a, child: child),
                    ),
                    child: Text(
                      '$lit×',
                      key: ValueKey(lit),
                      style: AppTypography.display(
                        size: 24,
                        color: heatColor,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = 0; i < FornalhaWeek.maxHeat; i++) ...[
                    if (i > 0) const SizedBox(width: 5),
                    Expanded(
                      child: _cell(
                        letter
                            .format(
                              DateTime.parse(
                                '${FornalhaWeek.addDays(monday, i)}T12:00:00Z',
                              ),
                            )
                            .toUpperCase(),
                        on: i < lit,
                        sunday: i == 6,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _cell(String name, {required bool on, required bool sunday}) {
    final ink = widget.ink;
    final glow = sunday ? const Color(0xFF9CC4FF) : const Color(0xFFFF7A2F);
    return AnimatedScale(
      scale: on ? 1 : 0.94,
      duration: AppMotion.standard,
      curve: AppMotion.pop,
      child: AnimatedContainer(
        duration: AppMotion.standard,
        curve: AppMotion.enter,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: on
              ? LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: sunday
                      ? const [Color(0xFF5B8CFF), Color(0xFFF2F8FF)]
                      : const [Color(0xFFFF5A1F), AppRoles.lamp],
                )
              : null,
          color: on ? null : ink.text.withValues(alpha: 0.12),
          border: Border.all(
            color: on
                ? Colors.transparent
                : sunday
                ? const Color(0xFF5B8CFF).withValues(alpha: 0.7)
                : ink.text.withValues(alpha: 0.24),
          ),
          boxShadow: on
              ? [BoxShadow(color: glow.withValues(alpha: 0.6), blurRadius: 12)]
              : null,
        ),
        child: Text(
          name,
          style: AppTypography.body(
            size: 12,
            weight: FontWeight.w800,
            color: on
                ? const Color(0xFF2A1105)
                : ink.text.withValues(alpha: 0.75),
          ),
        ),
      ),
    );
  }
}
