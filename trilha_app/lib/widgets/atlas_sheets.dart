/// Folhas do Atlas: "Quem, onde e quando" de um trecho e a ficha de uma
/// pessoa ou lugar. Abrem da cena, do estudo do versículo e da tela Atlas.
library;

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../data/atlas.dart';
import '../data/bible_chronology.dart';
import '../l10n/app_language.dart';
import '../screens/atlas_screen.dart';
import '../screens/bible_reader_screen.dart';
import '../services/analytics_service.dart';
import '../services/bible_service.dart';
import '../services/bible_study_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'app_sheet.dart';
import 'atlas_map.dart';
import 'cinematic_icon.dart';
import 'ui_primitives.dart';

/// Anos aproximados de cada era (mesmos ids de [BibleChronology.eras]).
/// Faixas largas de propósito: datas antigas são discutidas (Êxodo cedo ou
/// tarde), então a faixa cobre as duas leituras.
const _eraYears = <String, (int, int, int)>{
  // (de, até, 0 = a.C. · 1 = d.C. · 2 = atravessa)
  'origins': (2100, 1800, 0),
  'exodus': (1450, 1250, 0),
  'conquest': (1400, 1050, 0),
  'united': (1050, 930, 0),
  'divided': (930, 586, 0),
  'exile': (605, 538, 0),
  'return': (538, 430, 0),
  'gospels': (6, 30, 2),
  'church': (30, 95, 1),
};

String atlasEraYears(BuildContext context, String era) {
  final y = _eraYears[era];
  if (y == null) return '';
  final l10n = context.l10n;
  return switch (y.$3) {
    0 => l10n.atlasYearsBc(y.$1, y.$2),
    1 => l10n.atlasYearsAd(y.$1, y.$2),
    _ => l10n.atlasYearsCross(y.$1, y.$2),
  };
}

String atlasEraTitle(String era) => BibleChronology.eras
    .firstWhere((e) => e.id == era, orElse: () => BibleChronology.eras.first)
    .title;

