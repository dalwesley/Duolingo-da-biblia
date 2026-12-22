import 'package:flutter/material.dart';

import '../data/trail_art.dart';
import '../l10n/app_language.dart';
import '../models/trail.dart';
import '../utils/trail_visuals.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'path_preview_sheet.dart';
import 'ui_primitives.dart';

/// Trilha que chegou depois da pessoa: uma folha só, com a mais recente em
/// destaque e as outras citadas. Devolve true para abrir o mapa de
/// `trails.first`.
///
/// [plusChip]: a trilha em destaque pede o Peregrino+ para esta pessoa.
Future<bool> showNewTrailSheet(
  BuildContext context, {
  required List<Trail> trails,
  required bool plusChip,
}) async {
  final l10n = context.l10n;
  final trail = trails.first;
  final others = trails.skip(1).map((t) => t.localizedTitle).toList();
  final scenes = trail.missionSlugs;
  final open = await showAppSheet<bool>(
    context,
    builder: (sheet) => PathPreviewSheet(
      title: trail.localizedTitle,
      description: trail.localizedDescription,
      art: TrailArt.ofScene(trail.slug, scenes.first) ?? trail.journey.art,
      eyebrow: l10n.newTrailEyebrow(trails.length),
      glyph: TrailVisuals.forCategory(trail.categoryId),
      chips: [
        trail.journey.label,
        l10n.newTrailScenes(scenes.length),
        if (plusChip) l10n.newTrailPlusChip,
      ],
      detail: others.isEmpty
          ? null
          : l10n.newTrailAlso(others.length, others.join(', ')),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CopperCta(
            label: l10n.newTrailOpen,
            leading: CinematicGlyph.path,
            expanded: true,
            onTap: () => Navigator.of(sheet).pop(true),
          ),
          Center(
            child: TextCta(
              label: l10n.commonNotNow,
              onTap: () => Navigator.of(sheet).pop(false),
            ),
          ),
        ],
      ),
    ),
  );
  return open ?? false;
}
