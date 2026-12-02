import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Fornalha desenhada: calor que respira no fundo, três camadas de chama
/// (mais altas à direita), brasas que sobem acesas e cinza que flutua.
/// Todo ciclo fecha em um giro do controlador, sem salto no laço.
class FurnacePainter extends CustomPainter {
  FurnacePainter(this.t, {required this.intensity, this.hot = false})
    : super(repaint: t);

  /// Dia 7× mais quente: fogo azul-branco, mais alto.
  final bool hot;

  final Animation<double> t;

  /// 1 = fogo aceso (a entrar); menor = brasa baixa (já entrou hoje);
  /// acima de 1 = fogo crescendo (segurando para entrar).
  final double intensity;

  static const _tau = math.pi * 2;

  static const _layers = [
    (
      color: Color(0xFFB3260A),
      height: 0.95,
      blur: 9.0,
      phase: 0.0,
      alpha: 0.85,
    ),
    (color: Color(0xFFFF6A1A), height: 0.70, blur: 6.0, phase: 1.7, alpha: 0.9),
    (
      color: Color(0xFFFFC34D),
      height: 0.42,
      blur: 4.0,
      phase: 3.1,
      alpha: 0.95,
    ),
  ];

  static const _hotLayers = [
    (
      color: Color(0xFF2F55E8),
      height: 0.95,
      blur: 9.0,
      phase: 0.0,
      alpha: 0.85,
    ),
    (color: Color(0xFF7FA8FF), height: 0.70, blur: 6.0, phase: 1.7, alpha: 0.9),
    (
      color: Color(0xFFF4F9FF),
      height: 0.42,
      blur: 4.0,
      phase: 3.1,
      alpha: 0.95,
    ),
  ];

  static final _embers = List.generate(28, (i) {
    final r = math.Random(i * 7919 + 13);
    return (
      x: 0.35 + r.nextDouble() * 0.65,
      speed: 1 + r.nextInt(3),
      phase: r.nextDouble(),
      size: 0.9 + r.nextDouble() * 1.6,
      sway: 3 + r.nextDouble() * 9,
    );
  });

  static final _ash = List.generate(10, (i) {
    final r = math.Random(i * 104729 + 7);
    return (
      x: 0.45 + r.nextDouble() * 0.55,
      phase: r.nextDouble(),
      size: 1.4 + r.nextDouble() * 1.6,
      drift: 20 + r.nextDouble() * 40,
    );
  });

  static double _smooth(double a, double b, double x) {
    final u = ((x - a) / (b - a)).clamp(0.0, 1.0);
    return u * u * (3 - 2 * u);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final v = t.value;
    final breath = (math.sin(v * _tau * 2) + 1) / 2;

    // Calor no pé do card.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                (hot ? const Color(0xFF4A7BFF) : const Color(0xFFFF5A1F))
                    .withValues(
                      alpha: ((0.30 + 0.15 * breath) * intensity).clamp(
                        0.0,
                        1.0,
                      ),
                    ),
                hot ? const Color(0x004A7BFF) : const Color(0x00FF5A1F),
              ],
            ).createShader(
              Rect.fromCircle(
                center: Offset(w * 0.78, h * 1.15),
                radius: h * (1.15 + 0.1 * breath),
              ),
            ),
    );

    // Chamas: picos fixos que sobem e descem cada um no seu tempo.
    final flameScale = (0.3 + 0.7 * intensity) * (hot ? 1.15 : 1);
    for (final layer in hot ? _hotLayers : _layers) {
      final path = Path()..moveTo(0, h);
      for (var x = 0.0; x <= w + 4; x += 4) {
        final nx = x / w;
        final envelope = 0.18 + 0.82 * _smooth(0.2, 0.9, nx);
        final tongue = math.pow(
          0.5 + 0.5 * math.cos(nx * _tau * 5 + layer.phase),
          2.2,
        );
        final pulse =
            0.72 +
            0.18 * math.sin(v * _tau * 3 + nx * 11 + layer.phase) +
            0.10 * math.sin(v * _tau * 7 - nx * 23 + layer.phase * 2);
        final lift =
            h *
            layer.height *
            flameScale *
            envelope *
            (0.3 + 0.7 * tongue) *
            pulse;
        path.lineTo(x, h - lift);
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              layer.color.withValues(alpha: layer.alpha),
              layer.color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTWH(0, h * 0.05, w, h * 0.95))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, layer.blur),
      );
    }

    // Brasas: nascem no fogo, brilham e apagam no alto.
    final glow = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final core = Paint();
    for (final e in _embers) {
      final p = (v * e.speed + e.phase) % 1.0;
      final y = h * (1.02 - p * 1.08);
      final x = w * e.x + math.sin((p * 2 + e.phase) * _tau) * e.sway;
      final life = math.sin(p * math.pi);
      final a = (life * intensity).clamp(0.0, 1.0);
      final c = Color.lerp(
        hot ? const Color(0xFFFFFFFF) : const Color(0xFFFFE08A),
        hot ? const Color(0xFF6E9BFF) : const Color(0xFFFF4A12),
        p,
      )!;
      final r = e.size * (1 - p * 0.45);
      canvas.drawCircle(
        Offset(x, y),
        r * 2.6,
        glow..color = c.withValues(alpha: a * 0.45),
      );
      canvas.drawCircle(Offset(x, y), r, core..color = c.withValues(alpha: a));
    }

    // Cinza: flocos lentos que sobem e se apagam à esquerda.
    final ash = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8);
    for (final f in _ash) {
      final p = (v + f.phase) % 1.0;
      final y = h * (0.95 - p * 1.0);
      final x = w * f.x - p * f.drift + math.sin((p + f.phase) * _tau * 2) * 4;
      final a = math.sin(p * math.pi) * 0.35;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate((p + f.phase) * _tau);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: f.size * 1.6,
          height: f.size,
        ),
        ash
          ..color = Color.lerp(
            const Color(0xFFFF8A3D),
            const Color(0xFF9A8F88),
            _smooth(0.0, 0.4, p),
          )!.withValues(alpha: a),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(FurnacePainter old) =>
      old.intensity != intensity || old.hot != hot;
}
