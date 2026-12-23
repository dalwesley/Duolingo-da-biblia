/// Atlas: pessoas e lugares da Bíblia, offline.
///
/// Fonte: assets/data/atlas.json, gerado por scripts/build_atlas.py a partir
/// do TIPNR (STEPBible / Tyndale House, CC BY 4.0) com coordenadas do
/// OpenBible.info (CC BY 4.0). Textos em português: scripts/atlas_pt.json.
///
/// Referências são inteiros `livro * 1_000_000 + capítulo * 1000 + versículo`,
/// livro 0-based na ordem protestante (igual ao resto do app).
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../services/bible_service.dart';

enum AtlasKind { person, place }

class AtlasEntity {
  final String id;
  final AtlasKind kind;

  /// Nome em português, na grafia da JFAAL.
  final String name;
  final List<String> altNames;
  final String brief;
  final String summary;

  /// Inglês, para o app em EN/ES.
  final String nameEn;
  final String briefEn;
  final String summaryEn;

  final List<int> refs;

  /// Artigo longo (PT; parágrafos com \n). Só para quem aparece bastante.
  final String article;

  /// Strong de cada forma do nome (hebraico e grego).
  final List<String> strongs;

  /// Quem e onde mais aparece nos mesmos versículos (mais frequentes antes).
  final List<String> cooccurIds;

  /// Lugares: fundador e quem morou ali.
  final List<String> linkedIds;

  /// Pessoas: 'm' ou 'f', era (ids de [BibleChronology.eras]) e família.
  final String? gender;
  final String? era;
  final String? fatherId;
  final String? motherId;
  final List<String> siblingIds;
  final List<String> partnerIds;
  final List<String> childIds;

  /// Lugares.
  final double? lat;
  final double? lon;

  const AtlasEntity({
    required this.id,
    required this.kind,
    required this.name,
    required this.altNames,
    required this.brief,
    required this.summary,
    required this.nameEn,
    required this.briefEn,
    required this.summaryEn,
    required this.refs,
    this.article = '',
    this.strongs = const [],
    this.cooccurIds = const [],
    this.linkedIds = const [],
    this.gender,
    this.era,
    this.fatherId,
    this.motherId,
    this.siblingIds = const [],
    this.partnerIds = const [],
    this.childIds = const [],
    this.lat,
    this.lon,
  });

  bool get isPlace => kind == AtlasKind.place;

  /// Nome na língua do app. Em PT, a grafia da JFAAL; fora dele, o inglês.
  String displayName(String lang) => lang == 'pt' ? name : nameEn;

  /// Outras formas do nome (só em PT: em inglês o TIPNR não separa).
  List<String> displayAlt(String lang) => lang == 'pt' ? altNames : const [];

  /// Descrição curta. ES ainda não tem tradução: fica vazio, sem inglês no
  /// meio do espanhol.
  String displayBrief(String lang) => switch (lang) {
    'pt' => brief,
    'en' => briefEn,
    _ => '',
  };

  /// Artigo longo só existe em PT; fora dele, a frase curta.
  String displayArticle(String lang) => lang == 'pt' ? article : '';

  bool get hasCoords => lat != null && lon != null;

  /// Strong principal: o do id (sem a letra que separa homônimos).
  String get mainStrong {
    final m = RegExp(r'^([HG]\d{4}[a-z]?)[A-Z]?$').firstMatch(id);
    return m?.group(1) ?? id;
  }

  String displaySummary(String lang) => switch (lang) {
    'pt' => summary,
    'en' => summaryEn,
    _ => '',
  };

  static AtlasEntity _fromMap(Map<String, dynamic> m, AtlasKind kind) {
    List<String> strings(Object? v) =>
        v is List ? v.map((e) => e.toString()).toList() : const [];
    return AtlasEntity(
      id: m['id'] as String,
      kind: kind,
      name: m['n'] as String? ?? '',
      altNames: strings(m['a']),
      brief: m['b'] as String? ?? '',
      summary: m['s'] as String? ?? '',
      nameEn: m['en'] as String? ?? (m['n'] as String? ?? ''),
      briefEn: m['be'] as String? ?? '',
      summaryEn: m['se'] as String? ?? '',
      refs: (m['r'] as List? ?? const []).cast<int>(),
      article: m['x'] as String? ?? '',
      strongs: strings(m['st']),
      cooccurIds: strings(m['co']),
      linkedIds: strings(m['pp']),
      gender: m['g'] as String?,
      era: m['e'] as String?,
      fatherId: m['fa'] as String?,
      motherId: m['mo'] as String?,
      siblingIds: strings(m['sb']),
      partnerIds: strings(m['sp']),
      childIds: strings(m['ch']),
      lat: (m['lat'] as num?)?.toDouble(),
      lon: (m['lon'] as num?)?.toDouble(),
    );
  }
}

