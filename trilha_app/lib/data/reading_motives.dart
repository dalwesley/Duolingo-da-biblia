import 'package:flutter/painting.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/app_colors.dart';
import '../widgets/cinematic_icon.dart';
import 'bible_canonical_groups.dart';
import 'guided_reading_plans.dart';

/// Versículo-âncora de um porquê: livro pelo índice canônico (0 = Gênesis),
/// vale para qualquer tradução.
typedef MotiveVerse = ({int book, int chapter, int from, int to});

/// Um porquê para ler — a porta do catálogo de planos. A pessoa escolhe
/// o motivo, não a fórmula; o plano vem depois, e o porquê volta no topo
/// do plano todo dia.
class ReadingMotive {
  final String id;
  final CinematicGlyph glyph;
  final Color tone;
  final String Function(AppLocalizations l10n) label;
  final String Function(AppLocalizations l10n) line;
  final MotiveVerse verse;

  /// Pintura do card do porquê (asset já empacotado em assets/art).
  final String art;

  const ReadingMotive._({
    required this.id,
    required this.glyph,
    required this.tone,
    required this.label,
    required this.line,
    required this.verse,
    required this.art,
  });

  /// O plano da Bíblia inteira (sem [GuidedReadingPlan]) atende só a este.
  static const wholeBibleMotive = 'inteira';

  static final all = <ReadingMotive>[
    ReadingMotive._(
      id: 'jesus',
      glyph: CinematicGlyph.cross,
      tone: AppColors.cedar,
      label: (l) => l.motiveJesusLabel,
      line: (l) => l.motiveJesusLine,
      verse: (book: 42, chapter: 20, from: 31, to: 31),
      art: 'assets/art/trail_sermao-do-monte.jpg',
    ),
    ReadingMotive._(
      id: 'paz',
      glyph: CinematicGlyph.sea,
      tone: AppColors.sky,
      label: (l) => l.motivePeaceLabel,
      line: (l) => l.motivePeaceLine,
      verse: (book: 49, chapter: 4, from: 6, to: 7),
      art: 'assets/art/journey_pazNoDia.jpg',
    ),
    ReadingMotive._(
      id: 'consolo',
      glyph: CinematicGlyph.tears,
      tone: const Color(0xFFFF8FB1),
      label: (l) => l.motiveComfortLabel,
      line: (l) => l.motiveComfortLine,
      verse: (book: 39, chapter: 5, from: 4, to: 4),
      art: 'assets/art/trail_jo.jpg',
    ),
    ReadingMotive._(
      id: 'recomeco',
      glyph: CinematicGlyph.dawn,
      tone: AppColors.sprout,
      label: (l) => l.motiveFreshStartLabel,
      line: (l) => l.motiveFreshStartLine,
      verse: (book: 24, chapter: 3, from: 22, to: 23),
      art: 'assets/art/trail_oseias.jpg',
    ),
    ReadingMotive._(
      id: 'sabedoria',
      glyph: CinematicGlyph.compass,
      tone: AppColors.sand,
      label: (l) => l.motiveWisdomLabel,
      line: (l) => l.motiveWisdomLine,
      verse: (book: 58, chapter: 1, from: 5, to: 5),
      art: 'assets/art/journey_sabedoria.jpg',
    ),
    ReadingMotive._(
      id: 'fe',
      glyph: CinematicGlyph.flame,
      tone: AppColors.ember,
      label: (l) => l.motiveFaithLabel,
      line: (l) => l.motiveFaithLine,
      verse: (book: 44, chapter: 10, from: 17, to: 17),
      art: 'assets/art/trail_soteriologia.jpg',
    ),
    ReadingMotive._(
      id: wholeBibleMotive,
      glyph: CinematicGlyph.library,
      tone: AppRoles.navBible,
      label: (l) => l.motiveWholeLabel,
      line: (l) => l.motiveWholeLine,
      verse: (book: 18, chapter: 119, from: 105, to: 105),
      art: 'assets/art/journey_panorama.jpg',
    ),
  ];

  static ReadingMotive? byId(String? id) {
    for (final m in all) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// O plano ([GuidedReadingPlan.id]; null = Bíblia inteira) atende a este
  /// porquê?
  bool fits(String? planId) {
    if (planId == null) return id == wholeBibleMotive;
    return GuidedReadingPlan.byId(planId)?.motives.contains(id) ?? false;
  }

  /// Primeiro porquê do plano, para sugerir ao começar sem filtro.
  static String? firstFor(String? planId) {
    if (planId == null) return wholeBibleMotive;
    final ids = GuidedReadingPlan.byId(planId)?.motives ?? const [];
    return ids.isEmpty ? null : ids.first;
  }
}

/// Ícone e cor de cada plano — a cor do gênero que ele percorre.
/// Bíblia inteira = cor da aba Bíblia.
class ReadingPlanLook {
  ReadingPlanLook._();

  static CinematicGlyph glyphOf(String? id) => switch (id) {
    'evangelhos-30' => CinematicGlyph.dove,
    'salmos-proverbios-31' => CinematicGlyph.heart,
    'atos-28' => CinematicGlyph.flame,
    'genesis-25' => CinematicGlyph.seed,
    'nt-90' => CinematicGlyph.path,
    'paz-7' => CinematicGlyph.sea,
    'consolo-7' => CinematicGlyph.tears,
    'recomeco-7' => CinematicGlyph.dawn,
    'joao-21' => CinematicGlyph.cross,
    'proverbios-31' => CinematicGlyph.compass,
    'romanos-16' => CinematicGlyph.scroll,
    'biblia-365' => CinematicGlyph.library,
    _ => CinematicGlyph.book,
  };

  static Color toneOf(String? id) => switch (id) {
    'evangelhos-30' || 'joao-21' => BibleCanonicalGroups.toneOf(39)!,
    'salmos-proverbios-31' ||
    'proverbios-31' => BibleCanonicalGroups.toneOf(18)!,
    'atos-28' => BibleCanonicalGroups.toneOf(43)!,
    'genesis-25' => BibleCanonicalGroups.toneOf(0)!,
    'nt-90' || 'romanos-16' => BibleCanonicalGroups.toneOf(44)!,
    'paz-7' => AppColors.sky,
    'consolo-7' => const Color(0xFFFF8FB1),
    'recomeco-7' => AppColors.sprout,
    'biblia-365' => AppColors.orchid,
    _ => AppRoles.navBible,
  };
}