String _lang(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

/// Era de um livro pela ordem cronológica, quando o trecho não tem pessoas.
Future<String?> _bookEra(int bookIndex) async {
  final books = await BibleService.instance.books();
  final order = BibleChronology.chronologicalIndices([
    for (final b in books) (abbrev: b.abbrev, name: b.name),
  ]);
  for (final o in order) {
    if (o.bookIndex == bookIndex) return o.eraId;
  }
  return null;
}

/// "Quem, onde e quando" de um trecho ("Gênesis 12:1–9").
Future<void> showAtlasPassageSheet(
  BuildContext context, {
  required String reference,
  required String source,
}) async {
  final ref = await BibleService.instance.resolve(reference);
  if (ref == null || !context.mounted) return;
  final data = await AtlasRepository.instance.load();
  final found = data.inPassage(ref);
  final era = data.eraOf(found) ?? await _bookEra(ref.bookIndex);
  if (!context.mounted) return;
  unawaited(
    AnalyticsService.instance.logEvent('atlas_passage_open', {
      'source': source,
      'book_index': ref.bookIndex,
      'people': found.where((e) => !e.isPlace).length,
      'places': found.where((e) => e.isPlace).length,
    }),
  );
  await showAppSheet<void>(
    context,
    builder: (_) => _PassageSheet(
      reference: reference,
      people: found.where((e) => !e.isPlace).toList(),
      places: found.where((e) => e.isPlace).toList(),
      era: era,
      source: source,
    ),
  );
}

/// Ficha de uma pessoa ou lugar. Empilha sobre a folha que a abriu.
Future<void> showAtlasEntitySheet(
  BuildContext context,
  AtlasEntity entity, {
  required String source,
}) async {
  ActHaptics.tap();
  unawaited(
    AnalyticsService.instance.logEvent('atlas_entity_open', {
      'source': source,
      'kind': entity.isPlace ? 'place' : 'person',
      'id': entity.id,
    }),
  );
  final books = await BibleService.instance.books();
  if (!context.mounted) return;
  await showAppSheet<void>(
    context,
    builder: (_) => _EntitySheet(entity: entity, books: books),
  );
}

class _PassageSheet extends StatelessWidget {
  final String reference;
  final List<AtlasEntity> people;
  final List<AtlasEntity> places;
  final String? era;
  final String source;

  const _PassageSheet({
    required this.reference,
    required this.people,
    required this.places,
    required this.era,
    required this.source,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final era = this.era;
    final empty = people.isEmpty && places.isEmpty;
    return AppSheetPanel(
      scrollable: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetHeader(
            title: l10n.atlasPassageTitle,
            subtitle: reference,
            cloud: false,
          ),
          const SizedBox(height: AppSpace.lg),
          if (empty)
            Text(
              l10n.atlasPassageEmpty,
              style: AppTypography.body(size: 14, color: a.textSecondary),
            ),
          if (people.isNotEmpty) ...[
            SectionLabel(l10n.atlasWho, color: a.place),
            const SizedBox(height: AppSpace.sm),
            AtlasChipWrap(entities: people, source: '${source}_passage'),
            const SizedBox(height: AppSpace.lg),
          ],
          if (places.isNotEmpty) ...[
            SectionLabel(l10n.atlasWhere, color: a.place),
            const SizedBox(height: AppSpace.sm),
            AtlasChipWrap(entities: places, source: '${source}_passage'),
            if (places.any((p) => p.hasCoords)) ...[
              const SizedBox(height: AppSpace.md),
              AtlasMiniMap(focus: places.take(6).toList(), height: 160),
            ],
            const SizedBox(height: AppSpace.lg),
          ],
          if (era != null) ...[
            SectionLabel(l10n.atlasWhen, color: a.place),
            const SizedBox(height: AppSpace.sm),
            _EraStrip(era: era),
            const SizedBox(height: AppSpace.lg),
          ],
          GhostCta(
            label: l10n.atlasOpen,
            leading: CinematicGlyph.compass,
            expanded: true,
            onTap: () {
              Navigator.pop(context);
              openAtlas(context, source: '${source}_passage');
            },
          ),
        ],
      ),
    );
  }
}

/// Nove eras em fila, a do trecho acesa, e a faixa de anos.
class _EraStrip extends StatelessWidget {
  final String era;

  const _EraStrip({required this.era});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final e in BibleChronology.eras) ...[
              Expanded(
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: e.id == era ? a.place : a.divider,
                    borderRadius: BorderRadius.circular(AppRadii.hair),
                  ),
                ),
              ),
              if (e != BibleChronology.eras.last) const SizedBox(width: 3),
            ],
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: atlasEraTitle(era),
                style: AppTypography.body(
                  size: 14,
                  weight: FontWeight.w800,
                  color: a.text,
                ),
              ),
              TextSpan(text: '  ·  ${atlasEraYears(context, era)}'),
            ],
          ),
          style: AppTypography.body(size: 13, color: a.textSecondary),
        ),
      ],
    );
  }
}

/// Chips tocáveis de pessoas ou lugares. Mostra até [max]; o resto vira "+N".
class AtlasChipWrap extends StatefulWidget {
  final List<AtlasEntity> entities;
  final String source;
  final int max;

  /// Papel de cada um na família ("pai", "filho"), quando houver.
  final Map<String, String> roles;

  const AtlasChipWrap({
    super.key,
    required this.entities,
    required this.source,
    this.max = 9,
    this.roles = const {},
  });

  @override
  State<AtlasChipWrap> createState() => _AtlasChipWrapState();
}

