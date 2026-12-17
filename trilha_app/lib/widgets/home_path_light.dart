import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/appearance.dart';

/// A luz de "Ainda pelo caminho" (ver `home_path_list.dart`): lanternas do
/// dia, clarão de "feito", partículas e paralaxe. Só pintura.

/// O que flutua na pintura do próximo item.
enum PathGlow {
  /// Poeira de luz, lenta.
  motes,

  /// Estrelas que piscam no alto (Advento).
  stars,

  /// Brasas que sobem (Fornalha).
  embers,
}

/// Uma lanterna por meta do dia: acende na cor dela quando é feita.
class PathLanterns extends StatelessWidget {
  final List<({String id, bool done, Color color})> lanterns;

  const PathLanterns({super.key, required this.lanterns});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        for (final l in lanterns)
          _Lantern(key: ValueKey(l.id), lit: l.done, color: l.color),
      ],
    );
  }
}

class _Lantern extends StatefulWidget {
  final bool lit;
  final Color color;

  const _Lantern({super.key, required this.lit, required this.color});

  @override
  State<_Lantern> createState() => _LanternState();
}

class _LanternState extends State<_Lantern>
    with SingleTickerProviderStateMixin {
  /// Acender: um anel abre da lanterna. O item feito desce na lista e pode
  /// ficar em "Ver mais"; aqui o momento sempre aparece.
  late final AnimationController _flare = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didUpdateWidget(covariant _Lantern oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.lit && widget.lit && !AppMotion.reduced(context)) {
      _flare.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _flare.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ink = Appearance.of(context).ink(widget.color);
    final lit = widget.lit;
    return CustomPaint(
      foregroundPainter: _FlarePainter(_flare, ink),
      child: AnimatedContainer(
        duration: AppMotion.of(context, AppMotion.slow),
        curve: AppMotion.enter,
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ink.withValues(alpha: lit ? 1 : 0),
          border: Border.all(
            color: ink.withValues(alpha: lit ? 1 : 0.5),
            width: 1.5,
          ),
          boxShadow: [
            if (lit)
              BoxShadow(
                color: widget.color.withValues(alpha: 0.7),
                blurRadius: 8,
              ),
          ],
        ),
      ),
    );
  }
}

class _FlarePainter extends CustomPainter {
  final Animation<double> flare;
  final Color color;

  _FlarePainter(this.flare, this.color) : super(repaint: flare);

  @override
  void paint(Canvas canvas, Size size) {
    final t = flare.value;
    if (t <= 0 || t >= 1) return;
    canvas.drawCircle(
      size.center(Offset.zero),
      size.width / 2 + AppMotion.enter.transform(t) * 16,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * (1 - t)
        ..color = color.withValues(alpha: 1 - t),
    );
  }

  @override
  bool shouldRepaint(covariant _FlarePainter old) => old.color != color;
}

/// Feito: o clarão de ouro que abre do selo da parada. Só pintura, por cima
/// do card.
class PathBurstPainter extends CustomPainter {
  final Animation<double> burst;
  final double x;
  final double ringRadius;

  /// Topo do selo; nulo = selo no meio do cartão.
  final double? ringTop;

  /// Vão até a próxima parada, embaixo do cartão (0 na última).
  final double gap;
  final Color reward;

  PathBurstPainter({
    required this.burst,
    required this.x,
    required this.ringRadius,
    required this.ringTop,
    required this.gap,
    required this.reward,
  }) : super(repaint: burst);

  @override
  void paint(Canvas canvas, Size size) {
    final cardHeight = size.height - gap;
    final cy = ringTop == null ? cardHeight / 2 : ringTop! + ringRadius;
    _burst(canvas, Offset(x, cy));
  }

