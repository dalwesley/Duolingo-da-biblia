import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../l10n/app_language.dart';
import '../models/exercise.dart';
import '../models/scene_score.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/difficulty_visuals.dart';
import 'act_feel.dart';
import 'anan_speech.dart';
import 'brand_flip_card.dart';
import 'cinematic_icon.dart';
import 'cloud_mascot.dart';
import 'exercise_panel.dart' show showStageReading;
import 'stage_plate.dart';
import 'stage_tag.dart';
import 'ui_primitives.dart';

/// Micro-modo (~20s): completar palavras do versículo — cena, alinhada ao estudo.
class VerseFillPanel extends StatefulWidget {
  final String reference;
  final String verseText;
  final Color accent;
  final ValueChanged<BonusResult> onDone;

  /// Passos que a bônus paga: [rightSteps] tudo certo, [halfSteps] com uma
  /// lacuna errada; mais erros não pagam.
  final int rightSteps;
  final int halfSteps;

  const VerseFillPanel({
    super.key,
    required this.reference,
    required this.verseText,
    required this.accent,
    required this.onDone,
    this.rightSteps = 0,
    this.halfSteps = 0,
  });

  @override
  State<VerseFillPanel> createState() => _VerseFillPanelState();
}

class _VerseFillPanelState extends State<VerseFillPanel>
    with TickerProviderStateMixin {
  late final List<String> _words;
  late final List<int> _blankIndexes;
  late final List<String> _options;
  final Map<int, String?> _picked = {};

  /// Lacuna → índice da ficha usada. A palavra pode repetir nas opções
  /// (duas lacunas "seja"): o que apaga é a ficha tocada, não o texto.
  final Map<int, int> _pickedOption = {};
  bool _revealed = false;
  bool _correct = false;
  BonusResult _result = BonusResult.wrong;

  late final AnimationController _stagger;
  late final AnimationController _pulse;
  late final AnimationController _revealFlash;
  final Map<int, TapGestureRecognizer> _clearRecognizers = {};

  @override
  void initState() {
    super.initState();
    _words = _tokenizeVerse(widget.verseText);
    _blankIndexes = _pickBlanks(_words);
    _options = _buildOptions(_words, _blankIndexes);

    _stagger = AnimationController(vsync: this, duration: AppMotion.scene)
      ..forward();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _revealFlash = AnimationController(vsync: this, duration: AppMotion.scene);
  }

  /// Ellipsis de trecho → pontuação legível; preserva vírgulas/pontos nos tokens.
  static List<String> _tokenizeVerse(String raw) {
    var t = raw.trim();
    t = t.replaceAll(RegExp(r'[“”"]'), '');
    // Marcadores de excerto nas bordas (…texto… / .texto.)
    t = t.replaceAll(RegExp(r'^[\s.…]+'), '');
    t = t.replaceAll(RegExp(r'[\s.…]+$'), '');
    // "astuta… Disse" → "astuta. Disse"
    t = t.replaceAll(RegExp(r'\s*…\s*'), '. ');
    t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
    // Evita ". ."
    t = t.replaceAll(RegExp(r'\.\s*\.'), '.');
    if (t.isNotEmpty && !RegExp(r'[.!?]$').hasMatch(t)) {
      t = '$t.';
    }
    return t.split(RegExp(r'\s+')).where((w) => w.trim().isNotEmpty).toList();
  }

  static String _trailingPunct(String w) {
    final m = RegExp(r'[^\wÀ-ÿ\-]+$').firstMatch(w);
    return m?.group(0) ?? '';
  }

  static String _leadingPunct(String w) {
    final m = RegExp(r'^[^\wÀ-ÿ\-]+').firstMatch(w);
    return m?.group(0) ?? '';
  }

  TapGestureRecognizer _clearRecognizer(int index) {
    return _clearRecognizers.putIfAbsent(
      index,
      () => TapGestureRecognizer()..onTap = () => _clearSlot(index),
    );
  }

  @override
  void dispose() {
    for (final recognizer in _clearRecognizers.values) {
      recognizer.dispose();
    }
    // Ouvir do palco não segue para a próxima tela.
    if (TtsService.instance.sequenceKey == ListenTag.ttsKey) {
      TtsService.instance.stop();
    }
    _stagger.dispose();
    _pulse.dispose();
    _revealFlash.dispose();
    super.dispose();
  }

  static List<int> _pickBlanks(List<String> words) {
    if (words.length < 3) return words.isEmpty ? const [] : [0];
    final stop = {
      'pois',
      'para',
      'como',
      'quando',
      'onde',
      'então',
      'entao',
      'dele',
      'dela',
      'eles',
      'elas',
      'este',
      'esta',
      'isso',
      'aqui',
      'ali',
      'seu',
      'sua',
      'seus',
      'suas',
      'pelo',
      'pela',
      'nos',
      'nas',
      'dos',
      'das',
    };
    final candidates = <int>[];
    for (var i = 0; i < words.length; i++) {
      final clean = _cleanWord(words[i]);
      if (clean.length < 4) continue;
      if (stop.contains(clean.toLowerCase())) continue;
      // Não blanka só pontuação
      if (clean.isEmpty) continue;
      candidates.add(i);
    }
    if (candidates.isEmpty) return [words.length ~/ 2];
    candidates.shuffle(math.Random(words.length * 17));
    final n = words.length >= 10 ? 3 : (words.length >= 6 ? 2 : 1);
    final picked = <int>[];
    for (final i in candidates) {
      if (picked.any((p) => (p - i).abs() < 2)) continue;
      picked.add(i);
      if (picked.length >= n) break;
    }
    if (picked.isEmpty) picked.add(candidates.first);
    picked.sort();
    return picked;
  }

  static List<String> _buildOptions(List<String> words, List<int> blanks) {
    final answers = [for (final i in blanks) _cleanWord(words[i])];
    final decoys = <String>[];
    final pool = words
        .map(_cleanWord)
        .where((w) => w.length >= 4 && !answers.contains(w))
        .toSet()
        .toList();
    pool.shuffle(math.Random(blanks.length + 3));
    for (final w in pool) {
      if (decoys.length >= answers.length) break;
      decoys.add(w);
    }
    const fillers = ['Senhor', 'Deus', 'palavra', 'caminho', 'coração', 'luz'];
    for (final f in fillers) {
      if (decoys.length >= answers.length) break;
      if (!answers.contains(f) && !decoys.contains(f)) decoys.add(f);
    }
    final all = [...answers, ...decoys]..shuffle(math.Random(42));
    return all;
  }

  static String _cleanWord(String w) => w.replaceAll(RegExp(r'[^\wÀ-ÿ\-]'), '');

  int? get _activeBlank {
    for (final i in _blankIndexes) {
      if (_picked[i] == null) return i;
    }
    return null;
  }

  int get _filledCount => _blankIndexes.where((i) => _picked[i] != null).length;

  void _select(int option) {
    if (_revealed) return;
    final nextBlank = _activeBlank;
    if (nextBlank == null) return;
    ActHaptics.tap();
    setState(() {
      _picked[nextBlank] = _options[option];
      _pickedOption[nextBlank] = option;
    });
    if (_blankIndexes.every((i) => _picked[i] != null)) {
      _submit();
    }
  }

  void _submit() {
    var misses = 0;
    for (final i in _blankIndexes) {
      final expected = _cleanWord(_words[i]);
      final got = _picked[i] ?? '';
      if (got.toLowerCase() != expected.toLowerCase()) misses++;
    }
    final ok = misses == 0;
    setState(() {
      _revealed = true;
      _correct = ok;
      _result = BonusResult.of(misses: misses, blanks: _blankIndexes.length);
    });
    _pulse.stop();
    _revealFlash.forward(from: 0);
    if (ok) {
      ActHaptics.success();
    } else {
      ActHaptics.error();
    }
  }

  void _clearSlot(int index) {
    if (_revealed) return;
    ActHaptics.tap();
    setState(() {
      _picked.remove(index);
      _pickedOption.remove(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent;
    final used = _pickedOption.values.toSet();
    final active = _activeBlank;

    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final compact = h < 680;
        final tight = h < 580;
        final sidePad = tight ? AppSpace.md : AppSpace.screen;
        final gap = tight
            ? AppSpace.xs
            : compact
            ? AppSpace.sm
            : AppSpace.md;

        return Stack(
          fit: StackFit.expand,
          children: [
            AnimatedBuilder(
              animation: _revealFlash,
              builder: (context, _) {
                if (!_revealed ||
                    _revealFlash.value <= 0 ||
                    _revealFlash.value >= 1) {
                  return const SizedBox.shrink();
                }
                final flashColor = _correct ? AppRoles.action : AppRoles.error;
                return IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.15),
                        radius: 1.15,
                        colors: [
                          flashColor.withValues(
                            alpha:
                                (1 - _revealFlash.value) *
                                (_correct ? 0.28 : 0.2),
                          ),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                sidePad,
                gap,
                sidePad,
                tight ? AppSpace.sm : AppSpace.section,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _stagger,
                      curve: const Interval(0, 0.35, curve: AppMotion.enter),
                    ),
                    child: _MemoryHeader(
                      accent: accent,
                      filled: _filledCount,
                      total: _blankIndexes.length,
                    ),
                  ),
                  SizedBox(height: gap),
                  Expanded(
                    child: FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _stagger,
                        curve: const Interval(
                          0.12,
                          0.55,
                          curve: AppMotion.enter,
                        ),
                      ),
                      child: _VerseStage(
                        words: _words,
                        blankIndexes: _blankIndexes,
                        picked: _picked,
                        revealed: _revealed,
                        accent: accent,
                        reference: widget.reference,
                        activeBlank: active,
                        pulse: _pulse,
                        compact: compact,
                        onClear: _clearSlot,
                        clearRecognizer: _clearRecognizer,
                        cleanWord: _cleanWord,
                        onDark: Appearance.of(context).onDark,
                      ),
                    ),
                  ),
                  SizedBox(height: gap),
                  if (!_revealed)
                    FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _stagger,
                        curve: const Interval(0.4, 0.9, curve: AppMotion.enter),
                      ),
                      child: Column(
                        children: [
                          // Mesma laje dos gestos: 3 por linha, todas
                          // da mesma largura (a última linha não estica).
                          for (var r = 0; r < _options.length; r += 3) ...[
                            if (r > 0) const SizedBox(height: 10),
                            Row(
                              children: [
                                for (var i = r; i < r + 3; i++) ...[
                                  if (i > r) const SizedBox(width: 10),
                                  Expanded(
                                    child: i >= _options.length
                                        ? const SizedBox.shrink()
                                        : _WordChip(
                                            label: _options[i],
                                            used: used.contains(i),
                                            stagger: _stagger,
                                            index: i,
                                            onTap: used.contains(i)
                                                ? () {
                                                    final slot = _pickedOption
                                                        .entries
                                                        .where(
                                                          (e) => e.value == i,
                                                        )
                                                        .map((e) => e.key)
                                                        .firstOrNull;
                                                    if (slot != null) {
                                                      _clearSlot(slot);
                                                    }
                                                  }
                                                : () => _select(i),
                                          ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                          SizedBox(height: compact ? 4 : 8),
                          TextCta(
                            label: context.l10n.commonSkip,
                            onTap: () => widget.onDone(BonusResult.wrong),
                            color: Appearance.of(context).textFaint,
                          ),
                        ],
                      ),
                    )
                  else
                    FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _revealFlash,
                        curve: const Interval(0.25, 1, curve: AppMotion.enter),
                      ),
                      child: _RevealBanner(
                        rightSteps: widget.rightSteps,
                        halfSteps: widget.halfSteps,
                        result: _result,
                        accent: accent,
                        corrections: [
                          for (final i in _blankIndexes)
                            if ((_picked[i] ?? '').toLowerCase() !=
                                _cleanWord(_words[i]).toLowerCase())
                              (
                                got: _picked[i] ?? '—',
                                expected: _cleanWord(_words[i]),
                              ),
                        ],
                        onContinue: () => widget.onDone(_result),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Cabeçalho do bônus no padrão dos gestos: o Anan pede o verso no balão,
/// e as lacunas preenchidas contam ali mesmo. Pula a cada palavra posta.
class _MemoryHeader extends StatelessWidget {
  final Color accent;
  final int filled;
  final int total;

  const _MemoryHeader({
    required this.accent,
    required this.filled,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final mark = DifficultyVisuals.onLight(accent);
    return AnanSideSpeech(
      hop: filled,
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.exerciseTitleComplete,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.title(
                size: 18,
                height: 1.15,
                color: AnanSpeechBubble.ink,
              ),
            ),
          ),
          const SizedBox(width: 10),
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            AnimatedContainer(
              duration: AppMotion.standard,
              width: i < filled ? 16 : 7,
              height: 7,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.pill),
                color: i < filled
                    ? mark
                    : AnanSpeechBubble.line.withValues(alpha: 0.35),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VerseStage extends StatelessWidget {
  final List<String> words;
  final List<int> blankIndexes;
  final Map<int, String?> picked;
  final bool revealed;
  final Color accent;
  final String reference;
  final int? activeBlank;
  final AnimationController pulse;
  final bool compact;
  final ValueChanged<int> onClear;
  final TapGestureRecognizer Function(int index) clearRecognizer;
  final String Function(String) cleanWord;
  final bool onDark;

  const _VerseStage({
    required this.words,
    required this.blankIndexes,
    required this.picked,
    required this.revealed,
    required this.accent,
    required this.reference,
    required this.activeBlank,
    required this.pulse,
    required this.compact,
    required this.onClear,
    required this.clearRecognizer,
    required this.cleanWord,
    this.onDark = true,
  });

  InlineSpan _spanFor(int i, TextStyle verseStyle) {
    if (!blankIndexes.contains(i)) {
      return TextSpan(text: words[i]);
    }

    final token = words[i];
    final value = picked[i];
    final expected = cleanWord(token);
    final correct =
        revealed && (value?.toLowerCase() == expected.toLowerCase());
    final filled = value != null;
    final wrong = revealed && filled && !correct;

    // Palavra preenchida no mesmo recorte tipográfico; ouro marca a lacuna
    // (seleção/chrome ≈ texto do verso e some). No claro, ouro como texto
    // some no marfim: vira marca-texto de ouro com a tinta do verso.
    if (filled && !wrong) {
      final lead = _VerseFillPanelState._leadingPunct(token);
      final trail = _VerseFillPanelState._trailingPunct(token);
      if (!onDark) {
        return TextSpan(
          children: [
            if (lead.isNotEmpty) TextSpan(text: lead),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: GestureDetector(
                onTap: revealed ? null : () => onClear(i),
                behavior: HitTestBehavior.opaque,
                child: _FilledMark(
                  text: value,
                  correct: correct,
                  verseStyle: verseStyle,
                ),
              ),
            ),
            if (trail.isNotEmpty) TextSpan(text: trail),
          ],
        );
      }
      return TextSpan(
        children: [
          if (lead.isNotEmpty) TextSpan(text: lead),
          TextSpan(
            text: value,
            style: verseStyle.copyWith(color: AppRoles.action),
            recognizer: revealed ? null : clearRecognizer(i),
          ),
          if (trail.isNotEmpty) TextSpan(text: trail),
        ],
      );
    }

    return WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: _KeepInView(
        active: activeBlank == i && !revealed,
        child: _BlankToken(
          value: value,
          token: token,
          revealed: revealed,
          correct: correct,
          active: activeBlank == i && !revealed,
          accent: accent,
          pulse: pulse,
          verseStyle: verseStyle,
          onTap: () => onClear(i),
          cleanWord: cleanWord,
          leadingPunct: _VerseFillPanelState._leadingPunct,
          trailingPunct: _VerseFillPanelState._trailingPunct,
        ),
      ),
    );
  }

  /// O verso com as lacunas em traço: o que a leitura grande mostra e o
  /// Ouvir lê (a palavra que falta entregaria a resposta).
  String _masked(String gap) => [
    for (var i = 0; i < words.length; i++)
      if (blankIndexes.contains(i))
        '${_VerseFillPanelState._leadingPunct(words[i])}$gap'
            '${_VerseFillPanelState._trailingPunct(words[i])}'
      else
        words[i],
  ].join(' ');

  @override
  Widget build(BuildContext context) {
    final verseStyle = AppTypography.verse(
      size: compact ? 20 : 22,
      weight: FontWeight.w600,
      height: 1.55,
      color: Appearance.of(context).text,
    );

    final chosen = [
      for (final index in blankIndexes)
        if (picked[index] != null) '$index:${picked[index]}',
    ].join('|');

    return BrandFlipCard(
      accent: accent,
      answer: chosen.isEmpty ? null : chosen,
      // Mesmo palco dos gestos: luz do modo e o cabeçalho fixo (versículo
      // no canto esquerdo, Ouvir no direito).
      front: StagePlate(
        accent: accent,
        tint: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: VerseTag(
                      reference: reference,
                      onTap: () => showStageReading(context, [
                        ExercisePassage(ref: reference, text: _masked('_____')),
                      ], accent),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ListenTag(parts: [_masked('…')]),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Text.rich(
                    TextSpan(
                      style: verseStyle,
                      children: [
                        for (var i = 0; i < words.length; i++) ...[
                          if (i > 0) const TextSpan(text: ' '),
                          _spanFor(i, verseStyle),
                        ],
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlankToken extends StatelessWidget {
  final String? value;
  final String token;
  final bool revealed;
  final bool correct;
  final bool active;
  final Color accent;
  final AnimationController pulse;
  final TextStyle verseStyle;
  final VoidCallback onTap;
  final String Function(String) cleanWord;
  final String Function(String) leadingPunct;
  final String Function(String) trailingPunct;

  const _BlankToken({
    required this.value,
    required this.token,
    required this.revealed,
    required this.correct,
    required this.active,
    required this.accent,
    required this.pulse,
    required this.verseStyle,
    required this.onTap,
    required this.cleanWord,
    required this.leadingPunct,
    required this.trailingPunct,
  });

  @override
  Widget build(BuildContext context) {
    final expected = cleanWord(token);
    final lead = leadingPunct(token);
    final trail = trailingPunct(token);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        if (lead.isNotEmpty) Text(lead, style: verseStyle),
        _BlankSlot(
          value: value,
          expected: expected,
          revealed: revealed,
          correct: correct,
          active: active,
          accent: accent,
          pulse: pulse,
          verseStyle: verseStyle,
          onTap: onTap,
        ),
        if (trail.isNotEmpty) Text(trail, style: verseStyle),
      ],
    );
  }
}

class _BlankSlot extends StatelessWidget {
  final String? value;
  final String expected;
  final bool revealed;
  final bool correct;
  final bool active;
  final Color accent;
  final AnimationController pulse;
  final TextStyle verseStyle;
  final VoidCallback onTap;

  const _BlankSlot({
    required this.value,
    required this.expected,
    required this.revealed,
    required this.correct,
    required this.active,
    required this.accent,
    required this.pulse,
    required this.verseStyle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final filled = value != null;
    final fontSize = verseStyle.fontSize ?? 22;

    final probe = TextPainter(
      text: TextSpan(text: filled ? value! : expected, style: verseStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    final minW = math.max(40.0, probe.width);

    Widget slot;
    if (!filled) {
      final lineColor = active
          ? accent
          : Appearance.of(context).text.withValues(alpha: 0.4);
      slot = SizedBox(
        width: minW,
        height: fontSize * 1.45,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedContainer(
            duration: AppMotion.quick,
            height: active ? 3 : 2.5,
            width: minW,
            margin: const EdgeInsets.only(bottom: 2),
            decoration: BoxDecoration(
              color: lineColor,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
          ),
        ),
      );
    } else if (revealed && !correct) {
      slot = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value!,
            style: verseStyle
                .copyWith(color: AppRoles.error, height: 1.2)
                .copyWith(decoration: TextDecoration.lineThrough),
          ),
          if (Appearance.of(context).onDark)
            Text(
              expected,
              style: AppTypography.verse(
                size: fontSize * 0.85,
                weight: FontWeight.w600,
                height: 1.15,
                color: AppRoles.action,
              ),
            )
          else
            _FilledMark(
              text: expected,
              correct: true,
              verseStyle: verseStyle.copyWith(
                fontSize: fontSize * 0.85,
                height: 1.15,
              ),
            ),
        ],
      );
    } else {
      slot = GestureDetector(
        onTap: revealed ? null : onTap,
        // Ouro na lacuna — seleção clara some no texto do verso.
        child: Appearance.of(context).onDark
            ? Text(value!, style: verseStyle.copyWith(color: AppRoles.action))
            : _FilledMark(
                text: value!,
                correct: correct,
                verseStyle: verseStyle,
              ),
      );
    }

    if (!active || revealed || filled) return slot;

    return AnimatedBuilder(
      animation: pulse,
      builder: (context, child) {
        final t = AppMotion.move.transform(pulse.value);
        return Opacity(opacity: 0.75 + t * 0.25, child: child);
      },
      child: slot,
    );
  }
}

/// Palavra posta na lacuna, no tema claro: ouro como texto mal lê no
/// marfim, então a tinta fica a do verso (negrito) e o ouro vira marca —
/// marca-texto enquanto escolhida, pílula cheia no acerto.
class _FilledMark extends StatelessWidget {
  final String text;
  final bool correct;
  final TextStyle verseStyle;

  const _FilledMark({
    required this.text,
    required this.correct,
    required this.verseStyle,
  });

  @override
  Widget build(BuildContext context) {
    final size = verseStyle.fontSize ?? 22;
    return AnimatedContainer(
      duration: AppMotion.quick,
      curve: AppMotion.enter,
      padding: EdgeInsets.symmetric(horizontal: size * 0.22),
      decoration: BoxDecoration(
        color: correct
            ? AppRoles.action
            : AppRoles.action.withValues(alpha: 0.30),
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border(
          bottom: BorderSide(
            color: correct ? Colors.transparent : AppColors.accentDark,
            width: 2,
          ),
        ),
      ),
      child: Text(
        text,
        style: verseStyle.copyWith(
          color: correct ? AppRoles.onAction : Appearance.of(context).text,
          fontWeight: FontWeight.w800,
          height: 1.2,
        ),
      ),
    );
  }
}

class _WordChip extends StatelessWidget {
  final String label;
  final bool used;
  final AnimationController stagger;
  final int index;
  final VoidCallback onTap;

  const _WordChip({
    required this.label,
    required this.used,
    required this.stagger,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final start = 0.42 + index * 0.07;
    final curve = CurvedAnimation(
      parent: stagger,
      curve: Interval(
        start.clamp(0.0, 0.9),
        (start + 0.35).clamp(0.0, 1.0),
        curve: AppMotion.enter,
      ),
    );

    // Laje dos gestos: poço do palco. Usada = apagada (o ouro já marca a
    // palavra no verso); tocar de novo devolve.
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, 0.1 + index * 0.015),
          end: Offset.zero,
        ).animate(curve),
        child: ActPress(
          onTap: onTap,
          depth: 4,
          child: AnimatedOpacity(
            duration: AppMotion.quick,
            opacity: used ? 0.38 : 1,
            child: AnimatedContainer(
              duration: AppMotion.quick,
              height: 56,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.xl),
                color: a.stageFill,
                boxShadow: AppLight.lip(),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: AppTypography.title(size: 15, color: a.text),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RevealBanner extends StatelessWidget {
  final BonusResult result;
  final Color accent;
  final VoidCallback onContinue;
  final List<({String got, String expected})> corrections;
  final int rightSteps;
  final int halfSteps;

  const _RevealBanner({
    required this.rightSteps,
    required this.halfSteps,
    required this.result,
    required this.accent,
    required this.onContinue,
    required this.corrections,
  });

  bool get correct => result == BonusResult.right;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: _BonusCard(
            correct: correct,
            steps: switch (result) {
              BonusResult.right => rightSteps,
              BonusResult.almost => halfSteps,
              BonusResult.wrong => 0,
            },
            note: correct
                ? context.l10n.bonusEarnedLabel
                : corrections.isEmpty
                ? context.l10n.feedbackSeeRightWord
                : corrections
                      .map(
                        (c) =>
                            context.l10n.feedbackCorrection(c.expected, c.got),
                      )
                      .join(' · '),
            title: switch (result) {
              BonusResult.right => context.l10n.feedbackCorrect,
              BonusResult.almost => context.l10n.feedbackAlmost,
              BonusResult.wrong => context.l10n.bonusWrongTitle,
            },
          ),
        ),
        const SizedBox(height: 12),
        CopperCta(
          label: context.l10n.commonContinue,
          onTap: onContinue,
          trailing: CinematicGlyph.forward,
        ),
      ],
    );
  }
}

/// Card do fim da bônus: o card inteiro é a recompensa. Anan e o veredito
/// à esquerda; à direita, o número grande contando até os passos ganhos.
class _BonusCard extends StatelessWidget {
  final bool correct;
  final int steps;
  final String title;
  final String note;

  const _BonusCard({
    required this.correct,
    required this.steps,
    required this.title,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    const gold = AppRoles.reward;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.lg,
        AppSpace.md,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.scene),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            a.cardFill,
            Color.lerp(a.cardFill, gold, correct ? 0.28 : 0.12)!,
          ],
        ),
        border: Border.all(
          color: gold.withValues(alpha: correct ? 0.75 : 0.35),
          width: 2,
        ),
        boxShadow: [
          if (correct)
            BoxShadow(
              color: gold.withValues(alpha: 0.35),
              blurRadius: 22,
              spreadRadius: -4,
            ),
        ],
      ),
      child: Row(
        children: [
          CloudMascot(
            face: correct ? CloudFace.sucesso : CloudFace.erro,
            size: 52,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AppTypography.title(size: 20, color: a.text),
                ),
                const SizedBox(height: 2),
                Text(
                  note,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    size: 13,
                    weight: FontWeight.w700,
                    color: a.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (steps > 0) ...[
            const SizedBox(width: 12),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: steps.toDouble()),
              duration: AppMotion.of(
                context,
                const Duration(milliseconds: 700),
              ),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '+${v.round()}',
                    style: AppTypography.display(size: 40, color: gold),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CinematicIcon(
                        glyph: CinematicGlyph.sneaker,
                        size: 16,
                        accent: gold,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        context.l10n.bonusStepsUnit,
                        style: AppTypography.body(
                          size: 13,
                          weight: FontWeight.w800,
                          color: gold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Lacuna da vez sempre à vista: verso longo rola até ela (o palco do
/// bônus mostra o trecho inteiro e a lacuna podia ficar abaixo da borda).
class _KeepInView extends StatefulWidget {
  final bool active;
  final Widget child;

  const _KeepInView({required this.active, required this.child});

  @override
  State<_KeepInView> createState() => _KeepInViewState();
}

class _KeepInViewState extends State<_KeepInView> {
  @override
  void initState() {
    super.initState();
    if (widget.active) _reveal();
  }

  @override
  void didUpdateWidget(_KeepInView old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _reveal();
  }

  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.standard,
        curve: AppMotion.move,
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
