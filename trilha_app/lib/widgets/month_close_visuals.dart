import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/month_close_service.dart';
import '../theme/app_theme.dart';
import 'cinematic_icon.dart';
import 'user_avatar.dart';
import 'ui_primitives.dart';

/// Peças do fechamento do mês da Caravana (MonthCloseScreen): a procissão,
/// o calendário da meta, o pódio que sobe e o selo carimbado.

double _interval(double t, double from, double to) =>
    ((t - from) / (to - from)).clamp(0.0, 1.0);

// ── Procissão ────────────────────────────────────────────────────────────

/// Estrada que sobe até o horizonte com uma lanterna por pessoa que
/// caminhou no mês. [time] gira de 0 a 1 sem parar (o ritmo das lanternas).
class CaravanProcession extends StatelessWidget {
  final Animation<double> time;
  final Animation<double> intro;
  final int walkers;
  final Color accent;
  final double height;

  const CaravanProcession({
    super.key,
    required this.time,
    required this.intro,
    required this.walkers,
    required this.accent,
    this.height = 240,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: CustomPaint(
      painter: _ProcessionPainter(
        time: time,
        intro: intro,
        walkers: walkers.clamp(1, 32),
        accent: accent,
      ),
    ),
  );
}

class _ProcessionPainter extends CustomPainter {
  final Animation<double> time;
  final Animation<double> intro;
  final int walkers;
  final Color accent;

  _ProcessionPainter({
    required this.time,
    required this.intro,
    required this.walkers,
    required this.accent,
  }) : super(repaint: Listenable.merge([time, intro]));

  Offset _at(Size s, double t) {
    final p0 = Offset(s.width * 0.5, s.height * 1.02);
    final p1 = Offset(s.width * -0.05, s.height * 0.72);
    final p2 = Offset(s.width * 1.02, s.height * 0.38);
    final p3 = Offset(s.width * 0.5, s.height * 0.06);
    final u = 1 - t;
    return p0 * (u * u * u) +
        p1 * (3 * u * u * t) +
        p2 * (3 * u * t * t) +
        p3 * (t * t * t);
  }

  double _width(Size s, double t) =>
      s.width * (0.30 * math.pow(1 - t, 1.25) + 0.012);

  @override
  void paint(Canvas canvas, Size size) {
    final shown = intro.value;
    if (shown <= 0) return;

    // Brilho do horizonte: para onde a Caravana vai.
    final horizon = _at(size, 1);
    canvas.drawCircle(
      horizon,
      size.width * 0.42,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                accent.withValues(alpha: 0.42 * shown),
                accent.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: horizon, radius: size.width * 0.42),
            ),
    );

