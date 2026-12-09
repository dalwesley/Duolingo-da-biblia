import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'cinematic_icon.dart';

/// Chama dos acertos seguidos no HUD da cena.
///
/// Aparece no 2º acerto seguido e cresce com a série: estoura a cada
/// acerto, esquenta (lâmpada → sequência → recompensa) e tremula a partir
/// de 5. No erro, racha: treme, fica vermelha e some.
///
/// Só mostra a série — não cura lâmpada nem soma passos (regra da cena).
class ComboFlame extends StatefulWidget {
  final int combo;

  const ComboFlame({super.key, required this.combo});

  /// A partir de quantos seguidos a chama aparece.
  static const minShown = 2;

  @override
  State<ComboFlame> createState() => _ComboFlameState();
}

class _ComboFlameState extends State<ComboFlame> with TickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  );
  late final AnimationController _break = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  );
  late final AnimationController _flicker = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// Série que rachou (mostrada enquanto some).
  int? _broken;

  @override
  void initState() {
    super.initState();
    _syncFlicker();
  }

  @override
  void didUpdateWidget(covariant ComboFlame old) {
    super.didUpdateWidget(old);
    final now = widget.combo;
    final was = old.combo;
    if (now == was) return;
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (now > was && now >= ComboFlame.minShown) {
      _broken = null;
      _break.value = 0;
      if (!reduce) _pop.forward(from: 0);
      if (now >= 3) ActHaptics.light();
    } else if (now < was && was >= ComboFlame.minShown) {
      _broken = was;
      if (reduce) {
        _break.value = 1;
      } else {
        _break.forward(from: 0);
      }
    }
    _syncFlicker();
  }

  void _syncFlicker() {
    final hot = widget.combo >= 5;
    if (hot && !_flicker.isAnimating) {
      _flicker.repeat(reverse: true);
    } else if (!hot && _flicker.isAnimating) {
      _flicker
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    _break.dispose();
    _flicker.dispose();
    super.dispose();
  }

  /// Esquenta com a série.
  static Color _tone(int n) => n >= 5
      ? AppRoles.reward
      : n >= 3
      ? AppRoles.streak
      : AppRoles.lamp;

  @override
  Widget build(BuildContext context) {
    final shown = widget.combo >= ComboFlame.minShown;
    final broken = _broken;
    if (!shown && (broken == null || _break.isCompleted)) {
      return const SizedBox.shrink();
    }
    final n = shown ? widget.combo : broken!;
    final a = Appearance.of(context);
    return Semantics(
      label: context.l10n.lessonComboLabel(n),
      child: AnimatedBuilder(
        animation: Listenable.merge([_pop, _break, _flicker]),
        builder: (context, _) {
          final b = shown ? 0.0 : _break.value;
          final p = _pop.value;
          // Estouro: cresce e assenta. Racha: treme e encolhe.
          final popScale = p == 0 || p == 1
              ? 1.0
              : 1 + 0.45 * math.sin(math.pi * p) * (1 - p * 0.4);
          final scale = popScale * (1 - 0.5 * b);
          final shake = math.sin(b * math.pi * 8) * 4 * (1 - b);
          final flick = _flicker.value;
          final tone = Color.lerp(_tone(n), AppRoles.error, b)!;
          // Glifo e número em tinta legível no claro; o halo fica no tom.
          final ink = a.ink(tone);
          final glow = (n >= 3 ? 0.45 : 0.25) + 0.25 * flick;
          return Opacity(
            opacity: (1 - b).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(shake, 0),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(5, 3, 8, 3),
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    border: Border.all(
                      color: tone.withValues(alpha: 0.7),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: tone.withValues(alpha: glow * (1 - b)),
                        blurRadius: 10 + 8 * flick,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.scale(
                        scale: 1 + 0.12 * flick,
                        child: CinematicIcon(
                          glyph: CinematicGlyph.flame,
                          size: 16,
                          accent: ink,
                          glowing: false,
                          framed: false,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '$n',
                        style: AppTypography.display(
                          size: 16,
                          height: 1,
                          exact: true,
                          color: ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
