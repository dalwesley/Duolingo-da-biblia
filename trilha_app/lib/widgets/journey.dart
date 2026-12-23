import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_language.dart';
import '../models/journey_stop.dart';
import '../screens/journey_screen.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'cinematic_icon.dart';
import 'set_piece.dart';
import 'ui_primitives.dart';

/// Emblema de cada lugar (o resto anda no caminho).
CinematicGlyph journeyGlyph(JourneyStop stop) => switch (stop.placeIndex) {
  0 => CinematicGlyph.tree,
  4 => CinematicGlyph.star,
  8 => CinematicGlyph.sea,
  9 => CinematicGlyph.mountain,
  10 => CinematicGlyph.sea,
  11 => CinematicGlyph.tower,
  14 => CinematicGlyph.flame,
  16 => CinematicGlyph.lamp,
  17 => CinematicGlyph.star,
  20 => CinematicGlyph.heart,
  21 => CinematicGlyph.sun,
  24 => CinematicGlyph.scroll,
  25 => CinematicGlyph.sun,
  _ => CinematicGlyph.path,
};

/// Cena pintada de cada lugar, escolhida pelo lugar (não só pelo
/// capítulo: Gn 11 casaria com Babel, Mt 4 com a tentação). Null = sem cena
/// pintada daquele lugar; fica a pintura do livro.
String? journeyScene(JourneyStop stop) => switch (stop.placeIndex) {
  0 => 'gen-05-eden',
  1 => 'gen-11-abraao',
  2 => 'gen12-01-chamado',
  3 => 'gen12-04-alianca-estrelas',
  4 => 'gen12-12-betel',
  5 => 'gen12-07-sodoma', // Manre, em Hebrom: os visitantes à porta da tenda
  6 => 'gen12-08-isaque-nasce',
  7 => 'gen12-17-farao',
  8 => 'exo-05-mar',
  9 => 'exo-07-sinai',
  10 => 'josue-entrada-03-o-jordao',
  11 => 'josue-conquista-01-jerico',
  12 => 'samuel-samuel-01-o-chamado-de-samuel', // o templo em Siló
  13 => 'samuel-davi-02-davi-e-golias',
  14 => 'reis-dividido-02-elias-no-carmelo',
  15 => 'jonas-ninive-01-a-cidade-se-arrepend',
  16 => 'daniel-palacio-03-a-cova-dos-leoes',
  17 => 'lc-01-salvador-humilde',
  19 => 'mc-01-servo-autoridade', // a sinagoga de Cafarnaum (Mc 1.21)
  21 => 'mc-03-cruz-ressurreicao',
  22 => 'ato-07-missoes',
  23 => 'ato-08-roma',
  24 => 'apo-04-visao',
  25 => 'apo-03-novo',
  _ => null,
};

/// Pintura do lugar para quem já jogou a cena dele; senão, a do livro.
/// A pintura de cena é postal: só aparece inteira depois da cena.
String journeyArtFor(JourneyStop stop, ProgressService progress) {
  final scene = journeyScene(stop);
  if (scene != null && progress.sceneRevealed(scene)) {
    return 'assets/art/scene_$scene.jpg';
  }
  return journeyArt(stop);
}

/// Pintura do livro onde o lugar acontece (sempre à mostra).
String journeyArt(JourneyStop stop) => switch (stop.placeIndex) {
  0 || 1 => 'assets/art/trail_genesis-1-11.jpg',
  < 8 => 'assets/art/trail_genesis-12-50.jpg',
  8 || 9 => 'assets/art/trail_exodo.jpg',
  10 || 11 => 'assets/art/trail_josue.jpg',
  12 || 13 => 'assets/art/trail_samuel.jpg',
  14 => 'assets/art/trail_reis.jpg',
  15 => 'assets/art/trail_jonas.jpg',
  16 => 'assets/art/trail_daniel.jpg',
  17 || 19 => 'assets/art/trail_mateus.jpg',
  18 => 'assets/art/trail_lucas.jpg',
  20 => 'assets/art/trail_marcos.jpg',
  21 => 'assets/art/trail_joao.jpg',
  22 || 23 => 'assets/art/trail_atos.jpg',
  _ => 'assets/art/trail_apocalipse.jpg',
};

