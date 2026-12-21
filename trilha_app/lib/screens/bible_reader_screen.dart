import 'dart:async';

import 'package:flutter/gestures.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/postcard_index.dart';
import '../data/scene_hook_index.dart';
import '../l10n/app_language.dart';
import '../models/bible_note.dart';
import '../services/bible_service.dart';
import '../services/room_service.dart';
import '../utils/chapter_read_check.dart';
import '../services/progress_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/bible_reading_theme.dart';
import '../widgets/book_finished_sheet.dart';
import '../widgets/act_feel.dart';
import '../widgets/app_sheet.dart';
import '../widgets/cloud_mascot.dart';
import '../widgets/bible_note_tag.dart';
import '../widgets/bible_scene_hook.dart';
import '../widgets/bible_passage_picker.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/postcard.dart';
import '../widgets/share_verse_sheet.dart';
import '../widgets/top_bar.dart';
import '../widgets/ui_primitives.dart';
import '../widgets/tts_voice_settings.dart';
import '../widgets/verse_compare_sheet.dart';
import '../widgets/verse_study_sheet.dart';
import '../services/bible_study_service.dart';
import '../utils/strong_text.dart';
import '../services/subscription_service.dart';
import 'support_screen.dart';

/// Leitor imersivo — tela cheia no papel da leitura, capítulo por deslize,
/// chrome que some ao rolar e áudio versículo a versículo.
class BibleReaderScreen extends StatefulWidget {
  final String reference;

  const BibleReaderScreen({super.key, required this.reference});

