import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Brasas subindo do fundo de um card — o calor da Fornalha.
///
/// Fica atrás do conteúdo (ver `GlassCard.backdrop`). Um calor vermelho
/// pulsa no rodapé e faíscas sobem, oscilam e se apagam. Com movimento
/// reduzido fica um quadro parado (as brasas no ar, sem loop).
class EmberField extends StatefulWidget {
  final Color color;

  /// Quantas faíscas no ar ao mesmo tempo.
  final int count;

  const EmberField({
    super.key,
    this.color = const Color(0xFFFF5A1F),
    this.count = 28,
  });

  @override
  State<EmberField> createState() => _EmberFieldState();
}

class _EmberFieldState extends State<EmberField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t;
  late final List<_Spark> _sparks;

  @override
  void initState() {
    super.initState();
    _t = AnimationController(vsync: this, duration: const Duration(seconds: 7));
    final rnd = math.Random(7);
    _sparks = [
      for (var i = 0; i < widget.count; i++)
        _Spark(
          x: rnd.nextDouble(),
          phase: rnd.nextDouble(),
          // Inteiro: cada faísca fecha o laço sem salto.
          speed: 1 + rnd.nextInt(2),
          size: 0.9 + rnd.nextDouble() * 2.1,
          sway: 6 + rnd.nextDouble() * 14,
          swayFreq: 1 + rnd.nextInt(3),
          heat: rnd.nextDouble(),
        ),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _t
        ..stop()
        ..value = 0.37;
    } else if (!_t.isAnimating) {
      _t.repeat();
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _EmberPainter(t: _t, sparks: _sparks, color: widget.color),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _Spark {
  final double x;
  final double phase;
  final int speed;
  final double size;
  final double sway;
  final int swayFreq;
  final double heat;

  const _Spark({
    required this.x,
    required this.phase,
    required this.speed,
    required this.size,
    required this.sway,
    required this.swayFreq,
    required this.heat,
  });
}

class _EmberPainter extends CustomPainter {
  final Animation<double> t;
  final List<_Spark> sparks;
  final Color color;

  _EmberPainter({required this.t, required this.sparks, required this.color})
    : super(repaint: t);

  static const _core = Color(0xFFFFD27A);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final time = t.value;

    // Calor no rodapé: respira devagar.
    final breath = 0.5 + 0.5 * math.sin(time * 2 * math.pi * 2);
    final heat = Rect.fromLTWH(0, h * 0.35, w, h * 0.65);
    canvas.drawRect(
      heat,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 1.15),
          radius: 0.95,
          colors: [
            color.withValues(alpha: 0.26 + 0.12 * breath),
            color.withValues(alpha: 0.08),
            Colors.transparent,
          ],
          stops: const [0, 0.5, 1],
        ).createShader(heat),
    );

    final glow = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final dot = Paint();
    for (final s in sparks) {
      // 0 = nasce no rodapé, 1 = some lá em cima.
      final life = (time * s.speed + s.phase) % 1.0;
      final y = h * (1.05 - life * 1.1);
      final x =
          w * s.x +
          math.sin((life * s.swayFreq + s.phase) * 2 * math.pi) * s.sway;
      // Acende rápido, apaga devagar subindo.
      final fade = life < 0.12
          ? life / 0.12
          : math.pow(1 - life, 1.4).toDouble();
      if (fade <= 0.01) continue;
      final tone = Color.lerp(color, _core, s.heat * (1 - life))!;
      final r = s.size * (1 - 0.45 * life);
      glow.color = tone.withValues(alpha: 0.55 * fade);
      canvas.drawCircle(Offset(x, y), r * 2.6, glow);
      dot.color = tone.withValues(alpha: 0.95 * fade);
      canvas.drawCircle(Offset(x, y), r, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _EmberPainter old) =>
      old.color != color || old.sparks != sparks;
}
