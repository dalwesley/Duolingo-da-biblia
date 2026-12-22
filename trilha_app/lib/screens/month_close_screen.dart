import 'dart:async';
import 'dart:math' as math;
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_language.dart';
import '../services/analytics_service.dart';
import '../services/app_update_service.dart';
import '../services/backend_service.dart';
import '../services/bible_service.dart';
import '../services/league_service.dart';
import '../services/month_close_service.dart';
import '../services/progress_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../utils/layout_utils.dart';
import '../widgets/act_feel.dart';
import '../widgets/app_sheet.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/cloud_mascot.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/month_close_visuals.dart';
import '../widgets/reveal_stage.dart';
import '../widgets/stway_brand.dart';
import '../widgets/ui_primitives.dart';

/// Nome do mês ("Dezembro") no idioma do app.
String monthCloseName(BuildContext context, String month) {
  final y = int.tryParse(month.substring(0, 4)) ?? DateTime.now().year;
  final m = int.tryParse(month.substring(5, 7)) ?? 1;
  final name = DateFormat.MMMM(context.l10n.localeName).format(DateTime(y, m));
  return name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);
}

/// Nome do mês como vai no meio da frase ("dezembro"; "December").
String monthCloseNameInline(BuildContext context, String month) {
  final y = int.tryParse(month.substring(0, 4)) ?? DateTime.now().year;
  final m = int.tryParse(month.substring(5, 7)) ?? 1;
  return DateFormat.MMMM(context.l10n.localeName).format(DateTime(y, m));
}

/// O mês seguinte a [month] ("YYYY-MM").
String monthCloseNext(String month) {
  final y = int.tryParse(month.substring(0, 4)) ?? DateTime.now().year;
  final m = int.tryParse(month.substring(5, 7)) ?? 1;
  return LeagueService.monthKey(DateTime(y, m + 1, 1));
}

/// Tom de cada prêmio (selo e luz do slide).
Color monthAwardAccent(MonthAwardType type) => switch (type) {
  MonthAwardType.podium => AppRoles.reward,
  MonthAwardType.constante => AppRoles.reward,
  MonthAwardType.guardiao => AppRoles.navBible,
  MonthAwardType.companheiro => AppRoles.presence,
  MonthAwardType.desafiante => AppRoles.duel,
};

/// Nome do prêmio ("Constante", "1º lugar no pódio").
String monthAwardName(
  BuildContext context,
  MonthAwardType type, {
  int place = 0,
}) {
  final l10n = context.l10n;
  return switch (type) {
    MonthAwardType.podium => l10n.monthTitlePodium(place),
    MonthAwardType.constante => l10n.monthTitleConstante,
    MonthAwardType.guardiao => l10n.monthTitleGuardiao,
    MonthAwardType.companheiro => l10n.monthTitleCompanheiro,
    MonthAwardType.desafiante => l10n.monthTitleDesafiante,
  };
}

/// Linha do número de um prêmio ("16 dias", "72 capítulos").
String monthAwardLine(BuildContext context, MonthAwardType type, int value) {
  final l10n = context.l10n;
  return switch (type) {
    MonthAwardType.podium => l10n.monthCloseSteps(value),
    MonthAwardType.constante => l10n.monthCloseConstanteLine(value),
    MonthAwardType.guardiao => l10n.monthCloseGuardiaoLine(value),
    MonthAwardType.companheiro => l10n.monthCloseCompanheiroLine(value),
    MonthAwardType.desafiante => l10n.monthCloseDesafianteLine(value),
  };
}

CinematicGlyph monthAwardGlyph(MonthAwardType type) => switch (type) {
  MonthAwardType.podium => CinematicGlyph.podium,
  MonthAwardType.constante => CinematicGlyph.calendar,
  MonthAwardType.guardiao => CinematicGlyph.book,
  MonthAwardType.companheiro => CinematicGlyph.people,
  MonthAwardType.desafiante => CinematicGlyph.flame,
};

/// Nome de livro por abreviação (tradução atual); sem a Bíblia carregada,
/// a própria abreviação.
Future<Map<String, String>> _bookNames(MonthClose close) async {
  final wanted = {
    for (final w
        in close.titles[MonthAwardType.guardiao]?.winners ??
            const <MonthWinner>[])
      if (w.book != null) w.book!.toLowerCase(),
  };
  if (wanted.isEmpty) return const {};
  try {
    final books = await BibleService.instance.books();
    return {
      for (final b in books)
        if (wanted.contains(b.abbrev.toLowerCase()))
          b.abbrev.toLowerCase(): b.name,
    };
  } catch (_) {
    return const {};
  }
}

