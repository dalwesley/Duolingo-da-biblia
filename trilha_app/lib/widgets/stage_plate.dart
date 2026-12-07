import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';

/// Palco compartilhado — gestos, entrada da lição e cards da trilha.
class StagePlate extends StatelessWidget {
  final Color accent;
  final Widget child;
  final bool lit;
  final bool tint;
  final EdgeInsetsGeometry padding;

  const StagePlate({
    super.key,
    required this.accent,
    required this.child,
    this.lit = false,
    this.tint = false,
    this.padding = const EdgeInsets.fromLTRB(22, 20, 22, 22),
  });

  static const radius = AppRadii.xl;

  /// [tint]: luz do modo — o tom do modo desce de cima no palco e acende
  /// a borda (gestos da cena). Sem [tint], o palco fica neutro.
  static BoxDecoration decoration({
    required Color accent,
    bool lit = false,
    bool tint = false,
    AppearanceStyle? style,
  }) {
    final fill = style?.stageFill ?? AppColors.nightElevated;
    final onDark = style?.onDark ?? true;
    if (tint && !lit) {
      return BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(fill, accent, onDark ? 0.22 : 0.10)!,
            Color.lerp(fill, accent, onDark ? 0.06 : 0.03)!,
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: onDark ? 0.85 : 0.55),
          width: 2,
        ),
        boxShadow: [
          // Same hard lip as the yellow CTA (AppMetrics.accentGlow), in the
          // mode's darker tone.
          BoxShadow(
            color: Color.lerp(accent, Colors.black, 0.35)!,
            offset: const Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      );
    }
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      color: Color.lerp(fill, accent, lit ? 0.1 : 0.04),
      border: Border.all(
        color: lit
            ? accent.withValues(alpha: 0.72)
            : (onDark ? AppColors.textOnDark : AppColors.text).withValues(
                alpha: 0.10,
              ),
        width: lit ? 1.6 : 1,
      ),
      boxShadow: AppLight.shadow(elevated: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: decoration(
        accent: accent,
        lit: lit,
        tint: tint,
        style: Appearance.of(context),
      ),
      child: child,
    );
  }
}
