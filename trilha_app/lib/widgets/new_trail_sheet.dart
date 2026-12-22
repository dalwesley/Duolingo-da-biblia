import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/trail_art.dart';
import '../l10n/app_language.dart';
import '../models/trail.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/plus_access.dart';
import '../utils/trail_visuals.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'path_card.dart';
import 'path_preview_sheet.dart';
import 'ui_primitives.dart';

/// Trilhas que chegaram depois da pessoa. Uma só: a folha de prévia, com a
/// pintura e a descrição inteira. Mais de uma: os cards do Explorar em
/// lista, um por trilha. Devolve a trilha escolhida, ou null.
Future<Trail?> showNewTrailSheet(
  BuildContext context, {
  required List<Trail> trails,
}) {
  if (trails.length == 1) return _showSingle(context, trails.single);
  return showAppSheet<Trail>(
    context,
    builder: (sheet) => _NewTrailsList(trails: trails),
  );
}

Future<Trail?> _showSingle(BuildContext context, Trail trail) async {
  final l10n = context.l10n;
  final scenes = trail.missionSlugs;
  final plusChip =
      !context.read<SubscriptionService>().plusFeaturesOpen &&
      PlusAccess.trailIsPlus(trail);
  final open = await showAppSheet<bool>(
    context,
    builder: (sheet) => PathPreviewSheet(
      title: trail.localizedTitle,
      description: trail.localizedDescription,
      art: TrailArt.ofScene(trail.slug, scenes.first) ?? trail.journey.art,
      eyebrow: l10n.newTrailEyebrow(1),
      glyph: TrailVisuals.forCategory(trail.categoryId),
      chips: [
        trail.journey.label,
        l10n.newTrailScenes(scenes.length),
        if (plusChip) l10n.newTrailPlusChip,
      ],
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
  return open == true ? trail : null;
}

/// Várias de uma vez: o mesmo card de caminho da aba Explorar, com
/// "N cenas" no lugar do progresso. Tocar abre o mapa daquela trilha.
class _NewTrailsList extends StatelessWidget {
  final List<Trail> trails;

  const _NewTrailsList({required this.trails});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = Appearance.of(context);
    return AppSheetPanel(
      scrollable: true,
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.lg,
        AppSpace.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionLabel(
            l10n.newTrailEyebrow(trails.length),
            color: a.textSecondary,
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            l10n.newTrailsPick,
            style: AppTypography.display(size: 26, color: a.text, height: 1.1),
          ),
          const SizedBox(height: AppSpace.lg),
          for (var i = 0; i < trails.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpace.md),
            _card(context, trails[i]),
          ],
          const SizedBox(height: AppSpace.sm),
          Center(
            child: TextCta(
              label: l10n.commonNotNow,
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, Trail trail) {
    final scenes = trail.missionSlugs;
    final journey = trail.journey;
    return PathCard(
      sky: journey.realm,
      art: scenes.isEmpty
          ? journey.art
          : TrailArt.ofScene(trail.slug, scenes.first) ?? journey.art,
      glyph: TrailVisuals.forCategory(trail.categoryId),
      title: trail.localizedTitle,
      subtitle: trail.localizedDescription,
      trailCount: scenes.length,
      completedCount: 0,
      countLabel: context.l10n.newTrailScenes(scenes.length),
      locked: false,
      plus: PlusAccess.trailIsPlus(trail),
      featured: false,
      animate: false,
      onTap: () => Navigator.of(context).pop(trail),
    );
  }
}
