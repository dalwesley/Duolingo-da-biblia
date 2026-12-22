import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/memory_ladder.dart';
import '../data/memory_verses.dart';
import '../l10n/app_language.dart';
import 'bible_reader_screen.dart';
import '../services/bible_service.dart';
import '../services/progress_service.dart';
import '../services/sound_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/layout_utils.dart';
import '../utils/day_phase.dart';
import '../widgets/act_feel.dart';
import '../widgets/anan_speech.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/cloud_mascot.dart';
import '../widgets/cloze_pieces.dart';
import '../widgets/immersive_background.dart';
import '../widgets/stage_plate.dart';
import '../widgets/stage_tag.dart';
import '../widgets/top_bar.dart';
import '../widgets/ui_primitives.dart';

/// Memorizar — o versículo perde palavras até sumir ([MemoryLadder]),
/// com revisão espaçada: revisões vencidas primeiro, depois versos novos.
class MemoryScreen extends StatefulWidget {
  const MemoryScreen({super.key});

  /// Versículos por sessão (o teto de passos do dia sai daqui).
  static const maxDeck = MemoryLadder.maxDeck;

  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

/// Uma ficha da bandeja; [id] separa duas fichas com a mesma palavra.
class _Chip {
  final int id;
  final String word;

  const _Chip(this.id, this.word);
}

class _MemoryScreenState extends State<MemoryScreen>
    with TickerProviderStateMixin {
  final _random = math.Random();

  // Baralho.
  List<MemoryVerse> _deck = const [];
  Set<String> _reviewIds = const {};
  bool _practice = false;
  int _index = 0;
  List<bool?> _results = const [];
  bool _loading = true;
  bool _caughtUp = false;
  int _nextDueDays = 0;
  bool _finished = false;
  int _passed = 0;
  int _failed = 0;
  int _earned = 0;
  int _tomorrow = 0;

  // Passada do versículo atual.
  List<LadderToken> _tokens = const [];
  List<int> _rungs = const [MemoryLadder.firstRung];
  int _rungPos = 0;
  int _errors = 0;
  int _blanks = 0;
  List<int> _hidden = const [];
  int _cursor = 0;
  List<_Chip> _tray = const [];

  /// Fichas já usadas do lote: somem mas guardam o lugar (nada pula
  /// debaixo do dedo).
  Set<int> _used = const {};
  int _chipSeq = 0;
  int _blankWrong = 0;
  int? _shakeChip;
  int _shakeTick = 0;
  Timer? _shakeReset;

  /// Entre o último acerto e o próximo degrau: toques ignorados.
  bool _advancing = false;

  /// Degrau fechado: as palavras postas viram pílula de ouro (acerto).
  bool _rungDone = false;

  // Degrau sem ajuda: carta que vira.
  bool _revealed = false;
  bool _answering = false;

  late final AnimationController _pulse;
  late final AnimationController _reveal;

  int get _rung => _rungs[_rungPos];
  MemoryVerse get _current => _deck[_index];

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _reveal = AnimationController(vsync: this, duration: AppMotion.slow);
    _load();
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    _shakeReset?.cancel();
    _pulse.dispose();
    _reveal.dispose();
    super.dispose();
  }

  // ── Baralho ───────────────────────────────────────────────────────────

  Future<void> _load({bool practice = false}) async {
    final progress = context.read<ProgressService>();
    setState(() => _loading = true);
    final today = MemoryLadder.today();

    final List<String> ids;
    final Set<String> reviews;
    if (practice) {
      // Treino livre: versos já vistos, sem mexer em nível nem data.
      final seen = MemoryDeckPlan.poolIds(
        progress,
      ).toSet().where(progress.memorySeen).toList()..shuffle(_random);
      ids = seen.take(MemoryLadder.maxNew).toList();
      reviews = const {};
    } else {
      final plan = MemoryDeckPlan.build(progress, today: today);
      ids = [...plan.reviews, ...plan.fresh];
      reviews = plan.reviews.toSet();
    }

    final deck = <MemoryVerse>[];
    for (final id in ids) {
      final verse = await _resolve(id);
      if (verse != null) deck.add(verse);
    }
    if (!mounted) return;

    if (deck.isEmpty) {
      // Nada vencido: quando vence a próxima.
      final upcoming = [
        for (final id in MemoryDeckPlan.poolIds(progress))
          if (progress.memoryDueDay(id) case final d? when d > today) d,
      ];
      setState(() {
        _loading = false;
        _caughtUp = true;
        _finished = false;
        _nextDueDays = upcoming.isEmpty ? 0 : upcoming.reduce(math.min) - today;
      });
      return;
    }

    setState(() {
      _deck = deck;
      _reviewIds = reviews;
      _practice = practice;
      _results = List<bool?>.filled(deck.length, null);
      _index = 0;
      _loading = false;
      _caughtUp = false;
      _finished = false;
      _passed = 0;
      _failed = 0;
      _earned = 0;
    });
    _startVerse();
  }

