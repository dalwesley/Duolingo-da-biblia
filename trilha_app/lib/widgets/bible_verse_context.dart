import 'package:flutter/material.dart';

import '../data/atlas.dart';
import '../data/bible_canonical_groups.dart';
import '../l10n/app_language.dart';
import '../services/bible_service.dart';
import '../services/bible_study_service.dart';
import '../theme/app_theme.dart';
import '../utils/bible_reading_theme.dart';
import '../utils/study_gloss.dart';
import 'act_feel.dart';
import 'atlas_map.dart';
import 'cinematic_icon.dart';
import 'ui_primitives.dart';
import 'verse_study_sheet.dart';

/// Uma palavra do versículo ligada ao original.
class VerseOriginalWord {
  final String word;
  final int tokenPos;
  final String strong;
  final String lemma;
  final String translit;
  final String meaning;
  final bool hebrew;

  const VerseOriginalWord({
    required this.word,
    required this.tokenPos,
    required this.strong,
    this.lemma = '',
    this.translit = '',
    this.meaning = '',
    this.hebrew = false,
  });
}

/// Palavras de conteúdo (substantivo, verbo, adjetivo) do versículo, na
/// ordem do texto, uma por Strong, com forma original e sentido aqui.
/// Nomes próprios ficam com o Atlas.
Future<({List<VerseOriginalWord> words, List<CrossRef> refs})>
verseOriginalStudy(int bookIndex, int chapter, int verse, String text) async {
  final service = BibleStudyService.instance;
  final study = await service.studyVerse(bookIndex, chapter, verse);
  final tokens = study.tokens;
  if (tokens.isEmpty) {
    return (words: const <VerseOriginalWord>[], refs: study.crossRefs);
  }
  final defs = await service.definitionsFor(tokens.map((t) => t.strong));
  final links = verseStudyLinks(text, tokens, definitions: defs);
  final byPos = {for (final t in tokens) t.pos: t};
  final seen = <String>{};
  final picked = <(String, StudyToken)>[];
  for (final l in links) {
    final t = byPos[l.tokenPos];
    if (t == null || !isContentMorph(t.morph)) continue;
    if (l.start < 0 || l.end > text.length || l.start >= l.end) continue;
    if (!seen.add(t.strong)) continue;
    picked.add((text.substring(l.start, l.end), t));
  }
  final entries = await Future.wait([
    for (final (_, t) in picked) service.strong(t.strong),
  ]);
  final words = <VerseOriginalWord>[];
  for (var i = 0; i < picked.length; i++) {
    final (word, t) = picked[i];
    final entry = entries[i];
    final hebrew = t.strong.startsWith('H');
    final view = buildTokenStudyView(
      strong: t.strong,
      morph: t.morph,
      tokenGloss: t.gloss,
      entryGloss: entry?.gloss ?? '',
      definition: entry?.definition ?? '',
      verseText: text,
      hebrew: hebrew,
    );
    words.add(
      VerseOriginalWord(
        word: word,
        tokenPos: t.pos,
        strong: t.strong,
        lemma: entry?.lemma ?? '',
        translit: (entry?.translit.isNotEmpty ?? false)
            ? entry!.translit
            : t.translit,
        meaning: shortSense(
          entry?.definition ?? '',
          fallback: [view.gloss, ...view.otherSenses],
        ),
        hebrew: hebrew,
      ),
    );
  }
  return (words: words, refs: study.crossRefs);
}

/// Sentido curto do verbete: o "1)" da definição (BDB/Thayer em PT), ou o
/// significado do nome (`= "..."` na 1ª linha); sem isso, os sentidos do
/// gloss.
String shortSense(String definition, {List<String> fallback = const []}) {
  final lines = definition.split('\n').map((l) => l.trim()).toList();
  if (lines.isNotEmpty) {
    final name = RegExp(r'=\s*"([^"]+)"').firstMatch(lines.first);
    if (name != null) return name.group(1)!;
  }
  for (final l in lines) {
    final m = RegExp(r'^1\)\s*(.+)$').firstMatch(l);
    if (m != null) return _clip(m.group(1)!);
  }
  final seen = <String>{};
  final parts = <String>[
    for (final f in fallback)
      for (final p in f.split(RegExp(r'[:/,]')))
        if (p.trim().isNotEmpty && seen.add(p.trim().toLowerCase())) p.trim(),
  ];
  return _clip(parts.take(3).join(', '));
}

