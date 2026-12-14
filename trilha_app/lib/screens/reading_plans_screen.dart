import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/bible_canonical_groups.dart';
import '../data/chapter_art.dart';
import '../data/guided_reading_plans.dart';
import '../data/reading_motives.dart';
import '../l10n/app_language.dart';
import '../models/bible_reading_plan.dart';
import '../services/analytics_service.dart';
import '../services/app_update_service.dart';
import '../services/backend_service.dart';
import '../services/bible_reading_plan_service.dart';
import '../services/bible_service.dart';
import '../services/invite_link_service.dart';
import '../services/notification_service.dart';
import '../services/progress_service.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_glyphs.dart';
import '../utils/appearance.dart';
import '../utils/reading_rhythm.dart';
import '../widgets/act_feel.dart';
import '../widgets/app_sheet.dart';
import '../widgets/bible_continue_hero.dart';
import '../widgets/chapter_art_thumb.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/immersive_background.dart';
import '../widgets/juntos_stage.dart';
import '../widgets/profile_section.dart';
import '../widgets/reading_progress_card.dart';
import '../widgets/ui_primitives.dart';
import 'bible_reader_screen.dart';
import 'bible_reading_plan_screen.dart';

/// Aba Planos da Bíblia — a casa da leitura, não um catálogo.
///
/// Sem plano, a pessoa escolhe um porquê, e o porquê abre só os planos
/// dele (2 a 4), numa folha. Com plano: o que ler hoje com o porquê em
/// cima, o ritmo da semana (meta de 4 dias, nunca "atrasado"), o mapa dos
/// capítulos lidos em qualquer lugar do app, ler junto e, no fim, os
/// outros porquês. Não há lista de planos.
///
/// A leitura em si (capítulos, marcar o dia, tempo, lembrete) continua em
/// [BibleReadingPlanScreen]; aqui é onde se escolhe, acompanha e divide.
class ReadingPlansPane extends StatefulWidget {
  const ReadingPlansPane({super.key});

  @override
  State<ReadingPlansPane> createState() => _ReadingPlansPaneState();
}

/// Hoje no plano ativo: a porção, o andamento e quanto falta (em dias de
/// leitura) para a previsão de fim.
typedef _PlanToday = ({
  DailyReadingPortion portion,
  int done,
  int total,
  int remainingDays,
});

/// Chave do cache de [_computePlanToday]: muda quando o plano anda ou a
/// leitura muda.
String _planTodayKey(BibleReadingPlan plan, Set<String> readKeys) =>
    '${plan.guidedId}|${plan.order.name}|${plan.cursor}|'
    '${plan.minutesPerDay}|${readKeys.length}';

Future<_PlanToday> _computePlanToday(
  BibleReadingPlan plan,
  Set<String> readKeys,
) async {
  final service = BibleReadingPlanService.instance;
  final guided = GuidedReadingPlan.byId(plan.guidedId);
  if (guided != null) {
    final portion = await service.portionFor(plan: plan, readKeys: readKeys);
    final done = plan.cursor.clamp(0, guided.days);
    return (
      portion: portion,
      done: done,
      total: guided.days,
      remainingDays: guided.days - done,
    );
  }
  final sequence = await service.buildSequence(plan.order);
  final portion = await service.portionFor(
    plan: plan,
    readKeys: readKeys,
    sequence: sequence,
  );
  final stats = await service.previewStats(
    order: plan.order,
    minutesPerDay: plan.minutesPerDay,
    readKeys: readKeys,
  );
  return (
    portion: portion,
    done: stats.totalChapters - stats.remainingChapters,
    total: stats.totalChapters,
    remainingDays: stats.estimatedDays,
  );
}

/// Dias com leitura: capítulo aberto na Bíblia ou porção do plano.
ReadingRhythm _readingRhythmOf(ProgressService progress) => ReadingRhythm({
  ...progress.bibleChapterReadOn.values,
  ...progress.bibleReadingPlan.history,
  if (progress.lastBibleReadDate != null) progress.lastBibleReadDate!,
});

/// O próximo capítulo de hoje ainda não lido (ou o primeiro, se todos já
/// foram abertos no leitor).
PlanChapterRef? _nextPlanChapter(_PlanToday? t, Set<String> readKeys) {
  final chapters = t?.portion.chapters ?? const <PlanChapterRef>[];
  if (chapters.isEmpty) return null;
  for (final c in chapters) {
    if (!readKeys.contains(
      ProgressService.bibleChapterKey(c.abbrev, c.chapter),
    )) {
      return c;
    }
  }
  return chapters.first;
}

/// O botão do card de hoje abre o texto, não o plano. Lida a porção
/// inteira, o dia fica marcado sozinho, como na tela do plano.
Future<void> _readPlanChapter(
  BuildContext context,
  _PlanToday today,
  PlanChapterRef chapter,
) async {
  await BibleReaderScreen.open(
    context,
    '${chapter.bookName} ${chapter.chapter}',
  );
  if (!context.mounted) return;
  final progress = context.read<ProgressService>();
  final read = progress.readBibleChapters.toSet();
  final portion = today.portion;
  if (progress.bibleReadingPlan.doneToday ||
      portion.finished ||
      !portion.chapters.every(
        (c) =>
            read.contains(ProgressService.bibleChapterKey(c.abbrev, c.chapter)),
      )) {
    return;
  }
  await progress.completeBibleReadingPortion(
    toCursor: portion.toCursor,
    chapters: [
      for (final c in portion.chapters) (abbrev: c.abbrev, chapter: c.chapter),
    ],
  );
  if (!context.mounted) return;
  if (progress.bibleReadingPlan.reminderHour != null) {
    await NotificationService.instance.syncFromProgress(progress);
    if (!context.mounted) return;
  }
  showAppToastFor(
    context,
    message: context.l10n.planDayDoneToast(portion.chapters.length),
    glyph: CinematicGlyph.book,
  );
}

class _ReadingPlansPaneState extends State<ReadingPlansPane> {
  final _whyKey = GlobalKey();
  Map<String, double> _minutes = const {};
  List<BibleBook>? _books;
  ChapterArt _art = ChapterArt.empty;

  String? _todayKey;
  Future<_PlanToday>? _today;

  @override
  void initState() {
    super.initState();
    _load();
    AnalyticsService.instance.logPlusFeatureOpen(
      feature: 'reading_plans_hub',
      hasPlus: context.read<SubscriptionService>().hasPlus,
    );
  }

  Future<void> _load() async {
    ChapterArt.load().then((art) {
      if (mounted) setState(() => _art = art);
    });
    final books = await BibleService.instance.books();
    final minutes = <String, double>{
      for (final def in GuidedReadingPlan.all)
        def.id: await BibleReadingPlanService.instance.guidedMinutesPerDay(def),
    };
    if (!mounted) return;
    setState(() {
      _books = books;
      _minutes = minutes;
    });
  }

