import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/trail_art.dart';
import '../l10n/app_language.dart';
import '../services/analytics_service.dart';
import '../services/progress_service.dart';
import '../utils/appearance.dart';
import 'app_sheet.dart';
import 'cloud_mascot.dart';
import 'postcard.dart';
import 'ui_primitives.dart';

/// Folha de volta ao app: uma cena ficou no meio. O Anan lembra onde
/// parou e chama de volta para a mesma pergunta (o ponto de parada guarda
/// perguntas, lâmpadas e acertos).
Future<void> showPausedSceneSheet(
  BuildContext context, {
  required String missionSlug,
  String? trailSlug,
  required String sceneTitle,
  required String trailTitle,
  required int act,
  required int total,
  required VoidCallback onContinue,
}) {
  AnalyticsService.instance.logEvent('paused_scene_nudge', {
    'mission': missionSlug,
    'act': act,
  });
  return showAppSheet<void>(
    context,
    isDismissible: true,
    builder: (_) => _PausedSceneSheet(
      missionSlug: missionSlug,
      trailSlug: trailSlug,
      sceneTitle: sceneTitle,
      trailTitle: trailTitle,
      act: act,
      total: total,
      onContinue: onContinue,
    ),
  );
}

class _PausedSceneSheet extends StatelessWidget {
  final String missionSlug;
  final String? trailSlug;
  final String sceneTitle;
  final String trailTitle;
  final int act;
  final int total;
  final VoidCallback onContinue;

  const _PausedSceneSheet({
    required this.missionSlug,
    this.trailSlug,
    required this.sceneTitle,
    required this.trailTitle,
    required this.act,
    required this.total,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final art = TrailArt.ofScene(trailSlug ?? '', missionSlug);
    return AppSheetPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (art != null) ...[
            _SceneArtTop(
              art: art,
              veiled: !context.read<ProgressService>().sceneRevealed(
                missionSlug,
              ),
            ),
            const SizedBox(height: 22),
          ],
          AppSheetHeader(
            face: CloudFace.triste,
            cloud: art == null,
            eyebrow: l10n.pausedSceneEyebrow,
            title: sceneTitle,
            subtitle: trailTitle.isEmpty
                ? l10n.pausedSceneBody(act, total)
                : l10n.pausedSceneBodyTrail(act, total, trailTitle),
            center: true,
          ),
          const SizedBox(height: 20),
          CopperCta(
            label: l10n.pausedSceneCta,
            onTap: () {
              AnalyticsService.instance.logEvent('paused_scene_resume', {
                'mission': missionSlug,
                'source': 'sheet',
              });
              Navigator.of(context).pop();
              onContinue();
            },
          ),
          const SizedBox(height: 8),
          TextCta(
            label: l10n.commonNotNow,
            color: a.textFaint,
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// Pintura da cena no topo da folha, com o Anan pousado na borda de baixo.
/// Cena ainda não revelada leva o véu leve do herói da Hoje (cor e forma,
/// sem detalhe): a revelação nítida fica para o fim da cena.
class _SceneArtTop extends StatelessWidget {
  final String art;
  final bool veiled;

  const _SceneArtTop({required this.art, required this.veiled});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final height = (MediaQuery.sizeOf(context).height * 0.22).clamp(
      150.0,
      200.0,
    );
    final image = Image.asset(
      art,
      fit: BoxFit.cover,
      alignment: const Alignment(0, -0.15),
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      cacheWidth: veiled ? sceneTeaseDecodeWidth : null,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return SizedBox(
      height: height + 26,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: height,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (veiled)
                    ColorFiltered(colorFilter: sceneTeaseFilter, child: image)
                  else
                    image,
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.45, 1],
                        colors: [
                          a.cardFill.withValues(alpha: 0),
                          a.cardFill.withValues(alpha: 0.85),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Center(child: CloudMascot(face: CloudFace.triste, size: 76)),
          ),
        ],
      ),
    );
  }
}
