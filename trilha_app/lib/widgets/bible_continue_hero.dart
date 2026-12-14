import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/bible_canonical_groups.dart';
import '../l10n/app_language.dart';
import '../services/bible_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'cinematic_icon.dart';
import 'immersive_background.dart';
import 'juntos_stage.dart' show profileCoverSceneOf;
import 'pilgrim_profile_cover.dart' show SceneLookup;
import 'postcard.dart' show SceneArtImage;
import 'profile_section.dart';
import 'ui_primitives.dart';

/// A leitura do plano de hoje, pronta para [BibleContinueHero] (abas Bíblia e Planos).
typedef BiblePlanSlot = ({
  String planTitle,

  /// "Dia 1 de 90" (guiado) ou "Dia 4" (Bíblia inteira).
  String dayLabel,

  /// O próximo capítulo de hoje ainda não lido.
  String abbrev,
  int chapter,

  /// "Mateus 1–2" e os minutos da porção.
  String portionLabel,
  int minutes,
  List<({String abbrev, int chapter})> portion,
  int portionRead,

  /// Abre o capítulo; lida a porção inteira, marca o dia.
  VoidCallback onRead,
});

/// Onde a leitura livre parou. Sem histórico ([fresh]), João 1.
({int bookIndex, int chapter, bool fresh, String reference}) resumeBibleSpot(
  List<BibleBook> books,
  ({String abbrev, int chapter})? spot,
) {
  var bookIndex = -1;
  var chapter = 1;
  if (spot != null) {
    bookIndex = books.indexWhere((b) => b.abbrev.toLowerCase() == spot.abbrev);
    chapter = spot.chapter;
  }
  final fresh = bookIndex < 0;
  if (fresh) {
    bookIndex = books.indexWhere((b) => b.abbrev.toLowerCase() == 'jo');
    if (bookIndex < 0) bookIndex = 0;
    chapter = 1;
  }
  final book = books[bookIndex];
  chapter = chapter.clamp(1, book.chapters.length);
  return (
    bookIndex: bookIndex,
    chapter: chapter,
    fresh: fresh,
    reference: '${book.name} $chapter',
  );
}

/// Herói — onde a leitura parou.
/// Sem histórico, convida a começar pelo Evangelho de João.
///
/// Com a leitura do plano de hoje por fazer ([plan]), o mesmo card mostra o
/// capítulo do plano: "Leitura do plano", o dia, o nome do plano no lugar do
/// gênero e a porção de hoje. A leitura livre fica num link no rodapé.
class BibleContinueHero extends StatelessWidget {
  final List<BibleBook> books;
  final ValueChanged<String> onOpenReference;
  final BiblePlanSlot? plan;

  /// Leitura do plano de hoje já feita: uma linha discreta no rodapé.
  final bool planDoneToday;

  /// No plano, o link "ou continuar Gênesis 12" (leitura livre). Desligado na aba
  /// Planos, onde o card é só do plano.
  final bool showResumeAside;

  /// Linha extra no rodapé (a aba Planos põe o andamento e "Abrir o plano").
  final Widget? footer;

