import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_language.dart';
import '../l10n/l10n_global.dart';
import '../models/difficulty.dart';
import '../services/analytics_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/difficulty_visuals.dart';
import '../utils/trail_progress.dart';
import 'cinematic_icon.dart';
import 'mode_page.dart';
import 'ui_primitives.dart';

/// Modo de estudo — uma escolha, uma regra, uma aparência.
///
/// - [ModeBanner]: faixa compacta no mapa da trilha; abre [showModePage].
/// - [ModeDescent] (mode_page.dart): os três modos na página de escolha.
/// - [ModeSwitch.select]: a única regra de troca.

/// Estado de um modo para a trilha atual.
class ModeStatus {
  final TrailDifficulty difficulty;
  final bool locked;
  final bool cleared;

  /// Modo que o app está usando agora (sessão ou gravado).
  final bool current;

  /// Modo para onde o app volta ao reabrir — difere de [current] numa
  /// troca só de sessão.
  final bool canonical;

  /// Cenas feitas / total neste modo (0/0 sem trilha carregada).
  final int done;
  final int total;

  const ModeStatus({
    required this.difficulty,
    required this.locked,
    required this.cleared,
    required this.current,
    required this.canonical,
    this.done = 0,
    this.total = 0,
  });

  static List<ModeStatus> forTrail(
    ProgressService progress,
    String slug, {
    List<String> missionSlugs = const [],
  }) {
    final currentId =
        TrailProgress.resolvedDifficultyId(
          slug,
          progress.difficultyForTrail(slug),
        ) ??
        TrailDifficulty.semente.id;
    final canonicalId = progress.canonicalDifficultyId(slug);
    final total = missionSlugs.length;
    // Progresso gravado pertence ao modo em andamento (o canônico).
    final canonicalDone = missionSlugs
        .where(progress.completedMissions.contains)
        .length;
    return [
      for (final d in TrailDifficulty.values)
        () {
          final cleared = progress.hasClearedMode(slug, d.id);
          final canonical = d.id == canonicalId;
          final locked = !progress.isDifficultyUnlocked(slug, d);
          final prevCanonical = d.previous?.id == canonicalId;
          return ModeStatus(
            difficulty: d,
            locked: locked,
            cleared: cleared,
            current: d.id == currentId,
            canonical: canonical,
            total: total,
            done: cleared
                ? total
                : canonical || (locked && prevCanonical)
                ? canonicalDone
                : 0,
          );
        }(),
    ];
  }

  double get fraction => total <= 0 ? 0 : (done / total).clamp(0.0, 1.0);

  /// Selo curto — null quando não há o que dizer.
  String? get badge {
    final l10n = L10n.current;
    if (locked) return l10n.modeBadgeLocked;
    if (current && cleared) return l10n.modeBadgeReview;
    if (current) return l10n.modeBadgeHere;
    if (cleared) return l10n.modeBadgeCleared;
    if (canonical) return l10n.modeBadgeInProgress;
    return null;
  }

  String get lockHint {
    final prev = difficulty.previous;
    return prev == null
        ? L10n.current.modeBadgeLocked
        : L10n.current.modeLockHint(prev.labelPt);
  }

  /// Linha sob a barra de progresso.
  String? get progressLine {
    if (total <= 0) return null;
    final l10n = L10n.current;
    if (locked) {
      final prev = difficulty.previous;
      if (prev == null) return null;
      final left = total - done;
      return left <= 0
          ? l10n.modePrevAlmostDone(prev.labelPt)
          : l10n.modeScenesLeft(left, prev.labelPt);
    }
    if (cleared) return l10n.modeClearedReview;
    if (done == 0) return l10n.modeStartFirstScene;
    return l10n.modeScenesProgress(done, total);
  }
}

class ModeSwitch {
  ModeSwitch._();

