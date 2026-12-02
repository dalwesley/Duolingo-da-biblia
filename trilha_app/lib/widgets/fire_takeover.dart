import 'package:flutter/material.dart';

import '../screens/fornalha_screen.dart';
import '../theme/app_theme.dart';
import 'furnace_painter.dart';

/// Entrada diária na Fornalha (Ato 2): a folha fecha, o fogo sobe do pé da
/// tela até tomar tudo, clareia e a Fornalha nasce do clarão — o mesmo
/// gesto do Ato 1, sem a apresentação.
///
/// Termina quando a pessoa sai da Fornalha.
Future<void> enterFornalhaThroughFire(
  BuildContext context, {
  required bool hot,
}) async {
  final next = await Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<Route<void>>(
      opaque: false,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (_, _, _) => _FireTakeover(hot: hot),
    ),
  );
  if (next != null) await next.popped;
}

/// Clarão final das duas entradas: a tela vira fogo, de baixo para cima.
/// [t] vai de 0 (nada) a 1 (tela toda clara).
class FireFlash extends StatelessWidget {
  const FireFlash({super.key, required this.t, required this.hot});

  final double t;
  final bool hot;

  @override
  Widget build(BuildContext context) {
    final glow = Curves.easeIn.transform(((t - 0.45) / 0.55).clamp(0.0, 1.0));
    if (glow == 0) return const SizedBox.shrink();
    final colors = hot
        ? const [Color(0xFFF4F9FF), Color(0xFF7FA8FF)]
        : const [Color(0xFFFFD27A), Color(0xFFFF6A1A)];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            colors[0].withValues(alpha: glow),
            colors[1].withValues(alpha: glow),
          ],
        ),
      ),
    );
  }
}

class _FireTakeover extends StatefulWidget {
  const _FireTakeover({required this.hot});

  final bool hot;

  @override
  State<_FireTakeover> createState() => _FireTakeoverState();
}

class _FireTakeoverState extends State<_FireTakeover>
    with TickerProviderStateMixin {
  late final AnimationController _fire = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );
  late final AnimationController _take = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void initState() {
    super.initState();
    _take.addStatusListener((s) {
      if (s != AnimationStatus.completed || !mounted) return;
      final route = fornalhaRouteFromFire();
      Navigator.of(context).pushReplacement(route, result: route);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_take.isAnimating || _take.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _take.duration = AppMotion.standard;
    } else {
      _fire.repeat();
    }
    _take.forward();
  }

  @override
  void dispose() {
    _fire.dispose();
    _take.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    return PopScope(
      canPop: false,
      child: AnimatedBuilder(
        animation: _take,
        builder: (context, _) {
          final take = Curves.easeInCubic.transform(_take.value);
          // Escurece o fundo enquanto o fogo sobe: a Hoje some no calor.
          final dim = Curves.easeOut.transform(
            (_take.value / 0.5).clamp(0.0, 1.0),
          );
          return Stack(
            children: [
              Positioned.fill(
                child: ColoredBox(
                  color: const Color(0xFF0B0605).withValues(alpha: 0.85 * dim),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: h * (0.25 + 1.6 * take),
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: FurnacePainter(
                      _fire,
                      intensity: 0.8 + 0.8 * take,
                      hot: widget.hot,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: FireFlash(t: _take.value, hot: widget.hot),
              ),
            ],
          );
        },
      ),
    );
  }
}
