import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';

/// Selo do ícone — fill tingido suave + contorno fino quase invisível.
/// Cantos na curvatura do app ([AppRadii.scene]); `radius: null` = círculo.
class IconWell extends StatelessWidget {
  final double size;
  final Color? accent;
  final bool glowing;
  final Widget child;

  /// Papel atrás do poço; nulo = lê de [Appearance].
  final bool? onDark;

  /// Cantos do selo; nulo = círculo.
  final double? radius;

  const IconWell({
    super.key,
    required this.size,
    required this.child,
    this.accent,
    this.glowing = false,
    this.onDark,
    this.radius = AppRadii.scene,
  });

  /// Tons pastel (lavanda, menta…) apagam o glifo branco: o selo desce a
  /// luz e sobe a saturação até um tom vivo.
  static Color vivid(Color c) {
    final hsl = HSLColor.fromColor(c);
    if (hsl.saturation < 0.08) return c; // cinza fica cinza
    return hsl
        .withLightness(hsl.lightness.clamp(0.32, 0.52))
        .withSaturation(hsl.saturation.clamp(0.6, 1.0))
        .toColor();
  }

  static double borderWidth(double size) => (size * 0.025).clamp(0.8, 1.2);

  static BoxDecoration decoration({
    required double size,
    Color? accent,
    bool glowing = false,
    bool onDark = true,
    double? radius = AppRadii.scene,
  }) {
    // Selo sólido na cor do glifo, borda um tom mais clara, glifo branco
    // (padrão dos passos do Juntos).
    final base = vivid(accent ?? AppColors.accent);
    return BoxDecoration(
      shape: radius == null ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: radius == null ? null : BorderRadius.circular(radius),
      color: base,
      border: Border.all(
        color: Color.lerp(base, Colors.white, 0.35)!,
        width: borderWidth(size),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: decoration(
        size: size,
        accent: accent,
        glowing: glowing,
        onDark: onDark ?? Appearance.of(context).onDark,
        radius: radius,
      ),
      child: child,
    );
  }
}
