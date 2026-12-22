import 'dart:math' as math;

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
import 'stage_tag.dart';
import 'relic_panel.dart';
import 'ui_primitives.dart';

/// Player dos micro-atos — palco direto no fundo, sem card.
class _ActSkin {
  static const radius = AppRadii.scene;
  static const gap = AppSpace.sm;
  // Cormorant tem olho pequeno: 25 lê como ~21 num serifado comum.
  static const verseSize = 24.0; // degrau da escala de versículo
  // Abaixo disso o palco encolhido ganha a lupa.
  static const zoomBelow = 21.0;
  // Teto do palco: versículo curto cresce até aqui para ocupar a cena.
  // Mais alto que isso, a frase quebrava em pedaços ("criou." sozinho).
  static const verseMax = 30.0;
  // Versículo com palavras-peça: as pílulas já ocupam altura.
  static const chipVerseMax = 28.0;
  // Abaixo desta altura o palco com moldura usa o arranjo de cantos.
  static const roomyStage = 240.0;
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
  /// um âmbar claro — marfim sumia ao lado do papel. Acerto: ouro. Erro:
  /// vermelho.
  static Color selectedFill(AppearanceStyle a) =>
      a.onDark ? AppColors.card : const Color(0xFFFFE3A6);

  /// Tinta escura sobre placa clara (branco / ouro).
  static const ink = AppColors.night;