String _clip(String s) {
  final t = s.trim();
  if (t.length <= 60) return t;
  final cut = t.lastIndexOf(',', 60);
  return cut > 20 ? t.substring(0, cut) : '${t.substring(0, 57)}…';
}

/// Substantivo comum, verbo ou adjetivo. Hebraico: "HC/R/Ncfsc/Sp2ms"
/// (1ª letra = língua, partes por "/"); grego: "N-ASM", "V-AAI-3S".
/// Nome próprio e povo (hebraico Np/Ng, grego -P/-L/PRI) ficam com o Atlas.
bool isContentMorph(String morph) {
  if (morph.isEmpty) return false;
  if (morph.startsWith('H') || morph.startsWith('A')) {
    // Hebraico/aramaico: a primeira letra é a língua — exceto o grego "A-".
    if (!morph.startsWith('A-')) {
      for (final part in morph.substring(1).split('/')) {
        // Np = nome próprio; Npt (SENHOR, títulos divinos) fica.
        if (part.startsWith('Np')) return part.startsWith('Npt');
        if (part.startsWith('Ng')) return false;
        if (part.startsWith('N') || part.startsWith('V')) return true;
        if (part.startsWith('A')) return true;
      }
      return false;
    }
  }
  final head = morph.split('-');
  switch (head.first) {
    case 'N':
      if (head.length > 1 && head[1] == 'PRI') return false;
      final tail = head.length > 2 ? head.last : '';
      return !(tail.startsWith('P') || tail.startsWith('L'));
    case 'V':
    case 'A':
      return true;
  }
  return false;
}

/// Folha do versículo: as palavras do original com o sentido aqui, quem e
/// onde ele nomeia (Atlas) e onde a Bíblia volta a ele.
/// Tudo no toque do versículo — o texto do leitor fica limpo.
class BibleVerseContext extends StatefulWidget {
  final BibleReadingStyle reading;
  final int bookIndex;
  final int chapter;
  final int verse;
  final String text;
  final ValueChanged<AtlasEntity> onEntity;
  final ValueChanged<int> onWord;
  final VoidCallback onAllOriginal;
  final void Function(int bookIndex, int chapter, int verse) onOpenRef;

  /// Âncoras das seções (para rolar até elas de fora).
  final GlobalKey? originalKey;
  final GlobalKey? atlasKey;
  final GlobalKey? refsKey;

  /// Quantos nomes e referências a folha mostra, quando os dois carregam.
  final void Function(int entities, int refs)? onFound;

  const BibleVerseContext({
    super.key,
    required this.reading,
    required this.bookIndex,
    required this.chapter,
    required this.verse,
    required this.text,
    required this.onEntity,
    required this.onWord,
    required this.onAllOriginal,
    required this.onOpenRef,
    this.originalKey,
    this.atlasKey,
    this.refsKey,
    this.onFound,
  });

  @override
  State<BibleVerseContext> createState() => _BibleVerseContextState();
}

class _BibleVerseContextState extends State<BibleVerseContext> {
  static const _maxWords = 5;
  static const _maxRefs = 3;
  static const _maxEntities = 6;
  bool _reported = false;

