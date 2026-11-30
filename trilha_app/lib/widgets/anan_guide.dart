import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import '../l10n/app_language.dart';
import '../theme/app_theme.dart';
import 'anan_speech.dart';

/// Uma fala do guia: o Anan aponta para [target] (aceso no meio da tela
/// escura) e diz [text]. Sem alvo montado, a fala aparece sem recorte.
class AnanGuideStep {
  /// Nome curto para analytics (ex.: `stage`, `lamps`).
  final String id;
  final String text;
  final GlobalKey? target;

  /// O toque na área acesa chega no elemento de verdade (virar o palco,
  /// abrir Estudar, ouvir, começar) e a fala fica. Sem isso, o toque ali só
  /// avança, como em qualquer lugar.
  final bool live;

  const AnanGuideStep({
    required this.id,
    required this.text,
    this.target,
    this.live = false,
  });
}

enum AnanGuideEnd { done, skipped }

/// Guia do Anan como camada da própria tela (último filho do Stack): escurece
/// tudo, acende o alvo de cada fala e avança com um toque fora dele.
///
/// Um Anan só: a fala senta exatamente sobre o balão do Anan da tela
/// ([bubble]); nas falas sobre ele, o alvo é o próprio Anan ([speaker]),
/// aceso como qualquer outro. Por ser camada (não rota), o
/// toque no alvo [AnanGuideStep.live] atravessa e chega no elemento real —
/// e as folhas que ele abrir vêm por cima do guia.
class AnanGuide extends StatefulWidget {
  final List<AnanGuideStep> steps;
  final GlobalKey? speaker;
  final GlobalKey? bubble;
  final ValueChanged<int>? onStep;
  final ValueChanged<AnanGuideEnd> onEnd;

  const AnanGuide({
    super.key,
    required this.steps,
    required this.onEnd,
    this.speaker,
    this.bubble,
    this.onStep,
  });

  @override
  State<AnanGuide> createState() => _AnanGuideState();
}

