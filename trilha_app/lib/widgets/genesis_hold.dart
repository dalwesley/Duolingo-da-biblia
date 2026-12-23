import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_language.dart';
import '../theme/app_theme.dart';
import 'anan_speech.dart';
import 'brand_trail.dart';
import 'cloud_mascot.dart';
import 'film_layers.dart';
import 'genesis_hero.dart';

/// Prólogo do onboarding: "Haja luz", sem toque nem botão. Passa sozinho e
/// termina no Anan se apresentando; a primeira coisa que a pessoa faz no
/// app é marcar a dor (a fala do Anan leva à pergunta "E você, onde está
/// hoje?").
///
/// 1. Trevas. O celular pulsa como um coração e o texto entra letra a
///    letra: "No princípio… havia trevas sobre a face do abismo." Some.
/// 2. Um ponto de luz pulsa no centro e cresce sozinho; "E disse Deus:
///    Haja luz." aparece com ele até a explosão.
/// 3. Depois da explosão a luz se encolhe num brilho pequeno que percorre o
///    caminho do Stway: a trilha aparece só onde a luz passa. No fim o
///    mundo abre.
/// 4. Onde a luz parou, o Anan nasce pequeno e vai ao seu lugar. Acima
///    dele, Sl 119:105 num cartão (a Palavra, não fala do Anan); abaixo, o
///    balão em que ele se apresenta. Com tudo na tela, [onSpoken] avisa a
///    tela, que mostra o botão de seguir no rodapé: a pessoa lê no tempo
///    dela.
///
/// Com "reduzir movimento", sem letra a letra nem viagem da luz.
class GenesisHold extends StatefulWidget {
  final VoidCallback? onSpoken;

  /// Espaço que a tela ocupa embaixo (rodapé com o botão) e em cima (barra
  /// do topo): o Anan e os textos ficam entre os dois.
  final double bottomInset;
  final double topInset;

  const GenesisHold({
    super.key,
    this.onSpoken,
    this.bottomInset = 0,
    this.topInset = 0,
  });

  @override
  State<GenesisHold> createState() => _GenesisHoldState();
}

enum _Phase { dark, ready, burst, dawn, lit }