  Future<MemoryVerse?> _resolve(String id) async {
    for (final v in MemoryVerseCatalog.curated) {
      if (v.id == id) return v;
    }
    // Favorito: "bm:<abbrev>:<cap>:<vers>", texto da TB offline.
    final parts = id.split(':');
    if (parts.length != 4 || parts[0] != 'bm') return null;
    final abbrev = parts[1];
    final chapter = int.tryParse(parts[2]);
    final verse = int.tryParse(parts[3]);
    if (chapter == null || verse == null) return null;
    final text = await BibleService.instance.verseText(abbrev, chapter, verse);
    if (text == null || text.trim().isEmpty) return null;
    var name = abbrev.toUpperCase();
    for (final book in await BibleService.instance.books()) {
      if (book.abbrev.toLowerCase() == abbrev.toLowerCase()) {
        name = book.name;
        break;
      }
    }
    return MemoryVerse(
      id: id,
      reference: '$name $chapter:$verse',
      text: text,
      abbrev: abbrev,
      chapter: chapter,
      verse: verse,
    );
  }

  // ── Escada ────────────────────────────────────────────────────────────

  void _startVerse() {
    final level = context.read<ProgressService>().memoryScore(_current.id);
    _tokens = MemoryLadder.tokenize(_current.text);
    _rungs = MemoryLadder.rungsFor(level);
    _rungPos = 0;
    _errors = 0;
    _blanks = MemoryLadder.blanksFor(_tokens, level);
    _enterRung();
  }

  void _enterRung() {
    TtsService.instance.stop();
    setState(() {
      _advancing = false;
      _rungDone = false;
      _blankWrong = 0;
      _shakeChip = null;
      _hidden = MemoryLadder.hiddenAt(_tokens, _rung);
      _cursor = 0;
      _tray = const [];
      _used = const {};
      _revealed = false;
    });
    if (_rung == MemoryLadder.recallRung) {
      _reveal.value = 0;
      _pulse.repeat(reverse: true);
    } else {
      if (_hidden.isNotEmpty) {
        _pulse.repeat(reverse: true);
        _fillTray();
      } else {
        _pulse.stop();
      }
    }
  }

  /// Próximo lote de fichas: as palavras das próximas lacunas, embaralhadas
  /// (nunca na ordem certa quando há mais de uma).
  void _fillTray() {
    final end = math.min(_cursor + MemoryLadder.trayBatch, _hidden.length);
    final words = [
      for (var i = _cursor; i < end; i++) _tokens[_hidden[i]].core,
    ];
    var chips = [for (final w in words) _Chip(_chipSeq++, w)];
    if (chips.length > 1) {
      for (var tries = 0; tries < 6; tries++) {
        chips.shuffle(_random);
        final same = [
          for (var i = 0; i < chips.length; i++)
            MemoryLadder.norm(chips[i].word) == MemoryLadder.norm(words[i]),
        ].every((x) => x);
        if (!same) break;
      }
    }
    setState(() {
      _tray = chips;
      _used = const {};
    });
  }

