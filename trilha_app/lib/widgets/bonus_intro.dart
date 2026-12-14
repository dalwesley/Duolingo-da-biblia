import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_language.dart';
import '../theme/app_theme.dart';
import 'cloud_mascot.dart';

/// Ouro da recompensa, topo do degradê dos selos.
const _goldTop = Color(0xFFFFD66B);

/// Tempo total da tela antes de sumir sozinha.
const _hold = Duration(milliseconds: 6500);

/// Tela antes da pergunta bônus, sem botão: um ponto por pergunta da cena
/// (dourado = acerto de primeira), a conta se monta (base × acertos × modo)
/// e fecha no selo "valendo N". Abaixo, o que ganha acertando ou errando.
/// Some sozinha (barra no rodapé); um toque pula.
class BonusIntro extends StatefulWidget {
  const BonusIntro({
    super.key,
    required this.marks,
    required this.base,
    required this.steps,
    required this.halfSteps,
    required this.onDone,
    this.modeLabel,
    this.modeMultiplier = 1,
    this.rate = 1,
  });

  /// Uma entrada por pergunta pontuada da cena: true = acerto de primeira.
  final List<bool> marks;

  /// Passos por acerto de primeira (antes do modo).
  final int base;

  /// Valor cheio da bônus, já com o modo.
  final int steps;

  /// Valor com uma lacuna errada (metade), já com o modo.
  final int halfSteps;

  final String? modeLabel;
  final double modeMultiplier;

  /// Fração que a cena paga (refeita, depois da meta); entra na conta.
  final double rate;
  final VoidCallback onDone;

  @override
  State<BonusIntro> createState() => _BonusIntroState();
}

