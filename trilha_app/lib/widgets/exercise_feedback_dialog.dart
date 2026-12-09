import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auto_advance_prefs.dart';

import '../l10n/app_language.dart';
import '../models/question_report.dart';
import '../models/trail.dart';
import '../services/bible_service.dart';
import '../services/session_composer.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/guest_gate.dart';
import 'act_feel.dart';
import 'cinematic_icon.dart';
import 'cloud_mascot.dart';
import 'evidence_verse.dart';
import 'immersive_background.dart';
import 'question_report_sheet.dart';
import 'anan_speech.dart';
import 'auto_advance_sheet.dart';
import 'ui_primitives.dart';

/// Veredito do ato — painel na base, mesmo para acerto e erro.
/// O palco segue visível acima: o aluno vê o versículo enquanto lê o porquê.
class ExerciseFeedbackDialog extends StatefulWidget {
  final Exercise exercise;
  final String selected;
  final bool isCorrect;
  final bool isLast;
  final Color accent;
  final bool outOfLamps;
  final VoidCallback onContinue;

  /// Deixar a pergunta para o fim da cena (com [willRequeue]).
  final VoidCallback? onSkip;

  /// Abre o texto da cena por cima — reler antes de tentar de novo.
  final VoidCallback? onReadPassage;
  final String missionSlug;
  final String? trailSlug;
  final String? difficulty;
  final bool practiceMode;

  /// Acertos seguidos — a partir de 2 aparece no título.
  final int combo;

  /// Passos que este acerto rendeu (aparecem no lugar do ×combo).
  final int stepsSoFar;

  /// Passos da cena até aqui, já com este acerto (aparecem pequenos no selo).
  final int sceneSteps;

  /// Acerto de primeira: o ×N da bônus depois dele (null = não mostra).
  final int? bonusMultiplier;

  /// Erro que revela a resposta certa e o trecho que a prova.
  final bool revealAnswer;

  /// 2º erro: o aluno escolhe tentar de novo ou pular para o fim da cena.
  final bool willRequeue;

  /// Outro mascote no lugar do Anan (o Esh na Fornalha).
  final Widget? mascot;

  /// Tom de outro lugar (a brasa da Fornalha): painel em carvão, contorno,
  /// versículo e check no fogo. Nulo = o painel de sempre.
  final Color? tone;

  const ExerciseFeedbackDialog({
    super.key,
    required this.exercise,
    required this.selected,
    required this.isCorrect,
    required this.isLast,
    required this.accent,
    required this.onContinue,
    this.onSkip,
    this.onReadPassage,
    required this.missionSlug,
    this.outOfLamps = false,
    this.trailSlug,
    this.difficulty,
    this.practiceMode = false,
    this.combo = 0,
    this.stepsSoFar = 0,
    this.sceneSteps = 0,
    this.bonusMultiplier,
    this.revealAnswer = false,
    this.willRequeue = false,
    this.mascot,
    this.tone,
  });

  @override
  State<ExerciseFeedbackDialog> createState() => _ExerciseFeedbackDialogState();
}