  /// Abre o leitor por cima da barra de abas, com entrada suave.
  static Future<void> open(BuildContext context, String reference) {
    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        transitionDuration: AppMotion.gentle,
        reverseTransitionDuration: AppMotion.standard,
        pageBuilder: (_, _, _) => BibleReaderScreen(reference: reference),
        transitionsBuilder: (_, anim, _, child) {
          final curved = CurvedAnimation(parent: anim, curve: AppMotion.enter);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  State<BibleReaderScreen> createState() => _BibleReaderScreenState();
}

class _BibleReaderScreenState extends State<BibleReaderScreen> {
  List<BibleBook>? _books;
  int _bookIndex = 0;
  int _chapter = 1;
  PageController? _pages;
  bool _failed = false;
  String? _loadedTranslationId;
  bool _reloadScheduled = false;

  /// Versículos pedidos pela referência (só no capítulo de origem).
  ({int bookIndex, int chapter, int start, int end})? _highlight;

  /// Postais da caminhada por (livro, capítulo): selinho no versículo.
  Map<(int, int), List<BiblePostcardMark>> _postcards = const {};

  /// Cenas ainda abertas, por capítulo, a partir do versículo de entrada.
  SceneHookIndex _hooks = SceneHookIndex.empty;

  /// Chrome (topo) em notifier: esconder ao rolar não reconstrói o
  /// PageView nem os versículos.
  final _chrome = ValueNotifier<bool>(true);
  ProgressService? _progress;
  bool get _chromeVisible => _chrome.value;
  final _scrollProgress = ValueNotifier<double>(0);

  /// O cabeçalho (com o Ouvir) já saiu da tela: o Parar pode ancorar embaixo.
  final _pastIntro = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    _progress?.commitBibleSpot();
    _pages?.dispose();
    _scrollProgress.dispose();
    _pastIntro.dispose();
    _chrome.dispose();
    super.dispose();
  }

  BibleBook get _book => _books![_bookIndex];
  String get _chapterKey =>
      ProgressService.bibleChapterKey(_book.abbrev, _chapter);

  Future<void> _resolve() async {
    final id = context.read<ProgressService>().settings.bibleTranslationId;
    final BibleRef? found;
    final List<BibleBook> books;
    try {
      await BibleService.instance.setTranslation(id);
      found = await BibleService.instance.resolve(widget.reference);
      books = await BibleService.instance.books();
    } catch (e) {
      // Sem isto a falha do asset deixava o leitor no spinner para sempre.
      debugPrint('[STWAY:Bible] reader resolve failed: $e');
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (!mounted) return;
    if (found == null) {
      setState(() => _failed = true);
      return;
    }
    final ref = found;
    setState(() {
      _books = books;
      _loadedTranslationId = BibleService.instance.translationId;
      if (ref.verseStart != null) {
        _highlight = (
          bookIndex: ref.bookIndex,
          chapter: ref.chapter,
          start: ref.verseStart!,
          end: ref.verseEnd ?? ref.verseStart!,
        );
      }
    });
    _goTo(ref.bookIndex, ref.chapter, animate: false);
    unawaited(_loadPostcards());
    unawaited(_loadHooks());
  }

  Future<void> _loadHooks() async {
    final index = await SceneHookIndex.load();
    if (!mounted) return;
    setState(() => _hooks = index);
  }

  Future<void> _loadPostcards() async {
    final marks = await PostcardIndex.build(context.read<ProgressService>());
    if (!mounted) return;
    setState(() => _postcards = marks);
  }

  Future<void> _reloadKeepingPlace() async {
    final id = context.read<ProgressService>().settings.bibleTranslationId;
    final keepAbbrev = _books == null ? null : _book.abbrev;
    await BibleService.instance.setTranslation(id);
    final books = await BibleService.instance.books();
    if (!mounted) return;
    // O "Ouvir" lia o texto da versão anterior; a página já mostra a nova.
    if (TtsService.instance.sequenceKey != null) {
      unawaited(TtsService.instance.stop());
    }
    var bookIndex = _bookIndex;
    if (keepAbbrev != null) {
      final i = books.indexWhere(
        (b) => b.abbrev.toLowerCase() == keepAbbrev.toLowerCase(),
      );
      if (i >= 0) bookIndex = i;
    }
    setState(() {
      _books = books;
      _loadedTranslationId = BibleService.instance.translationId;
      _reloadScheduled = false;
    });
    _goTo(bookIndex, _chapter, animate: false, force: true);
  }

  /// Leva o leitor a [bookIndex]:[chapter]. Mesmo livro com [animate] desliza
  /// a página; outro livro troca o PageView inteiro.
  void _goTo(
    int bookIndex,
    int chapter, {
    bool animate = true,
    bool force = false,
  }) {
    final books = _books;
    if (books == null) return;
    final c = chapter.clamp(1, books[bookIndex].chapters.length);
    final sameBook = bookIndex == _bookIndex && _pages != null && !force;
    if (sameBook) {
      final from = _pages!.page?.round() ?? _chapter - 1;
      final near = (from - (c - 1)).abs() == 1;
      if (animate && near && !MediaQuery.disableAnimationsOf(context)) {
        _pages!.animateToPage(
          c - 1,
          duration: AppMotion.gentle,
          curve: AppMotion.enter,
        );
      } else {
        _pages!.jumpToPage(c - 1);
      }
      return;
    }
    final old = _pages;
    setState(() {
      _bookIndex = bookIndex;
      _chapter = c;
      _pages = PageController(initialPage: c - 1);
    });
    _chrome.value = true;
    _scrollProgress.value = 0;
    _pastIntro.value = false;
    if (old != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    _onChapterShown();
  }

  /// Quando o capítulo atual apareceu (conferência da leitura do grupo).
  DateTime _shownAt = DateTime.now();
  String? _shownKey;

  void _onChapterShown() {
    _shownAt = DateTime.now();
    _shownKey = _chapterKey;
    final progress = context.read<ProgressService>();
    _progress = progress;
    unawaited(progress.setLastBibleSpot(_book.abbrev, _chapter, notify: false));
    final tts = TtsService.instance;
    if (tts.sequenceKey != null && tts.sequenceKey != _chapterKey) {
      unawaited(tts.stop());
    }
  }

  void _onPageChanged(int page) {
    ActHaptics.tick();
    setState(() => _chapter = page + 1);
    _chrome.value = true;
    _scrollProgress.value = 0;
    _pastIntro.value = false;
    _onChapterShown();
  }

  ({int bookIndex, int chapter})? _nextAfter(int chapter) {
    if (chapter < _book.chapters.length) {
      return (bookIndex: _bookIndex, chapter: chapter + 1);
    }
    if (_bookIndex + 1 < _books!.length) {
      return (bookIndex: _bookIndex + 1, chapter: 1);
    }
    return null;
  }

  ({int bookIndex, int chapter})? _previousBefore(int chapter) {
    if (chapter > 1) return (bookIndex: _bookIndex, chapter: chapter - 1);
    if (_bookIndex > 0) {
      final prev = _books![_bookIndex - 1];
      return (bookIndex: _bookIndex - 1, chapter: prev.chapters.length);
    }
    return null;
  }

  void _step(({int bookIndex, int chapter})? target) {
    if (target == null) return;
    ActHaptics.tap();
    _goTo(target.bookIndex, target.chapter);
  }

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    final m = n.metrics;
    if (m.maxScrollExtent > 0) {
      _scrollProgress.value = (m.pixels / m.maxScrollExtent).clamp(0.0, 1.0);
    } else {
      _scrollProgress.value = 1;
    }
    if (n is ScrollUpdateNotification && n.dragDetails != null) {
      final dy = n.scrollDelta ?? 0;
      if (dy > 4 && m.pixels > 80 && _chromeVisible) {
        _chrome.value = false;
      } else if (dy < -4 && !_chromeVisible) {
        _chrome.value = true;
      }
    }
    if (m.pixels <= 0 && !_chromeVisible) {
      _chrome.value = true;
    }
    // O Ouvir do cabeçalho sai de vista por volta daqui; o Parar só então
    // encosta embaixo, para não haver dois botões com o topo ainda na tela.
    final past = m.pixels > 260;
    if (past != _pastIntro.value) _pastIntro.value = past;
    return false;
  }

  Future<void> _openPicker() async {
    final books = _books;
    if (books == null) return;
    ActHaptics.tap();
    final pick = await showBiblePassagePicker(
      context,
      books: books,
      bookIndex: _bookIndex,
      currentChapter: _chapter,
    );
    if (pick == null || !mounted) return;
    _goTo(pick.bookIndex, pick.chapter, animate: pick.bookIndex == _bookIndex);
  }

  /// Língua do texto aberto (BSB = en, BES = es) — a voz segue o texto.
  String get _textLanguage => BibleService.byId(
    _loadedTranslationId ?? BibleService.instance.translationId,
  ).language;

  /// Sem voz da língua no aparelho, avisa em vez de ler com sotaque errado.
  Future<bool> _ensureVoice(String language) async {
    if (await TtsService.instance.hasVoice(language)) return true;
    if (!mounted) return false;
    final l10n = context.l10n;
    final name = switch (language) {
      'en' => l10n.bibleVoiceEnglish,
      'es' => l10n.bibleVoiceSpanish,
      _ => l10n.bibleVoicePortuguese,
    };
    await showAppToastFor(
      context,
      message: l10n.bibleListenVoiceMissing(name),
      tone: AppToastTone.warn,
      glyph: CinematicGlyph.echo,
    );
    return false;
  }

  Future<void> _toggleListen(List<String> verses) async {
    final tts = TtsService.instance;
    if (tts.sequenceKey == _chapterKey || tts.isSpeaking) {
      unawaited(tts.stop());
      return;
    }
    ActHaptics.light();
    final language = _textLanguage;
    // Português: lê como sempre leu, mesmo se a checagem de voz falhar.
    if (language != 'pt' && !await _ensureVoice(language)) return;
    if (!mounted) return;
    _chrome.value = true;
    unawaited(tts.speakSequence(verses, key: _chapterKey, language: language));
  }

  Future<void> _listenFrom(int verse) async {
    final verses = _book.chapters[_chapter - 1];
    final language = _textLanguage;
    if (language != 'pt' && !await _ensureVoice(language)) return;
    if (!mounted) return;
    unawaited(
      TtsService.instance.speakSequence(
        verses,
        key: _chapterKey,
        start: verse - 1,
        language: language,
      ),
    );
  }

  Future<void> _completeChapter() async {
    final progress = context.read<ProgressService>();
    final book = _book;
    final chapter = _chapter;
    final verses = book.chapters[chapter - 1];
    final attentive = ChapterReadCheck.attentive(
      verses: verses,
      open: _shownKey == _chapterKey
          ? DateTime.now().difference(_shownAt)
          : Duration.zero,
      listened: TtsService.instance.sequenceKey == _chapterKey,
    );
    ActHaptics.success();
    final finished = await progress.recordBibleReading(
      book.abbrev,
      chapter,
      attentive: attentive,
      bookChapters: book.chapters.length,
    );
    if (!mounted) return;
    if (finished) {
      await showBookFinishedSheet(context, bookName: book.name);
      if (!mounted) return;
    }
    // Rápido demais e é da leitura do grupo: avisa que não contou lá.
    final reading = context.read<RoomService>().currentReading;
    if (!attentive &&
        reading != null &&
        reading.bookAbbrev.toLowerCase() == book.abbrev.toLowerCase() &&
        chapter >= reading.from &&
        chapter <= reading.to) {
      final minutes = (ChapterReadCheck.secondsFor(verses) / 60).ceil();
      await showAppToastFor(
        context,
        message: context.l10n.roomReadingTooFast(minutes),
        glyph: CinematicGlyph.book,
        tone: AppToastTone.warn,
      );
      return;
    }
    // Rápido demais fora do grupo: marcou, mas não entra no placar Leitura
    // da Caravana (só conta capítulo com data, `bibleChapterReadOn`).
    if (!attentive) {
      await showAppToastFor(
        context,
        message: context.l10n.bibleReaderTooFastToast(
          book.name,
          chapter,
          (ChapterReadCheck.secondsFor(verses) / 60).ceil(),
        ),
        glyph: CinematicGlyph.book,
        tone: AppToastTone.warn,
      );
      return;
    }
    // "Entendi" só fecha: o próximo capítulo fica no card "A seguir".
    await showAppToastFor(
      context,
      message: context.l10n.bibleReaderChapterReadToast(book.name, chapter),
      glyph: CinematicGlyph.book,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Escolha salva + idioma do app (EN abre BSB, ES abre BES).
    final translationId = BibleService.effectiveId(
      context.select((ProgressService p) => p.settings.bibleTranslationId),
      context.l10n.localeName,
    );
    if (_loadedTranslationId != null &&
        _loadedTranslationId != translationId &&
        !_reloadScheduled) {
      _reloadScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reloadKeepingPlace();
      });
    }
    final mode = context.select(
      (ProgressService p) => p.settings.appearanceMode,
    );
    final night = context.select(
      (ProgressService p) => p.settings.bibleReadingNight,
    );
    final sepia = context.select((ProgressService p) => p.bibleSepia);
    final appearance = AppearanceStyle.resolve(mode);
    final reading = BibleReadingStyle.resolve(
      appearance,
      readingNight: night,
      sepia: sepia,
    );
    final motion = MediaQuery.disableAnimationsOf(context);
    final chromeDuration = motion
        ? Duration.zero
        : const Duration(milliseconds: 240);

    Widget body;
    if (_failed) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.bibleReaderOpenFailed(widget.reference),
                textAlign: TextAlign.center,
                style: AppTypography.body(color: reading.inkMuted),
              ),
              const SizedBox(height: AppSpace.lg),
              TextCta(
                label: context.l10n.commonClose,
                color: reading.ink,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      );
    } else if (_books == null || _pages == null) {
      body = AppSpinner(color: reading.verseNumber);
    } else {
      final book = _book;
      final verses = book.chapters[_chapter - 1];
      body = Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: PageView.builder(
              key: ValueKey('${book.abbrev}-$_loadedTranslationId'),
              controller: _pages,
              itemCount: book.chapters.length,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, i) {
                final chapter = i + 1;
                final hl = _highlight;
                final showHl =
                    hl != null &&
                    hl.bookIndex == _bookIndex &&
                    hl.chapter == chapter;
                return _ChapterPage(
                  key: ValueKey('${book.abbrev}:$chapter'),
                  books: _books!,
                  bookIndex: _bookIndex,
                  chapter: chapter,
                  reading: reading,
                  highlightStart: showHl ? hl.start : null,
                  highlightEnd: showHl ? hl.end : null,
                  postcards: _postcards[(_bookIndex, chapter)] ?? const [],
                  hookIndex: _hooks,
                  next: _nextAfter(chapter),
                  onComplete: _completeChapter,
                  onPrevious: _previousBefore(chapter) == null
                      ? null
                      : () => _step(_previousBefore(chapter)),
                  onNext: () => _step(_nextAfter(chapter)),
                  onListen: () => _toggleListen(book.chapters[chapter - 1]),
                  onListenFrom: _listenFrom,
                  onOpenRef: (bi, c, v) {
                    setState(() {
                      _highlight = (
                        bookIndex: bi,
                        chapter: c,
                        start: v,
                        end: v,
                      );
                    });
                    _goTo(bi, c, animate: bi == _bookIndex);
                  },
                );
              },
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: ValueListenableBuilder<bool>(
              valueListenable: _chrome,
              builder: (context, visible, child) => AnimatedSlide(
                offset: visible ? Offset.zero : const Offset(0, -1.1),
                duration: chromeDuration,
                curve: AppMotion.enter,
                child: child,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpace.screen,
                  MediaQuery.paddingOf(context).top + AppSpace.sm,
                  AppSpace.screen,
                  0,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TopBar(
                      inline: true,
                      immersive: true,
                      title: book.name,
                      // A versão fica embaixo do capítulo, na página.
                      subtitle: context.l10n.bibleChapterLabel(_chapter),
                      onBack: () => Navigator.of(context).pop(),
                      showLeading: false,
                      chromeAccent: reading.ink,
                      surface: TopBarSurface(
                        fill: reading.chrome,
                        border: reading.chromeBorder,
                        ink: reading.ink,
                        inkMuted: reading.inkMuted,
                      ),
                      onTitleTap: _openPicker,
                      trailing: Semantics(
                        button: true,
                        label: context.l10n.bibleReaderSettings,
                        child: GestureDetector(
                          onTap: () => _showReadingSettings(context),
                          behavior: HitTestBehavior.opaque,
                          child: CinematicIcon(
                            glyph: CinematicGlyph.tune,
                            size: 36,
                            accent: reading.ink,
                            glowing: false,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                    ValueListenableBuilder<double>(
                      valueListenable: _scrollProgress,
                      builder: (context, t, _) => AppProgressBar(
                        value: t,
                        height: 6,
                        color: reading.inkMuted,
                        trackColor: reading.chromeBorder,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ListenableBuilder(
              listenable: Listenable.merge([TtsService.instance, _pastIntro]),
              builder: (context, _) {
                final tts = TtsService.instance;
                final playing =
                    tts.sequenceKey == _chapterKey && tts.isSpeaking;
                if (!playing || !_pastIntro.value) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom + AppSpace.md,
                  ),
                  child: Center(
                    child: _ListenChip(
                      reading: reading,
                      chapterKey: _chapterKey,
                      onListen: () => _toggleListen(verses),
                      floating: true,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    }

    return Appearance(
      mode: mode,
      style: appearance,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: reading.isDay
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        child: AnimatedContainer(
          duration: motion ? Duration.zero : const Duration(milliseconds: 320),
          color: reading.page,
          child: Scaffold(backgroundColor: Colors.transparent, body: body),
        ),
      ),
    );
  }
}

/// Um capítulo — título grande, versículos com número em linha, fim com
/// "concluir" e o próximo capítulo em vista.
class _ChapterPage extends StatefulWidget {
  final List<BibleBook> books;
  final int bookIndex;
  final int chapter;
  final BibleReadingStyle reading;
  final int? highlightStart;
  final int? highlightEnd;

  /// Postais deste capítulo, em ordem de versículo.
  final List<BiblePostcardMark> postcards;

  /// Cenas ligadas aos capítulos da Bíblia. O card usa as deste capítulo.
  final SceneHookIndex hookIndex;
  final ({int bookIndex, int chapter})? next;
  final Future<void> Function() onComplete;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;
  final VoidCallback onListen;
  final ValueChanged<int> onListenFrom;
  final void Function(int bookIndex, int chapter, int verse) onOpenRef;

  const _ChapterPage({
    super.key,
    required this.books,
    required this.bookIndex,
    required this.chapter,
    required this.reading,
    required this.highlightStart,
    required this.highlightEnd,
    this.postcards = const [],
    this.hookIndex = SceneHookIndex.empty,
    required this.next,
    required this.onComplete,
    required this.onPrevious,
    required this.onNext,
    required this.onListen,
    required this.onListenFrom,
    required this.onOpenRef,
  });

  @override
  State<_ChapterPage> createState() => _ChapterPageState();
}

class _ChapterPageState extends State<_ChapterPage> {
  late List<GlobalKey> _verseKeys;
  final _scroll = ScrollController();
  int? _selected;
  int? _speaking;
  bool _jumpedToHighlight = false;

  BibleBook get _book => widget.books[widget.bookIndex];
  List<String> get _verses => _book.chapters[widget.chapter - 1];
  String get _key =>
      ProgressService.bibleChapterKey(_book.abbrev, widget.chapter);

  @override
  void initState() {
    super.initState();
    _verseKeys = List.generate(_verses.length, (_) => GlobalKey());
    TtsService.instance.addListener(_onTts);
    _scheduleHighlightJump();
  }

  @override
  void didUpdateWidget(covariant _ChapterPage old) {
    super.didUpdateWidget(old);
    if (_verseKeys.length != _verses.length) {
      _verseKeys = List.generate(_verses.length, (_) => GlobalKey());
    }
    if (old.highlightStart != widget.highlightStart) {
      _jumpedToHighlight = false;
      _scheduleHighlightJump();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    TtsService.instance.removeListener(_onTts);
    super.dispose();
  }

  void _scheduleHighlightJump() {
    final start = widget.highlightStart;
    if (start == null || _jumpedToHighlight) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _jumpedToHighlight = true;
      _reveal(start, animate: false);
    });
  }

  void _reveal(int verse, {bool animate = true}) {
    if (verse < 1 || verse > _verseKeys.length) return;
    final ctx = _verseKeys[verse - 1].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.28,
        duration: animate && !MediaQuery.disableAnimationsOf(context)
            ? const Duration(milliseconds: 420)
            : Duration.zero,
        curve: AppMotion.move,
      );
      return;
    }
    // Versículo ainda não montado (lista virtualizada): aproxima e tenta de novo.
    if (!_scroll.hasClients) return;
    final estimate = (180.0 + (verse - 1) * 72.0).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    _scroll.jumpTo(estimate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final again = _verseKeys[verse - 1].currentContext;
      if (again == null) return;
      Scrollable.ensureVisible(again, alignment: 0.28, duration: Duration.zero);
    });
  }

  void _onTts() {
    final tts = TtsService.instance;
    final now = tts.sequenceKey == _key ? tts.sequenceIndex : null;
    final verse = now == null ? null : now + 1;
    if (verse == _speaking) return;
    setState(() => _speaking = verse);
    if (verse != null) _reveal(verse);
  }

  Future<void> _openVerse(int verse) async {
    ActHaptics.tap();
    setState(() => _selected = verse);
    final progress = context.read<ProgressService>();
    final scene = widget.hookIndex.pickVerse(
      widget.bookIndex,
      widget.chapter,
      verse,
      done: progress.sceneRevealed,
      trailSlug: widget.hookIndex.activeTrailSlug(progress),
    );
    await _showVerseActions(
      context,
      reading: widget.reading,
      book: _book,
      bookIndex: widget.bookIndex,
      chapter: widget.chapter,
      verse: verse,
      text: _verses[verse - 1],
      scene: scene,
      onListenFrom: () => widget.onListenFrom(verse),
      onOpenRef: widget.onOpenRef,
    );
    if (mounted) setState(() => _selected = null);
  }

  List<String>? _wordsFor;
  int _words = 0;

  /// Palavras ligadas ao original, por versículo (vazio = desligado ou
  /// tradução que não é em português — a ligação usa glosses em PT).
  Map<int, List<VerseWordLink>> _links = const {};
  String? _linksFor;

  void _syncStrongLinks(bool enabled) {
    final want = enabled
        ? '${widget.bookIndex}:${widget.chapter}:${_verses.length}'
        : null;
    if (want == _linksFor) return;
    _linksFor = want;
    if (want == null) {
      if (_links.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _links = const {});
        });
      }
      return;
    }
    final verses = _verses;
    unawaited(() async {
      try {
        final byVerse = await BibleStudyService.instance.chapterTokens(
          widget.bookIndex,
          widget.chapter,
        );
        final defs = await BibleStudyService.instance.definitionsFor({
          for (final ts in byVerse.values)
            for (final t in ts) t.strong,
        });
        final out = <int, List<VerseWordLink>>{};
        for (var i = 0; i < verses.length; i++) {
          // A few ms per verse on a slow phone: hand the frame back between
          // verses, or opening a chapter froze the reader.
          await Future<void>.delayed(Duration.zero);
          if (!mounted || _linksFor != want) return;
          final tokens = byVerse[i + 1];
          if (tokens == null || tokens.isEmpty) continue;
          final links = verseStudyLinks(verses[i], tokens, definitions: defs);
          if (links.isNotEmpty) out[i + 1] = links;
        }
        if (!mounted || _linksFor != want) return;
        setState(() => _links = out);
      } catch (_) {
        // Banco de estudo indisponível: lê sem marcas.
      }
    }());
  }

  void _studyWord(int verse, int tokenPos) {
    ActHaptics.tap();
    unawaited(
      showVerseStudySheet(
        context,
        bookIndex: widget.bookIndex,
        bookName: _book.name,
        chapter: widget.chapter,
        verse: verse,
        text: _verses[verse - 1],
        source: 'bible_word',
        onOpenRef: widget.onOpenRef,
        initialTokenPos: tokenPos,
      ),
    );
  }

  /// Selinho no versículo: o postal da cena, "Você esteve aqui".
  void _openPostcard(Postcard card) {
    ActHaptics.tap();
    showPostcardDetail(
      context,
      card,
      eyebrow: context.l10n.postcardYouWereHere,
      onRedo: () =>
          Navigator.of(context).pushNamed('/lesson', arguments: card.slug),
    );
  }

  /// Blocos já montados: o TTS troca o versículo lido a cada frase e o
  /// setState reconstruía o capítulo inteiro (até 176 blocos). Mesma
  /// instância = Flutter pula o bloco; só os que mudaram reconstroem.
  final Map<int, (Object, _VerseBlock)> _blocks = {};

  _VerseBlock _verseBlock(
    int i,
    String text,
    BibleReadingStyle reading, {
    required bool highlighted,
    required bool saved,
    required Color? noteColor,
    required String? noteLabel,
    BiblePostcardMark? postcard,
  }) {
    final number = i + 1;
    final pin = postcard != null && postcard.start == number;
    final sig = (
      text,
      reading,
      highlighted,
      _selected == number,
      _speaking == number,
      saved,
      noteColor,
      noteLabel,
      _verseKeys[i],
      postcard?.card.slug,
      pin,
      _links[number],
    );
    final hit = _blocks[i];
    if (hit != null && hit.$1 == sig) return hit.$2;
    final block = _VerseBlock(
      key: _verseKeys[i],
      number: number,
      text: text,
      reading: reading,
      highlighted: highlighted,
      selected: _selected == number,
      speaking: _speaking == number,
      saved: saved,
      noteColor: noteColor,
      noteLabel: noteLabel,
      postcard: postcard?.card,
      pin: pin,
      onPostcardTap: postcard == null
          ? null
          : () => _openPostcard(postcard.card),
      onTap: () => _openVerse(number),
      links: _links[number] ?? const [],
      onWordTap: (pos) => _studyWord(number, pos),
    );
    _blocks[i] = (sig, block);
    return block;
  }

  @override
  Widget build(BuildContext context) {
    final reading = widget.reading;
    final verses = _verses;
    final strongMarks = context.select((ProgressService p) {
      if (!p.bibleStrongMarks) return false;
      final id = BibleService.effectiveId(
        p.settings.bibleTranslationId,
        context.l10n.localeName,
      );
      return BibleService.byId(id).language == 'pt';
    });
    _syncStrongLinks(strongMarks);
    final translationId = context.select(
      (ProgressService p) => BibleService.effectiveId(
        p.settings.bibleTranslationId,
        context.l10n.localeName,
      ),
    );
    // Capítulo da leitura do grupo vale só se lido nesta semana: o lido
    // de antes volta a pedir "Concluir capítulo".
    final group = context.select((RoomService r) => r.currentReading);
    final inGroup =
        group != null &&
        group.bookAbbrev.toLowerCase() == _book.abbrev.toLowerCase() &&
        widget.chapter >= group.from &&
        widget.chapter <= group.to;
    final alreadyRead = context.select(
      (ProgressService p) => inGroup
          ? p.chaptersReadSince(
                  _book.abbrev,
                  widget.chapter,
                  widget.chapter,
                  group.week,
                ) >
                0
          : p.hasReadBibleChapter(_book.abbrev, widget.chapter),
    );
    // Fim do capítulo: marcado rápido demais (sem data) deixa concluir de
    // novo, para entrar no placar Leitura da Caravana.
    final counted = context.select(
      (ProgressService p) =>
          inGroup ||
          p.bibleChapterReadOn.containsKey(
            ProgressService.bibleChapterKey(_book.abbrev, widget.chapter),
          ),
    );
    final bmSig = context.select((ProgressService p) {
      final prefix = '${_book.abbrev.toLowerCase()}:${widget.chapter}:';
      return p.bibleBookmarks.where((k) => k.startsWith(prefix)).join('|');
    });
    final saved = <int>{
      for (final k in bmSig.split('|'))
        if (k.isNotEmpty) int.tryParse(k.split(':').last) ?? -1,
    };
    // Texto vai codificado: o select compara a string, e a nota pode ter
    // "=" ou "|".
    final noteSig = context.select((ProgressService p) {
      final prefix = '${_book.abbrev.toLowerCase()}:${widget.chapter}:';
      return [
        for (final e in p.bibleNotes.entries)
          if (e.key.startsWith(prefix) &&
              !e.value.deleted &&
              e.value.tag != null)
            '${e.key.split(':').last}=${e.value.tag!.id}=${Uri.encodeComponent(e.value.text)}',
      ].join('|');
    });
    final notes = <int, ({Color color, String label})>{};
    for (final pair in noteSig.split('|')) {
      if (pair.isEmpty) continue;
      final parts = pair.split('=');
      if (parts.length < 3) continue;
      final verse = int.tryParse(parts[0]);
      final tag = BibleNoteTag.fromId(parts[1]);
      if (verse == null || tag == null) continue;
      final text = Uri.decodeComponent(parts.sublist(2).join('=')).trim();
      notes[verse] = (
        color: tag.color,
        label: text.isEmpty ? bibleNoteTagLabel(context, tag) : text,
      );
    }
    if (!identical(_wordsFor, verses)) {
      _wordsFor = verses;
      _words = verses.fold<int>(0, (n, v) => n + v.split(' ').length);
    }
    final minutes = (_words / 200).ceil().clamp(1, 99);
    final pad = MediaQuery.paddingOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final side = width > 720 ? (width - 640) / 2 : AppSpace.xl + 4;

    // +2: cabeçalho (0) e rodapé (último). Versos no meio, sob demanda.
    return ListView.builder(
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(side, pad.top + 96, side, pad.bottom + 88),
      itemCount: verses.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Capítulo grande, com setas para o anterior e o próximo
              // (✓ ao lado se já lido); embaixo versículos · tempo e a
              // versão aberta — tocar troca.
              Row(
                children: [
                  _RoundButton(
                    tooltip: context.l10n.bibleReaderPrevChapter,
                    reading: reading,
                    onTap: widget.onPrevious,
                    child: CinematicIcon(
                      glyph: CinematicGlyph.back,
                      size: AppMetrics.iconMd,
                      accent: reading.ink,
                      framed: false,
                    ),
                  ),
                  Expanded(
                    child: Semantics(
                      label: [
                        context.l10n.bibleChapterLabel(widget.chapter),
                        if (alreadyRead) context.l10n.bibleReaderReadTag,
                      ].join(', '),
                      excludeSemantics: true,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              context.l10n.bibleChapterLabel(widget.chapter),
                              textAlign: TextAlign.center,
                              style: AppTypography.display(
                                size: 28,
                                color: reading.ink,
                              ),
                            ),
                          ),
                          if (alreadyRead) ...[
                            const SizedBox(width: 8),
                            const CinematicIcon(
                              glyph: CinematicGlyph.check,
                              size: AppMetrics.iconMd,
                              accent: AppRoles.success,
                              framed: false,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  _RoundButton(
                    tooltip: context.l10n.bibleReaderNextChapter,
                    reading: reading,
                    onTap: widget.next == null ? null : widget.onNext,
                    child: CinematicIcon(
                      glyph: CinematicGlyph.chevron,
                      size: AppMetrics.iconMd,
                      accent: reading.ink,
                      framed: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                [
                  context.l10n.bibleVerseCount(verses.length),
                  context.l10n.planMinutes(minutes),
                ].join(' · '),
                textAlign: TextAlign.center,
                style: reading.metaStyle,
              ),
              const SizedBox(height: AppSpace.sm),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ListenChip(
                      reading: reading,
                      chapterKey: _key,
                      onListen: widget.onListen,
                    ),
                    const SizedBox(width: 8),
                    _ListenSpeed(reading: reading),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: _VersionButton(
                  translation: BibleService.byId(translationId),
                  reading: reading,
                ),
              ),
              // Embaixo da barra o 1º versículo já traz folga (padding 6 +
              // meia entrelinha ≈ 11): o espaço vai todo em cima, para o vão
              // ficar igual dos dois lados.
              const SizedBox(height: AppSpace.md + 2),
              _InlineTextSize(reading: reading),
            ],
          );
        }
        if (index == verses.length + 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpace.xxxl),
              _ChapterEnd(
                reading: reading,
                books: widget.books,
                bookIndex: widget.bookIndex,
                bookName: _book.name,
                chapter: widget.chapter,
                alreadyRead: alreadyRead && counted,
                hookIndex: widget.hookIndex,
                next: widget.next,
                onComplete: widget.onComplete,
                onNext: widget.onNext,
              ),
            ],
          );
        }
        final i = index - 1;
        final postcard = widget.postcards
            .where((m) => m.covers(i + 1))
            .firstOrNull;
        return _verseBlock(
          i,
          verses[i],
          reading,
          highlighted:
              widget.highlightStart != null &&
              i + 1 >= widget.highlightStart! &&
              i + 1 <= (widget.highlightEnd ?? widget.highlightStart!),
          saved: saved.contains(i + 1),
          noteColor: notes[i + 1]?.color,
          noteLabel: notes[i + 1]?.label,
          postcard: postcard,
        );
      },
    );
  }
}

