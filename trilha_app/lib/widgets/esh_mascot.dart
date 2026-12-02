import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Esh ("fogo" em hebraico): a coluna de fogo que guiava o povo no deserto
/// à noite. É o rosto da Fornalha, como Anan é o da trilha.
///
/// Cada cara é uma imagem inteira. O fogo de todo dia é vermelho; o mais
/// quente (domingo) é azul.
enum EshFace { feliz, sorriso, serio, triste, tonto }

enum EshFlame { vermelho, azul }

class EshMascot extends StatelessWidget {
  const EshMascot({
    super.key,
    required this.face,
    this.flame = EshFlame.vermelho,
    this.size = 96,
    this.fire,
    this.semanticLabel,
  });

  final EshFace face;
  final EshFlame flame;
  final double size;

  /// Laço contínuo (0–1) que faz a chama tremer e flutuar. Nulo = parada.
  final Animation<double>? fire;

  final String? semanticLabel;

  /// A arte "azul feliz" saiu laranja: no dia quente o feliz usa o sorriso,
  /// para a chama não trocar de cor no meio da tela.
  static String asset(EshFace face, EshFlame flame) {
    final f = flame == EshFlame.azul && face == EshFace.feliz
        ? EshFace.sorriso
        : face;
    return 'assets/mascot/esh_${flame.name}_${f.name}.png';
  }

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      asset(face, flame),
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
    );
    final glow = flame == EshFlame.azul
        ? const Color(0xFF5B8CFF)
        : const Color(0xFFFF5A1F);
    final fire = this.fire;

    Widget body(double t) {
      // Frequências inteiras: o laço fecha sem salto.
      final bob = math.sin(t * 2 * math.pi * 2);
      final flicker =
          math.sin(t * 2 * math.pi * 11) * 0.6 +
          math.sin(t * 2 * math.pi * 17) * 0.4;
      return Transform.translate(
        offset: Offset(0, -size * 0.035 * bob),
        child: Transform.scale(
          scaleX: 1 - 0.012 * flicker,
          scaleY: 1 + 0.025 * flicker,
          alignment: Alignment.bottomCenter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: glow.withValues(alpha: 0.28 + 0.10 * flicker.abs()),
                  blurRadius: size * 0.35,
                  spreadRadius: -size * 0.12,
                ),
              ],
            ),
            child: image,
          ),
        ),
      );
    }

    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: fire == null
            ? body(0)
            : AnimatedBuilder(
                animation: fire,
                builder: (context, _) => body(fire.value),
              ),
      ),
    );
  }
}