    // A estrada, desenhada de baixo até onde a abertura chegou.
    const steps = 48;
    final left = <Offset>[];
    final right = <Offset>[];
    for (var i = 0; i <= steps; i++) {
      final t = i / steps * shown;
      final p = _at(size, t);
      final ahead = _at(size, math.min(1.0, t + 0.01));
      final dir = ahead - p;
      final len = dir.distance == 0 ? 1.0 : dir.distance;
      final normal = Offset(-dir.dy / len, dir.dx / len);
      final w = _width(size, t) / 2;
      left.add(p + normal * w);
      right.add(p - normal * w);
    }
    final road = Path()..moveTo(left.first.dx, left.first.dy);
    for (final p in left.skip(1)) {
      road.lineTo(p.dx, p.dy);
    }
    for (final p in right.reversed) {
      road.lineTo(p.dx, p.dy);
    }
    road.close();
    canvas.drawPath(
      road,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            accent.withValues(alpha: 0.20),
            accent.withValues(alpha: 0.05),
          ],
        ).createShader(Offset.zero & size),
    );
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = accent.withValues(alpha: 0.35);
    for (final side in [left, right]) {
      final line = Path()..moveTo(side.first.dx, side.first.dy);
      for (final p in side.skip(1)) {
        line.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(line, edge);
    }

    // Lanternas: cada uma sobe no seu tempo, menor ao longe.
    final glow = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final core = Paint();
    for (var i = 0; i < walkers; i++) {
      final seed = math.sin(i * 12.9898) * 43758.5453;
      final jitter = seed - seed.floorToDouble() - 0.5;
      final t = (time.value * 3 + i / walkers) % 1.0;
      if (t > shown) continue;
      final p = _at(size, t);
      final ahead = _at(size, math.min(1.0, t + 0.01));
      final dir = ahead - p;
      final len = dir.distance == 0 ? 1.0 : dir.distance;
      final normal = Offset(-dir.dy / len, dir.dx / len);
      final pos = p + normal * (_width(size, t) * 0.32 * jitter);
      final fade = math.min(1.0, math.min(t / 0.06, (1 - t) / 0.12));
      final r = 1.4 + 5.2 * math.pow(1 - t, 1.4);
      final bob = math.sin((time.value * 60 + i) * math.pi) * r * 0.25;
      final at = pos.translate(0, bob);
      glow.color = accent.withValues(alpha: 0.55 * fade);
      canvas.drawCircle(at, r * 2.4, glow);
      core.color = Color.lerp(
        accent,
        Colors.white,
        0.55,
      )!.withValues(alpha: fade);
      canvas.drawCircle(at, r, core);
    }
  }

  @override
  bool shouldRepaint(_ProcessionPainter old) =>
      old.walkers != walkers || old.accent != accent;
}

// ── Calendário ───────────────────────────────────────────────────────────

/// Os dias do mês em grade (domingo primeiro). Cada dia acende na ordem,
/// até [progress]; o brilho vem de [values] (cenas do dia). [mark] ganha o
/// anel de ouro e a bandeira quando acende.
class MonthCalendar extends StatelessWidget {
  final String month;
  final List<int> values;
  final Animation<double> progress;
  final Color accent;
  final int? mark;
  final double maxCell;

  const MonthCalendar({
    super.key,
    required this.month,
    required this.values,
    required this.progress,
    required this.accent,
    this.mark,
    this.maxCell = 40,
  });