  /// Feito: um anel de ouro abre do selo e solta faíscas.
  void _burst(Canvas canvas, Offset c) {
    final t = burst.value;
    if (t <= 0 || t >= 1) return;
    final out = AppMotion.enter.transform(t);
    final fade = 1 - t;
    canvas.drawCircle(
      c,
      ringRadius + out * 26,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * fade
        ..color = reward.withValues(alpha: 0.9 * fade),
    );
    canvas.drawCircle(
      c,
      ringRadius * 2.4,
      Paint()
        ..shader = RadialGradient(
          colors: [
            reward.withValues(alpha: 0.55 * fade),
            reward.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: ringRadius * 2.4)),
    );
    const sparks = 12;
    for (var i = 0; i < sparks; i++) {
      final angle = i * 2 * math.pi / sparks + 0.2;
      final reach = ringRadius + out * (i.isEven ? 40 : 28);
      canvas.drawCircle(
        c + Offset(math.cos(angle), math.sin(angle)) * reach,
        (i.isEven ? 2.4 : 1.6) * fade,
        Paint()..color = reward.withValues(alpha: fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant PathBurstPainter old) =>
      old.x != x ||
      old.ringRadius != ringRadius ||
      old.ringTop != ringTop ||
      old.gap != gap ||
      old.reward != reward;
}

/// Partículas da pintura. Cada uma dá um número inteiro de voltas por ciclo
/// de [life], então o laço não tem emenda.
class PathGlowPainter extends CustomPainter {
  final Animation<double> life;
  final PathGlow glow;
  final Color tone;
  final bool onDark;

  PathGlowPainter({
    required this.life,
    required this.glow,
    required this.tone,
    required this.onDark,
  }) : super(repaint: life);

  static double _rand(int i, int salt) {
    final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
    return v - v.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = life.value;
    final count = switch (glow) {
      PathGlow.embers => 26,
      PathGlow.stars => 22,
      PathGlow.motes => 14,
    };
    final base = Color.lerp(tone, Colors.white, onDark ? 0.35 : 0)!;
    for (var i = 0; i < count; i++) {
      final rx = _rand(i, 1);
      final ry = _rand(i, 2);
      final phase = _rand(i, 3);
      final turns = 1 + (_rand(i, 4) * 3).floor();
      // À direita, onde a pintura está aberta: o texto fica limpo.
      final x0 = size.width * (0.42 + 0.58 * rx);
      final Offset at;
      final double alpha;
      final double radius;
      switch (glow) {
        case PathGlow.embers:
          final p = (t * turns + phase) % 1;
          at = Offset(
            x0 + math.sin((p * 2 + phase) * 2 * math.pi) * 7,
            size.height * (1.05 - p * 1.1),
          );
          alpha = math.sin(p * math.pi);
          radius = 0.9 + ry * 1.5;
        case PathGlow.stars:
          at = Offset(x0, size.height * 0.62 * ry);
          final w = math.sin((t * (turns + 1) + phase) * 2 * math.pi);
          alpha = 0.15 + 0.85 * math.pow((w + 1) / 2, 2);
          radius = 0.8 + _rand(i, 5) * 1.2;
        case PathGlow.motes:
          final w = (t + phase) * 2 * math.pi;
          at = Offset(
            x0 + math.sin(w) * 12,
            size.height * (0.1 + 0.8 * ry) + math.cos(w) * 8,
          );
          alpha = 0.25 + 0.45 * ((math.sin(w * turns) + 1) / 2);
          radius = 0.9 + _rand(i, 5) * 1.3;
      }
      canvas.drawCircle(
        at,
        radius * 3.2,
        Paint()..color = base.withValues(alpha: 0.16 * alpha),
      );
      canvas.drawCircle(
        at,
        radius,
        Paint()..color = base.withValues(alpha: 0.95 * alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant PathGlowPainter old) =>
      old.glow != glow || old.tone != tone || old.onDark != onDark;
}

/// Pintura mais alta que o cartão, que desliza com a rolagem da tela.
class PathParallax extends StatelessWidget {
  final String art;

  const PathParallax({super.key, required this.art});

  static const _overscan = 1.7;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final image = Image.asset(
      art,
      fit: BoxFit.cover,
      cacheWidth: (180 * dpr).round(),
      excludeFromSemantics: true,
    );
    final scroll = Scrollable.maybeOf(context);
    return ClipRect(
      child: Flow(
        delegate: _ParallaxDelegate(
          scroll: AppMotion.reduced(context) ? null : scroll,
          context: context,
        ),
        children: [image],
      ),
    );
  }
}

class _ParallaxDelegate extends FlowDelegate {
  final ScrollableState? scroll;
  final BuildContext context;

  _ParallaxDelegate({required this.scroll, required this.context})
    : super(repaint: scroll?.position);

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tightFor(
        width: constraints.maxWidth,
        height: constraints.maxHeight * PathParallax._overscan,
      );

  @override
  void paintChildren(FlowPaintingContext flow) {
    final slack = flow.getChildSize(0)!.height - flow.size.height;
    var at = 0.5;
    final view = scroll;
    final box = context.findRenderObject();
    final frame = view?.context.findRenderObject();
    if (view != null && box is RenderBox && frame is RenderBox) {
      final y = box.localToGlobal(Offset.zero, ancestor: frame).dy;
      at = (y / view.position.viewportDimension).clamp(0.0, 1.0);
    }
    flow.paintChild(0, transform: Matrix4.translationValues(0, -slack * at, 0));
  }

  @override
  bool shouldRepaint(covariant _ParallaxDelegate old) =>
      old.scroll != scroll || old.context != context;
}