class _GenesisHoldState extends State<GenesisHold>
    with TickerProviderStateMixin {
  late final AnimationController _type;
  late final AnimationController _hold;
  late final AnimationController _burst;
  late final AnimationController _travel;
  late final AnimationController _open;
  late final AnimationController _loop;
  late final AnimationController _words;

  _Phase _phase = _Phase.dark;
  bool _introOut = false;
  Offset? _finger;
  Timer? _heart;
  Timer? _beat;
  Timer? _introTimer;
  double _nextTick = 0;
  bool _calm = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _type = AnimationController(vsync: this);
    _hold = AnimationController(vsync: this, duration: _lightUp)
      ..addListener(_onHold);
    _burst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _travel = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _open = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    )..repeat();
    _words = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = MediaQuery.disableAnimationsOf(context);
    if (_started) return;
    _started = true;
    BrandTrail.ensureLoaded().then((_) {}, onError: (_) {});
    _startHeart();
    final chars = context.l10n.onboardingDarkVerse.characters.length;
    _type.duration = Duration(milliseconds: _calm ? 1 : chars * 28);
    _type.forward().whenComplete(() {
      _introTimer = Timer(Duration(milliseconds: _calm ? 1400 : 650), () {
        if (!mounted) return;
        setState(() => _introOut = true);
        _introTimer = Timer(const Duration(milliseconds: 450), () {
          if (!mounted) return;
          setState(() => _phase = _Phase.ready);
          // O ponto pulsa um instante e a luz sobe sozinha.
          _introTimer = Timer(Duration(milliseconds: _calm ? 0 : 400), _rise);
        });
      });
    });
  }

  @override
  void dispose() {
    _heart?.cancel();
    _beat?.cancel();
    _introTimer?.cancel();
    _type.dispose();
    _hold.dispose();
    _burst.dispose();
    _travel.dispose();
    _open.dispose();
    _loop.dispose();
    _words.dispose();
    super.dispose();
  }

  // Batida de coração nas trevas: tum-tum, pausa.
  void _startHeart() {
    _heart?.cancel();
    _heart = Timer.periodic(const Duration(milliseconds: 1150), (_) {
      HapticFeedback.lightImpact();
      _beat = Timer(const Duration(milliseconds: 150), () {
        HapticFeedback.selectionClick();
      });
    });
  }

  void _stopHeart() {
    _heart?.cancel();
    _beat?.cancel();
  }

  /// Do toque até a explosão.
  static const _lightUp = Duration(milliseconds: 1500);

  // Vibração que cresce enquanto a luz sobe: mais forte e mais perto.
  void _onHold() {
    final v = _hold.value;
    if (_hold.status == AnimationStatus.forward && v >= _nextTick) {
      if (v < 0.35) {
        HapticFeedback.selectionClick();
      } else if (v < 0.7) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
      _nextTick = v + (0.13 - 0.1 * v);
    }
    if (v >= 1 && _phase == _Phase.ready) _ignite();
  }

  /// A luz sobe do centro até a explosão.
  void _rise() {
    if (!mounted || _phase != _Phase.ready || _hold.value > 0) return;
    _stopHeart();
    _nextTick = 0;
    if (_calm) {
      _ignite();
      return;
    }
    _hold.forward();
  }

  Future<void> _ignite() async {
    if (_phase != _Phase.ready) return;
    _stopHeart();
    setState(() => _phase = _Phase.burst);
    HapticFeedback.heavyImpact();
    Timer(const Duration(milliseconds: 120), HapticFeedback.heavyImpact);
    if (_calm) {
      _open.value = 1;
      _travel.value = 1;
      _lit();
      return;
    }
    await _burst.forward();
    if (!mounted) return;
    setState(() => _phase = _Phase.dawn);
    await _travel.forward();
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    await _open.forward();
    if (!mounted) return;
    _lit();
  }

  void _lit() {
    setState(() => _phase = _Phase.lit);
    if (_calm) {
      _words.value = 1;
    } else {
      _words.forward();
    }
    // O botão de seguir vem quando a fala do Anan já está na tela.
    _introTimer = Timer(
      Duration(milliseconds: _calm ? 0 : _words.duration!.inMilliseconds),
      () {
        if (mounted) widget.onSpoken?.call();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final short = MediaQuery.sizeOf(context).height < 740;
    final verseStyle = AppTypography.verse(
      size: short ? 24 : 27,
      height: 1.45,
      weight: FontWeight.w500,
      fontStyle: FontStyle.italic,
      color: AppColors.textOnDark,
    );

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: Listenable.merge([
                _hold,
                _burst,
                _travel,
                _open,
                _loop,
              ]),
              builder: (context, _) => CustomPaint(
                painter: _DawnPainter(
                  ready: _phase == _Phase.ready,
                  hold: _hold.value,
                  finger: _finger,
                  burst: _burst.value,
                  travel: _travel.value,
                  open: _open.value,
                  loop: _loop.value,
                  world: _phase.index >= _Phase.burst.index,
                  calm: _calm,
                ),
                size: Size.infinite,
              ),
            ),
          ),
          // 1. Trevas: o texto letra a letra.
          if (_phase == _Phase.dark)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                child: AnimatedOpacity(
                  opacity: _introOut ? 0 : 1,
                  duration: const Duration(milliseconds: 650),
                  child: AnimatedBuilder(
                    animation: _type,
                    builder: (context, _) {
                      final all = l10n.onboardingDarkVerse.characters;
                      final n = (all.length * _type.value).round();
                      // O resto fica reservado (transparente): o texto
                      // não pula de linha enquanto entra.
                      return Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: all.take(n).toString()),
                            TextSpan(
                              text: all.skip(n).toString(),
                              style: const TextStyle(color: Colors.transparent),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: verseStyle,
                      );
                    },
                  ),
                ),
              ),
            ),
          // 5. Onde a luz parou o Anan nasce e fala: o versículo acima
          // dele, ele se apresenta abaixo.
          if (_phase == _Phase.lit)
            _AnanBirth(
              anim: _words,
              top: widget.topInset,
              bottom: widget.bottomInset,
            ),
          // 2. O ponto e, com a luz subindo, a Palavra.
          if (_phase == _Phase.ready || _phase == _Phase.burst)
            AnimatedBuilder(
              animation: Listenable.merge([_hold, _burst]),
              builder: (context, _) {
                final h = _hold.value;
                final word = (h / 0.18).clamp(0.0, 1.0);
                // Sobre a luz forte a tinta escurece para continuar legível.
                final ink = Color.lerp(
                  AppColors.textOnDark,
                  AppColors.inkOnAccent,
                  ((h - 0.5) / 0.2).clamp(0.0, 1.0),
                )!;
                final out = 1 - _burst.value.clamp(0.0, 0.3) / 0.3;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      left: 32,
                      right: 32,
                      top: MediaQuery.sizeOf(context).height * 0.26,
                      child: Opacity(
                        opacity: word * out,
                        child: Text(
                          l10n.onboardingLetThereBeLight,
                          textAlign: TextAlign.center,
                          style: AppTypography.display(
                            size: short ? 34 : 40,
                            height: 1.1,
                            weight: FontWeight.w900,
                            color: ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

/// O Anan nasce no fim da trilha, pequeno, cresce e vai ao lugar dele, no
/// meio da coluna: Sl 119:105 num cartão acima, a fala dele num balão
/// abaixo. A coluna se mede depois do primeiro quadro; até lá o Anan fica
/// onde a luz parou.
class _AnanBirth extends StatefulWidget {
  final Animation<double> anim;
  final double top;
  final double bottom;

  const _AnanBirth({
    required this.anim,
    required this.top,
    required this.bottom,
  });

  @override
  State<_AnanBirth> createState() => _AnanBirthState();
}

class _AnanBirthState extends State<_AnanBirth> {
  final _stack = GlobalKey();
  final _slot = GlobalKey();
  Offset? _slotCenter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) return;
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    final slot = _slot.currentContext?.findRenderObject() as RenderBox?;
    if (stack == null || slot == null || !slot.hasSize) return;
    final at = slot.localToGlobal(slot.size.center(Offset.zero));
    final center = stack.globalToLocal(at);
    if (center != _slotCenter) setState(() => _slotCenter = center);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = MediaQuery.sizeOf(context);
    final short = size.height < 740;
    final tiny = size.height < 640;
    final mascot = tiny ? 84.0 : (short ? 100.0 : 120.0);
    final tall = mascot * CloudMascot.aspect;
    final anim = widget.anim;
    final frame = BrandTrail.frame(size, GenesisHero.endShot);
    final born =
        _trailPoint(frame, 1) ?? Offset(size.width / 2, size.height * 0.46);
    final slot = _slotCenter ?? born;
    // A coluna mudou de tamanho (girou, fonte): mede de novo.
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());

    return Stack(
      key: _stack,
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          top: widget.top,
          bottom: widget.bottom,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: size.width - 44,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Rise(
                        anim: anim,
                        from: 0.28,
                        to: 0.5,
                        child: _VerseCard(
                          verse: l10n.onboardingLightVerse,
                          reference: l10n.onboardingLightRef,
                          size: tiny ? 21 : (short ? 24 : 27),
                        ),
                      ),
                      SizedBox(height: tiny ? 14 : 22),
                      SizedBox(key: _slot, width: mascot, height: tall),
                      SizedBox(height: tiny ? 10 : 14),
                      _Rise(
                        anim: anim,
                        from: 0.62,
                        to: 0.86,
                        child: AnanSpeechBubble(
                          padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                          child: Text(
                            l10n.onboardingLightAnan,
                            textAlign: TextAlign.center,
                            style: AppTypography.body(
                              size: tiny ? 18 : (short ? 20 : 22),
                              height: 1.35,
                              weight: FontWeight.w800,
                              color: AnanSpeechBubble.ink,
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
        // O Anan, por cima da coluna: nasce onde a luz parou e vai ao lugar.
        AnimatedBuilder(
          animation: anim,
          builder: (context, child) {
            final t = (anim.value / 0.3).clamp(0.0, 1.0);
            final grow = 0.12 + 0.88 * Curves.easeOutBack.transform(t);
            final move = AppMotion.move.transform(
              ((anim.value - 0.08) / 0.24).clamp(0.0, 1.0),
            );
            final at = Offset.lerp(born, slot, move)!;
            return Positioned(
              left: at.dx - mascot,
              top: at.dy - mascot,
              width: mascot * 2,
              height: mascot * 2,
              child: IgnorePointer(
                child: Opacity(
                  opacity: (t * 3).clamp(0.0, 1.0),
                  child: Transform.scale(scale: grow, child: child),
                ),
              ),
            );
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFFE7A0).withValues(alpha: 0.5),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SizedBox.square(dimension: mascot * 2),
              ),
              CloudMascot(
                face: CloudFace.feliz,
                size: mascot,
                reactDelay: const Duration(milliseconds: 900),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Sl 119:105 em cartão claro, sem ponta: é a Palavra, não fala do Anan.
class _VerseCard extends StatelessWidget {
  final String verse;
  final String reference;
  final double size;

  const _VerseCard({
    required this.verse,
    required this.reference,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return AnanSpeechBubble(
      tail: AnanTail.none,
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            verse,
            textAlign: TextAlign.center,
            style: AppTypography.verse(
              size: size,
              height: 1.4,
              weight: FontWeight.w500,
              fontStyle: FontStyle.italic,
              color: AnanSpeechBubble.ink,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            reference.toUpperCase(),
            textAlign: TextAlign.center,
            style: AppTypography.label(
              size: 12,
              letterSpacing: 1.2,
              color: AnanSpeechBubble.mark,
            ),
          ),
        ],
      ),
    );
  }
}

/// Entra subindo e aparecendo dentro do trecho [from]–[to] de [anim].
class _Rise extends StatelessWidget {
  final Animation<double> anim;
  final double from;
  final double to;
  final Widget child;

  const _Rise({
    required this.anim,
    required this.from,
    required this.to,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: anim,
      builder: (context, child) {
        final t = AppMotion.enter.transform(
          ((anim.value - from) / (to - from)).clamp(0.0, 1.0),
        );
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _DawnPainter extends CustomPainter {
  final bool ready;
  final double hold;
  final Offset? finger;
  final double burst;
  final double travel;
  final double open;
  final double loop;
  final bool world;
  final bool calm;

  _DawnPainter({
    required this.ready,
    required this.hold,
    required this.finger,
    required this.burst,
    required this.travel,
    required this.open,
    required this.loop,
    required this.world,
    required this.calm,
  });

  static const _warm = Color(0xFFFFE7A0);
  static const _gold = AppColors.accentBright;
  static const _ice = Color(0xFFCFE6FF);

  @override
  void paint(Canvas canvas, Size size) {
    final full = Offset.zero & size;
    final center = size.center(Offset.zero);
    final from = finger ?? center;
    canvas.drawRect(full, Paint()..color = Colors.black);

    if (!world) {
      // O ponto pulsa no centro enquanto espera o toque.
      if (ready && hold == 0) {
        final p = 0.5 + 0.5 * math.sin(loop * math.pi * 2);
        _glow(canvas, center, 46 + 14 * p, _gold, 0.35 + 0.2 * p);
        canvas.drawCircle(center, 6 + 1.5 * p, Paint()..color = _warm);
      }
      // A luz cresce devagar a partir do dedo.
      if (hold > 0) {
        final r = 30 + math.pow(hold, 1.6) * size.longestSide * 1.1;
        canvas.drawCircle(
          from,
          r,
          Paint()
            ..shader = ui.Gradient.radial(
              from,
              r,
              [
                Colors.white,
                _warm.withValues(alpha: 0.95),
                _gold.withValues(alpha: 0.45),
                Colors.transparent,
              ],
              [0.0, 0.22, 0.55, 1.0],
            ),
        );
      }
      return;
    }

    // Depois da explosão: só a trilha onde a luz passou aparece.
    final shot = GenesisHero.endShot;
    final head = _head(size, from);
    canvas.saveLayer(full, Paint());
    final frame = BrandTrail.paint(
      canvas,
      size,
      shot,
      loop: calm ? 0 : loop,
      calm: calm,
    );
    canvas.saveLayer(full, Paint()..blendMode = BlendMode.dstIn);
    final mask = Paint()
      ..color = Colors.white
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 38);
    // PathMetrics tem um iterador só: tirar para lista antes de olhar.
    final metrics = BrandTrail.trailPath(frame).computeMetrics().toList();
    final metric = metrics.isEmpty ? null : metrics.first;
    if (travel > 0 && metric != null) {
      final walked = metric.extractPath(0, metric.length * travel);
      canvas.drawPath(
        walked,
        mask
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.34
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawCircle(
      head.$1,
      size.width * (0.16 + 0.5 * (1 - head.$2)),
      Paint()
        ..color = Colors.white
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40),
    );
    if (open > 0) {
      canvas.drawRect(
        full,
        Paint()..color = Colors.white.withValues(alpha: open),
      );
    }
    canvas.restore();
    canvas.restore();

    FilmLayers.vignette(canvas, size, strength: 0.5 * open);

    // O brilho pequeno que anda pela trilha.
    final fade = 1 - open;
    if (fade > 0) {
      _glow(canvas, head.$1, 70, _warm, 0.55 * fade);
      _glow(canvas, head.$1, 22, Colors.white, 0.95 * fade);
    }

    // Explosão: a tela inteira em luz, que se desfaz no brilho pequeno.
    if (burst < 1) {
      final flash = burst < 0.12
          ? 1.0
          : 1 - AppMotion.move.transform((burst - 0.12) / 0.88);
      canvas.drawRect(
        full,
        Paint()..color = Colors.white.withValues(alpha: flash),
      );
      canvas.drawRect(
        full,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(from, size.longestSide, [
            _ice.withValues(alpha: 0.6 * flash),
            Colors.transparent,
          ]),
      );
    }
  }

  /// Onde está o brilho e quanto ele já encolheu (0 = grande, 1 = pequeno).
  /// Ele sai do dedo, encolhe e entra na trilha.
  (Offset, double) _head(Size size, Offset from) {
    final shrink = AppMotion.enter.transform((burst / 0.9).clamp(0.0, 1.0));
    if (travel <= 0) return (from, shrink);
    final frame = BrandTrail.frame(size, GenesisHero.endShot);
    final at = _trailPoint(frame, travel);
    if (at == null) return (from, shrink);
    final join = AppMotion.move.transform((travel / 0.16).clamp(0.0, 1.0));
    return (Offset.lerp(from, at, join)!, shrink);
  }

  void _glow(Canvas canvas, Offset at, double r, Color c, double alpha) {
    canvas.drawCircle(
      at,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          at,
          r,
          [
            c.withValues(alpha: alpha),
            c.withValues(alpha: alpha * 0.35),
            Colors.transparent,
          ],
          [0.0, 0.4, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _DawnPainter old) =>
      old.hold != hold ||
      old.burst != burst ||
      old.travel != travel ||
      old.open != open ||
      old.loop != loop ||
      old.finger != finger ||
      old.ready != ready ||
      old.world != world;
}

/// Ponto na trilha da marca (0 = início, 1 = fim). Nulo se o traço ainda
/// não tem comprimento (tela de tamanho zero no primeiro quadro).
Offset? _trailPoint(Rect frame, double t) {
  final metrics = BrandTrail.trailPath(frame).computeMetrics().toList();
  if (metrics.isEmpty) return null;
  final m = metrics.first;
  return m.getTangentForOffset(m.length * t.clamp(0.0, 1.0))?.position;
}
