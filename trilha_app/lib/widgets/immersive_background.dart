import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/day_phase.dart';
import '../utils/layout_utils.dart';
import '../utils/liturgical_calendar.dart';
import 'ui_primitives.dart';

/// Atmosfera Stway — gradiente sóbrio, sem orbs nem wash de luz.
class AmbientAtmosphere extends StatelessWidget {
  final DayPhase? phase;

  const AmbientAtmosphere({super.key, this.phase});

  @override
  Widget build(BuildContext context) {
    final resolvedPhase = phase ?? Appearance.of(context).phase;

    final season = LiturgicalCalendar.accentOf(
      LiturgicalCalendar.momentFor().season,
    );
    final vignette = resolvedPhase == DayPhase.morning
        ? AppLight.vignetteLight
        : AppLight.vignette;
    // Céu da fase do dia → gradação da estação (luz de cima) → vinheta.
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: DayPhaseHelper.backgroundGradient(resolvedPhase),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: AppLight.grade(season)),
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: vignette),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

/// Mundo contínuo — céu sóbrio. Pintado uma única vez (sem loops).
class ImmersiveBackground extends StatelessWidget {
  final Widget child;
  final AppearanceStyle? appearance;
  final Widget? background;

  /// Falso quando a barra precisa da largura da tela e o miolo se limita sozinho.
  final bool frameChild;

  const ImmersiveBackground({
    super.key,
    required this.child,
    this.appearance,
    this.background,
    this.frameChild = true,
  });

  @override
  Widget build(BuildContext context) {
    final style = appearance ?? Appearance.of(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        background ?? AmbientAtmosphere(phase: style.phase),
        if (frameChild) ContentFrame(child: child) else child,
      ],
    );
  }
}

/// Chrome Stway — mesmo envelope da Home (Appearance + system UI + céu).
class ImmersiveScaffold extends StatelessWidget {
  final AppearanceMode mode;
  final AppearanceStyle style;
  final Widget body;
  final Widget? bottomNavigationBar;
  final bool extendBody;
  final Widget? background;

  /// Falso no shell: a barra e o menu usam a tela; cada aba limita o miolo.
  final bool frameBody;

  const ImmersiveScaffold({
    super.key,
    required this.mode,
    required this.style,
    required this.body,
    this.bottomNavigationBar,
    this.extendBody = false,
    this.background,
    this.frameBody = true,
  });

  @override
  Widget build(BuildContext context) {
    final scaffoldBg = DayPhaseHelper.scaffoldBackground(style.phase);
    final statusLight = style.onDark;

    return Appearance(
      mode: mode,
      style: style,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: statusLight
              ? Brightness.light
              : Brightness.dark,
          statusBarBrightness: statusLight ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: statusLight
              ? Brightness.light
              : Brightness.dark,
          systemNavigationBarDividerColor: Colors.transparent,
        ),
        child: Scaffold(
          backgroundColor: scaffoldBg,
          extendBody: extendBody,
          body: ImmersiveBackground(
            appearance: style,
            background: background,
            frameChild: frameBody,
            child: body,
          ),
          bottomNavigationBar: bottomNavigationBar,
        ),
      ),
    );
  }
}