class _AtlasChipWrapState extends State<AtlasChipWrap> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final lang = _lang(context);
    final shown = _all ? widget.entities : widget.entities.take(widget.max);
    final rest = widget.entities.length - widget.max;
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: [
        for (final e in shown)
          _Pill(
            label: e.displayName(lang),
            detail: widget.roles[e.id],
            glyph: e.isPlace ? CinematicGlyph.compass : CinematicGlyph.people,
            onTap: () =>
                showAtlasEntitySheet(context, e, source: widget.source),
          ),
        if (!_all && rest > 0)
          _Pill(
            label: context.l10n.atlasMoreRefs(rest),
            onTap: () => setState(() => _all = true),
          ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final String? detail;
  final CinematicGlyph? glyph;
  final VoidCallback onTap;

  const _Pill({
    required this.label,
    required this.onTap,
    this.detail,
    this.glyph,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final glyph = this.glyph;
    final detail = this.detail;
    return Material(
      color: a.cardFillSoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        side: BorderSide(color: a.cardBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (glyph != null) ...[
                  CinematicIcon(
                    glyph: glyph,
                    size: 14,
                    accent: a.place,
                    framed: false,
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: label),
                        if (detail != null)
                          TextSpan(
                            text: '  $detail',
                            style: AppTypography.body(
                              size: 12,
                              weight: FontWeight.w600,
                              color: a.textFaint,
                            ),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      size: 14,
                      weight: FontWeight.w700,
                      color: a.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Abreviações PT da JFAAL, na ordem dos livros (índice = livro 0-based).
/// Os artigos citam passagens assim: "(Gn 14:18; Sl 76:2)".
const _ptAbbrevs = [
  'Gn',
  'Êx',
  'Lv',
  'Nm',
  'Dt',
  'Js',
  'Jz',
  'Rt',
  '1Sm',
  '2Sm',
  '1Rs',
  '2Rs',
  '1Cr',
  '2Cr',
  'Ed',
  'Ne',
  'Et',
  'Jó',
  'Sl',
  'Pv',
  'Ec',
  'Ct',
  'Is',
  'Jr',
  'Lm',
  'Ez',
  'Dn',
  'Os',
  'Jl',
  'Am',
  'Ob',
  'Jn',
  'Mq',
  'Na',
  'Hc',
  'Sf',
  'Ag',
  'Zc',
  'Ml',
  'Mt',
  'Mc',
  'Lc',
  'Jo',
  'At',
  'Rm',
  '1Co',
  '2Co',
  'Gl',
  'Ef',
  'Fp',
  'Cl',
  '1Ts',
  '2Ts',
  '1Tm',
  '2Tm',
  'Tt',
  'Fm',
  'Hb',
  'Tg',
  '1Pe',
  '2Pe',
  '1Jo',
  '2Jo',
  '3Jo',
  'Jd',
  'Ap',
];

final _refPattern = RegExp(
  '(?<![\\wÀ-ú])(${_ptAbbrevs.map(RegExp.escape).join('|')}) (\\d+)(?::(\\d+)(?:-(\\d+))?)?',
);

/// Significado do nome no léxico: 'Jerusalém = "ensino de paz"'.
final _meaningPattern = RegExp(r'=\s*"([^"]+)"');

class _EntitySheet extends StatefulWidget {
  final AtlasEntity entity;
  final List<BibleBook> books;

  const _EntitySheet({required this.entity, required this.books});

  @override
  State<_EntitySheet> createState() => _EntitySheetState();
}

class _EntitySheetState extends State<_EntitySheet> {
  StrongEntry? _original;
  bool _expanded = false;
  final _taps = <TapGestureRecognizer>[];

  AtlasEntity get e => widget.entity;

  @override
  void initState() {
    super.initState();
    unawaited(_loadOriginal());
  }

  @override
  void dispose() {
    for (final t in _taps) {
      t.dispose();
    }
    super.dispose();
  }

  Future<void> _loadOriginal() async {
    try {
      final entry = await BibleStudyService.instance.strong(e.mainStrong);
      if (mounted && entry != null) setState(() => _original = entry);
    } catch (_) {
      // Sem banco de estudo (primeira abertura offline): a ficha segue.
    }
  }

  String _bookName(int i) =>
      i < widget.books.length ? widget.books[i].name : _ptAbbrevs[i];

  String _bookAbbrev(int i) =>
      i < widget.books.length ? widget.books[i].abbrev : _ptAbbrevs[i];

  void _open(int bookIndex, int chapter, [int? verse, int? end]) {
    ActHaptics.tap();
    final ref = StringBuffer('${_bookName(bookIndex)} $chapter');
    if (verse != null) ref.write(':$verse');
    if (verse != null && end != null) ref.write('-$end');
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BibleReaderScreen(reference: ref.toString()),
      ),
    );
  }

  String? _verse(int code) {
    final r = AtlasRepository.decode(code);
    if (r.bookIndex >= widget.books.length) return null;
    final chapters = widget.books[r.bookIndex].chapters;
    if (r.chapter > chapters.length) return null;
    final verses = chapters[r.chapter - 1];
    if (r.verse > verses.length) return null;
    return verses[r.verse - 1];
  }

  /// Parágrafo com as referências tocáveis.
  TextSpan _paragraph(String text, TextStyle base, Color link) {
    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final m in _refPattern.allMatches(text)) {
      if (m.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, m.start)));
      }
      final book = _ptAbbrevs.indexOf(m.group(1)!);
      final chapter = int.parse(m.group(2)!);
      final verse = m.group(3) == null ? null : int.parse(m.group(3)!);
      final end = m.group(4) == null ? null : int.parse(m.group(4)!);
      final tap = TapGestureRecognizer()
        ..onTap = () => _open(book, chapter, verse, end);
      _taps.add(tap);
      spans.add(
        TextSpan(
          text: m.group(0),
          recognizer: tap,
          style: TextStyle(color: link, fontWeight: FontWeight.w700),
        ),
      );
      cursor = m.end;
    }
    if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));
    return TextSpan(children: spans, style: base);
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final lang = _lang(context);
    final data = AtlasRepository.instance.loaded;
    final alt = e.displayAlt(lang);
    final brief = e.displayBrief(lang);
    final article = e.displayArticle(lang);
    final summary = e.displaySummary(lang);
    final era = e.era;
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();

    // Família (pessoa) ou quem fundou/morou (lugar), com o papel ao lado.
    final family = <AtlasEntity>[];
    final roles = <String, String>{};
    void add(String? id, String role) {
      final p = data?[id];
      if (p == null || roles.containsKey(p.id) || p.id == e.id) return;
      family.add(p);
      roles[p.id] = role;
    }

    if (data != null && !e.isPlace) {
      add(e.fatherId, l10n.atlasFather);
      add(e.motherId, l10n.atlasMother);
      for (final id in e.partnerIds) {
        add(id, l10n.atlasPartner);
      }
      for (final id in e.siblingIds) {
        add(id, l10n.atlasSibling);
      }
      for (final id in e.childIds) {
        add(id, l10n.atlasChild);
      }
    }
    final linked = [for (final id in e.linkedIds) ?data?[id]];

    // Quem aparece junto (sem repetir a família).
    final together = [
      for (final id in e.cooccurIds)
        if (data?[id] case final p? when !roles.containsKey(p.id)) p,
    ].take(8).toList();

    // Mapa: o próprio lugar, ou os lugares que mais aparecem com a pessoa.
    final mapFocus = e.isPlace
        ? [e]
        : [
            for (final id in e.cooccurIds)
              if (data?[id] case final p? when p.isPlace && p.hasCoords) p,
          ].take(5).toList();

    // Livros onde mais aparece.
    final byBook = <int, List<int>>{};
    for (final r in e.refs) {
      (byBook[r ~/ 1000000] ??= []).add(r);
    }
    final topBooks = byBook.entries.toList()
      ..sort((x, y) => y.value.length.compareTo(x.value.length));
    final maxCount = topBooks.isEmpty ? 1 : topBooks.first.value.length;

    final first = e.refs.isEmpty ? null : e.refs.first;
    final firstText = first == null ? null : _verse(first);
    final original = _original;
    final meaning = original == null
        ? null
        : _meaningPattern.firstMatch(original.definition)?.group(1);

    final body = article.isNotEmpty
        ? article.split('\n').where((p) => p.trim().isNotEmpty).toList()
        : [if (summary.isNotEmpty) summary];
    final shownBody = _expanded ? body : body.take(2).toList();
    final bodyStyle = AppTypography.body(size: 15, height: 1.5, color: a.text);

    return AppSheetPanel(
      scrollable: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionLabel(
            (e.isPlace ? l10n.atlasPlace : l10n.atlasPerson).toUpperCase(),
            color: a.place,
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            e.displayName(lang),
            style: AppTypography.title(size: 26, color: a.text),
          ),
          if (alt.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              l10n.atlasAlsoCalled(alt.join(', ')),
              style: AppTypography.body(size: 13, color: a.textFaint),
            ),
          ],
          if (brief.isNotEmpty || era != null) ...[
            const SizedBox(height: AppSpace.sm),
            Text(
              [
                if (brief.isNotEmpty) brief,
                if (era != null) atlasEraTitle(era),
                if (era != null) atlasEraYears(context, era),
              ].join('  ·  '),
              style: AppTypography.body(
                size: 13,
                weight: FontWeight.w700,
                color: a.textSecondary,
              ),
            ),
          ],
          if (original != null && original.lemma.isNotEmpty) ...[
            const SizedBox(height: AppSpace.md),
            _OriginalName(entry: original, meaning: meaning),
          ],
          if (mapFocus.any((p) => p.hasCoords)) ...[
            const SizedBox(height: AppSpace.lg),
            if (!e.isPlace) ...[
              SectionLabel(l10n.atlasPlacesOf, color: a.place),
              const SizedBox(height: AppSpace.sm),
            ],
            AtlasMiniMap(focus: mapFocus),
          ],
          if (shownBody.isNotEmpty) ...[
            const SizedBox(height: AppSpace.lg),
            for (final para in shownBody) ...[
              Text.rich(_paragraph(para, bodyStyle, a.place)),
              const SizedBox(height: AppSpace.sm),
            ],
            if (body.length > 2)
              Align(
                alignment: Alignment.centerLeft,
                child: TextCta(
                  label: _expanded ? l10n.atlasReadLess : l10n.atlasReadMore,
                  onTap: () => setState(() => _expanded = !_expanded),
                ),
              ),
          ],
          if (family.isNotEmpty) ...[
            const SizedBox(height: AppSpace.lg),
            SectionLabel(l10n.atlasFamily, color: a.place),
            const SizedBox(height: AppSpace.sm),
            AtlasChipWrap(
              entities: family,
              roles: roles,
              source: 'atlas_family',
              max: 8,
            ),
          ],
          if (linked.isNotEmpty) ...[
            const SizedBox(height: AppSpace.lg),
            SectionLabel(l10n.atlasLinkedPeople, color: a.place),
            const SizedBox(height: AppSpace.sm),
            AtlasChipWrap(entities: linked, source: 'atlas_linked', max: 8),
          ],
          if (together.isNotEmpty) ...[
            const SizedBox(height: AppSpace.lg),
            SectionLabel(l10n.atlasTogether, color: a.place),
            const SizedBox(height: AppSpace.sm),
            AtlasChipWrap(entities: together, source: 'atlas_together', max: 8),
          ],
          if (first != null && firstText != null) ...[
            const SizedBox(height: AppSpace.lg),
            SectionLabel(l10n.atlasFirstMention, color: a.place),
            const SizedBox(height: AppSpace.sm),
            _VerseCard(
              text: firstText,
              reference: () {
                final r = AtlasRepository.decode(first);
                return '${_bookAbbrev(r.bookIndex)} ${r.chapter}:${r.verse}';
              }(),
              onTap: () {
                final r = AtlasRepository.decode(first);
                _open(r.bookIndex, r.chapter, r.verse);
              },
            ),
          ],
          if (topBooks.isNotEmpty) ...[
            const SizedBox(height: AppSpace.lg),
            SectionLabel(l10n.atlasAppears(e.refs.length), color: a.place),
            const SizedBox(height: AppSpace.xs),
            for (final entry in topBooks.take(5))
              _BookBar(
                name: _bookName(entry.key),
                count: entry.value.length,
                share: entry.value.length / maxCount,
                onTap: () {
                  final r = AtlasRepository.decode(entry.value.first);
                  _open(r.bookIndex, r.chapter, r.verse);
                },
              ),
          ],
          const SizedBox(height: AppSpace.lg),
          Text(
            l10n.atlasAttribution,
            style: AppTypography.body(size: 11, color: a.textFaint),
          ),
        ],
      ),
    );
  }
}