  /// Refeito só quando o plano anda ou a leitura muda.
  Future<_PlanToday> _todayFor(BibleReadingPlan plan, Set<String> readKeys) {
    final key = _planTodayKey(plan, readKeys);
    if (key == _todayKey && _today != null) return _today!;
    _todayKey = key;
    return _today = _computePlanToday(plan, readKeys);
  }

  Future<void> _openPlan({bool setup = false}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BibleReadingPlanScreen(setup: setup),
      ),
    );
  }

  static PlanChapterRef? _nextChapter(_PlanToday? t, Set<String> readKeys) =>
      _nextPlanChapter(t, readKeys);

  Future<void> _readToday(_PlanToday today, PlanChapterRef chapter) =>
      _readPlanChapter(context, today, chapter);

  void _scrollToWhy() {
    final ctx = _whyKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: AppMotion.standard,
      curve: AppMotion.enter,
    );
  }

  /// Um porquê abre a folha com só os planos dele; escolher um leva à
  /// prévia (guiado) ou ao ajuste (Bíblia inteira), com o porquê junto.
  Future<void> _openMotive(String id) async {
    final motive = ReadingMotive.byId(id);
    if (motive == null) return;
    final progress = context.read<ProgressService>();
    final pick = await showAppSheet<String>(
      context,
      builder: (_) => _MotiveSheet(
        motive: motive,
        plan: progress.bibleReadingPlan,
        minutes: _minutes,
        sampleDays: progress.guidedSampleDays,
        plusOpen: context.read<SubscriptionService>().plusFeaturesOpen,
      ),
    );
    if (pick == null || !mounted) return;
    if (pick.isEmpty) return _tapWholeBible(motive: id);
    final def = GuidedReadingPlan.byId(pick);
    if (def != null) await _tapGuided(def, motive: id);
  }

  Future<void> _tapWholeBible({String? motive}) async {
    final progress = context.read<ProgressService>();
    final before = progress.bibleReadingPlan;
    if (before.active && !before.isGuided) return _openPlan();
    await _openPlan(setup: before.active);
    if (!mounted) return;
    // Começou a Bíblia inteira na tela de ajuste: o porquê vem junto.
    final after = progress.bibleReadingPlan;
    if (after.active && !after.isGuided && after.motive == null) {
      await progress.setBibleReadingPlanWhy(
        motive: motive ?? ReadingMotive.wholeBibleMotive,
      );
    }
  }

  Future<void> _tapGuided(GuidedReadingPlan def, {String? motive}) async {
    final progress = context.read<ProgressService>();
    final plan = progress.bibleReadingPlan;
    if (plan.active && plan.guidedId == def.id) return _openPlan();
    final sub = context.read<SubscriptionService>();
    AnalyticsService.instance.logPlusFeatureOpen(
      feature: 'guided_plan',
      hasPlus: sub.hasPlus,
    );
    final picked = await showAppSheet<String>(
      context,
      builder: (_) => _PlanPreviewSheet(
        def: def,
        minutes: _minutes[def.id],
        art: _art,
        motive: ReadingMotive.byId(motive)?.fits(def.id) == true
            ? motive
            : ReadingMotive.firstFor(def.id),
        freeNote: !sub.plusFeaturesOpen,
        replaces: plan.active
            ? (GuidedReadingPlan.byId(plan.guidedId)?.title(context.l10n) ??
                  context.l10n.plansWholeBibleTitle)
            : null,
        resumeDay: progress.guidedSampleDays[def.id] ?? 0,
      ),
    );
    if (picked == null || !mounted) return;
    // Sem Plus começa igual: os primeiros dias são grátis e a trava
    // aparece dentro do plano, não na porta.
    await progress.startGuidedReadingPlan(def.id);
    await progress.setBibleReadingPlanWhy(
      motive: picked.isEmpty ? null : picked,
    );
    if (mounted) await _openPlan();
  }

  List<MapBook> _mapBooks(Set<String> readKeys) {
    final books = _books ?? const <BibleBook>[];
    return [
      for (var i = 0; i < books.length; i++)
        (
          tone: BibleCanonicalGroups.toneOf(i) ?? AppRoles.navBible,
          read: [
            for (var c = 1; c <= books[i].chapters.length; c++)
              readKeys.contains(
                ProgressService.bibleChapterKey(books[i].abbrev, c),
              ),
          ],
        ),
    ];
  }

  Future<void> _shareProgress({
    required BibleReadingPlan plan,
    required _PlanToday? today,
    required Set<String> readKeys,
  }) async {
    final l10n = context.l10n;
    final guided = GuidedReadingPlan.byId(plan.guidedId);
    final books = _mapBooks(readKeys);
    final total = books.fold<int>(0, (n, b) => n + b.read.length);
    final read = books.fold<int>(
      0,
      (n, b) => n + b.read.where((r) => r).length,
    );
    final title = !plan.active
        ? null
        : (guided?.title(l10n) ?? l10n.plansWholeBibleTitle);
    final ratio = today == null || today.total == 0
        ? null
        : today.done / today.total;
    final motive = ReadingMotive.byId(plan.motive);
    AnalyticsService.instance.logPlusFeatureOpen(
      feature: 'reading_plan_share',
      hasPlus: context.read<SubscriptionService>().hasPlus,
    );
    await shareReadingProgressCard(
      context,
      card: ReadingProgressCard(
        planTitle: title,
        dayLine: guided != null && today != null
            ? l10n.guidedPlanDayOf(
                (today.done).clamp(1, guided.days),
                guided.days,
              )
            : (ratio == null
                  ? null
                  : l10n.plansPercentDone((ratio * 100).floor())),
        planRatio: ratio,
        motiveLabel: motive?.label(l10n),
        accent: ReadingPlanLook.toneOf(plan.guidedId),
        books: books,
        readChapters: read,
        totalChapters: total,
      ),
      text: title == null
          ? l10n.plansShareTextBible(read)
          : l10n.plansShareTextPlan(title),
    );
  }

  Future<void> _invite(BibleReadingPlan plan) async {
    final l10n = context.l10n;
    final uid = context.read<BackendService>().uid;
    final link = uid == null
        ? null
        : await InviteLinkService.instance.myLink(uid);
    if (!mounted) return;
    final url = link ?? AppUpdateService.androidStoreUrl;
    final title =
        GuidedReadingPlan.byId(plan.guidedId)?.title(l10n) ??
        l10n.plansWholeBibleTitle;
    AnalyticsService.instance.logPlusFeatureOpen(
      feature: 'reading_plan_invite',
      hasPlus: context.read<SubscriptionService>().hasPlus,
    );
    await SharePlus.instance.share(
      ShareParams(
        text: l10n.plansInviteText(title, url),
        subject: l10n.plansInviteSubject,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();
    final plan = progress.bibleReadingPlan;
    final readKeys = progress.readBibleChapters.toSet();
    final plusOpen = context.watch<SubscriptionService>().plusFeaturesOpen;

    final rhythm = _readingRhythmOf(progress);

    return FutureBuilder<_PlanToday>(
      future: plan.active ? _todayFor(plan, readKeys) : null,
      builder: (context, snap) {
        final today = plan.active ? snap.data : null;
        final finished = today?.portion.finished == true;
        final otherWhy = KeyedSubtree(
          key: _whyKey,
          child: _OtherWhySection(
            current: plan.motive,
            plusOpen: plusOpen,
            onMotive: _openMotive,
          ),
        );
        // Leitura de hoje por fazer: o mesmo card da aba Bíblia. Feita,
        // travada ou plano terminado: o quadro do plano (parabéns, Plus…).
        final next = _nextChapter(today, readKeys);
        final pending =
            plan.active &&
            today != null &&
            !finished &&
            next != null &&
            !plan.doneToday &&
            !plan.lockedToday(plusOpen: plusOpen) &&
            _books != null;
        final sections = <Widget>[
          if (pending)
            BibleContinueHero(
              books: _books!,
              onOpenReference: (ref) => BibleReaderScreen.open(context, ref),
              plan: _planSlotOf(context, plan, today, next, readKeys),
              showResumeAside: false,
              footer: _PlanHeroFooter(
                plan: plan,
                today: today,
                onOpenPlan: _openPlan,
              ),
            )
          else if (plan.active)
            _TodayHero(
              plan: plan,
              today: today,
              rhythm: rhythm,
              art: _art,
              locked: plan.lockedToday(plusOpen: plusOpen),
              next: next,
              onReadChapter: (c) => _readToday(today!, c),
              onOpenPlan: _openPlan,
              onShare: () =>
                  _shareProgress(plan: plan, today: today, readKeys: readKeys),
              onNext: _scrollToWhy,
            )
          else
            _StartHero(minutes: _minutes, onMotive: _openMotive),
          // Plano terminado: o próximo porquê vem logo abaixo. Em andamento,
          // não há troca por aqui: um plano por vez, e para começar outro a
          // pessoa encerra o atual (na tela do plano).
          // Sem plano a aba é só a escolha do porquê. Mapa e ler junto
          // acompanham um plano: aparecem depois de escolher.
          if (plan.active) ...[
            if (finished) otherWhy,
            if (_books != null)
              _BibleMapSection(books: _books!, mapBooks: _mapBooks(readKeys)),
            _TogetherSection(
              hasPlan: true,
              onInvite: () => _invite(plan),
              onShare: () =>
                  _shareProgress(plan: plan, today: today, readKeys: readKeys),
            ),
          ],
        ];
        // Mesmo respiro entre todos os blocos da aba (AppSpace.md).
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < sections.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpace.md),
              sections[i],
            ],
          ],
        );
      },
    );
  }
}

