import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../l10n/app_language.dart';
import '../models/trail.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'anan_speech.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'cloud_mascot.dart';
import 'stage_plate.dart';
import 'relic_panel.dart';
import 'ui_primitives.dart';

/// Player dos micro-atos — palco direto no fundo, sem card.
class _ActSkin {
  static const radius = AppRadii.xl;
  static const gap = AppSpace.sm;
  // Cormorant tem olho pequeno: 25 lê como ~21 num serifado comum.
  static const verseSize = 24.0; // degrau da escala de versículo
  // Abaixo disso o palco encolhido ganha a lupa.
  static const zoomBelow = 21.0;
  // Teto do palco: versículo curto cresce até aqui para ocupar a cena.
  static const verseMax = 36.0;
  static const noteSize = 16.0;

  /// Placa de opção com letra: idle ganha um degradê da luz do modo, sem
  /// pintura (igual às placas dos outros jogos); seleção, acerto e erro
  /// ficam lisos (a cor fala sozinha).
  static BoxDecoration livingPlate(
    BuildContext context,
    _OptState state,
    Color accent,
    Color fill,
  ) {
    final a = Appearance.of(context);
    final idle = state == _OptState.idle;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      color: idle ? null : fill,
      gradient: idle
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color.lerp(fill, accent, a.onDark ? 0.16 : 0.06)!, fill],
            )
          : null,
      boxShadow: lipOf(a, state),
    );
  }

  /// Corpo das opções: 16 no telefone comum; 14 em tela baixa, onde o
  /// palco e as opções disputam a altura.
  static double optionSize(BuildContext context) =>
      MediaQuery.sizeOf(context).height < 720 ? 14 : 16;
  static const pad = EdgeInsets.fromLTRB(14, 14, 16, 14);
  static const anim = Duration(milliseconds: 180);
  static const enter = Duration(milliseconds: 240);

  /// Hard 4px bottom edge like the action button; light grey so it reads
  /// on the dark page (a black lip vanished there).
  static List<BoxShadow> lipOf(AppearanceStyle a, [_OptState? state]) =>
      switch (state) {
        // Placa acesa: degrau no tom da própria placa, como o CTA ouro.
        _OptState.picked ||
        _OptState.correct => AppMetrics.accentGlow(color: AppRoles.action),
        _OptState.wrong => AppMetrics.accentGlow(color: AppRoles.error),
        _ => AppMetrics.plateLip(a, a.stageFill),
      };

  /// Placa idle: segue o papel da aparência ([AppearanceStyle.stageFill]) —
  /// poço elevado no escuro, papel branco no Claro.
  static Color idleFill(AppearanceStyle a) => a.stageFill;
  static Color idleInk(AppearanceStyle a) => a.text;

  /// Seleção: branco no céu escuro; no papel claro (onde idle já é branco)
  /// um marfim quente. Acerto: ouro. Erro: vermelho.
  static Color selectedFill(AppearanceStyle a) =>
      a.onDark ? AppColors.card : const Color(0xFFFFF3D6);

  /// Tinta escura sobre placa clara (branco / ouro).
  static const ink = AppColors.night;

  static _Skin paint(_OptState state, Color accent, AppearanceStyle a) {
    final idleFill = _ActSkin.idleFill(a);
    final idleInk = _ActSkin.idleInk(a);
    return switch (state) {
      _OptState.picked => (
        fill: selectedFill(a),
        well: Colors.transparent,
        wellFg: ink,
        wellBorder: ink.withValues(alpha: 0.22),
        text: ink,
        outline: Border.all(
          color: AppRoles.action.withValues(alpha: 0.85),
          width: 2,
        ),
        hot: true,
      ),
      _OptState.correct => (
        fill: AppRoles.action,
        well: Colors.transparent,
        wellFg: AppRoles.onAction,
        wellBorder: AppRoles.onAction.withValues(alpha: 0.35),
        text: AppRoles.onAction,
        outline: null,
        hot: true,
      ),
      _OptState.wrong => (
        fill: AppRoles.error.withValues(alpha: 0.92),
        well: Colors.transparent,
        wellFg: AppColors.textOnDark,
        wellBorder: AppColors.textOnDark.withValues(alpha: 0.55),
        text: AppColors.textOnDark,
        outline: null,
        hot: true,
      ),
      _OptState.dimmed => (
        fill: idleFill.withValues(alpha: 0.45),
        well: Colors.transparent,
        wellFg: idleInk.withValues(alpha: 0.35),
        wellBorder: idleInk.withValues(alpha: 0.2),
        text: idleInk.withValues(alpha: 0.38),
        outline: Border.all(
          color: accent.withValues(alpha: a.onDark ? 0.12 : 0.14),
        ),
        hot: false,
      ),
      _OptState.idle => (
        fill: idleFill,
        well: Colors.transparent,
        wellFg: idleInk.withValues(alpha: 0.85),
        wellBorder: idleInk.withValues(alpha: 0.22),
        text: idleInk,
        // Friso fino da luz do modo: a placa convida ao toque sem
        // competir com seleção (branco), acerto (ouro) e erro (vermelho).
        outline: Border.all(
          color: accent.withValues(alpha: a.onDark ? 0.34 : 0.40),
          width: 1.2,
        ),
        hot: false,
      ),
    };
  }

  /// Contorno por cima da placa — não mexe no layout do conteúdo.
  static BoxDecoration outlineOf(Border? outline) => BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    border: outline,
  );

  /// Placa da peça: viva (com letra) ou lisa com lábio.
  static BoxDecoration plateOf(
    BuildContext context,
    _OptState state,
    Color accent,
    Color fill, {
    bool living = false,
  }) => living
      ? livingPlate(context, state, accent, fill)
      : BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: fill,
          boxShadow: lipOf(Appearance.of(context), state),
        );
}

typedef _Skin = ({
  Color fill,
  Color well,
  Color wellFg,
  Color wellBorder,
  Color text,
  Border? outline,
  bool hot,
});

/// Casca comum das peças de resposta (chip, opção, V/F, ordem): tremor no
/// erro, afundar no toque, placa na tinta do estado e contorno por cima.
/// [pressable] false: peça só de arrastar (sem tremor nem toque).
class _ActTile extends StatelessWidget {
  final _OptState state;
  final Color accent;
  final VoidCallback? onTap;
  final bool pressable;
  final bool living;
  final bool fade;
  final double minHeight;
  final double? width;
  final AlignmentGeometry? alignment;
  final EdgeInsetsGeometry padding;
  final Widget Function(_Skin skin) builder;

  const _ActTile({
    required this.state,
    required this.accent,
    required this.minHeight,
    required this.padding,
    required this.builder,
    this.onTap,
    this.pressable = true,
    this.living = false,
    this.fade = false,
    this.width,
    this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    final skin = _ActSkin.paint(state, accent, Appearance.of(context));
    Widget tile = AnimatedContainer(
      duration: _ActSkin.anim,
      curve: AppMotion.enter,
      width: width,
      constraints: BoxConstraints(minHeight: minHeight),
      alignment: alignment,
      padding: padding,
      decoration: _ActSkin.plateOf(
        context,
        state,
        accent,
        skin.fill,
        living: living,
      ),
      foregroundDecoration: _ActSkin.outlineOf(skin.outline),
      child: builder(skin),
    );
    if (fade) {
      tile = AnimatedOpacity(
        duration: _ActSkin.anim,
        opacity: state == _OptState.dimmed ? 0.38 : 1,
        child: tile,
      );
    }
    if (!pressable) return tile;
    return ActShake(
      active: state == _OptState.wrong,
      child: ActPress(onTap: onTap, depth: 4, child: tile),
    );
  }
}

class ExercisePanel extends StatefulWidget {
  final Exercise exercise;
  final String? selected;
  final bool? isCorrect;
  final bool showFeedback;
  final ValueChanged<String> onSelect;
  final Color accent;

  /// Verso do balão (banco V3). Toque vira; o 1º verso chama [onRevealHint].
  final String? hintText;
  final VoidCallback? onRevealHint;
  final Set<String> eliminatedIds;
  final bool outOfLamps;

  /// Toque no Anan: abre o texto da cena (ouvir, estudar).
  final VoidCallback? onAnan;

  /// Quem faz a pergunta no lugar do Anan (ex.: o Esh na Fornalha).
  final Widget? speaker;

  /// O Anan chama a pessoa: balança de tempos em tempos.
  final bool ananBeckon;

  /// Convite no rodapé do balão, apontando para o Anan ("Toque em mim…").
  final String? ananCaption;

  /// Âncoras do guia do Anan (o próprio Anan e o palco).
  final GlobalKey? ananKey;
  final GlobalKey? bubbleKey;
  final GlobalKey? stageKey;

  /// Âncora do guia: as opções de resposta embaixo do palco.
  final GlobalKey? answersKey;

  /// Erro que já revela a resposta: a opção certa acende junto da errada.
  final bool revealCorrect;
  final int index;
  final int total;
  final String? insightFallback;
  final String? boardText;
  final String? boardRef;

  final VoidCallback? onResolvedContinue;

  /// Pintura da trilha (a do livro nas `-cap`) no fundo do palco.
  final String? stageArt;

  const ExercisePanel({
    super.key,
    required this.exercise,
    required this.selected,
    required this.isCorrect,
    required this.showFeedback,
    required this.onSelect,
    required this.index,
    required this.total,
    this.accent = AppRoles.chrome,
    this.hintText,
    this.onRevealHint,
    this.eliminatedIds = const {},
    this.outOfLamps = false,
    this.onAnan,
    this.speaker,
    this.ananBeckon = false,
    this.ananCaption,
    this.ananKey,
    this.bubbleKey,
    this.stageKey,
    this.answersKey,
    this.revealCorrect = false,
    this.insightFallback,
    this.boardText,
    this.boardRef,
    this.onResolvedContinue,
    this.stageArt,
  });

  @override
  State<ExercisePanel> createState() => _ExercisePanelState();
}

class _ExercisePanelState extends State<ExercisePanel>
    with TickerProviderStateMixin {
  late final AnimationController _enter;
  late final AnimationController _pulse;
  String? _picked;
  String? _matchLeft;
  bool _confirming = false;
  final Map<String, String> _pairs = {};
  late List<QuestionOption> _shuffledOrderItems;
  late List<QuestionOption> _shuffledMatchRight;

  bool get _lit => widget.isCorrect == true;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(vsync: this, duration: _ActSkin.enter)
      ..forward();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _resetLocal();
  }