class _AnanGuideState extends State<AnanGuide>
    with SingleTickerProviderStateMixin {
  final _layer = GlobalKey();
  int _i = 0;
  bool _ended = false;

  /// A tela pode mudar logo depois da troca de fala (o palco desvira, a
  /// pergunta entra animada). Mede os alvos a cada quadro por um tempo.
  late final Ticker _watch = createTicker(_onWatch);
  static const _watchFor = Duration(milliseconds: 900);
  (Rect?, Rect?, Rect?) _seen = (null, null, null);

  /// Folga em volta do alvo aceso.
  static const _inflate = 8.0;
  static const _gap = 14.0;

  bool get _last => _i == widget.steps.length - 1;
  AnanGuideStep get _step => widget.steps[_i];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onStep?.call(0);
      _rewatch();
    });
  }

  @override
  void dispose() {
    _watch.dispose();
    super.dispose();
  }

  void _rewatch() {
    _watch
      ..stop()
      ..start();
  }

  (Rect?, Rect?, Rect?) _measure() => (
    _rectOf(_step.target),
    _rectOf(widget.speaker),
    _rectOf(widget.bubble, inflate: 0),
  );

  void _onWatch(Duration elapsed) {
    if (!mounted) return;
    final now = _measure();
    if (now != _seen) setState(() => _seen = now);
    if (elapsed >= _watchFor) _watch.stop();
  }

  void _end(AnanGuideEnd end) {
    if (_ended) return;
    _ended = true;
    widget.onEnd(end);
  }

  void _next() {
    if (_ended) return;
    if (_last) {
      _end(AnanGuideEnd.done);
      return;
    }
    setState(() => _i++);
    widget.onStep?.call(_i);
    _rewatch();
  }

  /// Retângulo de [key] na camada do guia.
  Rect? _rectOf(GlobalKey? key, {double inflate = _inflate}) {
    final box = key?.currentContext?.findRenderObject() as RenderBox?;
    final layer = _layer.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || layer == null) return null;
    if (!box.attached || !box.hasSize || !layer.attached) return null;
    final origin = box.localToGlobal(Offset.zero, ancestor: layer);
    return (origin & box.size).inflate(inflate);
  }

  @override
  Widget build(BuildContext context) {
    final (hole, speaker, seat) = _seen;
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final anchor = hole ?? speaker;
    final above = anchor != null && anchor.center.dy > size.height / 2;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: still ? Duration.zero : AppMotion.gentle,
      curve: AppMotion.enter,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: _LiveHole(
        key: _layer,
        // Só o alvo "vivo" deixa o toque passar para a tela de baixo.
        hole: _step.live ? hole : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _next,
          child: Stack(
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder<Rect?>(
                  // Sem alvo: retângulo vazio no centro do Anan (o tween não
                  // aceita fim nulo) — o próximo alvo cresce dali.
                  tween: RectTween(
                    end:
                        hole ??
                        Rect.fromCenter(
                          center: (speaker ?? Offset.zero & size).center,
                          width: 0,
                          height: 0,
                        ),
                  ),
                  duration: still ? Duration.zero : AppMotion.gentle,
                  curve: AppMotion.move,
                  builder: (context, rect, _) =>
                      CustomPaint(painter: _HolePainter(rect)),
                ),
              ),
              if (seat != null)
                // No lugar do balão da cena, com a ponta para o mesmo Anan.
                Positioned(
                  left: seat.left,
                  top: seat.top,
                  width: seat.width,
                  child: _switcher(
                    still,
                    _speech(
                      context,
                      tail: AnanTail.left,
                      minHeight: seat.height,
                    ),
                  ),
                )
              else
                Positioned(
                  left: AppSpace.screen,
                  right: AppSpace.screen,
                  top: anchor == null
                      ? size.height * 0.3
                      : (above ? null : anchor.bottom + _gap),
                  bottom: anchor != null && above
                      ? size.height - anchor.top + _gap
                      : null,
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: above ? pad.top : 0,
                      bottom: above ? 0 : pad.bottom,
                    ),
                    child: _switcher(still, _speech(context)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _switcher(bool still, Widget speech) {
    return AnimatedSwitcher(
      duration: still ? Duration.zero : AppMotion.standard,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topLeft,
        children: [...previous, ?current],
      ),
      child: KeyedSubtree(key: ValueKey(_i), child: speech),
    );
  }

  Widget _speech(
    BuildContext context, {
    AnanTail tail = AnanTail.none,
    double minHeight = 0,
  }) {
    final n = widget.steps.length;
    return AnanSpeechBubble(
      tail: tail,
      padding: AnanSideSpeech.padding,
      child: ConstrainedBox(
        // Cobre o balão da cena inteiro, mesmo com fala curta.
        constraints: BoxConstraints(
          minHeight: (minHeight - AnanSideSpeech.padding.vertical).clamp(
            0,
            double.infinity,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _step.text,
              style: AppTypography.body(
                size: 16,
                height: 1.4,
                weight: FontWeight.w600,
                color: AnanSpeechBubble.ink,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                if (n > 1)
                  for (var k = 0; k < n; k++) ...[
                    if (k > 0) const SizedBox(width: 5),
                    AnimatedContainer(
                      duration: AppMotion.standard,
                      width: k == _i ? 16 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        color: k <= _i
                            ? AnanSpeechBubble.mark
                            : AnanSpeechBubble.line.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                const Spacer(),
                if (!_last)
                  _Link(
                    label: context.l10n.commonSkip,
                    color: AnanSpeechBubble.muted,
                    onTap: () => _end(AnanGuideEnd.skipped),
                  ),
                const SizedBox(width: 16),
                _Link(
                  label: _last
                      ? context.l10n.commonGotIt
                      : context.l10n.commonContinue,
                  color: AnanSpeechBubble.mark,
                  onTap: _next,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Deixa passar o toque dentro de [hole] para quem está embaixo no Stack.
class _LiveHole extends SingleChildRenderObjectWidget {
  final Rect? hole;

  const _LiveHole({super.key, required this.hole, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLiveHole(hole);

  @override
  void updateRenderObject(BuildContext context, _RenderLiveHole renderObject) {
    renderObject.hole = hole;
  }
}

class _RenderLiveHole extends RenderProxyBox {
  _RenderLiveHole(this.hole);

  Rect? hole;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final h = hole;
    if (h != null && h.contains(position)) return false;
    return super.hitTest(result, position: position);
  }
}

class _Link extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _Link({required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            label,
            style: AppTypography.body(
              size: 14,
              weight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tela escura com o alvo recortado e um anel azul do Anan em volta.
class _HolePainter extends CustomPainter {
  final Rect? hole;

  const _HolePainter(this.hole);

  static const _radius = Radius.circular(22);

  @override
  void paint(Canvas canvas, Size size) {
    final dim = Paint()..color = Colors.black.withValues(alpha: 0.74);
    final full = Path()..addRect(Offset.zero & size);
    final h = hole;
    if (h == null || h.isEmpty) {
      canvas.drawPath(full, dim);
      return;
    }
    final rr = RRect.fromRectAndRadius(h, _radius);
    canvas.drawPath(
      Path.combine(PathOperation.difference, full, Path()..addRRect(rr)),
      dim,
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = AnanSpeechBubble.rim.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AnanSpeechBubble.rim,
    );
  }

  @override
  bool shouldRepaint(_HolePainter old) => old.hole != hole;
}