/// Painel sólido Stway — cards de jogo (lip duro + borda HUD).
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;
  final bool elevated;
  final bool accent;
  final Color? color;
  final Color? tint;

  /// Borda explícita — ex.: espelhar o CTA do hero (ouro / risco / gelo).
  final Color? borderColor;

  /// Palco: com valor (0–1), o card ganha brilho de [tint] no topo e um
  /// filamento aceso na borda — para cards que são “lugar”, não lista
  /// (duelo, dupla, passaporte). Sobe o tom quando o card pede ação.
  final double? glow;

  /// Só no palco ([glow]): camada viva atrás do conteúdo, recortada pela
  /// borda do card (ex.: brasas da Fornalha).
  final Widget? backdrop;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = AppMetrics.cardPadding,
    this.onTap,
    this.radius = AppMetrics.cardRadius,
    this.elevated = false,
    this.accent = false,
    this.color,
    this.tint,
    this.borderColor,
    this.glow,
    this.backdrop,
  });

  @override
  Widget build(BuildContext context) {
    final style = Appearance.of(context);
    if (glow != null) return _stage(style);

    final fill =
        color ??
        (tint != null
            ? Color.lerp(style.cardFill, tint, 0.12)!
            : style.cardFill);
    final edge =
        borderColor ??
        (accent
            ? AppMetrics.accentBorder(alpha: elevated ? 0.85 : 0.7)
            : tint != null
            ? tint!.withValues(alpha: 0.45)
            : style.cardBorder);

    final lit = CardTopLightScope.on(context);
    final content = Container(
      padding: lit ? EdgeInsets.zero : padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        // Matte: flat fill, same tone as the bars. A white sheen made tall
        // cards (the gradient spans the whole height) read grey.
        color: fill,
        border: Border.all(
          color: edge,
          width: accent || tint != null || borderColor != null
              ? AppMetrics.cardBorderWidth + 0.25
              : AppMetrics.cardBorderWidth,
        ),
        boxShadow: AppMetrics.cardShadow(
          elevated: elevated,
          accent: accent,
          tint: tint ?? borderColor,
        ),
      ),
      child: lit
          ? ClipRRect(
              borderRadius: BorderRadius.circular(
                radius - AppMetrics.cardBorderWidth,
              ),
              child: Stack(
                children: [
                  ...CardTopLightScope.layers(style.place),
                  Padding(padding: padding, child: child),
                ],
              ),
            )
          : child,
    );

    return _tappable(content);
  }

  Widget _tappable(Widget content) {
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }

  Widget _stage(AppearanceStyle style) {
    final tone = tint ?? borderColor ?? style.chrome;
    final g = glow!.clamp(0.0, 1.0);
    final base = color ?? style.cardFill;
    const border = AppMetrics.cardBorderWidth;
    final edge = borderColor ?? tone.withValues(alpha: 0.3 + 0.4 * g);
    final content = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(base, tone, 0.06 + 0.12 * g)!,
            base,
            Color.lerp(base, style.cardDepth, style.onDark ? 0.35 : 0.2)!,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
        border: Border.all(color: edge, width: border),
        boxShadow: [
          ...AppMetrics.cardShadow(elevated: true),
          BoxShadow(
            color: tone.withValues(alpha: 0.05 + 0.17 * g),
            blurRadius: 18 + 14 * g,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - border),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: -40,
              height: 180,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.2),
                      radius: 0.8,
                      colors: [
                        tone.withValues(alpha: 0.08 + 0.2 * g),
                        tone.withValues(alpha: 0.03),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: AppLight.sheen()),
                ),
              ),
            ),
            Positioned(
              left: 32,
              right: 32,
              top: 0,
              child: CardFilament(color: tone),
            ),
            if (backdrop != null) Positioned.fill(child: backdrop!),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
    return _tappable(content);
  }
}

/// Linha fina que acende no meio e some nas pontas — topo dos palcos.
class CardFilament extends StatelessWidget {
  final Color? color;
  final double height;

  const CardFilament({super.key, this.color, this.height = 1.2});

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? Appearance.of(context).chrome;
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            color.withValues(alpha: 0.15),
            color,
            color.withValues(alpha: 0.15),
            Colors.transparent,
          ],
          stops: const [0, 0.18, 0.5, 0.82, 1],
        ),
      ),
    );
  }
}

/// Liga, para os cards abaixo dela, a luz no topo na tinta do lugar:
/// filete de ponta a ponta e um véu que vaza para dentro. Usada nas abas
/// Bíblia, Juntos e Ajustes.
class CardTopLightScope extends InheritedWidget {
  const CardTopLightScope({super.key, required super.child});

  static bool on(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CardTopLightScope>() != null;

  /// Camadas para um [Stack] já recortado pela borda do card.
  static List<Widget> layers(Color tone) => [
    Positioned(
      left: 0,
      right: 0,
      top: 0,
      height: 70,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                tone.withValues(alpha: 0.10),
                tone.withValues(alpha: 0.03),
                Colors.transparent,
              ],
              stops: const [0.0, 0.4, 1.0],
            ),
          ),
        ),
      ),
    ),
    Positioned(
      left: 0,
      right: 0,
      top: 0,
      child: IgnorePointer(child: CardFilament(color: tone)),
    ),
  ];

  @override
  bool updateShouldNotify(CardTopLightScope oldWidget) => false;
}
