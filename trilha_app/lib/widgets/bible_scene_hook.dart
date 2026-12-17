import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/scene_hook_index.dart';
import '../data/trail_art.dart';
import '../l10n/app_language.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/bible_reading_theme.dart';
import 'act_feel.dart';
import 'cinematic_icon.dart';
import 'ui_primitives.dart';

/// Card da cena no fim do capítulo, e o mesmo card na folha do versículo.
/// Some quando não há cena, ou quando todas já viraram postal.
class BibleSceneHookCard extends StatelessWidget {
  final BibleReadingStyle reading;
  final SceneHookIndex? index;
  final int bookIndex;
  final int chapter;

  /// Cena já escolhida (folha do versículo). Sem isto, o card escolhe a
  /// próxima cena ainda aberta do capítulo.
  final SceneHook? scene;

  /// Abre a cena. Sem isto, o card empurra a rota da lição.
  final void Function(String slug)? onOpen;

  const BibleSceneHookCard({
    super.key,
    required this.reading,
    this.index,
    this.bookIndex = 0,
    this.chapter = 0,
    this.scene,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final given = scene;
    final SceneHook hook;
    final int more;
    if (given != null) {
      hook = given;
      more = 0;
    } else {
      final catalog = index;
      if (catalog == null) return const SizedBox.shrink();
      final hooks = catalog.of(bookIndex, chapter);
      if (hooks.isEmpty) return const SizedBox.shrink();
      final progress = context.watch<ProgressService>();
      final pick = catalog.pickChapter(
        bookIndex,
        chapter,
        done: progress.sceneRevealed,
        trailSlug: catalog.activeTrailSlug(progress),
      );
      if (pick == null) return const SizedBox.shrink();
      hook = pick.hook;
      more = pick.more;
    }
    final tease = hook.tease.trim();
    final art = TrailArt.ofScene(hook.trailSlug, hook.slug);
    final radius = BorderRadius.circular(AppRadii.lg);

    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: Semantics(
        button: true,
        label: '${context.l10n.bibleSceneHookPlay}. ${hook.title}',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              ActHaptics.tap();
              final open = onOpen;
              if (open != null) {
                open(hook.slug);
                return;
              }
              Navigator.of(context).pushNamed('/lesson', arguments: hook.slug);
            },
            borderRadius: radius,
            child: Ink(
              decoration: BoxDecoration(
                color: reading.chipFill.withValues(alpha: 0.7),
                borderRadius: radius,
                border: Border.all(color: reading.pageBorder),
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (art != null) _Painting(art, fallback: reading.page),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.lg,
                        AppSpace.md,
                        AppSpace.lg,
                        AppSpace.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionLabel(
                            scene != null
                                ? context.l10n.bibleSceneHookVerse
                                : context.l10n.bibleSceneHookChapter,
                            color: reading.verseNumber,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            hook.title,
                            style: AppTypography.title(
                              size: 16,
                              color: reading.ink,
                            ),
                          ),
                          if (tease.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              tease,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.verse(
                                size: 15,
                                height: 1.3,
                                weight: FontWeight.w500,
                                fontStyle: FontStyle.italic,
                                color: reading.inkMuted,
                              ),
                            ),
                          ],
                          if (more > 0) ...[
                            const SizedBox(height: 6),
                            Text(
                              context.l10n.bibleSceneHookMore(more),
                              style: reading.metaStyle,
                            ),
                          ],
                          const SizedBox(height: AppSpace.md),
                          // O toque é do card inteiro. O botão só mostra que
                          // a cena se joga, como nas outras cenas.
                          IgnorePointer(
                            child: ExcludeSemantics(
                              child: CopperCta(
                                label: context.l10n.bibleSceneHookPlay,
                                leading: CinematicGlyph.path,
                                dense: true,
                                expanded: true,
                                decorative: true,
                                showGlow: false,
                                showArrow: true,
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
          ),
        ),
      ),
    );
  }
}

/// A pintura inteira, na faixa em que foi feita. Cena alta demais para o
/// fim do capítulo é cortada no centro, sem esticar.
class _Painting extends StatefulWidget {
  final String path;
  final Color fallback;

  const _Painting(this.path, {required this.fallback});

  @override
  State<_Painting> createState() => _PaintingState();
}

class _PaintingState extends State<_Painting> {
  ImageStream? _stream;
  ImageStreamListener? _listener;
  AssetImage? _provider;
  double? _aspect;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _listen();
  }

  @override
  void didUpdateWidget(covariant _Painting old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) {
      _aspect = null;
      _failed = false;
      _listen();
    }
  }

  @override
  void dispose() {
    if (_listener != null) _stream?.removeListener(_listener!);
    super.dispose();
  }

  void _listen() {
    final provider = AssetImage(widget.path);
    if (_provider == provider && _stream != null) return;
    final stream = provider.resolve(createLocalImageConfiguration(context));
    if (_listener != null) _stream?.removeListener(_listener!);
    _listener = ImageStreamListener(
      (info, sync) {
        final image = info.image;
        if (image.height == 0) return;
        final aspect = image.width / image.height;
        if (!mounted || aspect == _aspect) return;
        if (sync) {
          _aspect = aspect;
        } else {
          setState(() => _aspect = aspect);
        }
      },
      onError: (_, _) {
        if (mounted) setState(() => _failed = true);
      },
    );
    _provider = provider;
    _stream = stream;
    stream.addListener(_listener!);
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final aspect = _aspect;
        // Faixa larga (a pintura de Gênesis) aparece inteira. Retrato e
        // quase-quadrado param em 168, senão o fim do capítulo vira galeria.
        final natural = aspect == null ? 88.0 : width / aspect;
        final height = natural.clamp(72.0, 168.0);
        final dpr = MediaQuery.devicePixelRatioOf(context);
        return SizedBox(
          height: height,
          width: width,
          child: Image.asset(
            widget.path,
            fit: natural <= 168 ? BoxFit.fitWidth : BoxFit.cover,
            alignment: Alignment.center,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            cacheWidth: width.isFinite ? (width * dpr).round() : null,
            errorBuilder: (_, _, _) => ColoredBox(color: widget.fallback),
          ),
        );
      },
    );
  }
}
