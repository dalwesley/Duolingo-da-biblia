import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../data/bible_book_intros.dart';
import '../data/chapter_art.dart';
import '../data/guided_reading_plans.dart';
import '../models/bible_reading_plan.dart';
import '../services/analytics_service.dart';
import '../services/bible_reading_plan_service.dart';
import '../services/notification_service.dart';
import '../services/progress_service.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/layout_utils.dart';
import '../widgets/act_feel.dart';
import '../widgets/app_nav_row.dart';
import '../widgets/app_sheet.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/cloud_mascot.dart';
import '../widgets/immersive_background.dart';
import '../widgets/postcard.dart';
import '../widgets/app_segmented_tabs.dart';
import '../widgets/profile_section.dart';
import '../widgets/top_bar.dart';
import '../widgets/ui_primitives.dart';
import 'bible_screen.dart';
import 'paywall_screen.dart';

/// Plano de leitura — canônico ou cronológico, no tempo que couber no dia.
///
/// [setup]: abre na escolha da Bíblia inteira mesmo com um plano ativo
/// (trocar de plano a partir da aba Planos).
class BibleReadingPlanScreen extends StatefulWidget {
  final bool setup;

  const BibleReadingPlanScreen({super.key, this.setup = false});

  @override
  State<BibleReadingPlanScreen> createState() => _BibleReadingPlanScreenState();
}

class _BibleReadingPlanScreenState extends State<BibleReadingPlanScreen> {
  BibleReadingOrder _draftOrder = BibleReadingOrder.canonical;
  int _draftMinutes = 15;

  /// Modo prazo: dias para terminar; os minutos saem do que falta ler.
  int? _draftDeadline;
  DailyReadingPortion? _portion;
  ({
    int totalChapters,
    int remainingChapters,
    double totalMinutes,
    double remainingMinutes,
    int estimatedDays,
  })?
  _preview;
  bool _loading = true;
  late bool _setupMode = widget.setup;

  /// Avanço do plano ativo: capítulos lidos da sequência, ou dias do guiado.
  ({int done, int total})? _progress;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  Future<void> _reload() async {
    // Chamado depois de awaits (_start, _confirmClear, _completeDay): a tela
    // pode já ter saído.
    if (!mounted) return;
    final progress = context.read<ProgressService>();
    final plan = progress.bibleReadingPlan;
    setState(() => _loading = true);

    if (plan.active && !_setupMode) {
      _draftOrder = plan.order;
      _draftMinutes = plan.minutesPerDay;
      final skipped = await progress.syncBibleReadingPlanWithReadChapters();
      if (!mounted) return;
      final synced = progress.bibleReadingPlan;
      final readKeys = progress.readBibleChapters.toSet();
      final guided = GuidedReadingPlan.byId(synced.guidedId);
      final sequence = guided == null
          ? await BibleReadingPlanService.instance.buildSequence(synced.order)
          : null;
      final portion = await BibleReadingPlanService.instance.portionFor(
        plan: synced,
        readKeys: readKeys,
        sequence: sequence,
      );
      if (!mounted) return;
      setState(() {
        _portion = portion;
        _progress = sequence != null
            ? (
                done: sequence
                    .where(
                      (c) => readKeys.contains(
                        ProgressService.bibleChapterKey(c.abbrev, c.chapter),
                      ),
                    )
                    .length,
                total: sequence.length,
              )
            : (done: synced.cursor.clamp(0, guided!.days), total: guided.days);
        _preview = null;
        _loading = false;
      });
      if (skipped > 0 && mounted) {
        showAppToastFor(
          context,
          message: context.l10n.planSkippedChaptersToast(skipped),
          glyph: CinematicGlyph.book,
        );
      }
    } else {
      final preview = await BibleReadingPlanService.instance.previewStats(
        order: _draftOrder,
        minutesPerDay: _draftMinutes,
        readKeys: progress.readBibleChapters.toSet(),
      );
      if (!mounted) return;
      setState(() {
        _portion = null;
        _preview = preview;
        _loading = false;
      });
    }
  }

  Future<void> _refreshPreview() async {
    final progress = context.read<ProgressService>();
    final deadline = _draftDeadline;
    if (deadline != null) {
      // O que falta não depende dos minutos: mede, divide pelo prazo.
      // Mesmo teto que o plano salvo (1 min–6 h); a estimativa mostra os
      // dias reais quando o prazo não cabe.
      final base = await BibleReadingPlanService.instance.previewStats(
        order: _draftOrder,
        minutesPerDay: _draftMinutes,
        readKeys: progress.readBibleChapters.toSet(),
      );
      if (!mounted) return;
      _draftMinutes = (base.remainingMinutes / deadline).ceil().clamp(
        BibleReadingPlan.minMinutesPerDay,
        BibleReadingPlan.maxMinutesPerDay,
      );
    }
    final preview = await BibleReadingPlanService.instance.previewStats(
      order: _draftOrder,
      minutesPerDay: _draftMinutes,
      readKeys: progress.readBibleChapters.toSet(),
    );
    if (!mounted) return;
    setState(() => _preview = preview);
  }

  Future<void> _start() async {
    final progress = context.read<ProgressService>();
    if (progress.bibleReadingPlan.active) {
      final ok = await showAppConfirm(
        context,
        title: context.l10n.planSwitchTitle,
        body: context.l10n.planSwitchBody,
        confirmLabel: context.l10n.modeSwitch,
      );
      if (!ok || !mounted) return;
    }
    await progress.startBibleReadingPlan(
      order: _draftOrder,
      minutesPerDay: _draftMinutes,
    );
    _setupMode = false;
    await _reload();
  }

