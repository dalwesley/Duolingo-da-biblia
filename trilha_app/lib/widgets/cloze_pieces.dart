import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'ui_primitives.dart';

/// Peças do gesto "Completar" fora da cena (o Memorizar usa as mesmas).
///
/// Mesmo desenho do palco de lacuna em `exercise_panel.dart`: lacuna =
/// traço com brilho na luz do modo; palavra posta = ouro com sublinhado;
/// acerto = pílula de ouro; banco = placas com lábio que afundam no toque
/// e tremem no erro. Quem mexer num lado mexe no outro.
enum ClozeState { idle, picked, correct, wrong, dimmed }

/// Letra do versículo no palco (Cormorant, mesmo corpo da cena).
TextStyle clozeVerseStyle({
  Color? color,
  FontWeight weight = FontWeight.w600,
  double height = 1.55,
  double size = 24,
}) => AppTypography.verse(
  size: size,
  weight: weight,
  height: height,
  color: color ?? AppColors.textOnDark,
);

const _anim = Duration(milliseconds: 180);
const _radius = AppRadii.scene;

/// Lacuna à espera: traço na largura da palavra que falta.
///
/// [active] = a da vez: traço cheio, brilho e pulso. As outras ficam com
/// o traço apagado. [initial] mostra a primeira letra sobre o traço.
class ClozeGap extends StatelessWidget {
  final String word;
  final double size;
  final Color accent;
  final bool active;
  final bool initial;
  final Animation<double>? pulse;

  const ClozeGap({
    super.key,
    required this.word,
    required this.size,
    required this.accent,
    this.active = false,
    this.initial = false,
    this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final style = clozeVerseStyle(size: size, color: a.text);
    final probe = TextPainter(
      text: TextSpan(text: word, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = math.min(260.0, math.max(size * 1.4, probe.width + 8));
    probe.dispose();

    final line = AnimatedContainer(
      duration: _anim,
      curve: AppMotion.enter,
      // A da vez: traço cheio com brilho; as outras, fio apagado.
      height: active ? 3 : 2,
      width: width,
      margin: const EdgeInsets.only(bottom: 3),
      decoration: BoxDecoration(
        color: active ? accent : accent.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        boxShadow: active
            ? [BoxShadow(color: accent.withValues(alpha: 0.45), blurRadius: 8)]
            : null,
      ),
    );

    Widget slot = SizedBox(
      width: width,
      height: size * 1.5,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          line,
          if (initial)
            Positioned(
              left: 2,
              bottom: 4,
              child: Text(
                word.characters.first,
                style: style.copyWith(
                  height: 1.2,
                  color: a.text.withValues(alpha: 0.5),
                ),
              ),
            ),
        ],
      ),
    );

    if (active && pulse != null) {
      // Camada própria: a lacuna pulsa sem repintar o versículo inteiro.
      slot = RepaintBoundary(
        child: FadeTransition(
          opacity: pulse!.drive(
            CurveTween(
              curve: AppMotion.move,
            ).chain(Tween<double>(begin: 0.72, end: 1)),
          ),
          child: slot,
        ),
      );
    }
    return slot;
  }
}

/// Palavra posta na lacuna — o mesmo traço da cena: escolhida = ouro com
/// sublinhado (no papel claro, tinta do verso sobre marca-texto de ouro);
/// acerto = pílula de ouro.
class ClozeWord extends StatelessWidget {
  final String word;
  final double size;
  final ClozeState state;
  final Color accent;