  static _Skin paint(_OptState state, Color accent, AppearanceStyle a) {
    final idleFill = _ActSkin.idleFill(a);
    final idleInk = _ActSkin.idleInk(a);
    return switch (state) {
      // No claro a placa idle já é branca: a seleção ganha selo ouro cheio
      // e friso mais grosso para não se confundir com as vizinhas.
      _OptState.picked => (
        fill: selectedFill(a),
        well: a.onDark ? Colors.transparent : AppRoles.action,
        wellFg: a.onDark ? ink : AppRoles.onAction,
        wellBorder: a.onDark ? ink.withValues(alpha: 0.22) : AppRoles.action,
        text: ink,
        outline: Border.all(
          color: a.onDark
              ? AppRoles.action.withValues(alpha: 0.85)
              : AppRoles.action,
          width: a.onDark ? 2 : 2.5,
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
    final outline = skin.outline;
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
      foregroundDecoration: _ActSkin.outlineOf(outline),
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

  /// Pares certos que ficaram de uma tentativa errada: não saem do lugar.
  final Set<String> _lockedPairs = {};

  /// Ponte de palavras: índice tocado em cada trecho.
  int? _linkA;
  int? _linkB;

  /// Interpretação: a ponte certa ficou (passo 1 feito); falta escolher o
  /// que ela mostra.
  bool _linkDone = false;
  late List<QuestionOption> _shuffledOrderItems;

  /// Cor de cada peça do Ordenar, pela posição em que saiu do embaralho:
  /// a cor viaja com a peça e não diz nada sobre a ordem certa.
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
      _resetLocal(
        keepOrder: !newAct,
        keepRightPairs: retry && !newAct,
        previous: newAct ? null : oldWidget.selected,
      );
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

  /// Frases do Ligar pares embaralhadas sem nenhuma ficar na frente do
  /// seu par: a linha não entrega a resposta.
  static List<QuestionOption> _derangedRight(Exercise ex) {
    final left = ex.matchLeft;
    final items = List<QuestionOption>.from(ex.matchRight);
    if (items.length < 2 || left.length != items.length) {
      return items..shuffle();
    }
    bool facing(List<QuestionOption> list) {
      for (var i = 0; i < list.length; i++) {
        if (ex.correctPairs[left[i].id] == list[i].id) return true;
      }
      return false;
    }

    for (var t = 0; t < 40; t++) {
      items.shuffle();
      if (!facing(items)) return items;
    }
    // Sem sorte: gira a ordem certa uma casa.
    final want = [
      for (final l in left)
        items.firstWhere(
          (o) => o.id == ex.correctPairs[l.id],
          orElse: () => items.first,
        ),
    ];
    return [...want.skip(1), want.first];
  }

  void _resetLocal({
    bool keepOrder = false,
    bool keepRightPairs = false,
    String? previous,
  }) {
    _confirming = false;
    _matchLeft = null;
    _linkA = null;
    _linkB = null;
    _linkDone = false;
    // Errou só o passo 2: a ponte certa fica, volta só a escolha.
    final ex = widget.exercise;
    if (keepRightPairs && ex.bridgeAsks && previous != null) {
      final sent = Exercise.splitBridgeAnswer(previous);
      if (sent.option != null && sent.link == ex.link!.answer) {
        _linkA = ex.link!.answerA;
        _linkB = ex.link!.answerB;
        _linkDone = true;
      }
    }
    if (keepRightPairs && widget.exercise.type == ExerciseType.match) {
      // Tentar de novo: os pares certos ficam travados, só os errados voltam.
      final want = widget.exercise.correctPairs;
      _pairs.removeWhere((l, r) => want[l] != r);
      _lockedPairs
        ..clear()
        ..addAll(_pairs.keys);
    } else {
      _pairs.clear();
      _lockedPairs.clear();
    }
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
      _shuffledMatchRight = _derangedRight(widget.exercise);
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
    final ex = widget.exercise;
    if (ex.isWordBridge) {
      if (_linkA == null || _linkB == null) return;
      final linked = '$_linkA:$_linkB';
      if (!ex.bridgeAsks) {
        _submit(linked);
        return;
      }
      if (!_linkDone) {
        // Passo 1 certo: a ponte firma aqui mesmo e vem a pergunta. Errado:
        // conta como erro do gesto inteiro.
        if (linked != ex.link!.answer) {
          _submit(linked);
          return;
        }
        ActHaptics.confirm();
        setState(() {
          _linkDone = true;
          _picked = null;
        });
        return;
      }
      final opt = _picked;
      if (opt == null) return;
      _submit('$linked/$opt');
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
      ExerciseType.connect when ex.isWordBridge =>
        !_locked &&
            _linkA != null &&
            _linkB != null &&
            (!_linkDone || _picked != null),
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
      missed: widget.isCorrect == false,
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
                    // Ligar pares tem instrução própria: a pergunta do banco
                    // é a do Conectar antigo, que não serve aqui.
                    title: _bridgeStep2
                        ? context.l10n.exerciseWordBridgeAsk
                        : _sealGesture
                        ? context.l10n.exercisePairsCue
                        : ex.displayCue.trim().isNotEmpty
                        ? ex.displayCue
                        : ex.instructionTitle,
                    reference: _sealGesture ? null : _witnessRef(ex),
                    isPrompt: !_sealGesture && ex.showsStagePrompt,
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
      case ExerciseType.connect when ex.isWordBridge:
        return _WordBridge(
          passageA: ex.passageA!,
          passageB: ex.passageB!,
          link: ex.link!,
          accent: widget.accent,
          lit: _lit,
          pickedA: _linkPick(0),
          pickedB: _linkPick(1),
          stateA: (i) => _linkState(0, i),
          stateB: (i) => _linkState(1, i),
          ropeState: _ropeState(),
          why: widget.isCorrect == true ? ex.link!.why : null,
          pulse: _pulse,
          onPickA: _locked || _linkDone ? null : (i) => _pickLink(0, i),
          onPickB: _locked || _linkDone ? null : (i) => _pickLink(1, i),
        );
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
        // Palco com moldura, como os outros gestos; os pares no meio dele.
        return _Manuscript(
          accent: widget.accent,
          lit: _lit,
          framed: true,
          fill: true,
          fit: false,
          // Selos no alto, pergaminhos embaixo: arraste o selo até a frase.
          child: _pairBoard(ex),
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

  /// Ponte no passo 2: já ligou certo (aqui ou na resposta enviada).
  bool get _bridgeStep2 {
    final ex = widget.exercise;
    if (!ex.bridgeAsks) return false;
    if (_linkDone) return true;
    final sel = widget.selected;
    return sel != null && Exercise.splitBridgeAnswer(sel).option != null;
  }

  /// A ligação enviada está certa (mesmo que o passo 2 tenha errado).
  bool get _linkSentRight {
    final sel = widget.selected;
    if (sel == null) return false;
    return Exercise.splitBridgeAnswer(sel).link == widget.exercise.link!.answer;
  }

  /// Resposta já dada ("i:j"), ou null.
  (int, int)? get _linkAnswered {
    final sel = widget.selected;
    if (sel == null) return null;
    final raw = Exercise.splitBridgeAnswer(sel).link;
    final kv = raw.split(':');
    if (kv.length != 2) return null;
    final i = int.tryParse(kv[0]);
    final j = int.tryParse(kv[1]);
    return i == null || j == null ? null : (i, j);
  }

  /// Palavra marcada em cada lado: a resposta enviada ou o toque em curso.
  int? _linkPick(int side) {
    final sent = _linkAnswered;
    if (sent != null) return side == 0 ? sent.$1 : sent.$2;
    return side == 0 ? _linkA : _linkB;
  }

  void _pickLink(int side, int i) {
    if (_locked) return;
    ActHaptics.tap();
    setState(() {
      if (side == 0) {
        _linkA = _linkA == i ? null : i;
      } else {
        _linkB = _linkB == i ? null : i;
      }
    });
  }

  _OptState _linkState(int side, int i) {
    final link = widget.exercise.link!;
    final right = side == 0 ? link.answerA : link.answerB;
    final sent = _linkAnswered;
    if (_linkDone && widget.selected == null) {
      return _linkPick(side) == i ? _OptState.correct : _OptState.dimmed;
    }
    if (sent != null && widget.isCorrect != null) {
      final mine = (side == 0 ? sent.$1 : sent.$2) == i;
      if (widget.isCorrect == true || _linkSentRight) {
        return mine ? _OptState.correct : _OptState.dimmed;
      }
      if (mine) return _OptState.wrong;
      if (widget.revealCorrect && i == right) return _OptState.correct;
      return _OptState.idle;
    }
    return _linkPick(side) == i ? _OptState.picked : _OptState.idle;
  }

  /// A corda segue o veredito; antes dele, aparece quando os dois lados
  /// têm palavra.
  _OptState _ropeState() {
    if (_linkPick(0) == null || _linkPick(1) == null) return _OptState.idle;
    if (widget.selected != null && widget.isCorrect != null) {
      return widget.isCorrect! || _linkSentRight
          ? _OptState.correct
          : _OptState.wrong;
    }
    if (_linkDone) return _OptState.correct;
    return _OptState.picked;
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
                  icon: Icons.check_rounded,
                  tone: _vfTrueTone,
                  state: _state('true'),
                  accent: widget.accent,
                  onTap: _locked ? null : () => _pickChoice('true'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _VfSlab(
                  label: context.l10n.exerciseFalse,
                  icon: Icons.close_rounded,
                  tone: AppRoles.error,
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
        if (ex.isWordBridge) {
          return _bridgeStep2 ? _optionBank(ex.effectiveOptions) : const [];
        }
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

  /// Cor de cada par (a do item da esquerda). Fora do ouro e do vermelho,
  /// que são seleção/acerto e erro.
  static const _pairInks = [
    AppColors.cedar,
    AppColors.orchidBright,
    AppColors.clay,
    AppColors.sky,
  ];

  /// Ligar pares vindo de `pairs` (selos e pergaminhos).
  bool get _sealGesture =>
      widget.exercise.type == ExerciseType.match &&
      widget.exercise.matchLeft.isNotEmpty;

  bool get _pairCompact => MediaQuery.sizeOf(context).height < 700;

  List<QuestionOption> _pairLeft(Exercise ex) =>
      ex.matchLeft.isNotEmpty ? ex.matchLeft : ex.effectiveOptions;

  String? _ownerOf(String rightId) {
    for (final e in _pairs.entries) {
      if (e.value == rightId) return e.key;
    }
    return null;
  }

  /// Carimba o selo [leftId] no pergaminho [rightId]. Um selo que já
  /// estava ali volta para a bandeja.
  void _sealPair(String leftId, String rightId) {
    if (_locked || widget.selected != null) return;
    if (_lockedPairs.contains(leftId)) return;
    final owner = _ownerOf(rightId);
    if (owner != null && _lockedPairs.contains(owner)) return;
    setState(() {
      if (owner != null) _pairs.remove(owner);
      _pairs.remove(leftId);
      _pairs[leftId] = rightId;
      _matchLeft = null;
    });
    ActHaptics.confirm();
  }

  void _unseal(String leftId) {
    if (_locked || widget.selected != null) return;
    if (_lockedPairs.contains(leftId)) return;
    ActHaptics.tap();
    setState(() {
      _pairs.remove(leftId);
      _matchLeft = null;
    });
  }

  void _pickSeal(String leftId) {
    if (_locked || widget.selected != null) return;
    ActHaptics.tap();
    setState(() => _matchLeft = _matchLeft == leftId ? null : leftId);
  }

  void _tapScroll(String rightId) {
    final l = _matchLeft;
    if (l != null) {
      _sealPair(l, rightId);
      return;
    }
    final owner = _ownerOf(rightId);
    if (owner != null) _unseal(owner);
  }

  /// Palco do Ligar pares: selos na bandeja, pergaminhos embaixo.
  Widget _pairBoard(Exercise ex) {
    final left = _pairLeft(ex);
    final right = _shuffledMatchRight;
    final resolved = widget.selected != null && widget.isCorrect != null;
    final reveal =
        resolved && widget.isCorrect == false && widget.revealCorrect;
    final want = ex.correctPairs;

    // Revelação: os selos certos no lugar dos escolhidos.
    final links = reveal ? Map<String, String>.from(want) : _pairs;
    _OptState judge(String l) {
      if (reveal) return _OptState.correct;
      if (resolved || _lockedPairs.contains(l)) {
        return want[l] == links[l] ? _OptState.correct : _OptState.wrong;
      }
      return _OptState.idle;
    }

    final seals = [
      for (var i = 0; i < left.length; i++)
        _SealData(
          id: left[i].id,
          text: left[i].text,
          ink: _pairInks[i % _pairInks.length],
          placed: links.containsKey(left[i].id),
        ),
    ];
    final sealById = {for (final s in seals) s.id: s};
    final ownerOf = {for (final e in links.entries) e.value: e.key};
    final live = !resolved && !_locked;
    return _SealBoard(
      compact: _pairCompact,
      picked: _matchLeft,
      seals: seals,
      scrolls: [
        for (final o in right)
          () {
            final owner = ownerOf[o.id];
            final state = owner == null ? _OptState.idle : judge(owner);
            final ref = owner != null && state == _OptState.correct
                ? ex.matchRefs[owner]
                : null;
            return _ScrollData(
              id: o.id,
              text: o.text,
              seal: owner == null ? null : sealById[owner],
              state: state,
              reference: (ref ?? '').trim().isEmpty ? null : ref,
              locked: owner != null && _lockedPairs.contains(owner),
            );
          }(),
      ],
      onSeal: live ? _sealPair : null,
      onUnseal: live ? _unseal : null,
      onTapSeal: live ? _pickSeal : null,
      onTapScroll: live ? _tapScroll : null,
    );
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
            radius: _ActSkin.radius,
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
      final ex = widget.exercise;
      if (ex.type == ExerciseType.order || ex.type == ExerciseType.match) {
        return widget.isCorrect == true ? _OptState.correct : _OptState.wrong;
      }
      // Ponte com passo 2: a opção vem depois da barra ("i:j/b").
      final chosen = ex.isWordBridge
          ? Exercise.splitBridgeAnswer(widget.selected!).option
          : widget.selected;
      final want = ex.isWordBridge
          ? ex.correctAnswer
          : ex.resolvedCorrectAnswer.trim();
      final picked = id == chosen;
      if (widget.isCorrect == true) {
        return picked ? _OptState.correct : _OptState.dimmed;
      }
      // Erro + retry: não acender a certa. A faixa já explica o quase.
      // Erro que revela: a certa acende para o aluno ver onde estava.
      if (picked) return _OptState.wrong;
      if (widget.revealCorrect && id == want) {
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
TextStyle _filledWordStyle(TextStyle base, _OptState state, AppearanceStyle a) {
  // wrong usa _BlankGap; aqui só picked/correct. No claro, ouro some no
  // marfim: tinta do verso em negrito com sublinhado de ouro escuro.
  if (state == _OptState.wrong) return base.copyWith(color: AppRoles.error);
  if (a.onDark) return base.copyWith(color: AppRoles.action);
  return base.copyWith(
    color: a.text,
    fontWeight: FontWeight.w800,
    decoration: TextDecoration.underline,
    decorationColor: AppColors.accentDark,
    decorationThickness: 2,
  );
}

/// O enunciado como fala do Anan. O tipo do gesto fica na barra de cima.
///
/// Com dica (banco V3), o verso já está no balão: toque vira pergunta ↔ dica.
/// O primeiro verso dispara [onRevealHint].
class _GestureSeal extends StatefulWidget {
  final String title;

  /// Referência do trecho: acende no enunciado e liga a fala ao palco.
  final String? reference;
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
    this.reference,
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
      // Balão justo: a letra fica do mesmo corpo, sobra altura para o palco.
      bubblePadding: AnanSideSpeech.compactPadding,
      radius: _ActSkin.radius,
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
          Text.rich(
            TextSpan(children: _cueSpans(cue, widget.reference)),
            maxLines: 6,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.title(
              size: cue.length > 90 ? 16 : (widget.isPrompt ? 18 : 17),
              height: 1.08,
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

  static final _refPattern = RegExp(
    r'(?:[1-3]\s?)?[A-ZÀ-Ý][a-zà-ÿ]+(?:\s(?:dos|de|da|do)\s[A-ZÀ-Ý][a-zà-ÿ]+)?\s\d+:\d+(?:[-–]\d+)?',
  );

  /// O enunciado com a referência acesa (ex.: "Em **Gênesis 1:27**, toque…").
  /// Procura a referência do trecho; sem ela, a primeira no feitio
  /// "Livro 1:2".
  static List<TextSpan> _cueSpans(String cue, String? reference) {
    final ref = (reference ?? '').trim();
    var start = -1, end = -1;
    if (ref.isNotEmpty) {
      start = cue.toLowerCase().indexOf(ref.toLowerCase());
      if (start >= 0) end = start + ref.length;
    }
    if (start < 0) {
      final m = _refPattern.firstMatch(cue);
      if (m != null) {
        start = m.start;
        end = m.end;
      }
    }
    if (start < 0) return [TextSpan(text: cue)];
    return [
      if (start > 0) TextSpan(text: cue.substring(0, start)),
      TextSpan(
        text: cue.substring(start, end),
        style: const TextStyle(
          color: AnanSpeechBubble.mark,
          fontWeight: FontWeight.w900,
        ),
      ),
      if (end < cue.length) TextSpan(text: cue.substring(end)),
    ];
  }

  /// Rodapé da frente do balão: aponta para o Anan e diz que ele atende.
  /// Só texto: o toque no balão continua virando pergunta ↔ dica.
  Widget _ananInvite(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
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
      padding: const EdgeInsets.only(top: 4),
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
        const SizedBox(height: 2),
        Text(
          tip,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.title(
            size: 17,
            height: 1.08,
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

  /// Teto do corpo quando o versículo cresce para ocupar o palco.
  final double maxSize;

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
    this.maxSize = _ActSkin.verseMax,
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
  bool get missed => !lit && _StageArt.missedOf(context);

  /// O palco mostra o trecho inteiro, no maior corpo que cabe: versículo
  /// curto cresce até [_ActSkin.verseMax] e ocupa o palco; longo encolhe —
  /// sem rolagem interna, que cortava o versículo sem indicar scroll.
  Widget _filledStage() {
    if (!widget.fit) return child;
    return _StageFit(
      maxScale: math.max(1, widget.maxSize / widget.verseSize),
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
    if (TtsService.instance.sequenceKey == ListenTag.ttsKey) {
      TtsService.instance.stop();
    }
    super.dispose();
  }

  /// Placa do palco: [StagePlate] com a pintura da trilha (véu na cor do
  /// look; a nitidez fica para o postal do fim da cena).
  Widget _plated({
    double? height,
    required EdgeInsetsGeometry padding,
    required Widget child,
  }) {
    return StagePlate(
      // Acerto = glow de ouro no rim do palco; erro = rim vermelho;
      // idle = luz do modo.
      accent: lit
          ? AppRoles.action
          : missed
          ? AppRoles.error
          : accent,
      lit: lit || missed,
      tint: true,
      radius: _ActSkin.radius,
      art: _StageArt.of(context),
      height: height,
      padding: padding,
      child: child,
    );
  }

  /// Abre o trecho em letra de leitura (lupa). Nulo sem texto para abrir.
  VoidCallback? get _openReading => widget.zoom.isEmpty
      ? null
      : () {
          ActHaptics.tap();
          _showStageZoom(context, widget.zoom, widget.accent);
        };

  /// Texto pequeno demais no palco: a etiqueta do versículo vira lupa.
  bool get _wantsZoom => (_small || !widget.fit) && widget.zoom.isNotEmpty;

  /// Cabeçalho único de todo palco, no mesmo lugar em todo gesto:
  /// etiqueta do versículo no canto superior esquerdo (toque abre a folha
  /// com o trecho completo) e Ouvir no canto superior direito.
  /// Igual em todo gesto, palco alto ou baixo: [VerseTag] e [ListenTag].
  Widget? _stageHeader(String ref) {
    final parts = _listenParts;
    final zoom = _wantsZoom;
    if (ref.isEmpty && parts.isEmpty && !zoom) return null;
    // Sem referência, só o ícone de abrir, no mesmo canto e formato.
    final Widget start = ref.isNotEmpty || zoom
        ? VerseTag(reference: ref, onTap: _openReading)
        : const SizedBox.shrink();
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: start,
          ),
        ),
        if (parts.isNotEmpty) ...[
          const SizedBox(width: 8),
          ListenTag(parts: parts),
        ],
      ],
    );
  }

  /// Contexto no topo do palco, abaixo do cabeçalho: rótulo com fio até a
  /// borda; o texto embaixo e um fio antes do versículo.
  List<Widget> _noteHead(ExercisePassage? note) {
    if (note == null) return const [];
    final look = Appearance.of(context);
    final label = note.ref.trim();
    return [
      if (label.isNotEmpty) ...[
        SizedBox(
          height: 24,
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

  /// Cabeçalho, contexto e o palco; [body] já vem com o espaço resolvido
  /// (Expanded no palco cheio, solto no palco que rola).
  List<Widget> _stack(
    String ref,
    ExercisePassage? note,
    Widget body, {
    bool compact = false,
  }) {
    final header = _stageHeader(ref);
    // Com pintura, as etiquetas ficam na janela do topo e o texto começa
    // abaixo dela, já no papel (ver [StagePlate.artWindow]).
    final window = framed && _StageArt.of(context) != null;
    final gap = window ? (compact ? 30.0 : 36.0) : (compact ? 10.0 : 14.0);
    return [
      if (header != null) ...[header, SizedBox(height: gap)],
      if (header == null && window)
        const SizedBox(height: StagePlate.artWindow * 0.8),
      ..._noteHead(note),
      body,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final ref = (reference ?? '').trim();
    final note = widget.note ?? _StageNote.of(context);

    if (!fill) {
      final content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _stack(ref, note, child),
      );
      final plate = framed
          ? _plated(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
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
      return LayoutBuilder(
        builder: (context, box) {
          // Palco baixo (telefone pequeno, ponte com frases): mesmo
          // cabeçalho, respiro menor para sobrar altura ao versículo.
          final compact = box.maxHeight < _ActSkin.roomyStage;
          return _plated(
            height: double.infinity,
            padding: compact
                ? const EdgeInsets.fromLTRB(14, 12, 14, 18)
                : const EdgeInsets.fromLTRB(16, 14, 16, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _stack(
                ref,
                note,
                Expanded(child: stage),
                compact: compact,
              ),
            ),
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _stack(ref, note, Expanded(child: stage)),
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

/// Abre o trecho do palco em corpo de leitura (a folha da etiqueta do
/// versículo). Para palcos fora do gesto, como a abertura da cena.
Future<void> showStageReading(
  BuildContext context,
  List<ExercisePassage> passages,
  Color accent,
) {
  ActHaptics.tap();
  return _showStageZoom(context, passages, accent);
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
                        radius: _ActSkin.radius,
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (p.ref.trim().isNotEmpty) ...[
                              Center(child: VerseTag(reference: p.ref)),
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
          CopperCta(
            label: context.l10n.commonClose,
            radius: _ActSkin.radius,
            trailing: null,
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
              borderRadius: BorderRadius.circular(_ActSkin.radius),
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

  InlineSpan _blankSpan(TextStyle style) {
    final filled = (widget.filled ?? '').trim();
    // Palavra posta na lacuna: o mesmo traço da palavra tocada no
    // versículo (escolhida = ouro e negrito; acerto = pílula de ouro).
    // Toque devolve ao banco.
    if (filled.isNotEmpty && widget.state != _OptState.wrong) {
      final size = style.fontSize ?? _ActSkin.verseSize;
      // Palavra na lacuna é sempre escolha (nunca peça à espera).
      final state = widget.state == _OptState.correct
          ? _OptState.correct
          : _OptState.picked;
      return WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: GestureDetector(
          onTap: widget.onClear,
          behavior: HitTestBehavior.opaque,
          child: _VerseChip(
            state: state,
            accent: widget.accent,
            size: size,
            child: Text(
              filled,
              style: _verseWordStyle(
                color: _VerseChip.inkOf(state, Appearance.of(context)),
                weight: FontWeight.w700,
                size: size,
                height: 1.2,
              ),
            ),
          ),
        ),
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

    // Erro: a mesma pílula da palavra, em vermelho e riscada.
    if (has && state == _OptState.wrong) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: _VerseChip(
          state: state,
          accent: accent,
          size: size,
          child: Text(
            filled!,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: probeStyle.copyWith(
              color: AppColors.textOnDark,
              height: 1.2,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.lineThrough,
              decorationColor: AppColors.textOnDark,
            ),
          ),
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
              Appearance.of(context),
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

  /// Referências dos trechos, na ordem, para o cabeçalho do palco.
  String get _refs => [
    passageA?.ref,
    passageB?.ref,
  ].map((r) => (r ?? '').trim()).where((r) => r.isNotEmpty).toSet().join(' · ');

  @override
  Widget build(BuildContext context) {
    final size = _verseSizeFor(
      '${passageA?.text ?? ''} ${passageB?.text ?? ''}',
    );
    final both = passageA != null && passageB != null;
    if (contextNote && both) return _contextLayout(context, size);
    return _Manuscript(
      accent: accent,
      // Referência no cabeçalho do palco, como em todo gesto; as margens
      // da ponte seguem na ordem dela.
      reference: _refs,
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
      reference: passageA!.ref,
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

/// Ponte de palavras: dois trechos com três palavras marcadas em cada um.
/// A pessoa toca uma em cada; a corda liga as duas de verdade, de palavra a
/// palavra. No acerto, a tábua diz por que elas se ligam.
class _WordBridge extends StatefulWidget {
  final ExercisePassage passageA;
  final ExercisePassage passageB;
  final WordLink link;
  final Color accent;
  final bool lit;
  final int? pickedA;
  final int? pickedB;
  final _OptState Function(int i) stateA;
  final _OptState Function(int i) stateB;
  final _OptState ropeState;

  /// Porquê da ponte — só no acerto do gesto inteiro.
  final String? why;
  final AnimationController pulse;
  final ValueChanged<int>? onPickA;
  final ValueChanged<int>? onPickB;

  const _WordBridge({
    required this.passageA,
    required this.passageB,
    required this.link,
    required this.accent,
    required this.lit,
    required this.pickedA,
    required this.pickedB,
    required this.stateA,
    required this.stateB,
    required this.ropeState,
    required this.pulse,
    this.why,
    this.onPickA,
    this.onPickB,
  });

  @override
  State<_WordBridge> createState() => _WordBridgeState();
}

class _WordBridgeState extends State<_WordBridge> {
  final _stack = GlobalKey();
  final _keysA = <int, GlobalKey>{};
  final _keysB = <int, GlobalKey>{};

  /// Pontas da corda no espaço do palco (embaixo da palavra de A, em cima
  /// da de B). Medidas depois do quadro.
  (Offset, Offset)? _ends;

  void _measure() {
    if (!mounted) return;
    final a = widget.pickedA;
    final b = widget.pickedB;
    (Offset, Offset)? next;
    if (a != null && b != null) {
      final stack = _stack.currentContext?.findRenderObject();
      final ra = _keysA[a]?.currentContext?.findRenderObject();
      final rb = _keysB[b]?.currentContext?.findRenderObject();
      if (stack is RenderBox &&
          ra is RenderBox &&
          rb is RenderBox &&
          stack.hasSize &&
          ra.hasSize &&
          rb.hasSize) {
        next = (
          ra.localToGlobal(ra.size.bottomCenter(Offset.zero), ancestor: stack),
          rb.localToGlobal(rb.size.topCenter(Offset.zero), ancestor: stack),
        );
      }
    }
    if (next != _ends) setState(() => _ends = next);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final pa = widget.passageA;
    final pb = widget.passageB;
    final size = _verseSizeFor('${pa.text} ${pb.text}');
    final refs = [
      pa.ref,
      pb.ref,
    ].map((r) => r.trim()).where((r) => r.isNotEmpty).toSet().join(' · ');
    final ends = _ends;
    return _Manuscript(
      accent: widget.accent,
      reference: refs,
      framed: true,
      fill: true,
      lit: widget.lit,
      verseSize: size,
      maxSize: _ActSkin.chipVerseMax,
      zoom: [pa, pb],
      child: Stack(
        key: _stack,
        children: [
          // A corda passa por trás das letras: o texto segue legível.
          if (ends != null)
            Positioned.fill(
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(ends),
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 420),
                  curve: AppMotion.enter,
                  builder: (context, t, _) => CustomPaint(
                    painter: _RopePainter(
                      from: ends.$1,
                      to: ends.$2,
                      progress: t,
                      color: switch (widget.ropeState) {
                        _OptState.wrong => AppRoles.error,
                        _ => AppRoles.action,
                      },
                      strong: widget.ropeState == _OptState.correct,
                    ),
                  ),
                ),
              ),
            ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _stanza(
                context,
                pa.text,
                widget.link.optionsA,
                size,
                _keysA,
                widget.stateA,
                widget.onPickA,
              ),
              const SizedBox(height: 40),
              _stanza(
                context,
                pb.text,
                widget.link.optionsB,
                size,
                _keysB,
                widget.stateB,
                widget.onPickB,
              ),
              const SizedBox(height: 18),
              ActShake(
                active: widget.ropeState == _OptState.wrong,
                child: _plank(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Tábua embaixo: o convite, depois o par escolhido, e no acerto o porquê.
  Widget _plank(BuildContext context) {
    final a = widget.pickedA;
    final b = widget.pickedB;
    final link = widget.link;
    if (a == null && b == null) {
      return RepaintBoundary(
        child: FadeTransition(
          opacity: widget.pulse.drive(
            CurveTween(
              curve: AppMotion.move,
            ).chain(Tween<double>(begin: 0.6, end: 1)),
          ),
          child: CustomPaint(
            painter: _DashedPillPainter(color: widget.accent),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Text(
                context.l10n.exerciseWordBridgeCue,
                textAlign: TextAlign.center,
                style: AppTypography.title(
                  size: 15,
                  height: 1.2,
                  color: Appearance.of(context).ink(widget.accent),
                ),
              ),
            ),
          ),
        ),
      );
    }
    final state = widget.ropeState;
    final why = widget.why;
    final skin = _ActSkin.paint(
      state == _OptState.idle ? _OptState.picked : state,
      widget.accent,
      Appearance.of(context),
    );
    return AnimatedContainer(
      duration: _ActSkin.anim,
      curve: AppMotion.enter,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: skin.fill,
        borderRadius: BorderRadius.circular(_ActSkin.radius),
        border: skin.outline,
        boxShadow: _ActSkin.lipOf(Appearance.of(context)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _pairLine(
            a == null ? '…' : link.a[a],
            b == null ? '…' : link.b[b],
            skin.text,
            struck: state == _OptState.wrong,
          ),
          if (why != null) ...[
            const SizedBox(height: 6),
            Text(
              why,
              textAlign: TextAlign.center,
              style: AppTypography.body(
                size: 14,
                height: 1.3,
                weight: FontWeight.w600,
                color: skin.text,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// "palavra — elo — palavra" (a fonte não tem a seta dupla).
  Widget _pairLine(String a, String b, Color ink, {bool struck = false}) {
    final style = AppTypography.title(size: 16, height: 1.2, color: ink)
        .copyWith(
          decoration: struck ? TextDecoration.lineThrough : null,
          decorationColor: ink,
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(a, style: style, textAlign: TextAlign.end),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(Icons.link_rounded, size: 20, color: ink),
        ),
        Flexible(child: Text(b, style: style)),
      ],
    );
  }

  Widget _stanza(
    BuildContext context,
    String text,
    List<QuestionOption> options,
    double size,
    Map<int, GlobalKey> keys,
    _OptState Function(int i) stateOf,
    ValueChanged<int>? onPick,
  ) {
    final spans = buildTapSpans(text.trim(), options);
    final style = _verseWordStyle(
      color: Appearance.of(context).text,
      height: 1.6,
      size: size,
    );
    final tails = <int, String>{};
    final heads = <int, String>{};
    for (var i = 0; i + 1 < spans.length; i++) {
      if (spans[i].optionId == null || spans[i + 1].optionId != null) continue;
      final m = _leadingPunct.firstMatch(spans[i + 1].text);
      if (m == null) continue;
      tails[i] = m.group(0)!;
      heads[i + 1] = spans[i + 1].text.substring(m.end);
    }
    int indexOf(String id) => int.parse(id.substring(1));
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          for (final (i, span) in spans.indexed)
            if (span.optionId != null)
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: () {
                  final w = indexOf(span.optionId!);
                  final state = stateOf(w);
                  return ActShake(
                    key: ValueKey('link-shake-${span.optionId}'),
                    active: state == _OptState.wrong,
                    child: _PressScale(
                      onTap: onPick == null ? null : () => onPick(w),
                      child: KeyedSubtree(
                        key: keys.putIfAbsent(w, GlobalKey.new),
                        child: _VerseMark(
                          text: span.text,
                          tail: tails[i],
                          size: size,
                          state: state,
                          accent: widget.accent,
                        ),
                      ),
                    ),
                  );
                }(),
              )
            else if ((heads[i] ?? span.text).isNotEmpty)
              TextSpan(text: heads[i] ?? span.text),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// A corda da ponte de palavras: desce da palavra de cima até a de baixo,
/// desenhada até [progress]. Nós nas duas pontas.
class _RopePainter extends CustomPainter {
  final Offset from;
  final Offset to;
  final double progress;
  final Color color;
  final bool strong;

  const _RopePainter({
    required this.from,
    required this.to,
    required this.progress,
    required this.color,
    required this.strong,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final dy = (to.dy - from.dy).abs();
    final bend = math.max(24.0, dy * 0.55);
    final path = Path()
      ..moveTo(from.dx, from.dy)
      ..cubicTo(from.dx, from.dy + bend, to.dx, to.dy - bend, to.dx, to.dy);
    final width = strong ? 3.5 : 2.5;
    final alpha = strong ? 0.95 : 0.7;
    final paint = Paint()
      ..color = color.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    if (strong) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = width + 6
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    for (final m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * progress), paint);
    }
    final knot = Paint()..color = color.withValues(alpha: alpha);
    canvas.drawCircle(from, width + 1, knot);
    if (progress >= 1) canvas.drawCircle(to, width + 1, knot);
  }

  @override
  bool shouldRepaint(_RopePainter old) =>
      old.from != from ||
      old.to != to ||
      old.progress != progress ||
      old.color != color ||
      old.strong != strong;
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
          borderRadius: BorderRadius.circular(_ActSkin.radius),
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
      const Radius.circular(_ActSkin.radius),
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

/// Um trecho da ponte. A referência mora no cabeçalho do palco.
Widget _connectStanza(
  BuildContext context,
  ExercisePassage passage,
  Color accent,
  double size, {
  bool italic = false,
}) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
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
      // Pílulas pedem um pouco mais de entrelinha.
      height: tappable ? 1.6 : 1.45,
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
      maxSize: tappable ? _ActSkin.chipVerseMax : _ActSkin.verseMax,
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
    final mark = _VerseChip(
      state: state,
      accent: accent,
      size: size,
      child: AnimatedDefaultTextStyle(
        duration: _ActSkin.anim,
        style: _verseWordStyle(
          color: _VerseChip.inkOf(state, a),
          weight: state == _OptState.idle || state == _OptState.dimmed
              ? FontWeight.w600
              : FontWeight.w700,
          size: size,
          height: 1.2,
        ),
        child: Text(text, textAlign: TextAlign.center),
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
          style: _verseWordStyle(color: a.text, size: size),
        ),
      ],
    );
  }
}

/// Palavra-peça dentro do versículo (tocar a palavra, lacuna preenchida):
/// à espera, só um sublinhado na luz do modo, sem caixa — o versículo segue
/// lendo como texto. Escolhida (palavra tocada ou posta na lacuna): sem
/// pílula, texto em ouro e negrito com sublinhado de ouro. Acerto enche de
/// ouro; erro, de vermelho. Mesmas medidas em todos os estados (o texto não
/// pula ao trocar).
class _VerseChip extends StatelessWidget {
  final _OptState state;
  final Color accent;
  final double size;
  final Widget child;

  const _VerseChip({
    required this.state,
    required this.accent,
    required this.size,
    required this.child,
  });

  // No claro, ouro como texto some no marfim: a escolhida fica com a tinta
  // do verso sobre marca-texto de ouro (ver build).
  static Color inkOf(_OptState state, AppearanceStyle a) => switch (state) {
    _OptState.picked => a.onDark ? AppRoles.action : a.text,
    _OptState.correct => AppRoles.onAction,
    _OptState.wrong => AppColors.textOnDark,
    _OptState.dimmed => a.text.withValues(alpha: 0.38),
    _OptState.idle => a.text,
  };

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final (fill, rim, glow) = switch (state) {
      _OptState.idle => (Colors.transparent, Colors.transparent, null),
      _OptState.picked => (
        a.onDark ? Colors.transparent : AppRoles.action.withValues(alpha: 0.30),
        Colors.transparent,
        null,
      ),
      _OptState.correct => (AppRoles.action, AppRoles.action, AppRoles.action),
      _OptState.wrong => (
        AppRoles.error.withValues(alpha: 0.92),
        AppRoles.error,
        AppRoles.error,
      ),
      _OptState.dimmed => (Colors.transparent, Colors.transparent, null),
    };
    // Sublinhado à espera (luz do modo) e na escolhida (ouro); acerto e
    // erro ficam com a pílula cheia.
    final underline = switch (state) {
      _OptState.idle => accent.withValues(alpha: a.onDark ? 0.75 : 0.8),
      _OptState.picked => a.onDark ? AppRoles.action : AppColors.accentDark,
      _ => Colors.transparent,
    };
    return AnimatedContainer(
      duration: _ActSkin.anim,
      curve: AppMotion.enter,
      margin: EdgeInsets.symmetric(horizontal: 2, vertical: size * 0.08),
      padding: EdgeInsets.fromLTRB(
        size * 0.34,
        size * 0.06,
        size * 0.34,
        size * 0.06,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(size * 0.45),
        border: Border.all(color: rim, width: 1.5),
        boxShadow: glow == null
            ? null
            : [BoxShadow(color: glow.withValues(alpha: 0.42), blurRadius: 14)],
      ),
      // O sublinhado abraça a palavra (não a pílula inteira).
      child: AnimatedContainer(
        duration: _ActSkin.anim,
        curve: AppMotion.enter,
        padding: EdgeInsets.only(bottom: size * 0.06),
        decoration: BoxDecoration(
          border: Border(
            // Largura fixa: trocar de estado não mexe na linha.
            bottom: BorderSide(color: underline, width: 1.8),
          ),
        ),
        child: child,
      ),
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

/// Verde do selo de Verdadeiro: lê no céu escuro e no papel claro.
const _vfTrueTone = Color(0xFF3FB56A);

class _VfSlab extends StatelessWidget {
  final String label;
  final IconData icon;

  /// Cor do selo (verde no Verdadeiro, vermelho no Falso) enquanto a placa
  /// espera ou está escolhida; acerto e erro seguem a tinta da placa.
  final Color tone;
  final _OptState state;
  final Color accent;
  final VoidCallback? onTap;

  const _VfSlab({
    required this.label,
    required this.icon,
    required this.tone,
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
    // Espera: poço tingido e ícone na cor; escolhida: poço cheio na cor.
    final tinted = state == _OptState.idle || state == _OptState.picked;
    final picked = state == _OptState.picked;
    final wellColor = !tinted
        ? (skin.hot ? hotWell : skin.well)
        : picked
        ? tone
        : tone.withValues(alpha: a.onDark ? 0.18 : 0.12);
    final iconColor = !tinted
        ? (skin.hot ? hotMark : skin.wellFg)
        : picked
        ? Colors.white
        : tone;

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
              borderRadius: BorderRadius.circular(_ActSkin.radius),
              color: wellColor,
              border: skin.hot
                  ? null
                  : Border.all(
                      color: tinted ? tone.withValues(alpha: 0.7) : wellBorder,
                      width: 1.6,
                    ),
            ),
            child: Icon(icon, size: 20, color: iconColor),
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

String _optionLetter(int i) => String.fromCharCode(0x41 + i);

/// Selo com a letra da opção: à espera, contorno fino e letra na luz do
/// modo, sem fundo; na seleção, acerto e erro segue a tinta da placa.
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
    final look = Appearance.of(context);
    final skin = _ActSkin.paint(state, accent, look);
    final idle = state == _OptState.idle;
    final compact = _ActSkin.optionSize(context) < 16;
    final ink = look.ink(accent);
    return AnimatedContainer(
      duration: _ActSkin.anim,
      width: compact ? 28 : 34,
      height: compact ? 28 : 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_ActSkin.radius),
        color: idle ? accent.withValues(alpha: 0.10) : skin.well,
        border: Border.all(
          color: idle ? accent.withValues(alpha: 0.45) : skin.wellBorder,
          width: 1.4,
        ),
      ),
      child: Text(
        letter,
        style: AppTypography.title(
          size: compact ? 14 : 16,
          weight: FontWeight.w800,
          color: idle ? ink : skin.wellFg,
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

/// Um selo do Ligar pares (item da esquerda), com a cor dele.
class _SealData {
  final String id;
  final String text;
  final Color ink;

  /// Já carimbado num pergaminho: na bandeja fica só o contorno.
  final bool placed;

  const _SealData({
    required this.id,
    required this.text,
    required this.ink,
    required this.placed,
  });
}

/// Um pergaminho do Ligar pares (frase da direita) e o selo que recebeu.
class _ScrollData {
  final String id;
  final String text;
  final _SealData? seal;
  final _OptState state;
  final String? reference;
  final bool locked;

  const _ScrollData({
    required this.id,
    required this.text,
    required this.seal,
    required this.state,
    this.reference,
    this.locked = false,
  });
}

const _sealPaper = Color(0xFFFFF8EC);
const _sealInkText = Color(0xFF14202E);

/// Ligar pares como selar cartas: os selos (nomes) ficam na bandeja do
/// alto; as frases são pergaminhos espalhados embaixo. Arraste um selo até
/// o pergaminho certo e ele carimba ali. Tocar no selo carimbado o devolve.
/// Tocar num selo e depois num pergaminho também carimba.
class _SealBoard extends StatefulWidget {
  final List<_SealData> seals;
  final List<_ScrollData> scrolls;
  final String? picked;
  final void Function(String sealId, String scrollId)? onSeal;
  final ValueChanged<String>? onUnseal;
  final ValueChanged<String>? onTapSeal;
  final ValueChanged<String>? onTapScroll;
  final bool compact;

  const _SealBoard({
    required this.seals,
    required this.scrolls,
    required this.picked,
    required this.onSeal,
    required this.onUnseal,
    required this.onTapSeal,
    required this.onTapScroll,
    required this.compact,
  });

  @override
  State<_SealBoard> createState() => _SealBoardState();
}

class _SealBoardState extends State<_SealBoard> with TickerProviderStateMixin {
  final _stack = GlobalKey();
  final _trayKeys = <String, GlobalKey>{};
  final _scrollKeys = <String, GlobalKey>{};

  /// Respiro dos pergaminhos e pulso das vagas.
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );

  /// Volta do selo solto fora de um pergaminho.
  late final AnimationController _fly = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );

  String? _dragId;
  Offset _dragPos = Offset.zero;
  Offset _grab = Offset.zero;
  double _tilt = 0;
  String? _hover;

  String? _flyId;
  Offset _flyFrom = Offset.zero;
  Offset _flyTo = Offset.zero;

  /// Contador por pergaminho: muda a chave do carimbo e toca a explosão.
  final _stamps = <String, int>{};

  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AppMotion.reduced(context);
    if (_reduced) {
      _bob.stop();
    } else if (!_bob.isAnimating) {
      _bob.repeat();
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    _fly.dispose();
    super.dispose();
  }

  GlobalKey _trayKey(String id) => _trayKeys.putIfAbsent(id, GlobalKey.new);
  GlobalKey _scrollKey(String id) => _scrollKeys.putIfAbsent(id, GlobalKey.new);

  Rect? _rectOf(GlobalKey? key) {
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    final box = key?.currentContext?.findRenderObject() as RenderBox?;
    if (stack == null || box == null || !box.hasSize || !stack.hasSize) {
      return null;
    }
    final topLeft = stack.globalToLocal(box.localToGlobal(Offset.zero));
    return topLeft & box.size;
  }

  Offset _local(Offset global) {
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    return stack == null ? global : stack.globalToLocal(global);
  }

  String? _scrollAt(Offset p) {
    for (final s in widget.scrolls) {
      if (s.locked) continue;
      final r = _rectOf(_scrollKeys[s.id]);
      if (r != null && r.inflate(10).contains(p)) return s.id;
    }
    return null;
  }

  void _start(String id, DragStartDetails d) {
    if (widget.onSeal == null) return;
    final r = _rectOf(_trayKeys[id]);
    if (r == null) return;
    final p = _local(d.globalPosition);
    setState(() {
      _dragId = id;
      _grab = p - r.topLeft;
      _dragPos = p;
      _tilt = 0;
      _hover = null;
    });
    ActHaptics.light();
  }

  void _update(DragUpdateDetails d) {
    if (_dragId == null) return;
    final p = _local(d.globalPosition);
    final over = _scrollAt(p);
    if (over != _hover && over != null) ActHaptics.tap();
    setState(() {
      _dragPos = p;
      _tilt = (_tilt * 0.75 + d.delta.dx * 0.014).clamp(-0.24, 0.24);
      _hover = over;
    });
  }

  void _end() {
    final id = _dragId;
    if (id == null) return;
    final target = _hover;
    if (target != null) {
      setState(() {
        _dragId = null;
        _hover = null;
        _stamps[target] = (_stamps[target] ?? 0) + 1;
      });
      widget.onSeal?.call(id, target);
      return;
    }
    // Solto no vazio: o selo volta voando para a bandeja.
    final home = _rectOf(_trayKeys[id]);
    setState(() {
      _dragId = null;
      _hover = null;
      if (home != null && !_reduced) {
        _flyId = id;
        _flyFrom = _dragPos - _grab;
        _flyTo = home.topLeft;
      }
    });
    if (_flyId != null) {
      _fly.forward(from: 0).whenComplete(() {
        if (mounted) setState(() => _flyId = null);
      });
    }
  }

  void _tapScroll(String id) {
    final cb = widget.onTapScroll;
    if (cb == null) return;
    if (widget.picked != null) {
      _stamps[id] = (_stamps[id] ?? 0) + 1;
    }
    cb(id);
  }

  _SealData? _seal(String? id) {
    if (id == null) return null;
    for (final s in widget.seals) {
      if (s.id == id) return s;
    }
    return null;
  }

  Widget _trayItem(_SealData s) {
    final away = s.placed || s.id == _dragId || s.id == _flyId;
    final drag = widget.onSeal != null && !s.placed;
    // O detector fica na árvore durante o arrasto (só o desenho troca),
    // senão o gesto morre quando o selo sai da bandeja.
    return GestureDetector(
      key: _trayKey(s.id),
      behavior: HitTestBehavior.opaque,
      onTap: s.placed
          ? (widget.onUnseal == null ? null : () => widget.onUnseal!(s.id))
          : (widget.onTapSeal == null ? null : () => widget.onTapSeal!(s.id)),
      onPanStart: drag ? (d) => _start(s.id, d) : null,
      onPanUpdate: drag ? _update : null,
      onPanEnd: drag ? (_) => _end() : null,
      onPanCancel: drag ? _end : null,
      child: away
          ? _SealGhost(text: s.text, ink: s.ink, compact: widget.compact)
          : TweenAnimationBuilder<double>(
              // Volta para a bandeja com um estalo.
              key: ValueKey('tray-${s.id}-${s.placed}'),
              tween: Tween(begin: _reduced ? 1 : 0.7, end: 1),
              duration: AppMotion.gentle,
              curve: AppMotion.pop,
              builder: (context, v, child) =>
                  Transform.scale(scale: v, child: child),
              child: _SealChip(
                text: s.text,
                ink: s.ink,
                compact: widget.compact,
                lifted: widget.picked == s.id,
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = widget.compact;
    final picking = widget.picked != null || _dragId != null;
    return Stack(
      key: _stack,
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: _ActSkin.gap,
                runSpacing: _ActSkin.gap,
                children: [for (final s in widget.seals) _trayItem(s)],
              ),
            ),
            SizedBox(height: compact ? 16 : 26),
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) => FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: const Alignment(0, -0.35),
                  child: SizedBox(
                    width: c.maxWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < widget.scrolls.length; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              top: i == 0 ? 0 : (compact ? 6 : 10),
                            ),
                            child: _scroll(i, picking),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_dragId != null && _seal(_dragId) != null)
          Positioned(
            left: _dragPos.dx - _grab.dx,
            top: _dragPos.dy - _grab.dy,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: _tilt,
                child: Transform.scale(
                  scale: _hover != null ? 1.04 : 1.14,
                  child: _SealChip(
                    text: _seal(_dragId)!.text,
                    ink: _seal(_dragId)!.ink,
                    compact: compact,
                    lifted: true,
                  ),
                ),
              ),
            ),
          ),
        if (_flyId != null && _seal(_flyId) != null)
          AnimatedBuilder(
            animation: _fly,
            builder: (context, child) {
              final t = AppMotion.pop.transform(_fly.value);
              final at = Offset.lerp(_flyFrom, _flyTo, t)!;
              return Positioned(
                left: at.dx,
                top: at.dy,
                child: IgnorePointer(
                  child: Transform.rotate(angle: _tilt * (1 - t), child: child),
                ),
              );
            },
            child: _SealChip(
              text: _seal(_flyId)!.text,
              ink: _seal(_flyId)!.ink,
              compact: compact,
              lifted: true,
            ),
          ),
      ],
    );
  }

  Widget _scroll(int i, bool picking) {
    final s = widget.scrolls[i];
    // Cada pergaminho meio torto, de um jeito: parece papel solto na mesa.
    const tilts = [-0.022, 0.018, -0.012, 0.026, -0.016];
    const shifts = [-10.0, 12.0, -4.0, 8.0, -12.0];
    final tilt = tilts[i % tilts.length];
    final shift = shifts[i % shifts.length] * (widget.compact ? 0.6 : 1);
    final card = _ScrollCard(
      key: _scrollKey(s.id),
      data: s,
      hover: _hover == s.id,
      inviting: picking && s.seal == null && !s.locked,
      stamp: _stamps[s.id] ?? 0,
      pulse: _bob,
      compact: widget.compact,
      onTap: widget.onTapScroll == null || s.locked
          ? null
          : () => _tapScroll(s.id),
      onTapSeal: widget.onUnseal == null || s.locked || s.seal == null
          ? null
          : () => widget.onUnseal!(s.seal!.id),
    );
    return Padding(
      padding: EdgeInsets.only(
        left: 12 + math.max(0, shift),
        right: 12 + math.max(0, -shift),
      ),
      child: AnimatedBuilder(
        animation: _bob,
        builder: (context, child) {
          final y = _reduced
              ? 0.0
              : math.sin(_bob.value * 2 * math.pi + i * 1.7) * 2.2;
          return Transform.translate(
            offset: Offset(0, y),
            child: Transform.rotate(angle: tilt, child: child),
          );
        },
        child: card,
      ),
    );
  }
}

/// Selo na mão: pílula na cor do par, com a gota de cera à esquerda.
class _SealChip extends StatelessWidget {
  final String text;
  final Color ink;
  final bool compact;
  final bool lifted;

  const _SealChip({
    required this.text,
    required this.ink,
    required this.compact,
    this.lifted = false,
  });

  @override
  Widget build(BuildContext context) {
    final deep = Color.lerp(ink, Colors.black, 0.38)!;
    return AnimatedContainer(
      duration: _ActSkin.anim,
      curve: AppMotion.enter,
      transform: Matrix4.translationValues(0, lifted ? -4 : 0, 0),
      padding: EdgeInsets.fromLTRB(6, 6, compact ? 12 : 14, 6),
      decoration: BoxDecoration(
        color: ink,
        borderRadius: BorderRadius.circular(_ActSkin.radius),
        border: Border.all(
          color: lifted ? Colors.white.withValues(alpha: 0.9) : deep,
          width: lifted ? 2.5 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: deep,
            offset: Offset(0, lifted ? 6 : 3),
            blurRadius: 0,
          ),
          if (lifted)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              offset: const Offset(0, 14),
              blurRadius: 18,
            ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Gota de cera: o "carimbo" do selo.
          Container(
            width: compact ? 22 : 26,
            height: compact ? 22 : 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: deep,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: Icon(
              Icons.approval_rounded,
              size: compact ? 12 : 14,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.title(
                size: _ActSkin.optionSize(context) - (compact ? 2 : 1),
                height: 1.1,
                color: _sealInkText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lugar vazio do selo na bandeja: o contorno do que saiu.
class _SealGhost extends StatelessWidget {
  final String text;
  final Color ink;
  final bool compact;

  const _SealGhost({
    required this.text,
    required this.ink,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedPillPainter(color: ink.withValues(alpha: 0.45)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(6, 6, compact ? 12 : 14, 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: compact ? 22 : 26, height: compact ? 22 : 26),
            const SizedBox(width: 8),
            // RichText guarda a largura sem repetir o texto na árvore.
            RichText(
              maxLines: 2,
              text: TextSpan(
                text: text,
                style: AppTypography.title(
                  size: _ActSkin.optionSize(context) - (compact ? 2 : 1),
                  height: 1.1,
                  color: Colors.transparent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pergaminho com a frase. Vazio, mostra a vaga do selo no canto; com selo,
/// o selo fica carimbado ali, meio para fora do papel.
class _ScrollCard extends StatelessWidget {
  final _ScrollData data;
  final bool hover;
  final bool inviting;
  final int stamp;
  final Animation<double> pulse;
  final bool compact;
  final VoidCallback? onTap;
  final VoidCallback? onTapSeal;

  const _ScrollCard({
    super.key,
    required this.data,
    required this.hover,
    required this.inviting,
    required this.stamp,
    required this.pulse,
    required this.compact,
    this.onTap,
    this.onTapSeal,
  });

  @override
  Widget build(BuildContext context) {
    final state = data.state;
    final right = state == _OptState.correct;
    final wrong = state == _OptState.wrong;
    final rim = right
        ? AppRoles.action
        : wrong
        ? AppRoles.error
        : hover
        ? AppRoles.action
        : const Color(0xFFD9C7A6);
    final fill = wrong
        ? Color.lerp(_sealPaper, AppRoles.error, 0.16)!
        : right
        ? Color.lerp(_sealPaper, AppRoles.action, 0.22)!
        : _sealPaper;
    final seal = data.seal;
    final size = _ActSkin.optionSize(context) - (compact ? 2 : 1);

    final paper = AnimatedScale(
      scale: hover ? 1.04 : 1,
      duration: _ActSkin.anim,
      curve: AppMotion.pop,
      child: AnimatedContainer(
        duration: _ActSkin.anim,
        curve: AppMotion.enter,
        constraints: BoxConstraints(minHeight: compact ? 50 : 60),
        // Alto o bastante para o selo carimbado não cobrir a frase.
        padding: EdgeInsets.fromLTRB(16, compact ? 28 : 26, 14, 12),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(_ActSkin.radius),
          border: Border.all(
            color: rim,
            width: right || wrong || hover ? 3 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8A6A3A).withValues(alpha: 0.55),
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: (hover || right ? AppRoles.action : Colors.black)
                  .withValues(alpha: hover || right ? 0.35 : 0.22),
              blurRadius: hover || right ? 22 : 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.text,
                    style: AppTypography.body(
                      size: size + 1,
                      height: 1.25,
                      weight: FontWeight.w800,
                      color: _sealInkText,
                    ),
                  ),
                  if (data.reference != null && !compact) ...[
                    const SizedBox(height: 4),
                    Text(
                      data.reference!,
                      style: AppTypography.label(
                        size: 10,
                        letterSpacing: 0.6,
                        color: AppColors.sandDeep,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (data.locked || right) ...[
              const SizedBox(width: 6),
              Icon(
                data.locked ? Icons.lock_rounded : Icons.check_circle_rounded,
                size: 18,
                color: data.locked ? AppColors.sandDeep : AppColors.sandDeep,
              ),
            ],
          ],
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ActShake(
        active: wrong,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Folga no alto para o selo caber dentro da área de toque.
            Padding(
              padding: EdgeInsets.only(top: compact ? 14 : 16),
              child: paper,
            ),
            Positioned(
              left: 10,
              top: 0,
              child: seal == null
                  ? _SealSlot(
                      hover: hover,
                      inviting: inviting,
                      pulse: pulse,
                      compact: compact,
                    )
                  : GestureDetector(
                      onTap: onTapSeal,
                      child: _Stamped(
                        key: ValueKey('stamp-${seal.id}-$stamp'),
                        child: Transform.rotate(
                          angle: -0.07,
                          child: _SealChip(
                            text: seal.text,
                            ink: seal.ink,
                            compact: true,
                          ),
                        ),
                      ),
                    ),
            ),
            if (seal != null && stamp > 0)
              Positioned(
                left: -20,
                top: -34,
                width: 100,
                height: 70,
                child: IgnorePointer(
                  child: _SealBurst(
                    key: ValueKey('burst-${seal.id}-$stamp'),
                    color: seal.ink,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Vaga do selo no canto do pergaminho. Pulsa em ouro quando há um selo
/// na mão; acende cheia quando o selo está por cima.
class _SealSlot extends StatelessWidget {
  final bool hover;
  final bool inviting;
  final Animation<double> pulse;
  final bool compact;

  const _SealSlot({
    required this.hover,
    required this.inviting,
    required this.pulse,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final box = SizedBox(width: compact ? 64 : 76, height: compact ? 28 : 32);
    if (!inviting && !hover) {
      return CustomPaint(
        painter: _DashedPillPainter(color: const Color(0xFFB79A6A)),
        child: box,
      );
    }
    return AnimatedBuilder(
      animation: pulse,
      builder: (context, child) {
        final glow = hover
            ? 1.0
            : 0.55 + 0.45 * (0.5 + 0.5 * math.sin(pulse.value * 4 * math.pi));
        return Opacity(opacity: glow, child: child);
      },
      child: CustomPaint(
        painter: _DashedPillPainter(color: AppRoles.action),
        child: box,
      ),
    );
  }
}

/// Carimbo: o selo desce grande e assenta com um quique.
class _Stamped extends StatelessWidget {
  final Widget child;

  const _Stamped({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      builder: (context, t, child) {
        // 1.6 → 0.92 → 1: desce, amassa e assenta.
        final s = t < 0.55
            ? 1.6 - 0.68 * Curves.easeIn.transform(t / 0.55)
            : 0.92 + 0.08 * Curves.easeOutBack.transform((t - 0.55) / 0.45);
        return Opacity(
          opacity: (t * 3).clamp(0, 1),
          child: Transform.scale(scale: s, child: child),
        );
      },
      child: child,
    );
  }
}

/// Faíscas e anel na cor do selo, uma vez, quando ele carimba.
class _SealBurst extends StatefulWidget {
  final Color color;

  const _SealBurst({super.key, required this.color});

  @override
  State<_SealBurst> createState() => _SealBurstState();
}

class _SealBurstState extends State<_SealBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 640),
  );

  @override
  void initState() {
    super.initState();
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => CustomPaint(
        painter: _SealBurstPainter(t: _c.value, color: widget.color),
      ),
    );
  }
}

class _SealBurstPainter extends CustomPainter {
  final double t;
  final Color color;

  const _SealBurstPainter({required this.t, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    // A faísca nasce depois que o selo assenta (meio da animação).
    final k = ((t - 0.35) / 0.65).clamp(0.0, 1.0);
    if (k <= 0) return;
    final c = Offset(size.width * 0.5, size.height * 0.62);
    final ease = Curves.easeOutCubic.transform(k);
    final fade = 1 - k;
    canvas.drawCircle(
      c,
      10 + 34 * ease,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * fade
        ..color = color.withValues(alpha: 0.8 * fade),
    );
    final dot = Paint()..color = color.withValues(alpha: fade);
    final gold = Paint()..color = AppRoles.action.withValues(alpha: fade);
    for (var i = 0; i < 12; i++) {
      final a = i / 12 * 2 * math.pi + 0.3;
      final r = 12 + 40 * ease * (i.isEven ? 1 : 0.75);
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a) * 0.8) * r,
        (i.isEven ? 3.2 : 2.4) * fade + 0.4,
        i % 3 == 0 ? gold : dot,
      );
    }
  }

  @override
  bool shouldRepaint(_SealBurstPainter old) => old.t != t;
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
          const SizedBox(width: 10),
          _OrderGrip(state: state, accent: accent, locked: locked),
        ],
      ),
    );
  }
}

/// Alça de arrastar: só os pontos, na luz do modo à espera (sem selo em
/// volta); depois de verificar, segue a tinta da placa.
class _OrderGrip extends StatelessWidget {
  final _OptState state;
  final Color accent;
  final bool locked;

  const _OrderGrip({
    required this.state,
    required this.accent,
    required this.locked,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final skin = _ActSkin.paint(state, accent, a);
    final idle = state == _OptState.idle;
    final compact = _ActSkin.optionSize(context) < 16;
    final size = compact ? 28.0 : 34.0;
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: TweenAnimationBuilder<Color?>(
          duration: _ActSkin.anim,
          tween: ColorTween(
            end: idle
                ? a.ink(accent)
                : skin.wellFg.withValues(alpha: locked ? 0.7 : 1),
          ),
          builder: (context, color, _) => Icon(
            Icons.drag_indicator_rounded,
            size: compact ? 22 : 26,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// Traço de marca-texto atrás da palavra: levemente inclinado, pontas
/// irregulares, pintado até [progress]. [dots]: pontilhado de "tocável".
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

  /// Resposta errada: o rim do palco fica vermelho (o acerto fica ouro).
  final bool missed;

  const _StageArt({
    required this.path,
    this.missed = false,
    required super.child,
  });

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StageArt>()?.path;

  static bool missedOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StageArt>()?.missed ?? false;

  @override
  bool updateShouldNotify(_StageArt old) =>
      old.path != path || old.missed != missed;
}
