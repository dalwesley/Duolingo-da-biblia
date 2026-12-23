import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../l10n/app_language.dart';
import '../l10n/l10n_global.dart';

import '../services/analytics_service.dart';
import '../services/bible_service.dart';
import '../services/bible_study_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../utils/answer_phrase.dart';
import '../utils/appearance.dart';
import '../utils/morphology.dart';
import '../utils/strong_id.dart';
import '../utils/strong_text.dart';
import '../utils/study_gloss.dart';
import 'act_feel.dart';
import 'app_sheet.dart';
import 'atlas_sheets.dart';
import 'cinematic_icon.dart';
import 'app_segmented_tabs.dart';
import 'ui_primitives.dart';

Future<void> showVerseStudySheet(
  BuildContext context, {
  required int bookIndex,
  required String bookName,
  required int chapter,
  required int verse,
  required String text,
  required String source,
  void Function(int bookIndex, int chapter, int verse)? onOpenRef,

  /// Palavra do original já selecionada (toque numa palavra no leitor).
  int? initialTokenPos,
}) {
  unawaited(
    AnalyticsService.instance.logEvent('verse_study_open', {
      'source': source,
      'book_index': bookIndex,
    }),
  );
  return showAppSheet<void>(
    context,
    builder: (_) => _VerseStudySheet(
      bookIndex: bookIndex,
      bookName: bookName,
      chapter: chapter,
      verse: verse,
      text: text,
      source: source,
      onOpenRef: onOpenRef,
      initialTokenPos: initialTokenPos,
    ),
  );
}

/// Palavras da tradução ligadas a um token do original (interlinear
/// reverso). Mesma ligação que a folha de estudo usa; o leitor da Bíblia
/// marca essas palavras.
///
/// [definitions] (Strong → definição) ajuda a achar a palavra quando a TB
/// usa outro sinônimo ("trevas" para o gloss "escuridão").
List<VerseWordLink> verseStudyLinks(
  String text,
  List<StudyToken> tokens, {
  Map<String, String> definitions = const {},
}) {
  return linkVerseToTokens(text, [
    for (final t in tokens)
      if (!isPunctuationStrong(t.strong))
        TokenNeedle(
          t.pos,
          buildTokenStudyView(
            strong: t.strong,
            morph: t.morph,
            tokenGloss: t.gloss,
            definition: definitions[t.strong] ?? '',
            verseText: text,
            hebrew: _isHebrew(t, null),
          ).needles,
        ),
  ]);
}

/// Abre o estudo Strong a partir de uma referência textual ("Êxodo 16:4").
Future<void> showVerseStudyFromReference(
  BuildContext context,
  String reference, {
  required String source,
}) async {
  final ref = await BibleService.instance.resolve(reference);
  if (ref == null || !context.mounted) return;

  final books = await BibleService.instance.books();
  if (!context.mounted) return;
  if (ref.bookIndex < 0 || ref.bookIndex >= books.length) return;

  final book = books[ref.bookIndex];
  final verse = ref.verseStart ?? 1;
  final text =
      await BibleService.instance.verseText(book.abbrev, ref.chapter, verse) ??
      '';
  if (!context.mounted) return;

  await showVerseStudySheet(
    context,
    bookIndex: ref.bookIndex,
    bookName: book.name,
    chapter: ref.chapter,
    verse: verse,
    text: text,
    source: source,
  );
}

/// Prévia de referência: lê o versículo sem sair do estudo.
Future<void> showVersePreviewDialog(
  BuildContext context, {
  required int bookIndex,
  required int chapter,
  required int verse,
  int? verseEnd,
  void Function(int bookIndex, int chapter, int verse)? onGoToText,
}) async {
  final books = await BibleService.instance.books();
  if (!context.mounted) return;

  final name = (bookIndex >= 0 && bookIndex < books.length)
      ? books[bookIndex].name
      : context.l10n.bibleBookFallback(bookIndex + 1);
  final end = verseEnd != null && verseEnd != verse ? verseEnd : verse;

  final verses = <String>[];
  if (bookIndex >= 0 && bookIndex < books.length) {
    final chapters = books[bookIndex].chapters;
    if (chapter >= 1 && chapter <= chapters.length) {
      final list = chapters[chapter - 1];
      for (var v = verse; v <= end && v <= list.length; v++) {
        verses.add(list[v - 1]);
      }
    }
  }

  final refLabel = end != verse
      ? '$name $chapter:$verse–$end'
      : '$name $chapter:$verse';

  await showAppDialog<void>(
    context,
    builder: (ctx) {
      final a = Appearance.of(ctx);
      return AppDialog(
        title: refLabel,
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.5,
          ),
          child: SingleChildScrollView(
            child: verses.isEmpty
                ? Text(
                    ctx.l10n.verseStudyVerseUnavailable,
                    style: AppTypography.body(
                      color: a.textSecondary,
                      height: 1.35,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < verses.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        if (verses.length > 1)
                          Text(
                            '${verse + i}',
                            style: AppTypography.label(
                              size: 11,
                              color: a.textFaint,
                            ),
                          ),
                        Text(
                          verses[i],
                          style: AppTypography.verse(
                            size: 20,
                            height: 1.45,
                            weight: FontWeight.w600,
                            color: a.text,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Text(
                        BibleService.translationName,
                        style: AppTypography.body(size: 11, color: a.textFaint),
                      ),
                    ],
                  ),
          ),
        ),
        actions: [
          TextCta(label: ctx.l10n.commonClose, onTap: () => Navigator.pop(ctx)),
          CopperCta(
            label: ctx.l10n.verseStudyGoToText,
            onTap: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
              onGoToText?.call(bookIndex, chapter, verse);
            },
            trailing: null,
            dense: true,
          ),
        ],
      );
    },
  );
}

class _StudyPayload {
  final VerseStudy study;
  final List<BibleBook> books;

  const _StudyPayload({required this.study, required this.books});
}

class _VerseStudySheet extends StatefulWidget {
  final int bookIndex;
  final String bookName;
  final int chapter;
  final int verse;
  final String text;

  /// De onde o estudo foi aberto (analytics).
  final String source;
  final void Function(int bookIndex, int chapter, int verse)? onOpenRef;
  final int? initialTokenPos;

  const _VerseStudySheet({
    required this.bookIndex,
    required this.bookName,
    required this.chapter,
    required this.verse,
    required this.text,
    required this.source,
    this.onOpenRef,
    this.initialTokenPos,
  });

  @override
  State<_VerseStudySheet> createState() => _VerseStudySheetState();
}

class _VerseStudySheetState extends State<_VerseStudySheet> {
  late Future<_StudyPayload> _future;
  StudyToken? _selected;
  StrongStudy? _strong;
  bool _loadingStrong = false;
  int _tab = 0;
  int? _filterBook;
  List<ConcordanceHit> _filterHits = const [];
  bool _copied = false;
  bool _interlinear = false;
  final _tokenKeys = <int, GlobalKey>{};

