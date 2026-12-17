import 'dart:async';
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

/// Abre o resumo do mês em stories e marca como visto.
Future<void> openMonthClose(BuildContext context, MonthClose close) async {
  final books = await _bookNames(close);
  if (!context.mounted) return;
  unawaited(MonthCloseService.instance.markOpened(close.month));
  unawaited(
    AnalyticsService.instance.logEvent('month_close_open', {
      'month': close.month,
    }),
  );
  await Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => MonthCloseScreen(close: close, bookNames: books),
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
  unawaited(MonthCloseService.instance.markOpened(close.month));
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

class _Page {
  final String id;
  final Color accent;
  final Widget Function(BuildContext) build;
  final bool last;
  final bool climax;

  const _Page(
    this.id,
    this.accent,
    this.build, {
    this.last = false,
    this.climax = false,
  });
}

/// O mês da Caravana fechou: capa, pódio(s), cada título, o seu mês e o
/// fim. Toque à direita avança, à esquerda volta. Celebra quem levou;
/// ninguém aparece como "pior" (competição saudável).
class MonthCloseScreen extends StatefulWidget {
  final MonthClose close;
  final Map<String, String> bookNames;

  const MonthCloseScreen({
    super.key,
    required this.close,
    this.bookNames = const {},
  });

  @override
  State<MonthCloseScreen> createState() => _MonthCloseScreenState();
}

class _MonthCloseScreenState extends State<MonthCloseScreen>
    with TickerProviderStateMixin {
  final _slideKey = GlobalKey();
  bool _sharing = false;
  bool _capturing = false;
  int _index = 0;
  int _confettiShot = 0;

  late final AnimationController _rays = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 48),
  );
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  MonthClose get _c => widget.close;

  String get _uid {
    try {
      return context.read<BackendService>().uid ?? '';
    } catch (_) {
      return '';
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!MediaQuery.disableAnimationsOf(context)) _rays.repeat();
      _beat.forward(from: 0);
      ActHaptics.light();
    });
  }

  @override
  void dispose() {
    _rays.dispose();
    _beat.dispose();
    super.dispose();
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
      RevealRise(anim: _slice(from, from + 0.3), child: child);

  Widget _hero(Widget child) =>
      ScaleTransition(scale: _slice(0, 0.45, Curves.elasticOut), child: child);

  void _go(int delta, List<_Page> pages) {
    final next = (_index + delta).clamp(0, pages.length - 1);
    if (next == _index) return;
    ActHaptics.tap();
    setState(() => _index = next);
    _beat.forward(from: 0);
    if (delta > 0 && pages[next].climax) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted || _index != next) return;
        ActHaptics.success();
        SoundService.instance.playComplete(boss: true);
        setState(() => _confettiShot++);
      });
    }
  }

  Future<void> _share() async {
    if (_sharing) return;
    setState(() {
      _sharing = true;
      _capturing = true;
    });
    _beat.value = 1;
    final text = context.l10n.monthCloseShareText(
      monthCloseName(context, _c.month),
      AppUpdateService.androidStoreUrl,
    );
    try {
      await WidgetsBinding.instance.endOfFrame;
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _slideKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      final image = await boundary?.toImage(pixelRatio: 2.5);
      final bytes = await image?.toByteData(format: ui.ImageByteFormat.png);
      if (mounted) setState(() => _capturing = false);
      if (bytes == null) {
        await SharePlus.instance.share(ShareParams(text: text));
      } else {
        final file = File(
          '${Directory.systemTemp.path}/stway_caravana_${_c.month}.png',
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

  List<_Page> _pages() {
    const gold = AppRoles.reward;
    const blue = AppRoles.presence;
    final t = _c.titles;
    return [
      _Page('cover', gold, _cover),
      for (final p in _c.podiums)
        _Page('podium_${p.key}', blue, (ctx) => _podium(ctx, p.key, p.value)),
      if (t[MonthAwardType.constante] != null)
        _Page(
          'constante',
          gold,
          (ctx) => _title(ctx, t[MonthAwardType.constante]!),
        ),
      if (t[MonthAwardType.guardiao] != null)
        _Page(
          'guardiao',
          blue,
          (ctx) => _title(ctx, t[MonthAwardType.guardiao]!),
        ),
      if (t[MonthAwardType.companheiro] != null)
        _Page(
          'companheiro',
          gold,
          (ctx) => _title(ctx, t[MonthAwardType.companheiro]!),
        ),
      if (t[MonthAwardType.desafiante] != null)
        _Page(
          'desafiante',
          blue,
          (ctx) => _title(ctx, t[MonthAwardType.desafiante]!),
        ),
      _Page('you', gold, _you, climax: _won, last: true),
    ];
  }

  bool get _won =>
      _uid.isNotEmpty && (_c.placeOf(_uid) > 0 || _c.titlesOf(_uid).isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final pages = _pages();
    final index = _index.clamp(0, pages.length - 1);
    final page = pages[index];
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.night,
      body: RepaintBoundary(
        key: _slideKey,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: page.accent),
                  duration: AppMotion.scene,
                  builder: (_, color, _) => RevealStage(
                    rays: _rays,
                    color: color ?? page.accent,
                    focus: const Offset(0.5, 0.3),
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
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (d) => _go(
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
                            onTap: _sharing ? null : _share,
                          ),
                          const SizedBox(height: AppSpace.sm),
                          TextCta(
                            label: l10n.commonClose,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.md),
                      child: FadeTransition(
                        opacity: _slice(0.6, 0.9),
                        child: Text(
                          l10n.yearReviewTap,
                          style: AppTypography.label(
                            size: 12,
                            color: AppColors.textOnDark.withValues(alpha: 0.55),
                          ),
                        ),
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
        ),
      ),
    );
  }

  // ── Slides ────────────────────────────────────────────────────────────

  String _name(MonthWinner w) => (w.name == null || w.name!.isEmpty)
      ? context.l10n.monthCloseUnnamed
      : w.name!;

  Widget _cover(BuildContext context) {
    final l10n = context.l10n;
    return RevealCentered(
      scroll: true,
      children: [
        _hero(const CloudMascot(face: CloudFace.sucesso, size: 140)),
        const SizedBox(height: AppSpace.lg),
        _rise(
          0.15,
          SectionLabel(l10n.monthCloseEyebrow, color: AppRoles.reward),
        ),
        const SizedBox(height: AppSpace.sm),
        _rise(
          0.22,
          _Headline(l10n.monthCloseTitle(monthCloseName(context, _c.month))),
        ),
        if (_c.walkers > 0) ...[
          const SizedBox(height: AppSpace.md),
          _rise(0.35, _Line(l10n.monthCloseWalkers(_c.walkers))),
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
    return RevealCentered(
      scroll: true,
      children: [
        _hero(const _Emblem(glyph: CinematicGlyph.podium)),
        const SizedBox(height: AppSpace.lg),
        _rise(
          0.15,
          SectionLabel(
            mode == null
                ? l10n.monthClosePodium
                : l10n.monthClosePodiumMode(mode),
            color: AppRoles.presence,
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        for (var i = 0; i < list.length; i++)
          _rise(
            0.25 + i * 0.08,
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm),
              child: _PodiumRow(
                place: list[i].place,
                name: _name(list[i]),
                steps: l10n.monthCloseSteps(list[i].steps),
                me: list[i].uid == _uid,
              ),
            ),
          ),
      ],
    );
  }

  Widget _title(BuildContext context, MonthTitle t) {
    final l10n = context.l10n;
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
    return RevealCentered(
      scroll: true,
      children: [
        _hero(_Emblem(glyph: monthAwardGlyph(t.type))),
        const SizedBox(height: AppSpace.lg),
        _rise(0.15, SectionLabel(heading, color: AppRoles.reward)),
        const SizedBox(height: AppSpace.md),
        for (var i = 0; i < names.length; i++)
          _rise(
            0.24 + i * 0.06,
            _Headline(names[i], size: names.length > 2 ? 26 : 32),
          ),
        if (!allHidden) ...[
          const SizedBox(height: AppSpace.md),
          _rise(0.4, _Line(monthAwardLine(context, t.type, t.value))),
        ],
        if (names.length > 1) ...[
          const SizedBox(height: AppSpace.xs),
          _rise(0.46, _Line(l10n.monthCloseTie, faint: true)),
        ],
      ],
    );
  }

  Widget _you(BuildContext context) {
    final l10n = context.l10n;
    final uid = _uid;
    final place = uid.isEmpty ? 0 : _c.placeOf(uid);
    final mine = [
      if (place > 0)
        monthAwardName(context, MonthAwardType.podium, place: place),
      if (uid.isNotEmpty)
        for (final t in _c.titlesOf(uid)) monthAwardName(context, t.type),
    ];
    final progress = context.read<ProgressService>();
    final days = progress.playDates.where((d) => d.startsWith(_c.month)).length;
    return RevealCentered(
      scroll: true,
      children: [
        _hero(
          CloudMascot(
            face: mine.isEmpty ? CloudFace.feliz : CloudFace.sucesso,
            size: 130,
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        _rise(
          0.15,
          SectionLabel(l10n.monthCloseYouEyebrow, color: AppRoles.reward),
        ),
        const SizedBox(height: AppSpace.sm),
        if (mine.isNotEmpty) ...[
          _rise(0.22, _Line(l10n.monthCloseYouWon)),
          const SizedBox(height: AppSpace.xs),
          for (var i = 0; i < mine.length; i++)
            _rise(0.28 + i * 0.06, _Headline(mine[i], size: 30)),
        ] else if (days > 0)
          _rise(0.22, _Headline(l10n.monthCloseYouDays(days), size: 30)),
        const SizedBox(height: AppSpace.lg),
        _rise(0.5, _Line(l10n.monthCloseAnanEnd, faint: true)),
      ],
    );
  }
}

class _Headline extends StatelessWidget {
  final String text;
  final double size;

  const _Headline(this.text, {this.size = 36});

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: AppTypography.display(
      size: size,
      color: AppColors.textOnDark,
      height: 1.15,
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

class _Emblem extends StatelessWidget {
  final CinematicGlyph glyph;

  const _Emblem({required this.glyph});

  @override
  Widget build(BuildContext context) {
    const size = 120.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Color.lerp(AppColors.night, AppRoles.reward, 0.26)!,
            AppColors.night,
          ],
        ),
        border: Border.all(
          color: AppRoles.reward.withValues(alpha: 0.8),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: AppRoles.reward.withValues(alpha: 0.4),
            blurRadius: 46,
            spreadRadius: 4,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: CinematicIcon(
        glyph: glyph,
        size: size * 0.42,
        accent: AppRoles.reward,
        framed: false,
      ),
    );
  }
}

class _PodiumRow extends StatelessWidget {
  final int place;
  final String name;
  final String steps;
  final bool me;

  const _PodiumRow({
    required this.place,
    required this.name,
    required this.steps,
    required this.me,
  });

  @override
  Widget build(BuildContext context) {
    const ink = AppColors.textOnDark;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: me ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
        border: Border.all(
          color: (place == 1 ? AppRoles.reward : ink).withValues(
            alpha: me ? 0.7 : 0.25,
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            '$placeº',
            style: AppTypography.display(
              size: 24,
              color: place == 1 ? AppRoles.reward : ink,
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(
                size: 17,
                weight: FontWeight.w700,
                color: ink,
              ),
            ),
          ),
          Text(
            steps,
            style: AppTypography.body(
              size: 14,
              color: ink.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}
