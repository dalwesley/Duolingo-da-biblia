import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_language.dart';
import '../models/journey_stop.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'app_sheet.dart';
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

/// Faixa da jornada no Perfil: lugar atual, barra até a
/// próxima parada. Toque abre a folha com todas as paradas.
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
        onTap: () => showJourneySheet(context),
        child: Row(
          children: [
            _StopMedallion(stop: stop, size: 34, lit: true),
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
class _StopMedallion extends StatelessWidget {
  final JourneyStop stop;
  final double size;
  final bool lit;
  final bool current;

  const _StopMedallion({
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

/// Folha com as paradas: as alcançadas acesas, a atual com "Você está
/// aqui" e a barra, as próximas apagadas com quantos passos faltam.
Future<void> showJourneySheet(BuildContext context) {
  ActHaptics.tap();
  return showAppSheet<void>(context, builder: (_) => const _JourneySheet());
}

class _JourneySheet extends StatefulWidget {
  const _JourneySheet();

  @override
  State<_JourneySheet> createState() => _JourneySheetState();
}

class _JourneySheetState extends State<_JourneySheet> {
  final _currentKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Depois que a folha sobe: no primeiro quadro ela ainda está fora da
    // tela e a lista não rola.
    Future<void>.delayed(AppMotion.gentle, () {
      if (!mounted) return;
      final ctx = _currentKey.currentContext;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.4,
          duration: AppMotion.gentle,
          curve: AppMotion.settle,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = Appearance.of(context);
    final steps = context.select((ProgressService p) => p.steps);
    final here = JourneyStop.forSteps(steps);
    final last = here.number > JourneyStop.placeCount
        ? here.number + 1
        : JourneyStop.placeCount;
    final fmt = NumberFormat.decimalPattern(l10n.localeName);
    final height = MediaQuery.sizeOf(context).height * 0.78;

    return AppSheetPanel(
      tint: AppRoles.reward,
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.journeyEyebrow.toUpperCase(),
              style: AppTypography.label(
                size: 10,
                letterSpacing: 1.6,
                color: a.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.journeySheetTitle,
              style: AppTypography.display(size: 24, color: a.text),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.journeySheetLead,
              style: AppTypography.body(size: 13, color: a.textSecondary),
            ),
            const SizedBox(height: AppSpace.md),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: last,
                itemBuilder: (context, i) {
                  final stop = JourneyStop.byNumber(i + 1);
                  final reached = stop.number <= here.number;
                  final current = stop.number == here.number;
                  return _StopRow(
                    key: current ? _currentKey : null,
                    stop: stop,
                    reached: reached,
                    current: current,
                    isFirst: i == 0,
                    isLast: i == last - 1,
                    progress: current ? here.progress(steps) : null,
                    trailing: current
                        ? l10n.journeyHere
                        : l10n.journeyAt(fmt.format(stop.from)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  final JourneyStop stop;
  final bool reached;
  final bool current;
  final bool isFirst;
  final bool isLast;
  final double? progress;
  final String trailing;

  const _StopRow({
    super.key,
    required this.stop,
    required this.reached,
    required this.current,
    required this.isFirst,
    required this.isLast,
    required this.trailing,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final rail = reached ? AppRoles.reward : a.textFaint.withValues(alpha: 0.4);
    // Trilho abaixo do atual fica apagado (ainda não andou).
    final railBelow = reached && !current
        ? AppRoles.reward
        : a.textFaint.withValues(alpha: 0.4);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 2,
                  height: 10,
                  color: isFirst ? Colors.transparent : rail,
                ),
                _StopMedallion(
                  stop: stop,
                  size: current ? 40 : 32,
                  lit: reached,
                  current: current,
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast ? Colors.transparent : railBelow,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          stop.label,
                          style: AppTypography.display(
                            size: current ? 20 : 16,
                            height: 1.05,
                            color: reached ? a.text : a.textSecondary,
                          ),
                        ),
                      ),
                      Text(
                        trailing,
                        style: AppTypography.body(
                          size: 11,
                          weight: FontWeight.w700,
                          color: current ? AppRoles.reward : a.textFaint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stop.line,
                    style: AppTypography.body(
                      size: 12,
                      color: reached ? a.textSecondary : a.textFaint,
                    ),
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: 8),
                    AppProgressBar(
                      value: progress!,
                      color: AppRoles.reward,
                      height: 5,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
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
    light: AppRoles.reward,
    cta: l10n.commonContinue,
    sound: SetPieceSound.complete,
  );
}