  const ClozeWord({
    super.key,
    required this.word,
    required this.size,
    required this.state,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final ink = switch (state) {
      ClozeState.picked => a.onDark ? AppRoles.action : a.text,
      ClozeState.correct => AppRoles.onAction,
      ClozeState.wrong => AppColors.textOnDark,
      ClozeState.dimmed => a.text.withValues(alpha: 0.38),
      ClozeState.idle => a.text,
    };
    final (Color fill, Color rim, Color? glow) = switch (state) {
      ClozeState.picked => (
        a.onDark ? Colors.transparent : AppRoles.action.withValues(alpha: 0.30),
        Colors.transparent,
        null,
      ),
      ClozeState.correct => (AppRoles.action, AppRoles.action, AppRoles.action),
      ClozeState.wrong => (
        AppRoles.error.withValues(alpha: 0.92),
        AppRoles.error,
        AppRoles.error,
      ),
      _ => (Colors.transparent, Colors.transparent, null),
    };
    final underline = switch (state) {
      ClozeState.idle => accent.withValues(alpha: a.onDark ? 0.75 : 0.8),
      ClozeState.picked => a.onDark ? AppRoles.action : AppColors.accentDark,
      _ => Colors.transparent,
    };
    return AnimatedContainer(
      duration: _anim,
      curve: AppMotion.enter,
      margin: EdgeInsets.symmetric(horizontal: 2, vertical: size * 0.08),
      padding: EdgeInsets.fromLTRB(
        size * 0.34,
        size * 0.06,
        size * 0.34,
        size * 0.06,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(size * 0.45),
        border: Border.all(color: rim, width: 1.5),
        boxShadow: glow == null
            ? null
            : [BoxShadow(color: glow.withValues(alpha: 0.42), blurRadius: 14)],
      ),
      child: AnimatedContainer(
        duration: _anim,
        curve: AppMotion.enter,
        padding: EdgeInsets.only(bottom: size * 0.06),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: underline, width: 1.8)),
        ),
        child: Text(
          word,
          style: clozeVerseStyle(
            color: ink,
            weight: FontWeight.w700,
            size: size,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

/// Placa do banco de palavras — a mesma peça da cena.
class ClozeWordTile extends StatelessWidget {
  final String label;
  final ClozeState state;
  final Color accent;
  final VoidCallback? onTap;

  /// Faixa de 2–4 peças: a placa ocupa a largura da sua coluna.
  final bool fill;

  const ClozeWordTile({
    super.key,
    required this.label,
    required this.state,
    required this.accent,
    this.onTap,
    this.fill = false,
  });

  static const ink = AppColors.night;

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final idleFill = a.stageFill;
    final (Color fillColor, Color text, Border? outline) = switch (state) {
      ClozeState.picked => (
        a.onDark ? AppColors.card : const Color(0xFFFFE3A6),
        ink,
        Border.all(
          color: a.onDark
              ? AppRoles.action.withValues(alpha: 0.85)
              : AppRoles.action,
          width: a.onDark ? 2 : 2.5,
        ),
      ),
      ClozeState.correct => (AppRoles.action, AppRoles.onAction, null),
      ClozeState.wrong => (
        AppRoles.error.withValues(alpha: 0.92),
        AppColors.textOnDark,
        null,
      ),
      ClozeState.dimmed => (
        idleFill.withValues(alpha: 0.45),
        a.text.withValues(alpha: 0.38),
        Border.all(color: accent.withValues(alpha: a.onDark ? 0.12 : 0.14)),
      ),
      ClozeState.idle => (
        idleFill,
        a.text,
        Border.all(
          color: accent.withValues(alpha: a.onDark ? 0.34 : 0.40),
          width: 1.2,
        ),
      ),
    };
    final lip = switch (state) {
      ClozeState.picked ||
      ClozeState.correct => AppMetrics.accentGlow(color: AppRoles.action),
      ClozeState.wrong => AppMetrics.accentGlow(color: AppRoles.error),
      _ => AppMetrics.plateLip(a, a.stageFill),
    };

    final tile = AnimatedOpacity(
      duration: _anim,
      opacity: state == ClozeState.dimmed ? 0.38 : 1,
      child: AnimatedContainer(
        duration: _anim,
        curve: AppMotion.enter,
        width: fill ? double.infinity : null,
        // Tela baixa (como na cena): peça mais baixa, o palco respira.
        constraints: BoxConstraints(
          minHeight: MediaQuery.sizeOf(context).height < 720
              ? 56
              : (fill ? 72 : 56),
        ),
        // Solta (fileira): abraça a palavra; alinhar esticaria até a borda.
        alignment: fill ? Alignment.center : null,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          color: fillColor,
          boxShadow: lip,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          border: outline,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.title(size: 14, color: text),
        ),
      ),
    );
    return ActShake(
      active: state == ClozeState.wrong,
      child: ActPress(onTap: onTap, depth: 4, child: tile),
    );
  }
}
