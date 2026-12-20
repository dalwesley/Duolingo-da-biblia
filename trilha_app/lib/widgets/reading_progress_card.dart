import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_language.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'cloud_mascot.dart';
import 'stway_brand.dart';

/// Um livro no mapa: a cor do gênero e, por capítulo, se já foi lido.
typedef MapBook = ({Color tone, List<bool> read});

/// Mapa da Bíblia capítulo a capítulo: um quadradinho por capítulo, aceso
/// na cor do gênero quando lido. Livros vizinhos alternam o tom do apagado,
/// para a divisa aparecer sem ocupar espaço.
class BibleChapterMap extends StatelessWidget {
  final List<MapBook> books;
  final double cell;
  final double gap;

  /// Cor dos capítulos ainda não lidos (a tinta fraca do look).
  final Color unread;

  const BibleChapterMap({
    super.key,
    required this.books,
    required this.unread,
    this.cell = 7,
    this.gap = 2,
  });

  int get _count => books.fold(0, (n, b) => n + b.read.length);

  /// Altura para [width], para o pai reservar o espaço.
  double heightFor(double width) {
    final cols = math.max(1, ((width + gap) / (cell + gap)).floor());
    final rows = (_count / cols).ceil();
    return rows == 0 ? 0 : rows * (cell + gap) - gap;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth.isFinite ? c.maxWidth : 300.0;
        return SizedBox(
          width: w,
          height: heightFor(w),
          child: CustomPaint(
            painter: _MapPainter(
              books: books,
              cell: cell,
              gap: gap,
              unread: unread,
            ),
          ),
        );
      },
    );
  }
}

class _MapPainter extends CustomPainter {
  final List<MapBook> books;
  final double cell;
  final double gap;
  final Color unread;

  _MapPainter({
    required this.books,
    required this.cell,
    required this.gap,
    required this.unread,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cols = math.max(1, ((size.width + gap) / (cell + gap)).floor());
    final radius = Radius.circular(math.min(2, cell / 3));
    final paint = Paint();
    final dimA = unread;
    final dimB = unread.withValues(alpha: unread.a * 0.6);
    var i = 0;
    for (var b = 0; b < books.length; b++) {
      final book = books[b];
      for (final read in book.read) {
        final x = (i % cols) * (cell + gap);
        final y = (i ~/ cols) * (cell + gap);
        paint.color = read ? book.tone : (b.isEven ? dimA : dimB);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y, cell, cell), radius),
          paint,
        );
        i++;
      }
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.books != books ||
      old.cell != cell ||
      old.gap != gap ||
      old.unread != unread;
}

/// Carta de progresso para Stories / WhatsApp (4:5): o plano, o dia, o
/// porquê e o mapa da Bíblia lida. Arte escura fixa, como as outras cartas.
class ReadingProgressCard extends StatelessWidget {
  /// Nome do plano; null = só a Bíblia lida (sem plano ativo).
  final String? planTitle;
  final String? dayLine;
  final double? planRatio;
  final String? motiveLabel;
  final Color accent;
  final List<MapBook> books;
  final int readChapters;
  final int totalChapters;

  const ReadingProgressCard({
    super.key,
    required this.planTitle,
    required this.dayLine,
    required this.planRatio,
    required this.motiveLabel,
    required this.accent,
    required this.books,
    required this.readChapters,
    required this.totalChapters,
  });

  static const size = Size(360, 450);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = AppearanceStyle.resolve(AppearanceMode.night);
    final pct = totalChapters == 0
        ? 0
        : (readChapters * 100 / totalChapters).floor();
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(AppColors.night, accent, 0.22)!,
              AppColors.night,
            ],
          ),
        ),
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CloudMascot(
                  face: CloudFace.feliz,
                  size: 34,
                  react: false,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    (planTitle == null
                            ? l10n.plansShareCardEyebrowBible
                            : l10n.plansShareCardEyebrowPlan)
                        .toUpperCase(),
                    style: AppTypography.label(size: 10, color: accent),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              planTitle ?? l10n.plansShareCardBibleTitle(pct),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.display(size: 26, color: a.text),
            ),
            if (dayLine != null) ...[
              const SizedBox(height: 6),
              Text(
                dayLine!,
                style: AppTypography.body(size: 13, color: a.textSecondary),
              ),
            ],
            if (planRatio != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.hair),
                child: LinearProgressIndicator(
                  value: planRatio!.clamp(0, 1),
                  minHeight: 6,
                  color: accent,
                  backgroundColor: a.progressTrack,
                ),
              ),
            ],
            if (motiveLabel != null) ...[
              const SizedBox(height: 14),
              Text(
                l10n.plansShareCardWhy(motiveLabel!),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  size: 13,
                  color: a.text,
                  weight: FontWeight.w700,
                ),
              ),
            ],
            const Spacer(),
            Text(
              l10n.plansShareCardMapLine(readChapters, totalChapters),
              style: AppTypography.label(
                size: 9,
                letterSpacing: 1.2,
                color: a.textFaint,
              ),
            ),
            const SizedBox(height: 8),
            BibleChapterMap(
              books: books,
              cell: 5,
              gap: 1.6,
              unread: Colors.white.withValues(alpha: 0.10),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const StwayWordmark(fontSize: 14, letterSpacing: 3),
                const Spacer(),
                Text(
                  'stway.com.br',
                  style: AppTypography.body(size: 11, color: a.textFaint),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Monta a carta fora da tela, captura e compartilha com [text]. Sem
/// captura (falhou), vai só o texto.
Future<void> shareReadingProgressCard(
  BuildContext context, {
  required ReadingProgressCard card,
  required String text,
}) async {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  final key = GlobalKey();
  OverlayEntry? entry;
  if (overlay != null) {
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
            '${Directory.systemTemp.path}/stway_leitura_'
            '${DateTime.now().millisecondsSinceEpoch}.png';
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
