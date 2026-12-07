import 'package:flutter/material.dart';
import '../data/bible_book_intros.dart';
import '../l10n/app_language.dart';
import '../services/bible_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'immersive_background.dart';
import 'cinematic_icon.dart';
import 'ui_primitives.dart';
import '../utils/app_glyphs.dart';

/// Resumo histórico no seletor de capítulos — prosa + ficha (quem, quando, para).
/// Sempre abre expandido; o usuário pode recolher tocando no título.
class BibleBookIntroCard extends StatefulWidget {
  final BibleBook book;

  const BibleBookIntroCard({super.key, required this.book});

  @override
  State<BibleBookIntroCard> createState() => _BibleBookIntroCardState();
}

class _BibleBookIntroCardState extends State<BibleBookIntroCard> {
  bool _open = true;

  @override
  void didUpdateWidget(BibleBookIntroCard old) {
    super.didUpdateWidget(old);
    if (old.book.abbrev != widget.book.abbrev) _open = true;
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final intro = BibleBookIntros.of(book.abbrev, bookName: book.name);
    if (intro == null) return const SizedBox.shrink();

    final a = Appearance.of(context);
    final who = intro.byTradition
        ? context.l10n.bibleIntroAuthorByTradition(intro.authorName)
        : intro.authorName;

    return GlassCard(
      padding: AppMetrics.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            borderRadius: BorderRadius.circular(AppRadii.hair),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    intro.title,
                    style: AppTypography.display(
                      size: 20,
                      height: 1.15,
                      color: a.text,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                AnimatedRotation(
                  turns: _open ? 0.75 : 0.25,
                  duration: const Duration(milliseconds: 200),
                  child: CinematicIcon(
                    glyph: AppGlyphs.expand,
                    size: AppMetrics.iconLg,
                    accent: a.chrome,
                    framed: false,
                  ),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_open
                ? const SizedBox(width: double.infinity)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpace.sm),
                      Container(
                        width: 28,
                        height: 3,
                        decoration: BoxDecoration(
                          color: a.chrome,
                          borderRadius: BorderRadius.circular(AppRadii.hair),
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      Text(
                        intro.summary,
                        style: AppTypography.body(
                          size: 14,
                          height: 1.55,
                          color: a.text,
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _Meta(
                              label: context.l10n.bibleIntroWho,
                              value: who,
                            ),
                          ),
                          const SizedBox(width: AppSpace.md),
                          Expanded(
                            child: _Meta(
                              label: context.l10n.bibleIntroWhen,
                              value: intro.when,
                            ),
                          ),
                          const SizedBox(width: AppSpace.md),
                          Expanded(
                            child: _Meta(
                              label: context.l10n.bibleIntroAudience,
                              value: intro.audience,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final String label;
  final String value;

  const _Meta({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(label, color: a.sectionLabel),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.body(
            size: 13,
            height: 1.25,
            weight: FontWeight.w800,
            color: a.text,
          ),
        ),
      ],
    );
  }
}
