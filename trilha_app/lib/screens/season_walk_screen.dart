import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/question_bank.dart';
import '../data/season_walk_catalog.dart';
import '../data/trail_art.dart';
import '../l10n/app_language.dart';
import '../models/advent_prize.dart';
import '../models/difficulty.dart';
import '../models/season_walk.dart';
import '../models/trail.dart';
import '../services/analytics_service.dart';
import '../services/content_catalog_service.dart';
import '../services/progress_service.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/layout_utils.dart';
import '../utils/liturgical_calendar.dart';
import '../widgets/act_feel.dart';
import '../widgets/advent_prize_card.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/cloud_mascot.dart';
import '../widgets/home_brand_backdrop.dart';
import '../widgets/immersive_background.dart';
import '../widgets/journey_station_card.dart';
import '../widgets/relic_panel.dart';
import '../widgets/season_countdown.dart';
import '../widgets/top_bar.dart';
import '../widgets/ui_primitives.dart';
import '../widgets/winding_trail.dart';
import 'lesson_screen.dart';
import 'paywall_screen.dart';

/// Dia 4+ sem Peregrino+ abre o paywall. Com loja desligada, [plusFeaturesOpen]
/// segue verdadeiro e a temporada continua aberta.
void openSeasonPaywall(BuildContext context) {
  final sub = context.read<SubscriptionService>();
  AnalyticsService.instance.logPlusFeatureOpen(
    feature: 'season_walk',
    hasPlus: sub.hasPlus,
  );
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const PaywallScreen(source: 'season_walk'),
    ),
  );
}

void openSeasonWalk(BuildContext context) {
  final progress = context.read<ProgressService>();
  final today = progress.seasonToday;
  final campaign = SeasonWalkCatalog.current(today);
  final index = campaign.dayIndexOn(today);
  final plusOpen = context.read<SubscriptionService>().plusFeaturesOpen;
  if (index != null &&
      SeasonWalkAccess.needsPlusDay(index, campaignId: campaign.id) &&
      !plusOpen) {
    openSeasonPaywall(context);
    return;
  }
  final mode = progress.settings.appearanceMode;
  final appearance = AppearanceStyle.resolve(mode);
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (ctx) => Appearance(
        mode: mode,
        style: appearance,
        child: const SeasonWalkScreen(),
      ),
    ),
  );
}

/// Cor da estação (Advento = roxo litúrgico do app).
Color _seasonAccent(SeasonWalkCampaign campaign) => LiturgicalCalendar.accentOf(
  campaign.kind == SeasonWalkKind.advent
      ? LiturgicalSeason.advent
      : LiturgicalSeason.lent,
);

/// Nome da vela da coroa por semana (Esperança, Paz, Alegria, Amor).
/// Fora do Advento, null: a semana fica só com o número.
String? _candleName(BuildContext context, SeasonWalkCampaign c, int week) {
  if (c.kind != SeasonWalkKind.advent) return null;
  final l10n = context.l10n;
  return switch (week) {
    0 => l10n.seasonCandleHope,
    1 => l10n.seasonCandlePeace,
    2 => l10n.seasonCandleJoy,
    3 => l10n.seasonCandleLove,
    _ => null,
  };
}

String _weekTitle(BuildContext context, SeasonWalkCampaign c, int week) {
  final candle = _candleName(context, c, week);
  return candle == null
      ? context.l10n.seasonWeek(week + 1)
      : context.l10n.seasonWeekCandle(week + 1, candle);
}

/// Estado de um dia na tela — o mesmo para a trilha e o card de hoje.
class _DayView {
  final SeasonWalkDay day;
  final SeasonWalkAccess access;
  final bool done;
  final bool isToday;

  const _DayView({
    required this.day,
    required this.access,
    required this.done,
    required this.isToday,
  });

  /// Passou, abre e ainda não foi caminhado.
  bool get missed => !done && !isToday && access.playable;
}