  String get _ref => '${widget.bookName} ${widget.chapter}:${widget.verse}';

  static const _tabIds = ['word', 'uses', 'links'];

  void _setTab(int i) {
    if (i == _tab) return;
    setState(() => _tab = i);
    unawaited(
      AnalyticsService.instance.logEvent('verse_study_tab', {
        'tab': _tabIds[i],
        'source': widget.source,
      }),
    );
  }

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    // Fechar a folha cala o "Ouvir o original" — mas não o capítulo que o
    // leitor está lendo em voz alta por trás (sequência).
    if (TtsService.instance.sequenceKey == null) {
      unawaited(TtsService.instance.stop());
    }
    super.dispose();
  }

  Future<_StudyPayload> _load() async {
    final study = await BibleStudyService.instance.studyVerse(
      widget.bookIndex,
      widget.chapter,
      widget.verse,
    );
    final books = await BibleService.instance.books();
    _defs = await BibleStudyService.instance.definitionsFor([
      for (final t in study.tokens) t.strong,
    ]);
    final wanted = widget.initialTokenPos;
    final preferred =
        (wanted == null
            ? null
            : study.tokens.where((t) => t.pos == wanted).firstOrNull) ??
        _firstContentToken(study.tokens);
    if (preferred != null) {
      _selected = preferred;
      _loadingStrong = true;
      unawaited(_fillStrong(preferred));
    }
    return _StudyPayload(study: study, books: books);
  }

  StudyToken? _firstContentToken(List<StudyToken> tokens) {
    final links = _verseLinks(tokens);
    if (links.isNotEmpty) {
      final pos = links.first.tokenPos;
      for (final t in tokens) {
        if (t.pos == pos) return t;
      }
    }
    final loc = L10n.current;
    final skip = {
      loc.morphPrep,
      loc.morphArticle,
      loc.morphConjunction,
      loc.morphConjConsecutive,
      loc.morphObjectMarker,
      loc.morphAdverb,
      loc.morphParticle,
      loc.morphRelativeParticle,
      loc.morphNegativeParticle,
      loc.morphDemonstrativeArticle,
      loc.morphInterjection,
    };
    for (final t in tokens) {
      if (t.strong.isEmpty || isPunctuationStrong(t.strong)) continue;
      if (isExtendedStrong(t.strong)) continue;
      final chips = morphologyChips(t.morph.isNotEmpty ? t.morph : null);
      if (chips.isEmpty || !skip.contains(chips.first)) return t;
    }
    return tokens.isEmpty ? null : tokens.first;
  }

  Future<void> _selectToken(StudyToken token) async {
    if (_selected?.pos == token.pos && !_loadingStrong) return;
    ActHaptics.tap();
    setState(() {
      _selected = token;
      _loadingStrong = true;
      _strong = null;
      _filterBook = null;
      _filterHits = const [];
      _copied = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final tokenCtx = _tokenKeys[token.pos]?.currentContext;
      if (tokenCtx != null) {
        Scrollable.ensureVisible(
          tokenCtx,
          alignment: 0.45,
          duration: AppMotion.standard,
          curve: AppMotion.enter,
        );
      }
    });
    await _fillStrong(token);
  }

  Future<void> _fillStrong(StudyToken token) async {
    final study = await BibleStudyService.instance.studyStrong(
      token.strong,
      bookIndex: widget.bookIndex,
      chapter: widget.chapter,
      verse: widget.verse,
    );
    if (!mounted || _selected?.pos != token.pos) return;
    setState(() {
      _strong = study;
      _loadingStrong = false;
    });
  }

  Future<void> _filterConcordBook(int bookIndex) async {
    ActHaptics.tap();
    if (bookIndex == widget.bookIndex) {
      setState(() {
        _filterBook = bookIndex;
        _filterHits = _strong?.nearby ?? const [];
      });
      return;
    }
    setState(() => _filterBook = bookIndex);
    final token = _selected;
    if (token == null) return;
    final hits = await BibleStudyService.instance.concordanceInBook(
      token.strong,
      bookIndex,
      limit: 40,
    );
    // Toques rápidos em dois livros: a resposta antiga não sobrescreve.
    if (!mounted || _selected?.pos != token.pos || _filterBook != bookIndex) {
      return;
    }
    setState(() => _filterHits = hits);
  }

  void _openRef(int bookIndex, int chapter, int verse, {int? verseEnd}) {
    unawaited(
      AnalyticsService.instance.logEvent('verse_study_ref_open', {
        'tab': _tabIds[_tab],
        'source': widget.source,
      }),
    );
    showVersePreviewDialog(
      context,
      bookIndex: bookIndex,
      chapter: chapter,
      verse: verse,
      verseEnd: verseEnd,
      onGoToText: widget.onOpenRef,
    );
  }

  Future<void> _copyStrong(String id) async {
    await Clipboard.setData(ClipboardData(text: id));
    ActHaptics.light();
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (mounted) setState(() => _copied = false);
  }

  Future<void> _shareStrong(StudyToken token, StrongEntry? entry) async {
    final view = _viewFor(token, entry);
    final lemma = (entry?.lemma.isNotEmpty == true)
        ? entry!.lemma
        : token.surface;
    final translit = (entry?.translit.isNotEmpty == true)
        ? entry!.translit
        : token.translit;
    final gloss = view.gloss.isNotEmpty ? view.gloss : token.gloss;
    final body = [
      lemma,
      if (translit.isNotEmpty) translit,
      '${token.strong}${gloss.isNotEmpty ? ' · $gloss' : ''}',
      '',
      context.l10n.bibleShareVia(_ref),
    ].join('\n');
    await SharePlus.instance.share(
      ShareParams(text: body, subject: '${token.strong} — $_ref'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    // Mesma altura total de antes: alça, margens e área segura do painel
    // saem da conta do conteúdo.
    final height = MediaQuery.sizeOf(context).height * 0.92 - bottom - 40;
    final a = Appearance.of(context);

    return AppSheetPanel(
      padding: const EdgeInsets.only(top: AppSpace.sm),
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 6, 4),
              child: Row(
                children: [
                  Expanded(
                    child: AppSheetHeader(
                      eyebrow: context.l10n.verseStudyEyebrow,
                      title: _ref,
                    ),
                  ),
                  AppCloseButton(onPressed: () => Navigator.pop(context)),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<_StudyPayload>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const _StudyLoading();
                  }
                  if (snap.hasError) {
                    final err = snap.error.toString();
                    final needsRestart = err.contains('MissingPluginException');
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          needsRestart
                              ? context.l10n.verseStudyNeedsRestart
                              : context.l10n.verseStudyLoadFailed,
                          textAlign: TextAlign.center,
                          style: AppTypography.body(
                            color: a.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    );
                  }
                  final payload = snap.data!;
                  final study = payload.study;
                  final books = payload.books;
                  if (study.tokens.isEmpty && study.crossRefs.isEmpty) {
                    return Center(
                      child: Text(
                        context.l10n.verseStudyNoData,
                        style: AppTypography.body(color: a.textFaint),
                      ),
                    );
                  }

                  final links = _verseLinks(study.tokens);
                  final needlesByPos = _needles;
                  final verseWordByPos = <int, String>{
                    for (final l in links)
                      l.tokenPos: widget.text.substring(l.start, l.end),
                  };
                  void selectPos(int pos) {
                    for (final t in study.tokens) {
                      if (t.pos == pos) {
                        _selectToken(t);
                        break;
                      }
                    }
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (study.tokens.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                            child: AppSegmentedTabs(
                              index: _interlinear ? 1 : 0,
                              accent: AppRoles.presence,
                              onChanged: (i) {
                                ActHaptics.tap();
                                setState(() => _interlinear = i == 1);
                              },
                              items: [
                                (
                                  label: context.l10n.verseStudyViewVerse,
                                  glyph: null,
                                  mark: null,
                                  alert: false,
                                ),
                                (
                                  label: context.l10n.verseStudyViewInterlinear,
                                  glyph: null,
                                  mark: null,
                                  alert: false,
                                ),
                              ],
                            ),
                          ),
                        if (_interlinear && study.tokens.isNotEmpty)
                          _InterlinearBoard(
                            tokens: study.tokens,
                            verseWordByPos: verseWordByPos,
                            verseText: widget.text,
                            selectedPos: _selected?.pos,
                            tokenKeys: _tokenKeys,
                            onSelect: _selectToken,
                          )
                        else ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
                            child: _VerseQuote(
                              text: widget.text,
                              links: links,
                              needlesByPos: needlesByPos,
                              selectedPos: _selected?.pos,
                              accent: a.selected,
                              onSelectPos: selectPos,
                            ),
                          ),
                          if (study.tokens.isNotEmpty)
                            _WordRibbon(
                              tokens: study.tokens,
                              verseText: widget.text,
                              verseWordByPos: verseWordByPos,
                              selectedPos: _selected?.pos,
                              tokenKeys: _tokenKeys,
                              onSelect: _selectToken,
                            ),
                        ],
                        if (_selected != null)
                          _StudyTabs(
                            index: _tab,
                            xrefCount: study.crossRefs.length,
                            occ: _strong?.occurrences,
                            onChanged: _setTab,
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_selected != null)
                                _tabBody(
                                  study,
                                  books,
                                  verseWord: verseWordByPos[_selected!.pos],
                                )
                              else if (study.tokens.isNotEmpty)
                                const _EmptyStudyHint(),
                              AtlasVerseSection(
                                bookIndex: widget.bookIndex,
                                chapter: widget.chapter,
                                verse: widget.verse,
                                source: 'verse_study',
                              ),
                              if (_selected == null &&
                                  study.crossRefs.isNotEmpty) ...[
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    SectionLabel(
                                      context.l10n.verseStudyCrossRefs,
                                    ),
                                    const SizedBox(width: 8),
                                    CountBadge(
                                      '${study.crossRefs.length}',
                                      filled: false,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ..._crossRefTiles(study.crossRefs, books),
                              ],
                              const SizedBox(height: 18),
                              Text(
                                BibleStudyService.attribution,
                                style: AppTypography.body(
                                  size: 11,
                                  height: 1.4,
                                  color: a.textFaint,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tom do painel da palavra — neutro (chrome) em hebraico e grego; a
  /// língua já aparece na escrita, não precisa de cor própria.
  Color _langAccent() => Appearance.of(context).chrome;

  TokenStudyView _viewFor(StudyToken token, StrongEntry? entry) {
    return buildTokenStudyView(
      strong: token.strong,
      morph: token.morph,
      tokenGloss: token.gloss,
      entryGloss: entry?.gloss ?? '',
      definition: entry?.definition ?? '',
      verseText: widget.text,
      hebrew: _isHebrew(token, entry),
    );
  }

  /// Definições dos tokens do versículo: a ligação usa as mesmas que o
  /// leitor, então as palavras marcadas lá e aqui são as mesmas.
  Map<String, String> _defs = const {};

  List<StudyToken>? _linksFor;
  List<VerseWordLink> _links = const [];
  Map<int, List<String>> _needles = const {};

  /// Same tokens and definitions every build: computed once, not on each
  /// tap (the linking is the slow part of opening the sheet).
  void _memoLinks(List<StudyToken> tokens) {
    if (identical(tokens, _linksFor)) return;
    _linksFor = tokens;
    _links = verseStudyLinks(widget.text, tokens, definitions: _defs);
    _needles = {
      for (final t in tokens)
        if (!isPunctuationStrong(t.strong)) t.pos: _viewFor(t, null).needles,
    };
  }

  List<VerseWordLink> _verseLinks(List<StudyToken> tokens) {
    _memoLinks(tokens);
    return _links;
  }

  Widget _tabBody(
    VerseStudy study,
    List<BibleBook> books, {
    String? verseWord,
  }) {
    final token = _selected!;
    final entry = _strong?.entry;
    final loading = _loadingStrong;
    final accent = _langAccent();
    switch (_tab) {
      case 1:
        return _ConcordancePane(
          token: token,
          study: _strong,
          view: _viewFor(token, entry),
          loading: loading,
          books: books,
          currentBook: widget.bookIndex,
          currentRef: _ref,
          filterBook: _filterBook,
          filterHits: _filterHits,
          accent: accent,
          onFilterBook: _filterConcordBook,
          onClearFilter: () => setState(() {
            _filterBook = null;
            _filterHits = const [];
          }),
          onOpenHit: (h) => _openRef(h.bookIndex, h.chapter, h.verse),
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SectionLabel(context.l10n.verseStudyCrossRefs),
                const SizedBox(width: 8),
                CountBadge('${study.crossRefs.length}', filled: false),
              ],
            ),
            const SizedBox(height: 10),
            if (study.crossRefs.isEmpty)
              Text(
                context.l10n.verseStudyNoCrossRefs,
                style: AppTypography.body(
                  size: 13,
                  color: Appearance.of(context).textFaint,
                ),
              )
            else
              ..._crossRefTiles(study.crossRefs, books),
          ],
        );
      default:
        return _WordPane(
          token: token,
          entry: entry,
          loading: loading,
          study: _strong,
          view: _viewFor(token, entry),
          verseWord: verseWord,
          books: books,
          copied: _copied,
          accent: accent,
          onCopy: () => _copyStrong(token.strong),
          onShare: () => _shareStrong(token, entry),
          onOpenHit: (h) => _openRef(h.bookIndex, h.chapter, h.verse),
        );
    }
  }

  List<Widget> _crossRefTiles(List<CrossRef> refs, List<BibleBook> books) {
    final maxVotes = refs.fold<int>(0, (m, r) => r.votes > m ? r.votes : m);
    return [
      for (final r in refs)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _CrossRefTile(
            label: _cite(books, r.bookIndex, r.chapter, r.verse, r.verseEnd),
            snippet: _verseSnippet(books, r.bookIndex, r.chapter, r.verse),
            strength: maxVotes <= 0 ? 0 : r.votes / maxVotes,
            onTap: () =>
                _openRef(r.bookIndex, r.chapter, r.verse, verseEnd: r.verseEnd),
          ),
        ),
    ];
  }
}

class _StudyLoading extends StatelessWidget {
  const _StudyLoading();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppSpinner(),
          const SizedBox(height: 14),
          Text(
            context.l10n.verseStudyLoading,
            style: AppTypography.body(
              size: 13,
              color: Appearance.of(context).textFaint,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerseQuote extends StatefulWidget {
  final String text;
  final List<VerseWordLink> links;
  final Map<int, List<String>> needlesByPos;
  final int? selectedPos;
  final Color accent;
  final ValueChanged<int> onSelectPos;

  const _VerseQuote({
    required this.text,
    required this.links,
    required this.needlesByPos,
    required this.selectedPos,
    required this.accent,
    required this.onSelectPos,
  });

  @override
  State<_VerseQuote> createState() => _VerseQuoteState();
}

class _VerseQuoteState extends State<_VerseQuote> {
  final _taps = <TapGestureRecognizer>[];

  @override
  void dispose() {
    for (final r in _taps) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final base = AppTypography.verse(
      size: 20,
      height: 1.42,
      weight: FontWeight.w600,
      color: a.text,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 3,
          height: 48,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            color: widget.accent,
            borderRadius: BorderRadius.circular(AppRadii.hair),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text.rich(
            _spans(base),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  int? _tokenPosForWord(String word, int start) {
    for (final link in widget.links) {
      if (link.start == start) return link.tokenPos;
    }
    var bestPos = -1;
    var bestScore = 0;
    for (final e in widget.needlesByPos.entries) {
      var score = 0;
      for (final n in e.value) {
        if (!wordMatchesNeedle(word, n)) continue;
        final s = foldKey(word) == foldKey(n) ? 10 : 7;
        if (s > score) score = s;
      }
      if (score > bestScore) {
        bestScore = score;
        bestPos = e.key;
      }
    }
    return bestPos >= 0 ? bestPos : null;
  }

  TextSpan _spans(TextStyle base) {
    final a = Appearance.of(context);
    for (final r in _taps) {
      r.dispose();
    }
    _taps.clear();

    final linkByStart = <int, VerseWordLink>{
      for (final l in widget.links) l.start: l,
    };
    final wordRe = RegExp(r'[\p{L}\p{M}]+', unicode: true);
    final words = wordRe.allMatches(widget.text).toList();
    if (words.isEmpty) {
      return TextSpan(text: widget.text, style: base);
    }

    final posByWord = <int?>[
      for (final m in words)
        linkByStart[m.start]?.tokenPos ??
            _tokenPosForWord(m.group(0)!, m.start),
    ];
    // Palavras sem token próprio ("Que haja", "e houve", "a terra") vêm de
    // prefixos/modos do original: herdam o token da palavra vizinha (a
    // seguinte primeiro) quando só há espaço ou aspas entre elas.
    bool glued(int i, int j) => !RegExp(
      r'[.,;:!?()\[\]—–-]',
    ).hasMatch(widget.text.substring(words[i].end, words[j].start));
    final filled = [...posByWord];
    for (var i = 0; i < words.length; i++) {
      if (filled[i] != null) continue;
      if (i + 1 < words.length && posByWord[i + 1] != null && glued(i, i + 1)) {
        filled[i] = posByWord[i + 1];
      } else if (i > 0 && posByWord[i - 1] != null && glued(i - 1, i)) {
        filled[i] = posByWord[i - 1];
      }
    }

    final children = <InlineSpan>[];
    var cursor = 0;
    for (var wi = 0; wi < words.length; wi++) {
      final m = words[wi];
      if (m.start > cursor) {
        children.add(
          TextSpan(text: widget.text.substring(cursor, m.start), style: base),
        );
      }
      final word = m.group(0)!;
      final pos = filled[wi];
      final on = pos != null && pos == widget.selectedPos;
      final canTap = pos != null;
      TapGestureRecognizer? tap;
      if (canTap) {
        tap = TapGestureRecognizer()..onTap = () => widget.onSelectPos(pos);
        _taps.add(tap);
      }
      children.add(
        TextSpan(
          text: word,
          recognizer: tap,
          style: base.copyWith(
            color: on ? widget.accent : a.text,
            fontWeight: on ? FontWeight.w800 : FontWeight.w600,
            backgroundColor: on
                ? widget.accent.withValues(alpha: 0.22)
                : Colors.transparent,
            // Toda palavra ligada ao original leva o pontilhado: o leitor vê
            // o que dá para tocar. A escolhida fica cheia e sublinhada.
            decoration: canTap ? TextDecoration.underline : TextDecoration.none,
            decorationStyle: on
                ? TextDecorationStyle.solid
                : TextDecorationStyle.dotted,
            decorationColor: widget.accent.withValues(alpha: on ? 0.85 : 0.5),
            decorationThickness: on ? 1.6 : 1.2,
          ),
        ),
      );
      cursor = m.end;
    }
    if (cursor < widget.text.length) {
      children.add(TextSpan(text: widget.text.substring(cursor), style: base));
    }
    return TextSpan(children: children);
  }
}

class _WordRibbon extends StatelessWidget {
  final List<StudyToken> tokens;
  final String verseText;
  final Map<int, String> verseWordByPos;
  final int? selectedPos;
  final Map<int, GlobalKey> tokenKeys;
  final void Function(StudyToken token) onSelect;

  const _WordRibbon({
    required this.tokens,
    required this.verseText,
    required this.verseWordByPos,
    required this.selectedPos,
    required this.tokenKeys,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final visible = [
      for (final t in tokens)
        if (!isPunctuationStrong(t.strong)) t,
    ];
    // A lista estica o chip na vertical. Hebraico 22×1,2 + glosa 10×1,2,
    // vão de 2, padding 18 (o traço de 1,5 já sai desse padding) e a
    // margem da lista. 2 px sobram para o arredondamento do pixel.
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final scaled = (22 * 1.2 + 10 * 1.2) * scale + 2 + 18 + (2 + 8) + 2;
    return SizedBox(
      height: scaled < 76 ? 76 : scaled,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
        itemCount: visible.length,
        separatorBuilder: (_, _) => const SizedBox(width: 7),
        itemBuilder: (context, i) {
          final t = visible[i];
          final view = buildTokenStudyView(
            strong: t.strong,
            morph: t.morph,
            tokenGloss: t.gloss,
            verseText: verseText,
            hebrew: t.strong.toUpperCase().startsWith('H'),
          );
          final verseWord = verseWordByPos[t.pos];
          return KeyedSubtree(
            key: tokenKeys.putIfAbsent(t.pos, GlobalKey.new),
            child: _TokenChip(
              token: t,
              gloss: verseWord ?? view.gloss,
              inVerse: verseWord != null,
              selected: selectedPos == t.pos,
              dimmed: selectedPos != null && selectedPos != t.pos,
              onTap: () => onSelect(t),
            ),
          );
        },
      ),
    );
  }
}

class _InterlinearBoard extends StatelessWidget {
  final List<StudyToken> tokens;
  final Map<int, String> verseWordByPos;
  final String verseText;
  final int? selectedPos;
  final Map<int, GlobalKey> tokenKeys;
  final void Function(StudyToken token) onSelect;

  const _InterlinearBoard({
    required this.tokens,
    required this.verseWordByPos,
    required this.verseText,
    required this.selectedPos,
    required this.tokenKeys,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final visible = [
      for (final t in tokens)
        if (!isPunctuationStrong(t.strong)) t,
    ];
    return SizedBox(
      height: 118,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        itemCount: visible.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final t = visible[i];
          final view = buildTokenStudyView(
            strong: t.strong,
            morph: t.morph,
            tokenGloss: t.gloss,
            verseText: verseText,
            hebrew: t.strong.toUpperCase().startsWith('H'),
          );
          final verseWord = verseWordByPos[t.pos];
          final selected = selectedPos == t.pos;
          final hebrew = t.strong.toUpperCase().startsWith('H');
          final a = Appearance.of(context);
          final accent = a.selected;
          return KeyedSubtree(
            key: tokenKeys.putIfAbsent(t.pos, GlobalKey.new),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onSelect(t),
                borderRadius: BorderRadius.circular(AppRadii.md),
                child: Ink(
                  width: 92,
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppMetrics.accentFill(color: accent, alpha: 0.12)
                        : a.insetFill,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(
                      color: selected
                          ? AppMetrics.accentBorder(color: accent, alpha: 0.7)
                          : a.insetBorder,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        t.surface,
                        textAlign: TextAlign.center,
                        textDirection: hebrew
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        style: AppTypography.original(
                          hebrew: hebrew,
                          size: hebrew ? 20 : 16,
                          height: 1.15,
                          weight: FontWeight.w700,
                          color: a.text,
                        ),
                      ),
                      if (t.translit.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          t.translit,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body(
                            size: 10,
                            color: a.textFaint,
                          ).copyWith(fontStyle: FontStyle.italic),
                        ),
                      ],
                      const Spacer(),
                      Text(
                        verseWord ??
                            (view.gloss.isNotEmpty ? view.gloss : t.gloss),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label(
                          size: 11,
                          color: selected ? accent : a.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StudyTabs extends StatelessWidget {
  final int index;
  final int xrefCount;
  final int? occ;
  final ValueChanged<int> onChanged;

  const _StudyTabs({
    required this.index,
    required this.xrefCount,
    required this.occ,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: AppSegmentedTabs(
        index: index,
        accent: AppRoles.presence,
        onChanged: onChanged,
        items: [
          (
            label: context.l10n.verseStudyTabWord,
            glyph: null,
            mark: null,
            alert: false,
          ),
          (
            label: occ != null && occ! > 0
                ? context.l10n.verseStudyTabUsesCount(occ!)
                : context.l10n.verseStudyTabUses,
            glyph: null,
            mark: null,
            alert: false,
          ),
          (
            label: xrefCount > 0
                ? context.l10n.verseStudyTabLinksCount(xrefCount)
                : context.l10n.verseStudyTabLinks,
            glyph: null,
            mark: null,
            alert: false,
          ),
        ],
      ),
    );
  }
}

class _TokenChip extends StatelessWidget {
  final StudyToken token;
  final String gloss;
  final bool inVerse;
  final bool selected;
  final bool dimmed;
  final VoidCallback onTap;

  const _TokenChip({
    required this.token,
    required this.gloss,
    required this.inVerse,
    required this.selected,
    required this.dimmed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hebrew = token.strong.toUpperCase().startsWith('H');
    final accent = Appearance.of(context).selected;
    final label = gloss.isEmpty ? token.strong : gloss;
    final a = Appearance.of(context);
    // O Ink soma a borda ao padding. Tirar a espessura daqui mantém o
    // miolo igual no chip escolhido (1,5) e nos outros (1).
    final borderWidth = selected ? 1.5 : 1.0;

    return AnimatedOpacity(
      duration: AppMotion.quick,
      opacity: dimmed ? 0.42 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 76),
            child: Ink(
              padding: EdgeInsets.fromLTRB(
                12,
                10 - borderWidth,
                12,
                8 - borderWidth,
              ),
              decoration: BoxDecoration(
                color: selected
                    ? AppMetrics.accentFill(color: accent, alpha: 0.12)
                    : a.insetFill,
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(
                  color: selected
                      ? AppMetrics.accentBorder(color: accent, alpha: 0.7)
                      : (inVerse ? a.cardBorder : a.insetBorder),
                  width: borderWidth,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    token.surface,
                    textDirection: hebrew
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: AppTypography.original(
                      hebrew: hebrew,
                      size: hebrew ? 22 : 18,
                      height: 1.2,
                      weight: FontWeight.w600,
                      color: a.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label(
                      size: 10,
                      letterSpacing: 0.3,
                      color: selected
                          ? accent
                          : (inVerse ? a.textSecondary : a.textFaint),
                    ).copyWith(height: 1.2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyStudyHint extends StatelessWidget {
  const _EmptyStudyHint();

  @override
  Widget build(BuildContext context) {
    return InsetPanel(
      padding: EdgeInsets.zero,
      child: EmptyState(
        title: context.l10n.verseStudyEmptyTitle,
        body: context.l10n.verseStudyEmptyBody,
      ),
    );
  }
}

class _WordPane extends StatefulWidget {
  final StudyToken token;
  final StrongEntry? entry;
  final bool loading;
  final StrongStudy? study;
  final TokenStudyView view;
  final String? verseWord;
  final List<BibleBook> books;
  final bool copied;
  final Color accent;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final void Function(ConcordanceHit hit) onOpenHit;

  const _WordPane({
    required this.token,
    required this.entry,
    required this.loading,
    required this.study,
    required this.view,
    required this.verseWord,
    required this.books,
    required this.copied,
    required this.accent,
    required this.onCopy,
    required this.onShare,
    required this.onOpenHit,
  });

  @override
  State<_WordPane> createState() => _WordPaneState();
}

class _WordPaneState extends State<_WordPane> {
  String? _explainChip;

  @override
  void didUpdateWidget(covariant _WordPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.token.pos != widget.token.pos) {
      _explainChip = null;
    }
  }

  Future<void> _listenOriginal({
    required bool hebrew,
    required String lemma,
    required String translit,
  }) async {
    ActHaptics.tap();
    await TtsService.instance.speakOriginal(
      lemma,
      hebrew: hebrew,
      fallback: translit,
    );
  }

  @override
  Widget build(BuildContext context) {
    final token = widget.token;
    final entry = widget.entry;
    final view = widget.view;
    final study = widget.study;
    final verseWord = widget.verseWord;
    final accent = widget.accent;
    final hebrew = _isHebrew(token, entry);
    final lemma = (entry?.lemma.isNotEmpty == true)
        ? entry!.lemma
        : token.surface;
    // Em destaque fica a palavra como está NESTE versículo (יְהִי), não o
    // lema (הָיָה): o rótulo "Neste versículo" fica logo acima. O lema
    // aparece embaixo, no cartão próprio, quando é diferente.
    final translit = token.translit.isNotEmpty
        ? token.translit
        : (entry?.translit ?? '');
    final gloss = verseWord ?? view.gloss;
    final chips = morphologyChips(token.morph.isNotEmpty ? token.morph : null);
    final headline = token.surface.isNotEmpty ? token.surface : lemma;
    final sameForm = _normScript(lemma) == _normScript(token.surface);
    final senses = rankDefinitionSenses(
      definitionSenses(entry?.definition ?? ''),
      view.needles,
    );
    final occ = study?.occurrences ?? 0;
    final strongLabel = widget.copied
        ? context.l10n.verseStudyCopied
        : [
            token.strong,
            if (view.extended) 'STEP',
            if (!view.isAffix && occ > 0) '$occ×',
          ].join(' · ');
    final inVerse = verseWord != null && verseWord.isNotEmpty;
    final a = Appearance.of(context);
    final glosses = study?.glosses ?? const <GlossVariant>[];
    final explainChip = _explainChip;
    final explain = explainChip == null
        ? null
        : morphologyChipExplain(explainChip, hebrew: hebrew);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SoftBadge(
              text: view.kindLabel,
              accent: accent,
              textColor: accent,
              bordered: false,
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: widget.onCopy,
              borderRadius: BorderRadius.circular(AppRadii.sm),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: a.insetFill,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  border: Border.all(color: a.insetBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strongLabel,
                      style: AppTypography.label(
                        size: 11,
                        letterSpacing: 0.4,
                        color: widget.copied ? accent : a.text,
                      ),
                    ),
                    const SizedBox(width: 4),
                    CinematicIcon(
                      glyph: widget.copied
                          ? CinematicGlyph.check
                          : CinematicGlyph.copy,
                      size: AppMetrics.chipIcon,
                      accent: a.textFaint,
                      framed: false,
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => _listenOriginal(
                hebrew: hebrew,
                lemma: headline,
                translit: translit,
              ),
              tooltip: context.l10n.verseStudyListenLemma,
              icon: CinematicIcon(
                glyph: CinematicGlyph.echo,
                size: AppMetrics.iconMd,
                accent: a.textFaint,
                framed: false,
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: widget.onShare,
              tooltip: context.l10n.commonShare,
              icon: CinematicIcon(
                glyph: CinematicGlyph.share,
                size: AppMetrics.iconMd,
                accent: a.textFaint,
                framed: false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (inVerse) ...[
          Center(
            child: SectionLabel(
              context.l10n.verseStudyInThisVerse,
              color: a.sectionLabel,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            verseWord,
            textAlign: TextAlign.center,
            style: AppTypography.display(
              size: 20,
              weight: FontWeight.w700,
              color: accent,
            ),
          ),
          const SizedBox(height: 10),
        ] else if (gloss.isNotEmpty) ...[
          Text(
            gloss,
            textAlign: TextAlign.center,
            style: AppTypography.display(
              size: 20,
              weight: FontWeight.w700,
              color: accent,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.verseStudyNotLiteral,
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: 12,
              height: 1.35,
              color: a.textFaint,
            ),
          ),
          const SizedBox(height: 10),
        ],
        Text(
          headline,
          textAlign: TextAlign.center,
          textDirection: hebrew ? TextDirection.rtl : TextDirection.ltr,
          style: AppTypography.original(
            hebrew: hebrew,
            size: hebrew ? 30 : 28,
            weight: FontWeight.w700,
            height: 1.2,
            color: a.text,
          ),
        ),
        if (translit.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            translit,
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: 14,
              color: a.textFaint,
            ).copyWith(fontStyle: FontStyle.italic),
          ),
        ],
        if (inVerse &&
            view.gloss.isNotEmpty &&
            foldKey(view.gloss) != foldKey(verseWord)) ...[
          const SizedBox(height: 6),
          Text(
            view.gloss,
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 13, color: a.textFaint),
          ),
        ],
        if (view.grammarNote != null) ...[
          const SizedBox(height: 10),
          Text(
            view.grammarNote!,
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: 12,
              height: 1.35,
              color: a.textFaint,
            ),
          ),
        ],
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 12),
          Center(
            child: SectionLabel(
              context.l10n.verseStudyOriginalForm(
                hebrew
                    ? context.l10n.morphLangHebrew
                    : context.l10n.morphLangGreek,
              ),
              color: a.sectionLabel,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.verseStudyMorphTap,
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 11, color: a.textFaint),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final c in chips)
                _MorphChip(
                  label: c,
                  accent: accent,
                  selected: _explainChip == c,
                  onTap: morphologyChipExplain(c) == null
                      ? null
                      : () {
                          ActHaptics.tap();
                          setState(() {
                            _explainChip = _explainChip == c ? null : c;
                          });
                        },
                ),
            ],
          ),
          if (explain != null) ...[
            const SizedBox(height: 10),
            InsetPanel(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Text(
                explain,
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  size: 13,
                  height: 1.4,
                  color: a.textSecondary,
                ),
              ),
            ),
          ],
        ],
        if (!widget.loading && glosses.length > 1) ...[
          const SizedBox(height: 16),
          SectionLabel(context.l10n.verseStudyTranslations),
          const SizedBox(height: 6),
          Text(
            context.l10n.verseStudyTranslationsBody,
            style: AppTypography.body(
              size: 12,
              height: 1.35,
              color: a.textFaint,
            ),
          ),
          if (inVerse) ...[
            const SizedBox(height: 8),
            Text(
              context.l10n.verseStudyTranslationsHere(verseWord),
              style: AppTypography.title(size: 13, color: accent),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final g in glosses.take(6))
                SoftBadge(
                  text: context.l10n.verseStudyGlossCount(g.gloss, g.count),
                  accent: foldKey(g.gloss) == foldKey(gloss)
                      ? accent
                      : a.chrome,
                  bordered: true,
                ),
            ],
          ),
        ],
        if (!sameForm && entry != null && !view.isAffix) ...[
          const SizedBox(height: 14),
          _ScriptCell(
            eyebrow: context.l10n.verseStudyLemma,
            script: entry.lemma,
            translit: entry.translit,
            hebrew: hebrew,
            accent: accent,
          ),
        ],
        if (widget.loading) ...[
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.hair),
            child: LinearProgressIndicator(
              minHeight: 2,
              color: accent,
              backgroundColor: accent.withValues(alpha: 0.15),
            ),
          ),
        ] else ...[
          if (senses.isNotEmpty) ...[
            const SizedBox(height: 16),
            SectionLabel(context.l10n.verseStudyDefinition),
            const SizedBox(height: 8),
            for (var i = 0; i < senses.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (senses.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 3, right: 8),
                      child: Text(
                        '${i + 1}',
                        style: AppTypography.label(
                          size: 11,
                          color: i == 0 ? accent : a.textFaint,
                        ),
                      ),
                    ),
                  Expanded(
                    child: Text(
                      senses[i],
                      style: AppTypography.verse(
                        size: 16,
                        height: 1.45,
                        weight: FontWeight.w500,
                        color: i == 0 ? a.text : a.textFaint,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
          if (study case final s? when s.first != null && s.last != null) ...[
            const SizedBox(height: 16),
            if (view.isAffix && s.occurrences > 200)
              Text(
                context.l10n.verseStudyParticleNote(s.occurrences),
                style: AppTypography.body(
                  size: 12,
                  height: 1.35,
                  color: a.textFaint,
                ),
              )
            else
              _SpanLine(
                first: s.first!,
                last: s.last!,
                books: widget.books,
                accent: accent,
                occurrences: s.occurrences,
                onOpenHit: widget.onOpenHit,
              ),
          ],
        ],
      ],
    );
  }
}

class _SpanLine extends StatelessWidget {
  final ConcordanceHit first;
  final ConcordanceHit last;
  final List<BibleBook> books;
  final Color accent;
  final int occurrences;
  final void Function(ConcordanceHit hit) onOpenHit;

  const _SpanLine({
    required this.first,
    required this.last,
    required this.books,
    required this.accent,
    required this.occurrences,
    required this.onOpenHit,
  });

  @override
  Widget build(BuildContext context) {
    final a = _cite(books, first.bookIndex, first.chapter, first.verse, null);
    final b = _cite(books, last.bookIndex, last.chapter, last.verse, null);
    final same = a == b;
    final look = Appearance.of(context);
    return InsetPanel(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            occurrences <= 1
                ? context.l10n.verseStudyOnlyHere
                : context.l10n.verseStudySpan(occurrences, a, b),
            style: AppTypography.body(size: 12, color: look.textFaint),
          ),
          if (!same) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                _miniRef(
                  look,
                  context.l10n.verseStudyFirst,
                  a,
                  () => onOpenHit(first),
                  accent,
                ),
                const SizedBox(width: 8),
                _miniRef(
                  look,
                  context.l10n.verseStudyLast,
                  b,
                  () => onOpenHit(last),
                  accent,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _miniRef(
    AppearanceStyle look,
    String label,
    String cite,
    VoidCallback onTap,
    Color accent,
  ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.xs),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionLabel(label, color: look.sectionLabel),
              Text(
                cite,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.title(size: 12, color: look.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConcordancePane extends StatelessWidget {
  final StudyToken token;
  final StrongStudy? study;
  final TokenStudyView view;
  final bool loading;
  final List<BibleBook> books;
  final int currentBook;
  final String currentRef;
  final int? filterBook;
  final List<ConcordanceHit> filterHits;
  final Color accent;
  final ValueChanged<int> onFilterBook;
  final VoidCallback onClearFilter;
  final void Function(ConcordanceHit hit) onOpenHit;

  const _ConcordancePane({
    required this.token,
    required this.study,
    required this.view,
    required this.loading,
    required this.books,
    required this.currentBook,
    required this.currentRef,
    required this.filterBook,
    required this.filterHits,
    required this.accent,
    required this.onFilterBook,
    required this.onClearFilter,
    required this.onOpenHit,
  });

  @override
  Widget build(BuildContext context) {
    if (loading && study == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: AppSpinner(color: accent),
      );
    }
    final hebrew = token.strong.toUpperCase().startsWith('H');
    final byBook = study?.byBook ?? const <BookOccurrence>[];
    final nearby = study?.nearby ?? const <ConcordanceHit>[];
    final spread = study?.spread ?? const <ConcordanceHit>[];
    final glosses = study?.glosses ?? const <GlossVariant>[];
    final filtered = filterBook != null;
    final rawHits = filtered
        ? (filterBook == currentBook ? nearby : filterHits)
        : nearby;
    final hits = _canonicalHits(rawHits);
    final grouped = _groupHits(hits);
    final scriptureHits = spread;
    final a = Appearance.of(context);
    final sampleVerses = <String>[
      for (final h in [...nearby.take(24), ...spread])
        ?_verseSnippet(books, h.bookIndex, h.chapter, h.verse),
    ];
    final forms = translationFormsInVerses(sampleVerses, view.needles);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!view.isAffix && (glosses.length > 1 || forms.length > 1)) ...[
          SectionLabel(context.l10n.verseStudyTranslations),
          const SizedBox(height: 6),
          if (forms.isNotEmpty)
            Text(
              context.l10n.verseStudyTranslationsAlso(
                forms.map((f) => f.word).take(5).join(' · '),
              ),
              style: AppTypography.body(
                size: 13,
                height: 1.35,
                color: a.textSecondary,
              ),
            ),
          if (glosses.length > 1) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final g in glosses.take(5))
                  SoftBadge(
                    text: context.l10n.verseStudyGlossCount(g.gloss, g.count),
                    accent: accent,
                    bordered: true,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
        ],
        Text(
          filtered
              ? context.l10n.verseStudyOccurrencesIn(
                  _bookName(books, filterBook!),
                )
              : view.isAffix
              ? context.l10n.verseStudyParticleNearby
              : context.l10n.verseStudyInThisBook,
          style: AppTypography.body(size: 13, height: 1.35, color: a.textFaint),
        ),
        if (byBook.length > 1) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: byBook.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, i) {
                final b = byBook[i];
                final on = filterBook == b.bookIndex;
                return AppSelectChip(
                  label: '${_bookName(books, b.bookIndex)} ${b.count}',
                  selected: on,
                  unselectedColor: a.textSecondary,
                  fontSize: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  onTap: () {
                    if (on) {
                      onClearFilter();
                    } else {
                      onFilterBook(b.bookIndex);
                    }
                  },
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (hits.isEmpty)
          Text(
            context.l10n.verseStudyNoOtherHits,
            style: AppTypography.body(size: 13, color: a.textFaint),
          )
        else
          for (final group in grouped) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 4),
              child: SectionLabel(
                _bookName(books, group.$1),
                color: a.sectionLabel,
              ),
            ),
            for (final h in group.$2)
              _ConcordanceRow(
                citation: '${h.chapter}:${h.verse}',
                snippet: _verseSnippet(books, h.bookIndex, h.chapter, h.verse),
                original: h.surface,
                hebrew: hebrew,
                current:
                    _cite(books, h.bookIndex, h.chapter, h.verse, null) ==
                    currentRef,
                needles: view.needles,
                accent: accent,
                onTap: () => onOpenHit(h),
              ),
          ],
        if (!filtered && scriptureHits.isNotEmpty) ...[
          const SizedBox(height: 16),
          SectionLabel(context.l10n.verseStudyOtherBooks),
          const SizedBox(height: 8),
          Text(
            context.l10n.verseStudyOtherBooksBody,
            style: AppTypography.body(size: 12, color: a.textFaint),
          ),
          const SizedBox(height: 8),
          for (final h in scriptureHits)
            _ConcordanceRow(
              citation: _cite(books, h.bookIndex, h.chapter, h.verse, null),
              snippet: _verseSnippet(books, h.bookIndex, h.chapter, h.verse),
              original: h.surface,
              hebrew: hebrew,
              current: false,
              needles: view.needles,
              accent: accent,
              onTap: () => onOpenHit(h),
            ),
        ],
      ],
    );
  }
}

class _MorphChip extends StatelessWidget {
  final String label;
  final Color accent;
  final bool selected;
  final VoidCallback? onTap;

  const _MorphChip({
    required this.label,
    required this.accent,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chip = SoftBadge(
      text: label,
      accent: accent,
      bordered: true,
      solid: selected,
    );
    if (onTap == null) return chip;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: chip,
      ),
    );
  }
}

class _ScriptCell extends StatelessWidget {
  final String eyebrow;
  final String script;
  final String translit;
  final bool hebrew;
  final Color accent;

  const _ScriptCell({
    required this.eyebrow,
    required this.script,
    required this.translit,
    required this.hebrew,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return InsetPanel(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: Column(
        children: [
          SectionLabel(eyebrow, color: a.sectionLabel),
          const SizedBox(height: 4),
          Text(
            script,
            textAlign: TextAlign.center,
            textDirection: hebrew ? TextDirection.rtl : TextDirection.ltr,
            style: AppTypography.original(
              hebrew: hebrew,
              size: hebrew ? 20 : 18,
              color: a.text,
            ),
          ),
          if (translit.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              translit,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(size: 11, color: a.textFaint),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConcordanceRow extends StatelessWidget {
  final String citation;
  final String? snippet;
  final String original;
  final bool hebrew;
  final bool current;
  final List<String> needles;
  final Color accent;
  final VoidCallback onTap;

  const _ConcordanceRow({
    required this.citation,
    required this.snippet,
    required this.original,
    required this.hebrew,
    required this.current,
    required this.needles,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final base = AppTypography.body(
      size: 13,
      height: 1.3,
      color: a.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.sm),
          child: Ink(
            padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
            decoration: BoxDecoration(
              color: current ? accent.withValues(alpha: 0.1) : a.insetFill,
              borderRadius: BorderRadius.circular(AppRadii.sm),
              border: Border.all(
                color: current ? accent.withValues(alpha: 0.45) : a.insetBorder,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: citation.length > 6 ? 96 : 44,
                  child: Text(
                    citation,
                    style: AppTypography.title(size: 12, color: accent),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (snippet != null && snippet!.isNotEmpty)
                        Text.rich(
                          _snippetSpan(snippet!, needles, base, accent),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (original.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          original,
                          textDirection: hebrew
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          style: AppTypography.original(
                            hebrew: hebrew,
                            size: 13,
                            color: a.textFaint,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                ListChevron(color: a.textFaint),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CrossRefTile extends StatelessWidget {
  final String label;
  final String? snippet;
  final double strength;
  final VoidCallback onTap;

  const _CrossRefTile({
    required this.label,
    required this.snippet,
    required this.strength,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dots = strength >= 0.7 ? 3 : (strength >= 0.35 ? 2 : 1);
    final a = Appearance.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onTap,
        child: InsetPanel(
          padding: const EdgeInsets.fromLTRB(12, 11, 8, 11),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTypography.title(size: 14, color: a.text),
                    ),
                    if (snippet != null && snippet!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        snippet!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 12,
                          height: 1.3,
                          color: a.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++)
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.only(right: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < dots ? a.text : a.textFaint,
                      ),
                    ),
                ],
              ),
              ListChevron(color: a.textFaint),
            ],
          ),
        ),
      ),
    );
  }
}

bool _isHebrew(StudyToken token, StrongEntry? entry) {
  if (entry != null) return entry.isHebrew;
  return token.strong.toUpperCase().startsWith('H');
}

String _normScript(String s) => s.replaceAll(RegExp(r'[\u0591-\u05C7\s]'), '');

TextSpan _snippetSpan(
  String text,
  List<String> needles,
  TextStyle base,
  Color accent,
) {
  final ranges = highlightRanges(text, needles);
  if (ranges.isEmpty) return TextSpan(text: text, style: base);
  final children = <InlineSpan>[];
  var cursor = 0;
  for (final r in ranges) {
    if (r.start > cursor) {
      children.add(
        TextSpan(text: text.substring(cursor, r.start), style: base),
      );
    }
    children.add(
      TextSpan(
        text: text.substring(r.start, r.end),
        style: base.copyWith(color: accent, fontWeight: FontWeight.w800),
      ),
    );
    cursor = r.end;
  }
  if (cursor < text.length) {
    children.add(TextSpan(text: text.substring(cursor), style: base));
  }
  return TextSpan(children: children);
}

List<ConcordanceHit> _canonicalHits(List<ConcordanceHit> hits) {
  if (hits.length <= 1) return hits;
  return [...hits]..sort((a, b) {
    final book = a.bookIndex.compareTo(b.bookIndex);
    if (book != 0) return book;
    final ch = a.chapter.compareTo(b.chapter);
    if (ch != 0) return ch;
    return a.verse.compareTo(b.verse);
  });
}

String _bookName(List<BibleBook> books, int index) {
  if (index >= 0 && index < books.length) return books[index].name;
  return L10n.current.bibleBookFallback(index + 1);
}

String _cite(
  List<BibleBook> books,
  int bookIndex,
  int chapter,
  int verse,
  int? verseEnd,
) {
  final name = _bookName(books, bookIndex);
  final end = verseEnd != null && verseEnd != verse ? '–$verseEnd' : '';
  return '$name $chapter:$verse$end';
}

String? _verseSnippet(
  List<BibleBook> books,
  int bookIndex,
  int chapter,
  int verse,
) {
  if (bookIndex < 0 || bookIndex >= books.length) return null;
  final chapters = books[bookIndex].chapters;
  if (chapter < 1 || chapter > chapters.length) return null;
  final list = chapters[chapter - 1];
  if (verse < 1 || verse > list.length) return null;
  return list[verse - 1];
}

List<(int, List<ConcordanceHit>)> _groupHits(List<ConcordanceHit> hits) {
  final map = <int, List<ConcordanceHit>>{};
  final order = <int>[];
  for (final h in hits) {
    final list = map.putIfAbsent(h.bookIndex, () {
      order.add(h.bookIndex);
      return <ConcordanceHit>[];
    });
    list.add(h);
  }
  return [for (final i in order) (i, map[i]!)];
}
