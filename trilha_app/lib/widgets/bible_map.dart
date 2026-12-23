import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/bible_canonical_groups.dart';
import '../l10n/app_language.dart';
import '../screens/bible_reader_screen.dart';
import '../services/bible_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'profile_section.dart';
import 'reading_progress_card.dart';
import 'ui_primitives.dart';

/// Capítulos lidos por livro, na ordem do cânon: o que o mapa pinta.
List<MapBook> bibleMapBooks(List<BibleBook> books, Set<String> readKeys) => [
  for (var i = 0; i < books.length; i++)
    (
      tone: BibleCanonicalGroups.toneOf(i) ?? AppRoles.navBible,
      read: [
        for (var c = 1; c <= books[i].chapters.length; c++)
          readKeys.contains(
            ProgressService.bibleChapterKey(books[i].abbrev, c),
          ),
      ],
    ),
];

/// Aba "Lidos" da Bíblia: cada capítulo lido no app, em plano ou não.
class BibleMapPane extends StatelessWidget {
  final List<BibleBook> books;

  const BibleMapPane({super.key, required this.books});

  @override
  Widget build(BuildContext context) {
    final readKeys = context.watch<ProgressService>().readBibleChapters.toSet();
    return _MapBody(books: books, mapBooks: bibleMapBooks(books, readKeys));
  }
}

class _MapBody extends StatelessWidget {
  final List<BibleBook> books;
  final List<MapBook> mapBooks;

  const _MapBody({required this.books, required this.mapBooks});

  /// Livro começado mais perto do fim: o próximo marco.
  ({int book, int left, int nextChapter})? _nextMilestone() {
    ({int book, int left, int nextChapter})? best;
    for (var i = 0; i < mapBooks.length; i++) {
      final read = mapBooks[i].read;
      final done = read.where((r) => r).length;
      if (done == 0 || done == read.length) continue;
      final left = read.length - done;
      if (best == null || left < best.left) {
        best = (book: i, left: left, nextChapter: read.indexOf(false) + 1);
      }
    }
    return best;
  }

  Future<void> _openGroup(BuildContext context, BibleCanonGroup g) {
    return showAppSheet<void>(
      context,
      builder: (sheet) => _GroupSheet(
        group: g,
        books: books,
        mapBooks: mapBooks,
        onBook: (i, chapter) {
          Navigator.of(sheet).pop();
          BibleReaderScreen.open(context, '${books[i].name} $chapter');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final total = mapBooks.fold<int>(0, (n, b) => n + b.read.length);
    final read = mapBooks.fold<int>(
      0,
      (n, b) => n + b.read.where((r) => r).length,
    );
    final pct = total == 0 ? 0.0 : read * 100 / total;
    final next = _nextMilestone();
    final unread = a.onDark
        ? Colors.white.withValues(alpha: 0.09)
        : a.text.withValues(alpha: 0.08);

    return ProfileSection(
      accent: a.place,
      glyph: CinematicGlyph.library,
      title: l10n.plansMapTitle,
      caption: l10n.plansMapCaption,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                pct > 0 && pct < 1 ? '<1%' : '${pct.floor()}%',
                style: AppTypography.display(size: 40, color: a.text),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    l10n.plansMapCount(read, total),
                    style: AppTypography.body(size: 13, color: a.textSecondary),
                  ),
                ),
              ),
            ],
          ),
          if (read == 0) ...[
            const SizedBox(height: AppSpace.sm),
            Text(
              l10n.plansMapEmpty,
              style: AppTypography.body(size: 13, color: a.textSecondary),
            ),
          ],
          if (next != null) ...[
            const SizedBox(height: AppSpace.sm),
            InkWell(
              borderRadius: BorderRadius.circular(AppRadii.sm),
              onTap: () => BibleReaderScreen.open(
                context,
                '${books[next.book].name} ${next.nextChapter}',
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpace.md),
                decoration: BoxDecoration(
                  color: a.insetFill,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  border: Border.all(color: a.insetBorder),
                ),
                child: Row(
                  children: [
                    CinematicIcon(
                      glyph: CinematicGlyph.target,
                      size: 30,
                      accent: mapBooks[next.book].tone,
                      glowing: false,
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Text(
                        l10n.plansNextMilestone(
                          next.left,
                          books[next.book].name,
                        ),
                        style: AppTypography.body(
                          size: 13,
                          weight: FontWeight.w700,
                          color: a.text,
                        ),
                      ),
                    ),
                    ListChevron(color: a.textFaint),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpace.lg),
          for (final g in BibleCanonicalGroups.groups)
            if (g.endIndex < mapBooks.length) ...[
              InkWell(
                onTap: () => _openGroup(context, g),
                borderRadius: BorderRadius.circular(AppRadii.xs),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              g.title,
                              style: AppTypography.body(
                                size: 12,
                                weight: FontWeight.w800,
                                color: a.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            () {
                              final slice = mapBooks.sublist(
                                g.startIndex,
                                g.endIndex + 1,
                              );
                              final r = slice.fold<int>(
                                0,
                                (n, b) => n + b.read.where((x) => x).length,
                              );
                              final t = slice.fold<int>(
                                0,
                                (n, b) => n + b.read.length,
                              );
                              return '$r/$t';
                            }(),
                            style: AppTypography.body(
                              size: 11,
                              weight: FontWeight.w700,
                              color: a.textFaint,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      BibleChapterMap(
                        books: mapBooks.sublist(g.startIndex, g.endIndex + 1),
                        unread: unread,
                      ),
                    ],
                  ),
                ),
              ),
            ],
        ],
      ),
    );
  }
}

class _GroupSheet extends StatelessWidget {
  final BibleCanonGroup group;
  final List<BibleBook> books;
  final List<MapBook> mapBooks;
  final void Function(int book, int chapter) onBook;

  const _GroupSheet({
    required this.group,
    required this.books,
    required this.mapBooks,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return AppSheetPanel(
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSheetHeader(title: group.title, subtitle: group.blurb),
          const SizedBox(height: AppSpace.md),
          for (var i = group.startIndex; i <= group.endIndex; i++)
            if (i < mapBooks.length)
              InkWell(
                onTap: () {
                  final next = mapBooks[i].read.indexOf(false);
                  onBook(i, next < 0 ? 1 : next + 1);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 110,
                        child: Text(
                          books[i].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.title(size: 14, color: a.text),
                        ),
                      ),
                      Expanded(
                        child: AppProgressBar(
                          value: mapBooks[i].read.isEmpty
                              ? 0
                              : mapBooks[i].read.where((r) => r).length /
                                    mapBooks[i].read.length,
                          color: group.tone,
                          height: 6,
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      SizedBox(
                        width: 48,
                        child: Text(
                          '${mapBooks[i].read.where((r) => r).length}/${mapBooks[i].read.length}',
                          textAlign: TextAlign.end,
                          style: AppTypography.body(
                            size: 11,
                            weight: FontWeight.w700,
                            color: a.textFaint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