/// Abre o resumo do mês em stories e marca como visto. [preview] (o
/// Laboratório): não marca nem busca nada; usa [mine] e [nextGoal].
Future<void> openMonthClose(
  BuildContext context,
  MonthClose close, {
  bool preview = false,
  ({int scenes, int days})? mine,
  int? nextGoal,
}) async {
  final uid = context.read<BackendService>().uid ?? '';
  final backend = context.read<BackendService>();
  final loaded =
      await Future.wait<Object?>([
        _bookNames(close),
        if (!preview) MonthCloseService.instance.myMonth(close.month, uid),
        if (!preview) backend.fetchCaravanGoal(),
      ]).timeout(
        const Duration(seconds: 6),
        onTimeout: () => [const <String, String>{}],
      );
  if (!context.mounted) return;
  if (!preview) {
    mine = loaded.length > 1 ? loaded[1] as ({int scenes, int days})? : null;
    final goal = loaded.length > 2
        ? loaded[2] as ({int scenes, int goal})?
        : null;
    nextGoal = goal?.goal;
    unawaited(MonthCloseService.instance.markOpened(close.month, uid));
    unawaited(
      AnalyticsService.instance.logEvent('month_close_open', {
        'month': close.month,
      }),
    );
  }
  await Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => MonthCloseScreen(
        close: close,
        bookNames: loaded.first as Map<String, String>? ?? const {},
        mine: mine,
        nextGoal: nextGoal,
      ),
    ),
  );
}

/// Folha na Home: o mês fechou. Uma vez; o botão abre os stories.
Future<void> showMonthCloseSheet(BuildContext context, MonthClose close) async {
  final uid = context.read<BackendService>().uid ?? '';
  final mine = [
    if (close.placeOf(uid) > 0)
      monthAwardName(context, MonthAwardType.podium, place: close.placeOf(uid)),
    for (final t in close.titlesOf(uid)) monthAwardName(context, t.type),
  ];
  unawaited(MonthCloseService.instance.markOpened(close.month, uid));
  final open = await showAppSheet<bool>(
    context,
    builder: (ctx) {
      final l10n = ctx.l10n;
      return AppSheetPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSheetHeader(
              title: l10n.monthCloseSheetTitle(
                monthCloseName(ctx, close.month),
              ),
              subtitle: mine.isEmpty
                  ? l10n.monthCloseSheetBody
                  : l10n.monthCloseSheetBodyWon(mine.join(' · ')),
              face: mine.isEmpty ? CloudFace.feliz : CloudFace.sucesso,
              center: true,
            ),
            const SizedBox(height: AppSpace.xl),
            CopperCta(
              label: l10n.monthCloseSheetCta,
              onTap: () => Navigator.pop(ctx, true),
              dense: true,
            ),
            const SizedBox(height: AppSpace.sm),
            TextCta(label: l10n.commonClose, onTap: () => Navigator.pop(ctx)),
            SizedBox(height: MediaQuery.viewPaddingOf(ctx).bottom),
          ],
        ),
      );
    },
  );
  if (open == true && context.mounted) await openMonthClose(context, close);
}

/// Momento marcado dentro de um slide (fração do ritmo): tremor, som.
class _Cue {
  final double at;
  final VoidCallback fire;

  const _Cue(this.at, this.fire);
}

class _Page {
  final String id;
  final Color accent;
  final Widget Function(BuildContext) build;
  final Duration duration;
  final List<_Cue> cues;
  final bool last;

  const _Page(
    this.id,
    this.accent,
    this.build, {
    this.duration = const Duration(milliseconds: 2200),
    this.cues = const [],
    this.last = false,
  });
}

/// O mês da Caravana fechou, contado como uma história: a procissão, a
/// meta dia a dia, o pódio que sobe (3º, 2º, 1º), cada título carimbado,
/// o seu mês e o cartão para guardar, com o mês que começa. Toque à
/// direita avança (no meio de uma animação, completa); à esquerda volta.
/// Celebra quem levou; ninguém aparece como "pior".
class MonthCloseScreen extends StatefulWidget {
  final MonthClose close;
  final Map<String, String> bookNames;

  /// Minhas cenas e dias no mês (servidor); null sem rede.
  final ({int scenes, int days})? mine;

  /// Meta coletiva do mês que começou; null sem rede.
  final int? nextGoal;

  const MonthCloseScreen({
    super.key,
    required this.close,
    this.bookNames = const {},
    this.mine,
    this.nextGoal,
  });

  @override
  State<MonthCloseScreen> createState() => _MonthCloseScreenState();
}

