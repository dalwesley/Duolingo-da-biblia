import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_language.dart';
import '../services/analytics_service.dart';
import '../services/bible_service.dart';
import '../services/bible_study_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/study_gloss.dart';
import 'act_feel.dart';
import 'anan_speech.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'cloud_mascot.dart';
import 'ui_primitives.dart';
import 'verse_study_sheet.dart';

/// Um versículo em todas as traduções do app + o original (hebraico/grego).
///
/// Lista limpa: a versão em leitura (barra lateral), o original palavra por
/// palavra (toque abre o estudo) e as outras versões. Segurar um bloco copia;
/// copiar tudo e compartilhar ficam no título; setas andam pelo capítulo.
Future<void> showVerseCompareSheet(
  BuildContext context, {
  required int bookIndex,
  required String bookName,
  required int chapter,
  required int verse,
  void Function(int bookIndex, int chapter, int verse)? onOpenRef,
}) async {
  unawaited(
    AnalyticsService.instance.logEvent('verse_compare_open', {
      'book_index': bookIndex,
    }),
  );
  await showAppSheet<void>(
    context,
    builder: (_) => _VerseCompareSheet(
      bookIndex: bookIndex,
      bookName: bookName,
      chapter: chapter,
      verse: verse,
      onOpenRef: onOpenRef,
    ),
  );
  // As outras traduções pesam ~15 MB cada; só a ativa fica na memória.
  BibleService.instance.releaseExtras();
}

typedef _Row = ({BibleTranslation translation, String? text});

typedef _OriginalWord = ({
  String surface,
  String translit,
  String strong,
  String morph,
  String gloss,
  String definition,
});

class _Original {
  final bool hebrew;
  final List<_OriginalWord> words;

  const _Original({required this.hebrew, required this.words});

  String get text => words.map((w) => w.surface).join(' ');
}

class _Payload {
  final List<_Row> rows;
  final int verseCount;

  const _Payload({required this.rows, required this.verseCount});
}

/// Cor de cada língua do texto (sigla da versão e capitular).
Color _languageTone(String language) => switch (language) {
  'en' => AppColors.cedar,
  'es' => AppColors.clay,
  _ => AppRoles.navBible,
};

class _VerseCompareSheet extends StatefulWidget {
  final int bookIndex;
  final String bookName;
  final int chapter;
  final int verse;
  final void Function(int bookIndex, int chapter, int verse)? onOpenRef;

  const _VerseCompareSheet({
    required this.bookIndex,
    required this.bookName,
    required this.chapter,
    required this.verse,
    this.onOpenRef,
  });

  @override
  State<_VerseCompareSheet> createState() => _VerseCompareSheetState();
}

class _VerseCompareSheetState extends State<_VerseCompareSheet> {
  late int _verse = widget.verse;
  late Future<_Payload> _payload;
  late Future<_Original?> _original;

  String get _ref => '${widget.bookName} ${widget.chapter}:$_verse';

  @override
  void initState() {
    super.initState();
    _payload = _loadPayload(_verse);
    _original = _loadOriginal(_verse);
  }

  void _step(int delta, int verseCount) {
    final next = _verse + delta;
    if (next < 1 || next > verseCount) return;
    ActHaptics.tap();
    setState(() {
      _verse = next;
      _payload = _loadPayload(next);
      _original = _loadOriginal(next);
    });
  }

  /// Ativa primeiro; depois PT → EN → ES, a padrão de cada língua antes (JFAAL
  /// antes da TB). TB entra: comparar é o lugar dela.
  Future<_Payload> _loadPayload(int verse) async {
    final bible = BibleService.instance;
    final active = bible.translationId;
    final order = [
      BibleService.byId(active),
      for (final lang in BibleService.textLanguages)
        for (final t in [
          ...BibleService.translationsIn(
            lang,
          ).where((t) => t.id == BibleService.effectiveId('', lang)),
          ...BibleService.translationsIn(
            lang,
          ).where((t) => t.id != BibleService.effectiveId('', lang)),
        ])
          if (t.available && t.id != active) t,
    ];

    // Em paralelo: cada tradução parseia no seu isolate.
    Future<_Row> load(BibleTranslation t) async {
      try {
        final text = await bible.verseIn(
          t.id,
          widget.bookIndex,
          widget.chapter,
          verse,
        );
        return (translation: t, text: text);
      } catch (e) {
        debugPrint('[STWAY:Compare] ${t.id} failed: $e');
        return (translation: t, text: null);
      }
    }

    final rows = await Future.wait([for (final t in order) load(t)]);
    var verseCount = verse;
    try {
      final books = await bible.books();
      verseCount = books[widget.bookIndex].chapters[widget.chapter - 1].length;
    } catch (_) {}
    return _Payload(rows: rows, verseCount: verseCount);
  }