  @override
  Widget build(BuildContext context) {
    final y = int.tryParse(month.substring(0, 4)) ?? 2026;
    final m = int.tryParse(month.substring(5, 7)) ?? 1;
    final length = DateTime(y, m + 1, 0).day;
    final offset = DateTime(y, m, 1).weekday % 7;
    final top = values.isEmpty ? 1 : math.max(1, values.reduce(math.max));
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 6.0;
        final cell = math.min(maxCell, (box.maxWidth - gap * 6) / 7);
        final rows = ((offset + length) / 7).ceil();
        return SizedBox(
          width: cell * 7 + gap * 6,
          height: cell * rows + gap * (rows - 1),
          child: AnimatedBuilder(
            animation: progress,
            builder: (context, _) {
              final lit = progress.value * length;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var d = 1; d <= length; d++)
                    Positioned(
                      left: ((offset + d - 1) % 7) * (cell + gap),
                      top: ((offset + d - 1) ~/ 7) * (cell + gap),
                      child: _DayCell(
                        size: cell,
                        on: (lit - (d - 1)).clamp(0.0, 1.0),
                        value: d - 1 < values.length ? values[d - 1] : 0,
                        top: top,
                        accent: accent,
                        marked: mark == d,
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _DayCell extends StatelessWidget {
  final double size;
  final double on;
  final int value;
  final int top;
  final Color accent;
  final bool marked;

  const _DayCell({
    required this.size,
    required this.on,
    required this.value,
    required this.top,
    required this.accent,
    required this.marked,
  });

  @override
  Widget build(BuildContext context) {
    final level = value <= 0 ? 0.0 : 0.25 + 0.75 * (value / top);
    final fill = Color.lerp(
      AppColors.textOnDark.withValues(alpha: 0.06),
      accent.withValues(alpha: 0.18 + 0.77 * level),
      on,
    )!;
    final pop = marked ? Curves.elasticOut.transform(on) : 1.0;
    return Transform.scale(
      scale: marked ? 0.6 + 0.4 * pop + (on >= 1 ? 0.12 : 0) : 1,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(size * 0.22),
          border: marked && on > 0
              ? Border.all(color: AppRoles.reward, width: 2.5)
              : null,
          boxShadow: [
            if (on > 0 && value > 0)
              BoxShadow(
                color: (marked ? AppRoles.reward : accent).withValues(
                  alpha: (marked ? 0.75 : 0.35 * level) * on,
                ),
                blurRadius: marked ? 18 : 8,
              ),
          ],
        ),
        alignment: Alignment.center,
        child: marked && on > 0
            ? CinematicIcon(
                glyph: CinematicGlyph.flag,
                size: size * 0.5,
                accent: AppRoles.reward,
                framed: false,
              )
            : null,
      ),
    );
  }
}

// ── Pódio ────────────────────────────────────────────────────────────────

/// Três blocos que sobem em ordem (3º, 2º, 1º) com os nomes por cima.
/// Empate: os nomes empilham no mesmo bloco. Lugar sem ninguém fica apagado.
class PodiumStage extends StatelessWidget {
  final List<MonthWinner> winners;
  final String me;
  final Animation<double> beat;
  final Color accent;
  final String Function(MonthWinner) nameOf;
  final String Function(int steps) stepsLabel;
  final String youLabel;

  /// Marca a coroa do 1º lugar (centro dos raios no slide).
  final Key? focusKey;

  /// Quando cada bloco termina de subir (fração do [beat]): 3º, 2º, 1º.
  static const landAt = {3: 0.26, 2: 0.50, 1: 0.80};
  static const _riseFrom = {3: 0.06, 2: 0.30, 1: 0.56};
  static const _heights = {1: 150.0, 2: 108.0, 3: 78.0};

  const PodiumStage({
    super.key,
    required this.winners,
    required this.me,
    required this.beat,
    required this.accent,
    required this.nameOf,
    required this.stepsLabel,
    required this.youLabel,
    this.focusKey,
  });

  @override
  Widget build(BuildContext context) {
    final byPlace = <int, List<MonthWinner>>{};
    for (final w in winners) {
      (byPlace[w.place.clamp(1, 3)] ??= []).add(w);
    }
    return AnimatedBuilder(
      animation: beat,
      builder: (context, _) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final place in const [2, 1, 3])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _column(context, place, byPlace[place] ?? const []),
              ),
            ),
        ],
      ),
    );
  }

  Widget _column(BuildContext context, int place, List<MonthWinner> list) {
    final t = beat.value;
    final from = _riseFrom[place]!;
    final land = landAt[place]!;
    final rise = Curves.easeOutBack.transform(_interval(t, from, land));
    final names = _interval(t, land, land + 0.12);
    final empty = list.isEmpty;
    final gold = place == 1;
    final tone = gold ? AppRoles.reward : accent;
    final height = _heights[place]! * rise;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Opacity(
          opacity: names,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - names)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (gold && !empty)
                  Padding(
                    key: focusKey,
                    padding: const EdgeInsets.only(bottom: 4),
                    child: CinematicIcon(
                      glyph: CinematicGlyph.crown,
                      size: 30,
                      accent: AppRoles.reward,
                      framed: false,
                    ),
                  ),
                for (final w in list.take(3))
                  _PodiumName(
                    winner: w,
                    name: nameOf(w),
                    steps: stepsLabel(w.steps),
                    tone: tone,
                    big: gold,
                    you: w.uid == me ? youLabel : null,
                  ),
                if (list.length > 3)
                  Text(
                    '+${list.length - 3}',
                    style: AppTypography.label(
                      size: 12,
                      color: AppColors.textOnDark.withValues(alpha: 0.7),
                    ),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        // A altura final fica reservada desde o início: o layout não muda
        // enquanto o bloco sobe (o centro dos raios é medido uma vez).
        SizedBox(
          height: _heights[place]!,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: _block(place, height, tone, gold, empty, names),
          ),
        ),
      ],
    );
  }

  Widget _block(
    int place,
    double height,
    Color tone,
    bool gold,
    bool empty,
    double names,
  ) => Container(
    height: height,
    width: double.infinity,
    decoration: BoxDecoration(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppMetrics.cardRadius),
      ),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(AppColors.night, tone, empty ? 0.12 : 0.55)!,
          Color.lerp(AppColors.night, tone, empty ? 0.04 : 0.18)!,
        ],
      ),
      border: Border(
        top: BorderSide(
          color: tone.withValues(alpha: empty ? 0.2 : 0.9),
          width: 3,
        ),
      ),
      boxShadow: [
        if (gold && !empty)
          BoxShadow(
            color: AppRoles.reward.withValues(alpha: 0.45 * names),
            blurRadius: 40,
            spreadRadius: 2,
          ),
      ],
    ),
    alignment: Alignment.topCenter,
    padding: const EdgeInsets.only(top: 10),
    child: height < 40
        ? null
        : Text(
            '$place',
            style: AppTypography.display(
              size: gold ? 48 : 36,
              exact: true,
              color: (gold ? AppRoles.reward : AppColors.textOnDark).withValues(
                alpha: empty ? 0.25 : 0.95,
              ),
            ),
          ),
  );
}

