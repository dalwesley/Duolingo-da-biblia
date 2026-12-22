import 'curated_trails.dart';
import 'scene_art.dart';

/// Pintura de cada trilha: a faixa no topo do card no caminho do grupo.
/// Trilha fora da lista fica sem faixa.
class TrailArt {
  TrailArt._();

  static const _painted = {
    'ageu',
    'amos',
    'ansiedade',
    'antropologia',
    'apocalipse',
    'atos',
    'cantares',
    'cartas-gerais',
    'cartas-joao',
    'cartas-paulo',
    'colossenses',
    'conhecer-a-deus',
    'corintios',
    'cronicas',
    'daniel',
    'deuteronomio',
    'doutrina-de-deus',
    'eclesiastes',
    'eclesiologia',
    'efesios',
    'entender-a-biblia',
    'escatologia',
    'esdras',
    'ester',
    'evangelhos',
    'exodo',
    'ezequiel',
    'familia',
    'filemom',
    'filipenses',
    'galatas',
    'genesis-1-11',
    'genesis-12-50',
    'grego',
    'habacuque',
    'hebraico',
    'hebreus',
    'hermeneutica',
    'historia-igreja',
    'igreja-primitiva',
    'isaias',
    'jejum',
    'jeremias',
    'jo',
    'joao',
    'joel',
    'jonas',
    'josue',
    'judas',
    'juizes',
    'lamentacoes',
    'levitico',
    'linguas-originais',
    'lucas',
    'malaquias',
    'marcos',
    'mateus',
    'miqueias',
    'missao',
    'naum',
    'neemias',
    'numeros',
    'obadias',
    'oracao',
    'oseias',
    'pedro',
    'periodo-intertestamentario',
    'pneumatologia',
    'proverbios',
    'reforma',
    'reis',
    'romanos',
    'rute',
    'salmos',
    'samuel',
    'sermao-do-monte',
    'sofonias',
    'soteriologia',
    'teologia-biblica',
    'teologia-sistematica',
    'tessalonicenses',
    'tiago',
    'timoteo',
    'tito',
    'vida-crista',
    'zacarias',
  };

  static String? of(String slug) => switch (bookOf(slug)) {
    // Única trilha do grupo: usa a pintura do card do grupo.
    'cristologia' => 'assets/art/journey_cristologia.jpg',
    CuratedTrails.promiseSlug => 'assets/art/journey_promessaCumprimento.jpg',
    final s when _painted.contains(s) => 'assets/art/trail_$s.jpg',
    _ => null,
  };

  /// Trilha capítulo a capítulo (`<livro>-cap`) usa a pintura da trilha do
  /// livro: `1corintios-cap` → `corintios`, `1joao-cap` → `cartas-joao`.
  /// Outra trilha fica como está.
  static String bookOf(String slug) {
    if (!slug.endsWith('-cap')) return slug;
    final book = slug.substring(0, slug.length - '-cap'.length);
    final numbered = RegExp(r'^[1-3]').hasMatch(book);
    final base = numbered ? book.substring(1) : book;
    return switch (base) {
      'joao' when numbered => 'cartas-joao',
      'canticos' => 'cantares',
      'genesis' => 'genesis-1-11',
      _ => base,
    };
  }

  /// Pintura da cena; sem arte própria, a da trilha.
  /// Cena costurada ([CuratedTrails]) mostra a pintura da cena de origem;
  /// se nem ela nem a trilha costurada têm pintura, a do livro de origem
  /// (`salmos-cap` → Salmos).
  static String? ofScene(String trailSlug, String sceneSlug) {
    final scene = CuratedTrails.originOf(sceneSlug) ?? sceneSlug;
    if (scenesWithArt.contains(scene)) return 'assets/art/scene_$scene.jpg';
    final own = of(trailSlug);
    if (own != null) return own;
    final originTrail = CuratedTrails.originTrailOf(sceneSlug);
    return originTrail == null ? null : of(originTrail);
  }
}