/// Uma referência do atlas decodificada.
typedef AtlasRef = ({int bookIndex, int chapter, int verse});

class AtlasData {
  final String attribution;
  final List<AtlasEntity> people;
  final List<AtlasEntity> places;
  final Map<String, AtlasEntity> byId;
  final Map<int, List<AtlasEntity>> byVerse;

  AtlasData._(
    this.attribution,
    this.people,
    this.places,
    this.byId,
    this.byVerse,
  );

  static AtlasData parse(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    List<AtlasEntity> read(String key, AtlasKind kind) =>
        (map[key] as List? ?? const [])
            .map((e) => AtlasEntity._fromMap(e as Map<String, dynamic>, kind))
            .toList()
          // Mais citados primeiro: é a ordem das listas e dos chips.
          ..sort((a, b) => b.refs.length.compareTo(a.refs.length));
    final people = read('people', AtlasKind.person);
    final places = read('places', AtlasKind.place);
    final byId = <String, AtlasEntity>{};
    final byVerse = <int, List<AtlasEntity>>{};
    for (final e in [...people, ...places]) {
      byId[e.id] = e;
      for (final r in e.refs) {
        (byVerse[r] ??= []).add(e);
      }
    }
    return AtlasData._(
      map['attribution'] as String? ?? '',
      people,
      places,
      byId,
      byVerse,
    );
  }

  AtlasEntity? operator [](String? id) => id == null ? null : byId[id];

  /// Quem e onde num trecho. Ordem: quem mais aparece no trecho, depois
  /// quem mais aparece na Bíblia.
  List<AtlasEntity> inPassage(BibleRef ref) {
    final start = ref.verseStart ?? 1;
    final end = ref.verseEnd ?? (ref.verseStart ?? 999);
    final hits = <AtlasEntity, int>{};
    for (var v = start; v <= end; v++) {
      final list = byVerse[AtlasRepository.code(ref.bookIndex, ref.chapter, v)];
      if (list == null) continue;
      for (final e in list) {
        hits[e] = (hits[e] ?? 0) + 1;
      }
    }
    final out = hits.keys.toList()
      ..sort((a, b) {
        final byHits = hits[b]!.compareTo(hits[a]!);
        return byHits != 0 ? byHits : b.refs.length.compareTo(a.refs.length);
      });
    return out;
  }

  List<AtlasEntity> inVerse(int bookIndex, int chapter, int verse) =>
      byVerse[AtlasRepository.code(bookIndex, chapter, verse)] ?? const [];

  /// Era mais citada entre as pessoas do trecho.
  String? eraOf(List<AtlasEntity> entities) {
    final count = <String, int>{};
    for (final e in entities) {
      final era = e.era;
      if (era != null) count[era] = (count[era] ?? 0) + 1;
    }
    if (count.isEmpty) return null;
    return (count.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
        .first
        .key;
  }
}

class AtlasRepository {
  AtlasRepository._();
  static final AtlasRepository instance = AtlasRepository._();

  static const assetPath = 'assets/data/atlas.json';

  AtlasData? _data;
  Future<AtlasData>? _loading;

  AtlasData? get loaded => _data;

  Future<AtlasData> load() {
    final data = _data;
    if (data != null) return Future.value(data);
    return _loading ??= () async {
      final raw = await rootBundle.loadString(assetPath, cache: false);
      final parsed = await compute(AtlasData.parse, raw);
      _data = parsed;
      return parsed;
    }();
  }

  static int code(int bookIndex, int chapter, int verse) =>
      bookIndex * 1000000 + chapter * 1000 + verse;

  static AtlasRef decode(int code) => (
    bookIndex: code ~/ 1000000,
    chapter: (code % 1000000) ~/ 1000,
    verse: code % 1000,
  );

  /// Pessoas e lugares que a pessoa já encontrou nas cenas jogadas.
  /// [references] = texto de cada cena ("Gênesis 12:1–3").
  Future<Set<String>> discovered(Iterable<String> references) async {
    final data = await load();
    final key = references.join('|');
    if (key == _discoveredKey) return _discovered;
    final out = <String>{};
    for (final reference in references) {
      if (reference.trim().isEmpty) continue;
      final ref = await BibleService.instance.resolve(reference);
      if (ref == null) continue;
      for (final e in data.inPassage(ref)) {
        out.add(e.id);
      }
    }
    _discoveredKey = key;
    _discovered = out;
    return out;
  }

  String? _discoveredKey;
  Set<String> _discovered = const {};
}
