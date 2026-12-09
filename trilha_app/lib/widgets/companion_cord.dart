import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../models/steps_rules.g.dart';
import '../models/walk_companion.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'relic_panel.dart';
import 'ui_primitives.dart';

/// Toast do pagamento do cordão (dia juntos e, se houver, o marco).
String cordPayoutMessage(BuildContext context, CordPayout payout) {
  final l10n = context.l10n;
  return payout.milestone > 0
      ? l10n.cordPayoutMilestone(payout.days, payout.day, payout.milestone)
      : l10n.cordPayout(payout.days, payout.day);
}

/// Cor do fio do companheiro (o seu é o azul da presença).
const _theirStrand = AppColors.clay;

/// O cordão da dupla (Ec 4:12), de um retrato ao outro: três dobras.
/// O fio de Deus (dourado) está lá todo dia, mesmo antes de começar. O fio
/// de cada um sai do seu lado e chega até o meio (o Anan) quando a pessoa faz
/// a cena do dia; com os dois feitos, os três se trançam de ponta a ponta.
/// A cada semana juntos cada fio ganha mais uma fibra e o cordão engrossa;
/// aos 30 dias fica todo de ouro e aos 100 ele brilha.
class CompanionCordView extends StatefulWidget {
  final int days;
  final CordState state;

  /// Fez a cena hoje (o fio dessa pessoa aparece).
  final bool meToday;
  final bool themToday;
  final double height;

  const CompanionCordView({
    super.key,
    required this.days,
    required this.state,
    required this.meToday,
    required this.themToday,
    this.height = 44,
  });

  /// Fibras por fio: 1 no começo, mais uma a cada semana juntos (até 6).
  static int fibersFor(int days) => 1 + math.min(days ~/ 7, 5);

  @override
  State<CompanionCordView> createState() => _CompanionCordViewState();
}

class _CompanionCordViewState extends State<CompanionCordView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  bool get _animate =>
      CompanionCord.look(widget.days) == CordLook.radiant &&
      widget.state == CordState.firm;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CompanionCordView old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_animate && !reduce) {
      if (!_shine.isAnimating) _shine.repeat();
    } else {
      _shine.stop();
    }
  }

  /// Trança já desenhada: só refaz quando muda o cordão ou o tamanho.
  final _cache = _CordCache();

  @override
  void dispose() {
    _shine.dispose();
    _cache.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firm = widget.state == CordState.firm;
    return Semantics(
      label: context.l10n.cordDays(widget.days),
      // O brilho redesenha só o cordão, nunca os retratos e o Anan em volta.
      child: RepaintBoundary(
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: CustomPaint(
            painter: _CordPainter(
              look: CompanionCord.look(widget.days),
              fibers: CompanionCordView.fibersFor(widget.days),
              firm: firm,
              meLit: widget.meToday || firm,
              themLit: widget.themToday || firm,
              shine: _animate ? _shine : null,
              cache: _cache,
            ),
          ),
        ),
      ),
    );
  }
}

/// A trança gravada uma vez (e o brilho de fundo do cordão de ouro).
class _CordCache {
  Object? key;
  ui.Picture? braid;
  ui.Picture? glow;

  void clear() {
    braid?.dispose();
    glow?.dispose();
    braid = null;
    glow = null;
    key = null;
  }
}

/// Um fio do cordão: de [from] a [to] (0–1 da largura).
typedef _Strand = ({double from, double to, Color color});

class _CordPainter extends CustomPainter {
  final CordLook look;
  final int fibers;
  final bool firm;
  final bool meLit;
  final bool themLit;

  /// Luz correndo pelo cordão (só o que brilha); null = parado.
  final Animation<double>? shine;
  final _CordCache cache;

  _CordPainter({
    required this.look,
    required this.fibers,
    required this.firm,
    required this.meLit,
    required this.themLit,
    required this.shine,
    required this.cache,
  }) : super(repaint: shine);

  static const _gold = AppRoles.reward;

  /// Faixas de profundidade: cada faixa vira poucos traçados, de trás para
  /// a frente (metade de trás mais escura).
  static const _layers = 8;

  bool get _goldAll => look == CordLook.goldCord || look == CordLook.radiant;