  const BibleContinueHero({
    super.key,
    required this.books,
    required this.onOpenReference,
    this.plan,
    this.planDoneToday = false,
    this.showResumeAside = true,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final spot = context.select((ProgressService p) => p.lastBibleSpotParts);
    final resume = resumeBibleSpot(books, spot);
    final p = plan;
    final planBook = p == null
        ? -1
        : books.indexWhere((b) => b.abbrev.toLowerCase() == p.abbrev);
    final onPlan = p != null && planBook >= 0;
    final bookIndex = onPlan ? planBook : resume.bookIndex;
    final book = books[bookIndex];
    final chapter = onPlan
        ? p.chapter.clamp(1, book.chapters.length)
        : resume.chapter;
    final fresh = !onPlan && resume.fresh;
    final total = book.chapters.length;
    final read = context.select(
      (ProgressService p) => p.readChaptersInBook(book.abbrev),
    );
    final reference = onPlan ? '${book.name} $chapter' : resume.reference;
    // No plano, o link do rodapé retoma a leitura livre, salvo quando ela
    // parou num capítulo de hoje (seria o mesmo do card).
    final resumeAside =
        showResumeAside &&
        onPlan &&
        !resume.fresh &&
        !p.portion.any(
          (c) =>
              c.abbrev == books[resume.bookIndex].abbrev.toLowerCase() &&
              c.chapter == resume.chapter,
        );
    final verses = book.chapters.isEmpty
        ? const <String>[]
        : book.chapters[chapter - 1];
    final opening = verses.isEmpty ? '' : verses.first.trim();

    // O card leva a cor do gênero do livro em leitura (Evangelhos, Lei…).
    // Cor do lugar (roxo da Bíblia), como no palco.
    final tone = a.place;
    final group = BibleCanonicalGroups.ofBook(bookIndex);
    final base = ProfilePanel.baseOf(a);
    return GlassCard(
      radius: AppMetrics.heroRadius,
      glow: 0,
      tint: tone,
      color: base,
      borderColor: tone.withValues(alpha: 0.7),
      onTap: onPlan ? p.onRead : () => onOpenReference(reference),
      // Padrão do palco do Juntos: pintura no canto direito, sumindo para a
      // esquerda; o texto lê à esquerda, a cena respira ao lado.
      backdrop: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 230,
            child: ShaderMask(
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [Colors.white, Colors.transparent],
                stops: [0.2, 1],
              ).createShader(r),
              blendMode: BlendMode.dstIn,
              child: FutureBuilder<SceneLookup>(
                future: SceneLookup.load(),
                builder: (context, snap) {
                  final slug = profileCoverSceneOf(
                    context.read<ProgressService>(),
                  );
                  final art = slug == null ? null : snap.data?.artOf(slug);
                  return AnimatedOpacity(
                    opacity: art == null ? 0 : (a.onDark ? 0.5 : 0.7),
                    duration: const Duration(milliseconds: 420),
                    child: art == null
                        ? const SizedBox.shrink()
                        : SceneArtImage(
                            art,
                            veiled: false,
                            alignment: const Alignment(0.6, -0.3),
                          ),
                  );
                },
              ),
            ),
          ),
          // A noite sobe de baixo e cobre a pintura.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      base.withValues(alpha: 0),
                      base.withValues(alpha: 0.35),
                      base.withValues(alpha: 0.8),
                    ],
                    stops: const [0, 0.6, 1],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CardHeader(
                label: onPlan
                    ? l10n.bibleHeroPlanReading
                    : fresh
                    ? l10n.bibleHeroStartHere
                    : l10n.bibleHeroContinueReading,
                accent: tone,
                trailing: onPlan
                    ? Text(
                        p.dayLabel,
                        style: AppTypography.body(
                          size: 12,
                          weight: FontWeight.w700,
                          color: a.onDark ? tone : a.ink(tone),
                        ),
                      )
                    : !fresh && read > 0
                    ? Text(
                        l10n.bibleReadOf(read, total),
                        style: AppTypography.body(size: 12, color: a.textFaint),
                      )
                    : null,
              ),
              const SizedBox(height: AppSpace.xs),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      reference,
                      style: AppTypography.display(size: 28, color: a.text),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tone.withValues(alpha: 0.18),
                      border: Border.all(color: tone.withValues(alpha: 0.7)),
                    ),
                    alignment: Alignment.center,
                    child: CinematicIcon(
                      glyph: CinematicGlyph.chevron,
                      size: 18,
                      accent: Colors.white,
                      framed: false,
                    ),
                  ),
                ],
              ),
              // No plano, o nome dele no lugar do gênero: o capítulo é
              // do plano, não da leitura livre.
              if (onPlan || group != null)
                Text(
                  (onPlan ? p.planTitle : group!.title).toUpperCase(),
                  style: AppTypography.label(
                    size: 10,
                    letterSpacing: 1.2,
                    color: a.onDark ? tone : a.ink(tone),
                  ),
                ),
              if (fresh) ...[
                const SizedBox(height: 4),
                Text(
                  context.l10n.bibleHeroFreshBlurb,
                  style: AppTypography.body(size: 13, color: a.textSecondary),
                ),
              ] else if (opening.isNotEmpty) ...[
                // Primeiro versículo do capítulo: a página já entreaberta.
                const SizedBox(height: 6),
                Text(
                  '“$opening”',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.verse(
                    size: 16,
                    height: 1.4,
                    weight: FontWeight.w500,
                    fontStyle: FontStyle.italic,
                    color: a.textSecondary,
                  ),
                ),
              ],
              ...[
                const SizedBox(height: AppSpace.md),
                // No plano: quanto da porção de hoje já foi lido.
                AppProgressBar(
                  value: onPlan
                      ? p.portionRead / math.max(1, p.portion.length)
                      : fresh
                      ? 0
                      : read / total,
                  height: 4,
                  color: tone,
                ),
              ],
              if (onPlan) ...[
                const SizedBox(height: AppSpace.sm),
                Text(
                  l10n.bibleHeroPlanTodayLine(p.portionLabel, p.minutes),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(size: 12, color: a.textFaint),
                ),
                if (resumeAside)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextCta(
                      label: l10n.bibleHeroOrContinue(resume.reference),
                      onTap: () => onOpenReference(resume.reference),
                    ),
                  ),
              ],
              if (footer != null) ...[
                const SizedBox(height: AppSpace.sm),
                footer!,
              ],
              if (planDoneToday) ...[
                const SizedBox(height: AppSpace.sm),
                Row(
                  children: [
                    CinematicIcon(
                      glyph: CinematicGlyph.check,
                      size: 14,
                      accent: AppRoles.success,
                      framed: false,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        context.l10n.bibleHeroPlanDoneToday,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 12,
                          weight: FontWeight.w700,
                          color: a.onDark
                              ? AppRoles.success
                              : a.ink(AppRoles.success),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