  @override
  void didUpdateWidget(covariant ExercisePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newAct = oldWidget.exercise.id != widget.exercise.id;
    final retry = oldWidget.selected != null && widget.selected == null;
    final dismissed =
        oldWidget.showFeedback &&
        !widget.showFeedback &&
        widget.selected == null;
    if (newAct || retry || dismissed) {
      _picked = null;
      // Tentar de novo mantém a ordem que a pessoa já montou — só
      // um ato novo embaralha.
      _resetLocal(keepOrder: !newAct);
      if (newAct) _enter.forward(from: 0);
    }
    if (widget.selected != null && widget.selected != _picked) {
      _picked = widget.selected;
    }
    if (widget.showFeedback || widget.selected != null) {
      _pulse.stop();
    } else if (TickerMode.valuesOf(context).enabled &&
        _usesPulse(widget.exercise) &&
        !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  /// Só os palcos de lacuna/ponte ([_clozePalco], [_BridgePassages]) leem o
  /// pulso; nos outros atos o loop só gastava quadro.
  static bool _usesPulse(Exercise ex) => switch (ex.type) {
    ExerciseType.complete || ExerciseType.connect => true,
    ExerciseType.tap =>
      ex.usesCompletePalco || ex.passageA != null || ex.passageB != null,
    _ => false,
  };

  void _resetLocal({bool keepOrder = false}) {
    _confirming = false;
    _matchLeft = null;
    _pairs.clear();
    if (!keepOrder) {
      final items = List<QuestionOption>.from(widget.exercise.effectiveOptions);
      items.shuffle();
      // Ordenar nunca começa já resolvido: se o acaso acertou, gira um.
      if (widget.exercise.type == ExerciseType.order && items.length > 1) {
        final want = widget.exercise.resolvedCorrectAnswer
            .split(',')
            .map((s) => s.trim())
            .join(',');
        if (items.map((o) => o.id).join(',') == want) {
          items.add(items.removeAt(0));
        }
      }
      _shuffledOrderItems = items;
      _shuffledMatchRight = List<QuestionOption>.from(
        widget.exercise.matchRight,
      )..shuffle();
    }
    _pulse.stop();
    if (_usesPulse(widget.exercise)) _pulse.repeat(reverse: true);
  }

  @override
  void dispose() {
    _enter.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Widget _in(double start, double end, Widget child) {
    // drive() não prende listener no controller (CurvedAnimation prenderia
    // um por build — e o painel reconstrói a cada toque).
    final curve = _enter.drive(
      CurveTween(curve: Interval(start, end, curve: AppMotion.enter)),
    );
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: curve.drive(
          Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }

  bool get _locked =>
      _confirming ||
      widget.showFeedback ||
      widget.selected != null ||
      widget.outOfLamps;

  int get _matchNeed {
    final ex = widget.exercise;
    final left = ex.matchLeft.isNotEmpty ? ex.matchLeft : ex.effectiveOptions;
    return left.length;
  }

  void _submit(String answer) {
    if (_locked) return;
    // Só um toque leve: a vibração do veredito vem logo depois.
    ActHaptics.tap();
    setState(() => _confirming = true);
    widget.onSelect(widget.exercise.canonicalizeAnswer(answer));
  }

  void _pickChoice(String id) {
    if (_locked || widget.eliminatedIds.contains(id)) return;
    ActHaptics.tap();
    setState(() => _picked = id);
  }

  void _clearComplete() {
    if (_locked) return;
    ActHaptics.tap();
    setState(() => _picked = null);
  }

  void _confirmChoice() {
    if (_locked) return;
    if (widget.exercise.type == ExerciseType.order) {
      if (_shuffledOrderItems.length < 2) return;
      _submit(_shuffledOrderItems.map((o) => o.id).join(','));
      return;
    }
    if (widget.exercise.type == ExerciseType.match) {
      if (_pairs.isEmpty) return;
      final ans = _pairs.entries.map((e) => '${e.key}:${e.value}').join(',');
      _submit(ans);
      return;
    }
    final id = _picked;
    if (id == null) return;
    _submit(id);
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    if (ex.type == ExerciseType.insight) {
      return _InsightView(
        text: ex.prompt.trim().isNotEmpty
            ? ex.prompt
            : (widget.insightFallback ?? ''),
        accent: widget.accent,
        onContinue: () => _submit('insight'),
      );
    }

    final canConfirm = switch (ex.type) {
      ExerciseType.order => !_locked && _shuffledOrderItems.length >= 2,
      ExerciseType.match => !_locked && _pairs.length >= _matchNeed,
      _ => _picked != null && !_locked,
    };
    final options = ex.effectiveOptions;
    final note = _showNote(ex)
        ? ExercisePassage(
            ref: (ex.noteLabel ?? context.l10n.exerciseNoteLabel).trim(),
            text: ex.note!.trim(),
          )
        : null;
    final hero = _fieldHero(ex);
    // Com palco, o contexto entra nele (topo, ao lado do Ouvir); o card
    // solto só fica quando não há palco.
    final palco = hero == null ? null : _StageNote(note: note, child: hero);
    final below = _responseSurface(ex, options);
    final showFooter = _showFooter(ex);

    return _StageArt(
      path: widget.stageArt,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.screen,
          AppSpace.sm,
          AppSpace.screen,
          AppSpace.sm,
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _in(
                  0,
                  0.42,
                  _GestureSeal(
                    title: ex.displayCue.trim().isNotEmpty
                        ? ex.displayCue
                        : ex.instructionTitle,
                    isPrompt: ex.showsStagePrompt,
                    picked: widget.selected ?? _picked,
                    hint: widget.hintText,
                    onRevealHint: widget.onRevealHint,
                    onAnan: widget.onAnan,
                    beckon: widget.ananBeckon,
                    caption: widget.ananCaption,
                    ananKey: widget.ananKey,
                    bubbleKey: widget.bubbleKey,
                    speaker: widget.speaker,
                  ),
                ),
                if (note != null && palco == null) ...[
                  const SizedBox(height: AppSpace.md),
                  _in(0.1, 0.6, _ContextNote(label: note.ref, text: note.text)),
                ],
                // Mesmo respiro entre a barra de passos e o balão.
                const SizedBox(height: AppSpace.sm),
                if (palco != null)
                  Expanded(
                    child: Column(
                      // Palco colado no balão; folga sobra acima das respostas.
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Palco ocupa todo o espaço livre até as respostas.
                        Expanded(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(),
                            child: _in(
                              0.12,
                              0.72,
                              // Palco fixo em todo gesto: o versículo é para
                              // ler e tocar, nunca uma carta que gira ao toque.
                              SizedBox.expand(
                                child: KeyedSubtree(
                                  key: widget.stageKey,
                                  child: palco,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (below.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              _in(
                                0.35,
                                1,
                                KeyedSubtree(
                                  key: widget.answersKey,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: below,
                                  ),
                                ),
                              ),
                            ],
                            if (showFooter) ...[
                              const SizedBox(height: 10),
                              _in(0.55, 1, _footer(ex, canConfirm)),
                            ],
                          ],
                        ),
                      ],
                    ),
                  )
                else ...[
                  const Spacer(),
                  if (below.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _in(
                      0.35,
                      1,
                      KeyedSubtree(
                        key: widget.answersKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: below,
                        ),
                      ),
                    ),
                  ],
                  if (showFooter) ...[
                    const SizedBox(height: 10),
                    _in(0.55, 1, _footer(ex, canConfirm)),
                  ],
                ],
              ],
            ),
            Positioned.fill(
              child: ActSparkBurst(
                active: widget.isCorrect == true,
                color: AppRoles.action,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _showFooter(Exercise ex) {
    if (ex.type.isRevealOnly) return false;
    return true;
  }

  bool _showNote(Exercise ex) {
    final note = (ex.note ?? '').trim();
    if (note.isEmpty) return false;
    final label = (ex.noteLabel ?? '').toLowerCase();
    final beat = (ex.beat ?? '').toLowerCase();
    if (label.contains('revis') || beat.contains('revis')) return false;
    return true;
  }

  Widget? _fieldHero(Exercise ex) {
    switch (ex.type) {
      case ExerciseType.trueFalse:
      case ExerciseType.choice:
      case ExerciseType.textSupported:
      case ExerciseType.bestInterpretation:
      case ExerciseType.explain:
      case ExerciseType.classify:
      case ExerciseType.review:
        return _witnessPalco(ex);
      case ExerciseType.complete:
      case ExerciseType.tap when ex.usesCompletePalco:
        return _clozePalco(ex);
      case ExerciseType.connect:
      case ExerciseType.tap when ex.passageA != null || ex.passageB != null:
        final id = widget.selected ?? _picked;
        return _BridgePassages(
          contextNote: ex.bridgesContext,
          passageA: ex.passageA,
          passageB: ex.passageB,
          accent: widget.accent,
          lit: _lit,
          fill: true,
          picked: id == null
              ? null
              : ex.effectiveOptions
                    .where((o) => o.id == id)
                    .map((o) => o.text)
                    .firstOrNull,
          expected: ex.correctOptionText ?? 'ponte',
          state: id == null ? _OptState.idle : _state(id),
          pulse: _pulse,
          onClear: _locked ? null : _clearComplete,
        );
      case ExerciseType.tap:
      case ExerciseType.findInText:
        final text = (ex.passageText ?? '').trim();
        if (text.isNotEmpty && ex.prefersVerseTap) {
          return _PassageBlock(
            text: text,
            accent: widget.accent,
            reference: _witnessRef(ex),
            exercise: ex,
            locked: _locked,
            lit: _lit,
            fill: true,
            onPick: _locked ? null : _pickChoice,
            // Dica elimina uma palavra: ela apaga no versículo.
            stateFor: (id) => widget.eliminatedIds.contains(id)
                ? _OptState.dimmed
                : _state(id),
          );
        }
        return _witnessFromBoard();
      case ExerciseType.order:
        return _witnessPalco(ex);
      case ExerciseType.match:
        return _Manuscript(
          accent: widget.accent,
          lit: _lit,
          fill: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _matchBody(ex),
          ),
        );
      default:
        return null;
    }
  }

  Widget? _clozePalco(Exercise ex) {
    final tpl = (ex.clozeStageText(fallbackPassage: widget.boardText) ?? '')
        .trim();
    if (tpl.isEmpty && ex.prompt.trim().isEmpty) return null;
    final pickedId = widget.selected ?? _picked;
    final filled = pickedId == null
        ? null
        : ex.effectiveOptions
              .where((o) => o.id == pickedId)
              .map((o) => o.text)
              .firstOrNull;
    return _CompleteVerse(
      template: tpl.isNotEmpty ? tpl : ex.prompt,
      filled: filled,
      expected: ex.correctOptionText,
      state: pickedId == null ? _OptState.idle : _state(pickedId),
      accent: widget.accent,
      reference: _witnessRef(ex),
      pulse: _pulse,
      lit: _lit,
      fill: true,
      onClear: _locked ? null : _clearComplete,
    );
  }

  String? _witnessRef(Exercise ex) {
    final own = (ex.reference ?? '').trim();
    if (own.isNotEmpty) return own;
    final board = (widget.boardRef ?? '').trim();
    return board.isEmpty ? null : board;
  }

  Widget? _witnessFromBoard() {
    final board = (widget.boardText ?? '').trim();
    if (board.isEmpty) return null;
    return _PassageBlock(
      text: board,
      accent: widget.accent,
      reference: _witnessRef(widget.exercise),
      lit: _lit,
      fill: true,
    );
  }

  Widget? _witnessPalco(Exercise ex) {
    final text = ex.stageWitness(fallback: widget.boardText);
    if (text == null) return null;
    return _PassageBlock(
      text: text,
      accent: widget.accent,
      reference: _witnessRef(ex),
      framed: true,
      fill: true,
      lit: _lit,
    );
  }

  List<Widget> _responseSurface(Exercise ex, List<QuestionOption> options) {
    switch (ex.type) {
      case ExerciseType.trueFalse:
        return [
          Row(
            children: [
              Expanded(
                child: _VfSlab(
                  label: context.l10n.exerciseTrue,
                  mark: context.l10n.exerciseTrueMark,
                  state: _state('true'),
                  accent: widget.accent,
                  onTap: _locked ? null : () => _pickChoice('true'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _VfSlab(
                  label: context.l10n.exerciseFalse,
                  mark: context.l10n.exerciseFalseMark,
                  state: _state('false'),
                  accent: widget.accent,
                  onTap: _locked ? null : () => _pickChoice('false'),
                ),
              ),
            ],
          ),
        ];
      case ExerciseType.tap:
      case ExerciseType.findInText:
        if (ex.usesCompletePalco) {
          return _chipBank(ex.effectiveOptions, occupyVerse: true);
        }
        if (ex.prefersVerseTap) return const [];
        if (ex.passageA != null || ex.passageB != null) {
          return _bridgeBank(ex);
        }
        return _chipBank(ex.effectiveOptions);
      case ExerciseType.connect:
        return _bridgeBank(ex);
      case ExerciseType.order:
        return [_orderList()];
      case ExerciseType.match:
        return const [];
      case ExerciseType.complete:
        return _chipBank(options, occupyVerse: true);
      default:
        return _optionBank(options);
    }
  }

  List<Widget> _bridgeBank(Exercise ex) => _chipBank([
    for (final o in ex.effectiveOptions)
      QuestionOption(id: o.id, text: _bridgeLabel(o.text)),
  ], occupyVerse: true);

  Widget _tileFor(QuestionOption o, [int? index]) {
    final eliminated = widget.eliminatedIds.contains(o.id);
    return Opacity(
      opacity: eliminated ? 0.38 : 1,
      child: _OptionTile(
        text: o.text,
        letter: index == null ? null : _optionLetter(index),
        state: eliminated ? _OptState.dimmed : _state(o.id),
        accent: widget.accent,
        struck: eliminated,
        onTap: eliminated ? null : () => _pickChoice(o.id),
      ),
    );
  }

  Widget _bankChip(QuestionOption o, {bool fill = false, int? index}) {
    final eliminated = widget.eliminatedIds.contains(o.id);
    final state = eliminated ? _OptState.dimmed : _state(o.id);
    return _WordChip(
      label: o.text,
      letter: index == null ? null : _optionLetter(index),
      state: state,
      accent: widget.accent,
      fill: fill,
      onTap: eliminated
          ? null
          : () {
              if (state == _OptState.picked) {
                _clearComplete();
              } else {
                _pickChoice(o.id);
              }
            },
    );
  }

  Widget _slabRow(List<QuestionOption> slice) {
    return Row(
      children: [
        for (var i = 0; i < slice.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: _bankChip(slice[i], fill: true)),
        ],
      ],
    );
  }

  List<Widget> _chipBank(
    List<QuestionOption> options, {
    bool occupyVerse = false,
  }) {
    if (options.isEmpty) return const [];
    final short = options.every((o) {
      final t = o.text.trim();
      return t.length <= 22 && !t.contains(' ');
    });
    if (!short && !occupyVerse) return _optionBank(options);
    // 2–4 peças: partilham a faixa. Frases da ponte empilham em laje cheia.
    final n = options.length;
    if (n >= 2 && n <= 3) {
      if (short) return [_slabRow(options)];
      return [
        Column(
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _bankChip(options[i], fill: true, index: i),
            ],
          ],
        ),
      ];
    }
    if (n == 4) {
      return [
        Column(
          children: [
            _slabRow(options.sublist(0, 2)),
            const SizedBox(height: 10),
            _slabRow(options.sublist(2)),
          ],
        ),
      ];
    }
    return [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [for (final o in options) _bankChip(o)],
      ),
    ];
  }

  List<Widget> _optionBank(List<QuestionOption> options) {
    if (options.isEmpty) return const [];
    return [
      for (var i = 0; i < options.length; i++)
        Padding(
          padding: EdgeInsets.only(bottom: i == options.length - 1 ? 0 : 10),
          child: _tileFor(options[i], i),
        ),
    ];
  }

  Widget _orderList() {
    final pool = _shuffledOrderItems;
    final railColor = !_locked
        ? widget.accent
        : widget.isCorrect == false
        ? AppRoles.error
        : widget.accent;
    return ReorderableListView.builder(
      itemCount: pool.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      padding: EdgeInsets.zero,
      proxyDecorator: (child, index, animation) =>
          ActDragProxy(animation: animation, child: child),
      onReorderStart: (_) {
        if (!_locked) ActHaptics.tick();
      },
      onReorderEnd: (_) {
        if (!_locked) ActHaptics.confirm();
      },
      onReorderItem: (oldIndex, newIndex) {
        if (_locked) return;
        setState(() {
          final item = _shuffledOrderItems.removeAt(oldIndex);
          _shuffledOrderItems.insert(newIndex, item);
        });
      },
      itemBuilder: (context, i) {
        return Padding(
          key: ValueKey(pool[i].id),
          padding: EdgeInsets.only(bottom: i == pool.length - 1 ? 0 : 10),
          child: ReorderableDragStartListener(
            index: i,
            enabled: !_locked,
            child: ActShake(
              active: _locked && widget.isCorrect == false,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _OrderTick(
                      first: i == 0,
                      last: i == pool.length - 1,
                      color: railColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _OrderPiece(
                        text: pool[i].text,
                        accent: widget.accent,
                        locked: _locked,
                        state: _locked ? _state(pool[i].id) : _OptState.idle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _matchBody(Exercise ex) {
    final left = ex.matchLeft.isNotEmpty ? ex.matchLeft : ex.effectiveOptions;
    final right = _shuffledMatchRight;
    return [
      _MatchStepper(pickingLeft: _matchLeft == null),
      const SizedBox(height: AppSpace.md),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: [
                for (var i = 0; i < left.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == left.length - 1 ? 0 : _ActSkin.gap,
                    ),
                    child: _OptionTile(
                      text: left[i].text,
                      state: _pairs.containsKey(left[i].id)
                          ? _OptState.picked
                          : (_matchLeft == left[i].id
                                ? _OptState.picked
                                : _OptState.idle),
                      accent: widget.accent,
                      onTap: _locked || _pairs.containsKey(left[i].id)
                          ? null
                          : () {
                              ActHaptics.tap();
                              setState(() => _matchLeft = left[i].id);
                            },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              children: [
                for (var i = 0; i < right.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == right.length - 1 ? 0 : _ActSkin.gap,
                    ),
                    child: _OptionTile(
                      text: right[i].text,
                      state: _pairs.containsValue(right[i].id)
                          ? _OptState.dimmed
                          : _OptState.idle,
                      accent: widget.accent,
                      onTap:
                          _locked ||
                              _matchLeft == null ||
                              _pairs.containsValue(right[i].id)
                          ? null
                          : () {
                              ActHaptics.tap();
                              setState(() {
                                _pairs[_matchLeft!] = right[i].id;
                                _matchLeft = null;
                              });
                            },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ];
  }

  /// A dica mora no Anan (toque nele); aqui fica só o Verificar.
  Widget _footer(Exercise ex, bool canConfirm) {
    final waiting = _confirming || widget.selected != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Ao armar, o botão dá um pulinho: a resposta escolhida pede o toque.
        TweenAnimationBuilder<double>(
          key: ValueKey(canConfirm),
          tween: Tween(begin: canConfirm ? 0.94 : 1, end: 1),
          duration: AppMotion.gentle,
          curve: AppMotion.pop,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: CopperCta(
            label: context.l10n.exerciseCheck,
            onTap: canConfirm && !waiting ? _confirmChoice : null,
            trailing: null,
            // Sem escolha: desligado à vista (vidro fosco). Conferindo: segue
            // ouro, só não responde ao toque.
            decorative: waiting,
          ),
        ),
      ],
    );
  }

  _OptState _state(String id) {
    final resolved = widget.selected != null && widget.isCorrect != null;
    if (resolved) {
      if (widget.exercise.type == ExerciseType.order ||
          widget.exercise.type == ExerciseType.match) {
        return widget.isCorrect == true ? _OptState.correct : _OptState.wrong;
      }
      final picked = id == widget.selected;
      if (widget.isCorrect == true) {
        return picked ? _OptState.correct : _OptState.dimmed;
      }
      // Erro + retry: não acender a certa. A faixa já explica o quase.
      // Erro que revela: a certa acende para o aluno ver onde estava.
      if (picked) return _OptState.wrong;
      if (widget.revealCorrect &&
          id == widget.exercise.resolvedCorrectAnswer.trim()) {
        return _OptState.correct;
      }
      return _OptState.idle;
    }
    if (_picked == id) return _OptState.picked;
    return _OptState.idle;
  }
}

TextStyle _verseWordStyle({
  Color? color,
  FontWeight weight = FontWeight.w600,
  double height = 1.55,
  double? size,
}) => AppTypography.verse(
  size: size ?? _ActSkin.verseSize,
  weight: weight,
  height: height,
  color: color ?? AppColors.textOnDark,
);

/// Palavra na lacuna: ouro (seleção clara some no texto do verso); erro no poço.
TextStyle _filledWordStyle(TextStyle base, _OptState state) {
  // wrong usa _BlankGap; aqui só picked/correct.
  return base.copyWith(
    color: state == _OptState.wrong ? AppRoles.error : AppRoles.action,
  );
}

/// O enunciado como fala do Anan. O tipo do gesto fica na barra de cima.
///
/// Com dica (banco V3), o verso já está no balão: toque vira pergunta ↔ dica.
/// O primeiro verso dispara [onRevealHint].
class _GestureSeal extends StatefulWidget {
  final String title;
  final bool isPrompt;
  final String? picked;
  final String? hint;
  final VoidCallback? onRevealHint;
  final VoidCallback? onAnan;
  final bool beckon;
  final String? caption;
  final GlobalKey? ananKey;
  final GlobalKey? bubbleKey;
  final Widget? speaker;

  const _GestureSeal({
    required this.title,
    required this.isPrompt,
    this.picked,
    this.hint,
    this.onRevealHint,
    this.onAnan,
    this.beckon = false,
    this.caption,
    this.ananKey,
    this.bubbleKey,
    this.speaker,
  });

  @override
  State<_GestureSeal> createState() => _GestureSealState();
}

class _GestureSealState extends State<_GestureSeal> {
  bool _onHint = false;
  bool _revealed = false;

  String get _tip => (widget.hint ?? '').trim();

  @override
  void didUpdateWidget(covariant _GestureSeal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_tip.isEmpty) {
      _onHint = false;
      _revealed = false;
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cue = widget.title.trim();
    const ink = AnanSpeechBubble.ink;
    final tip = _tip;
    final invite = widget.caption?.trim() ?? '';
    return AnanSideSpeech(
      hop: widget.picked,
      mascot: widget.speaker,
      onAnanTap: widget.onAnan,
      ananLabel: context.l10n.lessonAnanHelpLabel,
      beckon: widget.beckon,
      ananKey: widget.ananKey,
      bubbleKey: widget.bubbleKey,
      flipped: tip.isNotEmpty && _onHint,
      back: tip.isEmpty ? null : _hintFace(tip),
      onTap: tip.isEmpty
          ? null
          : () {
              ActHaptics.tap();
              final showHint = !_onHint;
              setState(() => _onHint = showHint);
              if (showHint && !_revealed) {
                _revealed = true;
                widget.onRevealHint?.call();
              }
            },
      // A pergunta inteira, sempre: afirmação longa (V/F do banco V3) desce
      // um passo no tamanho em vez de ser cortada.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            cue,
            maxLines: 6,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.title(
              size: cue.length > 90 ? 16 : (widget.isPrompt ? 18 : 17),
              height: 1.15,
              color: ink,
            ),
          ),
          // Com dica, a frente sempre diz que vira; o verso diz que volta.
          // Sem dica, o convite para tocar no Anan ocupa o rodapé.
          if (tip.isNotEmpty)
            _turnCue(context.l10n.exerciseHintShowHint)
          else if (invite.isNotEmpty && widget.onAnan != null)
            _ananInvite(invite),
        ],
      ),
    );
  }

  /// Rodapé da frente do balão: aponta para o Anan e diz que ele atende.
  /// Só texto: o toque no balão continua virando pergunta ↔ dica.
  Widget _ananInvite(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          const CinematicIcon(
            glyph: CinematicGlyph.back,
            size: 14,
            accent: AnanSpeechBubble.mark,
            framed: false,
            glowing: false,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(
                size: 12,
                height: 1.2,
                weight: FontWeight.w700,
                color: AnanSpeechBubble.mark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Rodapé dos dois lados do balão: diz que ele vira com um toque.
  Widget _turnCue(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          const CinematicIcon(
            glyph: CinematicGlyph.refresh,
            size: 14,
            accent: AnanSpeechBubble.mark,
            framed: false,
            glowing: false,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(
                size: 12,
                weight: FontWeight.w700,
                color: AnanSpeechBubble.mark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hintFace(String tip) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.l10n.exerciseHint.toUpperCase(),
          style: AppTypography.label(
            size: 11,
            letterSpacing: 1.2,
            color: AnanSpeechBubble.mark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          tip,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.title(
            size: 17,
            height: 1.2,
            color: AnanSpeechBubble.ink,
          ),
        ),
        _turnCue(context.l10n.exerciseHintShowQuestion),
      ],
    );
  }
}

class _ContextNote extends StatelessWidget {
  final String label;
  final String text;

  const _ContextNote({required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: a.divider, height: 1)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: SectionLabel(label, color: a.sectionLabel),
            ),
            Expanded(child: Divider(color: a.divider, height: 1)),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          text,
          textAlign: TextAlign.center,
          style: AppTypography.body(
            size: _ActSkin.noteSize,
            height: 1.45,
            weight: FontWeight.w600,
            color: a.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _RefLabel extends StatelessWidget {
  final String reference;

  /// Luz do modo; sem ela, o rótulo neutro de seção.
  final Color? color;

  const _RefLabel({required this.reference, this.color});

  @override
  Widget build(BuildContext context) {
    final ref = reference.trim();
    if (ref.isEmpty) return const SizedBox.shrink();
    final meta = color ?? Appearance.of(context).sectionLabel;
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.menu_book_rounded, size: 18, color: meta),
          const SizedBox(width: 8),
          Flexible(child: SectionLabel(ref, color: meta, size: 13)),
        ],
      ),
    );
  }
}

class _Manuscript extends StatefulWidget {
  final Color accent;
  final Widget child;
  final String? reference;
  final bool framed;
  final bool fill;
  final bool lit;

  /// Trechos para a lupa: quando o palco encolhe o texto abaixo de
  /// [_ActSkin.zoomBelow], a lupa abre o mesmo texto em corpo de leitura.
  final List<ExercisePassage> zoom;

  /// Corpo de origem do texto no palco, antes de encolher.
  final double verseSize;

  /// false: o filho se diagrama sozinho na altura do palco (sem escala do
  /// conjunto); a lupa fica sempre à mão.
  final bool fit;

  const _Manuscript({
    this.fit = true,
    required this.accent,
    required this.child,
    this.reference,
    this.framed = false,
    this.fill = false,
    this.lit = false,
    this.zoom = const [],
    this.verseSize = _ActSkin.verseSize,
    this.note,
  });

  /// Nota de contexto no topo do palco (rótulo em `ref`, texto nosso).
  /// Sem ela, vale a do [_StageNote] acima.
  final ExercisePassage? note;

  @override
  State<_Manuscript> createState() => _ManuscriptState();
}

class _ManuscriptState extends State<_Manuscript> {
  bool _small = false;

  Color get accent => widget.accent;
  Widget get child => widget.child;
  String? get reference => widget.reference;
  bool get framed => widget.framed;
  bool get fill => widget.fill;
  bool get lit => widget.lit;

  BoxDecoration _plate(BuildContext context) => StagePlate.decoration(
    // Acerto = glow de ouro no rim do palco; idle = luz do modo.
    accent: lit ? AppRoles.action : accent,
    lit: lit,
    tint: true,
    style: Appearance.of(context),
  );

  /// O palco mostra o trecho inteiro, no maior corpo que cabe: versículo
  /// curto cresce até [_ActSkin.verseMax] e ocupa o palco; longo encolhe —
  /// sem rolagem interna, que cortava o versículo sem indicar scroll.
  Widget _filledStage() {
    if (!widget.fit) return child;
    return _StageFit(
      maxScale: math.max(1, _ActSkin.verseMax / widget.verseSize),
      minScale: _ActSkin.zoomBelow / widget.verseSize,
      onSmall: widget.zoom.isEmpty
          ? null
          : (small) {
              if (mounted && small != _small) {
                setState(() => _small = small);
              }
            },
      child: child,
    );
  }

  static final _stageBlank = RegExp(r'_{3,}');

  /// Texto que o Ouvir lê: os trechos do palco, lacuna vira pausa (ler a
  /// palavra que falta entregaria a resposta).
  List<String> get _listenParts => [
    for (final p in widget.zoom)
      if (p.text.replaceAll(_stageBlank, '').trim().isNotEmpty)
        p.text.replaceAll(_stageBlank, '…').trim(),
  ];

  @override
  void dispose() {
    // Ouvir do palco não segue para a próxima pergunta.
    if (TtsService.instance.sequenceKey == _StageListenButton.ttsKey) {
      TtsService.instance.stop();
    }
    super.dispose();
  }

  /// Cantos do palco: Ouvir à esquerda (sempre que há texto); lupa à
  /// direita, só quando o texto ficou pequeno.
  /// Sem moldura ([listen] false), só a lupa.
  /// Placa do palco. Com pintura da trilha: ela fica entre o fundo e o
  /// texto, no canto direito, sumindo para a esquerda (véu leve: a nitidez
  /// fica para o postal do fim da cena).
  Widget _plated({
    double width = double.infinity,
    double? height,
    required EdgeInsetsGeometry padding,
    required Widget child,
  }) {
    final art = _StageArt.of(context);
    final look = Appearance.of(context);
    // Tom médio do palco (o degradê da luz do modo), para o sumiço.
    final base = Color.lerp(look.stageFill, accent, look.onDark ? 0.14 : 0.06)!;
    if (art == null) {
      return Container(
        width: width,
        height: height,
        padding: padding,
        decoration: _plate(context),
        child: child,
      );
    }
    return DecoratedBox(
      decoration: _plate(context),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          children: [
            // Pintura e sumiço em degradê pintado por cima, na cor do
            // palco (sem ShaderMask: nada de camada extra por quadro).
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(StagePlate.radius),
                    image: DecorationImage(
                      image: ResizeImage(AssetImage(art), width: 600),
                      fit: BoxFit.cover,
                      alignment: Alignment.topRight,
                      opacity: 0.95,
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(StagePlate.radius),
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [
                          base.withValues(alpha: 0),
                          base.withValues(alpha: 0.45),
                          base.withValues(alpha: 0.8),
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Véu escuro do lado do texto: leitura acima da pintura.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(StagePlate.radius),
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        AppColors.night.withValues(alpha: 0.68),
                        AppColors.night.withValues(alpha: 0.28),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(padding: padding, child: child),
            // Contorno na cor do modo por cima da pintura (ela cobria a
            // borda do palco).
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(StagePlate.radius),
                    border: _plate(context).border,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _withCorners(Widget plate, {bool listen = true}) {
    final parts = listen ? _listenParts : const <String>[];
    final zoom = (_small || !widget.fit) && widget.zoom.isNotEmpty;
    if (parts.isEmpty && !zoom) return plate;
    return Stack(
      children: [
        plate,
        if (parts.isNotEmpty)
          PositionedDirectional(
            top: 10,
            start: 10,
            child: _StageListenButton(parts: parts, accent: accent),
          ),
        if (zoom)
          PositionedDirectional(
            top: 10,
            end: 10,
            child: _ZoomButton(
              onTap: () {
                ActHaptics.tap();
                _showStageZoom(context, widget.zoom, widget.accent);
              },
            ),
          ),
      ],
    );
  }

  /// Contexto no topo do palco: rótulo ao lado do Ouvir (canto esquerdo),
  /// com fio até a borda; o texto embaixo e um fio antes do versículo.
  List<Widget> _noteHead(ExercisePassage note) {
    final look = Appearance.of(context);
    final label = note.ref.trim();
    return [
      if (label.isNotEmpty) ...[
        SizedBox(
          height: 24,
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: framed ? 44 : 0),
            child: Row(
              children: [
                SectionLabel(label, color: accent, size: 13),
                const SizedBox(width: 10),
                Expanded(
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: accent.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
      Text(
        note.text.trim(),
        textAlign: TextAlign.start,
        style: AppTypography.body(
          size: _ActSkin.noteSize,
          weight: FontWeight.w700,
          color: look.text,
        ).copyWith(shadows: look.onDark ? _inkLift : null),
      ),
      const SizedBox(height: 14),
      Divider(height: 1, thickness: 1, color: accent.withValues(alpha: 0.25)),
      const SizedBox(height: 14),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final ref = (reference ?? '').trim();
    final note = widget.note ?? _StageNote.of(context);
    final head = note == null ? const <Widget>[] : _noteHead(note);

    if (!fill) {
      final content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...head,
          if (ref.isNotEmpty) ...[
            _RefLabel(reference: ref, color: accent),
            const SizedBox(height: 14),
          ],
          child,
        ],
      );
      final plate = framed
          ? _plated(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
              child: content,
            )
          : content;
      return LayoutBuilder(
        builder: (context, constraints) {
          if (!constraints.maxHeight.isFinite) return plate;
          return CustomScrollView(
            shrinkWrap: true,
            physics: const BouncingScrollPhysics(),
            slivers: [SliverToBoxAdapter(child: plate)],
          );
        },
      );
    }

    final stage = _filledStage();

    if (framed) {
      return _withCorners(
        _plated(
          height: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...head,
              if (ref.isNotEmpty) ...[
                // Folga dos cantos (Ouvir e lupa), quando a referência abre
                // o palco.
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: head.isEmpty ? 30 : 0,
                  ),
                  child: _RefLabel(reference: ref, color: accent),
                ),
                const SizedBox(height: 14),
              ],
              Expanded(child: stage),
            ],
          ),
        ),
      );
    }

    if (ref.isEmpty && head.isEmpty) {
      return _withCorners(stage, listen: false);
    }

    return _withCorners(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...head,
          if (ref.isNotEmpty) ...[
            _RefLabel(reference: ref, color: accent),
            const SizedBox(height: 14),
          ],
          Expanded(child: stage),
        ],
      ),
      listen: false,
    );
  }
}

/// Ajusta o texto ao palco: procura a escala `s` em que o filho, diagramado
/// na largura `maxW / s` e desenhado `s` vezes maior, ocupa até [_fill] da
/// altura. Cresce até [maxScale]; encolhe o quanto precisar. Avisa
/// [onSmall] quando a escala fica abaixo de [minScale] (lupa).
///
/// A escala é estável: se o filho só muda de estado (palavra escolhida em
/// negrito) e ainda cabe, ela não é recalculada — o verso não pula no toque.
class _StageFit extends SingleChildRenderObjectWidget {
  final double maxScale;
  final double minScale;
  final ValueChanged<bool>? onSmall;

  const _StageFit({
    required this.maxScale,
    required this.minScale,
    required this.onSmall,
    required super.child,
  });

  @override
  _RenderStageFit createRenderObject(BuildContext context) =>
      _RenderStageFit(maxScale: maxScale, minScale: minScale, onSmall: onSmall);

  @override
  void updateRenderObject(BuildContext context, _RenderStageFit fit) {
    fit
      ..maxScale = maxScale
      ..minScale = minScale
      ..onSmall = onSmall;
  }
}

class _RenderStageFit extends RenderProxyBox {
  _RenderStageFit({
    required this._maxScale,
    required this._minScale,
    required this.onSmall,
  });

  /// Fração da altura que o texto pode ocupar — sobra ar no palco.
  static const _fill = 0.9;

  ValueChanged<bool>? onSmall;
  bool? _reported;

  double _maxScale;
  set maxScale(double v) {
    if (v == _maxScale) return;
    _maxScale = v;
    _scale = null;
    markNeedsLayout();
  }

  double _minScale;
  set minScale(double v) {
    if (v == _minScale) return;
    _minScale = v;
    markNeedsLayout();
  }

  double? _scale;
  Size? _scaledFor;
  Offset _offset = Offset.zero;

  double _heightAt(double s, double maxW) {
    child!.layout(
      BoxConstraints.tightFor(width: maxW / s),
      parentUsesSize: true,
    );
    return child!.size.height * s;
  }

  double _search(double maxW, double limit) {
    if (_heightAt(1, maxW) <= limit) {
      // Cabe: cresce até onde ainda couber.
      if (_heightAt(_maxScale, maxW) <= limit) return _maxScale;
      var lo = 1.0, hi = _maxScale;
      for (var i = 0; i < 10; i++) {
        final mid = (lo + hi) / 2;
        if (_heightAt(mid, maxW) <= limit) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
      return lo;
    }
    // Não cabe: encolhe (layout mais largo, desenhado menor).
    var lo = 0.2, hi = 1.0;
    for (var i = 0; i < 12; i++) {
      final mid = (lo + hi) / 2;
      if (_heightAt(mid, maxW) <= limit) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  @override
  void performLayout() {
    final c = constraints;
    final child = this.child;
    if (child == null ||
        !c.hasBoundedWidth ||
        !c.hasBoundedHeight ||
        c.maxWidth <= 0 ||
        c.maxHeight <= 0) {
      if (child == null) {
        size = c.smallest;
      } else {
        child.layout(c, parentUsesSize: true);
        size = c.constrain(child.size);
      }
      _scale = 1;
      _offset = Offset.zero;
      return;
    }
    final box = c.biggest;
    final limit = box.height * _fill;
    var s = _scale;
    if (s == null || _scaledFor != box || _heightAt(s, box.width) > limit) {
      s = _search(box.width, limit);
      _scale = s;
      _scaledFor = box;
    }
    final h = _heightAt(s, box.width);
    size = box;
    _offset = Offset(0, (box.height - h) / 2);

    final small = s < _minScale;
    final cb = onSmall;
    if (cb != null && small != _reported) {
      _reported = small;
      WidgetsBinding.instance.addPostFrameCallback((_) => cb(small));
    }
  }

  Matrix4 get _transform {
    final s = _scale ?? 1;
    return Matrix4.translationValues(_offset.dx, _offset.dy, 0)
      ..scaleByDouble(s, s, 1, 1);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child, offset),
      oldLayer: layer is TransformLayer ? layer as TransformLayer : null,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }

  @override
  double computeMinIntrinsicHeight(double width) => 0;
  @override
  double computeMaxIntrinsicHeight(double width) => 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;
}

/// Ouvir no canto do palco: lê o trecho em voz PT (JFAAL); toque de novo para.
class _StageListenButton extends StatelessWidget {
  final List<String> parts;
  final Color accent;

  const _StageListenButton({required this.parts, required this.accent});

  static const ttsKey = 'stage';

  void _toggle() {
    ActHaptics.tap();
    final tts = TtsService.instance;
    if (tts.isSpeaking) {
      tts.stop();
      return;
    }
    tts.speakSequence(parts, key: ttsKey);
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return ListenableBuilder(
      listenable: TtsService.instance,
      builder: (context, _) {
        final speaking =
            TtsService.instance.sequenceKey == ttsKey &&
            TtsService.instance.isSpeaking;
        return Semantics(
          button: true,
          label: speaking
              ? context.l10n.lessonListenStop
              : context.l10n.lessonListen,
          child: GestureDetector(
            onTap: _toggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color.lerp(a.stageFill, accent, 0.14),
                  border: Border.all(color: accent.withValues(alpha: 0.45)),
                ),
                child: CinematicIcon(
                  glyph: speaking ? CinematicGlyph.stop : CinematicGlyph.echo,
                  size: 18,
                  accent: accent,
                  framed: false,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ZoomButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ZoomButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Semantics(
      button: true,
      label: context.l10n.exerciseZoomStage,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: a.stageFill,
              border: Border.all(color: a.divider),
            ),
            child: CinematicIcon(
              glyph: CinematicGlyph.search,
              size: 18,
              accent: a.sectionLabel,
              framed: false,
            ),
          ),
        ),
      ),
    );
  }
}

/// O texto do palco em corpo de leitura, com a referência de cada trecho.
Future<void> _showStageZoom(
  BuildContext context,
  List<ExercisePassage> passages,
  Color accent,
) {
  return showAppSheet<void>(
    context,
    builder: (_) => _StageZoomSheet(passages: passages, accent: accent),
  );
}

/// Lupa do palco: o mesmo papel do palco, em corpo de leitura. A−/A+ mudam
/// o corpo e a sheet cresce junto (lembrado na sessão). Na ponte, um fio
/// liga os trechos.
class _StageZoomSheet extends StatefulWidget {
  final List<ExercisePassage> passages;
  final Color accent;

  const _StageZoomSheet({required this.passages, required this.accent});

  static const sizes = [22.0, 26.0, 30.0, 34.0];
  static int _step = 1;

  @override
  State<_StageZoomSheet> createState() => _StageZoomSheetState();
}

class _StageZoomSheetState extends State<_StageZoomSheet> {
  int get _step => _StageZoomSheet._step;

  void _nudge(int by) {
    final next = (_step + by).clamp(0, _StageZoomSheet.sizes.length - 1);
    if (next == _step) return;
    ActHaptics.tick();
    setState(() => _StageZoomSheet._step = next);
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final accent = widget.accent;
    final size = _StageZoomSheet.sizes[_step];
    final maxH = MediaQuery.sizeOf(context).height * 0.62;
    final passages = widget.passages;

    return AppSheetPanel(
      tint: accent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _SizeStep(
                label: 'A',
                semantics: context.l10n.exerciseZoomSmaller,
                small: true,
                onTap: _step == 0 ? null : () => _nudge(-1),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CinematicIcon(
                      glyph: CinematicGlyph.search,
                      size: 16,
                      accent: a.sectionLabel,
                      framed: false,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: SectionLabel(
                        context.l10n.exerciseZoomStage,
                        size: 12,
                        color: a.sectionLabel,
                      ),
                    ),
                  ],
                ),
              ),
              _SizeStep(
                label: 'A',
                semantics: context.l10n.exerciseZoomLarger,
                onTap: _step == _StageZoomSheet.sizes.length - 1
                    ? null
                    : () => _nudge(1),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          AnimatedSize(
            duration: AppMotion.standard,
            curve: AppMotion.enter,
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxH),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, p) in passages.indexed) ...[
                      if (i > 0) _ZoomRope(accent: accent),
                      StagePlate(
                        accent: accent,
                        tint: true,
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (p.ref.trim().isNotEmpty) ...[
                              _RefLabel(reference: p.ref),
                              const SizedBox(height: 12),
                            ],
                            Text(
                              p.text.trim(),
                              textAlign: TextAlign.center,
                              style: _verseWordStyle(
                                color: a.text,
                                height: 1.5,
                                size: size,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          GhostCta(
            label: context.l10n.commonClose,
            expanded: true,
            matchCopper: true,
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// Botão de corpo: “A” pequeno diminui, “A” grande aumenta.
class _SizeStep extends StatelessWidget {
  final String label;
  final String semantics;
  final bool small;
  final VoidCallback? onTap;

  const _SizeStep({
    required this.label,
    required this.semantics,
    this.small = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final on = onTap != null;
    return Semantics(
      button: true,
      enabled: on,
      label: semantics,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedOpacity(
          duration: AppMotion.standard,
          opacity: on ? 1 : 0.35,
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: a.insetFill,
              border: Border.all(color: a.insetBorder),
            ),
            child: Text(
              label,
              style: AppTypography.verse(
                size: small ? 16 : 24,
                weight: FontWeight.w700,
                height: 1,
                color: a.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fio entre os trechos da ponte, como no palco.
class _ZoomRope extends StatelessWidget {
  final Color accent;

  const _ZoomRope({required this.accent});

  @override
  Widget build(BuildContext context) {
    final line = accent.withValues(alpha: 0.45);
    return SizedBox(
      height: 28,
      child: Column(
        children: [
          Expanded(child: Container(width: 1.5, color: line)),
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
          ),
          Expanded(child: Container(width: 1.5, color: line)),
        ],
      ),
    );
  }
}

class _CompleteVerse extends StatefulWidget {
  final String template;
  final String? filled;
  final String? expected;
  final _OptState state;
  final Color accent;
  final String? reference;
  final AnimationController pulse;
  final VoidCallback? onClear;
  final bool lit;
  final bool fill;

  const _CompleteVerse({
    required this.template,
    required this.filled,
    required this.state,
    required this.accent,
    required this.pulse,
    this.expected,
    this.reference,
    this.onClear,
    this.lit = false,
    this.fill = false,
  });

  @override
  State<_CompleteVerse> createState() => _CompleteVerseState();
}

class _CompleteVerseState extends State<_CompleteVerse> {
  static final _blank = RegExp(r'_{3,}');
  TapGestureRecognizer? _clear;

  @override
  void initState() {
    super.initState();
    _bindClear();
  }

  @override
  void didUpdateWidget(covariant _CompleteVerse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.onClear != widget.onClear) _bindClear();
  }

  @override
  void dispose() {
    _clear?.dispose();
    super.dispose();
  }

  void _bindClear() {
    if (widget.onClear == null) {
      _clear?.dispose();
      _clear = null;
      return;
    }
    _clear ??= TapGestureRecognizer();
    _clear!.onTap = widget.onClear;
  }

  InlineSpan _blankSpan(TextStyle style) {
    final filled = (widget.filled ?? '').trim();
    // Palavra preenchida fica no mesmo recorte do versículo — mesma
    // família/peso/corpo; só a cor marca a lacuna.
    if (filled.isNotEmpty && widget.state != _OptState.wrong) {
      return TextSpan(
        text: widget.filled,
        style: _filledWordStyle(style, widget.state),
        recognizer: _clear,
      );
    }
    return WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      style: style,
      child: ActShake(
        key: const ValueKey('cloze-shake'),
        active: widget.state == _OptState.wrong,
        child: _BlankGap(
          size: style.fontSize ?? _ActSkin.verseSize,
          filled: widget.filled,
          expected: widget.expected ?? widget.filled ?? 'palavra',
          state: widget.state,
          accent: widget.accent,
          pulse: widget.pulse,
          onClear: widget.onClear,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final template = widget.template;
    final match = _blank.firstMatch(template);
    final last = _blank.allMatches(template).lastOrNull;
    final hasBlank = match != null && last != null;
    final before = hasBlank ? template.substring(0, match.start) : template;
    final after = hasBlank ? template.substring(last.end) : '';
    final size = _verseSizeFor(template);
    final style = _verseWordStyle(
      color: Appearance.of(context).text,
      size: size,
      height: 1.45,
    );

    return _Manuscript(
      accent: widget.accent,
      reference: widget.reference,
      framed: true,
      fill: widget.fill,
      lit: widget.lit,
      verseSize: size,
      zoom: [
        ExercisePassage(
          ref: widget.reference ?? '',
          text: template.replaceAll(_blank, '_____'),
        ),
      ],
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            if (before.isNotEmpty) TextSpan(text: before),
            if (hasBlank) _blankSpan(style),
            if (after.isNotEmpty) TextSpan(text: after),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _BlankGap extends StatelessWidget {
  final String? filled;
  final String expected;
  final _OptState state;
  final Color accent;
  final AnimationController pulse;
  final VoidCallback? onClear;
  final double size;

  const _BlankGap({
    required this.filled,
    this.size = _ActSkin.verseSize,
    required this.expected,
    required this.state,
    required this.accent,
    required this.pulse,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final has = (filled ?? '').trim().isNotEmpty;
    final probeStyle = _verseWordStyle(
      color: Appearance.of(context).text,
      size: size,
    );
    final probe = TextPainter(
      text: TextSpan(text: has ? filled! : expected, style: probeStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    final minW = math.min(260.0, math.max(72.0, probe.width + 8));
    probe.dispose();

    if (has && state == _OptState.wrong) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: Text(
          filled!,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: probeStyle
              .copyWith(color: AppRoles.error, height: 1)
              .copyWith(decoration: TextDecoration.lineThrough),
        ),
      );
    }

    if (has) {
      return GestureDetector(
        onTap: onClear,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 260),
          child: Text(
            filled!,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _filledWordStyle(
              _verseWordStyle(
                color: Appearance.of(context).text,
                height: 1,
                size: size,
              ),
              state,
            ),
          ),
        ),
      );
    }

    final slot = SizedBox(
      width: minW,
      height: size * 1.5,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: 3,
          width: minW,
          margin: const EdgeInsets.only(bottom: 3),
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            boxShadow: [
              BoxShadow(color: accent.withValues(alpha: 0.45), blurRadius: 8),
            ],
          ),
        ),
      ),
    );

    // FadeTransition + camada própria: a lacuna pulsa sem repintar o
    // versículo inteiro a cada frame.
    return RepaintBoundary(
      child: FadeTransition(
        // drive() não prende listener no controller (CurvedAnimation prenderia
        // um por build).
        opacity: pulse.drive(
          CurveTween(
            curve: AppMotion.move,
          ).chain(Tween<double>(begin: 0.72, end: 1)),
        ),
        child: slot,
      ),
    );
  }
}

/// Ponte: duas margens (trechos) e a tábua entre elas. A ideia escolhida
/// assenta na tábua — em letra de interface, não de versículo, porque é
/// leitura nossa e não Escritura. No acerto, a ponte acende de ponta a ponta.
class _BridgePassages extends StatelessWidget {
  final ExercisePassage? passageA;
  final ExercisePassage? passageB;
  final Color accent;
  final bool lit;
  final bool fill;
  final String? picked;
  final String expected;
  final _OptState state;
  final AnimationController pulse;
  final VoidCallback? onClear;

  /// O segundo trecho é nota de contexto, não Escritura.
  final bool contextNote;

  const _BridgePassages({
    this.contextNote = false,
    required this.accent,
    required this.pulse,
    required this.expected,
    required this.state,
    this.passageA,
    this.passageB,
    this.lit = false,
    this.fill = false,
    this.picked,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final size = _verseSizeFor(
      '${passageA?.text ?? ''} ${passageB?.text ?? ''}',
    );
    final both = passageA != null && passageB != null;
    if (contextNote && both) return _contextLayout(context, size);
    return _Manuscript(
      accent: accent,
      framed: true,
      fill: fill,
      lit: lit,
      verseSize: size,
      zoom: [?passageA, ?passageB],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (passageA != null)
            _connectStanza(context, passageA!, accent, size),
          if (both) ...[
            const SizedBox(height: 14),
            Text(
              '+',
              style: AppTypography.title(
                size: 20,
                color: accent.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (passageB != null)
            _connectStanza(context, passageB!, accent, size),
          if (both) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _BridgeRope(state: state, accent: accent, flip: true),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: SectionLabel(
                    context.l10n.exerciseBridgeLink,
                    color: accent,
                    size: 12,
                  ),
                ),
                Expanded(
                  child: _BridgeRope(state: state, accent: accent),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ActShake(
              active: state == _OptState.wrong,
              child: _BridgePlank(
                filled: picked,
                state: state,
                accent: accent,
                pulse: pulse,
                onClear: onClear,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Contexto em cima (nota nossa, letra de interface) e o versículo
  /// ocupando o resto. A resposta fica nas opções; o palco é só leitura.
  Widget _contextLayout(BuildContext context, double size) {
    return _Manuscript(
      accent: accent,
      framed: true,
      fill: true,
      fit: false,
      lit: lit,
      verseSize: size,
      zoom: [passageA!],
      note: passageB,
      // Só o versículo se ajusta ao espaço que sobra.
      child: _StageFit(
        maxScale: math.max(1, _ActSkin.verseMax / size),
        minScale: 0,
        onSmall: null,
        child: _connectStanza(context, passageA!, accent, size, italic: true),
      ),
    );
  }
}

/// Primeira letra maiúscula: as ideias da ponte vêm do banco em caixa mista.
String _bridgeLabel(String text) {
  final t = text.trim();
  if (t.isEmpty) return t;
  return t[0].toUpperCase() + t.substring(1);
}

/// Cabo horizontal que vai da borda do palco até a tábua: some na borda,
/// firma junto à tábua. Tênue à espera, aceso no acerto.
class _BridgeRope extends StatelessWidget {
  final _OptState state;
  final Color accent;

  /// Lado esquerdo: o gradiente nasce na borda e cresce para a direita.
  final bool flip;

  const _BridgeRope({
    required this.state,
    required this.accent,
    this.flip = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _OptState.correct => AppRoles.action,
      _OptState.wrong => AppRoles.error.withValues(alpha: 0.7),
      _OptState.picked => AppRoles.action.withValues(alpha: 0.7),
      _ => accent.withValues(alpha: 0.55),
    };
    final colors = [color.withValues(alpha: 0), color];
    return AnimatedContainer(
      duration: _ActSkin.anim,
      curve: AppMotion.enter,
      height: state == _OptState.correct ? 3 : 2,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        gradient: LinearGradient(
          colors: flip ? colors : colors.reversed.toList(),
        ),
      ),
    );
  }
}

/// A tábua da ponte. Vazia: encaixe tracejado que pulsa. Cheia: a ideia
/// escolhida (toque devolve ao banco).
class _BridgePlank extends StatelessWidget {
  final String? filled;
  final _OptState state;
  final Color accent;
  final AnimationController pulse;
  final VoidCallback? onClear;

  const _BridgePlank({
    required this.filled,
    required this.state,
    required this.accent,
    required this.pulse,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final label = _bridgeLabel(filled ?? '');
    if (label.isEmpty) {
      // FadeTransition + camada própria: a tábua pulsa sem repintar o palco.
      return RepaintBoundary(
        child: FadeTransition(
          opacity: pulse.drive(
            CurveTween(
              curve: AppMotion.move,
            ).chain(Tween<double>(begin: 0.55, end: 1)),
          ),
          child: CustomPaint(
            painter: _DashedPillPainter(color: accent),
            child: SizedBox(width: double.infinity, height: 48),
          ),
        ),
      );
    }

    final skin = _ActSkin.paint(state, accent, Appearance.of(context));
    return GestureDetector(
      onTap: state == _OptState.picked ? onClear : null,
      child: AnimatedContainer(
        duration: _ActSkin.anim,
        curve: AppMotion.enter,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        decoration: BoxDecoration(
          color: skin.fill,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: skin.outline,
          boxShadow: _ActSkin.lipOf(Appearance.of(context)),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.title(size: 16, height: 1.2, color: skin.text)
              .copyWith(
                decoration: state == _OptState.wrong
                    ? TextDecoration.lineThrough
                    : null,
                decorationColor: skin.text,
              ),
        ),
      ),
    );
  }
}

class _DashedPillPainter extends CustomPainter {
  final Color color;

  const _DashedPillPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1);
    final pill = RRect.fromRectAndRadius(
      rect,
      Radius.circular(rect.height / 2),
    );
    canvas.drawRRect(pill, Paint()..color = color.withValues(alpha: 0.08));
    final path = Path()..addRRect(pill);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const dash = 7.0;
    const gap = 6.0;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPillPainter old) => old.color != color;
}

/// Cada trecho com a própria referência em cima — como todo palco.
Widget _connectStanza(
  BuildContext context,
  ExercisePassage passage,
  Color accent,
  double size, {
  bool italic = false,
}) {
  final ref = passage.ref.trim();
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (ref.isNotEmpty) ...[
        _RefLabel(reference: ref, color: accent),
        const SizedBox(height: 10),
      ],
      Text(
        passage.text.trim(),
        textAlign: TextAlign.center,
        style: italic
            ? readingVerseStyle(Appearance.of(context), size)
            : _verseWordStyle(
                color: Appearance.of(context).text,
                height: 1.45,
                size: size,
              ),
      ),
    ],
  );
}

/// Versículo de leitura (sem toque): itálico em letra de interface, mais
/// legível que o Cormorant no corpo do palco. O Cormorant tem olho pequeno,
/// por isso o corpo encolhe na mesma proporção.
TextStyle readingVerseStyle(AppearanceStyle look, double size) =>
    AppTypography.body(
      size: 16,
      weight: FontWeight.w600,
      color: look.text,
      height: 1.45,
    ).copyWith(
      fontSize: size * 0.72,
      fontStyle: FontStyle.italic,
      shadows: look.onDark ? _inkLift : null,
    );

/// Sombra curta sob a letra clara: descola o texto da pintura do palco.
const _inkLift = [
  Shadow(color: Color(0x99000000), blurRadius: 4, offset: Offset(0, 1)),
];

class _InsightView extends StatelessWidget {
  final String text;
  final Color accent;
  final VoidCallback onContinue;

  const _InsightView({
    required this.text,
    required this.accent,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RelicChapter(
            title: context.l10n.commonToday,
            accent: accent,
            divided: false,
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: AnanSpeech(
                  face: CloudFace.sucesso,
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: AppTypography.title(
                      size: 20,
                      height: 1.32,
                      color: AnanSpeechBubble.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          CopperCta(
            label: context.l10n.commonContinue,
            onTap: onContinue,
            trailing: null,
          ),
          const SizedBox(height: AppSpace.lg),
        ],
      ),
    );
  }
}

/// Escala única do palco (todo gesto): o corpo segue o tamanho do que está
/// em cena — versículo curto não fica perdido, longo não estoura.
double _verseSizeFor(String text) {
  final words = text
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .length;
  if (words <= 12) return 30;
  if (words <= 24) return 27;
  if (words <= 40) return _ActSkin.verseSize;
  return 22;
}

/// Pontuação logo após a palavra tocável (", " "." ";") — gruda nela.
final _leadingPunct = RegExp(r'^[,.;:!?…)»”"]+');

enum _OptState { idle, picked, correct, wrong, dimmed }

class _PassageBlock extends StatelessWidget {
  final String text;
  final Color accent;
  final String? reference;
  final Exercise? exercise;
  final bool locked;
  final bool framed;
  final bool fill;
  final bool lit;
  final ValueChanged<String>? onPick;
  final _OptState Function(String id)? stateFor;

  const _PassageBlock({
    required this.text,
    required this.accent,
    this.reference,
    this.exercise,
    this.locked = false,
    this.framed = true,
    this.fill = false,
    this.lit = false,
    this.onPick,
    this.stateFor,
  });

  @override
  Widget build(BuildContext context) {
    final ex = exercise;
    final spans = ex == null
        ? const <TapSpan>[]
        : buildTapSpans(text, ex.effectiveOptions);
    final tappable = spans.any((s) => s.optionId != null);
    final size = _verseSizeFor(text);
    final style = _verseWordStyle(
      color: Appearance.of(context).text,
      height: 1.45,
      size: size,
    );
    // A marca tem margem interna; a pontuação seguinte vai junto dela,
    // senão sobra um espaço antes da vírgula ("princípio ,").
    final tails = <int, String>{};
    final heads = <int, String>{};
    for (var i = 0; i + 1 < spans.length; i++) {
      if (spans[i].optionId == null || spans[i + 1].optionId != null) continue;
      final m = _leadingPunct.firstMatch(spans[i + 1].text);
      if (m == null) continue;
      tails[i] = m.group(0)!;
      heads[i + 1] = spans[i + 1].text.substring(m.end);
    }

    return _Manuscript(
      accent: accent,
      reference: reference,
      framed: framed,
      fill: fill,
      lit: lit,
      verseSize: size,
      zoom: [ExercisePassage(ref: reference ?? '', text: text)],
      child: tappable
          ? Text.rich(
              TextSpan(
                style: style,
                children: [
                  for (final (i, span) in spans.indexed)
                    if (span.optionId != null)
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: ActShake(
                          key: ValueKey('tap-shake-${span.optionId}'),
                          active:
                              stateFor?.call(span.optionId!) == _OptState.wrong,
                          child: _PressScale(
                            onTap: locked || onPick == null
                                ? null
                                : () => onPick!(span.optionId!),
                            child: _VerseMark(
                              text: span.text,
                              tail: tails[i],
                              size: size,
                              state:
                                  stateFor?.call(span.optionId!) ??
                                  _OptState.idle,
                              accent: accent,
                            ),
                          ),
                        ),
                      )
                    else if ((heads[i] ?? span.text).isNotEmpty)
                      TextSpan(text: heads[i] ?? span.text),
                ],
              ),
              textAlign: TextAlign.center,
            )
          : Text(
              text,
              textAlign: TextAlign.center,
              style: readingVerseStyle(Appearance.of(context), size),
            ),
    );
  }
}

class _PressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _PressScale({required this.child, this.onTap});

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap == null
          ? null
          : (_) => setState(() => _down = true),
      onTapUp: widget.onTap == null
          ? null
          : (_) => setState(() => _down = false),
      onTapCancel: widget.onTap == null
          ? () {}
          : () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: AppMotion.instant,
        curve: AppMotion.enter,
        child: widget.child,
      ),
    );
  }
}

class _VerseMark extends StatelessWidget {
  final String text;
  final _OptState state;
  final Color accent;

  /// Pontuação que segue a palavra — fora da marca, mas colada nela.
  final String? tail;
  final double size;

  const _VerseMark({
    required this.text,
    required this.state,
    required this.accent,
    this.tail,
    this.size = _ActSkin.verseSize,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final hot =
        state == _OptState.correct ||
        state == _OptState.picked ||
        state == _OptState.wrong;
    // Marca-texto: escolhida ganha um traço de caneta que pinta da esquerda
    // para a direita atrás da palavra; idle só um pontilhado discreto.
    final (stroke, ink) = switch (state) {
      // Escolhida: só negrito na cor do botão, sem traço.
      _OptState.picked => (Colors.transparent, AppRoles.action),
      _OptState.correct => (AppRoles.action, AppRoles.onAction),
      _OptState.wrong => (AppRoles.error, AppColors.textOnDark),
      _OptState.dimmed => (Colors.transparent, a.text.withValues(alpha: 0.38)),
      _OptState.idle => (Colors.transparent, a.text),
    };

    final mark = TweenAnimationBuilder<double>(
      tween: Tween(end: hot ? 1 : 0),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => CustomPaint(
        painter: _HighlighterPainter(
          progress: t,
          color: stroke,
          dots: state == _OptState.idle ? accent.withValues(alpha: 0.75) : null,
          glow: state == _OptState.correct,
        ),
        child: child,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(5, 2, 5, 4),
        child: AnimatedDefaultTextStyle(
          duration: _ActSkin.anim,
          style: _verseWordStyle(
            color: ink,
            weight: hot ? FontWeight.w700 : FontWeight.w600,
            size: size,
          ),
          child: Text(text, textAlign: TextAlign.center),
        ),
      ),
    );
    final punct = tail;
    if (punct == null) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        mark,
        Text(
          punct,
          style: _verseWordStyle(
            color: Appearance.of(context).text,
            size: size,
          ),
        ),
      ],
    );
  }
}

class _WordChip extends StatelessWidget {
  final String label;
  final _OptState state;
  final Color accent;
  final VoidCallback? onTap;
  final bool fill;

  /// Letra da opção (A, B, C) em frases empilhadas.
  final String? letter;

  const _WordChip({
    required this.label,
    this.letter,
    required this.state,
    required this.accent,
    this.onTap,
    this.fill = false,
  });

  @override
  Widget build(BuildContext context) {
    return _ActTile(
      state: state,
      accent: accent,
      onTap: onTap,
      fade: true,
      living: letter != null,
      width: fill ? double.infinity : null,
      minHeight: fill ? 72 : 56,
      alignment: letter == null
          ? Alignment.center
          : AlignmentDirectional.centerStart,
      padding: letter == null
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 16)
          : _ActSkin.pad,
      builder: (skin) => letter == null
          ? Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.title(size: 14, color: skin.text),
            )
          : Row(
              children: [
                _OptionLetter(letter: letter!, state: state, accent: accent),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.title(
                      size: _ActSkin.optionSize(context),
                      height: 1.25,
                      color: skin.text,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _VfSlab extends StatelessWidget {
  final String label;
  final String mark;
  final _OptState state;
  final Color accent;
  final VoidCallback? onTap;

  const _VfSlab({
    required this.label,
    required this.mark,
    required this.state,
    required this.accent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final skin = _ActSkin.paint(state, accent, a);
    final wellBorder = skin.wellBorder;
    // Selecionada: o selo leva o azul do palco (no Claro o palco é papel,
    // então fica a tinta escura da placa).
    final pickedWell = state == _OptState.picked && a.onDark;
    final hotWell = pickedWell ? a.stageFill : skin.text;
    final hotMark = pickedWell
        ? AppColors.textOnDark
        : skin.fill.withValues(alpha: 1);

    return _ActTile(
      state: state,
      accent: accent,
      onTap: onTap,
      minHeight: 96,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: _ActSkin.anim,
            width: 30,
            height: 30,
            alignment: Alignment.center,
            // Aceso: o selo inverte (poço cheio na tinta da placa) — o
            // contorno fino sumia na placa clara da seleção.
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: skin.hot ? hotWell : skin.well,
              border: skin.hot
                  ? null
                  : Border.all(color: wellBorder, width: 1.6),
            ),
            child: Text(
              mark,
              style: AppTypography.title(
                size: 14,
                color: skin.hot ? hotMark : skin.wellFg,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.title(size: 14, color: skin.text),
          ),
        ],
      ),
    );
  }
}

/// Tom de cada letra (A azul, B violeta, C turquesa, D rosa). Fora do
/// verde e do ouro, que são acerto e ação.
const _letterHues = [
  Color(0xFF4F8DFF),
  Color(0xFF9B6BFF),
  Color(0xFF22B8A8),
  Color(0xFFE0609A),
];

String _optionLetter(int i) => String.fromCharCode(0x41 + i);

/// Selo redondo com a letra da opção: contorno da luz do modo à espera;
/// na seleção, acerto e erro segue a tinta da placa.
class _OptionLetter extends StatelessWidget {
  final String letter;
  final _OptState state;
  final Color accent;

  const _OptionLetter({
    required this.letter,
    required this.state,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final skin = _ActSkin.paint(state, accent, Appearance.of(context));
    final idle = state == _OptState.idle;
    final compact = _ActSkin.optionSize(context) < 16;
    final hue = _letterHues[(letter.codeUnitAt(0) - 0x41) % _letterHues.length];
    final ring = idle ? hue : skin.wellBorder;
    return AnimatedContainer(
      duration: _ActSkin.anim,
      width: compact ? 28 : 34,
      height: compact ? 28 : 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: idle ? null : skin.well,
        gradient: idle
            ? RadialGradient(
                center: const Alignment(-0.3, -0.4),
                colors: [
                  Color.lerp(hue, Colors.white, 0.25)!,
                  Color.lerp(hue, Colors.black, 0.25)!,
                ],
              )
            : null,
        border: Border.all(color: ring, width: 1.6),
        boxShadow: idle
            ? [BoxShadow(color: hue.withValues(alpha: 0.45), blurRadius: 10)]
            : null,
      ),
      child: Text(
        letter,
        style: AppTypography.title(
          size: compact ? 14 : 16,
          weight: FontWeight.w900,
          color: idle ? AppColors.textOnDark : skin.wellFg,
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String text;
  final _OptState state;
  final Color accent;
  final VoidCallback? onTap;
  final bool struck;
  final String? letter;

  const _OptionTile({
    required this.text,
    this.letter,
    required this.state,
    required this.accent,
    this.onTap,
    this.struck = false,
  });

  @override
  Widget build(BuildContext context) {
    return _ActTile(
      state: state,
      accent: accent,
      onTap: onTap,
      living: letter != null,
      width: double.infinity,
      minHeight: 64,
      alignment: Alignment.centerLeft,
      padding: _ActSkin.pad,
      builder: (skin) => Row(
        children: [
          if (letter != null) ...[
            _OptionLetter(letter: letter!, state: state, accent: accent),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.start,
              style:
                  AppTypography.title(
                    size: _ActSkin.optionSize(context),
                    height: 1.25,
                    color: skin.text,
                  ).copyWith(
                    decoration: struck
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    decorationColor: skin.text,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderTick extends StatelessWidget {
  final bool first;
  final bool last;
  final Color color;

  const _OrderTick({
    required this.first,
    required this.last,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _OrderTickPainter(first: first, last: last, color: color),
      child: const SizedBox(width: 14),
    );
  }
}

class _OrderTickPainter extends CustomPainter {
  final bool first;
  final bool last;
  final Color color;

  const _OrderTickPainter({
    required this.first,
    required this.last,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final line = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final dot = Paint()..color = color;
    final r = first || last ? 5.0 : 4.0;
    if (!first) canvas.drawLine(Offset(cx, 0), Offset(cx, cy), line);
    if (!last) canvas.drawLine(Offset(cx, cy), Offset(cx, size.height), line);
    canvas.drawCircle(Offset(cx, cy), r, dot);
  }

  @override
  bool shouldRepaint(covariant _OrderTickPainter old) =>
      old.first != first || old.last != last || old.color != color;
}

class _OrderPiece extends StatelessWidget {
  final String text;
  final Color accent;
  final bool locked;
  final _OptState state;

  const _OrderPiece({
    required this.text,
    required this.accent,
    required this.locked,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return _ActTile(
      state: state,
      accent: accent,
      pressable: false,
      width: double.infinity,
      minHeight: 64,
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
      builder: (skin) => Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: AppTypography.title(
                size: 14,
                height: 1.3,
                color: skin.text,
              ),
            ),
          ),
          Icon(
            Icons.drag_indicator_rounded,
            size: AppMetrics.iconLg,
            color: locked
                ? skin.text.withValues(alpha: 0.18)
                : skin.text.withValues(alpha: 0.55),
          ),
        ],
      ),
    );
  }
}

class _MatchStepper extends StatelessWidget {
  final bool pickingLeft;

  const _MatchStepper({required this.pickingLeft});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    Widget step(int n, String label, bool on) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? AppRoles.action : a.divider,
            ),
            child: Text(
              '$n',
              style: AppTypography.title(
                size: 11,
                color: on ? AppRoles.onAction : a.textFaint,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.label(
              size: 10,
              letterSpacing: 0.8,
              color: on ? AppRoles.action : a.textFaint,
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        step(1, context.l10n.exerciseMatchPick, pickingLeft),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Container(width: 18, height: 1, color: a.divider),
        ),
        step(2, context.l10n.exerciseMatchPair, !pickingLeft),
      ],
    );
  }
}

/// Traço de marca-texto atrás da palavra: levemente inclinado, pontas
/// irregulares, pintado até [progress]. [dots]: pontilhado de "tocável".
class _HighlighterPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color? dots;
  final bool glow;

  const _HighlighterPainter({
    required this.progress,
    required this.color,
    this.dots,
    this.glow = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final d = dots;
    if (d != null && progress < 1) {
      final p = Paint()..color = d.withValues(alpha: d.a * (1 - progress));
      final y = size.height - 2;
      for (var x = 4.0; x < size.width - 3; x += 6) {
        canvas.drawCircle(Offset(x, y), 1.3, p);
      }
    }
    if (progress <= 0 || color.a == 0) return;
    final w = size.width * progress;
    final top = size.height * 0.16, bottom = size.height * 0.92;
    final path = Path()
      ..moveTo(2, top + 3)
      ..quadraticBezierTo(w * 0.5, top - 1, w - 1, top + 1)
      ..quadraticBezierTo(w + 3, (top + bottom) / 2, w - 2, bottom - 2)
      ..quadraticBezierTo(w * 0.5, bottom + 2, 3, bottom)
      ..quadraticBezierTo(-2, (top + bottom) / 2, 2, top + 3)
      ..close();
    if (glow) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.92));
  }

  @override
  bool shouldRepaint(_HighlighterPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.dots != dots ||
      old.glow != glow;
}

/// Pintura do palco, descida do [ExercisePanel] até o [_Manuscript].
/// Nota de contexto do exercício para o palco abaixo: o [_Manuscript] a
/// desenha no topo, ao lado do Ouvir (mesmo arranjo em todo gesto).
class _StageNote extends InheritedWidget {
  final ExercisePassage? note;

  const _StageNote({required this.note, required super.child});

  static ExercisePassage? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StageNote>()?.note;

  @override
  bool updateShouldNotify(_StageNote old) =>
      old.note?.ref != note?.ref || old.note?.text != note?.text;
}

class _StageArt extends InheritedWidget {
  final String? path;

  const _StageArt({required this.path, required super.child});

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StageArt>()?.path;

  @override
  bool updateShouldNotify(_StageArt old) => old.path != path;
}