class _VerseBlock extends StatelessWidget {
  final int number;
  final String text;
  final BibleReadingStyle reading;
  final bool highlighted;
  final bool selected;
  final bool speaking;
  final bool saved;

  /// Cor do tema da anotação — pinta fundo e fio, por cima do favorito.
  final Color? noteColor;

  /// Texto da nota, ou o nome do tema quando a nota não tem texto.
  final String? noteLabel;

  /// Versículo de uma cena com postal: fio dourado na margem esquerda, fora
  /// do bloco (o sublinhado é só do Strong; a borda do bloco é da anotação e
  /// do favorito). O primeiro leva o selinho ([pin]), que abre o postal.
  final Postcard? postcard;
  final bool pin;
  final VoidCallback? onPostcardTap;
  final VoidCallback onTap;

  /// Palavras ligadas ao original (Strong): marcadas e tocáveis.
  final List<VerseWordLink> links;
  final ValueChanged<int>? onWordTap;

  const _VerseBlock({
    super.key,
    required this.number,
    required this.text,
    required this.reading,
    required this.highlighted,
    required this.selected,
    required this.speaking,
    required this.saved,
    required this.noteColor,
    this.noteLabel,
    this.postcard,
    this.pin = false,
    this.onPostcardTap,
    required this.onTap,
    this.links = const [],
    this.onWordTap,
  });