class _ExerciseFeedbackDialogState extends State<ExerciseFeedbackDialog>
    with TickerProviderStateMixin {
  /// Carvão do painel quando há [ExerciseFeedbackDialog.tone].
  static const _coal = Color(0xFF140A06);

  String? _verseText;

  late final AnimationController _enter;

  /// Acerto avança sozinho: um cronômetro no canto do botão conta e, no
  /// fim, segue. A pessoa desliga no check abaixo do botão (fica salvo).
  late final AnimationController _auto;

  /// Ligado/desligado e duração vêm de [AutoAdvancePrefs] (Configurações).
  bool? get _autoPref => AutoAdvancePrefs.instance.loaded
      ? AutoAdvancePrefs.instance.enabled
      : null;
  bool _advanced = false;

  /// Tocou no painel: a pessoa quer ler com calma, a contagem para de vez.
  bool _held = false;

  /// O painel tem contagem (acerto com vidas) — mostra o check.
  bool get _autoApplies => widget.isCorrect && !widget.outOfLamps;

  bool get _autoEnabled => _autoApplies && (_autoPref ?? true) && !_held;
  late final Animation<double> _scrim;
  late final Animation<double> _lift;

  static final _verdictPrefix = RegExp(
    r'^(certo|correto|isso|sim|errado|não|nao|quase)\s*[:.!—–-]\s*',
    caseSensitive: false,
  );

  /// Tentar de novo e pular não mostram versículo nem porquê: o palco já
  /// está na tela, e o porquê entregaria a resposta. No acerto, o versículo
  /// volta só quando o banco diz qual trecho provou (V3).
  bool get _needsEvidence => _reveal || widget.outOfLamps || _spanOnCorrect;

  bool get _spanOnCorrect =>
      widget.isCorrect &&
      !widget.exercise.type.isRevealOnly &&
      (widget.exercise.evidenceSpan ?? '').trim().isNotEmpty;

  bool get _holdsAnswer => !widget.isCorrect && !_reveal && !widget.outOfLamps;

  bool get _reveal => !widget.isCorrect && widget.revealAnswer;

  String get _span => _reveal || _spanOnCorrect
      ? (widget.exercise.evidenceSpan ?? '').trim()
      : '';

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(vsync: this, duration: AppMotion.slow)
      ..forward();
    _auto =
        AnimationController(
          vsync: this,
          duration: AutoAdvancePrefs.instance.duration,
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) _advance();
        });
    _enter.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) _maybeStartAuto();
    });
    if (_autoPref == null) _loadAutoPref();
    _scrim = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0, 0.45, curve: AppMotion.enter),
    );
    _lift = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.08, 0.85, curve: AppMotion.enter),
    );
    if (_needsEvidence) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadVerse();
      });
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    _auto.dispose();
    super.dispose();
  }

  Future<void> _loadAutoPref() async {
    await AutoAdvancePrefs.instance.load();
    if (!mounted) return;
    _auto.duration = AutoAdvancePrefs.instance.duration;
    setState(() {});
    if (_enter.isCompleted) _maybeStartAuto();
  }

  void _maybeStartAuto() {
    if (!mounted || _advanced || _autoPref == null) return;
    if (_autoEnabled && !_auto.isAnimating) _auto.forward();
  }

  Future<void> _setAutoPref(bool on) async {
    if (on) {
      // Ligar abre a folha (tempo + prévia); a contagem só começa, do zero
      // e com o tempo escolhido, quando a folha fecha.
      _auto.stop();
      _auto.value = 0;
      await AutoAdvancePrefs.instance.setEnabled(true);
      if (!mounted) return;
      setState(() => _held = true);
      await showAutoAdvanceSheet(context);
      if (!mounted || _advanced) return;
      _auto.duration = AutoAdvancePrefs.instance.duration;
      setState(() => _held = false);
      _auto.forward(from: 0);
      return;
    }
    setState(() => _held = false);
    {
      _auto.stop();
      _auto.value = 0;
    }
    await AutoAdvancePrefs.instance.setEnabled(on);
    if (mounted) setState(() {});
  }

  void _hold() {
    if (_held || !_autoEnabled) return;
    _auto.stop();
    setState(() => _held = true);
  }

  /// Um avanço só — pelo toque ou pelo fim da contagem.
  void _advance() {
    if (_advanced || !mounted) return;
    _advanced = true;
    _auto.stop();
    widget.onContinue();
  }

  void _skip() {
    if (_advanced || !mounted) return;
    _advanced = true;
    _auto.stop();
    (widget.onSkip ?? widget.onContinue)();
  }

  String _compactFeedback(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return t;
    final stripped = t.replaceFirst(_verdictPrefix, '');
    if (stripped.isEmpty || stripped == t) return t;
    return stripped[0].toUpperCase() + stripped.substring(1);
  }

  Future<void> _loadVerse() async {
    final existing = (widget.exercise.passageText ?? '').trim();
    final hint = [
      if (_span.isNotEmpty) _span,
      widget.exercise.prompt,
      widget.exercise.displayCue,
      widget.selected,
    ].whereType<String>().join(' ');
    if (existing.isNotEmpty) {
      setState(
        () => _verseText = SessionComposer.clipFeedbackPassage(
          existing,
          hint: hint,
          maxWords: _span.isNotEmpty ? 32 : 24,
        ),
      );
      return;
    }
    final ref = (widget.exercise.reference ?? '').trim();
    if (ref.isEmpty) return;
    final full = await BibleService.instance.passageText(
      ref,
      translationId: BibleService.palcoTranslationId,
    );
    if (!mounted || full == null || full.trim().isEmpty) return;
    setState(
      () => _verseText = SessionComposer.clipFeedbackPassage(
        full.trim(),
        hint: hint,
        maxWords: _span.isNotEmpty ? 32 : 24,
      ),
    );
  }

  Future<void> _report() async {
    // Quem vai relatar precisa de tempo: a contagem para.
    _auto.stop();
    final exercise = widget.exercise;
    String? optText(String id) {
      for (final o in exercise.options) {
        if (o.id == id) return o.text;
      }
      return null;
    }

    final ok = await showQuestionReportSheet(
      context,
      buildDraft: (category, comment) => QuestionReportDraft(
        questionId: exercise.id,
        questionText: exercise.prompt,
        verseRef: exercise.reference,
        selectedOptionId: widget.selected,
        selectedOptionText: optText(widget.selected),
        correctOptionId: exercise.correctAnswer,
        correctOptionText: optText(exercise.correctAnswer),
        userWasCorrect: widget.isCorrect,
        missionSlug: widget.missionSlug,
        trailSlug: widget.trailSlug,
        difficulty: widget.difficulty,
        practiceMode: widget.practiceMode,
        category: category,
        comment: comment,
      ),
    );
    if (!mounted || !ok) return;
    showAppToastFor(context, message: context.l10n.feedbackReportSent);
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final isCorrect = widget.isCorrect;
    final accent = widget.accent;
    final outOfLamps = widget.outOfLamps;
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final rawFeedback = _holdsAnswer
        ? (widget.willRequeue
              ? l10n.feedbackRequeueHint
              : exercise.textHint ?? l10n.feedbackRereadHint)
        : _compactFeedback(
            exercise.feedbackFor(widget.selected, correct: isCorrect),
          );
    // Erro que já revela a resposta não tem nova tentativa: sem porquê
    // próprio no banco, o balão fica só com o título.
    final feedback = _reveal && rawFeedback == l10n.feedbackTryAgain
        ? ''
        : rawFeedback;
    final cheers = [
      l10n.feedbackCheer1,
      l10n.feedbackCheer2,
      l10n.feedbackCheer3,
      l10n.feedbackCheer4,
    ];
    final combo = widget.combo;
    final cheer = cheers[(combo - 1).clamp(0, cheers.length - 1)];
    final reveal = _reveal;
    final answer = reveal ? (exercise.revealText ?? '').trim() : '';
    final title = outOfLamps
        ? l10n.feedbackOutOfLamps
        : isCorrect
        ? cheer
        : reveal
        ? l10n.feedbackSeeText
        : widget.willRequeue
        ? l10n.feedbackNotYet
        : l10n.feedbackAlmost;
    final cta = outOfLamps
        ? l10n.feedbackEndPartial
        : isCorrect
        ? l10n.commonContinue
        : reveal
        ? l10n.commonContinue
        : l10n.commonTryAgain;
    final canSkip = widget.willRequeue && !outOfLamps && !isCorrect;
    final face = outOfLamps
        ? CloudFace.triste
        : isCorrect
        ? CloudFace.sucesso
        : CloudFace.erro;
    final verse = (_verseText ?? '').trim();
    final ref = (exercise.reference ?? '').trim();
    final showVerse = _needsEvidence && verse.isNotEmpty;
    final tone = widget.tone;
    final presence = tone ?? AppRoles.presence;

    return AnimatedBuilder(
      animation: _enter,
      builder: (context, child) {
        return Stack(
          fit: StackFit.expand,
          children: [
            ModalBarrier(
              dismissible: false,
              color: AppColors.scrim.withValues(
                alpha: AppColors.scrim.a * 0.55 * _scrim.value,
              ),
            ),
            child!,
          ],
        );
      },
      child: SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedBuilder(
            animation: _enter,
            builder: (context, child) {
              return Opacity(
                opacity: _scrim.value,
                child: Transform.translate(
                  offset: Offset(0, (1 - _lift.value) * 80),
                  child: child,
                ),
              );
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: RepaintBoundary(
                child: Material(
                  color: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.sm,
                      0,
                      AppSpace.sm,
                      AppSpace.sm,
                    ),
                    child: Listener(
                      onPointerDown: (_) => _hold(),
                      child: GlassCard(
                        radius: AppMetrics.heroRadius,
                        elevated: true,
                        color: tone == null
                            ? null
                            : Color.lerp(_coal, tone, 0.08),
                        borderColor: tone?.withValues(alpha: 0.45),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        child: Stack(
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const SizedBox(height: 8),
                                Center(
                                  child: SizedBox(
                                    width: 96,
                                    height: 96,
                                    child: _VerdictMark(
                                      enter: _enter,
                                      child:
                                          widget.mascot ??
                                          CloudMascot(face: face, size: 96),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpace.sm),
                                // O veredito e o porquê saem da boca do Anan.
                                AnanSpeechBubble(
                                  rimColor: tone,
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    16,
                                    20,
                                    18,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        title,
                                        textAlign: TextAlign.center,
                                        style: AppTypography.display(
                                          size: combo >= 3 ? 32 : 28,
                                          height: 1.1,
                                          color: AnanSpeechBubble.ink,
                                        ),
                                      ),
                                      if (feedback.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          feedback,
                                          textAlign: TextAlign.center,
                                          style: AppTypography.body(
                                            size: 18,
                                            height: 1.45,
                                            color: AnanSpeechBubble.ink,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                // Passos ficam fora do balão: o Anan só explica.
                                if (isCorrect &&
                                    !outOfLamps &&
                                    widget.stepsSoFar > 0) ...[
                                  const SizedBox(height: 14),
                                  Center(
                                    child: StepsBurst(
                                      steps: widget.stepsSoFar,
                                      big: combo >= 3,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  BonusRow(
                                    bonus: switch (widget.bonusMultiplier) {
                                      final m? =>
                                        l10n.lessonBonusMultiplierHint(m),
                                      null => null,
                                    },
                                    sceneTotal:
                                        widget.sceneSteps > widget.stepsSoFar
                                        ? l10n.lessonStepsSceneTotal(
                                            widget.sceneSteps,
                                          )
                                        : null,
                                  ),
                                ],
                                if (_holdsAnswer &&
                                    widget.onReadPassage != null) ...[
                                  const SizedBox(height: 4),
                                  Center(
                                    child: TextCta(
                                      label: l10n.feedbackReadPassage,
                                      leading: CinematicGlyph.book,
                                      color: accent,
                                      onTap: widget.onReadPassage,
                                    ),
                                  ),
                                ],
                                if (answer.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  _AnswerReveal(answer: answer, accent: accent),
                                ],
                                if (showVerse) ...[
                                  const SizedBox(height: 16),
                                  EvidenceVerse(
                                    reference: ref,
                                    verse: verse,
                                    accent: presence,
                                    highlight: _span,
                                    highlightColor: presence,
                                    verseSize: 19,
                                  ),
                                ],
                                const SizedBox(height: 16),
                                Stack(
                                  alignment: Alignment.centerRight,
                                  children: [
                                    CopperCta(
                                      label: cta,
                                      onTap: _advance,
                                      trailing: _autoEnabled
                                          ? null
                                          : isCorrect || reveal
                                          ? CinematicGlyph.forward
                                          : CinematicGlyph.refresh,
                                      showArrow: false,
                                    ),
                                    if (_autoEnabled)
                                      Positioned(
                                        right: 14,
                                        child: IgnorePointer(
                                          child: AnimatedBuilder(
                                            animation: _auto,
                                            builder: (context, _) =>
                                                AutoAdvanceRing(
                                                  progress: _auto.value,
                                                  total: _auto.duration!,
                                                ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                if (_autoApplies && _autoPref != null) ...[
                                  const SizedBox(height: 6),
                                  _AutoAdvanceToggle(
                                    value: _autoPref!,
                                    label: l10n.feedbackAutoAdvance,
                                    accent: presence,
                                    onChanged: _setAutoPref,
                                  ),
                                ],
                                if (canSkip) ...[
                                  const SizedBox(height: 8),
                                  GhostCta(
                                    label: l10n.feedbackSkipToEnd,
                                    expanded: true,
                                    matchCopper: true,
                                    onTap: _skip,
                                  ),
                                ],
                              ],
                            ),
                            // Relato vai para a nuvem: no meio da 1ª cena
                            // o visitante não é tirado dela para logar.
                            if (!GuestGate.isGuest(context))
                              Positioned(
                                top: -2,
                                right: -6,
                                child: Tooltip(
                                  message: l10n.feedbackReportTooltip,
                                  child: Material(
                                    color: a.insetFill,
                                    shape: StadiumBorder(
                                      side: BorderSide(color: a.insetBorder),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: _report,
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          10,
                                          6,
                                          12,
                                          6,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            CinematicIcon(
                                              glyph: CinematicGlyph.alert,
                                              size: 16,
                                              accent: AppColors.ember,
                                              framed: false,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              l10n.feedbackReportLabel,
                                              style: TextStyle(
                                                color: a.textSecondary,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cronômetro no canto do botão: anel que esvazia e os segundos que faltam.
/// Público: a prévia dos ajustes usa o mesmo anel.
class AutoAdvanceRing extends StatelessWidget {
  final double progress;
  final Duration total;

  const AutoAdvanceRing({
    super.key,
    required this.progress,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    const ink = AppColors.inkOnAccent;
    final left = (total.inMilliseconds * (1 - progress) / 1000).ceil();
    return SizedBox(
      width: 30,
      height: 30,
      child: CustomPaint(
        painter: _RingPainter(remaining: 1 - progress, color: ink),
        child: Center(
          child: Text(
            '$left',
            style: AppTypography.body(
              size: 13,
              weight: FontWeight.w800,
              color: ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double remaining;
  final Color color;

  _RingPainter({required this.remaining, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 2.5;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = color.withValues(alpha: 0.18),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * remaining,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.remaining != remaining || old.color != color;
}

/// Check abaixo do botão: liga/desliga o avanço automático (salvo).
class _AutoAdvanceToggle extends StatelessWidget {
  final bool value;
  final String label;
  final Color accent;
  final ValueChanged<bool> onChanged;

  const _AutoAdvanceToggle({
    required this.value,
    required this.label,
    required this.accent,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Center(
      child: Semantics(
        checked: value,
        button: true,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: Checkbox(
                    value: value,
                    onChanged: (v) => onChanged(v ?? false),
                    activeColor: accent,
                    side: BorderSide(color: a.textFaint, width: 1.5),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const SizedBox(width: 8),
                ExcludeSemantics(
                  child: Text(
                    label,
                    style: AppTypography.body(size: 14, color: a.textSecondary),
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

class _VerdictMark extends StatelessWidget {
  final Widget child;
  final Animation<double> enter;

  const _VerdictMark({required this.child, required this.enter});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: enter,
      builder: (context, child) {
        final appear = AppMotion.pop.transform(
          const Interval(0.18, 1).transform(enter.value).clamp(0.0, 1.0),
        );
        return Transform.scale(
          scale: 0.72 + 0.28 * appear.clamp(0.0, 1.0),
          child: child,
        );
      },
      child: child,
    );
  }
}

/// Resposta certa revelada no segundo erro.
class _AnswerReveal extends StatelessWidget {
  final String answer;
  final Color accent;

  const _AnswerReveal({required this.answer, required this.accent});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return InsetPanel(
      borderColor: accent.withValues(alpha: 0.4),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.feedbackAnswer,
              style: AppTypography.label(
                size: 11,
                letterSpacing: 1.2,
                color: accent,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              answer,
              style: AppTypography.body(
                size: 15,
                weight: FontWeight.w700,
                height: 1.4,
                color: a.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Selo dourado dos passos ganhos: pula, conta de 0 até N e solta um
/// brilho. Amarelo = recompensa.
class StepsBurst extends StatefulWidget {
  const StepsBurst({super.key, required this.steps, this.big = false});

  final int steps;
  final bool big;

  @override
  State<StepsBurst> createState() => StepsBurstState();
}

class StepsBurstState extends State<StepsBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _c.value = 1;
      } else {
        _c.forward();
        HapticFeedback.lightImpact();
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pop = CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 0.45, curve: Curves.elasticOut),
    );
    final count = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.05, 0.6, curve: Curves.easeOutCubic),
    );
    final shine = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.45, 1, curve: Curves.easeInOut),
    );
    final size = widget.big ? 30.0 : 26.0;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final n = (widget.steps * count.value).round();
        final glow = math.sin(shine.value * math.pi);
        return Transform.scale(
          scale: 0.4 + 0.6 * pop.value,
          child: Opacity(
            opacity: (_c.value * 4).clamp(0.0, 1.0),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 20, 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD66B), AppRoles.reward],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppRoles.reward.withValues(
                      alpha: 0.35 + 0.35 * glow,
                    ),
                    blurRadius: 10 + 14 * glow,
                    spreadRadius: 1 + 2 * glow,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.rotate(
                    angle: (1 - pop.value) * -0.6,
                    child: Icon(
                      Icons.auto_awesome,
                      size: size * 0.8,
                      color: AppRoles.onReward,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.lessonStepsSoFar(n),
                    style:
                        AppTypography.display(
                          size: size,
                          height: 1.05,
                          color: AppRoles.onReward,
                        ).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Bônus de sequência e total da cena, comemorados abaixo do selo.
class BonusRow extends StatelessWidget {
  const BonusRow({super.key, this.bonus, this.sceneTotal});

  final String? bonus;
  final String? sceneTotal;

  static const _gold = Color(0xFFF2B544);

  @override
  Widget build(BuildContext context) {
    if (bonus == null && sceneTotal == null) return const SizedBox.shrink();
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.7 + 0.3 * t, child: child),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 6,
        children: [
          if (bonus case final b?)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF3A2C12),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _gold, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: _gold.withValues(alpha: 0.35),
                    blurRadius: 14,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(b, style: AppTypography.display(size: 17, color: _gold)),
                ],
              ),
            ),
          if (sceneTotal case final t?)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF262C3A),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                t,
                style: AppTypography.display(
                  size: 15,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Placar do acerto no meio da tela: passos ganhos, bônus e total da cena.
/// Ocupa o lugar do brilho de impacto antes do painel abrir.
class StepsImpact extends StatelessWidget {
  const StepsImpact({
    super.key,
    required this.steps,
    this.bonus,
    this.sceneTotal,
    this.big = false,
    this.combo = 0,
  });

  final int steps;
  final String? bonus;
  final String? sceneTotal;
  final bool big;

  /// Acertos seguidos: a partir de 3 o placar mostra a chama da série.
  final int combo;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 220),
        builder: (context, t, child) => ColoredBox(
          color: Colors.black.withValues(alpha: 0.72 * t),
          child: child,
        ),
        child: Align(
          alignment: const Alignment(0, -0.1),
          child: _ImpactEntrance(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              decoration: BoxDecoration(
                color: const Color(0xFF151A26),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: AppRoles.reward.withValues(alpha: 0.55),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppRoles.reward.withValues(alpha: 0.25),
                    blurRadius: 32,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StepsBurst(steps: steps, big: true),
                  if (combo >= 3) ...[
                    const SizedBox(height: 10),
                    _ComboLine(combo: combo),
                  ],
                  const SizedBox(height: 14),
                  BonusRow(bonus: bonus, sceneTotal: sceneTotal),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Placar entra com quique e um anel de faíscas atrás.
class _ImpactEntrance extends StatelessWidget {
  final Widget child;

  const _ImpactEntrance({required this.child});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        const Positioned.fill(
          child: ActSparkBurst(active: true, color: AppRoles.reward),
        ),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: AppMotion.gentle,
          curve: AppMotion.pop,
          child: child,
          builder: (context, t, child) =>
              Transform.scale(scale: 0.72 + 0.28 * t, child: child),
        ),
      ],
    );
  }
}

/// "5 seguidos" com a chama, no tom da série (sequência → recompensa).
class _ComboLine extends StatelessWidget {
  final int combo;

  const _ComboLine({required this.combo});

  @override
  Widget build(BuildContext context) {
    final tone = combo >= 5 ? AppRoles.reward : AppRoles.streak;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CinematicIcon(
          glyph: CinematicGlyph.flame,
          size: 18,
          accent: tone,
          glowing: false,
          framed: false,
        ),
        const SizedBox(width: 4),
        Text(
          context.l10n.lessonComboLine(combo),
          style: AppTypography.title(
            size: 14,
            weight: FontWeight.w900,
            color: tone,
          ),
        ),
      ],
    );
  }
}
