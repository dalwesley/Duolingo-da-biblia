import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_language.dart';
import '../models/difficulty.dart';
import '../models/scene_score.dart';
import '../models/steps_rules.g.dart';
import '../services/analytics_service.dart';
import '../services/fornalha_service.dart';
import '../services/intro_prefs.dart';
import '../services/league_service.dart';
import '../services/remote_config_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'cinematic_icon.dart';
import 'cloud_mascot.dart';
import 'intro_dismiss_check.dart';
import 'juntos_stage.dart';
import 'ui_primitives.dart';

/// As quatro partes de Juntos que ganham apresentação.
enum JuntosIntroKind {
  companion(AppIntro.companion),
  challenge(AppIntro.challenge),
  caravan(AppIntro.caravan),
  groups(AppIntro.groups);

  const JuntosIntroKind(this.intro);

  /// A chave dela em [IntroPrefs].
  final AppIntro intro;
}

/// Abre a apresentação de [kind] em tela cheia (como o Ato 1 da Fornalha).
/// Volta quando a pessoa fecha.
Future<void> showJuntosIntro(BuildContext context, JuntosIntroKind kind) async {
  AnalyticsService.instance.logEvent('juntos_intro_view', {'kind': kind.name});
  await Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: AppMotion.gentle,
      reverseTransitionDuration: AppMotion.standard,
      pageBuilder: (_, _, _) => JuntosIntroScreen(kind: kind),
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.enter,
          reverseCurve: AppMotion.exit,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

/// Uma casa da demonstração: rótulo em cima, valor embaixo (opcional).
typedef _Cell = ({String top, String? bottom});

/// O que cada apresentação diz e mostra.
class _IntroCopy {
  const _IntroCopy({
    required this.accent,
    required this.kicker,
    required this.kickerGlyph,
    required this.headline,
    required this.anan,
    required this.lead,
    required this.tiles,
    required this.details,
    required this.demoLabel,
    required this.cells,
    required this.readout,
  });

  final Color accent;
  final String kicker;
  final CinematicGlyph kickerGlyph;
  final String headline;
  final String anan;
  final String lead;
  final List<(CinematicGlyph, String, Color)> tiles;
  final List<String> details;
  final String demoLabel;
  final List<_Cell> cells;

  /// Número grande ao lado do rótulo, conforme quantas casas acenderam.
  final String Function(int lit) readout;

  static _IntroCopy of(BuildContext context, JuntosIntroKind kind) {
    final l10n = context.l10n;
    switch (kind) {
      case JuntosIntroKind.companion:
        final milestones = [
          (
            StepsRules.companionCordGoldThreadDay,
            StepsRules.companionCordMilestone7,
          ),
          (
            StepsRules.companionCordGoldCordDay,
            StepsRules.companionCordMilestone30,
          ),
          (
            StepsRules.companionCordRadiantDay,
            StepsRules.companionCordMilestone100,
          ),
          (
            StepsRules.companionCordYearDay,
            StepsRules.companionCordMilestone365,
          ),
        ];
        return _IntroCopy(
          accent: AppRoles.presence,
          kicker: l10n.juntosTabCompanion,
          kickerGlyph: CinematicGlyph.link,
          headline: l10n.juntosIntroCompanionHeadline,
          anan: l10n.juntosIntroCompanionAnan,
          lead: l10n.juntosIntroCompanionLead,
          tiles: [
            (
              CinematicGlyph.chain,
              l10n.juntosIntroCompanionTileDay,
              AppRoles.presence,
            ),
            (
              CinematicGlyph.calendar,
              l10n.juntosIntroCompanionTileMonth,
              AppRoles.navTrails,
            ),
            (
              CinematicGlyph.crown,
              l10n.juntosIntroCompanionTileLong,
              AppRoles.reward,
            ),
          ],
          details: [
            l10n.juntosIntroCompanionTileDayDetail(
              StepsRules.companionCordDayReward,
            ),
            l10n.juntosIntroCompanionTileMonthDetail(
              StepsRules.companionCordMonthStartStep,
              StepsRules.companionCordMonthStartStep * 2,
              StepsRules.companionCordMonthStartMax,
            ),
            l10n.juntosIntroCompanionTileLongDetail(
              StepsRules.companionCordMilestone365,
            ),
          ],
          demoLabel: l10n.juntosIntroCompanionDemoLabel,
          cells: [
            for (final m in milestones)
              (
                top: l10n.juntosIntroDays(m.$1),
                bottom: l10n.juntosIntroStepsShort(m.$2),
              ),
          ],
          readout: (lit) => lit == 0
              ? '0'
              : l10n.juntosIntroStepsShort(milestones[lit - 1].$2),
        );
      case JuntosIntroKind.challenge:
        final letter = DateFormat.EEEEE(l10n.localeName);
        // Segunda a domingo de uma semana qualquer (5 a 11 de jan. de 2026).
        final days = [
          for (var i = 0; i < 7; i++)
            letter.format(DateTime.utc(2026, 1, 5 + i, 12)).toUpperCase(),
        ];
        return _IntroCopy(
          accent: AppRoles.navTrails,
          kicker: l10n.juntosTabChallenge,
          kickerGlyph: CinematicGlyph.sword,
          headline: l10n.juntosIntroChallengeHeadline,
          anan: l10n.juntosIntroChallengeAnan,
          lead: l10n.juntosIntroChallengeLead,
          tiles: [
            (
              CinematicGlyph.book,
              l10n.juntosIntroChallengeTileScenes,
              AppRoles.navTrails,
            ),
            (
              CinematicGlyph.flame,
              l10n.juntosIntroChallengeTileFornalha,
              AppRoles.streak,
            ),
            (
              CinematicGlyph.people,
              l10n.juntosIntroChallengeTileWho,
              AppRoles.presence,
            ),
          ],
          details: [
            // Teto do dobro: a cena no modo mais alto.
            l10n.juntosIntroChallengeTileScenesDetail(
              SceneScore.maxSteps(
                SceneScore.sceneQuestions,
                TrailDifficulty.values.last.id,
              ),
            ),
            l10n.juntosIntroChallengeTileFornalhaDetail(_fornalhaTomorrowMax()),
            l10n.juntosIntroChallengeTileWhoDetail,
          ],
          demoLabel: l10n.juntosIntroChallengeDemoLabel,
          cells: [for (final d in days) (top: d, bottom: null)],
          readout: (lit) => lit >= days.length ? '2×' : '1×',
        );
      case JuntosIntroKind.caravan:
        final stops = [
          l10n.caravanStop1,
          l10n.caravanStop2,
          l10n.caravanArrival,
        ];
        return _IntroCopy(
          accent: AppRoles.navTogether,
          kicker: l10n.juntosTabCaravan,
          kickerGlyph: CinematicGlyph.path,
          headline: l10n.juntosIntroCaravanHeadline,
          anan: l10n.caravanAnanSaying3,
          lead: l10n.juntosIntroCaravanLead,
          tiles: [
            (
              CinematicGlyph.podium,
              l10n.juntosIntroCaravanTileRank,
              AppRoles.navTrails,
            ),
            (
              CinematicGlyph.gift,
              l10n.juntosIntroCaravanTilePostcard,
              AppRoles.reward,
            ),
            (
              CinematicGlyph.rise,
              l10n.juntosIntroCaravanTileLevel,
              AppRoles.presence,
            ),
          ],
          details: [
            l10n.juntosIntroCaravanTileRankDetail,
            l10n.juntosIntroCaravanTilePostcardDetail(
              LeagueService.goalMinScenes,
            ),
            l10n.juntosIntroCaravanTileLevelDetail(
              LeagueService.steadyWeekScenes,
              LeagueService.steadyWeeksToRise,
            ),
          ],
          demoLabel: l10n.juntosIntroCaravanDemoLabel,
          cells: [for (final s in stops) (top: s, bottom: null)],
          readout: (lit) => '$lit/${stops.length}',
        );
      case JuntosIntroKind.groups:
        final chest = RemoteConfigService.instance.roomChestBonusSteps;
        const seats = 6;
        return _IntroCopy(
          accent: AppRoles.navBible,
          kicker: l10n.juntosTabGroups,
          kickerGlyph: CinematicGlyph.people,
          headline: l10n.juntosRoomsEmptyTitle,
          anan: l10n.juntosIntroGroupsAnan,
          lead: l10n.juntosIntroGroupsLead,
          tiles: [
            (
              CinematicGlyph.target,
              l10n.juntosIntroGroupsTileWeek,
              AppRoles.navBible,
            ),
            (CinematicGlyph.gift, l10n.juntosRoomBenefitChest, AppRoles.reward),
            (
              CinematicGlyph.seal,
              l10n.juntosIntroGroupsTileSeal,
              AppRoles.presence,
            ),
          ],
          details: [
            l10n.juntosIntroGroupsTileWeekDetail,
            l10n.juntosRoomBenefitChestDetail(chest),
            l10n.juntosIntroGroupsTileSealDetail,
          ],
          demoLabel: l10n.juntosIntroGroupsDemoLabel,
          cells: [for (var i = 1; i <= seats; i++) (top: '$i', bottom: null)],
          readout: (lit) =>
              lit * 2 >= seats ? l10n.juntosIntroStepsShort(chest) : '0',
        );
    }
  }
}

/// A apresentação: o Anan conta o que é, as regras em fichas e uma
/// demonstração em laço. Sempre noite, no tom da aba.
class JuntosIntroScreen extends StatefulWidget {
  const JuntosIntroScreen({super.key, required this.kind});

  final JuntosIntroKind kind;

  @override
  State<JuntosIntroScreen> createState() => _JuntosIntroScreenState();
}

class _JuntosIntroScreenState extends State<JuntosIntroScreen>
    with TickerProviderStateMixin {
  static const _night = Color(0xFF070B12);

  /// Luz do fundo respirando (laço).
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  /// Abertura: o texto entra em cascata.
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _glow.stop();
      _open.value = 1;
    } else {
      if (!_glow.isAnimating) _glow.repeat();
      if (_open.value == 0 && !_open.isAnimating) _open.forward();
    }
  }

  @override
  void dispose() {
    _glow.dispose();
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = AppearanceStyle.resolve(AppearanceMode.night);
    final copy = _IntroCopy.of(context, widget.kind);
    final accent = copy.accent;

    return Appearance(
      style: ink,
      mode: AppearanceMode.night,
      child: Scaffold(
        backgroundColor: _night,
        body: Stack(
          children: [
            // Luz do tom da aba subindo de baixo, respirando devagar.
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: Listenable.merge([_glow, _open]),
                  builder: (context, _) {
                    final opened = Curves.easeOutCubic.transform(_open.value);
                    final breath =
                        0.5 + 0.5 * math.sin(_glow.value * 2 * math.pi);
                    return DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(0, 1.15),
                          radius: 1.25,
                          colors: [
                            accent.withValues(
                              alpha: opened * (0.20 + 0.08 * breath),
                            ),
                            accent.withValues(alpha: opened * 0.05),
                            _night.withValues(alpha: 0),
                          ],
                          stops: const [0, 0.55, 1],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 8, 12, 0),
                      child: AppCloseButton(color: ink.textSecondary),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        // Telas baixas (iPhone SE e afins): Anan e título menores.
                        final compact = box.maxHeight < 600;
                        return SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpace.screen + 4,
                            AppSpace.sm,
                            AppSpace.screen + 4,
                            AppSpace.md,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight:
                                  (box.maxHeight - AppSpace.sm - AppSpace.md)
                                      .clamp(0.0, double.infinity),
                            ),
                            child: IntrinsicHeight(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _rise(
                                    0,
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: _Kicker(
                                        glyph: copy.kickerGlyph,
                                        text: copy.kicker,
                                        accent: accent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _rise(
                                    1,
                                    Row(
                                      children: [
                                        CloudMascot(
                                          face: CloudFace.feliz,
                                          size: compact ? 64 : 80,
                                          reactDelay: const Duration(
                                            milliseconds: 500,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            copy.headline,
                                            style: AppTypography.display(
                                              size: compact ? 29 : 34,
                                              color: ink.text,
                                              height: 1.04,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  _rise(
                                    2,
                                    _AnanSays(
                                      text: copy.anan,
                                      accent: accent,
                                      ink: ink,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _rise(
                                    2,
                                    Text(
                                      copy.lead,
                                      style: AppTypography.body(
                                        size: 15,
                                        height: 1.35,
                                        color: ink.textSecondary,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: compact ? 12 : 16),
                                  const Spacer(),
                                  _rise(
                                    3,
                                    StageSteps(
                                      steps: copy.tiles,
                                      details: copy.details,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  _rise(
                                    4,
                                    _LightDemo(
                                      label: copy.demoLabel,
                                      cells: copy.cells,
                                      readout: copy.readout,
                                      accent: accent,
                                      ink: ink,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Spacer(),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.screen,
                      AppSpace.sm,
                      AppSpace.screen,
                      AppSpace.lg,
                    ),
                    child: _rise(
                      6,
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          IntroDismissCheck(
                            intro: widget.kind.intro,
                            accent: accent,
                          ),
                          const SizedBox(height: AppSpace.sm),
                          CopperCta(
                            label: l10n.juntosIntroCta,
                            leading: CinematicGlyph.people,
                            trailing: null,
                            expanded: true,
                            onTap: () => Navigator.of(context).maybePop(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Cascata da abertura: cada bloco sobe e aparece 60 ms depois do anterior.
  Widget _rise(int i, Widget child) {
    const total = 1200;
    final interval = Interval(
      (i * 60) / total,
      (((i * 60) + 480) / total).clamp(0.0, 1.0),
      curve: AppMotion.enter,
    );
    return AnimatedBuilder(
      animation: _open,
      builder: (context, child) {
        final v = interval.transform(_open.value);
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - v)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Selo do topo: o ícone e o nome da aba, no tom dela.
class _Kicker extends StatelessWidget {
  const _Kicker({
    required this.glyph,
    required this.text,
    required this.accent,
  });

  final CinematicGlyph glyph;
  final String text;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 5, 12, 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        color: accent.withValues(alpha: 0.14),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CinematicIcon(glyph: glyph, size: 14, accent: accent, framed: false),
          const SizedBox(width: 6),
          Text(
            text.toUpperCase(),
            style: AppTypography.label(
              size: 11,
              letterSpacing: 1.6,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

/// O Anan fala: balão com a ponta virada para ele, logo acima.
class _AnanSays extends StatelessWidget {
  const _AnanSays({
    required this.text,
    required this.accent,
    required this.ink,
  });

  final String text;
  final Color accent;
  final AppearanceStyle ink;

  static const _fill = Color(0xFF0F1622);

  @override
  Widget build(BuildContext context) {
    final border = accent.withValues(alpha: 0.38);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(13, 9, 13, 10),
            decoration: BoxDecoration(
              color: _fill,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Text(
              text,
              style: AppTypography.body(
                size: 14,
                height: 1.35,
                color: ink.text,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
          ),
        ),
        // Ponta centrada sob o Anan.
        Positioned(
          left: 32,
          top: 0,
          child: CustomPaint(
            size: const Size(16, 9),
            painter: _BubbleTail(fill: _fill, border: border),
          ),
        ),
      ],
    );
  }
}

class _BubbleTail extends CustomPainter {
  const _BubbleTail({required this.fill, required this.border});

  final Color fill;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    // Desce 1 px para cobrir a borda do balão sob a ponta.
    final path = Path()
      ..moveTo(0, size.height + 1)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height + 1)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height)
        ..lineTo(size.width / 2, 0)
        ..lineTo(size.width, size.height),
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_BubbleTail old) =>
      old.fill != fill || old.border != border;
}

/// A regra ensinada por animação: as casas acendem uma a uma, a última
/// em ouro, o número ao lado acompanha; pausa e recomeça.
/// Movimento reduzido: tudo já aparece aceso.
class _LightDemo extends StatefulWidget {
  const _LightDemo({
    required this.label,
    required this.cells,
    required this.readout,
    required this.accent,
    required this.ink,
  });

  final String label;
  final List<_Cell> cells;
  final String Function(int lit) readout;
  final Color accent;
  final AppearanceStyle ink;

  @override
  State<_LightDemo> createState() => _LightDemoState();
}

class _LightDemoState extends State<_LightDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _loop.stop();
      _loop.value = 0.85;
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  /// Quantas casas estão acesas neste ponto do laço: acendem entre 10% e
  /// 70%, ficam acesas até 92% e apagam juntas.
  int _litAt(double t) {
    final n = widget.cells.length;
    if (t >= 0.92 || n == 0) return 0;
    final step = 0.6 / n;
    var lit = 0;
    for (var i = 0; i < n; i++) {
      if (t >= 0.1 + i * step) lit++;
    }
    return lit;
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.cells.length;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _loop,
        builder: (context, _) {
          final lit = _litAt(_loop.value);
          final full = lit == n;
          final readColor = full ? AppRoles.reward : widget.accent;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: SectionLabel(
                      widget.label,
                      size: 11,
                      color: widget.accent,
                      maxLines: 1,
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: AppMotion.quick,
                    transitionBuilder: (child, a) => ScaleTransition(
                      scale: Tween(begin: 0.7, end: 1.0).animate(
                        CurvedAnimation(parent: a, curve: AppMotion.pop),
                      ),
                      child: FadeTransition(opacity: a, child: child),
                    ),
                    child: Text(
                      widget.readout(lit),
                      key: ValueKey(widget.readout(lit)),
                      style: AppTypography.display(
                        size: 22,
                        color: readColor,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = 0; i < n; i++) ...[
                    if (i > 0) const SizedBox(width: 5),
                    Expanded(
                      child: _cell(
                        widget.cells[i],
                        on: i < lit,
                        last: i == n - 1,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _cell(_Cell cell, {required bool on, required bool last}) {
    final ink = widget.ink;
    final tone = last ? AppRoles.reward : widget.accent;
    final onInk = const Color(0xFF0B1118);
    final hasBottom = cell.bottom != null;
    return AnimatedScale(
      scale: on ? 1 : 0.94,
      duration: AppMotion.standard,
      curve: AppMotion.pop,
      child: AnimatedContainer(
        duration: AppMotion.standard,
        curve: AppMotion.enter,
        height: hasBottom ? 46 : 30,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: on
              ? LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [tone, Color.lerp(tone, Colors.white, 0.55)!],
                )
              : null,
          color: on ? null : ink.text.withValues(alpha: 0.10),
          border: Border.all(
            color: on
                ? Colors.transparent
                : last
                ? AppRoles.reward.withValues(alpha: 0.6)
                : ink.text.withValues(alpha: 0.22),
          ),
          boxShadow: on
              ? [BoxShadow(color: tone.withValues(alpha: 0.5), blurRadius: 12)]
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                cell.top,
                maxLines: 1,
                style: AppTypography.body(
                  size: 12,
                  weight: FontWeight.w800,
                  color: on ? onInk : ink.text.withValues(alpha: 0.75),
                ),
              ),
              if (hasBottom)
                Text(
                  cell.bottom!,
                  maxLines: 1,
                  style: AppTypography.body(
                    size: 11,
                    weight: FontWeight.w700,
                    color: on
                        ? onInk.withValues(alpha: 0.8)
                        : ink.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Teto de passos da Fornalha de amanhã (o que o Desafio dobra): dia comum,
/// acertos × 10; domingo, as 6 comuns × 20 mais a de fogo no maior
/// multiplicador (o domingo aceso ainda sobe um antes do fogo).
int _fornalhaTomorrowMax() {
  final tomorrow = (FornalhaWeek.weekdayOf(FornalhaService.dayKey()) + 1) % 7;
  if (tomorrow == 6) {
    return FornalhaWeek.sundayPlain * FornalhaWeek.sundayStepsPerCorrect +
        FornalhaWeek.fireStepsPerX * FornalhaWeek.maxHeat;
  }
  return FornalhaWeek.weekdayQuestions * FornalhaWeek.stepsPerCorrect;
}