  @override
  Widget build(BuildContext context) {
    final lit = selected || speaking || highlighted;
    final note = noteColor;
    // A anotação pinta o texto na cor do tema (Promessa, Profecia…).
    final fill = lit
        ? reading.highlightFill
        : reading.page.withValues(alpha: 0);
    final marker = note?.withValues(alpha: reading.isDay ? 0.24 : 0.32);
    final motion = MediaQuery.disableAnimationsOf(context);

    final block = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onTap,
      child: AnimatedContainer(
        duration: motion ? Duration.zero : const Duration(milliseconds: 260),
        curve: AppMotion.enter,
        margin: EdgeInsets.only(
          bottom: BibleReadingStyle.verseGap(MediaQuery.textScalerOf(context)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppRadii.sm),
          border: Border(
            left: BorderSide(
              width: 2,
              color: reading.verseNumber.withValues(alpha: 0),
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: speaking
                  ? ValueListenableBuilder<({int start, int end})?>(
                      valueListenable: TtsService.instance.wordRange,
                      builder: (context, range, _) =>
                          _verseText(context, motion, range, marker),
                    )
                  : _verseText(context, motion, null, marker),
            ),
            if (saved) ...[
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: CinematicIcon(
                  glyph: CinematicGlyph.bookmark,
                  size: AppMetrics.iconSm,
                  accent: reading.ink,
                  framed: false,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      label: [
        context.l10n.bibleVerseSemantics(number, text),
        if (saved) context.l10n.bibleVerseSaved,
        ?noteLabel,
      ].join(' '),
      excludeSemantics: true,
      child: postcard == null
          ? block
          : Stack(
              clipBehavior: Clip.none,
              children: [
                block,
                // Cobre a margem de baixo também: versículos seguidos do
                // mesmo postal formam um fio só.
                Positioned(
                  left: -10,
                  top: 0,
                  bottom: 0,
                  width: 2.5,
                  child: ColoredBox(
                    color: AppRoles.reward.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
    );
  }

  /// Texto do versículo; com [range], a palavra falada agora fica marcada.
  Widget _verseText(
    BuildContext context,
    bool motion,
    ({int start, int end})? range,
    Color? marker,
  ) {
    return _VerseText(
      number: number,
      text: text,
      reading: reading,
      speaking: speaking,
      postcard: postcard,
      pin: pin,
      onPostcardTap: onPostcardTap,
      range: range,
      links: links,
      onWordTap: onWordTap,
      marker: marker,
    );
  }
}

/// Número do versículo: selo do tamanho do dígito, canto de peça pequena,
/// tinta do versículo. Largura fixa de propósito: dentro do WidgetSpan um
/// maxWidth infinito estica o selo na linha inteira (o 10 virava uma barra).
class _VerseIndex extends StatelessWidget {
  final int number;
  final BibleReadingStyle reading;
  final bool speaking;

  const _VerseIndex({
    required this.number,
    required this.reading,
    this.speaking = false,
  });

  @override
  Widget build(BuildContext context) {
    final verseInk = reading.verseStyle.color ?? reading.ink;
    final label = '$number';
    // Mais alto que 2× o raio xs: senão o canto fecha em círculo (1 dígito)
    // ou pílula (2+). O dígito da Exo 2 senta na base; sobe um pouco.
    const height = 22.0;
    final width = switch (label.length) {
      1 => 22.0,
      2 => 30.0,
      _ => 38.0,
    };
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: verseInk.withValues(alpha: speaking ? 0.2 : 0.1),
            borderRadius: BorderRadius.circular(AppRadii.xs),
            border: Border.all(color: verseInk, width: 1),
          ),
          child: Center(
            child: Transform.translate(
              offset: const Offset(0, -0.5),
              child: Text(
                label,
                textAlign: TextAlign.center,
                textHeightBehavior: const TextHeightBehavior(
                  applyHeightToFirstAscent: false,
                  applyHeightToLastDescent: false,
                ),
                style: reading.numberStyle.copyWith(
                  fontSize: 11,
                  height: 1,
                  letterSpacing: 0,
                  color: verseInk,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Texto do versículo. Guarda os reconhecedores de toque das palavras
/// ligadas ao original (precisam ser descartados).
class _VerseText extends StatefulWidget {
  final int number;
  final String text;
  final BibleReadingStyle reading;
  final bool speaking;
  final Postcard? postcard;
  final bool pin;
  final VoidCallback? onPostcardTap;
  final ({int start, int end})? range;
  final List<VerseWordLink> links;
  final ValueChanged<int>? onWordTap;
  final Color? marker;

  const _VerseText({
    required this.number,
    required this.text,
    required this.reading,
    required this.speaking,
    required this.postcard,
    required this.pin,
    required this.onPostcardTap,
    required this.range,
    required this.links,
    required this.onWordTap,
    required this.marker,
  });

  @override
  State<_VerseText> createState() => _VerseTextState();
}

class _VerseTextState extends State<_VerseText> {
  final _taps = <TapGestureRecognizer>[];

  void _clearTaps() {
    for (final r in _taps) {
      r.dispose();
    }
    _taps.clear();
  }

  @override
  void dispose() {
    _clearTaps();
    super.dispose();
  }

  /// Texto com as palavras do original marcadas: texto na tinta normal,
  /// só um sublinhado cheio na tinta de link do papel. Toque abre o Original já nessa palavra.
  List<InlineSpan> _linked(TextStyle base) {
    final reading = widget.reading;
    final text = widget.text;
    final tap = widget.onWordTap!;
    // Traço cheio na cor de link: o de 50% sumia no papel escuro.
    final marked = base.copyWith(
      decoration: TextDecoration.underline,
      decorationColor: reading.linkInk,
      decorationThickness: 2,
    );
    final out = <InlineSpan>[];
    var cursor = 0;
    for (final l in widget.links) {
      if (l.start < cursor || l.end > text.length) continue;
      if (l.start > cursor) {
        out.add(TextSpan(text: text.substring(cursor, l.start), style: base));
      }
      final r = TapGestureRecognizer()..onTap = () => tap(l.tokenPos);
      _taps.add(r);
      out.add(
        TextSpan(
          text: text.substring(l.start, l.end),
          style: marked,
          recognizer: r,
        ),
      );
      cursor = l.end;
    }
    if (cursor < text.length) {
      out.add(TextSpan(text: text.substring(cursor), style: base));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    _clearTaps();
    final reading = widget.reading;
    final text = widget.text;
    final postcard = widget.postcard;
    // O postal marca na margem (ver _VerseBlock): o sublinhado é só do Strong.
    // [marker] é o marca-texto: pinta a linha do texto, não um card.
    final base = reading.verseStyle.copyWith(backgroundColor: widget.marker);
    final r = widget.range;
    final valid = r != null && r.start >= 0 && r.end <= text.length;
    // Lendo em voz alta, a marca da palavra falada manda.
    final linked =
        !valid && widget.links.isNotEmpty && widget.onWordTap != null;
    return Text.rich(
      TextSpan(
        children: [
          if (widget.pin && postcard != null)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Semantics(
                button: true,
                label: context.l10n.postcardYouWereHere,
                child: GestureDetector(
                  onTap: widget.onPostcardTap,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Transform.rotate(
                      angle: -0.06,
                      child: PostcardPin(postcard: postcard),
                    ),
                  ),
                ),
              ),
            ),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: _VerseIndex(
              number: widget.number,
              reading: reading,
              speaking: widget.speaking,
            ),
          ),
          if (linked)
            ..._linked(base)
          else if (!valid)
            TextSpan(text: text, style: base)
          else ...[
            TextSpan(text: text.substring(0, r.start), style: base),
            TextSpan(
              text: text.substring(r.start, r.end),
              style: base.copyWith(
                color: reading.ink,
                backgroundColor: reading.verseNumber.withValues(alpha: 0.34),
              ),
            ),
            TextSpan(text: text.substring(r.end), style: base),
          ],
        ],
      ),
    );
  }
}

class _ChapterEnd extends StatelessWidget {
  final BibleReadingStyle reading;
  final List<BibleBook> books;
  final int bookIndex;
  final String bookName;
  final int chapter;
  final bool alreadyRead;
  final SceneHookIndex hookIndex;
  final ({int bookIndex, int chapter})? next;
  final Future<void> Function() onComplete;
  final VoidCallback onNext;

  const _ChapterEnd({
    required this.reading,
    required this.books,
    required this.bookIndex,
    required this.bookName,
    required this.chapter,
    required this.alreadyRead,
    required this.hookIndex,
    required this.next,
    required this.onComplete,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final n = next;
    final nextBook = n == null ? null : books[n.bookIndex];
    final nextPreview = nextBook?.chapters[n!.chapter - 1].first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Text(
            context.l10n.bibleReaderChapterEnd(bookName, chapter),
            style: reading.metaStyle.copyWith(fontStyle: FontStyle.italic),
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        alreadyRead
            ? OutlineCta(
                label: context.l10n.bibleReaderChapterDone,
                onTap: null,
                leading: CinematicGlyph.check,
                color: reading.verseNumber,
              )
            : CopperCta(
                label: context.l10n.bibleReaderCompleteChapter,
                leading: CinematicGlyph.check,
                trailing: null,
                expanded: true,
                onTap: onComplete,
              ),
        BibleSceneHookCard(
          reading: reading,
          index: hookIndex,
          bookIndex: bookIndex,
          chapter: chapter,
        ),
        if (n != null && nextBook != null) ...[
          const SizedBox(height: AppSpace.md),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onNext,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              child: Ink(
                padding: const EdgeInsets.all(AppSpace.lg),
                decoration: BoxDecoration(
                  color: reading.chipFill.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(color: reading.pageBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionLabel(
                            context.l10n.bibleReaderUpNext,
                            color: reading.verseNumber,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${nextBook.name} ${n.chapter}',
                            style: AppTypography.title(
                              size: 16,
                              color: reading.ink,
                            ),
                          ),
                          if (nextPreview != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              nextPreview,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.verse(
                                size: 16,
                                height: 1.35,
                                weight: FontWeight.w500,
                                fontStyle: FontStyle.italic,
                                color: reading.inkMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    CinematicIcon(
                      glyph: CinematicGlyph.forward,
                      size: AppMetrics.iconMd,
                      accent: reading.ink,
                      framed: false,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  final String tooltip;
  final BibleReadingStyle reading;
  final VoidCallback? onTap;
  final Widget child;

  const _RoundButton({
    required this.tooltip,
    required this.reading,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: tooltip,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 26,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Opacity(opacity: enabled ? 1 : 0.3, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ouvir / Parar o capítulo. No cabeçalho fica no fluxo da página; com
/// [floating], ganha sombra para pousar sobre o texto enquanto lê.
class _ListenChip extends StatelessWidget {
  final BibleReadingStyle reading;
  final String chapterKey;
  final VoidCallback onListen;
  final bool floating;

  const _ListenChip({
    required this.reading,
    required this.chapterKey,
    required this.onListen,
    this.floating = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: TtsService.instance,
      builder: (context, _) {
        final tts = TtsService.instance;
        final playing = tts.sequenceKey == chapterKey && tts.isSpeaking;
        final label = playing
            ? context.l10n.bibleReaderStop
            : context.l10n.bibleReaderListen;
        final ink = playing ? reading.page : reading.ink;
        return MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Semantics(
            button: true,
            label: label,
            excludeSemantics: true,
            child: Material(
              color: Colors.transparent,
              elevation: 0,
              child: InkWell(
                onTap: onListen,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: Ink(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: playing ? reading.ink : reading.chrome,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    border: Border.all(
                      color: playing ? reading.ink : reading.chromeBorder,
                    ),
                    boxShadow: floating
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: reading.isDay ? 0.12 : 0.4,
                              ),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CinematicIcon(
                        glyph: playing
                            ? CinematicGlyph.stop
                            : CinematicGlyph.echo,
                        size: AppMetrics.iconMd,
                        accent: ink,
                        framed: false,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: AppTypography.title(size: 14, color: ink),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Ritmo do Ouvir. Tocar passa para o próximo: devagar, normal, rápido.
class _ListenSpeed extends StatelessWidget {
  final BibleReadingStyle reading;

  const _ListenSpeed({required this.reading});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: TtsService.instance,
      builder: (context, _) {
        final speed = TtsService.instance.speed;
        final factor = switch (speed) {
          TtsSpeed.slow => '0.8×',
          TtsSpeed.normal => '1.0×',
          TtsSpeed.fast => '1.2×',
        };
        final name = switch (speed) {
          TtsSpeed.slow => context.l10n.ttsSpeedSlow,
          TtsSpeed.normal => context.l10n.ttsSpeedNormal,
          TtsSpeed.fast => context.l10n.ttsSpeedFast,
        };
        return Semantics(
          button: true,
          label: name,
          excludeSemantics: true,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                ActHaptics.tap();
                final order = TtsSpeed.values;
                final next = order[(speed.index + 1) % order.length];
                unawaited(TtsService.instance.setSpeed(next));
              },
              borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
              child: Ink(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: reading.chipFill,
                  borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
                  border: Border.all(color: reading.pageBorder),
                ),
                child: Text(
                  factor,
                  style: AppTypography.title(size: 14, color: reading.ink),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Sheets ──────────────────────────────────────────────────────────────

/// Painel no papel da leitura — a tinta clara some sobre o AppSheetPanel.
Widget _paperSheet(BibleReadingStyle reading, Widget child) {
  return DecoratedBox(
    decoration: BoxDecoration(
      color: reading.page,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadii.sheet),
      ),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.screen,
          AppSpace.sm,
          AppSpace.screen,
          AppSpace.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpace.lg),
              child: Center(child: SheetGrabber()),
            ),
            child,
          ],
        ),
      ),
    ),
  );
}

Future<void> _showVerseActions(
  BuildContext context, {
  required BibleReadingStyle reading,
  required BibleBook book,
  required int bookIndex,
  required int chapter,
  required int verse,
  required String text,
  required SceneHook? scene,
  required VoidCallback onListenFrom,
  required void Function(int bookIndex, int chapter, int verse) onOpenRef,
}) async {
  final progress = context.read<ProgressService>();
  final citation = '${book.name} $chapter:$verse';
  var saved = progress.isVerseBookmarked(book.abbrev, chapter, verse);
  final note = progress.verseNote(book.abbrev, chapter, verse);
  var openNote = false;

  Widget action({
    required CinematicGlyph glyph,
    required String label,
    String? detail,
    Color? accent,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(
            children: [
              CinematicIcon(
                glyph: glyph,
                size: AppMetrics.leadingIcon,
                accent: accent ?? reading.inkMuted,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title(size: 14, color: reading.ink),
                    ),
                    if (detail != null)
                      Text(
                        detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: reading.metaStyle,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  await showAppSheet<void>(
    context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheetState) => _paperSheet(
        reading,
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionLabel(citation, color: reading.verseNumber),
            const SizedBox(height: AppSpace.sm),
            Text(
              text,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.verse(
                size: 18,
                height: 1.4,
                weight: FontWeight.w500,
                color: reading.ink,
              ),
            ),
            if (note != null) ...[
              const SizedBox(height: AppSpace.md),
              _NoteCard(
                reading: reading,
                note: note,
                onTap: () {
                  openNote = true;
                  Navigator.pop(ctx);
                },
              ),
            ],
            const SizedBox(height: AppSpace.lg),
            Row(
              children: [
                for (final q in [
                  (
                    glyph: CinematicGlyph.bookmark,
                    label: saved
                        ? context.l10n.bibleVerseSaved
                        : context.l10n.bibleVerseSave,
                    lit: saved,
                    onTap: () async {
                      final added = await progress.toggleBibleBookmark(
                        book.abbrev,
                        chapter,
                        verse,
                      );
                      ActHaptics.light();
                      if (ctx.mounted) setSheetState(() => saved = added);
                    },
                  ),
                  (
                    glyph: CinematicGlyph.pencil,
                    label: note != null
                        ? context.l10n.bibleVerseNoted
                        : context.l10n.bibleVerseNote,
                    lit: note != null,
                    onTap: () {
                      ActHaptics.tap();
                      openNote = true;
                      Navigator.pop(ctx);
                    },
                  ),
                  (
                    glyph: CinematicGlyph.copy,
                    label: context.l10n.bibleVerseCopy,
                    lit: false,
                    onTap: () async {
                      await Clipboard.setData(
                        ClipboardData(text: '“$text” — $citation'),
                      );
                      ActHaptics.light();
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) {
                        showAppToastFor(
                          context,
                          message: context.l10n.bibleVerseCopied,
                          glyph: CinematicGlyph.copy,
                        );
                      }
                    },
                  ),
                  (
                    glyph: CinematicGlyph.share,
                    label: context.l10n.commonShare,
                    lit: false,
                    onTap: () async {
                      Navigator.pop(ctx);
                      await showShareVerseSheet(
                        context,
                        bookName: book.name,
                        chapter: chapter,
                        verse: verse,
                        text: text,
                        note: progress.verseNote(book.abbrev, chapter, verse),
                      );
                    },
                  ),
                ]) ...[
                  if (q.glyph != CinematicGlyph.bookmark)
                    const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: q.onTap,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        child: Ink(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 4,
                          ),
                          decoration: BoxDecoration(
                            color: q.lit
                                ? reading.highlightFill
                                : reading.chipFill.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(
                              color: q.lit
                                  ? reading.highlightBorder
                                  : reading.pageBorder,
                            ),
                          ),
                          child: Column(
                            children: [
                              CinematicIcon(
                                glyph: q.glyph,
                                size: AppMetrics.iconLg,
                                accent: reading.ink,
                                framed: false,
                              ),
                              const SizedBox(height: 6),
                              // Quatro lado a lado: o rótulo encolhe, não quebra.
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  q.label,
                                  maxLines: 1,
                                  style: AppTypography.label(
                                    size: 12,
                                    color: reading.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpace.md),
            if (scene case final hook?)
              BibleSceneHookCard(
                reading: reading,
                scene: hook,
                onOpen: (slug) {
                  Navigator.pop(ctx);
                  if (context.mounted) {
                    Navigator.of(context).pushNamed('/lesson', arguments: slug);
                  }
                },
              ),
            action(
              glyph: CinematicGlyph.echo,
              label: context.l10n.bibleVerseListenFromHere,
              detail: context.l10n.bibleVerseListenFromHereDetail,
              accent: reading.verseNumber,
              onTap: () {
                Navigator.pop(ctx);
                onListenFrom();
              },
            ),
            action(
              glyph: CinematicGlyph.book,
              label: context.l10n.bibleVerseCompare,
              detail: context.l10n.bibleVerseCompareDetail,
              accent: reading.verseNumber,
              onTap: () {
                Navigator.pop(ctx);
                showVerseCompareSheet(
                  context,
                  bookIndex: bookIndex,
                  bookName: book.name,
                  chapter: chapter,
                  verse: verse,
                  onOpenRef: onOpenRef,
                );
              },
            ),
            action(
              glyph: CinematicGlyph.scroll,
              label: context.l10n.bibleVerseStudy,
              detail: context.l10n.bibleVerseStudyDetail,
              accent: reading.verseNumber,
              onTap: () {
                Navigator.pop(ctx);
                showVerseStudySheet(
                  context,
                  bookIndex: bookIndex,
                  bookName: book.name,
                  chapter: chapter,
                  verse: verse,
                  text: text,
                  source: 'bible',
                  onOpenRef: onOpenRef,
                );
              },
            ),
          ],
        ),
      ),
    ),
  );

  if (openNote && context.mounted) {
    await _showNoteEditor(
      context,
      reading: reading,
      book: book,
      chapter: chapter,
      verse: verse,
      text: text,
    );
  }
}

/// Último tema escolhido — a próxima anotação já nasce nele.
BibleNoteTag? _lastNoteTag;

enum _NoteOutcome { saved, share, deleted }

/// Anotar: tema com cor (pinta o versículo) e texto opcional.
Future<void> _showNoteEditor(
  BuildContext context, {
  required BibleReadingStyle reading,
  required BibleBook book,
  required int chapter,
  required int verse,
  required String text,
}) async {
  final progress = context.read<ProgressService>();
  final existing = progress.verseNote(book.abbrev, chapter, verse);

  final outcome = await showAppSheet<_NoteOutcome>(
    context,
    builder: (ctx) => _NoteEditorSheet(
      reading: reading,
      book: book,
      chapter: chapter,
      verse: verse,
      text: text,
      existing: existing,
    ),
  );
  if (!context.mounted) return;
  if (outcome == _NoteOutcome.share) {
    await showShareVerseSheet(
      context,
      bookName: book.name,
      chapter: chapter,
      verse: verse,
      text: text,
      note: progress.verseNote(book.abbrev, chapter, verse),
    );
  } else if (outcome == _NoteOutcome.saved) {
    showAppToastFor(
      context,
      message: context.l10n.bibleNoteSaved,
      glyph: CinematicGlyph.pencil,
    );
  }
}

/// Sheet de anotação — controller vive no State até o unmount (após animação).
class _NoteEditorSheet extends StatefulWidget {
  final BibleReadingStyle reading;
  final BibleBook book;
  final int chapter;
  final int verse;
  final String text;
  final BibleNote? existing;

  const _NoteEditorSheet({
    required this.reading,
    required this.book,
    required this.chapter,
    required this.verse,
    required this.text,
    required this.existing,
  });

  @override
  State<_NoteEditorSheet> createState() => _NoteEditorSheetState();
}

class _NoteEditorSheetState extends State<_NoteEditorSheet> {
  late final TextEditingController _controller;
  late BibleNoteTag? _tag;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.existing?.text ?? '');
    _tag = widget.existing?.tag ?? _lastNoteTag;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reading = widget.reading;
    final book = widget.book;
    final existing = widget.existing;
    final progress = context.read<ProgressService>();

    Future<void> save(_NoteOutcome outcome) async {
      _lastNoteTag = _tag;
      await progress.setVerseNote(
        book.abbrev,
        widget.chapter,
        widget.verse,
        tag: _tag,
        text: _controller.text,
      );
      ActHaptics.light();
      if (context.mounted) Navigator.pop(context, outcome);
    }

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.sm),
      borderSide: BorderSide(color: reading.pageBorder),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: _paperSheet(
          reading,
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionLabel(
                '${book.name} ${widget.chapter}:${widget.verse}',
                color: reading.verseNumber,
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                widget.text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.verse(
                  size: 16,
                  height: 1.4,
                  weight: FontWeight.w500,
                  color: reading.ink,
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              SectionLabel(
                context.l10n.bibleNoteTheme,
                color: reading.verseNumber,
              ),
              const SizedBox(height: AppSpace.sm),
              Wrap(
                spacing: AppSpace.sm,
                runSpacing: AppSpace.sm,
                children: [
                  for (final t in BibleNoteTag.values)
                    BibleNoteTagChip(
                      label: bibleNoteTagLabel(context, t),
                      color: t.color,
                      selected: _tag == t,
                      ink: reading.ink,
                      idleFill: reading.chipFill.withValues(alpha: 0.7),
                      idleBorder: reading.pageBorder,
                      onTap: () {
                        ActHaptics.tap();
                        setState(() => _tag = t);
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpace.lg),
              TextField(
                controller: _controller,
                minLines: 2,
                maxLines: 5,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                style: AppTypography.body(size: 15, color: reading.ink),
                decoration: InputDecoration(
                  hintText: context.l10n.bibleNoteHint,
                  hintStyle: AppTypography.body(
                    size: 15,
                    color: reading.inkMuted,
                  ),
                  filled: true,
                  fillColor: reading.chipFill.withValues(alpha: 0.5),
                  counterStyle: reading.metaStyle,
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border.copyWith(
                    borderSide: BorderSide(
                      color: _tag?.color ?? reading.highlightBorder,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.md),
              CopperCta(
                label: context.l10n.bibleNoteSave,
                trailing: null,
                onTap: _tag == null ? null : () => save(_NoteOutcome.saved),
              ),
              const SizedBox(height: AppSpace.xs),
              TextCta(
                label: context.l10n.bibleNoteShare,
                leading: CinematicGlyph.share,
                color: reading.ink,
                onTap: _tag == null ? null : () => save(_NoteOutcome.share),
              ),
              if (existing != null) ...[
                const SizedBox(height: AppSpace.sm),
                GhostCta(
                  label: context.l10n.bibleNoteDelete,
                  danger: true,
                  expanded: true,
                  borderColor: reading.pageBorder,
                  onTap: () async {
                    await progress.setVerseNote(
                      book.abbrev,
                      widget.chapter,
                      widget.verse,
                      tag: null,
                      text: '',
                    );
                    ActHaptics.light();
                    if (context.mounted) {
                      Navigator.pop(context, _NoteOutcome.deleted);
                    }
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Anotação já feita, no topo das ações do versículo — toque para editar.
class _NoteCard extends StatelessWidget {
  final BibleReadingStyle reading;
  final BibleNote note;
  final VoidCallback onTap;

  const _NoteCard({
    required this.reading,
    required this.note,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = note.tag?.color ?? reading.verseNumber;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Ink(
          padding: const EdgeInsets.all(AppSpace.md),
          decoration: BoxDecoration(
            color: color.withValues(alpha: reading.isDay ? 0.12 : 0.2),
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border(left: BorderSide(color: color, width: 3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (note.tag != null)
                    Text(
                      bibleNoteTagLabel(context, note.tag!),
                      style: AppTypography.label(
                        size: 12,
                        letterSpacing: 0.3,
                        color: reading.ink,
                      ),
                    ),
                  const Spacer(),
                  CinematicIcon(
                    glyph: CinematicGlyph.pencil,
                    size: AppMetrics.iconMd,
                    accent: reading.inkMuted,
                    framed: false,
                  ),
                ],
              ),
              if (note.text.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  note.text,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(size: 14, color: reading.ink),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// "Aa" — tamanho do texto, papel e versão, com prévia ao vivo.
Future<void> _showReadingSettings(BuildContext context) {
  return showAppSheet<void>(
    context,
    barrierColor: Colors.transparent,
    builder: (ctx) => Consumer<ProgressService>(
      builder: (ctx, progress, _) {
        final settings = progress.settings;
        final activeId = BibleService.effectiveId(
          settings.bibleTranslationId,
          context.l10n.localeName,
        );
        final appearance = AppearanceStyle.resolve(settings.appearanceMode);
        final reading = BibleReadingStyle.resolve(
          appearance,
          readingNight: settings.bibleReadingNight,
          sepia: progress.bibleSepia,
        );
        final paper = !reading.isDay
            ? BiblePaper.night
            : progress.bibleSepia
            ? BiblePaper.sepia
            : BiblePaper.light;
        Future<void> setPaper(BiblePaper p) async {
          if (p == paper) return;
          ActHaptics.tap();
          await progress.setBibleSepia(p == BiblePaper.sepia);
          await progress.updateSettings(
            settings.copyWith(bibleReadingNight: p == BiblePaper.night),
          );
        }

        final a = Appearance.of(ctx);
        final active = BibleService.byId(activeId);
        // Rola: com a seção de voz, a folha passa da tela em celular pequeno.
        return AppSheetPanel(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.86,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSheetHeader(title: context.l10n.bibleReaderSettings),
                  const SizedBox(height: AppSpace.md),
                  // Prévia ao vivo: versão, papel e tamanho escolhidos.
                  _ReadingPreview(translation: active, reading: reading),
                  const SizedBox(height: AppSpace.xl),
                  SectionLabel(
                    context.l10n.bibleReaderPaper,
                    color: a.sectionLabel,
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Row(
                    children: [
                      for (final p in const [
                        BiblePaper.light,
                        BiblePaper.sepia,
                        BiblePaper.night,
                      ]) ...[
                        if (p != BiblePaper.light)
                          const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: _PaperSwatch(
                            paper: p,
                            appearance: appearance,
                            selected: p == paper,
                            onTap: () => setPaper(p),
                          ),
                        ),
                      ],
                    ],
                  ),
                  // Marcas do Strong: a ligação usa glosses em português.
                  if (active.language == 'pt') ...[
                    const SizedBox(height: AppSpace.xl),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SectionLabel(
                                context.l10n.bibleReaderStrongMarks,
                                color: a.sectionLabel,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context.l10n.bibleReaderStrongMarksBody,
                                style: AppTypography.body(
                                  size: 12,
                                  height: 1.35,
                                  color: a.textFaint,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpace.md),
                        Switch.adaptive(
                          value: progress.bibleStrongMarks,
                          onChanged: (v) {
                            ActHaptics.tap();
                            unawaited(progress.setBibleStrongMarks(v));
                          },
                          activeThumbColor: AppRoles.selected,
                          activeTrackColor: AppRoles.success,
                          inactiveThumbColor: a.textSecondary,
                          inactiveTrackColor: a.insetFill,
                          trackOutlineColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                                ? AppRoles.success
                                : a.cardBorder,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpace.xl),
                  SectionLabel(
                    context.l10n.bibleReaderVersion,
                    color: a.sectionLabel,
                  ),
                  const SizedBox(height: AppSpace.sm),
                  _VersionPicker(activeId: activeId),
                  const SizedBox(height: AppSpace.xl),
                  // Velocidade e voz do "Ouvir", na língua da versão aberta.
                  TtsVoiceSettings(
                    language: active.language,
                    labelColor: a.sectionLabel,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Versão aberta embaixo do capítulo ("João Ferreira de Almeida…⌄"): tocar
/// abre a folha só das versões.
class _VersionButton extends StatelessWidget {
  final BibleTranslation translation;
  final BibleReadingStyle reading;

  const _VersionButton({required this.translation, required this.reading});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${context.l10n.bibleReaderVersion}: ${translation.name}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () {
          ActHaptics.tap();
          _showVersionSheet(context);
        },
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  translation.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: reading.metaStyle,
                ),
              ),
              const SizedBox(width: 2),
              RotatedBox(
                quarterTurns: 1,
                child: ListChevron(size: 14, color: reading.inkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Folha só das versões (aberta pelo nome da versão no topo do capítulo).
Future<void> _showVersionSheet(BuildContext context) {
  return showAppSheet<void>(
    context,
    builder: (ctx) => Consumer<ProgressService>(
      builder: (ctx, progress, _) {
        final activeId = BibleService.effectiveId(
          progress.settings.bibleTranslationId,
          ctx.l10n.localeName,
        );
        return AppSheetPanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSheetHeader(title: ctx.l10n.bibleReaderVersion),
              const SizedBox(height: AppSpace.md),
              _VersionPicker(activeId: activeId),
            ],
          ),
        );
      },
    ),
  );
}

/// Todas as línguas numa faixa só: dá para ler a BSB com o app em PT. A
/// escolha fica guardada por idioma do app. Sem "em breve": a versão que
/// falta abre a folha de doar.
class _VersionPicker extends StatelessWidget {
  final String activeId;

  const _VersionPicker({required this.activeId});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final active = BibleService.byId(activeId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppChipGrid(
          columns: 3,
          children: [
            for (final lang in BibleService.textLanguages)
              for (final t in BibleService.translationsIn(lang))
                AppSelectChip(
                  label: '${t.shortName} · ${lang.toUpperCase()}',
                  selected: t.id == activeId,
                  fill: true,
                  fontSize: 12,
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppRadii.md),
                  ),
                  onTap: () => _applyTranslation(context, t),
                ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        Text(
          active.name,
          style: AppTypography.body(
            size: 13,
            weight: FontWeight.w700,
            color: a.textSecondary,
          ),
        ),
        if (active.attribution != null) ...[
          const SizedBox(height: 2),
          Text(
            active.attribution!,
            style: AppTypography.body(
              size: 11,
              height: 1.35,
              color: a.textFaint,
            ),
          ),
        ],
      ],
    );
  }
}

/// Salmo 119:105 na versão escolhida, no papel e no tamanho escolhidos.
/// Guarda o texto por tradução: o Consumer reconstrói a cada ajuste.
class _ReadingPreview extends StatefulWidget {
  final BibleTranslation translation;
  final BibleReadingStyle reading;

  const _ReadingPreview({required this.translation, required this.reading});

  @override
  State<_ReadingPreview> createState() => _ReadingPreviewState();
}

class _ReadingPreviewState extends State<_ReadingPreview> {
  final Map<String, String> _texts = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _ReadingPreview old) {
    super.didUpdateWidget(old);
    if (old.translation.id != widget.translation.id) _load();
  }

  Future<void> _load() async {
    final id = widget.translation.id;
    if (_texts.containsKey(id)) return;
    try {
      final text = await BibleService.instance.verseIn(id, 18, 119, 105);
      if (!mounted || text == null) return;
      setState(() => _texts[id] = text);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final reading = widget.reading;
    final t = widget.translation;
    final text = _texts[t.id] ?? context.l10n.bibleReaderPreviewVerse;
    final motion = MediaQuery.disableAnimationsOf(context);
    return AnimatedContainer(
      duration: motion ? Duration.zero : AppMotion.standard,
      curve: AppMotion.enter,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        color: reading.page,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: reading.pageBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSwitcher(
            duration: motion ? Duration.zero : AppMotion.standard,
            child: Text.rich(
              key: ValueKey('${t.id}|$text'),
              TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: _VerseIndex(number: 105, reading: reading),
                  ),
                  TextSpan(text: text, style: reading.verseStyle),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${context.l10n.bibleReaderPreviewRef} · ${t.shortName}',
            style: reading.metaStyle.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

Future<void> _applyTranslation(
  BuildContext context,
  BibleTranslation translation,
) async {
  final progress = context.read<ProgressService>();
  if (!translation.available) {
    ActHaptics.tap();
    await showAppDialog<void>(
      context,
      builder: (ctx) => AppDialog(
        face: CloudFace.triste,
        title: context.l10n.bibleTranslationSoonTitle,
        content: Text(context.l10n.bibleTranslationSoonBody(translation.name)),
        actions: [
          if (context.read<SubscriptionService>().supportConfigured)
            GhostCta(
              label: context.l10n.bibleDonate,
              onTap: () {
                Navigator.pop(ctx);
                openSupport(context);
              },
            ),
          CopperCta(
            label: context.l10n.commonGotIt,
            dense: true,
            trailing: null,
            onTap: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
    return;
  }
  final stored = progress.settings.bibleTranslationId;
  final locale = context.l10n.localeName;
  if (translation.id == BibleService.effectiveId(stored, locale)) return;
  ActHaptics.tap();
  await progress.updateSettings(
    progress.settings.copyWith(
      bibleTranslationId: BibleService.withChoice(
        stored,
        translation.id,
        locale,
      ),
    ),
  );
}

/// Arraste horizontal que vence o PageView do capítulo: aceita no toque,
/// antes da arena fechar, para o dedo na barra não virar de página.
class _SliderDrag extends HorizontalDragGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

/// Tamanho do texto no topo do capítulo: A− · barra · A+, compacto.
class _InlineTextSize extends StatefulWidget {
  final BibleReadingStyle reading;

  const _InlineTextSize({required this.reading});

  @override
  State<_InlineTextSize> createState() => _InlineTextSizeState();
}

class _InlineTextSizeState extends State<_InlineTextSize> {
  static const _min = 0.85;
  static const _max = 1.35;

  /// Passo do clique ao cruzar a barra (evita vibrar em todo pixel).
  int? _tick;
  bool _dirty = false;

  double _fromDx(double dx, double width) {
    const knob = _FontScaleTrack.knob;
    final travel = width - knob;
    if (travel <= 0) return _min;
    final t = ((dx - knob / 2) / travel).clamp(0.0, 1.0);
    final raw = _min + t * (_max - _min);
    return (raw * 100).round() / 100;
  }

  void _preview(ProgressService progress, double next) {
    if ((progress.settings.fontScale - next).abs() < 0.001) return;
    final step = (next * 20).round();
    if (_tick != step) {
      _tick = step;
      ActHaptics.tick();
    }
    _dirty = true;
    progress.previewFontScale(next);
  }

  void _commit(ProgressService progress) {
    _tick = null;
    if (!_dirty) return;
    _dirty = false;
    progress.updateSettings(progress.settings);
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.read<ProgressService>();
    final scale = context.select((ProgressService p) => p.settings.fontScale);
    final reading = widget.reading;

    Future<void> setScale(double delta) async {
      final next = (scale + delta).clamp(_min, _max);
      if (next == scale) return;
      ActHaptics.tap();
      await progress.updateSettings(
        progress.settings.copyWith(fontScale: next),
      );
    }

    // Letras alinhadas à margem dos versículos (padding 8 do bloco).
    Widget button(String label, bool enabled, double delta) => Semantics(
      button: true,
      label: '${context.l10n.bibleReaderTextSize} $label',
      child: InkWell(
        onTap: enabled ? () => setScale(delta) : null,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Container(
          width: 44,
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: delta < 0 ? Alignment.centerLeft : Alignment.centerRight,
          child: Text(
            label,
            style: AppTypography.title(
              size: label == 'A+' ? 17 : 13,
              color: enabled
                  ? reading.verseNumber
                  : reading.verseNumber.withValues(alpha: 0.35),
            ),
          ),
        ),
      ),
    );

    // Largura toda da coluna de leitura, como os versículos.
    return Row(
      children: [
        button('A−', scale > 0.86, -0.1),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return Semantics(
                slider: true,
                label: context.l10n.bibleReaderTextSize,
                value: '${(scale * 100).round()}%',
                onIncrease: scale < 1.34 ? () => setScale(0.1) : null,
                onDecrease: scale > 0.86 ? () => setScale(-0.1) : null,
                child: RawGestureDetector(
                  behavior: HitTestBehavior.opaque,
                  gestures: {
                    _SliderDrag:
                        GestureRecognizerFactoryWithHandlers<_SliderDrag>(
                          _SliderDrag.new,
                          (instance) {
                            instance.dragStartBehavior = DragStartBehavior.down;
                            instance.onStart = (d) {
                              _preview(
                                progress,
                                _fromDx(d.localPosition.dx, width),
                              );
                            };
                            instance.onUpdate = (d) {
                              _preview(
                                progress,
                                _fromDx(d.localPosition.dx, width),
                              );
                            };
                            instance.onEnd = (_) => _commit(progress);
                            instance.onCancel = () => _commit(progress);
                          },
                        ),
                  },
                  child: _FontScaleTrack(
                    t: ((scale - _min) / (_max - _min)).clamp(0.0, 1.0),
                    color: reading.verseNumber,
                    trackColor: Appearance.of(context).progressTrack,
                  ),
                ),
              );
            },
          ),
        ),
        button('A+', scale < 1.34, 0.1),
      ],
    );
  }
}

/// Trilho do tamanho do texto. O ponto fica visível nas duas pontas
/// para dar onde segurar.
class _FontScaleTrack extends StatelessWidget {
  final double t;
  final Color color;
  final Color trackColor;

  const _FontScaleTrack({
    required this.t,
    required this.color,
    required this.trackColor,
  });

  static const knob = 16.0;
  static const _track = 4.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final travel = (w - knob).clamp(0.0, w);
          final left = travel * t.clamp(0.0, 1.0);
          return Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: _track,
                decoration: BoxDecoration(
                  color: trackColor,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
              ),
              Container(
                width: left + knob / 2,
                height: _track,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
              ),
              Positioned(
                left: left,
                child: Container(
                  width: knob,
                  height: knob,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.7),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PaperSwatch extends StatelessWidget {
  final BiblePaper paper;
  final AppearanceStyle appearance;
  final bool selected;
  final VoidCallback onTap;

  const _PaperSwatch({
    required this.paper,
    required this.appearance,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final look = BibleReadingStyle.resolve(
      appearance,
      readingNight: paper == BiblePaper.night,
      sepia: paper == BiblePaper.sepia,
    );
    return Semantics(
      button: true,
      selected: selected,
      label: context.l10n.biblePaperSemantics(paper.label),
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: Ink(
            height: 64,
            decoration: BoxDecoration(
              color: look.page,
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(
                color: selected ? appearance.selected : look.pageBorder,
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Aa',
                  style: AppTypography.verse(
                    size: 21,
                    height: 1,
                    weight: FontWeight.w700,
                    color: look.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  paper.label,
                  style: AppTypography.label(size: 11, color: look.inkMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
