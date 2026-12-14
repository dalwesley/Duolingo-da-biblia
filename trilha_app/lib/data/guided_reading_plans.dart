import '../l10n/gen/app_localizations.dart';

/// Capítulo de um plano guiado: livro pelo índice canônico (0 = Gênesis,
/// 65 = Apocalipse) — vale para qualquer tradução.
typedef GuidedChapter = ({int book, int chapter});

/// Plano guiado (Peregrino+): capítulos fixos por dia. Sem data: o dia só
/// avança quando a pessoa marca a leitura, então não existe "atraso".
///
/// A Bíblia inteira no seu ritmo continua sendo o plano grátis.
class GuidedReadingPlan {
  final String id;
  final String Function(AppLocalizations l10n) title;
  final String Function(AppLocalizations l10n) subtitle;
  final int days;
  final List<List<GuidedChapter>> Function(List<int> chapterCounts) _build;

  /// Porquês que este plano atende ([ReadingMotive.id]), para o catálogo
  /// "Comece pelo porquê".
  final List<String> motives;

  // ignore: prefer_initializing_formals
  const GuidedReadingPlan._({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.days,
    required this._build,
    this.motives = const [],
  });

  /// Capítulos de cada dia. [chapterCounts]: capítulos por livro, na ordem
  /// canônica (66 itens).
  List<List<GuidedChapter>> build(List<int> chapterCounts) =>
      _build(chapterCounts);

  static const _gn = 0;
  static const _job = 17;
  static const _sl = 18;
  static const _pv = 19;
  static const _is = 22;
  static const _lm = 24;
  static const _mt = 39;
  static const _lc = 41;
  static const _jo = 42;
  static const _at = 43;
  static const _rm = 44;
  static const _cor2 = 46;
  static const _fp = 49;
  static const _pe1 = 59;
  static const _ap = 65;