  /// Aplica o modo [d] na trilha. Primeira escolha grava; depois, a troca
  /// vale só nesta sessão (ao reabrir, volta ao modo em andamento).
  /// Retorna `true` quando o modo ficou ativo.
  static Future<bool> select(
    BuildContext context, {
    required String trailSlug,
    required TrailDifficulty d,
    List<String> missionSlugs = const [],
  }) async {
    final progress = context.read<ProgressService>();
    if (!progress.isDifficultyUnlocked(trailSlug, d)) return false;
    if (!progress.hasDifficultyForTrail(trailSlug)) {
      await progress.setTrailDifficulty(
        trailSlug,
        d.id,
        missionSlugs: missionSlugs,
      );
    } else if (progress.difficultyForTrail(trailSlug) == d.id) {
      return true;
    } else {
      progress.setSessionTrailDifficulty(
        trailSlug,
        d.id,
        missionSlugs: missionSlugs,
      );
    }
    AnalyticsService.instance.logDifficultyPick(
      trailSlug: trailSlug,
      difficulty: d.id,
    );
    return true;
  }

  /// Rodapé: explica a troca de sessão ou a regra de liberação.
  static String footnote(ProgressService progress, String trailSlug) {
    if (progress.hasSessionDifficulty(trailSlug)) {
      final back = TrailProgress.modeLabel(
        progress.canonicalDifficultyId(trailSlug),
      );
      return L10n.current.modeSessionFootnote(back);
    }
    return L10n.current.modeRuleFootnote;
  }
}

/// Emblema do modo com auréola (faixa do mapa).
class _Halo extends StatelessWidget {
  final TrailDifficulty difficulty;
  final Color accent;
  final double size;

  const _Halo({
    required this.difficulty,
    required this.accent,
    this.size = 112,
  });