class _PodiumName extends StatelessWidget {
  final MonthWinner winner;
  final String name;
  final String steps;
  final Color tone;
  final bool big;
  final String? you;

  const _PodiumName({
    required this.winner,
    required this.name,
    required this.steps,
    required this.tone,
    required this.big,
    this.you,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = big ? 56.0 : 44.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MonthFace(
            winner: winner,
            name: name,
            size: avatar,
            ring: you != null ? AppRoles.reward : tone,
            ringWidth: you != null ? 3 : 2,
          ),
          const SizedBox(height: 4),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: big ? 16 : 14,
              weight: FontWeight.w800,
              color: AppColors.textOnDark,
            ),
          ),
          Text(
            steps,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(
              size: 12,
              color: AppColors.textOnDark.withValues(alpha: 0.7),
            ),
          ),
          if (you != null)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppRoles.reward,
                borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
              ),
              child: Text(
                you!,
                style: AppTypography.label(size: 11, color: AppRoles.onReward),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Selo ─────────────────────────────────────────────────────────────────

/// Selo de cera: borda recortada no tom do título, disco escuro e o glifo.
class MonthSeal extends StatelessWidget {
  final CinematicGlyph glyph;
  final Color accent;
  final double size;

  const MonthSeal({
    super.key,
    required this.glyph,
    required this.accent,
    this.size = 132,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(
      painter: _SealPainter(accent),
      child: Center(
        child: CinematicIcon(
          glyph: glyph,
          size: size * 0.36,
          accent: accent,
          framed: false,
        ),
      ),
    ),
  );
}

class _SealPainter extends CustomPainter {
  final Color accent;

  _SealPainter(this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    const bumps = 22;
    final outer = Path();
    for (var i = 0; i <= bumps * 2; i++) {
      final a = i / (bumps * 2) * math.pi * 2 - math.pi / 2;
      final rr = i.isEven ? r : r * 0.9;
      final p = c + Offset(math.cos(a), math.sin(a)) * rr;
      i == 0 ? outer.moveTo(p.dx, p.dy) : outer.lineTo(p.dx, p.dy);
    }
    outer.close();
    canvas.drawShadow(outer, accent.withValues(alpha: 0.7), 14, false);
    canvas.drawPath(
      outer,
      Paint()
        ..shader = RadialGradient(
          colors: [Color.lerp(accent, Colors.white, 0.3)!, accent],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r * 0.72,
      Paint()
        ..shader = RadialGradient(
          colors: [Color.lerp(AppColors.night, accent, 0.28)!, AppColors.night],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.72)),
    );
    canvas.drawCircle(
      c,
      r * 0.72,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Color.lerp(accent, Colors.white, 0.4)!.withValues(alpha: 0.8),
    );
    canvas.drawCircle(
      c,
      r * 0.62,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = accent.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(_SealPainter old) => old.accent != accent;
}

/// O selo cai do alto e carimba em [landAt] do [beat]: onda de choque e um
/// tremor curto.
class StampIn extends StatelessWidget {
  final Animation<double> beat;
  final Widget child;
  final double size;
  final Color accent;

  static const landAt = 0.26;

  const StampIn({
    super.key,
    required this.beat,
    required this.child,
    required this.size,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: beat,
    builder: (context, _) {
      final t = beat.value;
      final fall = Curves.easeInCubic.transform(_interval(t, 0.04, landAt));
      final wave = _interval(t, landAt, landAt + 0.34);
      final shake = _interval(t, landAt, landAt + 0.14);
      final dx = shake <= 0 || shake >= 1
          ? 0.0
          : math.sin(shake * math.pi * 7) * 7 * (1 - shake);
      return SizedBox(
        width: size * 1.25,
        height: size * 1.25,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            if (wave > 0 && wave < 1)
              Container(
                width: size * (1 + 0.9 * Curves.easeOut.transform(wave)),
                height: size * (1 + 0.9 * Curves.easeOut.transform(wave)),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: accent.withValues(alpha: 0.85 * (1 - wave)),
                    width: 3 * (1 - wave) + 0.5,
                  ),
                ),
              ),
            Transform.translate(
              offset: Offset(dx, 0),
              child: Opacity(
                opacity: fall,
                child: Transform.scale(scale: 2.6 - 1.6 * fall, child: child),
              ),
            ),
          ],
        ),
      );
    },
  );
}

// ── Rostos ───────────────────────────────────────────────────────────────

/// Rosto de quem levou: a foto do perfil (ou letra/retrato, como a pessoa
/// escolheu) com um anel no tom do prêmio.
class MonthFace extends StatelessWidget {
  final MonthWinner winner;
  final String name;
  final double size;
  final Color ring;
  final double ringWidth;

  const MonthFace({
    super.key,
    required this.winner,
    required this.name,
    required this.size,
    required this.ring,
    this.ringWidth = 2.5,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(ringWidth),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: ring,
      boxShadow: [
        BoxShadow(color: ring.withValues(alpha: 0.45), blurRadius: 14),
      ],
    ),
    child: UserAvatar(
      photoUrl: winner.photo,
      name: name,
      radius: size / 2 - ringWidth,
      seed: winner.uid ?? name,
      style: winner.portrait,
      borderColor: Colors.transparent,
    ),
  );
}

/// Rostos lado a lado, um pouco sobrepostos (empate, dupla). Mais de
/// [max]: "+N" no fim.
class MonthFaces extends StatelessWidget {
  final List<MonthWinner> winners;
  final String Function(MonthWinner) nameOf;
  final String me;
  final double size;
  final Color ring;
  final int max;

  const MonthFaces({
    super.key,
    required this.winners,
    required this.nameOf,
    required this.me,
    required this.ring,
    this.size = 64,
    this.max = 4,
  });

  @override
  Widget build(BuildContext context) {
    final shown = winners.take(max).toList();
    final extra = winners.length - shown.length;
    final step = size * 0.78;
    final count = shown.length + (extra > 0 ? 1 : 0);
    return SizedBox(
      width: count == 0 ? 0 : size + step * (count - 1),
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: step * i,
              child: MonthFace(
                winner: shown[i],
                name: nameOf(shown[i]),
                size: size,
                ring: shown[i].uid == me ? AppRoles.reward : ring,
                ringWidth: shown[i].uid == me ? 3.5 : 2.5,
              ),
            ),
          if (extra > 0)
            Positioned(
              left: step * shown.length,
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color.lerp(AppColors.night, ring, 0.4),
                  border: Border.all(color: ring, width: 2.5),
                ),
                child: Text(
                  '+$extra',
                  style: AppTypography.display(
                    size: size * 0.32,
                    exact: true,
                    color: AppColors.textOnDark,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