  /// Plano guiado sem Peregrino+: o paywall; ao voltar, recarrega.
  Future<void> _openPaywall() async {
    final sub = context.read<SubscriptionService>();
    AnalyticsService.instance.logPlusFeatureOpen(
      feature: 'reading_plan',
      hasPlus: sub.hasPlus,
    );
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const PaywallScreen(source: 'reading_plan'),
      ),
    );
    if (!mounted) return;
    await NotificationService.instance.syncFromProgress(
      context.read<ProgressService>(),
    );
    if (mounted) setState(() {});
  }

  Future<void> _setReminder(int? hour) async {
    final progress = context.read<ProgressService>();
    await progress.setBibleReadingReminder(hour);
    await NotificationService.instance.syncFromProgress(progress);
  }

  Future<void> _completeDay() async {
    final portion = _portion;
    if (portion == null || portion.finished || portion.chapters.isEmpty) return;
    await context.read<ProgressService>().completeBibleReadingPortion(
      toCursor: portion.toCursor,
      chapters: [
        for (final c in portion.chapters)
          (abbrev: c.abbrev, chapter: c.chapter),
      ],
    );
    if (!mounted) return;
    final progress = context.read<ProgressService>();
    if (progress.bibleReadingPlan.reminderHour != null) {
      await NotificationService.instance.syncFromProgress(progress);
      if (!mounted) return;
    }
    showAppToastFor(
      context,
      message: context.l10n.planDayDoneToast(portion.chapters.length),
      glyph: CinematicGlyph.book,
    );
    await _reload();
  }

  Future<void> _openChapter(PlanChapterRef chapter) async {
    final today = _portion;
    await BibleReaderScreen.open(
      context,
      '${chapter.bookName} ${chapter.chapter}',
    );
    if (!mounted) return;
    // Leu tudo o de hoje no leitor: o dia fica marcado sozinho. Sem isso o
    // plano da Bíblia inteira pulava os lidos e trazia a porção seguinte.
    final read = context.read<ProgressService>().readBibleChapters.toSet();
    final plan = context.read<ProgressService>().bibleReadingPlan;
    if (today != null &&
        today.chapters.isNotEmpty &&
        !plan.doneToday &&
        today.chapters.every(
          (c) => read.contains(
            ProgressService.bibleChapterKey(c.abbrev, c.chapter),
          ),
        )) {
      return _completeDay();
    }
    await _reload();
  }

  Future<void> _confirmClear() async {
    final ok = await showAppConfirm(
      context,
      title: context.l10n.planEndConfirmTitle,
      body: context.l10n.planEndConfirmBody,
      confirmLabel: context.l10n.planEndConfirmAction,
      danger: true,
    );
    if (!ok || !mounted) return;
    await context.read<ProgressService>().clearBibleReadingPlan();
    if (!mounted) return;
    // Encerrou: volta para a home dos planos (quem abriu esta tela), não
    // para a escolha da Bíblia inteira.
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
      return;
    }
    _draftOrder = BibleReadingOrder.canonical;
    _draftMinutes = 15;
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ProgressService>().settings.appearanceMode;
    final style = AppearanceStyle.resolve(mode);
    final plan = context.watch<ProgressService>().bibleReadingPlan;
    final plusOpen = context.watch<SubscriptionService>().plusFeaturesOpen;
    final showActive = plan.active && !_setupMode;

    return Appearance(
      mode: mode,
      style: style,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: ImmersiveBackground(
          appearance: style,
          frameChild: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpace.screen,
                  MediaQuery.viewPaddingOf(context).top + AppSpace.sm,
                  AppSpace.screen,
                  0,
                ),
                child: TopBar(
                  inline: true,
                  immersive: true,
                  dark: style.onDark,
                  title: context.l10n.planTitle,
                  subtitle: showActive
                      ? (GuidedReadingPlan.byId(
                              plan.guidedId,
                            )?.title(context.l10n) ??
                            plan.order.shortLabel)
                      : context.l10n.planAtYourPace,
                  leadingGlyph: CinematicGlyph.book,
                  onBack: () => Navigator.of(context).pop(),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    0,
                    AppSpace.afterTopBar,
                    0,
                    MediaQuery.viewPaddingOf(context).bottom + AppSpace.xl,
                  ),
                  children: [
                    ContentFrame(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.screen,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_loading)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 48),
                                child: AppSpinner(),
                              )
                            else if (showActive)
                              _ActivePlanBody(
                                plan: plan,
                                portion: _portion,
                                locked: plan.lockedToday(plusOpen: plusOpen),
                                onUnlock: _openPaywall,
                                progress: _progress,
                                onOpen: _openChapter,
                                onComplete: _completeDay,
                                onClear: _confirmClear,
                                onReminder: _setReminder,
                                onMinutesChanged: (m) async {
                                  await context
                                      .read<ProgressService>()
                                      .updateBibleReadingPlanMinutes(m);
                                  await _reload();
                                },
                              )
                            else
                              _SetupPlanBody(
                                order: _draftOrder,
                                minutes: _draftMinutes,
                                preview: _preview,
                                onOrder: (o) {
                                  setState(() => _draftOrder = o);
                                  _refreshPreview();
                                },
                                onMinutes: (m) {
                                  setState(() => _draftMinutes = m);
                                  _refreshPreview();
                                },
                                onStart: _start,
                                deadlineDays: _draftDeadline,
                                onDeadlineMode: (on) {
                                  setState(
                                    () => _draftDeadline = on ? 365 : null,
                                  );
                                  _refreshPreview();
                                },
                                onDeadline: (d) {
                                  setState(() => _draftDeadline = d);
                                  _refreshPreview();
                                },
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
      ),
    );
  }
}

/// Minutos por dia oferecidos; um valor fora da lista (vindo de um prazo)
/// entra no lugar certo para continuar marcado.
const _minuteOptions = [5, 10, 15, 20, 30, 45, 60, 90, 120, 180, 240, 300, 360];

/// "45 min", "1 h", "1 h 30": a partir de uma hora, em horas.
String _duration(AppLocalizations l10n, int minutes) {
  if (minutes < 60) return l10n.planMinutes(minutes);
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '$h h' : '$h h ${m.toString().padLeft(2, '0')}';
}

List<int> _minuteChoices(int current) => _minuteOptions.contains(current)
    ? _minuteOptions
    : ([..._minuteOptions, current]..sort());

/// Prazos oferecidos, em dias: 1, 3, 6 meses; 1, 2, 3 anos.
final _deadlineOptions = [for (var m = 1; m <= 48; m++) (m * 365 / 12).round()];

/// Prazo em dias como "5 meses", "2 anos" ou "1 ano e 3 meses".
String _deadlineLabel(AppLocalizations l10n, int days) {
  final total = (days * 12 / 365).round().clamp(1, 1200);
  final years = total ~/ 12;
  final months = total % 12;
  if (years == 0) return l10n.planDeadlineMonths(months);
  if (months == 0) return l10n.planDeadlineYears(years);
  return l10n.planDeadlineYearsMonths(
    l10n.planDeadlineYears(years),
    l10n.planDeadlineMonths(months),
  );
}

class _SetupPlanBody extends StatelessWidget {
  final BibleReadingOrder order;
  final int minutes;
  final ({
    int totalChapters,
    int remainingChapters,
    double totalMinutes,
    double remainingMinutes,
    int estimatedDays,
  })?
  preview;
  final ValueChanged<BibleReadingOrder> onOrder;
  final ValueChanged<int> onMinutes;
  final VoidCallback onStart;

  /// Prazo escolhido em dias; null = modo "tempo por dia".
  final int? deadlineDays;
  final ValueChanged<bool> onDeadlineMode;
  final ValueChanged<int> onDeadline;