_DayView _viewOf({
  required ProgressService progress,
  required SeasonWalkCampaign campaign,
  required SeasonWalkDay day,
  required DateTime today,
  required int? todayIndex,
  required bool plusOpen,
}) {
  final ymd = _ymd(day.dateOn(campaign.start));
  final access = SeasonWalkCatalog.access(
    campaign: campaign,
    index: day.index,
    today: today,
    plusOpen: plusOpen,
  );
  return _DayView(
    day: day,
    access: access,
    // Dia futuro nunca conta como feito: cena já feita na trilha (ou marca
    // do relógio do Laboratório) acendia a semana antes da hora. A cena só
    // vale se feita no dia ou depois — feita meses antes na trilha não
    // conclui o dia da campanha.
    done:
        !access.future &&
        (progress.isWalkDateDone(campaign.id, ymd) ||
            progress.sceneDoneSince(day.missionSlug, ymd)),
    isToday: todayIndex == day.index,
  );
}

String? _dayArt(SeasonWalkDay day) =>
    TrailArt.ofScene(day.trailSlug, day.missionSlug) ??
    TrailArt.of(day.trailSlug);

Future<void> _openDay(
  BuildContext context,
  SeasonWalkCampaign campaign,
  _DayView view,
) async {
  final access = view.access;
  final day = view.day;
  if (access.future) return;
  if (access.needsPlus) {
    openSeasonPaywall(context);
    return;
  }
  if (!access.playable) return;
  ActHaptics.confirm();
  await ContentCatalogService.instance.ensureTrailBank(day.trailSlug);
  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => LessonScreen(
        missionSlug: day.missionSlug,
        skipTrailLock: true,
        plusGateDone: true,
        fromSeasonWalk: true,
      ),
    ),
  );
  if (!context.mounted) return;
  final progress = context.read<ProgressService>();
  final ymd = _ymd(day.dateOn(campaign.start));
  if (progress.sceneDoneSince(day.missionSlug, ymd) || view.done) {
    await progress.markWalkDate(campaign.id, ymd);
  }
}

