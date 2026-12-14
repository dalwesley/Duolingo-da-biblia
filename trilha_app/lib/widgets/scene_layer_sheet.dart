import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../models/difficulty.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/difficulty_visuals.dart';
import 'act_feel.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'ui_primitives.dart';

/// Folha das leituras de uma cena já feita: as três camadas do mesmo texto,
/// a próxima aberta já escolhida. "Descer" joga só esta cena na camada —
/// o modo da trilha não muda.
Future<void> showSceneLayerSheet(
  BuildContext context, {
  required String trailSlug,
  required String missionSlug,
  required String sceneTitle,
  required String eyebrow,
  bool travessia = false,
}) {
  ActHaptics.tap();
  return showAppSheet<void>(
    context,
    builder: (sheetContext) => _SceneLayerSheet(
      trailSlug: trailSlug,
      missionSlug: missionSlug,
      sceneTitle: sceneTitle,
      eyebrow: eyebrow,
      travessia: travessia,
      onPlay: (d) {
        final progress = sheetContext.read<ProgressService>();
        final trailMode = progress.difficultyForTrail(trailSlug);
        progress.pickSceneLayer(missionSlug, d.id == trailMode ? null : d.id);
        final nav = Navigator.of(context);
        Navigator.of(sheetContext).pop();
        nav.pushNamed('/lesson', arguments: missionSlug);
      },
    ),
  );
}

class _SceneLayerSheet extends StatefulWidget {
  final String trailSlug;
  final String missionSlug;
  final String sceneTitle;
  final String eyebrow;

  /// Travessia tem 8 perguntas: o teto de passos é outro.
  final bool travessia;
  final ValueChanged<TrailDifficulty> onPlay;

  const _SceneLayerSheet({
    required this.trailSlug,
    required this.missionSlug,
    required this.sceneTitle,
    required this.eyebrow,
    this.travessia = false,
    required this.onPlay,
  });

  @override
  State<_SceneLayerSheet> createState() => _SceneLayerSheetState();
}

class _SceneLayerSheetState extends State<_SceneLayerSheet> {
  TrailDifficulty? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = Appearance.of(context);
    final progress = context.watch<ProgressService>();
    final done = progress.layersForScene(widget.trailSlug, widget.missionSlug);
    bool open(TrailDifficulty d) =>
        progress.isSceneLayerOpen(widget.trailSlug, widget.missionSlug, d);
    final selected =
        _selected ??
        progress.nextSceneLayer(widget.trailSlug, widget.missionSlug) ??
        TrailDifficulty.values.lastWhere(
          (d) => done.contains(d.id),
          orElse: () => TrailDifficulty.semente,
        );
    final accent = DifficultyVisuals.accentFor(selected);
    final selectedDone = done.contains(selected.id);

    return AppSheetPanel(
      tint: accent,
      background: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: accent),
        duration: AppMotion.slow,
        curve: AppMotion.enter,
        builder: (context, c, _) => DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -1.1),
              radius: 1.3,
              colors: [
                (c ?? accent).withValues(alpha: 0.22),
                (c ?? accent).withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${widget.eyebrow} · ${l10n.layerSheetEyebrow}'.toUpperCase(),
            style: AppTypography.label(
              size: 10,
              letterSpacing: 1.6,
              color: a.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.sceneTitle,
            style: AppTypography.display(size: 22, height: 1.1, color: a.text),
          ),
          const SizedBox(height: AppSpace.lg),
          for (final d in TrailDifficulty.values)
            _LayerRow(
              difficulty: d,
              done: done.contains(d.id),
              open: open(d),
              selected: d == selected,
              isLast: d == TrailDifficulty.values.last,
              worth: progress.sceneWorth(
                widget.trailSlug,
                widget.missionSlug,
                d.id,
                travessia: widget.travessia,
              ),
              earned: progress.sceneEarned(widget.missionSlug, d.id),
              onTap: open(d)
                  ? () {
                      ActHaptics.tap();
                      setState(() => _selected = d);
                    }
                  : null,
            ),
          const SizedBox(height: AppSpace.lg),
          CopperCta(
            label: selectedDone
                ? l10n.layerReplay(selected.labelPt)
                : l10n.layerDescend(selected.labelPt),
            expanded: true,
            onTap: open(selected) ? () => widget.onPlay(selected) : null,
          ),
        ],
      ),
    );
  }
}

class _LayerRow extends StatelessWidget {
  final TrailDifficulty difficulty;
  final bool done;
  final bool open;
  final bool selected;
  final bool isLast;
  final VoidCallback? onTap;

  /// Teto real de passos agora (replay 35%, meta do dia).
  final int worth;

