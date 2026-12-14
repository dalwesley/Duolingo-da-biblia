import 'package:flutter/material.dart';
import '../l10n/app_language.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'ui_primitives.dart';

/// Grade de capítulos — 6 colunas, lido em teal cheio (concluído).
class BibleChapterGrid extends StatelessWidget {
  final int count;
  final bool Function(int chapter) isRead;
  final ValueChanged<int> onPick;

  const BibleChapterGrid({
    super.key,
    required this.count,
    required this.isRead,
    required this.onPick,
  });

  static const columns = 6;
  static const gap = 8.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: List.generate(count, (i) {
            final chapter = i + 1;
            return _ChapterDot(
              chapter: chapter,
              size: size,
              read: isRead(chapter),
              onTap: () {
                ActHaptics.tap();
                onPick(chapter);
              },
            );
          }),
        );
      },
    );
  }
}

class _ChapterDot extends StatelessWidget {
  final int chapter;
  final double size;
  final bool read;
  final VoidCallback onTap;

  const _ChapterDot({
    required this.chapter,
    required this.size,
    required this.read,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final label = '$chapter';
    final fontSize = label.length > 2 ? 13.0 : 15.0;

    return Semantics(
      button: true,
      label: read
          ? context.l10n.bibleChapterReadSemantics(chapter)
          : context.l10n.bibleChapterLabel(chapter),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.scene),
          ),
          splashColor: read
              ? AppColors.night.withValues(alpha: 0.12)
              : a.divider,
          child: Ink(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: read ? AppRoles.success : a.cardFillSoft,
              borderRadius: BorderRadius.circular(AppRadii.scene),
              border: read
                  ? null
                  : Border.all(
                      color: a.cardBorder,
                      width: AppMetrics.cardBorderWidth,
                    ),
            ),
            child: Center(
              child: Text(
                label,
                style:
                    AppTypography.title(
                      size: fontSize,
                      exact: true,
                      color: read ? AppColors.night : a.text,
                    ).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      height: 1,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
