import 'package:flutter/material.dart';
import '../data/trail_art.dart';
import '../l10n/app_language.dart';
import '../models/trail.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'path_preview_sheet.dart';
import 'ui_primitives.dart';

/// O que a pessoa escolheu na folha de uma trilha por vez.
enum OneTrailChoice { keepWalking, plus, leave }

/// Sem o Peregrino+, uma trilha por vez: [target] só começa quando
/// [walking] terminar ou a pessoa sair dela (o que apaga o progresso).
Future<OneTrailChoice?> showOneTrailSheet(
  BuildContext context, {
  required Trail walking,
  required Trail target,
}) {
  final l10n = context.l10n;
  return showAppSheet<OneTrailChoice>(
    context,
    builder: (sheet) => PathPreviewSheet(
      title: l10n.oneTrailTitle,
      description: l10n.oneTrailBody(
        walking.localizedTitle,
        target.localizedTitle,
      ),
      detail: l10n.oneTrailPlusLine,
      art: TrailArt.of(walking.slug),
      eyebrow: l10n.oneTrailEyebrow,
      glyph: CinematicGlyph.path,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CopperCta(
            label: l10n.oneTrailKeep(walking.localizedTitle),
            leading: CinematicGlyph.path,
            expanded: true,
            onTap: () => Navigator.of(sheet).pop(OneTrailChoice.keepWalking),
          ),
          Center(
            child: TextCta(
              label: l10n.plusLockedSheetCta,
              leading: CinematicGlyph.plus,
              onTap: () => Navigator.of(sheet).pop(OneTrailChoice.plus),
            ),
          ),
          Center(
            child: TextCta(
              label: l10n.oneTrailLeave(walking.localizedTitle),
              danger: true,
              onTap: () => Navigator.of(sheet).pop(OneTrailChoice.leave),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Escolha na folha do Panorama que virou Peregrino+.
enum PanoramaMoveChoice { free, plus }

/// Quem estava no meio de [plusTrail] (Panorama) sem o Peregrino+: o
/// progresso fica guardado; de graça, segue por [freeTrail] (capítulo a
/// capítulo). O caminho grátis vem primeiro.
Future<PanoramaMoveChoice?> showPanoramaMoveSheet(
  BuildContext context, {
  required Trail plusTrail,
  required Trail freeTrail,
}) {
  final l10n = context.l10n;
  return showAppSheet<PanoramaMoveChoice>(
    context,
    builder: (sheet) => PathPreviewSheet(
      title: l10n.panoramaMoveTitle,
      description: l10n.panoramaMoveBody(
        plusTrail.localizedTitle,
        freeTrail.localizedTitle,
      ),
      art: TrailArt.of(freeTrail.slug) ?? TrailArt.of(plusTrail.slug),
      eyebrow: l10n.panoramaMoveEyebrow,
      glyph: CinematicGlyph.book,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CopperCta(
            label: l10n.panoramaMoveFree(freeTrail.localizedTitle),
            expanded: true,
            onTap: () => Navigator.of(sheet).pop(PanoramaMoveChoice.free),
          ),
          Center(
            child: TextCta(
              label: l10n.panoramaMovePlus(plusTrail.localizedTitle),
              onTap: () => Navigator.of(sheet).pop(PanoramaMoveChoice.plus),
            ),
          ),
        ],
      ),
    ),
  );
}