  void _onChip(_Chip chip) {
    if (_advancing || _cursor >= _hidden.length || _used.contains(chip.id)) {
      return;
    }
    final expected = _tokens[_hidden[_cursor]].core;
    if (MemoryLadder.norm(chip.word) == MemoryLadder.norm(expected)) {
      ActHaptics.tick();
      setState(() {
        _used = {..._used, chip.id};
        _cursor++;
        _blankWrong = 0;
        _shakeChip = null;
      });
      if (_cursor >= _hidden.length) {
        _rungComplete();
      } else if (_used.length >= _tray.length) {
        _fillTray();
      }
      return;
    }
    ActHaptics.error();
    SoundService.instance.playWrong();
    setState(() {
      _errors++;
      _blankWrong++;
      _shakeChip = chip.id;
      _shakeTick++;
    });
    _shakeReset?.cancel();
    _shakeReset = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _shakeChip = null);
    });
  }

  Future<void> _rungComplete() async {
    _advancing = true;
    setState(() => _rungDone = true);
    SoundService.instance.playCorrect();
    // Um respiro com o verso inteiro de volta antes do próximo degrau.
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    _nextRung();
  }

  void _nextRung() {
    if (_rungPos + 1 < _rungs.length) {
      setState(() => _rungPos++);
      _enterRung();
      return;
    }
    // Revisão termina nas iniciais: o resultado é o que foi conferido.
    _finishVerse(passed: _errors <= MemoryLadder.allowedErrors(_blanks));
  }

  void _revealCard() {
    if (_revealed || _reveal.isAnimating) return;
    _pulse.stop();
    setState(() => _revealed = true);
    _reveal.forward(from: 0);
  }

  /// Degrau sem ajuda: firma só se as fichas foram bem e a pessoa sabia.
  Future<void> _answer({required bool knew}) async {
    if (_answering || !_revealed || _finished) return;
    _answering = true;
    try {
      await _finishVerse(
        passed: knew && _errors <= MemoryLadder.allowedErrors(_blanks),
      );
    } finally {
      _answering = false;
    }
  }

  Future<void> _finishVerse({required bool passed}) async {
    final progress = context.read<ProgressService>();
    if (!_practice) {
      // Cada versículo paga na hora (ranking e sequência; ProgressService).
      final r = await progress.recordMemoryLadder(_current.id, passed: passed);
      _earned += r.steps;
    }
    if (!mounted) return;
    if (passed) {
      SoundService.instance.playCorrect();
      _passed++;
    } else {
      _failed++;
    }
    setState(() => _results[_index] = passed);

    if (_index + 1 < _deck.length) {
      setState(() => _index++);
      _startVerse();
      return;
    }

    TtsService.instance.stop();
    if (!_practice) await progress.finishMemoryDeck();
    if (!mounted) return;
    _pulse.stop();
    setState(() {
      _tomorrow = MemoryDeckPlan.dueCount(
        progress,
        today: MemoryLadder.today() + 1,
      );
      _finished = true;
    });
  }

  // ── Tela ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final mode = context.select(
      (ProgressService p) => p.settings.appearanceMode,
    );
    final appearance = AppearanceStyle.resolve(mode);

    return Appearance(
      mode: mode,
      style: appearance,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: appearance.systemOverlay,
        child: Scaffold(
          backgroundColor: DayPhaseHelper.scaffoldBackground(appearance.phase),
          body: ImmersiveBackground(
            appearance: appearance,
            frameChild: false,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpace.screen,
                    MediaQuery.viewPaddingOf(context).top + AppSpace.sm,
                    AppSpace.screen,
                    0,
                  ),
                  child: TopBar(
                    inline: true,
                    immersive: true,
                    dark: true,
                    title: context.l10n.memoryTitle,
                    subtitle: context.l10n.memorySubtitle,
                    onBack: () => Navigator.pop(context),
                    leadingGlyph: CinematicGlyph.heart,
                  ),
                ),
                Expanded(
                  child: ContentFrame(
                    child: _loading
                        ? const AppSpinner()
                        : _caughtUp
                        ? _CaughtUpPane(
                            nextDueDays: _nextDueDays,
                            onPractice: () => _load(practice: true),
                            onClose: () => Navigator.pop(context),
                          )
                        : _finished
                        ? _DonePane(
                            known: _passed,
                            learning: _failed,
                            earned: _earned,
                            practice: _practice,
                            tomorrow: _tomorrow,
                            streak: context.select(
                              (ProgressService p) => p.streak,
                            ),
                            onAgain: () => _load(practice: _practice),
                            onClose: () => Navigator.pop(context),
                          )
                        : _session(appearance),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Luz do palco e das lacunas (a cor do Memorizar na Hoje), no lugar da
  /// luz do modo que a cena usa.
  static const _accent = AppRoles.presence;

  Widget _session(AppearanceStyle appearance) {
    final recall = _rung == MemoryLadder.recallRung;
    final l10n = context.l10n;
    final tag = _practice
        ? l10n.memoryTagPractice
        : (_reviewIds.contains(_current.id)
              ? l10n.memoryTagReview
              : l10n.memoryTagNew);

    final Widget card = recall
        ? _RecallCard(
            key: ValueKey('recall-$_index'),
            verse: _current,
            revealed: _revealed,
            pulse: _pulse,
            reveal: _reveal,
            accent: _accent,
            onReveal: _revealCard,
          )
        // Soltar uma peça em qualquer ponto do palco = tocar nela.
        : DragTarget<_Chip>(
            key: ValueKey('rung-$_index-$_rung'),
            onWillAcceptWithDetails: (d) =>
                !_advancing && !_used.contains(d.data.id),
            onAcceptWithDetails: (d) => _onChip(d.data),
            builder: (context, candidates, _) => _LadderCard(
              reference: _current.reference,
              tokens: _tokens,
              rung: _rung,
              hidden: _hidden,
              cursor: _cursor,
              done: _rungDone,
              pulse: _pulse,
              accent: _accent,
              hovering: candidates.isNotEmpty,
            ),
          );

    final Widget bottom;
    if (_rung == MemoryLadder.firstRung) {
      bottom = CopperCta(
        key: const ValueKey('continue'),
        label: l10n.commonContinue,
        onTap: _nextRung,
      );
    } else if (!recall) {
      final expected = _cursor < _hidden.length
          ? MemoryLadder.norm(_tokens[_hidden[_cursor]].core)
          : null;
      bottom = _ChipTray(
        key: ValueKey('tray-$_index-$_rung'),
        accent: _accent,
        chips: _tray,
        used: _used,
        // Dois erros na mesma lacuna: a ficha certa acende.
        hintWord: _blankWrong >= 2 ? expected : null,
        shakeChip: _shakeChip,
        shakeTick: _shakeTick,
        onTap: _onChip,
      );
    } else {
      bottom = AnimatedBuilder(
        key: const ValueKey('recall'),
        animation: _reveal,
        builder: (context, _) {
          if (!_revealed) {
            return CopperCta(
              label: l10n.memoryReveal,
              trailing: CinematicGlyph.spark,
              onTap: _revealCard,
            );
          }
          if (_reveal.value < 0.4) {
            return const SizedBox(height: CopperCta.height);
          }
          return _AnswerRow(
            onLearning: () => _answer(knew: false),
            onKnown: () => _answer(knew: true),
          );
        },
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.screen,
        AppSpace.sm,
        AppSpace.screen,
        AppSpace.xxl + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProgressHeader(
            index: _index,
            results: _results,
            trackColor: appearance.progressTrack,
            earned: _earned,
          ),
          const SizedBox(height: AppSpace.md),
          // O pedido do degrau na fala do Anan, como em todo gesto da cena.
          _GestureCue(
            prompt: switch (_rung) {
              1 => l10n.memoryRungRead,
              2 => l10n.memoryRungFill,
              3 => l10n.memoryRungFew,
              4 => l10n.memoryRungInitials,
              _ => l10n.memoryFrontHint,
            },
            tag: tag,
            rungs: _rungs,
            position: _rungPos,
            hop: '$_index-$_rung-$_cursor',
          ),
          const SizedBox(height: AppSpace.md),
          Expanded(
            child: AnimatedSwitcher(
              duration: AppMotion.standard,
              switchInCurve: AppMotion.enter,
              switchOutCurve: AppMotion.exit,
              child: card,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          AnimatedSize(
            duration: AppMotion.standard,
            curve: AppMotion.enter,
            alignment: Alignment.bottomCenter,
            child: AnimatedSwitcher(
              duration: AppMotion.standard,
              switchInCurve: AppMotion.enter,
              switchOutCurve: AppMotion.exit,
              transitionBuilder: (widget, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.12),
                    end: Offset.zero,
                  ).animate(anim),
                  child: widget,
                ),
              ),
              child: bottom,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Cabeçalho ───────────────────────────────────────────────────────────

/// Toque na etiqueta do versículo: o capítulo no leitor, com o verso marcado.
void _openChapter(BuildContext context, String reference) {
  if (reference.trim().isEmpty) return;
  ActHaptics.tap();
  BibleReaderScreen.open(context, reference);
}

class _ProgressHeader extends StatelessWidget {
  final int index;
  final List<bool?> results;
  final Color trackColor;

  /// Passos já pagos no baralho (cada versículo paga ao fechar).
  final int earned;

  const _ProgressHeader({
    required this.index,
    required this.results,
    required this.trackColor,
    this.earned = 0,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Column(
      children: [
        Row(
          children: [
            SectionLabel(context.l10n.memoryCard),
            const Spacer(),
            // Passos sempre à vista: o total sobe a cada versículo pago.
            AnimatedSwitcher(
              duration: AppMotion.standard,
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: earned > 0
                  ? Padding(
                      key: ValueKey(earned),
                      padding: const EdgeInsets.only(right: AppSpace.sm),
                      child: StepsReward(steps: earned, solid: false),
                    )
                  : const SizedBox.shrink(),
            ),
            Text(
              '${index + 1}  ·  ${results.length}',
              style: AppTypography.label(
                size: 12,
                color: a.textFaint,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        // Um traço por verso: verde = firmou, âmbar = volta amanhã, claro = o atual.
        Row(
          children: [
            for (var i = 0; i < results.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: AnimatedContainer(
                  duration: AppMotion.standard,
                  curve: AppMotion.enter,
                  height: i == index ? 8 : 6,
                  decoration: BoxDecoration(
                    color: switch (results[i]) {
                      true => AppRoles.success,
                      false => AppRoles.lamp,
                      null => i == index ? a.chrome : trackColor,
                    },
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// O Anan ao lado pedindo o gesto do degrau; no rodapé do balão, se é
/// verso novo ou revisão e em que degrau da escada a pessoa está.
class _GestureCue extends StatelessWidget {
  final String prompt;
  final String tag;
  final List<int> rungs;
  final int position;
  final Object hop;

  const _GestureCue({
    required this.prompt,
    required this.tag,
    required this.rungs,
    required this.position,
    required this.hop,
  });

  @override
  Widget build(BuildContext context) {
    const ink = AnanSpeechBubble.ink;
    return AnanSideSpeech(
      bubblePadding: AnanSideSpeech.compactPadding,
      radius: AppRadii.scene,
      hop: hop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            prompt,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.title(size: 18, height: 1.08, color: ink),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                tag,
                style: AppTypography.label(
                  size: 11,
                  color: ink.withValues(alpha: 0.55),
                  letterSpacing: 0.4,
                ),
              ),
              const Spacer(),
              for (var i = 0; i < rungs.length; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                AnimatedContainer(
                  duration: AppMotion.standard,
                  curve: AppMotion.enter,
                  width: i == position ? 16 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i < position
                        ? AppRoles.presence
                        : (i == position
                              ? AppRoles.action
                              : ink.withValues(alpha: 0.16)),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ── Cartão ──────────────────────────────────────────────────────────────

/// Degraus 1–4: o palco da cena ([StagePlate], etiqueta do versículo à
/// esquerda, Ouvir à direita) onde o versículo é montado.
///
/// "Monte o versículo": o verso nasce da esquerda para a direita. O que já
/// foi montado fica à vista (a palavra posta pela pessoa em ouro, as que o
/// degrau deixa à vista entram sozinhas); o cursor marca onde entra a
/// próxima; o resto aparece apagado — pontinhos iguais (nenhum tamanho de
/// palavra a adivinhar) ou, no degrau das iniciais, só a primeira letra.
class _LadderCard extends StatelessWidget {
  final String reference;
  final List<LadderToken> tokens;
  final int rung;
  final List<int> hidden;
  final int cursor;
  final bool done;
  final Animation<double> pulse;
  final Color accent;

  /// Peça arrastada sobre o palco: o cursor acende.
  final bool hovering;

  const _LadderCard({
    required this.reference,
    required this.tokens,
    required this.rung,
    required this.hidden,
    required this.cursor,
    required this.done,
    required this.pulse,
    required this.accent,
    this.hovering = false,
  });

  /// Verso curto cresce para ocupar o palco; longo encolhe antes de rolar.
  double get _size {
    final n = tokens.length;
    if (n <= 16) return 28;
    if (n <= 28) return 24;
    return 21;
  }

  /// Primeiro token ainda não montado (fim do verso quando acabou).
  int get _next => cursor < hidden.length ? hidden[cursor] : tokens.length;

  /// O que o Ouvir lê: o montado e uma pausa no lugar do resto (ler o que
  /// falta entregaria a resposta), como no palco da cena.
  String get _spoken {
    final built = tokens.take(_next).join(' ');
    return _next < tokens.length ? '$built …' : built;
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final size = _size;
    final style = clozeVerseStyle(size: size, height: 1.55, color: a.text);
    final next = _next;
    final placed = {
      for (var i = 0; i < cursor && i < hidden.length; i++) hidden[i],
    };

    final spans = <InlineSpan>[];
    for (var i = 0; i < next; i++) {
      final t = tokens[i];
      final gap = i == tokens.length - 1 ? '' : ' ';
      if (!placed.contains(i)) {
        spans.add(TextSpan(text: '$t$gap'));
        continue;
      }
      if (t.lead.isNotEmpty) spans.add(TextSpan(text: t.lead));
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          style: style,
          child: TweenAnimationBuilder<double>(
            // A palavra chega: cresce e acende no lugar.
            key: ValueKey('placed-$i'),
            tween: Tween(begin: 0.6, end: 1),
            duration: AppMotion.standard,
            curve: Curves.easeOutBack,
            builder: (context, t, child) =>
                Transform.scale(scale: t, child: child),
            child: ClozeWord(
              word: t.core,
              size: size,
              accent: accent,
              state: done ? ClozeState.correct : ClozeState.picked,
            ),
          ),
        ),
      );
      spans.add(TextSpan(text: '${t.trail}$gap'));
    }

    if (next < tokens.length) {
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: _BuildCaret(
            size: size,
            accent: accent,
            pulse: pulse,
            hot: hovering,
          ),
        ),
      );
      final rest = tokens.sublist(next);
      final pending = rung >= MemoryLadder.lastChipRung
          ? rest
                .map(
                  (t) => t.isWord
                      ? '${t.core.characters.first}${t.trail}'
                      : t.lead,
                )
                .join(' ')
          : List.filled(rest.where((t) => t.isWord).length, '·').join(' ');
      spans.add(
        TextSpan(
          text: ' $pending',
          style: style.copyWith(
            color: a.text.withValues(alpha: 0.32),
            letterSpacing: rung >= MemoryLadder.lastChipRung ? 1.5 : 4,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        // Palco baixo (telefone pequeno): mesmo cabeçalho, respiro menor.
        final compact = box.maxHeight < 240;
        return StagePlate(
          accent: done || hovering ? AppRoles.action : accent,
          lit: done || hovering,
          tint: true,
          radius: AppRadii.scene,
          height: double.infinity,
          padding: compact
              ? const EdgeInsets.fromLTRB(14, 12, 14, 18)
              : const EdgeInsets.fromLTRB(16, 14, 16, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      // Abre o capítulo só na leitura ou no fim: no meio
                      // da montagem o texto entregaria as palavras.
                      child: VerseTag(
                        reference: reference,
                        onTap: rung <= MemoryLadder.firstRung || done
                            ? () => _openChapter(context, reference)
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Palco estreito: Ouvir só no ícone, a referência inteira.
                  ListenTag(parts: [_spoken], compact: box.maxWidth < 300),
                ],
              ),
              SizedBox(height: compact ? 10 : 14),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, inner) => SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: inner.maxHeight),
                      child: Center(
                        child: Text.rich(
                          TextSpan(style: style, children: spans),
                          textAlign: TextAlign.center,
                        ),
                      ),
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

/// Cursor de montagem: onde entra a próxima palavra. Pulsa na luz do palco;
/// com peça arrastada por cima, engrossa em ouro.
class _BuildCaret extends StatelessWidget {
  final double size;
  final Color accent;
  final Animation<double> pulse;
  final bool hot;

  const _BuildCaret({
    required this.size,
    required this.accent,
    required this.pulse,
    required this.hot,
  });

  @override
  Widget build(BuildContext context) {
    final color = hot ? AppRoles.action : accent;
    return RepaintBoundary(
      child: FadeTransition(
        opacity: hot
            ? const AlwaysStoppedAnimation(1)
            : pulse.drive(
                CurveTween(
                  curve: AppMotion.move,
                ).chain(Tween<double>(begin: 0.35, end: 1)),
              ),
        child: AnimatedContainer(
          duration: AppMotion.quick,
          width: hot ? 5 : 3,
          height: size * 1.05,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Fichas ──────────────────────────────────────────────────────────────

/// Banco de palavras no arranjo da cena: 2–3 peças numa faixa, 4 em
/// duas de duas, 5–6 em duas de três. Peça usada fica apagada
/// no lugar (nada pula debaixo do dedo).
class _ChipTray extends StatelessWidget {
  final Color accent;
  final List<_Chip> chips;
  final Set<int> used;
  final String? hintWord;
  final int? shakeChip;
  final int shakeTick;
  final ValueChanged<_Chip> onTap;

  const _ChipTray({
    super.key,
    required this.accent,
    required this.chips,
    required this.used,
    required this.hintWord,
    required this.shakeChip,
    required this.shakeTick,
    required this.onTap,
  });

  Widget _tile(_Chip c, {bool fill = false}) {
    final isUsed = used.contains(c.id);
    final state = isUsed
        ? ClozeState.dimmed
        : c.id == shakeChip
        ? ClozeState.wrong
        // Dois erros na mesma lacuna: a peça certa acende.
        : (hintWord != null && MemoryLadder.norm(c.word) == hintWord)
        ? ClozeState.picked
        : ClozeState.idle;
    final tile = ClozeWordTile(
      key: ValueKey('chip-${c.id}-${c.id == shakeChip ? shakeTick : 0}'),
      label: c.word,
      state: state,
      accent: accent,
      fill: fill,
      onTap: isUsed ? null : () => onTap(c),
    );
    // Arrastar até o palco dá no mesmo que tocar: ninguém precisa mirar.
    return LayoutBuilder(
      builder: (context, box) {
        final look = Appearance.of(context);
        return Draggable<_Chip>(
          data: c,
          maxSimultaneousDrags: isUsed ? 0 : 1,
          onDragStarted: ActHaptics.light,
          feedback: Appearance(
            style: look,
            mode: AppearanceMode.automatic,
            child: Material(
              color: Colors.transparent,
              child: SizedBox(
                width: fill && box.maxWidth.isFinite ? box.maxWidth : null,
                child: ClozeWordTile(
                  label: c.word,
                  state: ClozeState.picked,
                  accent: accent,
                  fill: fill,
                ),
              ),
            ),
          ),
          childWhenDragging: ClozeWordTile(
            label: c.word,
            state: ClozeState.dimmed,
            accent: accent,
            fill: fill,
          ),
          child: tile,
        );
      },
    );
  }

  Widget _row(List<_Chip> slice) => Row(
    children: [
      for (var i = 0; i < slice.length; i++) ...[
        if (i > 0) const SizedBox(width: 10),
        Expanded(child: _tile(slice[i], fill: true)),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final n = chips.length;
    if (n == 0) return const SizedBox(height: 56);
    if (n == 1) return Center(child: _tile(chips.first));
    if (n <= 3) return _row(chips);
    if (n == 4) {
      return Column(
        children: [
          _row(chips.sublist(0, 2)),
          const SizedBox(height: 10),
          _row(chips.sublist(2)),
        ],
      );
    }
    // 5–6: duas faixas de três.
    return Column(
      children: [
        _row(chips.sublist(0, 3)),
        const SizedBox(height: 10),
        _row(chips.sublist(3)),
      ],
    );
  }
}

// ── Degrau sem ajuda: recitar e revelar ─────────────────────────────────

/// Degrau 5 no mesmo palco dos outros: antes de revelar, só a referência e
/// as linhas do verso veladas (respirando); revelado, o versículo inteiro
/// aparece e o Ouvir também. [reveal] vai de 0 a 1 na revelação.
class _RecallCard extends StatelessWidget {
  final MemoryVerse verse;
  final bool revealed;
  final Animation<double> pulse;
  final Animation<double> reveal;
  final Color accent;
  final VoidCallback onReveal;

  const _RecallCard({
    super.key,
    required this.verse,
    required this.revealed,
    required this.pulse,
    required this.reveal,
    required this.accent,
    required this.onReveal,
  });

  /// Mesma régua de letra do palco de montagem.
  double get _size {
    final n = MemoryLadder.tokenize(verse.text).length;
    if (n <= 16) return 28;
    if (n <= 28) return 24;
    return 21;
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final style = clozeVerseStyle(size: _size, height: 1.55, color: a.text);
    return Semantics(
      button: !revealed,
      label: revealed ? null : context.l10n.memoryReveal,
      child: GestureDetector(
        onTap: revealed
            ? null
            : () {
                ActHaptics.light();
                onReveal();
              },
        behavior: HitTestBehavior.opaque,
        child: LayoutBuilder(
          builder: (context, box) {
            final compact = box.maxHeight < 240;
            return AnimatedBuilder(
              animation: Listenable.merge([pulse, reveal]),
              builder: (context, _) {
                final t = AppMotion.enter.transform(reveal.value);
                // Revelado é leitura, como o degrau 1: mesmo céu do palco
                // (o aceso dourado é da peça certa, não do texto).
                return StagePlate(
                  accent: accent,
                  tint: true,
                  radius: AppRadii.scene,
                  height: double.infinity,
                  padding: compact
                      ? const EdgeInsets.fromLTRB(14, 12, 14, 18)
                      : const EdgeInsets.fromLTRB(16, 14, 16, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              // Capítulo só depois de revelar.
                              child: VerseTag(
                                reference: verse.reference,
                                onTap: revealed
                                    ? () =>
                                          _openChapter(context, verse.reference)
                                    : null,
                              ),
                            ),
                          ),
                          // Ouvir só depois: antes entregaria a resposta.
                          if (revealed) ...[
                            const SizedBox(width: 8),
                            Opacity(
                              opacity: t,
                              child: ListenTag(
                                parts: [verse.text],
                                compact: box.maxWidth < 300,
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: compact ? 10 : 14),
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (t < 1)
                              Opacity(
                                opacity: 1 - t,
                                child: _VeiledVerse(
                                  breathe: pulse.value,
                                  color: a.text,
                                ),
                              ),
                            if (t > 0)
                              Opacity(
                                opacity: t,
                                child: Transform.scale(
                                  scale: 0.96 + 0.04 * t,
                                  child: LayoutBuilder(
                                    builder: (context, inner) =>
                                        SingleChildScrollView(
                                          physics:
                                              const BouncingScrollPhysics(),
                                          child: ConstrainedBox(
                                            constraints: BoxConstraints(
                                              minHeight: inner.maxHeight,
                                            ),
                                            child: Center(
                                              child: Text(
                                                verse.text,
                                                textAlign: TextAlign.center,
                                                style: style,
                                              ),
                                            ),
                                          ),
                                        ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// O verso coberto: três linhas apagadas que respiram, no lugar do texto.
class _VeiledVerse extends StatelessWidget {
  final double breathe;
  final Color color;

  const _VeiledVerse({required this.breathe, required this.color});

  @override
  Widget build(BuildContext context) {
    final alpha = 0.08 + 0.08 * breathe;
    Widget line(double f) => FractionallySizedBox(
      widthFactor: f,
      child: Container(
        height: 12,
        decoration: BoxDecoration(
          color: color.withValues(alpha: alpha),
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
      ),
    );
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          line(0.82),
          const SizedBox(height: 16),
          line(0.7),
          const SizedBox(height: 16),
          line(0.46),
        ],
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  final VoidCallback onLearning;
  final VoidCallback onKnown;

  const _AnswerRow({required this.onLearning, required this.onKnown});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // Meia largura apertada (telefone pequeno): sem ícone, rótulo numa
        // linha só.
        final roomy = box.maxWidth >= 340;
        return Row(
          children: [
            Expanded(
              child: GhostCta(
                label: context.l10n.memoryNotYet,
                leading: roomy ? CinematicGlyph.refresh : null,
                onTap: onLearning,
                expanded: true,
                matchCopper: true,
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: CopperCta(
                label: context.l10n.memoryKnown,
                leading: roomy ? CinematicGlyph.check : null,
                trailing: null,
                onTap: onKnown,
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Fim ─────────────────────────────────────────────────────────────────

/// O Anan fecha a sessão: o que firmou, o que volta, os passos e a
/// sequência. Concluir é o caminho principal; mais versículos fica ao lado
/// para quem quer seguir (ainda rende até o teto do dia).
class _DonePane extends StatelessWidget {
  final int known;
  final int learning;
  final int earned;
  final bool practice;
  final int tomorrow;
  final int streak;
  final VoidCallback onAgain;
  final VoidCallback onClose;

  const _DonePane({
    required this.known,
    required this.learning,
    required this.earned,
    required this.practice,
    required this.tomorrow,
    required this.streak,
    required this.onAgain,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final summary = [
      if (known > 0) l10n.memoryDoneHeld(known),
      if (learning > 0) l10n.memoryDoneLearning(learning),
    ].join(' · ');
    return _EndPane(
      face: known > 0 ? CloudFace.sucesso : CloudFace.feliz,
      title: l10n.memoryDoneTitle,
      body: summary,
      footer: [
        // Passos sempre à vista: o que rendeu agora, ou por que não rendeu.
        if (practice)
          _EndNote(l10n.memoryPracticeNote)
        else ...[
          if (earned > 0)
            StepsReward(steps: earned)
          else
            _EndNote(l10n.memoryDoneCapReached),
          if (streak > 0) ...[
            const SizedBox(height: AppSpace.md),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CinematicIcon(
                  glyph: CinematicGlyph.flame,
                  size: 16,
                  accent: AppRoles.reward,
                  framed: false,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.memoryDoneStreak(streak),
                    style: AppTypography.body(
                      size: 14,
                      weight: FontWeight.w700,
                      color: a.text,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpace.sm),
          Text(
            l10n.memoryDoneNext(tomorrow),
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 13, color: a.textSecondary),
          ),
        ],
      ],
      primary: CopperCta(
        label: l10n.memoryFinish,
        trailing: null,
        onTap: onClose,
      ),
      secondary: TextCta(
        label: practice ? l10n.commonTryAgain : l10n.memoryMore,
        onTap: onAgain,
      ),
    );
  }
}

/// Nada vencido nem verso novo: quando vem a próxima revisão, e o treino
/// livre para quem quer seguir.
class _CaughtUpPane extends StatelessWidget {
  final int nextDueDays;
  final VoidCallback onPractice;
  final VoidCallback onClose;

  const _CaughtUpPane({
    required this.nextDueDays,
    required this.onPractice,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _EndPane(
      face: CloudFace.feliz,
      title: l10n.memoryCaughtUpTitle,
      body: l10n.memoryCaughtUpBody(nextDueDays),
      footer: [_EndNote(l10n.memoryPracticeNote)],
      primary: CopperCta(
        label: l10n.memoryPractice,
        trailing: CinematicGlyph.refresh,
        onTap: onPractice,
      ),
      secondary: TextCta(label: l10n.commonClose, onTap: onClose),
    );
  }
}

/// Molde das telas de fim: o Anan falando o título e o resumo no balão,
/// o que rendeu embaixo e as ações no pé, como no fim da cena.
class _EndPane extends StatelessWidget {
  final CloudFace face;
  final String title;
  final String body;
  final List<Widget> footer;
  final Widget primary;
  final Widget secondary;

  const _EndPane({
    required this.face,
    required this.title,
    required this.body,
    required this.footer,
    required this.primary,
    required this.secondary,
  });

  @override
  Widget build(BuildContext context) {
    final small = MediaQuery.sizeOf(context).height < 700;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.screen,
        AppSpace.lg,
        AppSpace.screen,
        AppSpace.xxl + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  SizedBox(height: small ? AppSpace.lg : AppSpace.xxl * 2),
                  AnanSpeech(
                    face: face,
                    ananSize: small ? 72 : 96,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                    child: Column(
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: AppTypography.title(
                            size: 20,
                            color: AnanSpeechBubble.ink,
                          ),
                        ),
                        if (body.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            body,
                            textAlign: TextAlign.center,
                            style: AppTypography.body(
                              size: 14,
                              color: AnanSpeechBubble.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  ...footer,
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          primary,
          const SizedBox(height: AppSpace.sm),
          Center(child: secondary),
        ],
      ),
    );
  }
}

class _EndNote extends StatelessWidget {
  final String text;

  const _EndNote(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: AppTypography.body(
        size: 13,
        color: Appearance.of(context).textFaint,
      ),
    );
  }
}