// ─── Hoje ───────────────────────────────────────────────────────────────

/// "Mateus 1–3 · Marcos 1": capítulos seguidos do mesmo livro viram faixa.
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

class _TodayHero extends StatelessWidget {
  final BibleReadingPlan plan;
  final _PlanToday? today;
  final ReadingRhythm rhythm;
  final ChapterArt art;
  final bool locked;

  /// O capítulo que o botão principal abre.
  final PlanChapterRef? next;
  final ValueChanged<PlanChapterRef> onReadChapter;
  final VoidCallback onOpenPlan;
  final VoidCallback onShare;
  final VoidCallback onNext;

  const _TodayHero({
    required this.plan,
    required this.today,
    required this.rhythm,
    required this.art,
    required this.locked,
    required this.next,
    required this.onReadChapter,
    required this.onOpenPlan,
    required this.onShare,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final guided = GuidedReadingPlan.byId(plan.guidedId);
    // Na cor da aba, como os outros quadros dos Planos.
    final hue = a.place;
    final tone = a.onDark ? hue : a.ink(hue);
    final success = a.onDark ? AppRoles.success : a.ink(AppRoles.success);
    final t = today;
    final finished = t?.portion.finished == true;
    final doneToday = plan.doneToday;
    final ratio = t == null || t.total == 0 ? 0.0 : t.done / t.total;
    final title = guided?.title(l10n) ?? l10n.plansWholeBibleTitle;

    final eyebrow = finished
        ? l10n.planDone
        : guided != null
        ? '${l10n.commonToday} · ${l10n.guidedPlanDayOf((plan.cursor + 1).clamp(1, guided.days), guided.days)}'
        : '${l10n.commonToday} · ${l10n.planDayNumber(plan.completedDays + 1)}';

    final String headline;
    if (t == null) {
      headline = '…';
    } else if (finished) {
      headline = guided != null
          ? l10n.guidedPlanFinished(title)
          : l10n.planBibleFinished;
    } else if (doneToday) {
      headline = l10n.planCardDoneToday;
    } else {
      headline = _rangeLabel(t.portion.chapters);
    }

    final finishLine = _planFinishLine(context, plan, t);

    return ProfilePanel(
      accent: hue,
      lit: !finished && !doneToday,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CinematicIcon(
                glyph: ReadingPlanLook.glyphOf(plan.guidedId),
                size: AppMetrics.leadingIcon,
                accent: hue,
                glowing: false,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(
                      eyebrow,
                      color: finished || doneToday ? success : tone,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: AppTypography.title(size: 16, color: a.text),
                    ),
                  ],
                ),
              ),
              if (doneToday && !finished)
                CinematicIcon(
                  glyph: CinematicGlyph.check,
                  size: AppMetrics.iconLg,
                  accent: AppRoles.success,
                  framed: false,
                ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headline,
                      style: AppTypography.display(
                        size: finished || doneToday ? 22 : 26,
                        color: doneToday && !finished ? success : a.text,
                      ),
                    ),
                    if (t != null && !finished && !doneToday) ...[
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        l10n.guidedPlanPerDay(
                          t.portion.estimatedMinutes.round().clamp(1, 600),
                        ),
                        style: AppTypography.body(
                          size: 13,
                          color: a.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // A pintura da leitura de hoje.
              if (t != null && !finished && t.portion.chapters.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: AppSpace.md),
                  child: ChapterArtThumb(
                    art: art.ofDay([
                      for (final c in t.portion.chapters)
                        (book: c.bookIndex, chapter: c.chapter),
                    ]),
                    tone: hue,
                    size: 76,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          if (finished) ...[
            CopperCta(
              label: l10n.plansShareAchievement,
              leading: CinematicGlyph.share,
              onTap: onShare,
            ),
            const SizedBox(height: AppSpace.sm),
            GhostCta(
              label: l10n.plansChooseNext,
              expanded: true,
              onTap: onNext,
            ),
          ] else if (doneToday || next == null)
            GhostCta(
              label: l10n.plansOpenPlan,
              expanded: true,
              onTap: onOpenPlan,
            )
          else if (locked)
            CopperCta(
              label: l10n.plansContinueWithPlus,
              leading: CinematicGlyph.plus,
              large: true,
              onTap: onOpenPlan,
            )
          else ...[
            // O botão diz o que abre: o capítulo, direto no leitor.
            CopperCta(
              label: l10n.planReadChapter(next!.label),
              leading: CinematicGlyph.book,
              large: true,
              onTap: () => onReadChapter(next!),
            ),
            const SizedBox(height: AppSpace.xs),
            Center(
              child: TextCta(label: l10n.plansOpenPlan, onTap: onOpenPlan),
            ),
          ],
          if (t != null && t.total > 0) ...[
            const SizedBox(height: AppSpace.lg),
            AppProgressBar(value: ratio, color: hue, height: 8),
            const SizedBox(height: AppSpace.sm),
            Row(
              children: [
                Text(
                  l10n.plansPercentDone((ratio * 100).floor()),
                  style: AppTypography.body(
                    size: 12,
                    weight: FontWeight.w800,
                    color: tone,
                  ),
                ),
                const Spacer(),
                if (finishLine != null)
                  Flexible(
                    child: Text(
                      finishLine,
                      textAlign: TextAlign.end,
                      maxLines: 2,
                      style: AppTypography.body(size: 12, color: a.textFaint),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// A porção de hoje no formato do card da Bíblia ([BibleContinueHero]).
BiblePlanSlot _planSlotOf(
  BuildContext context,
  BibleReadingPlan plan,
  _PlanToday today,
  PlanChapterRef next,
  Set<String> readKeys,
) {
  final l10n = context.l10n;
  final guided = GuidedReadingPlan.byId(plan.guidedId);
  final chapters = today.portion.chapters;
  return (
    planTitle: guided?.title(l10n) ?? l10n.plansWholeBibleTitle,
    dayLabel: guided != null
        ? l10n.guidedPlanDayOf(
            (plan.cursor + 1).clamp(1, guided.days),
            guided.days,
          )
        : l10n.planDayNumber(plan.completedDays + 1),
    // Minúsculas, como as chaves de leitura e o leitor.
    abbrev: next.abbrev.toLowerCase(),
    chapter: next.chapter,
    portionLabel: _rangeLabel(chapters),
    minutes: today.portion.estimatedMinutes.round().clamp(1, 600),
    portion: [
      for (final c in chapters)
        (abbrev: c.abbrev.toLowerCase(), chapter: c.chapter),
    ],
    portionRead: chapters
        .where(
          (c) => readKeys.contains(
            ProgressService.bibleChapterKey(c.abbrev, c.chapter),
          ),
        )
        .length,
    onRead: () => _readPlanChapter(context, today, next),
  );
}

/// Previsão de fim no ritmo dos dias do plano, desde que ele começou.
String? _planFinishLine(
  BuildContext context,
  BibleReadingPlan plan,
  _PlanToday? t,
) {
  if (t == null || t.portion.finished) return null;
  final l10n = context.l10n;
  final now = DateTime.now();
  final pace = ReadingRhythm(
    plan.history.toSet(),
  ).perWeek(now, since: DateTime.tryParse(plan.startedAt));
  final finish = ReadingRhythm.finishDate(
    now,
    remainingDays: t.remainingDays,
    perWeek: plan.history.length < 3 ? 7 : pace,
  );
  if (finish == null) return null;
  final day = DateFormat.MMMd(
    Localizations.localeOf(context).toLanguageTag(),
  ).format(finish);
  return plan.history.length < 3
      ? l10n.plansFinishDaily(day)
      : l10n.plansFinishPace(day, pace.round().clamp(1, 7));
}

/// Rodapé do card da Bíblia na aba Planos: quanto do plano já foi e a
/// previsão de fim, mais o atalho para a tela do plano.
class _PlanHeroFooter extends StatelessWidget {
  final BibleReadingPlan plan;
  final _PlanToday today;
  final VoidCallback onOpenPlan;

  const _PlanHeroFooter({
    required this.plan,
    required this.today,
    required this.onOpenPlan,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final tone = a.onDark ? a.place : a.ink(a.place);
    final ratio = today.total == 0 ? 0.0 : today.done / today.total;
    final finishLine = _planFinishLine(context, plan, today);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: l10n.plansPercentDone((ratio * 100).floor()),
                  style: AppTypography.body(
                    size: 12,
                    weight: FontWeight.w800,
                    color: tone,
                  ),
                ),
                if (finishLine != null)
                  TextSpan(
                    text: ' · $finishLine',
                    style: AppTypography.body(size: 12, color: a.textFaint),
                  ),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        TextCta(label: l10n.plansOpenPlan, onTap: onOpenPlan),
      ],
    );
  }
}

/// Topo da aba Bíblia: um card só. Com a leitura do plano de hoje por fazer,
/// [builder] recebe a porção e o card mostra o capítulo do plano; feita a
/// leitura do dia, sem plano, plano travado ou terminado, recebe null e o
/// card volta a ser "Continuar leitura".
class BiblePlanTodayHero extends StatefulWidget {
  final Widget Function(BuildContext context, BiblePlanSlot? plan) builder;

  const BiblePlanTodayHero({super.key, required this.builder});

  @override
  State<BiblePlanTodayHero> createState() => _BiblePlanTodayHeroState();
}

class _BiblePlanTodayHeroState extends State<BiblePlanTodayHero> {
  String? _todayKey;
  Future<_PlanToday>? _today;

  Future<_PlanToday> _todayFor(BibleReadingPlan plan, Set<String> readKeys) {
    final key = _planTodayKey(plan, readKeys);
    if (key == _todayKey && _today != null) return _today!;
    _todayKey = key;
    return _today = _computePlanToday(plan, readKeys);
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();
    final plan = progress.bibleReadingPlan;
    final plusOpen = context.watch<SubscriptionService>().plusFeaturesOpen;
    // Travado (sem Plus depois dos dias grátis): o convite fica na aba
    // Planos; aqui a leitura livre não some atrás de um paywall.
    if (!plan.active ||
        plan.doneToday ||
        plan.lockedToday(plusOpen: plusOpen)) {
      return widget.builder(context, null);
    }
    final readKeys = progress.readBibleChapters.toSet();
    return FutureBuilder<_PlanToday>(
      future: _todayFor(plan, readKeys),
      builder: (context, snap) {
        final today = snap.data;
        final next = _nextPlanChapter(today, readKeys);
        if (today == null || today.portion.finished || next == null) {
          return widget.builder(context, null);
        }
        return widget.builder(
          context,
          _planSlotOf(context, plan, today, next, readKeys),
        );
      },
    );
  }
}

/// O versículo do porquê, na tradução que a pessoa lê, com a referência.
class _MotiveVerse extends StatelessWidget {
  final ReadingMotive motive;

  const _MotiveVerse({required this.motive});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return FutureBuilder<List<BibleBook>>(
      future: BibleService.instance.books(),
      builder: (context, snap) {
        final books = snap.data;
        final v = motive.verse;
        if (books == null || v.book >= books.length) {
          return const SizedBox(height: 18);
        }
        final book = books[v.book];
        if (v.chapter > book.chapters.length) return const SizedBox.shrink();
        final verses = book.chapters[v.chapter - 1];
        final to = v.to.clamp(v.from, verses.length);
        if (v.from > verses.length) return const SizedBox.shrink();
        final text = verses.sublist(v.from - 1, to).join(' ');
        final ref = v.from == to
            ? '${book.name} ${v.chapter}:${v.from}'
            : '${book.name} ${v.chapter}:${v.from}–$to';
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$text ',
                style: AppTypography.verse(size: 14, color: a.textSecondary),
              ),
              TextSpan(
                text: ref,
                style: AppTypography.body(
                  size: 11,
                  weight: FontWeight.w800,
                  color: a.textFaint,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Porquês com o grátis (Bíblia inteira) primeiro: quem não tem Peregrino+
/// vê logo por onde pode começar sem pagar.
final _motivesFreeFirst = <ReadingMotive>[
  for (final m in ReadingMotive.all)
    if (m.fits(null)) m,
  for (final m in ReadingMotive.all)
    if (!m.fits(null)) m,
];

/// Sem plano: um card diz o que é um plano, e cada porquê vira um card
/// pintado que abre só os planos dele.
class _StartHero extends StatelessWidget {
  final Map<String, double> minutes;
  final ValueChanged<String> onMotive;

  const _StartHero({required this.minutes, required this.onMotive});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final plusOpen = context.watch<SubscriptionService>().plusFeaturesOpen;

    final days = [for (final d in GuidedReadingPlan.all) d.days];
    final mins = [for (final m in minutes.values) m.round().clamp(1, 120)];
    (int, int)? range(List<int> xs) => xs.length < 2
        ? null
        : (
            xs.reduce((x, y) => x < y ? x : y),
            xs.reduce((x, y) => x > y ? x : y),
          );
    final dayRange = range(days);
    final minRange = range(mins);
    int count(ReadingMotive m) =>
        GuidedReadingPlan.all.where((d) => m.fits(d.id)).length +
        (m.fits(null) ? 1 : 0);

    // Mesmo palco da Companhia e do Desafio: título, frase e três fichas.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JuntosHero(
          accent: AppRoles.navBible,
          sceneSlug: profileCoverSceneOf(context.read<ProgressService>()),
          title: l10n.plansIntroTitle,
          body: l10n.plansIntroBody,
          middle: StageSteps(
            steps: [
              (
                CinematicGlyph.calendar,
                l10n.plansTileEndTitle,
                AppRoles.navBible,
              ),
              (
                CinematicGlyph.hourglass,
                l10n.plansTileMinutesTitle,
                AppColors.sky,
              ),
              plusOpen
                  ? (
                      CinematicGlyph.flame,
                      l10n.plansTileWhyTitle,
                      AppColors.ember,
                    )
                  : (
                      CinematicGlyph.gift,
                      l10n.plansTileFreeTitle,
                      AppRoles.reward,
                    ),
            ],
            details: [
              if (dayRange case (final lo, final hi))
                l10n.plansIntroDays(lo, hi)
              else
                '',
              if (minRange case (final lo, final hi))
                l10n.plansTileMinutesDetail(lo, hi)
              else
                '',
              plusOpen
                  ? l10n.plansTileWhyDetail
                  : l10n.plansTileFreeDetail(BibleReadingPlan.guidedFreeDays),
            ],
            // O número que importa, no ouro dos passos da Companhia.
            emphasis: [
              if (dayRange case (final lo, final hi))
                l10n.plansRangeShort(lo, hi)
              else
                null,
              if (minRange case (final lo, final hi))
                l10n.plansRangeShort(lo, hi)
              else
                null,
              plusOpen
                  ? null
                  : l10n.plansFreeDaysShort(BibleReadingPlan.guidedFreeDays),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.md),
        for (final m in _motivesFreeFirst) ...[
          if (m != _motivesFreeFirst.first) const SizedBox(height: AppSpace.sm),
          _MotiveCard(
            motive: m,
            plans: count(m),
            access: plusOpen
                ? null
                : (m.fits(null) ? _TileAccess.free : _TileAccess.plus),
            onTap: () => onMotive(m.id),
          ),
        ],
      ],
    );
  }
}

/// Um porquê como card pintado: a paisagem à direita, véu da esquerda
/// para o texto (mesma receita do card de trilha).
class _MotiveCard extends StatefulWidget {
  final ReadingMotive motive;
  final int plans;

  /// Selo no canto da pintura; null = sem selo (já tem Peregrino+).
  final _TileAccess? access;
  final VoidCallback onTap;

  const _MotiveCard({
    required this.motive,
    required this.plans,
    this.access,
    required this.onTap,
  });

  @override
  State<_MotiveCard> createState() => _MotiveCardState();
}

class _MotiveCardState extends State<_MotiveCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final m = widget.motive;
    final tone = a.onDark ? m.tone : a.ink(m.tone);
    return Semantics(
      button: true,
      label: '${m.label(l10n)}. ${m.line(l10n)}',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          ActHaptics.tap();
          widget.onTap();
        },
        child: AnimatedScale(
          scale: _pressed ? 0.985 : 1,
          duration: AppMotion.quick,
          curve: AppMotion.enter,
          child: GlassCard(
            tint: m.tone,
            borderColor: m.tone.withValues(alpha: 0.35),
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                AppMetrics.cardRadius - AppMetrics.cardBorderWidth,
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Image.asset(
                        m.art,
                        fit: BoxFit.cover,
                        alignment: Alignment.centerRight,
                        cacheWidth:
                            (MediaQuery.sizeOf(context).width *
                                    MediaQuery.devicePixelRatioOf(context))
                                .round(),
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              a.cardFill.withValues(alpha: 0.96),
                              a.cardFill.withValues(alpha: 0.82),
                              a.cardFill.withValues(alpha: 0.1),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Mesma altura para todos: linha de uma ou duas frases.
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 132),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.lg,
                        AppSpace.lg,
                        AppSpace.md,
                        AppSpace.lg,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 7,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CinematicIcon(
                                      glyph: m.glyph,
                                      size: 30,
                                      accent: m.tone,
                                      glowing: false,
                                    ),
                                    const SizedBox(width: AppSpace.sm),
                                    Flexible(
                                      child: SectionLabel(
                                        l10n.plansMotiveCount(widget.plans),
                                        size: 10,
                                        color: tone,
                                        maxLines: 1,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpace.sm),
                                Text(
                                  m.label(l10n),
                                  style: AppTypography.title(
                                    size: 18,
                                    color: a.text,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  m.line(l10n),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.body(
                                    size: 13,
                                    color: a.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(flex: 3),
                          ListChevron(color: a.text),
                        ],
                      ),
                    ),
                  ),
                  if (widget.access case final access?)
                    Positioned(
                      top: AppSpace.md,
                      right: AppSpace.md,
                      child: _AccessBadge(access: access, solid: true),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Mapa da Bíblia ─────────────────────────────────────────────────────

class _BibleMapSection extends StatelessWidget {
  final List<BibleBook> books;
  final List<MapBook> mapBooks;

  const _BibleMapSection({required this.books, required this.mapBooks});

  /// Livro começado mais perto do fim: o próximo marco.
  ({int book, int left, int nextChapter})? _nextMilestone() {
    ({int book, int left, int nextChapter})? best;
    for (var i = 0; i < mapBooks.length; i++) {
      final read = mapBooks[i].read;
      final done = read.where((r) => r).length;
      if (done == 0 || done == read.length) continue;
      final left = read.length - done;
      if (best == null || left < best.left) {
        best = (book: i, left: left, nextChapter: read.indexOf(false) + 1);
      }
    }
    return best;
  }

  Future<void> _openGroup(BuildContext context, BibleCanonGroup g) {
    return showAppSheet<void>(
      context,
      builder: (sheet) => _GroupSheet(
        group: g,
        books: books,
        mapBooks: mapBooks,
        onBook: (i, chapter) {
          Navigator.of(sheet).pop();
          BibleReaderScreen.open(context, '${books[i].name} $chapter');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final total = mapBooks.fold<int>(0, (n, b) => n + b.read.length);
    final read = mapBooks.fold<int>(
      0,
      (n, b) => n + b.read.where((r) => r).length,
    );
    final pct = total == 0 ? 0.0 : read * 100 / total;
    final next = _nextMilestone();
    final unread = a.onDark
        ? Colors.white.withValues(alpha: 0.09)
        : a.text.withValues(alpha: 0.08);

    return ProfileSection(
      accent: a.place,
      glyph: CinematicGlyph.library,
      title: l10n.plansMapTitle,
      caption: l10n.plansMapCaption,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                pct > 0 && pct < 1 ? '<1%' : '${pct.floor()}%',
                style: AppTypography.display(size: 40, color: a.text),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    l10n.plansMapCount(read, total),
                    style: AppTypography.body(size: 13, color: a.textSecondary),
                  ),
                ),
              ),
            ],
          ),
          if (next != null) ...[
            const SizedBox(height: AppSpace.sm),
            InkWell(
              borderRadius: BorderRadius.circular(AppRadii.sm),
              onTap: () => BibleReaderScreen.open(
                context,
                '${books[next.book].name} ${next.nextChapter}',
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpace.md),
                decoration: BoxDecoration(
                  color: a.insetFill,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  border: Border.all(color: a.insetBorder),
                ),
                child: Row(
                  children: [
                    CinematicIcon(
                      glyph: CinematicGlyph.target,
                      size: 30,
                      accent: mapBooks[next.book].tone,
                      glowing: false,
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Text(
                        l10n.plansNextMilestone(
                          next.left,
                          books[next.book].name,
                        ),
                        style: AppTypography.body(
                          size: 13,
                          weight: FontWeight.w700,
                          color: a.text,
                        ),
                      ),
                    ),
                    ListChevron(color: a.textFaint),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpace.lg),
          for (final g in BibleCanonicalGroups.groups)
            if (g.endIndex < mapBooks.length) ...[
              InkWell(
                onTap: () => _openGroup(context, g),
                borderRadius: BorderRadius.circular(AppRadii.xs),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              g.title,
                              style: AppTypography.body(
                                size: 12,
                                weight: FontWeight.w800,
                                color: a.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            () {
                              final slice = mapBooks.sublist(
                                g.startIndex,
                                g.endIndex + 1,
                              );
                              final r = slice.fold<int>(
                                0,
                                (n, b) => n + b.read.where((x) => x).length,
                              );
                              final t = slice.fold<int>(
                                0,
                                (n, b) => n + b.read.length,
                              );
                              return '$r/$t';
                            }(),
                            style: AppTypography.body(
                              size: 11,
                              weight: FontWeight.w700,
                              color: a.textFaint,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      BibleChapterMap(
                        books: mapBooks.sublist(g.startIndex, g.endIndex + 1),
                        unread: unread,
                      ),
                    ],
                  ),
                ),
              ),
            ],
        ],
      ),
    );
  }
}

class _GroupSheet extends StatelessWidget {
  final BibleCanonGroup group;
  final List<BibleBook> books;
  final List<MapBook> mapBooks;
  final void Function(int book, int chapter) onBook;

  const _GroupSheet({
    required this.group,
    required this.books,
    required this.mapBooks,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return AppSheetPanel(
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSheetHeader(title: group.title, subtitle: group.blurb),
          const SizedBox(height: AppSpace.md),
          for (var i = group.startIndex; i <= group.endIndex; i++)
            if (i < mapBooks.length)
              InkWell(
                onTap: () {
                  final next = mapBooks[i].read.indexOf(false);
                  onBook(i, next < 0 ? 1 : next + 1);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 110,
                        child: Text(
                          books[i].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.title(size: 14, color: a.text),
                        ),
                      ),
                      Expanded(
                        child: AppProgressBar(
                          value: mapBooks[i].read.isEmpty
                              ? 0
                              : mapBooks[i].read.where((r) => r).length /
                                    mapBooks[i].read.length,
                          color: group.tone,
                          height: 6,
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      SizedBox(
                        width: 48,
                        child: Text(
                          '${mapBooks[i].read.where((r) => r).length}/${mapBooks[i].read.length}',
                          textAlign: TextAlign.end,
                          style: AppTypography.body(
                            size: 11,
                            weight: FontWeight.w700,
                            color: a.textFaint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

// ─── Ler junto ──────────────────────────────────────────────────────────

class _TogetherSection extends StatelessWidget {
  final bool hasPlan;
  final VoidCallback onInvite;
  final VoidCallback onShare;

  const _TogetherSection({
    required this.hasPlan,
    required this.onInvite,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    return ProfileSection(
      accent: a.place,
      glyph: CinematicGlyph.people,
      title: l10n.plansTogetherTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            hasPlan ? l10n.plansTogetherBody : l10n.plansTogetherBodyNoPlan,
            style: AppTypography.body(
              size: 13,
              height: 1.45,
              color: a.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          if (hasPlan) ...[
            OutlineCta(
              label: l10n.plansInviteCta,
              leading: CinematicGlyph.people,
              onTap: onInvite,
            ),
            const SizedBox(height: AppSpace.sm),
          ],
          OutlineCta(
            label: l10n.plansShareCta,
            leading: CinematicGlyph.share,
            onTap: onShare,
          ),
        ],
      ),
    );
  }
}

// ─── Outros porquês ─────────────────────────────────────────────────────

/// Com plano em andamento: os porquês em fichas, não uma lista de planos.
/// Cada ficha abre a folha daquele porquê.
class _OtherWhySection extends StatelessWidget {
  final String? current;
  final bool plusOpen;
  final ValueChanged<String> onMotive;

  const _OtherWhySection({
    required this.current,
    required this.plusOpen,
    required this.onMotive,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    return ProfileSection(
      accent: a.place,
      glyph: CinematicGlyph.compass,
      title: l10n.plansOtherWhyTitle,
      caption: plusOpen ? null : l10n.plansGuidedFreeShort,
      child: Wrap(
        spacing: AppSpace.sm,
        runSpacing: AppSpace.sm,
        children: [
          for (final m in _motivesFreeFirst)
            AppSelectChip(
              label: m.label(l10n),
              selected: m.id == current,
              accent: m.tone,
              onTap: () => onMotive(m.id),
            ),
        ],
      ),
    );
  }
}

/// Um porquê aberto: o versículo dele e só os planos que o atendem, do
/// mais curto ao mais longo. Devolve o id do plano ('' = Bíblia inteira).
class _MotiveSheet extends StatelessWidget {
  final ReadingMotive motive;
  final BibleReadingPlan plan;
  final Map<String, double> minutes;
  final Map<String, int> sampleDays;
  final bool plusOpen;

  const _MotiveSheet({
    required this.motive,
    required this.plan,
    required this.minutes,
    required this.sampleDays,
    required this.plusOpen,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final guided = [
      for (final def in GuidedReadingPlan.all)
        if (motive.fits(def.id)) def,
    ]..sort((x, y) => x.days.compareTo(y.days));

    _TileStatus statusOf(GuidedReadingPlan def) {
      final sample = sampleDays[def.id] ?? 0;
      if (plan.active && plan.guidedId == def.id) return _TileStatus.active;
      if (sample >= def.days) return _TileStatus.done;
      if (sample > 0) return _TileStatus.resume;
      return _TileStatus.none;
    }

    final tiles = <Widget>[
      if (motive.fits(null))
        _PlanTile(
          id: null,
          title: l10n.plansWholeBibleTitle,
          subtitle: l10n.plansWholeBibleSubtitle,
          meta: l10n.plansWholeBibleMeta,
          status: plan.active && !plan.isGuided
              ? _TileStatus.active
              : _TileStatus.none,
          resumeDay: 1,
          access: plusOpen ? null : _TileAccess.free,
          onTap: () => Navigator.of(context).pop(''),
        ),
      for (final def in guided)
        _PlanTile(
          id: def.id,
          title: def.title(l10n),
          subtitle: def.subtitle(l10n),
          meta: [
            l10n.plansDays(def.days),
            if (minutes[def.id] != null)
              l10n.guidedPlanPerDay(minutes[def.id]!.round().clamp(1, 120)),
          ].join(' · '),
          status: statusOf(def),
          resumeDay: (sampleDays[def.id] ?? 0) + 1,
          access: plusOpen ? null : _TileAccess.plus,
          onTap: () => Navigator.of(context).pop(def.id),
        ),
    ];

    return AppSheetPanel(
      scrollable: true,
      tint: motive.tone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Faixa baixa da arte com o X por cima: a folha rola, e puxar
          // para baixo dentro da lista nem sempre fecha.
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
                child: AspectRatio(
                  aspectRatio: 3.6,
                  child: Image.asset(
                    motive.art,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
              Positioned(
                top: AppSpace.sm,
                right: AppSpace.sm,
                child: _SheetCloseButton(
                  tooltip: l10n.commonClose,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              CinematicIcon(
                glyph: motive.glyph,
                size: 40,
                accent: motive.tone,
                glowing: false,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      motive.label(l10n),
                      style: AppTypography.title(size: 18, color: a.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      motive.line(l10n),
                      style: AppTypography.body(
                        size: 13,
                        height: 1.35,
                        color: a.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          _MotiveVerse(motive: motive),
          const SizedBox(height: AppSpace.md),
          SectionLabel(l10n.plansMotivePlansLabel(tiles.length)),
          const SizedBox(height: AppSpace.sm),
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpace.sm),
            tiles[i],
          ],
          if (!plusOpen) ...[
            const SizedBox(height: AppSpace.md),
            Text(
              l10n.plansGuidedFreeShort,
              textAlign: TextAlign.center,
              style: AppTypography.body(size: 12, color: a.textFaint),
            ),
          ],
        ],
      ),
    );
  }
}

/// X redondo sobre a arte da folha.
class _SheetCloseButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onTap;

  const _SheetCloseButton({required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.45),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const Padding(
            padding: EdgeInsets.all(6),
            child: Icon(Icons.close_rounded, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

enum _TileStatus { none, active, resume, done }

/// Quem não tem Peregrino+ vê o que é grátis e o que é Plus antes de tocar.
enum _TileAccess { free, plus }

/// "Grátis" (verde) ou o + do Peregrino+ (amarelo). [solid] sobre pintura.
class _AccessBadge extends StatelessWidget {
  final _TileAccess access;
  final bool solid;

  const _AccessBadge({required this.access, this.solid = false});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (access) {
      _TileAccess.plus => SoftBadge(
        text: l10n.plansTilePlusBadge,
        glyph: AppGlyphs.plus,
        accent: AppRoles.reward,
        solid: solid,
      ),
      _TileAccess.free => SoftBadge(
        text: l10n.plansTileFreeBadge,
        accent: AppRoles.success,
        solid: solid,
      ),
    };
  }
}

class _PlanTile extends StatelessWidget {
  final String? id;
  final String title;
  final String subtitle;
  final String meta;
  final _TileStatus status;
  final int resumeDay;

  /// null = sem selo (a pessoa já tem Peregrino+).
  final _TileAccess? access;
  final VoidCallback onTap;

  const _PlanTile({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.status,
    required this.resumeDay,
    this.access,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final hue = ReadingPlanLook.toneOf(id);
    final badge = switch (status) {
      _TileStatus.active => (l10n.plansStatusActive, AppRoles.presence),
      _TileStatus.done => (l10n.plansStatusDone, AppRoles.success),
      _TileStatus.resume => (l10n.plansStatusResume(resumeDay), hue),
      _TileStatus.none => null,
    };
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: Container(
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: Color.lerp(a.insetFill, hue, 0.06),
          borderRadius: BorderRadius.circular(AppRadii.sm),
          border: Border.all(
            color: status == _TileStatus.active
                ? hue.withValues(alpha: 0.7)
                : a.insetBorder,
          ),
        ),
        child: Row(
          children: [
            CinematicIcon(
              glyph: ReadingPlanLook.glyphOf(id),
              size: AppMetrics.leadingIcon,
              accent: hue,
              glowing: false,
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.title(size: 15, color: a.text),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(size: 12, color: a.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: AppSpace.sm,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        meta,
                        style: AppTypography.body(
                          size: 11,
                          weight: FontWeight.w700,
                          color: a.textFaint,
                        ),
                      ),
                      if (badge != null)
                        SoftBadge(text: badge.$1, accent: badge.$2),
                      // Na folha, sem selo: só o que é grátis, em verde.
                      if (access case final access?)
                        Text(
                          switch (access) {
                            _TileAccess.plus => l10n.plansFreeDaysShort(
                              BibleReadingPlan.guidedFreeDays,
                            ),
                            _TileAccess.free => l10n.plansTileFreeBadge,
                          },
                          style: AppTypography.body(
                            size: 11,
                            weight: FontWeight.w800,
                            color: a.onDark
                                ? AppRoles.success
                                : a.ink(AppRoles.success),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            ListChevron(color: a.textFaint),
          ],
        ),
      ),
    );
  }
}

// ─── Prévia e porquê ────────────────────────────────────────────────────

/// Prévia do plano: o que é, quanto leva e os primeiros dias.
/// Devolve o porquê escolhido ('' = nenhum) ao começar; null = fechou.
class _PlanPreviewSheet extends StatefulWidget {
  final GuidedReadingPlan def;
  final double? minutes;
  final ChapterArt art;
  final String? motive;
  final bool freeNote;

  /// Plano ativo que este substitui (título), para avisar antes.
  final String? replaces;

  /// Dias já feitos numa amostra anterior deste plano (retoma dali).
  final int resumeDay;

  const _PlanPreviewSheet({
    required this.def,
    required this.minutes,
    required this.art,
    required this.motive,
    required this.freeNote,
    required this.replaces,
    required this.resumeDay,
  });

  @override
  State<_PlanPreviewSheet> createState() => _PlanPreviewSheetState();
}

class _PlanPreviewSheetState extends State<_PlanPreviewSheet> {
  late final Future<List<List<PlanChapterRef>>> _days = BibleReadingPlanService
      .instance
      .guidedDays(widget.def);

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final def = widget.def;
    final hue = ReadingPlanLook.toneOf(def.id);
    final success = a.onDark ? AppRoles.success : a.ink(AppRoles.success);
    // O porquê vem do card que a pessoa tocou; troca depois, no plano.
    final chosen = ReadingMotive.byId(widget.motive);
    // A pintura do porquê escolhido (ou do primeiro do plano) no topo,
    // a mesma da folha de onde a pessoa veio.
    final art =
        (chosen ?? ReadingMotive.byId(ReadingMotive.firstFor(def.id)))?.art;
    final minutes = widget.minutes?.round().clamp(1, 120);
    final free = BibleReadingPlan.guidedFreeDays;

    return AppSheetPanel(
      scrollable: true,
      tint: hue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (art != null) ...[
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
                  child: AspectRatio(
                    aspectRatio: 3.6,
                    child: Image.asset(
                      art,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
                Positioned(
                  top: AppSpace.sm,
                  right: AppSpace.sm,
                  child: _SheetCloseButton(
                    tooltip: l10n.commonClose,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
          ],
          AppSheetHeader(
            eyebrow: chosen?.label(l10n),
            eyebrowColor: chosen == null
                ? null
                : (a.onDark ? chosen.tone : a.ink(chosen.tone)),
            title: def.title(l10n),
            subtitle: def.subtitle(l10n),
          ),
          const SizedBox(height: AppSpace.md),
          // As três fichas do card "Por que você quer ler?", agora deste plano.
          StageSteps(
            steps: [
              (CinematicGlyph.calendar, l10n.plansPreviewLengthTitle, hue),
              (
                CinematicGlyph.hourglass,
                l10n.plansTileMinutesTitle,
                AppColors.sky,
              ),
              widget.freeNote
                  ? (
                      CinematicGlyph.gift,
                      l10n.plansTileFreeTitle,
                      AppRoles.reward,
                    )
                  : (
                      CinematicGlyph.calendarCheck,
                      l10n.plansPreviewRhythmTitle,
                      AppRoles.success,
                    ),
            ],
            details: [
              l10n.plansDays(def.days),
              minutes == null ? '' : l10n.guidedPlanPerDay(minutes),
              widget.freeNote
                  ? l10n.plansFreeDaysShort(free)
                  : l10n.plansPreviewRhythmDetail(ReadingRhythm.weeklyGoal),
            ],
            emphasis: [
              '${def.days}',
              minutes == null ? null : '~$minutes',
              widget.freeNote ? '$free' : '${ReadingRhythm.weeklyGoal}',
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            l10n.plansPreviewRhythm(ReadingRhythm.weeklyGoal),
            style: AppTypography.body(size: 12, color: a.textSecondary),
          ),
          const SizedBox(height: AppSpace.lg),
          SectionLabel(l10n.plansPreviewFirstDays),
          const SizedBox(height: AppSpace.sm),
          FutureBuilder<List<List<PlanChapterRef>>>(
            future: _days,
            builder: (context, snap) {
              final days = snap.data;
              if (days == null) return const SizedBox(height: 60);
              final from = widget.resumeDay.clamp(0, days.length);
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md,
                  vertical: AppSpace.xs,
                ),
                decoration: BoxDecoration(
                  color: Color.lerp(a.insetFill, hue, 0.05),
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  border: Border.all(color: a.insetBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var d = from; d < days.length && d < from + 3; d++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            ChapterArtThumb(
                              art: widget.art.ofDay([
                                for (final c in days[d])
                                  (book: c.bookIndex, chapter: c.chapter),
                              ]),
                              day: d + 1,
                              tone: hue,
                              size: 48,
                            ),
                            const SizedBox(width: AppSpace.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SectionLabel(
                                    l10n.planDayNumber(d + 1),
                                    size: 10,
                                    color: a.onDark ? hue : a.ink(hue),
                                    maxLines: 1,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _rangeLabel(days[d]),
                                    style: AppTypography.body(
                                      size: 14,
                                      weight: FontWeight.w700,
                                      color: a.text,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // O teste grátis, dia a dia: estes não pedem Plus.
                            if (widget.freeNote && d < free)
                              Text(
                                l10n.plansTileFreeBadge,
                                style: AppTypography.body(
                                  size: 11,
                                  weight: FontWeight.w800,
                                  color: success,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          if (widget.freeNote) ...[
            const SizedBox(height: AppSpace.sm),
            Text(
              l10n.guidedPlanFreeNote(free),
              style: AppTypography.body(size: 12, color: a.textFaint),
            ),
          ],
          if (widget.resumeDay > 0) ...[
            const SizedBox(height: AppSpace.lg),
            Text(
              l10n.plansStatusResume(widget.resumeDay + 1),
              style: AppTypography.body(size: 12, color: a.textSecondary),
            ),
          ],
          if (widget.replaces != null) ...[
            const SizedBox(height: AppSpace.lg),
            Text(
              l10n.plansPreviewReplaces(widget.replaces!),
              style: AppTypography.body(size: 12, color: a.textSecondary),
            ),
          ],
          const SizedBox(height: AppSpace.lg),
          CopperCta(
            label: widget.resumeDay > 0
                ? l10n.plansResumeCta
                : l10n.plansStartCta,
            leading: CinematicGlyph.book,
            onTap: () => Navigator.of(context).pop(widget.motive ?? ''),
          ),
        ],
      ),
    );
  }
}