class _MonthCloseScreenState extends State<MonthCloseScreen>
    with TickerProviderStateMixin {
  final _posterKey = GlobalKey();

  /// O slide inteiro (luz + conteúdo), para compartilhar cada página.
  final _slideKey = GlobalKey();
  bool _capturing = false;
  final _stageKey = GlobalKey();
  final _focusKeys = <int, GlobalKey>{};

  /// Centro da luz e dos raios: segue o ícone de cada slide (medido depois
  /// do layout); até medir, um terço da altura.
  Offset _focus = const Offset(0.5, 0.3);
  int _shown = 0;

  /// Marca o ponto que vira o centro dos raios no slide atual.
  GlobalKey get _here => _focusKeys.putIfAbsent(_shown, GlobalKey.new);
  bool _sharing = false;
  int _index = 0;
  int _confettiShot = 0;
  List<_Cue> _cues = const [];
  double _lastBeat = 0;
  List<_Page>? _pagesCache;

  late final AnimationController _rays = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 48),
  );
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..addListener(_onBeat);

  MonthClose get _c => widget.close;
  MonthJourney get _j => widget.close.journey;

  String get _uid {
    try {
      return context.read<BackendService>().uid ?? '';
    } catch (_) {
      return '';
    }
  }

  bool get _still => MediaQuery.disableAnimationsOf(context);

  int get _monthLength {
    final y = int.tryParse(_c.month.substring(0, 4)) ?? 2026;
    final m = int.tryParse(_c.month.substring(5, 7)) ?? 1;
    return DateTime(y, m + 1, 0).day;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_still) _rays.repeat();
      ActHaptics.light();
      _start(_pages()[0]);
    });
  }

  @override
  void dispose() {
    _rays.dispose();
    _beat.dispose();
    super.dispose();
  }

  /// Leva o centro dos raios para o ícone do slide atual.
  void _measureFocus() {
    if (!mounted) return;
    final stage = _stageKey.currentContext?.findRenderObject() as RenderBox?;
    final mark =
        _focusKeys[_shown]?.currentContext?.findRenderObject() as RenderBox?;
    if (stage == null || mark == null) return;
    if (!stage.hasSize || !mark.hasSize || !mark.attached) return;
    final c = mark.localToGlobal(
      mark.size.center(Offset.zero),
      ancestor: stage,
    );
    final f = Offset(
      (c.dx / stage.size.width).clamp(0.0, 1.0),
      (c.dy / stage.size.height).clamp(0.0, 1.0),
    );
    if ((f - _focus).distance > 0.004) setState(() => _focus = f);
  }

  void _onBeat() {
    final v = _beat.value;
    final crossed = [
      for (final c in _cues)
        if (c.at > _lastBeat && c.at <= v) c,
    ];
    _lastBeat = v;
    // Pulou a animação: só o último momento soa.
    if (crossed.isNotEmpty) crossed.last.fire();
  }

  void _start(_Page page) {
    _cues = page.cues;
    _lastBeat = 0;
    _beat.duration = page.duration;
    if (_still) {
      _lastBeat = 1;
      _beat.value = 1;
    } else {
      _beat.forward(from: 0);
    }
  }

  Animation<double> _slice(
    double from,
    double to, [
    Curve curve = Curves.easeOutCubic,
  ]) => CurvedAnimation(
    parent: _beat,
    curve: Interval(from.clamp(0.0, 1.0), to.clamp(0.0, 1.0), curve: curve),
  );

  Widget _rise(double from, Widget child) =>
      RevealRise(anim: _slice(from, from + 0.22), child: child);

  void _tap(int delta, List<_Page> pages) {
    if (delta > 0 && _beat.isAnimating && _beat.value < 0.92) {
      _beat.stop();
      _beat.value = 1;
      return;
    }
    final next = (_index + delta).clamp(0, pages.length - 1);
    if (next == _index) return;
    ActHaptics.tap();
    setState(() => _index = next);
    _start(pages[next]);
  }

  void _celebrate() {
    ActHaptics.success();
    SoundService.instance.playComplete(boss: true);
    if (mounted) setState(() => _confettiShot++);
  }

  /// Compartilha a página atual como imagem: o slide inteiro, sem os
  /// botões e com a marca STWAY; [poster] (última página): só o cartão.
  Future<void> _share({bool poster = false}) async {
    if (_sharing) return;
    final page = _pages()[_index.clamp(0, _pages().length - 1)];
    // A animação termina antes da foto, sem tocar os efeitos de novo.
    _lastBeat = 1;
    _beat.stop();
    _beat.value = 1;
    setState(() {
      _sharing = true;
      _capturing = !poster;
    });
    final text = context.l10n.monthCloseShareText(
      monthCloseName(context, _c.month),
      AppUpdateService.androidStoreUrl,
    );
    try {
      await WidgetsBinding.instance.endOfFrame;
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          (poster ? _posterKey : _slideKey).currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      final image = await boundary?.toImage(pixelRatio: poster ? 3 : 2.5);
      final bytes = await image?.toByteData(format: ui.ImageByteFormat.png);
      if (mounted && _capturing) setState(() => _capturing = false);
      if (bytes == null) {
        await SharePlus.instance.share(ShareParams(text: text));
      } else {
        final file = File(
          '${Directory.systemTemp.path}/stway_caravana_${_c.month}_${page.id}.png',
        );
        await file.writeAsBytes(bytes.buffer.asUint8List());
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path, mimeType: 'image/png')],
            text: text,
          ),
        );
      }
      unawaited(
        AnalyticsService.instance.logEvent('month_close_share', {
          'month': _c.month,
          'page': page.id,
        }),
      );
    } catch (e) {
      debugPrint('Fechamento do mês: compartilhar falhou: $e');
    } finally {
      if (mounted) {
        setState(() {
          _sharing = false;
          _capturing = false;
        });
      }
    }
  }

  // ── Roteiro ───────────────────────────────────────────────────────────

  bool get _won =>
      _uid.isNotEmpty && (_c.placeOf(_uid) > 0 || _c.titlesOf(_uid).isNotEmpty);

  List<_Page> _pages() => _pagesCache ??= _buildPages();

  List<_Page> _buildPages() {
    const gold = AppRoles.reward;
    final t = _c.titles;
    final showGoal = !_j.isEmpty && _j.goal > 0;
    return [
      _Page(
        'cover',
        gold,
        _cover,
        duration: const Duration(milliseconds: 2800),
      ),
      if (showGoal)
        _Page(
          'goal',
          _j.goalMet ? AppRoles.reward : AppRoles.presence,
          _goal,
          duration: const Duration(milliseconds: 4800),
          cues: [
            _Cue(StampIn.landAt, ActHaptics.confirm),
            if (_j.goalDay case final day?)
              _Cue(
                _goalFrom + (_goalTo - _goalFrom) * (day - 0.5) / _monthLength,
                () {
                  ActHaptics.success();
                  SoundService.instance.playCorrect();
                },
              ),
            _Cue(0.84, ActHaptics.light),
          ],
        ),
      for (final p in _c.podiums)
        _Page(
          'podium_${p.key}',
          _podiumAccent(p.key),
          (ctx) => _podium(ctx, p.key, p.value),
          duration: const Duration(milliseconds: 3800),
          cues: [
            for (final place in const [3, 2])
              if (p.value.any((w) => w.place == place))
                _Cue(PodiumStage.landAt[place]!, ActHaptics.confirm),
            if (p.value.any((w) => w.place == 1))
              _Cue(PodiumStage.landAt[1]!, () {
                ActHaptics.success();
                SoundService.instance.playComplete();
              }),
          ],
        ),
      for (final type in const [
        MonthAwardType.constante,
        MonthAwardType.guardiao,
        MonthAwardType.companheiro,
        MonthAwardType.desafiante,
      ])
        if (t[type] != null)
          _Page(
            type.name,
            monthAwardAccent(type),
            (ctx) => _title(ctx, t[type]!),
            duration: const Duration(milliseconds: 2600),
            cues: [
              _Cue(StampIn.landAt, () {
                ActHaptics.success();
                SoundService.instance.playCorrect();
              }),
            ],
          ),
      _Page(
        'you',
        gold,
        _you,
        duration: const Duration(milliseconds: 2600),
        cues: [if (_won) _Cue(0.62, _celebrate)],
      ),
      _Page(
        'keep',
        gold,
        _keep,
        duration: const Duration(milliseconds: 1800),
        last: true,
      ),
    ];
  }

  Color _podiumAccent(String key) => switch (key) {
    'semente' => AppRoles.observation,
    'caminhada' => AppRoles.comprehension,
    'profundezas' => AppRoles.interpretation,
    _ => AppRoles.reward,
  };

  @override
  Widget build(BuildContext context) {
    final pages = _pages();
    final index = _index.clamp(0, pages.length - 1);
    final page = pages[index];
    final next = monthCloseNameInline(context, monthCloseNext(_c.month));
    _shown = index;
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureFocus());
    return Scaffold(
      backgroundColor: AppColors.night,
      body: RepaintBoundary(
        key: _slideKey,
        child: _body(context, pages, index, page, next),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    List<_Page> pages,
    int index,
    _Page page,
    String next,
  ) {
    final l10n = context.l10n;
    return Stack(
      key: _stageKey,
      fit: StackFit.expand,
      children: [
        // Fundo opaco dentro da captura: a luz mistura cores sobre ele (sem
        // isso a imagem compartilhada sai com o fundo transparente quebrado).
        const ColoredBox(color: AppColors.night),
        Positioned.fill(
          child: RepaintBoundary(
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: page.accent),
              duration: AppMotion.scene,
              builder: (_, color, _) => TweenAnimationBuilder<Offset>(
                tween: Tween(end: _focus),
                duration: AppMotion.scene,
                curve: Curves.easeOutCubic,
                builder: (_, focus, _) => RevealStage(
                  rays: _rays,
                  color: color ?? page.accent,
                  focus: focus,
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Column(
            children: [
              Opacity(
                opacity: _capturing ? 0 : 1,
                child: RevealTopBar(
                  count: pages.length,
                  index: index,
                  onClose: () => Navigator.of(context).pop(),
                  showBack: true,
                  onBack: index == 0 ? null : () => _tap(-1, pages),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) => _tap(
                      d.localPosition.dx < box.maxWidth / 3 ? -1 : 1,
                      pages,
                    ),
                    child: ContentFrame(
                      child: AnimatedSwitcher(
                        duration: AppMotion.standard,
                        transitionBuilder: (child, anim) =>
                            FadeTransition(opacity: anim, child: child),
                        child: KeyedSubtree(
                          key: ValueKey(index),
                          child: page.build(context),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (_capturing)
                const Padding(
                  padding: EdgeInsets.only(bottom: AppSpace.lg),
                  child: StwayWordmark(fontSize: 18, letterSpacing: 5),
                )
              else if (page.last)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.screen,
                    0,
                    AppSpace.screen,
                    AppSpace.md,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CopperCta(
                        label: l10n.commonShare,
                        trailing: CinematicGlyph.share,
                        onTap: _sharing ? null : () => _share(poster: true),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      TextCta(
                        label: l10n.monthCloseNextCta(next),
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.screen,
                    0,
                    AppSpace.screen,
                    AppSpace.md,
                  ),
                  child: Row(
                    children: [
                      // Guarda o lugar à esquerda: o texto fica no meio.
                      const SizedBox(width: _RoundAction.size),
                      Expanded(
                        child: FadeTransition(
                          opacity: _slice(0.85, 1),
                          child: Text(
                            l10n.yearReviewTap,
                            textAlign: TextAlign.center,
                            style: AppTypography.label(
                              size: 12,
                              color: AppColors.textOnDark.withValues(
                                alpha: 0.55,
                              ),
                            ),
                          ),
                        ),
                      ),
                      _RoundAction(
                        glyph: CinematicGlyph.share,
                        label: l10n.commonShare,
                        onTap: _sharing ? null : _share,
                        accent: true,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (_confettiShot > 0 && !_capturing)
          Positioned.fill(
            child: IgnorePointer(
              child: ConfettiOverlay(
                key: ValueKey(_confettiShot),
                active: true,
                cinematic: true,
              ),
            ),
          ),
      ],
    );
  }

  // ── Slides ────────────────────────────────────────────────────────────
  //
  // Todo slide: o ícone no centro da luz ([_hero] marca o ponto), o Anan
  // ao lado e um título grande na cor do slide.

  String _name(MonthWinner w) => (w.name == null || w.name!.isEmpty)
      ? context.l10n.monthCloseUnnamed
      : w.name!;

  /// O ícone do slide: os raios centram nele.
  Widget _hero(Widget child) => KeyedSubtree(key: _here, child: child);

  /// O Anan entra com um pulo em [at] do ritmo.
  Widget _anan(CloudFace face, double size, double at) => ScaleTransition(
    scale: _slice(at, at + 0.22, Curves.elasticOut),
    child: CloudMascot(face: face, size: size, react: false),
  );

  /// [hero] com o Anan sentado à direita, embaixo.
  Widget _withAnan(
    Widget hero, {
    required CloudFace face,
    required double at,
    double size = 64,
  }) => Stack(
    clipBehavior: Clip.none,
    alignment: Alignment.center,
    children: [
      _hero(hero),
      Positioned(
        right: -size * 0.55,
        bottom: -size * 0.05,
        child: _anan(face, size, at),
      ),
    ],
  );

  Widget _cover(BuildContext context) {
    final l10n = context.l10n;
    final month = monthCloseNameInline(context, _c.month);
    const height = 230.0;
    return RevealCentered(
      scroll: true,
      children: [
        _rise(
          0.02,
          SectionLabel(l10n.monthCloseEyebrow, color: AppRoles.reward),
        ),
        const SizedBox(height: AppSpace.xs),
        _rise(0.06, _Title(l10n.monthCloseCoverTitle(month))),
        const SizedBox(height: AppSpace.md),
        SizedBox(
          height: height + 30,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              CaravanProcession(
                time: _rays,
                intro: _slice(0.1, 0.6, Curves.easeInOutCubic),
                walkers: _c.walkers,
                accent: AppRoles.reward,
                height: height,
              ),
              // O horizonte, para onde a Caravana vai: centro dos raios.
              Positioned(
                top: height * 0.06 - 4,
                child: _hero(const SizedBox(width: 8, height: 8)),
              ),
              // O Anan na largada da estrada; as lanternas saem dele.
              Positioned(bottom: 0, child: _anan(CloudFace.sucesso, 84, 0.02)),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        if (_j.scenes > 0) ...[
          _CountUp(value: _j.scenes, anim: _slice(0.4, 0.9)),
          _rise(0.5, _Line(l10n.monthCloseCoverScenes(_j.scenes))),
          const SizedBox(height: AppSpace.xs),
        ],
        if (_c.walkers > 0)
          _rise(
            0.62,
            _Line(l10n.monthCloseWalkers(_c.walkers), faint: _j.scenes > 0),
          ),
      ],
    );
  }

  /// Ritmo do slide da meta: o selo carimba, depois os dias acendem.
  static const _goalFrom = 0.3;
  static const _goalTo = 0.8;

  Widget _goal(BuildContext context) {
    final l10n = context.l10n;
    final days = _j.daily;
    final fill = _slice(_goalFrom, _goalTo, Curves.linear);
    final percent = (_j.scenes * 100 / _j.goal).round();
    final tone = _j.goalMet ? AppRoles.reward : AppRoles.presence;
    return RevealCentered(
      scroll: true,
      children: [
        _withAnan(
          StampIn(
            beat: _beat,
            size: 92,
            accent: tone,
            child: MonthSeal(
              glyph: CinematicGlyph.flag,
              accent: tone,
              size: 92,
            ),
          ),
          face: _j.goalMet ? CloudFace.sucesso : CloudFace.feliz,
          at: StampIn.landAt,
          size: 56,
        ),
        _rise(0.28, _Title(l10n.monthCloseGoalEyebrow, color: tone)),
        const SizedBox(height: AppSpace.sm),
        AnimatedBuilder(
          animation: fill,
          builder: (context, _) {
            final lit = (fill.value * _monthLength).floor();
            var sum = 0;
            for (var i = 0; i < lit && i < days.length; i++) {
              sum += days[i];
            }
            if (fill.value >= 1) sum = _j.scenes;
            final reached = sum >= _j.goal;
            return Column(
              children: [
                _Big('$sum', size: 64, color: reached ? AppRoles.reward : null),
                _Line(l10n.monthCloseGoalOf(_j.goal), faint: true),
                const SizedBox(height: AppSpace.sm),
                _GoalBar(value: sum / _j.goal, reached: reached),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpace.lg),
        MonthCalendar(
          month: _c.month,
          values: days,
          progress: fill,
          accent: AppRoles.presence,
          mark: _j.goalDay,
          maxCell: 32,
        ),
        const SizedBox(height: AppSpace.lg),
        if (_j.goalDay case final day?) ...[
          _rise(0.84, _Headline(l10n.monthCloseGoalMet(day), size: 26)),
          if (percent > 100) ...[
            const SizedBox(height: AppSpace.xs),
            _rise(0.88, _Line(l10n.monthCloseGoalBeyond(percent))),
          ],
        ] else ...[
          _rise(0.84, _Headline(l10n.monthCloseGoalMissed(percent), size: 26)),
          const SizedBox(height: AppSpace.xs),
          _rise(0.88, _Line(l10n.monthCloseGoalMissedLine)),
        ],
      ],
    );
  }

  Widget _podium(BuildContext context, String key, List<MonthWinner> list) {
    final l10n = context.l10n;
    final mode = switch (key) {
      'semente' => l10n.modeSementeLabel,
      'caminhada' => l10n.modeCaminhadaLabel,
      'profundezas' => l10n.modeProfundezasLabel,
      _ => null,
    };
    final accent = _podiumAccent(key);
    return RevealCentered(
      scroll: true,
      children: [
        _rise(
          0.0,
          SectionLabel(monthCloseName(context, _c.month), color: accent),
        ),
        const SizedBox(height: AppSpace.xs),
        _rise(
          0.02,
          _Title(
            mode == null
                ? l10n.monthClosePodium
                : l10n.monthClosePodiumMode(mode),
            color: accent,
          ),
        ),
        const SizedBox(height: AppSpace.xl),
        Stack(
          clipBehavior: Clip.none,
          children: [
            PodiumStage(
              winners: list,
              me: _uid,
              beat: _beat,
              accent: key == 'all' ? AppRoles.presence : accent,
              nameOf: _name,
              stepsLabel: l10n.monthCloseSteps,
              youLabel: l10n.monthClosePodiumYou,
              focusKey: _here,
            ),
            // O Anan aplaude ao pé do pódio quando o 1º lugar sobe.
            Positioned(
              left: -6,
              bottom: -10,
              child: _anan(CloudFace.sucesso, 58, PodiumStage.landAt[1]!),
            ),
          ],
        ),
      ],
    );
  }

  String _what(MonthAwardType type) {
    final l10n = context.l10n;
    return switch (type) {
      MonthAwardType.constante => l10n.monthTitleConstanteWhat,
      MonthAwardType.guardiao => l10n.monthTitleGuardiaoWhat,
      MonthAwardType.companheiro => l10n.monthTitleCompanheiroWhat,
      MonthAwardType.desafiante => l10n.monthTitleDesafianteWhat,
      MonthAwardType.podium => '',
    };
  }

  Widget _title(BuildContext context, MonthTitle t) {
    final l10n = context.l10n;
    final accent = monthAwardAccent(t.type);
    final guardiao = t.type == MonthAwardType.guardiao;
    // Guardião: o livro de quem levou; com a Bíblia escondida no perfil,
    // sem livro e sem número.
    final allHidden = guardiao && t.winners.every((w) => w.hidden);
    String heading = monthAwardName(context, t.type);
    if (guardiao) {
      final books = {
        for (final w in t.winners)
          if (!w.hidden && w.book != null)
            widget.bookNames[w.book!.toLowerCase()] ?? w.book!,
      };
      heading = books.length == 1
          ? l10n.monthCloseGuardiao(books.first)
          : l10n.monthCloseGuardiaoPlain;
    } else if (t.type == MonthAwardType.companheiro) {
      heading = l10n.monthCloseCompanheiro;
    }
    final names = t.type == MonthAwardType.companheiro
        ? [for (final p in t.pairs) p.map(_name).join(' + ')]
        : [for (final w in t.winners) _name(w)];
    final count = _slice(0.58, 0.9);
    final mine = t.has(_uid);
    return RevealCentered(
      scroll: true,
      children: [
        _withAnan(
          StampIn(
            beat: _beat,
            size: 136,
            accent: accent,
            child: MonthSeal(
              glyph: monthAwardGlyph(t.type),
              accent: accent,
              size: 136,
            ),
          ),
          face: CloudFace.sucesso,
          at: StampIn.landAt + 0.04,
          size: 68,
        ),
        const SizedBox(height: AppSpace.sm),
        _rise(0.34, _Title(heading, color: accent, size: 38)),
        const SizedBox(height: AppSpace.xs),
        _rise(0.4, _Line(_what(t.type), faint: true)),
        const SizedBox(height: AppSpace.lg),
        _rise(
          0.44,
          MonthFaces(
            winners: t.type == MonthAwardType.companheiro
                ? [for (final p in t.pairs) ...p]
                : t.winners,
            nameOf: _name,
            me: _uid,
            ring: accent,
            size: names.length > 2 ? 56 : 72,
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        for (var i = 0; i < names.length; i++)
          _rise(
            0.5 + i * 0.05,
            _Headline(
              names[i],
              size: names.length > 2 ? 26 : 32,
              color: mine ? AppRoles.reward : null,
            ),
          ),
        if (!allHidden) ...[
          const SizedBox(height: AppSpace.sm),
          FadeTransition(
            opacity: count,
            child: AnimatedBuilder(
              animation: count,
              builder: (context, _) => _Line(
                monthAwardLine(
                  context,
                  t.type,
                  (t.value * count.value).round(),
                ),
              ),
            ),
          ),
        ],
        if (names.length > 1) ...[
          const SizedBox(height: AppSpace.xs),
          _rise(0.64, _Line(l10n.monthCloseTie, faint: true)),
        ],
      ],
    );
  }

  /// O que [uid] levou: (tipo, lugar no pódio).
  List<(MonthAwardType, int)> _mine() {
    final uid = _uid;
    if (uid.isEmpty) return const [];
    final place = _c.placeOf(uid);
    return [
      if (place > 0) (MonthAwardType.podium, place),
      for (final t in _c.titlesOf(uid)) (t.type, 0),
    ];
  }

  /// Meus dias no mês: 1 = caminhei (aparelho), índice 0 = dia 1.
  List<int> _myDays() {
    final played = context.read<ProgressService>().playDates;
    return [
      for (var d = 1; d <= _monthLength; d++)
        played.contains('${_c.month}-${d.toString().padLeft(2, '0')}') ? 1 : 0,
    ];
  }

  int _dayCount(List<int> myDays) =>
      widget.mine?.days ?? myDays.where((d) => d > 0).length;

  Widget _you(BuildContext context) {
    final l10n = context.l10n;
    final won = _mine();
    final myDays = _myDays();
    final days = _dayCount(myDays);
    final scenes = widget.mine?.scenes ?? 0;
    final month = monthCloseNameInline(context, _c.month);
    final mascot = _hero(
      ScaleTransition(
        scale: _slice(0, 0.4, Curves.elasticOut),
        child: CloudMascot(
          face: won.isNotEmpty ? CloudFace.sucesso : CloudFace.feliz,
          size: 120,
        ),
      ),
    );
    final title = _rise(0.15, _Title(l10n.monthCloseYouEyebrowMonth(month)));
    if (days == 0 && won.isEmpty) {
      return RevealCentered(
        scroll: true,
        children: [
          mascot,
          const SizedBox(height: AppSpace.md),
          title,
          const SizedBox(height: AppSpace.md),
          _rise(0.25, _Line(l10n.monthCloseYouNone)),
        ],
      );
    }
    return RevealCentered(
      scroll: true,
      children: [
        mascot,
        const SizedBox(height: AppSpace.md),
        title,
        const SizedBox(height: AppSpace.sm),
        _rise(
          0.2,
          _Headline(
            [
              if (days > 0) l10n.monthCloseYouDaysShort(days),
              if (scenes > 0) l10n.monthCloseYouScenesShort(scenes),
            ].join(' · '),
            size: 28,
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        MonthCalendar(
          month: _c.month,
          values: myDays,
          progress: _slice(0.2, 0.6, Curves.easeInOut),
          accent: AppRoles.reward,
          maxCell: 24,
        ),
        if (scenes > 0 && _j.scenes > 0) ...[
          const SizedBox(height: AppSpace.md),
          _rise(
            0.5,
            _Line(
              l10n.monthCloseYouPart(
                l10n.monthCloseYouScenesShort(scenes),
                _j.scenes,
              ),
            ),
          ),
        ],
        if (won.isNotEmpty) ...[
          const SizedBox(height: AppSpace.lg),
          _rise(0.56, _Line(l10n.monthCloseYouWon)),
          const SizedBox(height: AppSpace.sm),
          _rise(
            0.6,
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpace.lg,
              runSpacing: AppSpace.md,
              children: [
                for (final (type, place) in won)
                  _SealTag(
                    type: type,
                    label: monthAwardName(context, type, place: place),
                    size: 60,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _keep(BuildContext context) {
    final l10n = context.l10n;
    final next = monthCloseNext(_c.month);
    final nextName = monthCloseName(context, next);
    return RevealCentered(
      scroll: true,
      children: [
        _rise(
          0.0,
          Stack(
            clipBehavior: Clip.none,
            children: [
              _hero(RepaintBoundary(key: _posterKey, child: _poster(context))),
              // O Anan espia por cima do cartão (fica fora da imagem).
              Positioned(
                top: -34,
                right: -6,
                child: _anan(CloudFace.feliz, 60, 0.12),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xl),
        _rise(0.3, _Title(l10n.monthCloseNextEyebrow(nextName), size: 30)),
        if (widget.nextGoal case final goal?) ...[
          const SizedBox(height: AppSpace.xs),
          _rise(0.36, _Line(l10n.monthCloseNextGoal(goal))),
        ],
        const SizedBox(height: AppSpace.xs),
        _rise(0.42, _Line(l10n.monthCloseNextLine, faint: true)),
      ],
    );
  }

  /// Cartão para guardar e compartilhar: o meu mês na Caravana.
  Widget _poster(BuildContext context) {
    final l10n = context.l10n;
    final won = _mine();
    final myDays = _myDays();
    final days = _dayCount(myDays);
    final y = _c.month.substring(0, 4);
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(AppColors.night, AppRoles.reward, 0.16)!,
            AppColors.night,
          ],
        ),
        border: Border.all(
          color: AppRoles.reward.withValues(alpha: 0.7),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const StwayWordmark(fontSize: 16, letterSpacing: 5),
          const SizedBox(height: AppSpace.sm),
          SectionLabel(
            l10n.monthClosePosterEyebrow(monthCloseName(context, _c.month), y),
            color: AppRoles.reward,
          ),
          const SizedBox(height: AppSpace.md),
          if (won.isNotEmpty)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 2,
              runSpacing: AppSpace.sm,
              children: [
                for (final (type, place) in won)
                  _SealTag(
                    type: type,
                    label: monthAwardName(context, type, place: place),
                    size: 52,
                    width: 94,
                  ),
              ],
            )
          else if (days > 0) ...[
            _Line(l10n.monthClosePosterWalked, faint: true),
            _Big(l10n.monthCloseYouDaysShort(days), size: 44),
          ],
          if (days > 0) ...[
            const SizedBox(height: AppSpace.md),
            MonthCalendar(
              month: _c.month,
              values: myDays,
              progress: const AlwaysStoppedAnimation(1),
              accent: AppRoles.reward,
              maxCell: 18,
            ),
          ],
          if (_j.scenes > 0) ...[
            const SizedBox(height: AppSpace.md),
            Text(
              l10n.monthClosePosterCaravan(_j.scenes, _c.walkers),
              textAlign: TextAlign.center,
              style: AppTypography.label(
                size: 12,
                color: AppColors.textOnDark.withValues(alpha: 0.75),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Botão redondo do rodapé (voltar, compartilhar). [accent]: ouro, a ação.
class _RoundAction extends StatelessWidget {
  static const size = 52.0;

  final CinematicGlyph glyph;
  final String label;
  final VoidCallback? onTap;
  final bool accent;

  const _RoundAction({
    required this.glyph,
    required this.label,
    required this.onTap,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    const ink = AppColors.textOnDark;
    final fill = accent ? AppRoles.action : ink.withValues(alpha: 0.10);
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap == null
            ? null
            : () {
                ActHaptics.tap();
                onTap!();
              },
        child: Opacity(
          opacity: onTap == null ? 0.5 : 1,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              border: accent
                  ? null
                  : Border.all(color: ink.withValues(alpha: 0.28)),
              boxShadow: [
                if (accent)
                  BoxShadow(
                    color: AppRoles.action.withValues(alpha: 0.45),
                    blurRadius: 16,
                  ),
              ],
            ),
            alignment: Alignment.center,
            child: CinematicIcon(
              glyph: glyph,
              size: 22,
              accent: accent ? AppRoles.onAction : ink,
              framed: false,
            ),
          ),
        ),
      ),
    );
  }
}

class _SealTag extends StatelessWidget {
  final MonthAwardType type;
  final String label;
  final double size;
  final double? width;

  const _SealTag({
    required this.type,
    required this.label,
    this.size = 64,
    this.width,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width ?? math.max(104, size * 2),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MonthSeal(
          glyph: monthAwardGlyph(type),
          accent: monthAwardAccent(type),
          size: size,
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: AppTypography.body(
            size: 13,
            weight: FontWeight.w800,
            color: AppColors.textOnDark,
            height: 1.2,
          ),
        ),
      ],
    ),
  );
}

class _GoalBar extends StatelessWidget {
  final double value;
  final bool reached;

  const _GoalBar({required this.value, required this.reached});

  @override
  Widget build(BuildContext context) {
    final tone = reached ? AppRoles.reward : AppRoles.presence;
    return Container(
      height: 10,
      constraints: const BoxConstraints(maxWidth: 280),
      decoration: BoxDecoration(
        color: AppColors.textOnDark.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(5),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: tone,
            borderRadius: BorderRadius.circular(5),
            boxShadow: [
              BoxShadow(color: tone.withValues(alpha: 0.6), blurRadius: 10),
            ],
          ),
        ),
      ),
    );
  }
}

/// Título do slide: grande, na cor do slide.
class _Title extends StatelessWidget {
  final String text;
  final Color color;
  final double size;

  const _Title(this.text, {this.color = AppRoles.reward, this.size = 34});

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: AppTypography.display(size: size, color: color, height: 1.1),
  );
}

class _Headline extends StatelessWidget {
  final String text;
  final double size;
  final Color? color;

  const _Headline(this.text, {this.size = 36, this.color});

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: AppTypography.display(
      size: size,
      color: color ?? AppColors.textOnDark,
      height: 1.15,
    ),
  );
}

class _Big extends StatelessWidget {
  final String text;
  final double size;
  final Color? color;

  const _Big(this.text, {this.size = 84, this.color});

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: size * 0.06),
      child: Text(
        text,
        maxLines: 1,
        style: AppTypography.display(
          size: size,
          exact: true,
          color: color ?? AppColors.textOnDark,
          height: 1.1,
        ),
      ),
    ),
  );
}

/// Número que sobe de 0 até [value] no ritmo de [anim].
class _CountUp extends StatelessWidget {
  final int value;
  final Animation<double> anim;

  const _CountUp({required this.value, required this.anim});

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: anim,
    child: AnimatedBuilder(
      animation: anim,
      builder: (_, _) =>
          _Big('${(value * anim.value).round()}', color: AppRoles.reward),
    ),
  );
}

class _Line extends StatelessWidget {
  final String text;
  final bool faint;

  const _Line(this.text, {this.faint = false});

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: AppTypography.body(
      size: 17,
      color: AppColors.textOnDark.withValues(alpha: faint ? 0.6 : 0.9),
    ),
  );
}