  static final all = <GuidedReadingPlan>[
    GuidedReadingPlan._(
      id: 'evangelhos-30',
      title: (l) => l.guidedPlanGospelsTitle,
      subtitle: (l) => l.guidedPlanGospelsSubtitle,
      days: 30,
      build: (c) => spread(chaptersOf(c, _mt, _jo), 30),
      motives: const ['jesus'],
    ),
    GuidedReadingPlan._(
      id: 'salmos-proverbios-31',
      title: (l) => l.guidedPlanPsalmsTitle,
      subtitle: (l) => l.guidedPlanPsalmsSubtitle,
      days: 31,
      build: (c) {
        final psalms = spread(chaptersOf(c, _sl, _sl), 31);
        return [
          for (var d = 0; d < 31; d++)
            [...psalms[d], if (d < c[_pv]) (book: _pv, chapter: d + 1)],
        ];
      },
      motives: const ['paz', 'consolo', 'sabedoria'],
    ),
    GuidedReadingPlan._(
      id: 'atos-28',
      title: (l) => l.guidedPlanActsTitle,
      subtitle: (l) => l.guidedPlanActsSubtitle,
      days: 28,
      build: (c) => spread(chaptersOf(c, _at, _at), 28),
      motives: const ['fe', 'recomeco'],
    ),
    GuidedReadingPlan._(
      id: 'genesis-25',
      title: (l) => l.guidedPlanGenesisTitle,
      subtitle: (l) => l.guidedPlanGenesisSubtitle,
      days: 25,
      build: (c) => spread(chaptersOf(c, _gn, _gn), 25),
      motives: const ['inteira', 'fe'],
    ),
    GuidedReadingPlan._(
      id: 'nt-90',
      title: (l) => l.guidedPlanNewTestamentTitle,
      subtitle: (l) => l.guidedPlanNewTestamentSubtitle,
      days: 90,
      build: (c) => spread(chaptersOf(c, _mt, _ap), 90),
      motives: const ['jesus', 'inteira'],
    ),
    // Curtos por tema: um capítulo inteiro por dia, escolhido a dedo.
    GuidedReadingPlan._(
      id: 'paz-7',
      title: (l) => l.guidedPlanPeaceTitle,
      subtitle: (l) => l.guidedPlanPeaceSubtitle,
      days: 7,
      build: (c) => fixed(c, const [
        (book: _sl, chapter: 23),
        (book: _sl, chapter: 46),
        (book: _is, chapter: 41),
        (book: _mt, chapter: 6),
        (book: _jo, chapter: 14),
        (book: _fp, chapter: 4),
        (book: _pe1, chapter: 5),
      ]),
      motives: const ['paz'],
    ),
    GuidedReadingPlan._(
      id: 'consolo-7',
      title: (l) => l.guidedPlanComfortTitle,
      subtitle: (l) => l.guidedPlanComfortSubtitle,
      days: 7,
      build: (c) => fixed(c, const [
        (book: _sl, chapter: 34),
        (book: _sl, chapter: 42),
        (book: _job, chapter: 19),
        (book: _jo, chapter: 11),
        (book: _rm, chapter: 8),
        (book: _cor2, chapter: 1),
        (book: _ap, chapter: 21),
      ]),
      motives: const ['consolo'],
    ),
    GuidedReadingPlan._(
      id: 'recomeco-7',
      title: (l) => l.guidedPlanFreshStartTitle,
      subtitle: (l) => l.guidedPlanFreshStartSubtitle,
      days: 7,
      build: (c) => fixed(c, const [
        (book: _sl, chapter: 51),
        (book: _lm, chapter: 3),
        (book: _is, chapter: 43),
        (book: _lc, chapter: 15),
        (book: _jo, chapter: 21),
        (book: _cor2, chapter: 5),
        (book: _fp, chapter: 3),
      ]),
      motives: const ['recomeco'],
    ),
    GuidedReadingPlan._(
      id: 'joao-21',
      title: (l) => l.guidedPlanJohnTitle,
      subtitle: (l) => l.guidedPlanJohnSubtitle,
      days: 21,
      build: (c) => spread(chaptersOf(c, _jo, _jo), 21),
      motives: const ['jesus', 'recomeco'],
    ),
    GuidedReadingPlan._(
      id: 'proverbios-31',
      title: (l) => l.guidedPlanProverbsTitle,
      subtitle: (l) => l.guidedPlanProverbsSubtitle,
      days: 31,
      build: (c) => spread(chaptersOf(c, _pv, _pv), 31),
      motives: const ['sabedoria'],
    ),
    GuidedReadingPlan._(
      id: 'romanos-16',
      title: (l) => l.guidedPlanRomansTitle,
      subtitle: (l) => l.guidedPlanRomansSubtitle,
      days: 16,
      build: (c) => spread(chaptersOf(c, _rm, _rm), 16),
      motives: const ['fe'],
    ),
    GuidedReadingPlan._(
      id: 'biblia-365',
      title: (l) => l.guidedPlanYearTitle,
      subtitle: (l) => l.guidedPlanYearSubtitle,
      days: 365,
      build: (c) => spread(chaptersOf(c, _gn, _ap), 365),
      motives: const ['inteira'],
    ),
  ];

  static GuidedReadingPlan? byId(String? id) {
    for (final p in all) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Todos os capítulos dos livros [from]..[to] (inclusive), em ordem.
  static List<GuidedChapter> chaptersOf(List<int> counts, int from, int to) => [
    for (var b = from; b <= to && b < counts.length; b++)
      for (var ch = 1; ch <= counts[b]; ch++) (book: b, chapter: ch),
  ];

  /// Um capítulo por dia, na ordem dada (só os que existem na tradução).
  static List<List<GuidedChapter>> fixed(
    List<int> counts,
    List<GuidedChapter> chapters,
  ) => [
    for (final c in chapters)
      if (c.book < counts.length && c.chapter <= counts[c.book]) [c],
  ];

  /// Reparte [chapters] em [days] dias, em ordem, o mais igual possível.
  static List<List<GuidedChapter>> spread(
    List<GuidedChapter> chapters,
    int days,
  ) {
    final n = chapters.length;
    return [
      for (var d = 0; d < days; d++)
        chapters.sublist(n * d ~/ days, n * (d + 1) ~/ days),
    ];
  }
}