class SeasonWalkScreen extends StatelessWidget {
  const SeasonWalkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final progress = context.watch<ProgressService>();
    final plusOpen = context.watch<SubscriptionService>().plusFeaturesOpen;
    final today = progress.seasonToday;
    final campaign = SeasonWalkCatalog.current(today);
    final todayIndex = campaign.dayIndexOn(today);
    final accent = _seasonAccent(campaign);
    final views = [
      for (final d in campaign.days)
        _viewOf(
          progress: progress,
          campaign: campaign,
          day: d,
          today: today,
          todayIndex: todayIndex,
          plusOpen: plusOpen,
        ),
    ];
    final mq = MediaQuery.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ImmersiveBackground(
        frameChild: false,
        background: _SeasonBackdrop(style: a, accent: accent),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpace.screen,
                mq.viewPadding.top + AppSpace.sm,
                AppSpace.screen,
                0,
              ),
              child: TopBar(
                inline: true,
                immersive: true,
                title: campaign.title,
                subtitle: campaign.subtitle,
                onBack: () => Navigator.pop(context),
                leadingGlyph: CinematicGlyph.calendar,
              ),
            ),
            Expanded(
              child: ContentFrame(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    0,
                    AppSpace.md,
                    0,
                    AppSpace.xl + mq.viewPadding.bottom,
                  ),
                  children: [
                    _Rise(
                      order: 0,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.screen,
                        ),
                        child: _SeasonHero(
                          campaign: campaign,
                          views: views,
                          today: today,
                          todayIndex: todayIndex,
                          accent: accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.xl),
                    for (var w = 0; w < campaign.weekCount; w++)
                      RepaintBoundary(
                        child: _WeekBlock(
                          campaign: campaign,
                          weekIndex: w,
                          views: views,
                          today: today,
                          todayIndex: todayIndex,
                          accent: accent,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Entrada suave dos blocos do topo (sobe e aparece, em escada).
class _Rise extends StatelessWidget {
  final int order;
  final Widget child;

  const _Rise({required this.order, required this.child});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 520 + order * 120),
      curve: Interval(order * 0.12, 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 18),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Fundo da estação: arte STWAY e um halo roxo vindo do alto.
class _SeasonBackdrop extends StatelessWidget {
  final AppearanceStyle style;
  final Color accent;

  const _SeasonBackdrop({required this.style, required this.accent});

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    return Stack(
      fit: StackFit.expand,
      children: [
        AmbientAtmosphere(phase: style.phase),
        HomeBrandBackdrop(style: style),
        Positioned(
          top: -h * 0.18,
          left: -h * 0.2,
          right: -h * 0.2,
          height: h * 0.75,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    accent.withValues(alpha: style.onDark ? 0.30 : 0.18),
                    accent.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Pintura do topo: no Advento, Belém sob a estrela; fora dele, a arte da
/// estação.
String _heroArt(SeasonWalkCampaign c) => c.kind == SeasonWalkKind.advent
    ? 'assets/art/scene_miqueias-miqueias-02-belem-efrata.jpg'
    : SeasonWalkCatalog.artAsset(c.kind);

/// Topo: a pintura em tela larga com o dia por cima; embaixo, as velas
/// das semanas, a promessa da vela do Natal e o presente do Advento.
class _SeasonHero extends StatelessWidget {
  final SeasonWalkCampaign campaign;
  final List<_DayView> views;
  final DateTime today;
  final int? todayIndex;
  final Color accent;

  const _SeasonHero({
    required this.campaign,
    required this.views,
    required this.today,
    required this.todayIndex,
    required this.accent,
  });

  static const _artHeight = 240.0;

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final morning = a.look == AppearanceLook.morning;
    final accentInk = morning ? a.ink(accent) : accent;
    final total = campaign.length;
    final before = campaign.start.isAfter(today);
    final ended = !before && todayIndex == null;
    final week = todayIndex == null ? null : (todayIndex! - 1) ~/ 7;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final fill = a.cardFill;
    const onArt = Colors.white;

    return GlassCard(
      radius: AppMetrics.heroRadius,
      elevated: true,
      tint: accent,
      glow: 0.6,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          AppMetrics.heroRadius - AppMetrics.cardBorderWidth,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: _artHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    _heroArt(campaign),
                    fit: BoxFit.cover,
                    alignment: const Alignment(0.1, -0.4),
                    cacheWidth: (MediaQuery.sizeOf(context).width * dpr)
                        .round(),
                  ),
                  // Alto escurece um pouco (rótulo); pé funde no card.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.35),
                          Colors.black.withValues(alpha: 0),
                          Colors.black.withValues(alpha: 0.25),
                          fill,
                        ],
                        stops: const [0.0, 0.3, 0.62, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 18,
                    right: 18,
                    top: 16,
                    child: SectionLabel(
                      campaign.isGift
                          ? '${l10n.walkTogetherKicker} · ${l10n.seasonGiftTag}'
                          : l10n.walkTogetherKicker,
                      size: 10,
                      color: onArt.withValues(alpha: 0.85),
                      maxLines: 1,
                    ),
                  ),
                  Positioned(
                    left: 18,
                    right: 18,
                    bottom: 6,
                    child: before
                        ? SeasonCountdown(
                            opens: campaign.start,
                            seasonToday: today,
                            color: a.text,
                            muted: a.textSecondary,
                            accent: accent,
                            large: true,
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (week != null)
                                Text(
                                  _weekTitle(
                                    context,
                                    campaign,
                                    week,
                                  ).toUpperCase(),
                                  style: AppTypography.label(
                                    size: 11,
                                    letterSpacing: 1.6,
                                    color: accentInk,
                                  ),
                                ),
                              const SizedBox(height: 2),
                              Text(
                                ended
                                    ? l10n.seasonEnded
                                    : l10n.seasonDayOf('$todayIndex', total),
                                style: AppTypography.display(
                                  size: 34,
                                  height: 1.0,
                                  color: a.text,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (campaign.kind == SeasonWalkKind.advent) ...[
                    Row(
                      children: [
                        for (var w = 0; w < 4; w++)
                          Expanded(
                            child: _CandleStep(
                              label: _candleName(context, campaign, w) ?? '',
                              lit: ended || (week != null && w <= week),
                              current: week == w,
                              rose: w == 2,
                              accent: accent,
                            ),
                          ),
                      ],
                    ),
                  ],

                  if (AdventPrizeConfig.forCampaign(campaign.id) != null) ...[
                    const SizedBox(height: 16),
                    Divider(height: 1, color: a.text.withValues(alpha: 0.10)),
                    const SizedBox(height: 16),
                    AdventPrizeCard(campaign: campaign, embedded: true),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vela de uma semana: chama acesa (com halo) ou apagada, e o nome.
class _CandleStep extends StatelessWidget {
  final String label;
  final bool lit;
  final bool current;
  final bool rose;
  final Color accent;

  const _CandleStep({
    required this.label,
    required this.lit,
    required this.current,
    required this.rose,
    required this.accent,
  });

  static const _warm = Color(0xFFFFC56B);
  static const _roseTone = Color(0xFFE59AC0);

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final tone = rose ? _roseTone : accent;
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: lit
                ? _warm.withValues(alpha: 0.14)
                : a.text.withValues(alpha: 0.05),
            border: Border.all(
              color: current
                  ? tone
                  : lit
                  ? _warm.withValues(alpha: 0.45)
                  : a.text.withValues(alpha: 0.14),
              width: current ? 1.6 : 1,
            ),
            boxShadow: lit
                ? [
                    BoxShadow(
                      color: _warm.withValues(alpha: current ? 0.45 : 0.25),
                      blurRadius: current ? 16 : 10,
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: CustomPaint(
            size: const Size(14, 20),
            painter: _FlamePainter(
              lit: lit,
              off: a.text.withValues(alpha: 0.28),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.body(
            size: 11,
            weight: current ? FontWeight.w800 : FontWeight.w600,
            color: current
                ? (a.onDark ? tone : a.ink(tone))
                : lit
                ? a.textSecondary
                : a.textFaint,
          ),
        ),
      ],
    );
  }
}

/// Chama em gota: gradiente quente acesa; só o contorno apagada.
class _FlamePainter extends CustomPainter {
  final bool lit;
  final Color off;

  const _FlamePainter({required this.lit, required this.off});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w / 2, 0)
      ..cubicTo(w * 0.62, h * 0.28, w, h * 0.45, w, h * 0.68)
      ..cubicTo(w, h * 0.88, w * 0.78, h, w / 2, h)
      ..cubicTo(w * 0.22, h, 0, h * 0.88, 0, h * 0.68)
      ..cubicTo(0, h * 0.45, w * 0.38, h * 0.28, w / 2, 0)
      ..close();
    if (!lit) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = off,
      );
      return;
    }
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xFFFF8A3D), Color(0xFFFFC56B), Color(0xFFFFF3D6)],
          stops: [0.0, 0.5, 1.0],
        ).createShader(Offset.zero & size),
    );
    // Miolo claro.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, h * 0.74),
        width: w * 0.36,
        height: h * 0.3,
      ),
      Paint()..color = const Color(0xCCFFFBEF),
    );
  }

  @override
  bool shouldRepaint(covariant _FlamePainter old) =>
      old.lit != lit || old.off != off;
}

/// Uma semana: a vela dela no título e os dias numa trilha sinuosa, como
/// o mapa de cada trilha.
class _WeekBlock extends StatelessWidget {
  final SeasonWalkCampaign campaign;
  final int weekIndex;
  final List<_DayView> views;
  final DateTime today;
  final int? todayIndex;
  final Color accent;

  const _WeekBlock({
    required this.campaign,
    required this.weekIndex,
    required this.views,
    required this.today,
    required this.todayIndex,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final progress = context.watch<ProgressService>();
    final weekViews = views.skip(weekIndex * 7).take(7).toList();
    final days = [for (final v in weekViews) v.day];
    final doneCount = weekViews.where((v) => v.done).length;
    // Campanha-presente: a revisão da semana também é de todos.
    final plusOpen =
        context.watch<SubscriptionService>().plusFeaturesOpen ||
        campaign.isGift;
    final weekEnded =
        days.isNotEmpty && !days.last.dateOn(campaign.start).isAfter(today);
    // 1 revisão por dia: o fechamento só é oferecido se esta semana ainda
    // não fechou e nenhuma outra revisão ocupou o dia de hoje.
    final reviewReady =
        weekEnded &&
        doneCount >= (days.length / 2).ceil() &&
        !progress.isSeasonReviewDone(campaign.id, weekIndex) &&
        !progress.isReviewDoneToday;
    final glow = Color.lerp(accent, Colors.white, 0.22)!;
    final track = Color.lerp(
      a.onDark
          ? Color.lerp(a.progressTrack, AppColors.textOnDark, 0.42)!
          : a.text.withValues(alpha: 0.22),
      accent,
      0.32,
    )!;
    final first = weekIndex * 7 + 1;
    final last = first + days.length - 1;
    final hasToday =
        todayIndex != null && todayIndex! >= first && todayIndex! <= last;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
            child: RelicChapter(
              title: _weekTitle(context, campaign, weekIndex),
              accent: accent,
              divided: false,
              trailing: Text(
                '$doneCount/${days.length}',
                style: AppTypography.body(
                  size: 12,
                  weight: FontWeight.w800,
                  color: doneCount == days.length && days.isNotEmpty
                      ? AppRoles.success
                      : a.textFaint,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FlowingWindingTrail(
              walked: accent,
              track: track,
              waveOffset: weekIndex * 7,
              edgeInset: 2,
              showAhead: false,
              walker: hasToday
                  ? const WindingWalker(
                      child: CloudMascot(
                        face: CloudFace.feliz,
                        size: 56,
                        react: false,
                      ),
                    )
                  : null,
              stops: [for (final v in weekViews) _stop(context, v, glow)],
            ),
          ),
          if (reviewReady)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.screen,
                AppSpace.md,
                AppSpace.screen,
                0,
              ),
              child: CopperCta(
                label: plusOpen
                    ? l10n.seasonWeekReview
                    : l10n.weeklyReviewSeePlus,
                expanded: true,
                onTap: () {
                  if (!plusOpen) {
                    openSeasonPaywall(context);
                    return;
                  }
                  final progress = context.read<ProgressService>();
                  final mode = progress.settings.appearanceMode;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => Appearance(
                        mode: mode,
                        style: AppearanceStyle.resolve(mode),
                        child: SeasonWalkReviewScreen(
                          campaign: campaign,
                          weekIndex: weekIndex,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  WindingStop _stop(BuildContext context, _DayView v, Color glow) {
    final l10n = context.l10n;
    final day = v.day;
    final access = v.access;
    final date = day.dateOn(campaign.start);
    final daysUntil = (date.difference(today).inHours / 24).round();
    final current = v.isToday && access.playable && !v.done;
    final state = v.done
        ? JourneyNodeState.completed
        : current
        ? JourneyNodeState.current
        : access.future
        ? JourneyNodeState.locked
        : JourneyNodeState.upcoming;
    final status = access.future
        ? l10n.seasonOpensIn(daysUntil)
        : v.done
        ? l10n.trailsCleared
        : access.needsPlus
        ? l10n.seasonPlusFromDay(SeasonWalkAccess.freeDays + 1)
        : v.missed
        ? l10n.seasonDayMissed
        : day.insight;

    return WindingStop(
      nodeSize: 72,
      // Hoje feito não estende as pegadas até amanhã: o Anan fica no card
      // de hoje em vez de esperar no dia ainda fechado.
      passed: v.done && !v.isToday,
      centerAnchor: true,
      beacon: current,
      child: JourneyStationCard(
        // Futuro: só a trilha (curiosidade, sem entregar a cena).
        title: access.future
            ? SeasonWalkCatalog.trailTeaser(day.trailSlug)
            : day.title,
        eyebrow: l10n.seasonDayOf('${day.index}', campaign.length),
        watermark: '${day.index}',
        glyph: CinematicGlyphResolver.forMission(day.title),
        art: _dayArt(day),
        artVeiled: access.future,
        state: state,
        accent: accent,
        glow: glow,
        chrome: v.done || current ? accent : null,
        plusLocked: access.needsPlus,
        statusLine: status,
        onTap: access.future ? null : () => _openDay(context, campaign, v),
        semanticsLabel: '${l10n.seasonDayLine(day.index, day.title)}. $status',
      ),
    );
  }
}

class SeasonWalkReviewScreen extends StatefulWidget {
  final SeasonWalkCampaign campaign;
  final int weekIndex;

  const SeasonWalkReviewScreen({
    super.key,
    required this.campaign,
    required this.weekIndex,
  });

  @override
  State<SeasonWalkReviewScreen> createState() => _SeasonWalkReviewScreenState();
}

class _SeasonWalkReviewScreenState extends State<SeasonWalkReviewScreen> {
  bool _loading = false;

  List<SeasonWalkDay> get _days => widget.campaign.week(widget.weekIndex);

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    // Gate na própria tela: sem Plus, nada de insights nem perguntas —
    // mesmo se uma rota futura abrir esta revisão direto. Presente abre.
    final plusOpen =
        context.watch<SubscriptionService>().plusFeaturesOpen ||
        widget.campaign.isGift;
    if (!plusOpen) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: ImmersiveBackground(
          frameChild: false,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.screen,
                  ),
                  child: TopBar(
                    title: l10n.seasonWeekReviewTitle(widget.weekIndex + 1),
                    subtitle: widget.campaign.title,
                    onBack: () => Navigator.pop(context),
                    leadingGlyph: CinematicGlyph.scroll,
                  ),
                ),
                Expanded(
                  child: ContentFrame(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpace.screen),
                      child: CopperCta(
                        label: l10n.weeklyReviewSeePlus,
                        expanded: true,
                        onTap: () => openSeasonPaywall(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ImmersiveBackground(
        frameChild: false,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.screen,
                ),
                child: TopBar(
                  title: l10n.seasonWeekReviewTitle(widget.weekIndex + 1),
                  subtitle: widget.campaign.title,
                  onBack: () => Navigator.pop(context),
                  leadingGlyph: CinematicGlyph.scroll,
                ),
              ),
              Expanded(
                child: ContentFrame(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.screen,
                      AppSpace.md,
                      AppSpace.screen,
                      AppSpace.xl,
                    ),
                    children: [
                      RelicChapter(
                        title: l10n.seasonWeekInsightsHeader,
                        divided: false,
                      ),
                      const SizedBox(height: 12),
                      for (final day in _days)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassCard(
                            padding: AppMetrics.cardPaddingCompact,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.seasonDayLine(day.index, day.title),
                                  style: AppTypography.body(
                                    size: 12,
                                    color: a.textFaint,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.seasonTodayInsight(day.insight),
                                  style: AppTypography.title(
                                    size: 14,
                                    color: a.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpace.lg),
                      CopperCta(
                        label: _loading
                            ? l10n.seasonReviewPreparing
                            : l10n.seasonReviewStart,
                        expanded: true,
                        onTap: _loading ? null : _startReview,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startReview() async {
    if (!context.read<SubscriptionService>().plusFeaturesOpen) {
      openSeasonPaywall(context);
      return;
    }
    // 1 revisão por dia: se outra revisão ocupou hoje, esta espera.
    final progress = context.read<ProgressService>();
    if (progress.isReviewDoneToday &&
        !progress.isSeasonReviewDone(widget.campaign.id, widget.weekIndex)) {
      showAppToastFor(
        context,
        message: context.l10n.reviewSlotTaken,
        face: CloudFace.erro,
      );
      return;
    }
    setState(() => _loading = true);
    final slugs = {for (final d in _days) d.trailSlug};
    final ids = <String>[];
    // Sem rede, a revisão sai com o que já está no aparelho (ou avisa que
    // não há perguntas) em vez de girar para sempre.
    try {
      for (final slug in slugs) {
        await ContentCatalogService.instance.ensureTrailBank(slug);
      }
      for (final day in _days) {
        if (ids.length >= 3) break;
        final pool = await QuestionBank.instance.listForMission(
          difficulty:
              TrailDifficulty.fromId(
                progress.difficultyForTrail(day.trailSlug),
              ) ??
              TrailDifficulty.semente,
          moduleTitle: null,
          section: day.missionSlug,
          trailSlug: day.trailSlug,
        );
        if (pool.isEmpty) continue;
        final id = SeasonWalkAccess.pickReviewActId(
          poolIds: pool.map((q) => q.id),
          mistakeIds: progress.mistakeQuestionIds,
          usedIds: progress.usedQuestionIds,
        );
        if (id != null) ids.add(id);
      }
    } catch (e) {
      debugPrint('Revisão da Caminhada: carga incompleta $e');
    }
    if (!mounted) return;
    setState(() => _loading = false);
    if (ids.isEmpty) {
      showAppToastFor(
        context,
        message: context.l10n.seasonReviewEmpty,
        face: CloudFace.erro,
      );
      return;
    }
    final review = Mission(
      slug: 'walk-review-${widget.campaign.id}-${widget.weekIndex}',
      title: context.l10n.seasonReviewMissionTitle,
      intro: context.l10n.seasonReviewMissionIntro,
      type: 'lesson',
      stepsReward: 30,
      questions: const [],
      centralInsight: _days.map((d) => d.insight).take(3).join(' · '),
    );
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LessonScreen(
          missionSlug: review.slug,
          practiceMode: true,
          missionOverride: review,
          questionIdsOverride: ids,
          requiresPlus: true,
        ),
      ),
    );
  }
}

String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
