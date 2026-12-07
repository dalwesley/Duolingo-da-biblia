import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_language.dart';
import '../services/fornalha_service.dart';
import '../theme/app_theme.dart';
import 'esh_mascot.dart';
import 'fornalha_flames.dart';
import 'furnace_painter.dart';
import 'stway_brand.dart';

/// Story da Fornalha (9:16): o Esh, o placar em chamas e o desafio para
/// quem recebe. A imagem não entrega nenhuma resposta.
class FornalhaShareCard extends StatelessWidget {
  const FornalhaShareCard({
    super.key,
    required this.result,
    required this.dateLabel,
    required this.hot,
    required this.players,
  });

  /// Tamanho lógico; a captura sai em 3× (1080×1920).
  static const size = Size(360, 640);

  final FornalhaResult result;

  /// Ex.: "2 DEZ".
  final String dateLabel;
  final bool hot;
  final int players;

  static const _coal = Color(0xFF0B0605);
  static const _ash = Color(0xFFBFAAA0);

  static String bragFor(BuildContext context, FornalhaResult r) {
    final l10n = context.l10n;
    if (r.score == r.total) return l10n.fornalhaShareBragPerfect;
    if (r.score * 2 > r.total) return l10n.fornalhaShareBragGood;
    return l10n.fornalhaShareBragLow;
  }

  static String dareFor(BuildContext context, FornalhaResult r) {
    final l10n = context.l10n;
    if (r.score == r.total) return l10n.fornalhaShareDarePerfect;
    if (r.score * 2 > r.total) return l10n.fornalhaShareDareGood;
    return l10n.fornalhaShareDareLow;
  }

  /// Texto que acompanha a imagem: placar, provocação pelo placar, onde
  /// as regras do dia, o domingo mais quente e o link.
  static String shareText(
    BuildContext context, {
    required FornalhaResult result,
    required String date,
    required bool hot,
    required String url,
  }) {
    final l10n = context.l10n;
    final r = result;
    return [
      l10n.fornalhaShareHeader(date),
      '${r.emojiGrid}  ${r.score}/${r.total}',
      '',
      bragFor(context, r),
      '${l10n.fornalhaShareHeat} ${dareFor(context, r)}',
      '',
      l10n.fornalhaShareDays,
      l10n.fornalhaShareQuestions(r.total),
      l10n.fornalhaShareOneShot,
      l10n.fornalhaShareCloses,
      '',
      hot ? l10n.fornalhaShareWeekHot : l10n.fornalhaShareWeek,
      '',
      '👉 $url',
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = result;
    final accent = hot ? const Color(0xFF9CC4FF) : const Color(0xFFFF7A2F);
    final deep = hot ? const Color(0xFF0C1A40) : const Color(0xFF2A0D04);
    final good = r.score * 2 > r.total;
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_coal, _coal, deep],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
          // Calor atrás do Esh.
          Positioned(
            top: 70,
            left: 0,
            right: 0,
            height: 300,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    accent.withValues(alpha: 0.32),
                    accent.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          // Boca da fornalha no pé.
          Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              height: size.height * 0.24,
              width: size.width,
              child: CustomPaint(
                painter: FurnacePainter(
                  const AlwaysStoppedAnimation(0.35),
                  intensity: 1,
                  hot: hot,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const StwayLogo(size: 24),
                    const SizedBox(width: 8),
                    const StwayWordmark(
                      fontSize: 13,
                      letterSpacing: 2.2,
                      letterColor: Colors.white,
                    ),
                    const Spacer(),
                    _Chip(
                      label: hot
                          ? l10n.fornalhaStoryKickerHot(dateLabel)
                          : l10n.fornalhaStoryKicker(dateLabel),
                      color: accent,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Center(
                  child: EshMascot(
                    face: good ? EshFace.feliz : EshFace.sorriso,
                    flame: hot ? EshFlame.azul : EshFlame.vermelho,
                    size: 150,
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${r.score}',
                          style: AppTypography.display(
                            size: 92,
                            height: 1,
                            color: Colors.white,
                          ),
                        ),
                        TextSpan(
                          text: '/${r.total}',
                          style: AppTypography.display(
                            size: 44,
                            height: 1,
                            color: _ash,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: FornalhaFlames(
                    grid: r.grid,
                    hot: hot,
                    size: r.total > 5 ? 34 : 42,
                    gap: 10,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  bragFor(context, r),
                  textAlign: TextAlign.center,
                  style: AppTypography.display(
                    size: 26,
                    height: 1.15,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  decoration: BoxDecoration(
                    color: _coal.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: accent.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.fornalhaShareHeat,
                        textAlign: TextAlign.center,
                        style: AppTypography.title(
                          size: 19,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dareFor(context, r),
                        textAlign: TextAlign.center,
                        style: AppTypography.body(
                          size: 15,
                          weight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.fornalhaCardRule(r.total),
                        textAlign: TextAlign.center,
                        style: AppTypography.body(
                          size: 13,
                          height: 1.35,
                          color: _ash,
                        ),
                      ),
                      if (players > 1) ...[
                        const SizedBox(height: 8),
                        Text(
                          l10n.fornalhaCardPlayers(players),
                          textAlign: TextAlign.center,
                          style: AppTypography.body(
                            size: 13,
                            weight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: AppRoles.reward,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      l10n.fornalhaCardCta,
                      style: AppTypography.cta(color: AppColors.inkOnAccent),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: AppTypography.label(size: 10, letterSpacing: 1.4, color: color),
      ),
    );
  }
}

/// Monta o story fora da tela, captura em 1080×1920 e compartilha com o
/// texto. Sem captura (falhou), vai só o texto.
Future<void> shareFornalhaCard(
  BuildContext context, {
  required FornalhaResult result,
  required String dateLabel,
  required bool hot,
  required int players,
  required String text,
}) async {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  final flame = hot ? EshFlame.azul : EshFlame.vermelho;
  final face = result.score * 2 > result.total
      ? EshFace.feliz
      : EshFace.sorriso;
  for (final image in [
    AssetImage(EshMascot.asset(face, flame)),
    const AssetImage('assets/icon/app_icon.png'),
  ]) {
    if (!context.mounted) return;
    try {
      await precacheImage(image, context);
    } catch (_) {}
  }
  if (!context.mounted) return;
  final key = GlobalKey();
  OverlayEntry? entry;
  if (overlay != null) {
    final card = FornalhaShareCard(
      result: result,
      dateLabel: dateLabel,
      hot: hot,
      players: players,
    );
    entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -4000,
        top: 0,
        // Sem Material acima, o Text herda o estilo de erro (sublinhado).
        child: Material(
          type: MaterialType.transparency,
          child: RepaintBoundary(key: key, child: card),
        ),
      ),
    );
    overlay.insert(entry);
  }
  XFile? file;
  try {
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary != null) {
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes != null) {
        final path =
            '${Directory.systemTemp.path}/stway_fornalha_${result.grid}.png';
        await File(path).writeAsBytes(bytes.buffer.asUint8List());
        file = XFile(path, mimeType: 'image/png');
      }
    }
  } catch (_) {
    file = null;
  } finally {
    entry?.remove();
  }
  await SharePlus.instance.share(
    ShareParams(text: text, files: file == null ? null : [file]),
  );
}