  Future<_Original?> _loadOriginal(int verse) async {
    try {
      final study = await BibleStudyService.instance.studyVerse(
        widget.bookIndex,
        widget.chapter,
        verse,
      );
      final tokens = study.tokens.where((t) => t.surface.trim().isNotEmpty);
      if (tokens.isEmpty) return null;
      // Definições acham a palavra quando o texto usa outro sinônimo
      // ("trevas" para o gloss "escuridão", "face" para "rosto").
      var defs = const <String, String>{};
      try {
        defs = await BibleStudyService.instance.definitionsFor(
          tokens.map((t) => t.strong),
        );
      } catch (_) {}
      return _Original(
        hebrew: tokens.first.strong.toUpperCase().startsWith('H'),
        words: [
          for (final t in tokens)
            (
              surface: t.surface.trim(),
              translit: t.translit.trim(),
              strong: t.strong,
              morph: t.morph,
              gloss: t.gloss,
              definition: defs[t.strong] ?? '',
            ),
        ],
      );
    } catch (e) {
      // Banco de estudo indisponível (ex.: plugin sem restart): sem original.
      debugPrint('[STWAY:Compare] original failed: $e');
      return null;
    }
  }

  /// Segurar um bloco: copia só aquela versão.
  Future<void> _copyOne(String label, String text) async {
    final message = context.l10n.bibleVerseCopied;
    await Clipboard.setData(ClipboardData(text: '$text\n— $_ref ($label)'));
    ActHaptics.light();
    if (!mounted) return;
    await showAppToastFor(
      context,
      message: message,
      glyph: CinematicGlyph.copy,
    );
  }

  Future<String> _allText(List<_Row> rows) async {
    final l10n = context.l10n;
    final original = await _original;
    return [
      _ref,
      '',
      for (final r in rows)
        if (r.text != null) '${r.translation.shortName} — ${r.text}',
      if (original != null) ...[
        '',
        '${original.hebrew ? l10n.bibleCompareHebrew : l10n.bibleCompareGreek}'
            ' — ${original.text}',
      ],
      '',
      l10n.bibleShareTextFooter,
    ].join('\n');
  }

  Future<void> _copyAll(List<_Row> rows) async {
    final message = context.l10n.bibleCompareCopiedAll;
    final text = await _allText(rows);
    await Clipboard.setData(ClipboardData(text: text));
    ActHaptics.light();
    if (!mounted) return;
    await showAppToastFor(
      context,
      message: message,
      glyph: CinematicGlyph.copy,
    );
  }

  Future<void> _shareAll(List<_Row> rows) async {
    ActHaptics.tap();
    final text = await _allText(rows);
    await SharePlus.instance.share(ShareParams(text: text, subject: _ref));
  }