  @override
  void paint(Canvas canvas, Size size) {
    // Largura zero (layout recolhido): a onda dividiria por zero.
    if (size.width <= 0 || size.height <= 0) return;
    final key = (size, look, fibers, firm, meLit, themLit);
    if (cache.key != key || cache.braid == null) {
      cache.clear();
      _record(size);
      cache.key = key;
    }
    final glow = cache.glow;
    if (glow != null) canvas.drawPicture(glow);

    final s = shine;
    if (s == null) {
      canvas.drawPicture(cache.braid!);
      return;
    }
    // A luz só pinta por cima dos fios (srcATop), sem refazer a trança.
    final area = (Offset.zero & size).inflate(8);
    final w = size.width;
    final p = s.value;
    canvas.saveLayer(area, Paint());
    canvas.drawPicture(cache.braid!);
    canvas.drawRect(
      area,
      Paint()
        ..blendMode = BlendMode.srcATop
        ..shader = ui.Gradient.linear(
          Offset(w * (p - 0.125), 0),
          Offset(w * (p + 0.125), 0),
          [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0),
          ],
          const [0, 0.5, 1],
        ),
    );
    canvas.restore();
  }

  void _record(Size size) {
    final w = size.width;
    final mid = size.height / 2;
    final both = meLit && themLit;

    // Os fios de cada um passam um pouco do meio: as pontas somem atrás do
    // Anan. Com os dois feitos, os fios vão de ponta a ponta.
    const reach = 0.56;
    final strands = <_Strand>[
      (from: 0, to: 1, color: _gold),
      if (meLit)
        (
          from: 0,
          to: both ? 1 : reach,
          color: _goldAll
              ? Color.lerp(_gold, AppRoles.presence, 0.3)!
              : AppRoles.presence,
        ),
      if (themLit)
        (
          from: both ? 0 : 1 - reach,
          to: 1,
          color: _goldAll
              ? Color.lerp(_gold, _theirStrand, 0.3)!
              : _theirStrand,
        ),
    ];

    const twists = 5.0;
    final k = twists * 2 * math.pi / w;
    // Fibra: grossa quando é uma só; com mais, finas e juntinhas.
    final fiberW = fibers == 1 ? size.height * 0.1 : size.height * 0.06;
    final gap = fiberW * 0.85;
    final bundle = gap * (fibers - 1) + fiberW;
    const steps = 120;
    final dx = w / steps;

    bool covers(_Strand s, double x) => x >= s.from * w && x <= s.to * w;

    // Um traçado por (faixa, fio, fibra): trechos seguidos viram uma linha só.
    final paths = <(int, int, int), Path>{};
    final ends = <(int, int, int), Offset>{};
    for (var si = 0; si < strands.length; si++) {
      final s = strands[si];
      for (var i = 0; i < steps; i++) {
        final x0 = i * dx;
        final x1 = x0 + dx;
        final xm = (x0 + x1) / 2;
        if (!covers(s, xm)) continue;
        final n = strands.where((o) => covers(o, xm)).length;
        // Sozinho, o fio de Deus quase reto; trançado, ondula.
        final amp = n <= 1 ? size.height * 0.04 : size.height * 0.2;
        // Posição do fio na trança daquele trecho.
        final slot = strands.take(si).where((o) => covers(o, xm)).length;
        final phase = n <= 1 ? 0.0 : slot * 2 * math.pi / n;
        final depth = math.cos(k * xm + phase);
        final layer = ((depth + 1) / 2 * _layers).floor().clamp(0, _layers - 1);
        final y0 = mid + amp * math.sin(k * x0 + phase);
        final y1 = mid + amp * math.sin(k * x1 + phase);
        for (var f = 0; f < fibers; f++) {
          final off = -bundle / 2 + fiberW / 2 + f * gap;
          final id = (layer, si, f);
          final a = Offset(x0, y0 + off);
          final b = Offset(x1, y1 + off);
          final path = paths.putIfAbsent(id, Path.new);
          if (ends[id] != a) path.moveTo(a.dx, a.dy);
          path.lineTo(b.dx, b.dy);
          ends[id] = b;
        }
      }
    }

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = fiberW
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (var layer = 0; layer < _layers; layer++) {
      // Atrás fica mais escuro: dá o volume da trança.
      final back = layer < _layers ~/ 2;
      for (var si = 0; si < strands.length; si++) {
        var base = strands[si].color;
        if (back) base = Color.lerp(base, Colors.black, 0.35)!;
        for (var f = 0; f < fibers; f++) {
          final path = paths[(layer, si, f)];
          if (path == null) continue;
          // Fibras alternam o tom: dá para ver que o fio engrossou.
          paint.color = f.isOdd ? Color.lerp(base, Colors.black, 0.18)! : base;
          canvas.drawPath(path, paint);
        }
      }
    }
    cache.braid = recorder.endRecording();

    // Brilho de fundo no cordão de ouro.
    if (_goldAll && firm) {
      final h = size.height * 0.2 + bundle;
      final rec = ui.PictureRecorder();
      Canvas(rec).drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, mid - h, w, h * 2),
          Radius.circular(h),
        ),
        Paint()
          ..color = _gold.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
      cache.glow = rec.endRecording();
    }
  }

  @override
  bool shouldRepaint(_CordPainter old) =>
      old.look != look ||
      old.fibers != fibers ||
      old.firm != firm ||
      old.meLit != meLit ||
      old.themLit != themLit ||
      old.shine != shine ||
      old.cache != cache;
}

