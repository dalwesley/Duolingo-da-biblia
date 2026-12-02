import 'package:flutter/material.dart';

/// Placar da Fornalha: uma chama acesa por acerto, apagada por erro.
/// Mesmo desenho do 🔥/⬛ que vai no compartilhamento. [animate] acende uma
/// a uma, da esquerda para a direita.
class FornalhaFlames extends StatelessWidget {
  const FornalhaFlames({
    super.key,
    required this.grid,
    required this.hot,
    required this.size,
    this.animate = false,
    this.onLight = false,
    this.gap,
  });

  final String grid;
  final bool hot;
  final double size;
  final bool animate;

  /// Sobre o papel claro do balão (chama apagada em cinza claro).
  final bool onLight;

  /// Espaço entre as chamas; nulo = proporcional ao tamanho.
  final double? gap;

  @override
  Widget build(BuildContext context) {
    final still = !animate || MediaQuery.disableAnimationsOf(context);
    final gap = this.gap ?? size * 0.22;
    final cells = grid.split('');
    return Semantics(
      label: '${'1'.allMatches(grid).length}/${cells.length}',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < cells.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              if (still)
                _cell(cells[i] == '1')
              else
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 380 + 110 * i),
                  curve: Interval(
                    (110 * i) / (380 + 110 * i),
                    1,
                    curve: Curves.easeOutBack,
                  ),
                  builder: (context, t, child) => Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: Transform.scale(scale: 0.6 + 0.4 * t, child: child),
                  ),
                  child: _cell(cells[i] == '1'),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _cell(bool lit) => SizedBox(
    width: size * 0.8,
    height: size,
    child: CustomPaint(
      painter: _FlamePainter(lit: lit, hot: hot, onLight: onLight),
    ),
  );
}

/// Uma chama: acesa (degradê com miolo claro) ou apagada (só a silhueta,
/// em cinza — cinza claro sobre o balão, carvão sobre os cards escuros).
class _FlamePainter extends CustomPainter {
  const _FlamePainter({
    required this.lit,
    required this.hot,
    required this.onLight,
  });

  final bool lit;
  final bool hot;
  final bool onLight;

  static Path _flame(Size s, {double inset = 0}) {
    final w = s.width;
    final h = s.height;
    double x(double f) => w * (inset + f * (1 - 2 * inset));
    double y(double f) => h * (inset * 1.6 + f * (1 - inset * 1.6));
    return Path()
      ..moveTo(x(0.5), y(0))
      ..cubicTo(x(0.64), y(0.2), x(0.98), y(0.36), x(0.96), y(0.64))
      ..cubicTo(x(0.94), y(0.88), x(0.74), y(1), x(0.5), y(1))
      ..cubicTo(x(0.26), y(1), x(0.06), y(0.88), x(0.04), y(0.64))
      ..cubicTo(x(0.02), y(0.44), x(0.18), y(0.32), x(0.26), y(0.18))
      ..cubicTo(x(0.3), y(0.32), x(0.36), y(0.4), x(0.43), y(0.42))
      ..cubicTo(x(0.4), y(0.26), x(0.43), y(0.12), x(0.5), y(0))
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final outer = _flame(size);
    if (!lit) {
      canvas.drawPath(
        outer,
        Paint()
          ..color = onLight ? const Color(0xFFE4DDD8) : const Color(0xFF3A2E29),
      );
      return;
    }
    final (top, bottom, core, glow) = hot
        ? (
            const Color(0xFF9CC0FF),
            const Color(0xFF3F6BE0),
            const Color(0xFFF2F7FF),
            const Color(0xFF5B8CFF),
          )
        : (
            const Color(0xFFFFB238),
            const Color(0xFFE5401A),
            const Color(0xFFFFE7A0),
            const Color(0xFFFF5A1F),
          );
    final rect = Offset.zero & size;
    canvas.drawPath(
      outer,
      Paint()
        ..color = glow.withValues(alpha: onLight ? 0.28 : 0.45)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.18),
    );
    canvas.drawPath(
      outer,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(rect),
    );
    // Miolo: chama menor e clara, baixa.
    canvas.save();
    canvas.translate(size.width * 0.25, size.height * 0.42);
    canvas.drawPath(
      _flame(Size(size.width * 0.5, size.height * 0.54)),
      Paint()..color = core.withValues(alpha: 0.9),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FlamePainter old) =>
      old.lit != lit || old.hot != hot || old.onLight != onLight;
}
