import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/day_phase.dart';

/// Palco compartilhado — gestos, entrada da lição e cards da trilha.
///
/// Com [art], a pintura da trilha aparece numa janela no topo ([artWindow]),
/// atrás das etiquetas, e se dissolve no papel antes do texto: texto nunca
/// fica sobre a pintura.
class StagePlate extends StatelessWidget {
  final Color accent;
  final Widget child;
  final bool lit;
  final bool tint;
  final EdgeInsetsGeometry padding;

  /// Pintura da trilha (asset). Nulo: placa lisa.
  final String? art;

  final double? height;

  const StagePlate({
    super.key,
    required this.accent,
    required this.child,
    this.lit = false,
    this.tint = false,
    this.padding = const EdgeInsets.fromLTRB(22, 20, 22, 22),
    this.radius = StagePlate.defaultRadius,
    this.art,
    this.height,
  });

  /// Cantos do palco.
  final double radius;

  static const defaultRadius = AppRadii.xl;

  /// Altura da janela da pintura no topo do palco. Quem põe texto no palco
  /// deixa o cabeçalho (etiquetas) dentro dela e o texto abaixo dela.
  static const artWindow = 96.0;

  /// [tint]: palco da cena — preenchido com o céu do tema e borda na luz
  /// do modo (gestos da cena). Sem [tint], o palco fica neutro.
  static BoxDecoration decoration({
    required Color accent,
    bool lit = false,
    bool tint = false,
    AppearanceStyle? style,
    double radius = defaultRadius,
  }) {
    final fill = style?.stageFill ?? AppColors.nightElevated;
    final onDark = style?.onDark ?? true;
    if (tint && !lit) {
      return BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Preenchimento = céu do tema (o mesmo do fundo da tela); o
          // modo fica só na borda.
          colors: style == null
              ? [
                  Color.lerp(fill, accent, 0.22)!,
                  Color.lerp(fill, accent, 0.06)!,
                ]
              : DayPhaseHelper.backgroundGradient(
                  style.phase,
                ).colors.take(2).toList(),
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
    final look = Appearance.of(context);
    final plate = decoration(
      accent: accent,
      lit: lit,
      tint: tint,
      style: look,
      radius: radius,
    );
    final path = art;
    if (path == null) {
      return Container(
        width: double.infinity,
        height: height,
        padding: padding,
        decoration: plate,
        child: child,
      );
    }
    final round = BorderRadius.circular(radius);
    final top = BorderRadius.vertical(top: Radius.circular(radius));
    // Tom do alto da placa: a janela se dissolve nele.
    final paper = plate.gradient?.colors.first ?? plate.color ?? look.stageFill;
    return DecoratedBox(
      decoration: plate,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Stack(
          children: [
            // Janela no topo: a pintura nítida atrás das etiquetas, que se
            // dissolve no papel antes do texto (sem ShaderMask: degradê
            // pintado por cima, nada de camada extra por quadro).
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: artWindow,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: top,
                    image: DecorationImage(
                      image: ResizeImage(AssetImage(path), width: 600),
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.2),
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: top,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          paper.withValues(alpha: 0),
                          paper.withValues(alpha: 0.10),
                          paper.withValues(alpha: 0.85),
                          paper,
                        ],
                        stops: const [0.0, 0.40, 0.78, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(padding: padding, child: child),
            // Contorno por cima da pintura (ela cobria a borda da placa).
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: round,
                    border: plate.border,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