/// O cordão no palco da Companhia: o desenho, os dias, a frase de hoje com
/// os passos (sempre à vista) e o próximo marco.
class CompanionCordBlock extends StatelessWidget {
  final WalkCompanion companion;

  /// Relógio fixo (prévia do Laboratório); null = agora.
  final DateTime? now;

  /// Desenho e dias aqui; false quando o palco já mostra o cordão entre os
  /// dois (Juntos).
  final bool showCord;

  const CompanionCordBlock({
    super.key,
    required this.companion,
    this.now,
    this.showCord = true,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final c = companion;
    final now = this.now ?? DateTime.now();
    final state = c.cordState(now);
    final days = c.cordDays(now);
    final reward = c.cordRewardToday(now);
    final look = CompanionCord.look(days);
    final lookLabel = switch (look) {
      CordLook.twoStrands => l10n.cordLookTwo,
      CordLook.goldThread => l10n.cordLookGoldThread,
      CordLook.goldCord => l10n.cordLookGoldCord,
      CordLook.radiant => l10n.cordLookRadiant,
    };

    final (line, tone) = switch (state) {
      CordState.firm => (l10n.cordStateFirm(reward), AppRoles.success),
      CordState.fraying => (l10n.cordStateFraying(reward), AppRoles.streak),
      CordState.repairable => (
        l10n.cordStateRepairable(days + 1, reward),
        AppRoles.streak,
      ),
      CordState.broken => (l10n.cordStateBroken(reward), a.textSecondary),
      CordState.none => (l10n.cordStateNone(reward), AppRoles.reward),
      CordState.waiting when c.waitingOnMe => (
        l10n.cordStateWaitingMe(reward),
        AppRoles.reward,
      ),
      CordState.waiting when c.waitingOnThem => (
        l10n.cordStateWaitingThem(c.partnerFirstName, reward),
        AppRoles.reward,
      ),
      CordState.waiting => (l10n.cordStateWaitingBoth(reward), AppRoles.reward),
    };

    // Próximo marco pago e quantos dias faltam (hoje conta se ainda falta
    // a cena: com [days] = 6, o 7º dia é hoje).
    final next = CompanionCord.nextMilestone(days);
    final left = next == null ? 0 : next - days;
    final nextLine = switch (next) {
      null => null,
      7 => l10n.cordNextGoldThread(left, StepsRules.companionCordMilestone7),
      30 => l10n.cordNextGoldCord(left, StepsRules.companionCordMilestone30),
      100 => l10n.cordNextRadiant(left, StepsRules.companionCordMilestone100),
      _ => l10n.cordNextYear(left, StepsRules.companionCordMilestone365),
    };
    var prevMark = 0;
    for (final m in CompanionCord.milestoneDays) {
      if (next != null && m < next) prevMark = m;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SectionLabel(l10n.cordTitle),
            const Spacer(),
            if (days > 0)
              SoftBadge(
                text: lookLabel,
                accent: look == CordLook.twoStrands
                    ? AppRoles.presence
                    : AppRoles.reward,
              ),
          ],
        ),
        if (showCord) ...[
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              Text(
                '$days',
                style: AppTypography.title(
                  size: 34,
                  color: days > 0 ? a.text : a.textFaint,
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: CompanionCordView(
                  days: days,
                  state: state,
                  meToday: c.iWalkedToday,
                  themToday: c.theyWalkedToday,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpace.sm),
        Text(
          line,
          style: AppTypography.body(
            size: 13,
            height: 1.35,
            weight: FontWeight.w700,
            color: tone,
          ),
        ),
        if (nextLine != null) ...[
          const SizedBox(height: AppSpace.md),
          Text(
            nextLine,
            style: AppTypography.body(size: 12, color: a.textSecondary),
          ),
          const SizedBox(height: 6),
          RelicProgress(
            value: ((days - prevMark) / (next! - prevMark)).clamp(0.0, 1.0),
            accent: AppRoles.reward,
          ),
        ],
        const SizedBox(height: AppSpace.md),
        Text(
          l10n.cordVerse,
          style: AppTypography.body(
            size: 11,
            height: 1.35,
            color: a.textFaint,
          ).copyWith(fontStyle: FontStyle.italic),
        ),
      ],
    );
  }
}