class _BonusIntroState extends State<BonusIntro> with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  );
  late final AnimationController _bar = AnimationController(
    vsync: this,
    duration: _hold,
  );
  bool _done = false;

  int get _firstTry => widget.marks.where((m) => m).length;
  bool get _perfect => widget.marks.isNotEmpty && widget.marks.every((m) => m);
  bool get _hasMode => widget.modeMultiplier != 1 && widget.modeLabel != null;

  @override
  void initState() {
    super.initState();
    _bar.addStatusListener((s) {
      if (s == AnimationStatus.completed) _finish();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final still = MediaQuery.of(context).disableAnimations;
      if (still) {
        _c.value = 1;
      } else {
        _c.forward();
        Future.delayed(const Duration(milliseconds: 2200), () {
          if (mounted && !_done) HapticFeedback.mediumImpact();
        });
      }
      _bar.forward();
    });
  }

  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    _bar.stop();
    widget.onDone();
  }

  @override
  void dispose() {
    _c.dispose();
    _bar.dispose();
    super.dispose();
  }

  String _fmt(double m) => m == m.roundToDouble()
      ? m.toInt().toString()
      : m.toString().replaceAll('.', ',');

  Animation<double> _at(double a, double b, [Curve c = Curves.easeOutCubic]) =>
      CurvedAnimation(
        parent: _c,
        curve: Interval(a, b, curve: c),
      );

  Widget _line(Animation<double> t, Widget child) => AnimatedBuilder(
    animation: t,
    builder: (context, child) => Opacity(
      opacity: t.value.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, (1 - t.value) * 14),
        child: child,
      ),
    ),
    child: child,
  );

  Widget _factor(String label, Widget mult) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: AppTypography.body(
            size: 16,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ),
      const SizedBox(width: 12),
      mult,
    ],
  );

  TextStyle get _multStyle => AppTypography.display(
    size: 24,
    color: AppRoles.reward,
  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// Pontos da cena: os dourados acendem um a um, e o ×N sobe junto.
  Widget _dots(Animation<double> t) {
    final marks = widget.marks;
    final lit = [
      for (var i = 0; i < marks.length; i++)
        if (marks[i]) i,
    ];
    return AnimatedBuilder(
      animation: t,
      builder: (context, _) {
        final shown = (lit.length * t.value).floor();
        final on = lit.take(shown).toSet();
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < marks.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on.contains(i)
                      ? AppRoles.reward
                      : Colors.white.withValues(alpha: 0.12),
                  boxShadow: on.contains(i)
                      ? [
                          BoxShadow(
                            color: AppRoles.reward.withValues(alpha: 0.55),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
                child: on.contains(i)
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: Color(0xFF1A1400),
                      )
                    : null,
              ),
          ],
        );
      },
    );
  }

  Widget _chip(IconData icon, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppRadii.scene),
      border: Border.all(color: color.withValues(alpha: 0.35)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.body(
            size: 15,
            weight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = _at(0, 0.28, Curves.elasticOut);
    final perfect = _at(0.18, 0.36, Curves.easeOutBack);
    final card = _at(0.15, 0.35);
    final dots = _at(0.22, 0.55, Curves.linear);
    final f2 = _at(0.5, 0.62);
    final math = _at(0.58, 0.7);
    final seal = _at(0.62, 0.85, Curves.elasticOut);
    final count = _at(0.64, 0.95);
    final rule = _at(0.85, 1);
    final n = _firstTry < 1 ? 1 : _firstTry;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = (_c.value * 5).clamp(0.0, 1.0);
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12 * t, sigmaY: 12 * t),
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.88 * t),
              child: child,
            ),
          );
        },
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpace.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedBuilder(
                          animation: title,
                          builder: (context, child) => Transform.scale(
                            scale: 0.5 + 0.5 * title.value,
                            child: Opacity(
                              opacity: (title.value * 2).clamp(0.0, 1.0),
                              child: child,
                            ),
                          ),
                          child: Column(
                            children: [
                              CloudMascot(
                                face: _perfect
                                    ? CloudFace.sucesso
                                    : CloudFace.feliz,
                                size: _perfect ? 112 : 96,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.bonusIntroTitle,
                                textAlign: TextAlign.center,
                                style: AppTypography.display(
                                  size: 40,
                                  color: AppRoles.reward,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_perfect) ...[
                          const SizedBox(height: 10),
                          AnimatedBuilder(
                            animation: perfect,
                            builder: (context, child) => Transform.scale(
                              scale: perfect.value.clamp(0.0, 1.2),
                              child: child,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppRadii.scene,
                                ),
                                color: AppRoles.reward.withValues(alpha: 0.16),
                                border: Border.all(
                                  color: AppRoles.reward.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.workspace_premium_rounded,
                                    size: 18,
                                    color: _goldTop,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n.bonusIntroPerfect,
                                    style: AppTypography.body(
                                      size: 15,
                                      weight: FontWeight.w700,
                                      color: _goldTop,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        _line(
                          card,
                          Container(
                            constraints: const BoxConstraints(maxWidth: 340),
                            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppRoles.reward.withValues(alpha: 0.10),
                                  Colors.white.withValues(alpha: 0.04),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(
                                AppRadii.scene,
                              ),
                              border: Border.all(
                                color: AppRoles.reward.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (widget.marks.isNotEmpty) ...[
                                  _dots(dots),
                                  const SizedBox(height: 14),
                                ],
                                _factor(
                                  l10n.bonusIntroFirstTry(_firstTry),
                                  AnimatedBuilder(
                                    animation: dots,
                                    builder: (context, _) {
                                      final k = widget.marks.isEmpty
                                          ? n
                                          : (n * dots.value).floor().clamp(
                                              1,
                                              n,
                                            );
                                      return Text('×$k', style: _multStyle);
                                    },
                                  ),
                                ),
                                if (_hasMode) ...[
                                  Divider(
                                    height: 20,
                                    color: Colors.white.withValues(alpha: 0.08),
                                  ),
                                  _line(
                                    f2,
                                    _factor(
                                      widget.modeLabel!,
                                      Text(
                                        '×${_fmt(widget.modeMultiplier)}',
                                        style: _multStyle,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 14),
                                _line(
                                  math,
                                  Center(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.25,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        '${l10n.bonusIntroMath(widget.base, n)}'
                                        '${_hasMode ? ' × ${_fmt(widget.modeMultiplier)}' : ''}'
                                        '${widget.rate != 1 ? ' × ${_fmt(widget.rate)}' : ''}'
                                        ' = ${widget.steps}',
                                        textAlign: TextAlign.center,
                                        style:
                                            AppTypography.body(
                                              size: 14,
                                              weight: FontWeight.w600,
                                              color: Colors.white.withValues(
                                                alpha: 0.75,
                                              ),
                                            ).copyWith(
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        AnimatedBuilder(
                          animation: _c,
                          builder: (context, _) {
                            final v = (widget.steps * count.value).round();
                            return Transform.scale(
                              scale: 0.3 + 0.7 * seal.value,
                              child: Opacity(
                                opacity: (seal.value * 3).clamp(0.0, 1.0),
                                child: Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    10,
                                    24,
                                    10,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.scene,
                                    ),
                                    gradient: const LinearGradient(
                                      colors: [_goldTop, AppRoles.reward],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppRoles.reward.withValues(
                                          alpha: 0.5,
                                        ),
                                        blurRadius: 24,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.auto_awesome,
                                        size: 26,
                                        color: AppRoles.onReward,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            l10n.bonusIntroStake(v),
                                            style:
                                                AppTypography.display(
                                                  size: 30,
                                                  height: 1.05,
                                                  color: AppRoles.onReward,
                                                ).copyWith(
                                                  fontFeatures: const [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 18),
                        _line(
                          rule,
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              _chip(
                                Icons.check_rounded,
                                l10n.bonusIntroRight(widget.steps),
                                AppRoles.reward,
                              ),
                              _chip(
                                Icons.adjust_rounded,
                                l10n.bonusIntroAlmost(widget.halfSteps),
                                AppRoles.reward.withValues(alpha: 0.7),
                              ),
                              _chip(
                                Icons.close_rounded,
                                l10n.bonusIntroWrong,
                                Colors.white.withValues(alpha: 0.7),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.lg,
                  0,
                  AppSpace.lg,
                  AppSpace.lg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.bonusIntroTapToStart,
                      style: AppTypography.body(
                        size: 14,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.scene),
                        child: AnimatedBuilder(
                          animation: _bar,
                          builder: (context, _) => LinearProgressIndicator(
                            value: 1 - _bar.value,
                            minHeight: 4,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.08,
                            ),
                            valueColor: AlwaysStoppedAnimation(
                              AppRoles.reward.withValues(alpha: 0.7),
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
        ),
      ),
    );
  }
}