  void _study(String verseText) {
    Navigator.pop(context);
    showVerseStudySheet(
      context,
      bookIndex: widget.bookIndex,
      bookName: widget.bookName,
      chapter: widget.chapter,
      verse: _verse,
      text: verseText,
      source: 'compare',
      onOpenRef: widget.onOpenRef,
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9 - bottom - 40;

    return AppSheetPanel(
      padding: const EdgeInsets.only(top: AppSpace.sm),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: FutureBuilder<_Payload>(
          future: _payload,
          builder: (context, snap) {
            final loading = snap.connectionState != ConnectionState.done;
            final payload = loading ? null : snap.data;
            Widget headerIcon(
              CinematicGlyph glyph,
              String tip,
              VoidCallback? onTap,
            ) {
              return IconButton(
                tooltip: tip,
                visualDensity: VisualDensity.compact,
                onPressed: onTap,
                icon: CinematicIcon(
                  glyph: glyph,
                  size: AppMetrics.iconMd,
                  accent: a.textSecondary,
                  framed: false,
                ),
              );
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Ações nos cantos; o título fica centrado como num códice.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    children: [
                      if (payload != null) ...[
                        headerIcon(
                          CinematicGlyph.copy,
                          context.l10n.bibleCompareCopyAll,
                          () => _copyAll(payload.rows),
                        ),
                        headerIcon(
                          CinematicGlyph.share,
                          context.l10n.commonShare,
                          () => _shareAll(payload.rows),
                        ),
                      ],
                      const Spacer(),
                      AppCloseButton(onPressed: () => Navigator.pop(context)),
                    ],
                  ),
                ),
                _CompareTitle(
                  eyebrow: context.l10n.bibleVerseCompare,
                  title: _ref,
                ),
                if (payload != null && payload.verseCount > 1)
                  _VerseStepper(
                    verse: _verse,
                    total: payload.verseCount,
                    onStep: (d) => _step(d, payload.verseCount),
                  ),
                Flexible(
                  child: AnimatedSwitcher(
                    duration: AppMotion.standard,
                    child: payload == null
                        ? const _CompareLoading()
                        : _CompareBody(
                            key: ValueKey(_verse),
                            rows: payload.rows,
                            original: _original,
                            bottomInset: bottom,
                            onCopy: _copyOne,
                            onStudy: () => _study(
                              payload.rows.isEmpty
                                  ? ''
                                  : (payload.rows.first.text ?? ''),
                            ),
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// COMPARAR VERSÕES / Gênesis 1:1 / filete — centrado.
class _CompareTitle extends StatelessWidget {
  final String eyebrow;
  final String title;

  const _CompareTitle({required this.eyebrow, required this.title});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final accent = a.ink(AppColors.sand);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 2),
      child: Column(
        children: [
          Text(
            eyebrow.toUpperCase(),
            textAlign: TextAlign.center,
            style: AppTypography.label(
              size: 11,
              letterSpacing: 2.4,
              color: accent,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.display(
              size: 30,
              weight: FontWeight.w700,
              color: a.text,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 120,
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  accent.withValues(alpha: 0),
                  accent,
                  accent.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ‹  Versículo 3 de 31  › — discreto, anda pelo capítulo sem fechar a folha.
class _VerseStepper extends StatelessWidget {
  final int verse;
  final int total;
  final ValueChanged<int> onStep;

  const _VerseStepper({
    required this.verse,
    required this.total,
    required this.onStep,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    Widget arrow(CinematicGlyph glyph, int delta, String tip, bool on) {
      return IconButton(
        tooltip: tip,
        visualDensity: VisualDensity.compact,
        onPressed: on ? () => onStep(delta) : null,
        icon: Opacity(
          opacity: on ? 1 : 0.25,
          child: CinematicIcon(
            glyph: glyph,
            size: AppMetrics.iconSm,
            accent: a.textSecondary,
            framed: false,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          arrow(
            CinematicGlyph.back,
            -1,
            context.l10n.bibleComparePrevVerse,
            verse > 1,
          ),
          SizedBox(
            width: 150,
            child: Text(
              context.l10n.bibleCompareVerseOf(verse, total),
              textAlign: TextAlign.center,
              style: AppTypography.body(size: 13, color: a.textFaint),
            ),
          ),
          arrow(
            CinematicGlyph.chevron,
            1,
            context.l10n.bibleCompareNextVerse,
            verse < total,
          ),
        ],
      ),
    );
  }
}

class _CompareBody extends StatelessWidget {
  final List<_Row> rows;
  final Future<_Original?> original;
  final double bottomInset;
  final Future<void> Function(String label, String text) onCopy;
  final VoidCallback onStudy;

  const _CompareBody({
    super.key,
    required this.rows,
    required this.original,
    required this.bottomInset,
    required this.onCopy,
    required this.onStudy,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final sand = a.ink(AppColors.sand);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 6, 16, AppSpace.lg + bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // O original abre a página no seu próprio cartão (tom areia); cada
          // versão vem no seu poço, tingido de leve na cor da língua (a em
          // leitura primeiro).
          Container(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.scene),
              color: sand.withValues(alpha: a.onDark ? 0.07 : 0.06),
              border: Border.all(color: sand.withValues(alpha: 0.2)),
            ),
            child: _OriginalBlock(
              future: original,
              verseText: _portugueseText(rows),
              onCopy: onCopy,
              onStudy: onStudy,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _VersionBlock(row: rows[i], onCopy: onCopy),
          ],
        ],
      ),
    );
  }
}

/// Texto em português do versículo (a versão em leitura vem primeiro): o
/// sentido de cada palavra do original segue a palavra que ele usa.
String _portugueseText(List<_Row> rows) {
  for (final r in rows) {
    final text = r.text;
    if (r.translation.language == 'pt' && text != null && text.isNotEmpty) {
      return text;
    }
  }
  return '';
}

/// Sentido da palavra do original neste versículo, curto, para ir em cima
/// dela ("criou", "céus"). O "e" grudado no começo (וְ) entra na frente.
/// `את` só marca o objeto, não se traduz: fica vazio (ou só "e" em `וְאֵת`).
String _wordGloss(_OriginalWord w, String verseText, bool hebrew) {
  final and = hebrew && w.morph.toUpperCase().startsWith('HC/');
  if (w.strong.toUpperCase() == 'H0853') return and ? 'e' : '';
  if (w.gloss.trim().isEmpty) return '';
  final view = buildTokenStudyView(
    strong: w.strong,
    morph: w.morph,
    tokenGloss: w.gloss,
    definition: w.definition,
    verseText: verseText,
    hebrew: hebrew,
  );
  final gloss = view.gloss.trim();
  if (gloss.isEmpty) return '';
  return and ? 'e $gloss' : gloss;
}

/// Sentidos em fila, na ordem do original lida em português: "E terra havia
/// sem forma e vazia e trevas sobre face abismo, e Espírito Deus pairava…".
/// O atnach (֑), a pausa maior do versículo, vira vírgula.
String _literalLine(List<_OriginalWord> words, List<String?> glosses) {
  final parts = <String>[];
  for (var i = 0; i < words.length; i++) {
    final g = glosses[i]?.trim() ?? '';
    if (g.isEmpty) continue;
    parts.add(words[i].surface.contains('\u0591') ? '$g,' : g);
  }
  if (parts.isEmpty) return '';
  var line = parts.join(' ');
  if (line.endsWith(',')) line = line.substring(0, line.length - 1);
  return '${line[0].toUpperCase()}${line.substring(1)}.';
}

/// Sigla da versão + língua, na cor da língua: "BSB · EN".
class _Tag extends StatelessWidget {
  final String text;
  final Color color;

  const _Tag({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTypography.label(size: 11, color: color));
  }
}

/// Um bloco de versão. A em leitura ganha só a barra lateral e letra maior.
class _VersionBlock extends StatelessWidget {
  final _Row row;
  final Future<void> Function(String label, String text) onCopy;

  const _VersionBlock({required this.row, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final t = row.translation;
    final tone = a.ink(_languageTone(t.language));
    final text = row.text;
    final verseStyle = AppTypography.verse(
      size: 19,
      height: 1.4,
      color: a.text,
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Tag(text: '${t.shortName} · ${t.language.toUpperCase()}', color: tone),
        const SizedBox(height: 6),
        if (text == null)
          Text(
            context.l10n.bibleCompareMissing,
            style: AppTypography.body(size: 14, color: a.textFaint),
          )
        else
          Text(text, style: verseStyle),
      ],
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: text == null ? null : () => onCopy(t.shortName, text),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.scene),
          color: tone.withValues(alpha: a.onDark ? 0.07 : 0.06),
          border: Border.all(color: tone.withValues(alpha: 0.2)),
        ),
        child: content,
      ),
    );
  }
}

/// Original: o sentido em cima de cada palavra, a transliteração embaixo
/// (hebraico da direita para a esquerda). Tocar numa palavra ou no link abre
/// o estudo.
class _OriginalBlock extends StatelessWidget {
  final Future<_Original?> future;
  final String verseText;
  final Future<void> Function(String label, String text) onCopy;
  final VoidCallback onStudy;

  const _OriginalBlock({
    required this.future,
    required this.verseText,
    required this.onCopy,
    required this.onStudy,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final tone = a.ink(AppColors.sand);
    return FutureBuilder<_Original?>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(AppSpace.sm),
            child: AppSpinner(inline: true),
          );
        }
        final o = snap.data;
        if (o == null) {
          return Row(
            children: [
              const CloudMascot(face: CloudFace.triste, size: 34),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.bibleCompareOriginalMissing,
                  style: AppTypography.body(
                    size: 13,
                    height: 1.35,
                    color: a.textFaint,
                  ),
                ),
              ),
            ],
          );
        }
        // Os sentidos vêm do léxico em português: só com o app em português.
        final glossed = Localizations.localeOf(context).languageCode == 'pt';
        final language = o.hebrew
            ? context.l10n.bibleCompareHebrew
            : context.l10n.bibleCompareGreek;
        final glosses = [
          for (final w in o.words)
            glossed ? _wordGloss(w, verseText, o.hebrew) : null,
        ];
        // Hebraico corre da direita para a esquerda: a linha literal devolve
        // os sentidos na ordem de leitura do português.
        final literal = glossed && o.hebrew
            ? _literalLine(o.words, glosses)
            : '';
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPress: () => onCopy(language, o.text),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: _Tag(text: language.toUpperCase(), color: a.textFaint),
              ),
              if (o.hebrew) ...[
                // const SizedBox(height: 3),
                Text(
                  context.l10n.bibleCompareRtlHint,
                  textAlign: TextAlign.center,
                  style: AppTypography.body(
                    size: 11,
                    color: a.textFaint,
                  ).copyWith(fontStyle: FontStyle.italic),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                textDirection: o.hebrew ? TextDirection.rtl : TextDirection.ltr,
                spacing: 14,
                runSpacing: glossed ? 14 : 10,
                children: [
                  for (var i = 0; i < o.words.length; i++)
                    _Word(
                      surface: o.words[i].surface,
                      translit: o.words[i].translit,
                      gloss: glosses[i],
                      hebrew: o.hebrew,
                      onTap: onStudy,
                    ),
                ],
              ),
              if (literal.isNotEmpty) ...[
                const SizedBox(height: 14),
                Center(
                  child: _Tag(
                    text: context.l10n.bibleCompareLiteral.toUpperCase(),
                    color: a.textFaint,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  literal,
                  textAlign: TextAlign.center,
                  style: AppTypography.body(
                    size: 14,
                    height: 1.4,
                    color: a.text,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Align(
                child: InkWell(
                  onTap: onStudy,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.l10n.bibleCompareStudyCta,
                          style: AppTypography.body(
                            size: 13,
                            weight: FontWeight.w700,
                            color: tone,
                          ),
                        ),
                        const SizedBox(width: 6),
                        CinematicIcon(
                          glyph: CinematicGlyph.forward,
                          size: AppMetrics.chipIcon,
                          accent: tone,
                          framed: false,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Word extends StatelessWidget {
  final String surface;
  final String translit;

  /// null = sem linha de sentido; vazio = linha em branco (mantém o alinhamento).
  final String? gloss;
  final bool hebrew;
  final VoidCallback onTap;

  const _Word({
    required this.surface,
    required this.translit,
    required this.gloss,
    required this.hebrew,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (gloss case final gloss?)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 112),
              child: Text(
                gloss.isEmpty ? ' ' : gloss,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  size: 12,
                  height: 1.15,
                  weight: FontWeight.w700,
                  color: a.ink(AppColors.sand),
                ),
              ),
            ),
          Text(
            surface,
            textDirection: hebrew ? TextDirection.rtl : TextDirection.ltr,
            style: AppTypography.original(
              hebrew: hebrew,
              size: hebrew ? 28 : 21,
              height: 1.25,
              color: a.text,
            ),
          ),
          if (translit.isNotEmpty)
            Text(
              translit,
              style: AppTypography.body(
                size: 11,
                color: a.textFaint,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
        ],
      ),
    );
  }
}

/// Anan avisa que está buscando o versículo nas versões (leva ~1 s na 1ª vez).
class _CompareLoading extends StatelessWidget {
  const _CompareLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, AppSpace.xl, 28, AppSpace.xl),
      child: AnanSpeech(
        face: CloudFace.carregando,
        ananSize: 72,
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        child: Text(
          context.l10n.bibleCompareLoading,
          textAlign: TextAlign.center,
          style: AppTypography.body(
            size: 15,
            height: 1.35,
            weight: FontWeight.w600,
            color: AnanSpeechBubble.ink,
          ),
        ),
      ),
    );
  }
}
