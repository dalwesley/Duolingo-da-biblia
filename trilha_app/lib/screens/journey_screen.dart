import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../models/journey_stop.dart';
import '../services/analytics_service.dart';
import '../services/bible_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/layout_utils.dart';
import '../widgets/act_feel.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/immersive_background.dart';
import '../widgets/journey.dart';
import '../widgets/postcard.dart';
import '../widgets/top_bar.dart';
import '../widgets/ui_primitives.dart';
import 'bible_reader_screen.dart';

/// Jornada em tela cheia: o lugar de agora pintado no topo, e o caminho
/// do Éden à Nova Jerusalém embaixo. A pintura de cada lugar é o postal da
/// cena dele (velado até a cena ser jogada); sem cena, a do livro. Cada lugar traz o capítulo onde
/// aconteceu — ler acende ele na aba Lidos (a jornada segue por passos).
class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key});

  static Future<void> open(BuildContext context) {
    ActHaptics.tap();
    AnalyticsService.instance.logEvent('journey_open');
    return Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const JourneyScreen()));
  }

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> {
  /// Livros da tradução atual, por sigla PT minúscula.
  Map<String, BibleBook> _books = const {};

  @override
  void initState() {
    super.initState();
    BibleService.instance.books().then((list) {
      if (!mounted) return;
      setState(
        () => _books = {for (final b in list) b.abbrev.toLowerCase(): b},
      );
    });
  }

  /// Livro e capítulo do lugar, quando a Bíblia já carregou.
  ({BibleBook book, int chapter})? _passage(JourneyStop stop) {
    final r = stop.reading;
    final book = _books[r.abbrev];
    return book == null ? null : (book: book, chapter: r.chapter);
  }

  void _read(JourneyStop stop) {
    final p = _passage(stop);
    if (p == null) return;
    ActHaptics.tap();
    AnalyticsService.instance.logEvent('journey_read', {
      'stop': stop.placeIndex + 1,
    });
    BibleReaderScreen.open(context, '${p.book.name} ${p.chapter}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = Appearance.of(context);
    // Passos e capítulos lidos: volta do leitor já mostra o visto.
    final progress = context.watch<ProgressService>();
    final steps = progress.steps;
    final readKeys = progress.readBibleChapters.toSet();
    bool isRead(JourneyStop s) => readKeys.contains(
      ProgressService.bibleChapterKey(s.reading.abbrev, s.reading.chapter),
    );

    final here = JourneyStop.forSteps(steps);
    final last = here.number > JourneyStop.placeCount
        ? here.number + 1
        : JourneyStop.placeCount;
    final fmt = NumberFormat.decimalPattern(l10n.localeName);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ImmersiveBackground(
        frameChild: false,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.screen,
                ),
                child: TopBar(
                  title: l10n.journeySheetTitle,
                  subtitle: l10n.journeyStopNumber(here.number),
                  onBack: () => Navigator.pop(context),
                  leadingGlyph: CinematicGlyph.path,
                ),
              ),
              Expanded(
                child: ContentFrame(
                  child: ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      AppSpace.screen,
                      AppSpace.lg,
                      AppSpace.screen,
                      AppSpace.xl + MediaQuery.viewPaddingOf(context).bottom,
                    ),
                    itemCount: last + 2,
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        final p = _passage(here);
                        return _HereHero(
                          stop: here,
                          art: journeyArtFor(here, progress),
                          steps: steps,
                          passage: p == null
                              ? null
                              : '${p.book.name} ${p.chapter}',
                          read: isRead(here),
                          onRead: () => _read(here),
                        );
                      }
                      if (i == 1) {
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(
                            0,
                            AppSpace.section,
                            0,
                            AppSpace.md,
                          ),
                          child: Text(
                            '${l10n.journeySheetLead} ${l10n.journeyReadLead}',
                            style: AppTypography.body(
                              size: 13,
                              color: a.textSecondary,
                            ),
                          ),
                        );
                      }
                      final n = i - 2;
                      final stop = JourneyStop.byNumber(n + 1);
                      final reached = stop.number <= here.number;
                      final current = stop.number == here.number;
                      final p = _passage(stop);
                      final scene = journeyScene(stop);
                      return _StopRow(
                        stop: stop,
                        scene: scene,
                        revealed:
                            scene != null && progress.sceneRevealed(scene),
                        reached: reached,
                        current: current,
                        isFirst: n == 0,
                        isLast: n == last - 1,
                        progress: current ? here.progress(steps) : null,
                        trailing: current
                            ? l10n.journeyHere
                            : l10n.journeyAt(fmt.format(stop.from)),
                        refShort: p == null
                            ? null
                            : '${p.book.short} ${p.chapter}',
                        refLong: p == null
                            ? null
                            : '${p.book.name} ${p.chapter}',
                        read: isRead(stop),
                        onRead: () => _read(stop),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// O lugar de agora: pintura grande, nome, a linha do que aconteceu, a
/// barra até a próxima parada e o capítulo para ler.
class _HereHero extends StatelessWidget {
  final JourneyStop stop;
  final String art;
  final int steps;
  final String? passage;
  final bool read;
  final VoidCallback onRead;

  const _HereHero({
    required this.stop,
    required this.art,
    required this.steps,
    required this.passage,
    required this.read,
    required this.onRead,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = Appearance.of(context);
    final next = stop.next;
    const ink = AppColors.textOnDark;
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppMetrics.cardRadius),
            ),
            child: SizedBox(
              height: 230,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    art,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: AppRoles.reward.withValues(alpha: 0.2),
                    ),
                  ),
                  // Pé da pintura vira noite: o texto lê em qualquer arte.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.night.withValues(alpha: 0.35),
                          AppColors.night.withValues(alpha: 0.92),
                        ],
                        stops: const [0.25, 0.55, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpace.lg,
                    right: AppSpace.lg,
                    bottom: AppSpace.lg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l10n.journeyHere} · '
                                  '${l10n.journeyStopNumber(stop.number)}'
                              .toUpperCase(),
                          style: AppTypography.label(
                            size: 10,
                            letterSpacing: 1.4,
                            color: AppRoles.reward,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stop.label,
                          style: AppTypography.display(
                            size: 34,
                            height: 1.0,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          stop.line,
                          style: AppTypography.body(
                            size: 14,
                            color: ink.withValues(alpha: 0.82),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(end: stop.progress(steps)),
                  duration: AppMotion.slow,
                  curve: AppMotion.settle,
                  builder: (context, v, _) => AppProgressBar(
                    value: v,
                    color: AppRoles.reward,
                    height: 6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.journeyNext(next.label, stop.remaining(steps)),
                  style: AppTypography.body(
                    size: 12,
                    weight: FontWeight.w700,
                    color: a.textSecondary,
                  ),
                ),
                if (passage != null) ...[
                  const SizedBox(height: AppSpace.md),
                  if (read)
                    OutlineCta(
                      label: l10n.journeyReadDone(passage!),
                      leading: CinematicGlyph.check,
                      color: AppRoles.reward,
                      onTap: onRead,
                    )
                  else
                    CopperCta(
                      label: l10n.journeyReadRef(passage!),
                      leading: CinematicGlyph.book,
                      expanded: true,
                      onTap: onRead,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Uma parada no caminho: trilho e disco à esquerda, nome e linha, o
/// capítulo para ler e a pintura à direita (apagada se ainda à frente).
class _StopRow extends StatelessWidget {
  final JourneyStop stop;
  final bool reached;
  final bool current;
  final bool isFirst;
  final bool isLast;
  final double? progress;
  final String trailing;
  final String? refShort;
  final String? refLong;
  final bool read;
  final VoidCallback onRead;

  /// Cena pintada do lugar e se a pessoa já jogou (postal aberto).
  final String? scene;
  final bool revealed;

  const _StopRow({
    required this.scene,
    required this.revealed,
    required this.stop,
    required this.reached,
    required this.current,
    required this.isFirst,
    required this.isLast,
    required this.trailing,
    required this.refShort,
    required this.refLong,
    required this.read,
    required this.onRead,
    this.progress,
  });

  /// Luminância: a pintura de um lugar ainda à frente fica em cinza.
  static const _grey = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final rail = reached ? AppRoles.reward : a.textFaint.withValues(alpha: 0.4);
    // Trilho abaixo do atual fica apagado (ainda não andou).
    final railBelow = reached && !current
        ? AppRoles.reward
        : a.textFaint.withValues(alpha: 0.4);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // Lugar com cena pintada: o postal, velado até a cena ser jogada.
    // Sem cena: a pintura do livro.
    final veiled = scene != null && !revealed;
    Widget thumb = ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.xs),
      child: SizedBox(
        width: 56,
        height: 56,
        child: scene == null
            ? Image.asset(
                journeyArt(stop),
                fit: BoxFit.cover,
                cacheWidth: (56 * dpr).round(),
                errorBuilder: (_, _, _) => const SizedBox(),
              )
            : SceneArtImage(
                'assets/art/scene_$scene.jpg',
                veiled: veiled,
                cacheWidth: veiled ? null : (56 * dpr).round(),
                errorBuilder: (_, _, _) => const SizedBox(),
              ),
      ),
    );
    if (!reached) {
      thumb = Opacity(
        opacity: 0.4,
        child: ColorFiltered(colorFilter: _grey, child: thumb),
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 2,
                  height: 12,
                  color: isFirst ? Colors.transparent : rail,
                ),
                JourneyMedallion(
                  stop: stop,
                  size: current ? 40 : 32,
                  lit: reached,
                  current: current,
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast ? Colors.transparent : railBelow,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    stop.label,
                    style: AppTypography.display(
                      size: current ? 20 : 16,
                      height: 1.05,
                      color: reached ? a.text : a.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    trailing,
                    style: AppTypography.body(
                      size: 11,
                      weight: FontWeight.w700,
                      color: current ? AppRoles.reward : a.textFaint,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stop.line,
                    style: AppTypography.body(
                      size: 12,
                      color: reached ? a.textSecondary : a.textFaint,
                    ),
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: 8),
                    AppProgressBar(
                      value: progress!,
                      color: AppRoles.reward,
                      height: 5,
                    ),
                  ],
                  if (refShort != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _ReadChip(
                        label: refShort!,
                        read: read,
                        semantics: read
                            ? l10n.journeyReadDone(refLong!)
                            : l10n.journeyReadRef(refLong!),
                        onTap: onRead,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Align(alignment: Alignment.topCenter, child: thumb),
          ),
        ],
      ),
    );
  }
}

/// Capítulo do lugar: livro aberto para ler; lido, um visto na cor da
/// recompensa.
class _ReadChip extends StatelessWidget {
  final String label;
  final bool read;
  final String semantics;
  final VoidCallback onTap;

  const _ReadChip({
    required this.label,
    required this.read,
    required this.semantics,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final tone = read ? AppRoles.reward : a.textSecondary;
    return Semantics(
      button: true,
      label: semantics,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.scene),
        child: Container(
          constraints: const BoxConstraints(minHeight: 32),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.scene),
            border: Border.all(color: tone.withValues(alpha: 0.5)),
            color: read ? AppRoles.reward.withValues(alpha: 0.10) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CinematicIcon(
                glyph: read ? CinematicGlyph.check : CinematicGlyph.book,
                size: 14,
                accent: tone,
                glowing: false,
                framed: false,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTypography.body(
                  size: 12,
                  weight: FontWeight.w700,
                  color: read ? AppRoles.reward : a.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