/// Nome em hebraico ou grego, transliteração e significado.
class _OriginalName extends StatelessWidget {
  final StrongEntry entry;
  final String? meaning;

  const _OriginalName({required this.entry, required this.meaning});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final hebrew = entry.lang.toUpperCase().startsWith('H');
    final meaning = this.meaning;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.sm,
      ),
      decoration: BoxDecoration(
        color: a.insetFill,
        borderRadius: BorderRadius.circular(AppRadii.scene),
        border: Border.all(color: a.insetBorder),
      ),
      child: Row(
        children: [
          Text(
            entry.lemma,
            textDirection: hebrew ? TextDirection.rtl : TextDirection.ltr,
            style: AppTypography.original(
              hebrew: hebrew,
              size: 24,
              color: a.text,
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.translit,
                  style: AppTypography.body(
                    size: 14,
                    weight: FontWeight.w700,
                    color: a.text,
                  ),
                ),
                if (meaning != null)
                  Text(
                    '“$meaning”',
                    style: AppTypography.body(size: 13, color: a.textSecondary),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerseCard extends StatelessWidget {
  final String text;
  final String reference;
  final VoidCallback onTap;

  const _VerseCard({
    required this.text,
    required this.reference,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Material(
      color: a.insetFill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.scene),
        side: BorderSide(color: a.insetBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.scene),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: AppTypography.verse(
                  size: 16,
                  height: 1.5,
                  color: a.text,
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                reference,
                style: AppTypography.body(
                  size: 12,
                  weight: FontWeight.w800,
                  color: a.place,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookBar extends StatelessWidget {
  final String name;
  final int count;
  final double share;
  final VoidCallback onTap;

  const _BookBar({
    required this.name,
    required this.count,
    required this.share,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            SizedBox(
              width: 110,
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  size: 13,
                  weight: FontWeight.w700,
                  color: a.text,
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: share.clamp(0.04, 1.0),
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: a.place.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(AppRadii.hair),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            SizedBox(
              width: 36,
              child: Text(
                '$count',
                textAlign: TextAlign.end,
                style: AppTypography.body(size: 12, color: a.textFaint),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pessoas e lugares de um versículo, no estudo do versículo.
/// Some quando o versículo não nomeia ninguém.
class AtlasVerseSection extends StatelessWidget {
  final int bookIndex;
  final int chapter;
  final int verse;
  final String source;

  const AtlasVerseSection({
    super.key,
    required this.bookIndex,
    required this.chapter,
    required this.verse,
    required this.source,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AtlasData>(
      future: AtlasRepository.instance.load(),
      builder: (context, snap) {
        final data = snap.data;
        if (data == null) return const SizedBox.shrink();
        final found = data.inVerse(bookIndex, chapter, verse);
        if (found.isEmpty) return const SizedBox.shrink();
        final a = Appearance.of(context);
        return Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionLabel(context.l10n.atlasVerseSection, color: a.place),
              const SizedBox(height: AppSpace.sm),
              AtlasChipWrap(entities: found, source: source),
            ],
          ),
        );
      },
    );
  }
}