  /// Conta para fora uma vez, quando Atlas e estudo já chegaram (depois do
  /// quadro: avisar o pai no meio do build não pode).
  void _report() {
    if (_reported || _entities == null || _words == null) return;
    _reported = true;
    final entities = _entities!.length.clamp(0, _maxEntities);
    final refs = _refs.length;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onFound?.call(entities, refs);
    });
  }

  List<AtlasEntity>? _entities;
  List<VerseOriginalWord>? _words;
  List<CrossRef> _refs = const [];
  List<BibleBook> _books = const [];

  @override
  void initState() {
    super.initState();
    final loaded = AtlasRepository.instance.loaded;
    if (loaded != null) {
      _entities = _inVerse(loaded);
    } else {
      AtlasRepository.instance
          .load()
          .then((data) {
            if (mounted) setState(() => _entities = _inVerse(data));
          })
          .catchError((Object _) {
            if (mounted) setState(() => _entities = const []);
          });
    }
    _loadStudy();
  }

  List<AtlasEntity> _inVerse(AtlasData data) =>
      data.inVerse(widget.bookIndex, widget.chapter, widget.verse);

  Future<void> _loadStudy() async {
    try {
      final r = await verseOriginalStudy(
        widget.bookIndex,
        widget.chapter,
        widget.verse,
        widget.text,
      );
      final refs = [...r.refs]..sort((a, b) => b.votes.compareTo(a.votes));
      final books = refs.isEmpty
          ? const <BibleBook>[]
          : await BibleService.instance.books();
      if (!mounted) return;
      setState(() {
        _words = r.words;
        _refs = refs.take(_maxRefs).toList();
        _books = books;
      });
    } catch (_) {
      if (mounted) setState(() => _words = const []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reading = widget.reading;
    final lang = context.l10n.localeName;
    final entities = _entities ?? const <AtlasEntity>[];
    final words = _words;
    final tone = verseTone(widget.bookIndex);
    _report();
    return AnimatedSize(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: AppMotion.enter,
      alignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VerseSheetHeader(
            key: widget.originalKey,
            reading: reading,
            tone: tone,
            label: context.l10n.bibleVerseOriginal,
            trailing: context.l10n.bibleVerseOriginalAll,
            onTrailing: widget.onAllOriginal,
          ),
          if (words == null)
            VerseSheetGroup(
              reading: reading,
              children: const [SizedBox(height: 64)],
            )
          else if (words.isEmpty)
            // Sem ligação palavra a palavra (outra tradução): o todo abre.
            VerseSheetGroup(
              reading: reading,
              children: [
                VerseSheetRow(
                  reading: reading,
                  leading: VerseSheetGlyph(
                    reading: reading,
                    glyph: CinematicGlyph.scroll,
                    hue: verseTone(widget.bookIndex),
                  ),
                  title: context.l10n.bibleVerseStudy,
                  onTap: widget.onAllOriginal,
                ),
              ],
            )
          else
            VerseSheetGroup(
              reading: reading,
              indent: 16,
              children: [
                for (final w in words.take(_maxWords))
                  _WordRow(
                    reading: reading,
                    word: w,
                    onTap: () => widget.onWord(w.tokenPos),
                  ),
              ],
            ),
          if (entities.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xl),
            VerseSheetHeader(
              key: widget.atlasKey,
              reading: reading,
              tone: tone,
              label: context.l10n.atlasVerseSection,
            ),
            VerseSheetGroup(
              reading: reading,
              children: [
                for (final e in entities.take(_maxEntities))
                  VerseSheetRow(
                    reading: reading,
                    leading: e.kind == AtlasKind.person
                        ? _Initial(reading: reading, name: e.displayName(lang))
                        : VerseSheetGlyph(
                            reading: reading,
                            glyph: CinematicGlyph.compass,
                            hue: AppColors.ember,
                          ),
                    title: e.displayName(lang),
                    subtitle: e.displayBrief(lang),
                    onTap: () => widget.onEntity(e),
                  ),
              ],
            ),
          ],
          if (_refs.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xl),
            VerseSheetHeader(
              key: widget.refsKey,
              reading: reading,
              tone: tone,
              label: context.l10n.verseStudyCrossRefs,
            ),
            VerseSheetGroup(
              reading: reading,
              indent: 16,
              children: [
                for (final r in _refs)
                  _RefRow(
                    reading: reading,
                    cite: _cite(r),
                    snippet: _snippet(r),
                    onTap: () =>
                        widget.onOpenRef(r.bookIndex, r.chapter, r.verse),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _cite(CrossRef r) {
    final i = r.bookIndex;
    final name = i >= 0 && i < _books.length
        ? _books[i].name
        : context.l10n.bibleBookFallback(i + 1);
    final end = r.verseEnd != null && r.verseEnd != r.verse
        ? '–${r.verseEnd}'
        : '';
    return '$name ${r.chapter}:${r.verse}$end';
  }

  String _snippet(CrossRef r) {
    final i = r.bookIndex;
    if (i < 0 || i >= _books.length) return '';
    final chapters = _books[i].chapters;
    if (r.chapter < 1 || r.chapter > chapters.length) return '';
    final list = chapters[r.chapter - 1];
    if (r.verse < 1 || r.verse > list.length) return '';
    return list[r.verse - 1];
  }
}

/// Título de seção da folha do versículo, com ação opcional à direita.
/// Um traço na cor do gênero do livro abre o título.
class VerseSheetHeader extends StatelessWidget {
  final BibleReadingStyle reading;
  final String label;
  final Color? tone;
  final String? trailing;
  final VoidCallback? onTrailing;

  const VerseSheetHeader({
    super.key,
    required this.reading,
    required this.label,
    this.tone,
    this.trailing,
    this.onTrailing,
  });

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    final tone = this.tone;
    final toneInk = tone == null ? null : verseHueInk(reading, tone);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, AppSpace.sm),
      child: Row(
        children: [
          if (toneInk != null) ...[
            Container(
              width: 3,
              height: 12,
              decoration: BoxDecoration(
                color: toneInk,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: SectionLabel(
              label,
              color: toneInk == null
                  ? reading.inkMuted
                  : Color.lerp(reading.inkMuted, toneInk, 0.6),
            ),
          ),
          if (trailing != null)
            Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  ActHaptics.tap();
                  onTrailing?.call();
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 0, 6),
                  child: Text(
                    trailing,
                    style: AppTypography.body(
                      size: 13,
                      weight: FontWeight.w700,
                      color: toneInk ?? reading.ink,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Grupo de linhas numa superfície só, com fio entre elas (lista agrupada).
class VerseSheetGroup extends StatelessWidget {
  final BibleReadingStyle reading;
  final List<Widget> children;

  /// Recuo do fio: alinha com o texto (64 = depois do ícone; 16 = sem).
  final double indent;

  const VerseSheetGroup({
    super.key,
    required this.reading,
    required this.children,
    this.indent = 64,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.scene),
      child: DecoratedBox(
        decoration: BoxDecoration(color: verseSheetSurface(reading)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0)
                Padding(
                  padding: EdgeInsets.only(left: indent),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: reading.ink.withValues(alpha: 0.08),
                  ),
                ),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

/// Superfície dos grupos: um degrau acima do papel, sem borda.
Color verseSheetSurface(BibleReadingStyle reading) =>
    reading.chipFill.withValues(alpha: reading.isDay ? 0.75 : 0.55);

/// Cor do gênero do livro (a mesma das estantes da aba Bíblia).
Color verseTone(int bookIndex) =>
    BibleCanonicalGroups.toneOf(bookIndex) ?? AppRoles.navBible;

/// Matiz como tinta no papel: no papel claro desce para um tom fundo,
/// senão o pastel some no branco.
Color verseHueInk(BibleReadingStyle reading, Color hue) =>
    reading.isDay ? Color.lerp(hue, const Color(0xFF101010), 0.42)! : hue;

/// Poço suave da matiz (fundo do ícone), legível em todo papel.
Color verseHueWell(BibleReadingStyle reading, Color hue, {bool lit = false}) =>
    hue.withValues(
      alpha: lit
          ? (reading.isDay ? 0.32 : 0.30)
          : (reading.isDay ? 0.20 : 0.16),
    );

/// Ícone à esquerda da linha: glifo num poço de 36, na matiz da linha.
class VerseSheetGlyph extends StatelessWidget {
  final BibleReadingStyle reading;
  final CinematicGlyph glyph;
  final Color? hue;

  const VerseSheetGlyph({
    super.key,
    required this.reading,
    required this.glyph,
    this.hue,
  });

  @override
  Widget build(BuildContext context) {
    final hue = this.hue;
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: hue == null
            ? reading.ink.withValues(alpha: 0.07)
            : verseHueWell(reading, hue),
        borderRadius: BorderRadius.circular(AppRadii.scene),
      ),
      child: CinematicIcon(
        glyph: glyph,
        size: AppMetrics.iconSm,
        accent: hue == null ? reading.ink : verseHueInk(reading, hue),
        framed: false,
      ),
    );
  }
}

/// Linha da lista agrupada: ícone, título, subtítulo e seta.
class VerseSheetRow extends StatelessWidget {
  final BibleReadingStyle reading;
  final Widget leading;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const VerseSheetRow({
    super.key,
    required this.reading,
    required this.leading,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return _Tap(
      onTap: onTap,
      label: title,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      size: 15,
                      weight: FontWeight.w700,
                      color: reading.ink,
                    ),
                  ),
                  if (subtitle != null && subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(
                        size: 13,
                        weight: FontWeight.w500,
                        height: 1.3,
                        color: reading.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: reading.inkMuted.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
    );
  }
}

/// Palavra do original: tradução e sentido à esquerda, hebraico/grego e
/// transliteração à direita — como um verbete.
class _WordRow extends StatelessWidget {
  final BibleReadingStyle reading;
  final VerseOriginalWord word;
  final VoidCallback onTap;

  const _WordRow({
    required this.reading,
    required this.word,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final meaning = word.meaning;
    final same = meaning.toLowerCase() == word.word.toLowerCase();
    return _Tap(
      onTap: onTap,
      label: word.word,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    word.word,
                    style: AppTypography.verse(
                      size: 18,
                      height: 1.2,
                      weight: FontWeight.w600,
                      color: reading.ink,
                    ),
                  ),
                  if (meaning.isNotEmpty && !same) ...[
                    const SizedBox(height: 2),
                    Text(
                      meaning,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(
                        size: 13,
                        weight: FontWeight.w500,
                        height: 1.3,
                        color: reading.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (word.lemma.isNotEmpty)
                  Text(
                    word.lemma,
                    textDirection: word.hebrew
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    style: AppTypography.original(
                      hebrew: word.hebrew,
                      size: 24,
                      weight: FontWeight.w600,
                    ).copyWith(color: reading.linkInk, height: 1.2),
                  ),
                if (word.translit.isNotEmpty)
                  Text(
                    word.translit,
                    style: AppTypography.body(
                      size: 12,
                      weight: FontWeight.w500,
                      color: reading.inkMuted,
                    ).copyWith(fontStyle: FontStyle.italic),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Referência cruzada: citação pequena e o texto do versículo.
class _RefRow extends StatelessWidget {
  final BibleReadingStyle reading;
  final String cite;
  final String snippet;
  final VoidCallback onTap;

  const _RefRow({
    required this.reading,
    required this.cite,
    required this.snippet,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _Tap(
      onTap: onTap,
      label: cite,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cite,
                    style: AppTypography.body(
                      size: 13,
                      weight: FontWeight.w700,
                      color: reading.linkInk,
                    ),
                  ),
                  if (snippet.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      snippet,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.verse(
                        size: 16,
                        height: 1.35,
                        weight: FontWeight.w500,
                        color: reading.ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: reading.inkMuted.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inicial da pessoa num círculo (retrato), no lugar do ícone. Cada nome
/// tem sempre a mesma matiz, para a mesma pessoa se reconhecer.
class _Initial extends StatelessWidget {
  final BibleReadingStyle reading;
  final String name;

  const _Initial({required this.reading, required this.name});

  static const _hues = [
    AppColors.coral,
    AppColors.cedar,
    AppColors.sky,
    AppColors.orchid,
    AppColors.sprout,
    AppColors.clay,
  ];

  @override
  Widget build(BuildContext context) {
    final letter = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    final hue =
        _hues[name.codeUnits.fold<int>(0, (a, c) => a + c) % _hues.length];
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: verseHueWell(reading, hue),
        shape: BoxShape.circle,
        border: Border.all(
          color: verseHueInk(reading, hue).withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        letter,
        style: AppTypography.verse(
          size: 18,
          height: 1,
          weight: FontWeight.w700,
          color: verseHueInk(reading, hue),
        ),
      ),
    );
  }
}

/// Toque com tinta da linha inteira.
class _Tap extends StatelessWidget {
  final VoidCallback onTap;
  final String label;
  final Widget child;

  const _Tap({required this.onTap, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            ActHaptics.tap();
            onTap();
          },
          child: child,
        ),
      ),
    );
  }
}

/// Uma ficha de [VerseActionGroup].
class VerseActionTile {
  final CinematicGlyph glyph;
  final Color hue;
  final String label;
  final String detail;

  /// Feito (guardado, anotado): contorno cheio na cor.
  final bool lit;

  /// Sem nada para mostrar: a ficha apaga e não toca.
  final bool enabled;
  final VoidCallback onTap;

  const VerseActionTile({
    required this.glyph,
    required this.hue,
    required this.label,
    required this.detail,
    required this.onTap,
    this.lit = false,
    this.enabled = true,
  });
}

/// Painel com título, frase e três fichas lado a lado — o mesmo desenho
/// das arenas do Desafio ([StageStepTile]), no papel da leitura.
class VerseActionGroup extends StatelessWidget {
  final BibleReadingStyle reading;
  final String title;
  final String body;
  final List<VerseActionTile> tiles;

  const VerseActionGroup({
    super.key,
    required this.reading,
    required this.title,
    required this.body,
    required this.tiles,
  });

  @override
  Widget build(BuildContext context) {
    final panel = Color.alphaBlend(verseSheetSurface(reading), reading.page);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(AppRadii.scene),
        border: Border.all(color: reading.ink.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              title,
              style: AppTypography.display(
                size: 20,
                weight: FontWeight.w700,
                color: reading.ink,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              body,
              style: AppTypography.body(
                size: 14,
                weight: FontWeight.w500,
                height: 1.3,
                color: reading.inkMuted,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, t) in tiles.indexed) ...[
                  if (i > 0) const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: _ActionTile(reading: reading, base: panel, tile: t),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final BibleReadingStyle reading;
  final Color base;
  final VerseActionTile tile;

  const _ActionTile({
    required this.reading,
    required this.base,
    required this.tile,
  });

  @override
  Widget build(BuildContext context) {
    final t = tile;
    final night = !reading.isDay;
    final veil = night ? 0.22 : 0.16;
    final edge = night ? t.hue : verseHueInk(reading, t.hue);
    final seal = night ? t.hue : Color.lerp(t.hue, Colors.black, 0.18)!;
    final radius = BorderRadius.circular(AppRadii.scene);
    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: AppMotion.enter,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(base, t.hue, t.lit ? veil * 1.6 : veil)!,
            Color.lerp(base, t.hue, veil * 0.4)!,
          ],
        ),
        border: Border.all(
          color: t.lit ? edge : edge.withValues(alpha: 0.6),
          width: t.lit ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: night ? 0.28 : 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: t.enabled
              ? () {
                  ActHaptics.tap();
                  t.onTap();
                }
              : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
            child: Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: seal,
                    border: Border.all(
                      color: Color.lerp(seal, Colors.white, 0.35)!,
                    ),
                  ),
                  child: CinematicIcon(
                    glyph: t.glyph,
                    size: 16,
                    accent: Colors.white,
                    framed: false,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  t.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(
                    letterSpacing: 0,
                    color: reading.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  t.detail,
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    size: 12,
                    height: 1.25,
                    weight: FontWeight.w600,
                    color: reading.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: t.enabled,
      label: '${t.label}. ${t.detail}',
      excludeSemantics: true,
      child: t.enabled ? card : Opacity(opacity: 0.45, child: card),
    );
  }
}

/// Topo da folha do versículo: gênero do livro na sua cor, a citação e o
/// versículo como citação destacada (fio e aspas na cor do gênero).
class VerseSheetHero extends StatelessWidget {
  final BibleReadingStyle reading;
  final int bookIndex;
  final String citation;
  final String text;

  /// Entre a citação e o versículo (o mapa, quando há lugar).
  final Widget? middle;

  const VerseSheetHero({
    super.key,
    required this.reading,
    required this.bookIndex,
    required this.citation,
    required this.text,
    this.middle,
  });

  @override
  Widget build(BuildContext context) {
    final group = BibleCanonicalGroups.ofBook(bookIndex);
    final tone = verseTone(bookIndex);
    final toneInk = verseHueInk(reading, tone);
    final middle = this.middle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (group != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: toneInk,
                    shape: BoxShape.circle,
                    boxShadow: reading.isDay
                        ? null
                        : [
                            BoxShadow(
                              color: tone.withValues(alpha: 0.6),
                              blurRadius: 8,
                            ),
                          ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SectionLabel(
                    '${group.title} · ${group.blurb}',
                    color: toneInk,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
        Text(
          citation,
          style: AppTypography.display(
            size: 26,
            weight: FontWeight.w700,
            color: reading.ink,
          ),
        ),
        const SizedBox(height: AppSpace.md),
        ?middle,
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.scene),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tone.withValues(alpha: reading.isDay ? 0.20 : 0.16),
                  tone.withValues(alpha: reading.isDay ? 0.06 : 0.04),
                ],
              ),
              border: Border(left: BorderSide(color: toneInk, width: 3)),
            ),
            child: Stack(
              children: [
                // Aspas grandes, quase marca d'água, no canto.
                Positioned(
                  right: 10,
                  top: -14,
                  child: ExcludeSemantics(
                    child: Text(
                      '\u201D',
                      style: AppTypography.verse(
                        size: 96,
                        height: 1,
                        weight: FontWeight.w700,
                        color: toneInk.withValues(alpha: 0.22),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 20, 18),
                  child: Text(
                    text,
                    style: AppTypography.verse(
                      size: 20,
                      height: 1.45,
                      weight: reading.isDay ? FontWeight.w500 : FontWeight.w600,
                      color: reading.isDay
                          ? reading.ink
                          : BibleReadingStyle.nightVerseInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Mapa dos lugares que o versículo nomeia, no topo da folha. Sem lugar
/// com coordenada, não ocupa espaço.
class BibleVerseMap extends StatefulWidget {
  final BibleReadingStyle reading;
  final int bookIndex;
  final int chapter;
  final int verse;

  const BibleVerseMap({
    super.key,
    required this.reading,
    required this.bookIndex,
    required this.chapter,
    required this.verse,
  });

  @override
  State<BibleVerseMap> createState() => _BibleVerseMapState();
}

class _BibleVerseMapState extends State<BibleVerseMap> {
  List<AtlasEntity> _places = const [];

  @override
  void initState() {
    super.initState();
    final loaded = AtlasRepository.instance.loaded;
    if (loaded != null) {
      _places = _pick(loaded);
    } else {
      AtlasRepository.instance
          .load()
          .then((data) {
            if (mounted) setState(() => _places = _pick(data));
          })
          .catchError((Object _) {});
    }
  }

  List<AtlasEntity> _pick(AtlasData data) => data
      .inVerse(widget.bookIndex, widget.chapter, widget.verse)
      .where((e) => e.kind == AtlasKind.place && e.hasCoords)
      .toList();

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: AppMotion.enter,
      alignment: Alignment.topCenter,
      child: _places.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(
                top: AppSpace.xs,
                bottom: AppSpace.md,
              ),
              child: AtlasMiniMap(
                focus: _places,
                height: 170,
                dark: !widget.reading.isDay,
              ),
            ),
    );
  }
}