/// Faixa da jornada no Perfil: lugar atual, barra até a
/// próxima parada. Toque abre a tela da jornada com todas as paradas.
///
/// A barra cresce animada quando os passos mudam (volta da cena).
class JourneyStrip extends StatelessWidget {
  const JourneyStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = context.select((ProgressService p) => p.steps);
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final stop = JourneyStop.forSteps(steps);
    final next = stop.next;
    return Semantics(
      button: true,
      label:
          '${l10n.journeyEyebrow}: ${stop.label}. '
          '${l10n.journeyNext(next.label, stop.remaining(steps))}',
      child: ActPress(
        onTap: () => JourneyScreen.open(context),
        child: Row(
          children: [
            JourneyMedallion(stop: stop, size: 34, lit: true),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          stop.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.display(
                            size: 17,
                            color: a.text,
                            height: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.journeyStopNumber(stop.number).toUpperCase(),
                        style: AppTypography.label(
                          size: 9,
                          letterSpacing: 1.2,
                          color: a.textFaint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: stop.progress(steps)),
                    duration: AppMotion.slow,
                    curve: AppMotion.settle,
                    builder: (context, v, _) => AppProgressBar(
                      value: v,
                      color: AppRoles.reward,
                      height: 5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    l10n.journeyNext(next.label, stop.remaining(steps)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      size: 11,
                      weight: FontWeight.w700,
                      color: a.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            CinematicIcon(
              glyph: CinematicGlyph.chevron,
              size: AppMetrics.iconSm,
              accent: a.textFaint,
              glowing: false,
              framed: false,
            ),
          ],
        ),
      ),
    );
  }
}

/// Disco do lugar: aceso (alcançado), atual (com brilho) ou à frente.
class JourneyMedallion extends StatelessWidget {
  final JourneyStop stop;
  final double size;
  final bool lit;
  final bool current;

  const JourneyMedallion({
    super.key,
    required this.stop,
    required this.size,
    required this.lit,
    this.current = false,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final tone = lit ? AppRoles.reward : a.textFaint;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tone.withValues(alpha: lit ? 0.16 : 0.06),
        border: Border.all(
          color: tone.withValues(alpha: lit ? 0.85 : 0.35),
          width: current ? 2 : 1.2,
        ),
        boxShadow: current
            ? [
                BoxShadow(
                  color: AppRoles.reward.withValues(alpha: 0.45),
                  blurRadius: 14,
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: CinematicIcon(
        glyph: journeyGlyph(stop),
        size: size * 0.5,
        accent: tone,
        glowing: false,
        framed: false,
      ),
    );
  }
}

/// Lembra a última parada celebrada. A primeira leitura só anota (quem já
/// tinha passos não vê vinte chegadas de uma vez).
class JourneyMemory {
  JourneyMemory._();

  static const _key = 'journey:lastStop';

  /// Primeira vez: anota a parada atual sem celebrar.
  static Future<void> seed(int steps) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(_key)) return;
    await prefs.setInt(_key, JourneyStop.forSteps(steps).number);
  }

  /// Parada nova desde a última celebrada? Null se não há (ou se é a
  /// primeira leitura, que só anota). Não marca: chame [mark] quando o
  /// momento aparecer, para quem sai antes não perder a chegada.
  static Future<JourneyStop?> pending(int steps) async {
    final prefs = await SharedPreferences.getInstance();
    final now = JourneyStop.forSteps(steps);
    final last = prefs.getInt(_key);
    if (last == null) {
      await prefs.setInt(_key, now.number);
      return null;
    }
    return now.number > last ? now : null;
  }

  static Future<void> mark(int number) async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getInt(_key) ?? 0;
    if (number > last) await prefs.setInt(_key, number);
  }
}

/// Momento de chegada a uma parada (mesmo palco dos grandes momentos).
SetPiece journeySetPiece(BuildContext context, JourneyStop stop) {
  final l10n = context.l10n;
  return SetPiece(
    eyebrow: l10n.journeySetPieceEyebrow,
    title: stop.label,
    line: stop.line,
    glyph: journeyGlyph(stop),
    art: journeyArtFor(stop, context.read<ProgressService>()),
    light: AppRoles.reward,
    cta: l10n.commonContinue,
    sound: SetPieceSound.complete,
  );
}