  const _SetupPlanBody({
    required this.order,
    required this.minutes,
    required this.preview,
    required this.onOrder,
    required this.onMinutes,
    required this.onStart,
    required this.deadlineDays,
    required this.onDeadlineMode,
    required this.onDeadline,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final days = preview?.estimatedDays;
    final remainingHours = preview == null
        ? null
        : (preview!.remainingMinutes / 60).round();
    final alreadyRead = preview == null
        ? 0
        : preview!.totalChapters - preview!.remainingChapters;
    final byDeadline = deadlineDays != null;
    final paceText = preview == null
        ? '—'
        : days == null || days == 0
        ? (preview!.remainingChapters == 0 ? l10n.planAllRead : '—')
        : days >= 365
        ? l10n.planApproxMonths((days / 30).round())
        : l10n.planApproxDays(days);
    final remainingText = remainingHours == null
        ? '—'
        : remainingHours == 0
        ? l10n.planApproxMinutes(preview!.remainingMinutes.round())
        : l10n.planApproxHours(remainingHours);

    // Mostrador: um valor grande, um trilho dourado e o resultado ao vivo.
    final stops = byDeadline ? _deadlineOptions : _minuteChoices(minutes);
    final index = byDeadline
        ? _deadlineOptions.indexOf(deadlineDays!).clamp(0, stops.length - 1)
        : stops.indexOf(minutes).clamp(0, stops.length - 1);
    final bigValue = byDeadline
        ? _deadlineLabel(l10n, deadlineDays!)
        : _duration(l10n, minutes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Escolher pelo tempo de cada dia ou pelo prazo para terminar.
        AppSegmentedTabs(
          index: byDeadline ? 1 : 0,
          accent: AppRoles.presence,
          onChanged: (i) => onDeadlineMode(i == 1),
          items: [
            (
              label: l10n.planModeDaily,
              glyph: CinematicGlyph.hourglass,
              mark: null,
              alert: false,
            ),
            (
              label: l10n.planModeDeadline,
              glyph: CinematicGlyph.calendar,
              mark: null,
              alert: false,
            ),
          ],
        ),
        const SizedBox(height: AppSpace.lg),
        Text(
          byDeadline ? l10n.planDeadlineQuestion : l10n.planSetupQuestion,
          style: AppTypography.title(size: 20, color: a.text),
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          byDeadline ? l10n.planDeadlineBody : l10n.planSetupBody,
          style: AppTypography.body(
            size: 14,
            height: 1.45,
            color: a.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        _Dial(
          label: byDeadline ? l10n.planSectionDeadline : l10n.planSectionTime,
          glyph: byDeadline
              ? CinematicGlyph.calendar
              : CinematicGlyph.hourglass,
          value: bigValue,
          index: index,
          count: stops.length,
          minLabel: byDeadline
              ? _deadlineLabel(l10n, stops.first)
              : _duration(l10n, stops.first),
          maxLabel: byDeadline
              ? _deadlineLabel(l10n, stops.last)
              : _duration(l10n, stops.last),
          resultLabel: byDeadline ? l10n.planDailyReading : l10n.planAtYourPace,
          result: byDeadline
              ? (preview == null || preview!.remainingChapters == 0
                    ? '—'
                    : l10n.planApproxMinutesPerDay(_duration(l10n, minutes)))
              : paceText,
          onIndex: (i) =>
              byDeadline ? onDeadline(stops[i]) : onMinutes(stops[i]),
        ),
        const SizedBox(height: AppSpace.md),
        // Rota empurrada: sem cor de aba, o lugar seria cinza. Cada quadro
        // leva o seu tom (Bíblia lilás, estimativa céu).
        ProfileSection(
          accent: AppRoles.navBible,
          glyph: CinematicGlyph.book,
          title: l10n.planSectionOrder,
          lit: true,
          child: _OrderToggle(value: order, onChanged: onOrder),
        ),
        if (preview != null) ...[
          const SizedBox(height: AppSpace.md),
          // Estimativa no quadro padrão: cada linha com o seu tom.
          ProfileSection(
            accent: AppColors.sky,
            glyph: CinematicGlyph.target,
            title: l10n.planEstimate,
            lit: true,
            trailing: SoftBadge(
              text: order.shortLabel,
              accent: AppRoles.navBible,
              glyph: CinematicGlyph.book,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _EstimateRow(
                  tone: AppColors.sky,
                  glyph: CinematicGlyph.hourglass,
                  label: l10n.planRemaining,
                  value: remainingText,
                ),
                const AppNavDivider(),
                _EstimateRow(
                  tone: AppRoles.lamp,
                  glyph: CinematicGlyph.calendar,
                  label: byDeadline
                      ? l10n.planAtYourPace
                      : l10n.planDailyReading,
                  value: byDeadline ? paceText : _duration(l10n, minutes),
                ),
                const AppNavDivider(),
                _EstimateRow(
                  tone: const Color(0xFFB592FF),
                  glyph: CinematicGlyph.book,
                  label: l10n.planPendingChapters,
                  value: '${preview!.remainingChapters}',
                ),
                if (alreadyRead > 0) ...[
                  const AppNavDivider(),
                  _EstimateRow(
                    tone: AppColors.sprout,
                    glyph: CinematicGlyph.check,
                    label: l10n.planAlreadyRead,
                    value: l10n.planChaptersSkipped(alreadyRead),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpace.section),
        CopperCta(
          label: l10n.planStartCta(_duration(l10n, minutes)),
          onTap: onStart,
          trailing: null,
        ),
      ],
    );
  }
}

/// Mostrador do plano: valor grande em serif, trilho dourado com paradas e
/// o resultado logo abaixo, na luz da lâmpada.
class _Dial extends StatelessWidget {
  final String label;
  final CinematicGlyph glyph;
  final String value;
  final int index;
  final int count;
  final String minLabel;
  final String maxLabel;
  final String resultLabel;
  final String result;
  final ValueChanged<int> onIndex;

  const _Dial({
    required this.label,
    required this.glyph,
    required this.value,
    required this.index,
    required this.count,
    required this.minLabel,
    required this.maxLabel,
    required this.resultLabel,
    required this.result,
    required this.onIndex,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    const tone = AppRoles.lamp;
    // Mesmo quadro dos Ajustes/Perfil, aceso na lâmpada.
    return ProfileSection(
      accent: tone,
      glyph: glyph,
      title: label,
      lit: true,
      // Nascer do sol: ouro no alto, brasa no meio, lilás da Bíblia embaixo.
      backdrop: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    tone.withValues(alpha: a.onDark ? 0.26 : 0.2),
                    AppColors.ember.withValues(alpha: a.onDark ? 0.12 : 0.08),
                    AppRoles.navBible.withValues(alpha: a.onDark ? 0.2 : 0.12),
                  ],
                  stops: const [0, 0.5, 1],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 40,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Center(
              child: Container(
                width: 220,
                height: 120,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      tone.withValues(alpha: 0.35),
                      tone.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: AnimatedSwitcher(
              duration: AppMotion.standard,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: ScaleTransition(
                  scale: Tween(begin: 0.92, end: 1.0).animate(anim),
                  child: child,
                ),
              ),
              child: Text(
                value,
                key: ValueKey(value),
                style: AppTypography.display(
                  size: 48,
                  weight: FontWeight.w700,
                  color: a.text,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          // O Anan é o cursor: arrasta ou toca no trilho.
          _AnanTrack(
            index: index,
            count: count,
            semanticsValue: value,
            onIndex: (i) {
              if (i == index) return;
              ActHaptics.tap();
              onIndex(i);
            },
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Text(
                  minLabel,
                  style: AppTypography.body(size: 11, color: a.textFaint),
                ),
                const Spacer(),
                Text(
                  maxLabel,
                  style: AppTypography.body(size: 11, color: a.textFaint),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: tone.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    resultLabel,
                    style: AppTypography.body(size: 13, color: a.textSecondary),
                  ),
                ),
                Text(result, style: AppTypography.title(size: 17, color: tone)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Trilho dourado com o Anan como cursor. Toque ou arraste escolhe a
/// parada mais próxima; leitor de tela usa aumentar/diminuir.
class _AnanTrack extends StatelessWidget {
  final int index;
  final int count;
  final String semanticsValue;
  final ValueChanged<int> onIndex;

  const _AnanTrack({
    required this.index,
    required this.count,
    required this.semanticsValue,
    required this.onIndex,
  });

  static const _anan = 46.0;
  static const _track = 8.0;

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    const tone = AppRoles.lamp;
    final steps = math.max(1, count - 1);
    return Semantics(
      slider: true,
      value: semanticsValue,
      onIncrease: index < count - 1 ? () => onIndex(index + 1) : null,
      onDecrease: index > 0 ? () => onIndex(index - 1) : null,
      child: LayoutBuilder(
        builder: (context, c) {
          final usable = c.maxWidth - _anan;
          final x = usable * index / steps;
          int pick(double dx) =>
              ((dx - _anan / 2) / usable * steps).round().clamp(0, steps);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => onIndex(pick(d.localPosition.dx)),
            onHorizontalDragUpdate: (d) => onIndex(pick(d.localPosition.dx)),
            child: SizedBox(
              height: _anan + 8,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Trilho apagado.
                  Positioned(
                    left: _anan / 2,
                    right: _anan / 2,
                    top: (_anan + 8 - _track) / 2,
                    height: _track,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: a.progressTrack,
                        borderRadius: BorderRadius.circular(_track),
                      ),
                    ),
                  ),
                  // Paradas (só quando cabem).
                  if (count <= 16)
                    for (var i = 0; i < count; i++)
                      Positioned(
                        left: _anan / 2 + usable * i / steps - 2,
                        top: (_anan + 8) / 2 - 2,
                        child: Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i <= index
                                ? AppColors.inkOnAccent.withValues(alpha: 0.4)
                                : a.textFaint.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                  // Trecho aceso, até o Anan.
                  AnimatedPositioned(
                    duration: AppMotion.quick,
                    curve: AppMotion.settle,
                    left: _anan / 2,
                    width: x,
                    top: (_anan + 8 - _track) / 2,
                    height: _track,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.accentSoft, tone],
                        ),
                        borderRadius: BorderRadius.circular(_track),
                        boxShadow: [
                          BoxShadow(
                            color: tone.withValues(alpha: 0.5),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedPositioned(
                    duration: AppMotion.quick,
                    curve: AppMotion.settle,
                    left: x,
                    top: 0,
                    child: const IgnorePointer(
                      child: CloudMascot(
                        face: CloudFace.feliz,
                        size: _anan,
                        react: false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Linha da estimativa: o desenho das linhas dos Ajustes, com o número
/// no lugar da seta.
class _EstimateRow extends StatelessWidget {
  final Color tone;
  final CinematicGlyph glyph;
  final String label;
  final String value;

  const _EstimateRow({
    required this.tone,
    required this.glyph,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          CinematicIcon(
            glyph: glyph,
            size: AppMetrics.leadingIcon,
            accent: tone,
            glowing: false,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              label,
              style: AppTypography.title(size: 14, color: a.text),
            ),
          ),
          Text(
            value,
            style: AppTypography.title(
              size: 15,
              color: a.onDark ? tone : a.ink(tone),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivePlanBody extends StatelessWidget {
  final BibleReadingPlan plan;
  final DailyReadingPortion? portion;
  final ({int done, int total})? progress;

  /// Dias grátis gastos e sem Plus: no lugar dos capítulos, o convite.
  final bool locked;
  final VoidCallback onUnlock;
  final ValueChanged<PlanChapterRef> onOpen;
  final VoidCallback onComplete;
  final VoidCallback onClear;
  final ValueChanged<int> onMinutesChanged;
  final ValueChanged<int?> onReminder;

  const _ActivePlanBody({
    required this.plan,
    required this.portion,
    required this.progress,
    required this.locked,
    required this.onUnlock,
    required this.onOpen,
    required this.onComplete,
    required this.onClear,
    required this.onMinutesChanged,
    required this.onReminder,
  });

  static const _reminderHours = [6, 7, 8, 12, 19, 21];

  Future<void> _pickReminder(BuildContext context) async {
    final l10n = context.l10n;
    // -1 = desligado; null = fechou sem escolher.
    final picked = await showAppSheet<int>(
      context,
      builder: (sheet) {
        final a = Appearance.of(sheet);
        Widget option(int value, String label) {
          final on = (plan.reminderHour ?? -1) == value;
          return InkWell(
            onTap: () => Navigator.of(sheet).pop(value),
            borderRadius: BorderRadius.circular(AppRadii.sm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.title(
                        size: 15,
                        color: on ? a.text : a.textSecondary,
                      ),
                    ),
                  ),
                  if (on)
                    CinematicIcon(
                      glyph: CinematicGlyph.check,
                      size: AppMetrics.iconMd,
                      accent: a.selected,
                      framed: false,
                    ),
                ],
              ),
            ),
          );
        }

        return AppSheetPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSheetHeader(
                title: l10n.planReminderHeader,
                subtitle: l10n.planReminderBody,
                cloud: false,
              ),
              const SizedBox(height: AppSpace.sm),
              option(-1, l10n.planReminderOff),
              for (final h in _reminderHours) ...[
                const ListDivider(),
                option(h, l10n.planReminderHour(h.toString().padLeft(2, '0'))),
              ],
            ],
          ),
        );
      },
    );
    if (picked == null) return;
    onReminder(picked < 0 ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final readKeys = context.watch<ProgressService>().readBibleChapters.toSet();
    final p = portion;
    final doneToday = plan.doneToday;
    final finished = p?.finished == true;
    final guided = GuidedReadingPlan.byId(plan.guidedId);
    final planLabel = guided?.title(l10n) ?? plan.order.shortLabel;
    final hue = planToneOf(guided?.id);
    final tone = a.onDark ? hue : a.ink(hue);
    final chapters = p == null || finished
        ? const <PlanChapterRef>[]
        : p.chapters;
    bool isRead(PlanChapterRef c) =>
        readKeys.contains(ProgressService.bibleChapterKey(c.abbrev, c.chapter));
    final next = chapters.where((c) => !isRead(c)).firstOrNull;
    final pr = progress;
    final ratio = pr == null || pr.total == 0 ? 0.0 : pr.done / pr.total;
    final percent = (ratio * 100).floor();

    final eyebrow = finished || doneToday
        ? l10n.planDone
        : guided != null
        ? '${l10n.commonToday} · ${l10n.guidedPlanDayOf((plan.cursor + 1).clamp(1, guided.days), guided.days)}'
        : '${l10n.commonToday} · ${l10n.planDayNumber(plan.completedDays + 1)}';

    final String headline;
    if (finished) {
      headline = guided != null
          ? l10n.guidedPlanFinished(planLabel)
          : l10n.planBibleFinished;
    } else if (doneToday) {
      headline = l10n.planCardDoneToday;
    } else {
      headline = chapters.isEmpty ? '…' : _rangeLabel(chapters);
    }

    // Progresso só aparece quando já tem algo: 0% não conta nada.
    // No guiado as bolinhas já são o progresso.
    final showProgress = guided == null && pr != null && ratio > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hoje: o que ler e a ação certa para o momento.
        GlassCard(
          radius: AppMetrics.heroRadius,
          tint: hue,
          borderColor: hue.withValues(alpha: 0.55),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // A pintura da leitura do dia (ou da próxima, se já leu).
              if (!finished && chapters.isNotEmpty) ...[
                _PortionArt(chapters: chapters, tone: hue),
                const SizedBox(height: AppSpace.md),
                // O livro do dia, como na Bíblia: o que é e o contexto.
                if (_BookIntro.has(chapters.first)) ...[
                  _BookIntro(chapter: chapters.first),
                  const SizedBox(height: AppSpace.md),
                  const ListDivider(),
                  const SizedBox(height: AppSpace.md),
                ],
              ],
              Row(
                children: [
                  CinematicIcon(
                    glyph: planGlyphOf(guided?.id),
                    size: AppMetrics.leadingIcon,
                    accent: hue,
                    glowing: false,
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: SectionLabel(
                      eyebrow,
                      color: doneToday || finished
                          ? (a.onDark
                                ? AppRoles.success
                                : a.ink(AppRoles.success))
                          : tone,
                      maxLines: 1,
                    ),
                  ),
                  if (doneToday || finished)
                    const CinematicIcon(
                      glyph: CinematicGlyph.check,
                      size: AppMetrics.iconMd,
                      accent: AppRoles.success,
                      framed: false,
                    ),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                headline,
                style: AppTypography.display(
                  size: doneToday || finished ? 22 : 30,
                  color: a.text,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              if (doneToday && !finished)
                Text(
                  l10n.planTodayDoneBody,
                  style: AppTypography.body(
                    size: 13,
                    height: 1.4,
                    color: a.textSecondary,
                  ),
                )
              else if (p != null && !finished && chapters.isNotEmpty)
                Text(
                  l10n.planPortionMeta(
                    p.estimatedMinutes.round().clamp(1, 600),
                    chapters.length,
                  ),
                  style: AppTypography.body(size: 13, color: a.textSecondary),
                ),
              // Vários capítulos: cada um abre o leitor e mostra se já foi.
              if (!locked && !doneToday && chapters.length > 1) ...[
                const SizedBox(height: AppSpace.md),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in chapters)
                      _ChapterChip(
                        chapter: c,
                        read: isRead(c),
                        tone: tone,
                        onTap: () => onOpen(c),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpace.lg),
              if (guided != null)
                _GuidedDaysTracker(plan: plan, def: guided, tone: tone)
              else
                _WeekTracker(plan: plan, tone: tone),
              if (showProgress) ...[
                const SizedBox(height: AppSpace.md),
                Row(
                  children: [
                    Expanded(
                      child: AppProgressBar(
                        value: ratio,
                        color: doneToday || finished ? AppRoles.success : tone,
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Text(
                      '$percent%',
                      style: AppTypography.body(
                        size: 12,
                        weight: FontWeight.w800,
                        color: a.textFaint,
                      ),
                    ),
                  ],
                ),
              ],
              if (locked && chapters.isNotEmpty) ...[
                const SizedBox(height: AppSpace.md),
                Text(
                  l10n.planLockedGuidedBody,
                  style: AppTypography.body(
                    size: 13,
                    height: 1.4,
                    color: a.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                CopperCta(
                  label: l10n.plusNoticeContinue,
                  leading: CinematicGlyph.plus,
                  onTap: onUnlock,
                  trailing: null,
                ),
              ] else if (!doneToday && chapters.isNotEmpty) ...[
                const SizedBox(height: AppSpace.lg),
                // Falta ler: o botão abre o próximo capítulo. Tudo lido:
                // o botão marca o dia.
                if (next != null) ...[
                  CopperCta(
                    label: l10n.planReadChapter(next.label),
                    leading: CinematicGlyph.book,
                    onTap: () => onOpen(next),
                    trailing: null,
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Center(
                    child: TextCta(
                      label: l10n.planAlreadyReadMark,
                      onTap: onComplete,
                    ),
                  ),
                ] else
                  CopperCta(
                    label: l10n.planMarkDayRead,
                    leading: CinematicGlyph.check,
                    onTap: onComplete,
                    trailing: null,
                  ),
              ] else if (doneToday && chapters.isNotEmpty) ...[
                const SizedBox(height: AppSpace.md),
                const ListDivider(),
                const SizedBox(height: AppSpace.sm),
                Row(
                  children: [
                    SectionLabel(l10n.planNextReading),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        _rangeLabel(chapters),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: AppTypography.title(
                          size: 14,
                          color: a.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        // Ajustes: duas linhas, como nos Ajustes do app.
        GlassCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.md,
            vertical: AppSpace.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // No guiado o dia já vem pronto: sem ajuste de tempo.
              if (guided == null) ...[
                _TimeStepperRow(
                  minutes: plan.minutesPerDay,
                  onChanged: onMinutesChanged,
                ),
                const AppNavDivider(),
              ],
              AppNavRow(
                title: l10n.planReminderHeader,
                subtitle: plan.reminderHour == null
                    ? l10n.planReminderOff
                    : l10n.planReminderHour(
                        plan.reminderHour!.toString().padLeft(2, '0'),
                      ),
                glyph: CinematicGlyph.bell,
                accent: AppRoles.lamp,
                onTap: () => _pickReminder(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.md),
        // Botão de verdade, em vermelho: encerrar é uma escolha, não um link.
        GhostCta(
          label: l10n.planEndCta,
          leading: CinematicGlyph.stop,
          danger: true,
          expanded: true,
          onTap: onClear,
        ),
      ],
    );
  }
}

/// "Gênesis 6–8" ou "Mateus 1–3 · Marcos 1": capítulos seguidos viram faixa.
String _rangeLabel(List<PlanChapterRef> day) {
  final parts = <String>[];
  var i = 0;
  while (i < day.length) {
    var j = i;
    while (j + 1 < day.length &&
        day[j + 1].bookIndex == day[i].bookIndex &&
        day[j + 1].chapter == day[j].chapter + 1) {
      j++;
    }
    parts.add(
      j == i
          ? day[i].label
          : '${day[i].bookName} ${day[i].chapter}–${day[j].chapter}',
    );
    i = j + 1;
  }
  return parts.join(' · ');
}

/// Capítulo da leitura de hoje: toque abre; lido leva o check.
class _ChapterChip extends StatelessWidget {
  final PlanChapterRef chapter;
  final bool read;
  final Color tone;
  final VoidCallback onTap;

  const _ChapterChip({
    required this.chapter,
    required this.read,
    required this.tone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final ink = read ? AppRoles.success : tone;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: ink.withValues(alpha: read ? 0.14 : 0.08),
            borderRadius: BorderRadius.circular(AppRadii.sm),
            border: Border.all(color: ink.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (read) ...[
                CinematicIcon(
                  glyph: CinematicGlyph.check,
                  size: AppMetrics.chipIcon,
                  accent: AppRoles.success,
                  framed: false,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                chapter.label,
                style: AppTypography.body(
                  size: 13,
                  weight: FontWeight.w800,
                  color: read ? a.textSecondary : a.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Folga da bolinha de hoje: respira enquanto a leitura não foi feita.
class _Breathing extends StatefulWidget {
  final bool on;
  final Color tone;
  final Widget child;

  /// Brilho em quadrado arredondado (miniatura); null = círculo (bolinha).
  final BorderRadius? radius;

  const _Breathing({
    required this.on,
    required this.tone,
    required this.child,
    this.radius,
  });

  @override
  State<_Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<_Breathing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _Breathing old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final run = widget.on && !MediaQuery.disableAnimationsOf(context);
    if (run && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!run && _c.isAnimating) {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.on) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_c.value);
        return DecoratedBox(
          decoration: BoxDecoration(
            shape: widget.radius == null ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: widget.radius,
            boxShadow: [
              BoxShadow(
                color: widget.tone.withValues(alpha: 0.15 + 0.35 * t),
                blurRadius: 4 + 8 * t,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Uma bolinha de dia: cheia com check (lido), anel (hoje) ou apagada.
/// Ao virar "lido", estoura do centro.
class _DayDot extends StatelessWidget {
  final double size;
  final bool done;
  final bool current;
  final bool breathing;
  final bool selected;
  final Color tone;
  final int order;
  final String? label;
  final VoidCallback onTap;

  const _DayDot({
    required this.size,
    required this.done,
    required this.current,
    required this.breathing,
    required this.selected,
    required this.tone,
    required this.order,
    required this.onTap,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final dot = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done
            ? tone
            : current
            ? tone.withValues(alpha: 0.16)
            : a.progressTrack,
        border: current && !done
            ? Border.all(color: tone, width: 2)
            : selected
            ? Border.all(color: a.text, width: 2)
            : null,
      ),
      child: done && size >= 20
          ? const Icon(
              Icons.check_rounded,
              size: 14,
              color: AppColors.inkOnAccent,
            )
          : label != null
          ? Text(
              label!,
              style: AppTypography.body(
                size: 11,
                weight: FontWeight.w800,
                color: current ? a.text : a.textFaint,
              ),
            )
          : null,
    );
    // Lido: cresce do centro, em onda pela ordem dos dias.
    final popped = done && !still
        ? TweenAnimationBuilder<double>(
            key: const ValueKey('done'),
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 280 + math.min(order, 30) * 18),
            curve: AppMotion.pop,
            builder: (context, v, child) => Transform.scale(
              scale: 0.4 + 0.6 * v.clamp(0.0, 1.2),
              child: child,
            ),
            child: dot,
          )
        : dot;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        ActHaptics.tap();
        onTap();
      },
      child: AnimatedScale(
        scale: selected ? 1.18 : 1,
        duration: AppMotion.quick,
        curve: AppMotion.settle,
        child: _Breathing(on: breathing, tone: tone, child: popped),
      ),
    );
  }
}

/// Faixa com a pintura do capítulo do dia. A pintura de cena só aparece
/// depois que a pessoa faz a cena (é postal); antes, a faixa usa a pintura
/// do livro: o véu é decodificado pequeno e, esticado aqui, vira borrão.
/// Sem pintura nenhuma, nada.
class _PortionArt extends StatelessWidget {
  final List<PlanChapterRef> chapters;
  final Color tone;

  const _PortionArt({required this.chapters, required this.tone});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ChapterArt>(
      future: ChapterArt.load(),
      builder: (context, snap) {
        final art = snap.data;
        final hit = art?.ofDay([
          for (final c in chapters) (book: c.bookIndex, chapter: c.chapter),
        ]);
        final scene = hit?.scene;
        final revealed = context.select(
          (ProgressService p) => scene == null || p.sceneRevealed(scene),
        );
        final shown = revealed ? hit : art?.bookOf(chapters.first.bookIndex);
        if (shown == null) return const SizedBox.shrink();
        return ClipRRect(
          borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
          child: AspectRatio(
            aspectRatio: 2.8,
            child: Image.asset(
              shown.path,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, _, _) =>
                  ColoredBox(color: tone.withValues(alpha: 0.2)),
            ),
          ),
        );
      },
    );
  }
}

/// Apresentação do livro sob a pintura: título, resumo e a ficha
/// (quem, quando, para quem) — o mesmo texto do seletor da Bíblia.
class _BookIntro extends StatelessWidget {
  final PlanChapterRef chapter;

  const _BookIntro({required this.chapter});

  static bool has(PlanChapterRef c) =>
      BibleBookIntros.of(c.abbrev, bookName: c.bookName) != null;

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final intro = BibleBookIntros.of(
      chapter.abbrev,
      bookName: chapter.bookName,
    );
    if (intro == null) return const SizedBox.shrink();
    final who = intro.byTradition
        ? l10n.bibleIntroAuthorByTradition(intro.authorName)
        : intro.authorName;
    Widget meta(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(label, size: 10, color: a.sectionLabel, maxLines: 1),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(
              size: 12,
              height: 1.25,
              weight: FontWeight.w800,
              color: a.text,
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(chapter.bookName, size: 10, maxLines: 1),
        const SizedBox(height: 2),
        Text(intro.title, style: AppTypography.title(size: 17, color: a.text)),
        const SizedBox(height: AppSpace.xs),
        Text(
          intro.summary,
          style: AppTypography.body(
            size: 13,
            height: 1.5,
            color: a.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            meta(l10n.bibleIntroWho, who),
            const SizedBox(width: AppSpace.md),
            meta(l10n.bibleIntroWhen, intro.when),
            const SizedBox(width: AppSpace.md),
            meta(l10n.bibleIntroAudience, intro.audience),
          ],
        ),
      ],
    );
  }
}

/// Um dia como miniatura da pintura do capítulo. Não lido: velada.
/// Lido: revelada, com o check no canto. Pintura de cena é postal: só
/// aparece depois da cena feita; até lá, o dia lido mostra a do livro.
class _DayArtTile extends StatelessWidget {
  final double size;
  final ChapterArtHit? art;
  final ChapterArtHit? bookArt;
  final int day;
  final bool done;
  final bool current;
  final bool breathing;
  final bool selected;
  final Color tone;
  final int order;
  final VoidCallback onTap;

  const _DayArtTile({
    required this.size,
    required this.art,
    required this.bookArt,
    required this.day,
    required this.done,
    required this.current,
    required this.breathing,
    required this.selected,
    required this.tone,
    required this.order,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final scene = art?.scene;
    final sceneOpen = context.select(
      (ProgressService p) => scene == null || p.sceneRevealed(scene),
    );
    final ChapterArtHit? shown;
    final bool veiled;
    if (done) {
      shown = sceneOpen ? art : (bookArt ?? art);
      veiled = !sceneOpen && bookArt == null;
    } else {
      shown = art ?? bookArt;
      veiled = true;
    }
    final radius = BorderRadius.circular(AppRadii.sm);

    final Widget image = shown == null
        ? Container(
            alignment: Alignment.center,
            color: done ? tone : tone.withValues(alpha: 0.14),
            child: Text(
              '$day',
              style: AppTypography.body(
                size: 12,
                weight: FontWeight.w800,
                color: done ? AppColors.inkOnAccent : a.textFaint,
              ),
            ),
          )
        : Opacity(
            opacity: done || current ? 1 : 0.55,
            child: SceneArtImage(
              shown.path,
              veiled: veiled,
              cacheWidth: veiled ? null : (size * dpr).round(),
              errorBuilder: (_, _, _) =>
                  ColoredBox(color: tone.withValues(alpha: 0.2)),
            ),
          );

    final tileBody = SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            image,
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: selected
                      ? a.text
                      : current
                      ? tone
                      : done
                      ? tone.withValues(alpha: 0.7)
                      : a.insetBorder,
                  width: selected || current ? 2 : 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    // O check fica fora do recorte: no canto arredondado ele seria cortado.
    final tile = Stack(
      clipBehavior: Clip.none,
      children: [
        tileBody,
        if (done)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppRoles.success,
                border: Border.all(color: a.cardFill, width: 2),
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 11,
                color: AppColors.inkOnAccent,
              ),
            ),
          ),
      ],
    );

    // Lido: a pintura se abre do centro, em onda pela ordem dos dias.
    final popped = done && !still
        ? TweenAnimationBuilder<double>(
            key: const ValueKey('done'),
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 280 + math.min(order, 30) * 18),
            curve: AppMotion.pop,
            builder: (context, v, child) => Transform.scale(
              scale: 0.6 + 0.4 * v.clamp(0.0, 1.2),
              child: child,
            ),
            child: tile,
          )
        : tile;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        ActHaptics.tap();
        onTap();
      },
      child: AnimatedScale(
        scale: selected ? 1.1 : 1,
        duration: AppMotion.quick,
        curve: AppMotion.settle,
        child: _Breathing(
          on: breathing,
          tone: tone,
          radius: radius,
          child: popped,
        ),
      ),
    );
  }
}

/// Legenda da bolinha tocada: o dia, o que tem nele e o estado.
class _DayCaption extends StatelessWidget {
  final String title;
  final String detail;
  final bool done;

  const _DayCaption({
    required this.title,
    required this.detail,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return AnimatedSwitcher(
      duration: AppMotion.quick,
      child: Row(
        key: ValueKey('$title|$detail|$done'),
        children: [
          if (done) ...[
            const CinematicIcon(
              glyph: CinematicGlyph.check,
              size: AppMetrics.chipIcon,
              accent: AppRoles.success,
              framed: false,
            ),
            const SizedBox(width: 6),
          ],
          Text(title, style: AppTypography.title(size: 13, color: a.text)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(size: 13, color: a.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Plano guiado: uma bolinha por dia, contador e, ao tocar, o que se lê
/// naquele dia.
class _GuidedDaysTracker extends StatefulWidget {
  final BibleReadingPlan plan;
  final GuidedReadingPlan def;
  final Color tone;

  const _GuidedDaysTracker({
    required this.plan,
    required this.def,
    required this.tone,
  });

  @override
  State<_GuidedDaysTracker> createState() => _GuidedDaysTrackerState();
}

class _GuidedDaysTrackerState extends State<_GuidedDaysTracker> {
  late Future<List<List<PlanChapterRef>>> _days = BibleReadingPlanService
      .instance
      .guidedDays(widget.def);
  final Future<ChapterArt> _art = ChapterArt.load();
  int? _selected;

  @override
  void didUpdateWidget(covariant _GuidedDaysTracker old) {
    super.didUpdateWidget(old);
    if (old.def.id != widget.def.id) {
      _days = BibleReadingPlanService.instance.guidedDays(widget.def);
      _selected = null;
    }
    // O dia andou: a legenda volta para o dia corrente.
    if (old.plan.cursor != widget.plan.cursor) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final plan = widget.plan;
    final total = widget.def.days;
    final done = plan.cursor.clamp(0, total);
    final current = done < total ? done : null;
    final focus = _selected ?? current ?? total - 1;
    final big = total <= 31;
    final dot = big ? 24.0 : 14.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: SectionLabel(l10n.planDaysRead)),
            AnimatedSwitcher(
              duration: AppMotion.standard,
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: Tween(
                  begin: 0.7,
                  end: 1.0,
                ).animate(CurvedAnimation(parent: anim, curve: AppMotion.pop)),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Text.rich(
                key: ValueKey(done),
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$done',
                      style: AppTypography.display(
                        size: 20,
                        color: widget.tone,
                      ),
                    ),
                    TextSpan(
                      text: ' / $total',
                      style: AppTypography.body(
                        size: 13,
                        weight: FontWeight.w800,
                        color: a.textFaint,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        // Até um mês: cada dia é a pintura do capítulo, velada até ser lida;
        // lida, ela se revela e ganha o check. Plano longo: bolinhas.
        if (big)
          FutureBuilder<(List<List<PlanChapterRef>>, ChapterArt)>(
            future: _days.then((d) async => (d, await _art)),
            builder: (context, snap) {
              final data = snap.data;
              if (data == null) return SizedBox(height: 44.0 * 3);
              final (days, art) = data;
              return LayoutBuilder(
                builder: (context, c) {
                  const gap = 8.0;
                  const minTile = 36.0;
                  final fit = math.max(
                    1,
                    ((c.maxWidth + gap) / (minTile + gap)).floor(),
                  );
                  // Fileiras iguais: 21 dias viram 3 × 7.
                  final rows = (total / fit).ceil();
                  final perRow = (total / rows).ceil();
                  final tile = math.min(
                    56.0,
                    ((c.maxWidth - (perRow - 1) * gap) / perRow)
                        .floorToDouble(),
                  );
                  final spacing = perRow > 1
                      ? ((c.maxWidth - perRow * tile) / (perRow - 1))
                            .floorToDouble()
                      : 0.0;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: gap,
                    children: [
                      for (var i = 0; i < total; i++)
                        _DayArtTile(
                          size: tile,
                          art: i < days.length
                              ? art.ofDay([
                                  for (final ch in days[i])
                                    (book: ch.bookIndex, chapter: ch.chapter),
                                ])
                              : null,
                          bookArt: i < days.length && days[i].isNotEmpty
                              ? art.bookOf(days[i].first.bookIndex)
                              : null,
                          day: i + 1,
                          done: i < done,
                          current: i == current,
                          breathing: i == current && !plan.doneToday,
                          selected: _selected == i,
                          tone: widget.tone,
                          order: i,
                          onTap: () => setState(
                            () => _selected = _selected == i ? null : i,
                          ),
                        ),
                    ],
                  );
                },
              );
            },
          )
        else
          LayoutBuilder(
            builder: (context, c) {
              const minGap = 6.0;
              final fit = math.max(
                1,
                ((c.maxWidth + minGap) / (dot + minGap)).floor(),
              );
              // Fileiras iguais: 21 dias viram 3 × 7, sem bolinha sozinha
              // na última linha.
              final rows = (total / fit).ceil();
              final perRow = (total / rows).ceil();
              final gap = perRow > 1
                  ? ((c.maxWidth - perRow * dot) / (perRow - 1)).floorToDouble()
                  : 0.0;
              return Wrap(
                spacing: gap,
                runSpacing: big ? 8 : 6,
                children: [
                  for (var i = 0; i < total; i++)
                    _DayDot(
                      size: dot,
                      done: i < done,
                      current: i == current,
                      breathing: i == current && !plan.doneToday,
                      selected: _selected == i,
                      tone: widget.tone,
                      order: i,
                      onTap: () =>
                          setState(() => _selected = _selected == i ? null : i),
                    ),
                ],
              );
            },
          ),
        if (_selected != null) ...[
          const SizedBox(height: AppSpace.sm),
          FutureBuilder<List<List<PlanChapterRef>>>(
            future: _days,
            builder: (context, snap) {
              final days = snap.data;
              final chapters = days == null || focus >= days.length
                  ? const <PlanChapterRef>[]
                  : days[focus];
              return _DayCaption(
                title: l10n.planDayNumber(focus + 1),
                detail: chapters.isEmpty
                    ? ' '
                    : focus > done
                    ? '${_rangeLabel(chapters)} · ${l10n.planDayAhead}'
                    : _rangeLabel(chapters),
                done: focus < done,
              );
            },
          ),
        ],
      ],
    );
  }
}

/// Bíblia inteira (sem fim): a semana até hoje, a sequência de dias e,
/// ao tocar, quanto se leu naquele dia.
class _WeekTracker extends StatefulWidget {
  final BibleReadingPlan plan;
  final Color tone;

  const _WeekTracker({required this.plan, required this.tone});

  @override
  State<_WeekTracker> createState() => _WeekTrackerState();
}

class _WeekTrackerState extends State<_WeekTracker> {
  int? _selected;

  static String _ymd(DateTime d) => d.toIso8601String().substring(0, 10);

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final readOn = context.select((ProgressService p) => p.bibleChapterReadOn);
    // Dias com leitura: capítulo com data ou dia do plano marcado.
    final perDay = <String, int>{};
    for (final d in readOn.values) {
      perDay[d] = (perDay[d] ?? 0) + 1;
    }
    final marked = widget.plan.lastCompletedDay;
    bool readOnDay(String ymd) => (perDay[ymd] ?? 0) > 0 || marked == ymd;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final week = [
      for (var i = 6; i >= 0; i--) ProgressService.addCivilDays(today, -i),
    ];

    // Sequência: conta para trás a partir de hoje (ou de ontem, se hoje
    // ainda não teve leitura).
    var streak = 0;
    var cursor = readOnDay(_ymd(today))
        ? today
        : ProgressService.addCivilDays(today, -1);
    while (readOnDay(_ymd(cursor)) && streak < 3650) {
      streak++;
      cursor = ProgressService.addCivilDays(cursor, -1);
    }

    final locale = l10n.localeName;
    final letter = DateFormat.EEEEE(locale);
    final focus = _selected ?? 6;
    final focusDay = week[focus];
    final focusYmd = _ymd(focusDay);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: SectionLabel(l10n.planThisWeek)),
            if (streak > 0) ...[
              const CinematicIcon(
                glyph: CinematicGlyph.flame,
                size: AppMetrics.chipIcon,
                accent: AppRoles.streak,
                framed: false,
              ),
              const SizedBox(width: 4),
            ],
            AnimatedSwitcher(
              duration: AppMotion.standard,
              child: Text(
                l10n.planStreakDays(streak),
                key: ValueKey(streak),
                style: AppTypography.body(
                  size: 12,
                  weight: FontWeight.w800,
                  color: streak > 0 ? a.text : a.textFaint,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      letter.format(week[i]).toUpperCase(),
                      style: AppTypography.body(
                        size: 11,
                        weight: FontWeight.w800,
                        color: i == 6 ? a.text : a.textFaint,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _DayDot(
                      size: 30,
                      done: readOnDay(_ymd(week[i])),
                      current: i == 6,
                      breathing: i == 6 && !readOnDay(_ymd(week[i])),
                      selected: _selected == i,
                      tone: widget.tone,
                      order: i,
                      label: readOnDay(_ymd(week[i])) ? null : '${week[i].day}',
                      onTap: () =>
                          setState(() => _selected = _selected == i ? null : i),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        _DayCaption(
          title: focus == 6
              ? l10n.commonToday
              : DateFormat.MMMEd(locale).format(focusDay),
          // Marcado sem capítulo datado ("Já li"): conta como feito.
          detail: (perDay[focusYmd] ?? 0) == 0 && marked == focusYmd
              ? l10n.planDone
              : l10n.planChaptersReadOnDay(perDay[focusYmd] ?? 0),
          done: readOnDay(focusYmd),
        ),
      ],
    );
  }
}

/// Tempo por dia: valor no meio, − e + nas pontas. Anda pelas mesmas
/// paradas da escolha do plano.
class _TimeStepperRow extends StatelessWidget {
  final int minutes;
  final ValueChanged<int> onChanged;

  const _TimeStepperRow({required this.minutes, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final choices = _minuteChoices(minutes);
    final i = choices.indexOf(minutes);

    Widget step(IconData icon, String label, int? to) {
      final on = to != null;
      return Semantics(
        button: true,
        label: label,
        enabled: on,
        excludeSemantics: true,
        child: InkWell(
          onTap: on
              ? () {
                  ActHaptics.tap();
                  onChanged(to);
                }
              : null,
          borderRadius: BorderRadius.circular(AppRadii.sm),
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.sm),
              border: Border.all(
                color: a.cardBorder.withValues(alpha: on ? 1 : 0.4),
              ),
            ),
            child: Icon(icon, size: 18, color: on ? a.text : a.textFaint),
          ),
        ),
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          CinematicIcon(
            glyph: CinematicGlyph.hourglass,
            size: AppMetrics.leadingIcon,
            accent: AppRoles.navBible,
            glowing: false,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              l10n.planTimePerDay,
              style: AppTypography.title(size: 14, color: a.text),
            ),
          ),
          step(
            Icons.remove_rounded,
            l10n.planDecreaseTime,
            i > 0 ? choices[i - 1] : null,
          ),
          SizedBox(
            width: 64,
            child: Text(
              _duration(l10n, minutes),
              textAlign: TextAlign.center,
              style: AppTypography.title(size: 15, color: a.text),
            ),
          ),
          step(
            Icons.add_rounded,
            l10n.planIncreaseTime,
            i < choices.length - 1 ? choices[i + 1] : null,
          ),
        ],
      ),
    );
  }
}

class _OrderToggle extends StatelessWidget {
  final BibleReadingOrder value;
  final ValueChanged<BibleReadingOrder> onChanged;

  const _OrderToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const orders = BibleReadingOrder.planOrders;
    return AppSegmentedTabs(
      index: orders.indexOf(value),
      accent: AppRoles.presence,
      onChanged: (i) => onChanged(orders[i]),
      items: [
        for (final o in orders)
          (label: o.shortLabel, glyph: null, mark: null, alert: false),
      ],
    );
  }
}
