import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/chapter_art.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import 'postcard.dart';

/// Miniatura de um dia de leitura: a pintura do capítulo. Pintura de cena é
/// postal — velada (mancha de cor) até a pessoa fazer a cena; pintura do
/// livro fica sempre à mostra. Sem pintura nenhuma, o número do dia no
/// quadrado da cor do plano. O "Dia N" de quem usa fica no texto ao lado:
/// selo sobre a pintura, no canto arredondado, ficava cortado.
class ChapterArtThumb extends StatelessWidget {
  final ChapterArtHit? art;
  final int? day;
  final Color tone;
  final double size;

  /// Dia travado (fora da amostra grátis): a pintura apaga um pouco.
  final bool dimmed;

  const ChapterArtThumb({
    super.key,
    required this.art,
    required this.tone,
    this.day,
    this.size = 52,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final hit = art;
    final scene = hit?.scene;
    final revealed = context.select(
      (ProgressService p) => scene == null || p.sceneRevealed(scene),
    );
    final veiled = scene != null && !revealed;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final radius = BorderRadius.circular(AppRadii.scene);

    Widget numberText(double fontSize, Color color) => Text(
      '$day',
      style: AppTypography.body(
        size: fontSize,
        weight: FontWeight.w800,
        color: color,
      ),
    );

    if (hit == null) {
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tone.withValues(alpha: 0.16),
          borderRadius: radius,
          border: Border.all(color: tone.withValues(alpha: 0.55)),
        ),
        child: day == null ? null : numberText(14, tone),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Opacity(
              opacity: dimmed ? 0.45 : 1,
              child: SceneArtImage(
                hit.path,
                veiled: veiled,
                cacheWidth: veiled ? null : (size * dpr).round(),
                errorBuilder: (_, _, _) =>
                    ColoredBox(color: tone.withValues(alpha: 0.2)),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: tone.withValues(alpha: 0.55)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