  /// Passos já ganhos nesta camada, se houver registro.
  final int? earned;

  const _LayerRow({
    required this.difficulty,
    required this.done,
    required this.open,
    required this.selected,
    required this.isLast,
    required this.onTap,
    required this.worth,
    this.earned,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = Appearance.of(context);
    final d = difficulty;
    final accent = DifficultyVisuals.accentFor(d);
    final onSky = DifficultyVisuals.onSky(accent);
    final locked = !open;
    final status = done
        ? l10n.layerDone
        : locked
        ? l10n.layerLockedAfter(d.previous?.labelPt ?? '')
        : l10n.layerOpen;

    final node = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done
            ? accent
            : Color.lerp(AppColors.night, accent, locked ? 0.06 : 0.22),
        border: Border.all(
          color: locked
              ? AppRoles.chrome.withValues(alpha: 0.25)
              : accent.withValues(alpha: 0.9),
          width: 1.4,
        ),
      ),
      alignment: Alignment.center,
      child: CinematicIcon(
        glyph: done
            ? CinematicGlyph.check
            : locked
            ? CinematicGlyph.lock
            : DifficultyVisuals.glyphFor(d),
        size: 16,
        accent: done
            ? DifficultyVisuals.inkOn(d)
            : locked
            ? a.textFaint
            : onSky,
        framed: false,
      ),
    );

    // Marca de escolha à direita: anel vazio / anel cheio. Diz "toque aqui".
    final radio = AnimatedContainer(
      duration: AppMotion.standard,
      curve: AppMotion.enter,
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? accent : AppRoles.chrome.withValues(alpha: 0.4),
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: AnimatedScale(
        scale: selected ? 1 : 0,
        duration: AppMotion.standard,
        curve: AppMotion.enter,
        child: Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
        ),
      ),
    );

    // Quanto a cena vale neste modo (teto do modelo de passos); ↻ = refazer.
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.scene),
        color: AppRoles.reward.withValues(alpha: 0.14),
        border: Border.all(color: AppRoles.reward.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (done) ...[
            const Icon(Icons.replay_rounded, size: 13, color: AppRoles.reward),
            const SizedBox(width: 3),
          ],
          Text(
            done ? l10n.layerReplaySteps(worth) : l10n.layerWorthSteps(worth),
            maxLines: 1,
            softWrap: false,
            style: AppTypography.title(size: 12, color: AppRoles.reward),
          ),
        ],
      ),
    );

    final tile = AnimatedContainer(
      duration: AppMotion.standard,
      curve: AppMotion.enter,
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        color: selected
            ? accent.withValues(alpha: 0.16)
            : AppRoles.chrome.withValues(alpha: locked ? 0.03 : 0.07),
        border: Border.all(
          color: selected
              ? accent.withValues(alpha: 0.9)
              : AppRoles.chrome.withValues(alpha: locked ? 0.08 : 0.18),
          width: selected ? 1.6 : 1,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.25),
                  blurRadius: 18,
                  spreadRadius: -6,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              node,
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Linha 1: nome do modo, inteiro.
                    Text(
                      d.labelPt,
                      maxLines: 1,
                      overflow: TextOverflow.visible,
                      softWrap: false,
                      style: AppTypography.title(
                        size: 16,
                        color: locked ? a.textSecondary : a.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Linha 2: o que o modo pergunta + estado, sem corte.
                    Text(
                      '${d.taglinePt} · $status',
                      style: AppTypography.body(
                        size: 12.5,
                        height: 1.3,
                        color: locked ? a.textFaint : a.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Linha 3: quanto a cena vale neste modo.
                    Opacity(opacity: locked ? 0.45 : 1, child: pill),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: locked ? const SizedBox(width: 22) : radio,
              ),
            ],
          ),
          AnimatedSize(
            duration: AppMotion.gentle,
            curve: AppMotion.enter,
            alignment: Alignment.topCenter,
            child: selected
                ? Padding(
                    padding: const EdgeInsets.only(top: 10, left: 46),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '“${d.examplePt}”',
                          style: AppTypography.body(
                            size: 13.5,
                            height: 1.35,
                            color: a.text,
                          ).copyWith(fontStyle: FontStyle.italic),
                        ),
                        if (earned case final e? when e > 0) ...[
                          const SizedBox(height: 6),
                          Text(
                            l10n.layerEarnedSteps(e),
                            style: AppTypography.body(
                              size: 12.5,
                              color: AppRoles.reward,
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpace.sm),
      child: Semantics(
        button: open,
        selected: selected,
        child: Opacity(
          opacity: locked ? 0.6 : 1,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              onTap: onTap,
              child: tile,
            ),
          ),
        ),
      ),
    );
  }
}
