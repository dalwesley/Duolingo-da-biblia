import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/trail_repository.dart';
import '../models/difficulty.dart';
import '../services/analytics_service.dart';
import '../services/progress_service.dart';
import '../widgets/mode_page.dart';

/// Primeira escolha do modo de estudo na trilha. A tela é a mesma página
/// "Modo de estudo" do mapa e de Ajustes ([showModePage]).
class DifficultyPickerScreen {
  DifficultyPickerScreen._();

  /// Garante um modo na trilha. Se só um estiver liberado, aplica sem UI.
  /// Retorna `false` se o usuário fechou a página sem escolher.
  static Future<bool> ensureSelected(
    BuildContext context, {
    required String trailSlug,
  }) async {
    final progress = context.read<ProgressService>();
    final trail = await TrailRepository().getTrailBySlug(trailSlug);
    if (!context.mounted) return false;
    final slugs = trail?.missionSlugs ?? const [];

    if (progress.hasDifficultyForTrail(trailSlug)) return true;

    final unlocked = progress.unlockedDifficulties(trailSlug);
    if (unlocked.length <= 1) {
      final id = unlocked.isEmpty
          ? TrailDifficulty.semente.id
          : unlocked.first.id;
      await progress.setTrailDifficulty(trailSlug, id, missionSlugs: slugs);
      AnalyticsService.instance.logDifficultyPick(
        trailSlug: trailSlug,
        difficulty: id,
      );
      return true;
    }

    // Leitor que domina Observação: oferta de começar em Compreensão.
    final placement = progress.isPlacementOffer(trailSlug);
    if (placement) {
      AnalyticsService.instance.logModePlacement(
        trailSlug: trailSlug,
        outcome: 'shown',
      );
    }

    await showModePage(
      context,
      trailSlug: trailSlug,
      trailTitle: trail?.title ?? '',
      missionSlugs: slugs,
      placement: placement,
    );
    if (!context.mounted) return false;
    final picked = progress.storedDifficultyForTrail(trailSlug);
    if (placement && picked != null) {
      AnalyticsService.instance.logModePlacement(
        trailSlug: trailSlug,
        outcome: picked == TrailDifficulty.caminhada.id
            ? 'accepted'
            : 'declined',
      );
    }
    return progress.hasDifficultyForTrail(trailSlug);
  }
}