  @override
  Widget build(BuildContext context) {
    final onSky = DifficultyVisuals.onSky(accent);
    final core = size * 0.66;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.94,
            height: size * 0.94,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  accent.withValues(alpha: 0.36),
                  accent.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          Container(
            width: core,
            height: core,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.night.withValues(alpha: 0.42),
              border: Border.all(
                color: onSky.withValues(alpha: 0.7),
                width: 1.6,
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.33),
                  blurRadius: size * 0.22,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: CinematicIcon(
              glyph: DifficultyVisuals.glyphFor(difficulty),
              size: core * 0.46,
              accent: onSky,
              framed: false,
              glowing: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  final String text;
  final Color accent;
  final bool solid;

  const _GlassPill({
    required this.text,
    required this.accent,
    required this.solid,
  });

  @override
  Widget build(BuildContext context) {
    // Pílula cheia na cor do modo (tinta escura) ou vidro neutro (chrome).
    final ink = solid ? AppColors.night : Appearance.of(context).text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: solid ? accent : AppRoles.chrome.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: solid
            ? null
            : Border.all(color: AppRoles.chrome.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: AppTypography.label(
              size: 10,
              letterSpacing: 0.4,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Faixa compacta do modo no mapa da trilha — sem cena animada.
class ModeBanner extends StatefulWidget {
  final String trailSlug;
  final String trailTitle;
  final List<String> missionSlugs;

  /// Linha de contexto (ex.: "Observação concluída · o próximo modo é…").
  final String? caption;

  const ModeBanner({
    super.key,
    required this.trailSlug,
    required this.trailTitle,
    this.missionSlugs = const [],
    this.caption,
  });

  @override
  State<ModeBanner> createState() => _ModeBannerState();
}

class _ModeBannerState extends State<ModeBanner> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();
    final statuses = ModeStatus.forTrail(
      progress,
      widget.trailSlug,
      missionSlugs: widget.missionSlugs,
    );
    final current = statuses.firstWhere(
      (s) => s.current,
      orElse: () => statuses.first,
    );
    // Faixa = noite fixa: tinta clara em todos os looks.
    final a = AppearanceStyle.resolve(AppearanceMode.night);
    final d = current.difficulty;
    final accent = DifficultyVisuals.accentFor(d);
    final onSky = DifficultyVisuals.onSky(accent);
    final session = progress.hasSessionDifficulty(widget.trailSlug);
    final line = session
        ? ModeSwitch.footnote(progress, widget.trailSlug)
        : widget.caption ?? current.progressLine;

    return Semantics(
      button: true,
      label: context.l10n.modeBannerSemantics(d.labelPt, d.taglinePt),
      value: line,
      hint: context.l10n.modeBannerHint,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: () => showModePage(
          context,
          trailSlug: widget.trailSlug,
          trailTitle: widget.trailTitle,
          missionSlugs: widget.missionSlugs,
        ),
        child: AnimatedScale(
          scale: _down ? 0.98 : 1,
          duration: AppMotion.quick,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(
                color: onSky.withValues(alpha: 0.45),
                width: 1,
              ),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color.lerp(AppColors.night, accent, 0.22)!,
                  Color.lerp(AppColors.night, accent, 0.08)!,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.14),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Appearance(
              style: a,
              mode: AppearanceMode.night,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                child: Row(
                  children: [
                    _Halo(difficulty: d, accent: accent, size: 40),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.l10n.modeOrdinalBadge(
                              d.ordinalPt,
                              current.badge ?? context.l10n.modeBadgeCurrent,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.label(
                              size: 9,
                              letterSpacing: 1.4,
                              color: onSky.withValues(alpha: 0.9),
                            ),
                          ),
                          Text(
                            d.labelPt,
                            style: AppTypography.display(
                              size: 17,
                              height: 1.1,
                              color: a.text,
                            ),
                          ),
                          if (current.total > 0) ...[
                            const SizedBox(height: 6),
                            _BannerProgress(
                              status: current,
                              accent: accent,
                              line: line,
                            ),
                          ] else if (line != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              line,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.label(
                                size: 10,
                                color: a.textFaint,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _ModeLadder(statuses: statuses),
                        const SizedBox(height: 8),
                        _GlassPill(
                          text: context.l10n.modeSwitch,
                          accent: accent,
                          solid: false,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra fina do banner — sem tween (mapa já carrega pesado).
class _BannerProgress extends StatelessWidget {
  final ModeStatus status;
  final Color accent;
  final String? line;

  const _BannerProgress({
    required this.status,
    required this.accent,
    this.line,
  });

  @override
  Widget build(BuildContext context) {
    final prev = status.difficulty.previous;
    final fill = status.locked && prev != null
        ? DifficultyVisuals.accentFor(prev)
        : accent;
    final text = line ?? status.progressLine;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppProgressBar(value: status.fraction, color: fill, height: 4),
        if (text != null) ...[
          const SizedBox(height: 4),
          Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label(
              size: 10,
              letterSpacing: 0.2,
              color: Appearance.of(context).textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// Os três modos em linha, o atual aceso, com "1 de 3" ao lado — mostra
/// na intro da cena que esta é uma de três leituras do mesmo texto.
class ModeSteps extends StatelessWidget {
  final TrailDifficulty current;

  const ModeSteps({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final n = current.index + 1;
    const count = 3;
    return Semantics(
      label: l10n.modeStepsSemantics(current.labelPt, n, count),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final d in TrailDifficulty.values) ...[
            if (d.index > 0) const SizedBox(width: 4),
            _stepDot(d),
          ],
          const SizedBox(width: 6),
          Text(
            l10n.modeStepsOf(n, count),
            style: AppTypography.label(
              size: 11,
              letterSpacing: 0.4,
              color: a.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepDot(TrailDifficulty d) {
    final accent = DifficultyVisuals.accentFor(d);
    final on = d == current;
    return Container(
      width: on ? 9 : 7,
      height: on ? 9 : 7,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? accent : Colors.transparent,
        border: Border.all(
          color: on ? accent : AppRoles.chrome.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: on
            ? [BoxShadow(color: accent.withValues(alpha: 0.5), blurRadius: 4)]
            : null,
      ),
    );
  }
}

/// Escada vertical dos modos (III no topo): concluído cheio, atual com
/// anel aceso, bloqueado vazado.
class _ModeLadder extends StatelessWidget {
  final List<ModeStatus> statuses;

  const _ModeLadder({required this.statuses});

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = statuses.length - 1; i >= 0; i--) {
      final s = statuses[i];
      final accent = DifficultyVisuals.accentFor(s.difficulty);
      if (i < statuses.length - 1) {
        children.add(
          Container(
            width: 1.5,
            height: 5,
            color: s.cleared
                ? accent.withValues(alpha: 0.8)
                : AppRoles.chrome.withValues(alpha: 0.18),
          ),
        );
      }
      children.add(
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: s.cleared
                ? accent
                : s.current
                ? accent.withValues(alpha: 0.25)
                : Colors.transparent,
            border: Border.all(
              color: s.locked
                  ? AppRoles.chrome.withValues(alpha: 0.25)
                  : accent,
              width: s.current ? 2 : 1.2,
            ),
            boxShadow: s.current
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.5),
                      blurRadius: 5,
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: s.cleared
              ? CinematicIcon(
                  glyph: CinematicGlyph.check,
                  size: 7,
                  accent: DifficultyVisuals.inkOn(s.difficulty),
                  framed: false,
                )
              : null,
        ),
      );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: children);
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Cenas
// ─────────────────────────────────────────────────────────────────────────

/// Cena viva de cada modo. [t] em 0–1 fecha o ciclo sem salto.
///
/// - Observação: amanhecer — feixes de luz e pontos que sobem do chão.
/// - Compreensão: constelação — um pulso percorre e acende as ligações.
/// - Interpretação: profundeza — anéis que se abrem e ondas em camadas.
class ModeScenePainter extends CustomPainter {
  final TrailDifficulty difficulty;
  final Color color;
  final double t;
  final double intensity;
  final double parallax;
  final bool locked;

  ModeScenePainter({
    required this.difficulty,
    required this.color,
    required this.t,
    this.intensity = 1,
    this.parallax = 0,
    this.locked = false,
  });

  static double _frac(double x) => x - x.floorToDouble();
  static const _tau = math.pi * 2;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final base = locked ? 0.12 : 0.34;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: switch (difficulty) {
            TrailDifficulty.semente => [
              Color.lerp(AppColors.night, color, base * 0.25)!,
              Color.lerp(AppColors.night, color, base * 0.9)!,
            ],
            TrailDifficulty.caminhada => [
              Color.lerp(AppColors.night, color, base * 0.55)!,
              Color.lerp(AppColors.night, color, base * 0.2)!,
            ],
            TrailDifficulty.profundezas => [
              Color.lerp(AppColors.night, color, base * 0.7)!,
              Color.lerp(AppColors.night, Colors.black, 0.4)!,
            ],
          },
        ).createShader(rect),
    );
    final k = (locked ? 0.25 : 1.0) * intensity;
    canvas.save();
    canvas.translate(parallax * size.width * 0.12, 0);
    switch (difficulty) {
      case TrailDifficulty.semente:
        _dawn(canvas, size, k);
      case TrailDifficulty.caminhada:
        _constellation(canvas, size, k);
      case TrailDifficulty.profundezas:
        _depths(canvas, size, k);
    }
    canvas.restore();
  }

  void _dawn(Canvas canvas, Size size, double k) {
    final w = size.width;
    final h = size.height;
    // Feixes que abrem do alto e balançam devagar.
    final origin = Offset(w * 0.18, -h * 0.08);
    final sway = math.sin(t * _tau) * 0.05;
    final len = math.max(w, h) * 1.6;
    for (var i = 0; i < 4; i++) {
      final a = 0.55 + i * 0.22 + sway;
      final spread = 0.07 + 0.02 * i;
      final p1 =
          origin + Offset(math.cos(a - spread), math.sin(a - spread)) * len;
      final p2 =
          origin + Offset(math.cos(a + spread), math.sin(a + spread)) * len;
      canvas.drawPath(
        Path()
          ..moveTo(origin.dx, origin.dy)
          ..lineTo(p1.dx, p1.dy)
          ..lineTo(p2.dx, p2.dy)
          ..close(),
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: 0.16 * k),
              color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: origin, radius: len * 0.7)),
      );
    }
    // Chão que brilha.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, h * 1.04),
        width: w * 1.3,
        height: h * 0.42,
      ),
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                color.withValues(alpha: 0.42 * k),
                color.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: Offset(w / 2, h), radius: w * 0.7),
            ),
    );
    // Pontos de luz que sobem.
    final count = (w * h / 3200).clamp(10, 30).round();
    final mote = Color.lerp(color, Colors.white, 0.4)!;
    for (var i = 0; i < count; i++) {
      final x = w * (0.04 + 0.92 * _frac(i * 0.618));
      final speed = (i % 3 + 1).toDouble();
      final p = _frac(t * speed + _frac(i * 0.293));
      final y = h * (1.05 - p * 1.12);
      final dx = math.sin((p * 2 + i * 0.17) * _tau) * 4;
      final alpha = math.sin(p * math.pi) * k;
      final r = 1.0 + 1.8 * _frac(i * 0.731);
      canvas.drawCircle(
        Offset(x + dx, y),
        r * 3,
        Paint()..color = color.withValues(alpha: alpha * 0.14),
      );
      canvas.drawCircle(
        Offset(x + dx, y),
        r,
        Paint()..color = mote.withValues(alpha: alpha * 0.9),
      );
    }
  }

  void _constellation(Canvas canvas, Size size, double k) {
    final w = size.width;
    final h = size.height;
    // Céu de fundo que cintila.
    for (var i = 0; i < 34; i++) {
      final x = w * _frac(i * 0.754 + 0.1);
      final y = h * _frac(i * 0.381 + 0.05);
      final tw = 0.5 + 0.5 * math.sin((t * 2 + _frac(i * 0.47)) * _tau);
      canvas.drawCircle(
        Offset(x, y),
        0.6 + 0.6 * _frac(i * 0.29),
        Paint()..color = Colors.white.withValues(alpha: (0.12 + 0.3 * tw) * k),
      );
    }
    final tall = h > w * 0.8;
    final pts = tall
        ? const [
            Offset(0.14, 0.52),
            Offset(0.34, 0.24),
            Offset(0.52, 0.42),
            Offset(0.70, 0.16),
            Offset(0.86, 0.36),
            Offset(0.66, 0.56),
          ]
        : const [
            Offset(0.40, 0.74),
            Offset(0.52, 0.30),
            Offset(0.64, 0.62),
            Offset(0.76, 0.22),
            Offset(0.90, 0.52),
            Offset(0.98, 0.80),
          ];
    final nodes = [for (final p in pts) Offset(p.dx * w, p.dy * h)];
    final segs = nodes.length - 1;
    // Ciclo: desenha (0–0.7), segura (0.7–0.85), apaga (0.85–1).
    final draw = (t / 0.7).clamp(0.0, 1.0);
    final fade = t < 0.85 ? 1.0 : 1 - (t - 0.85) / 0.15;
    final p = draw * segs;
    final seg = p.floor().clamp(0, segs - 1);
    final local = p - seg;
    final head = Offset.lerp(nodes[seg], nodes[seg + 1], local)!;

    final all = Path()..moveTo(nodes.first.dx, nodes.first.dy);
    for (final n in nodes.skip(1)) {
      all.lineTo(n.dx, n.dy);
    }
    canvas.drawPath(
      all,
      Paint()
        ..color = color.withValues(alpha: 0.16 * k)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );

    final lit = Path()..moveTo(nodes.first.dx, nodes.first.dy);
    for (var i = 1; i <= seg; i++) {
      lit.lineTo(nodes[i].dx, nodes[i].dy);
    }
    lit.lineTo(head.dx, head.dy);
    canvas.drawPath(
      lit,
      Paint()
        ..color = color.withValues(alpha: 0.22 * k * fade)
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      lit,
      Paint()
        ..color = color.withValues(alpha: 0.9 * k * fade)
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    final star = Color.lerp(color, Colors.white, 0.3)!;
    for (var i = 0; i < nodes.length; i++) {
      final reached = i < p + 0.02;
      final pop = reached ? 1 - (p - i).clamp(0.0, 1.0) : 0.0;
      final r = 2.4 + (reached ? 1.2 : 0) + 2.2 * pop;
      canvas.drawCircle(
        nodes[i],
        r * 3,
        Paint()
          ..color = color.withValues(
            alpha: (reached ? 0.22 + 0.3 * pop : 0.05) * k * fade,
          ),
      );
      canvas.drawCircle(
        nodes[i],
        r,
        Paint()
          ..color = (reached ? star : color).withValues(
            alpha: (reached ? 1.0 : 0.4) * k,
          ),
      );
    }
    if (draw < 1) {
      canvas.drawCircle(
        head,
        9,
        Paint()..color = color.withValues(alpha: 0.28 * k),
      );
      canvas.drawCircle(
        head,
        2.6,
        Paint()..color = Colors.white.withValues(alpha: 0.95 * k),
      );
    }
  }

  void _depths(Canvas canvas, Size size, double k) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w * 0.5, h * 0.40);
    // Anéis que se abrem do centro.
    for (var i = 0; i < 4; i++) {
      final p = _frac(t * 2 + i / 4);
      final r = w * (0.08 + 0.62 * AppMotion.enter.transform(p));
      canvas.drawOval(
        Rect.fromCenter(center: c, width: r * 2, height: r * 1.1),
        Paint()
          ..color = color.withValues(alpha: (1 - p) * 0.55 * k)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8 * (1 - p) + 0.4,
      );
    }
    canvas.drawCircle(
      c,
      w * 0.3,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.3 * k),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: w * 0.3)),
    );
    // Ondas em camadas — cada uma com ritmo inteiro (loop limpo).
    for (var layer = 0; layer < 3; layer++) {
      final baseY = h * (0.62 + layer * 0.12);
      final amp = h * (0.035 - layer * 0.008);
      final phase = t * _tau * (layer + 1) * (layer.isEven ? 1 : -1);
      final path = Path()..moveTo(0, h);
      for (var x = 0.0; x <= w + 4; x += 4) {
        final y =
            baseY + math.sin(x / w * _tau * (1.2 + layer * 0.4) + phase) * amp;
        path.lineTo(x, y);
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = Color.lerp(
            color,
            AppColors.night,
            0.45 + layer * 0.18,
          )!.withValues(alpha: (0.34 + layer * 0.16) * k),
      );
    }
    // Partículas que afundam devagar.
    final grain = Color.lerp(color, Colors.white, 0.3)!;
    for (var i = 0; i < 14; i++) {
      final x = w * (0.06 + 0.88 * _frac(i * 0.414));
      final p = _frac(t + _frac(i * 0.57));
      final y = h * (-0.04 + p * 1.08);
      canvas.drawCircle(
        Offset(x + math.sin((p + i * 0.3) * _tau) * 3, y),
        0.8 + _frac(i * 0.63) * 1.2,
        Paint()
          ..color = grain.withValues(alpha: math.sin(p * math.pi) * 0.6 * k),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ModeScenePainter old) =>
      old.t != t ||
      old.intensity != intensity ||
      old.parallax != parallax ||
      old.locked != locked ||
      old.color != color ||
      old.difficulty != difficulty;
}
