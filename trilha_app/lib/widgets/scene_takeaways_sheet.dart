import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../models/scene_takeaway.dart';
import '../screens/bible_reader_screen.dart';
import '../services/bible_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'ui_primitives.dart';
import 'verse_study_sheet.dart';

/// "O que você viu no texto": as frases de acerto da cena como paradas de um
/// caminho, na ordem do texto, cada uma com o versículo de onde vem escrito
/// logo abaixo. Errou de primeira → aparece em "Para rever". No fim, o
/// capítulo inteiro no leitor.
Future<void> showSceneTakeawaysSheet(
  BuildContext context, {
  required List<SceneTakeaway> takeaways,
  String? sceneTitle,
}) {
  return showAppSheet<void>(
    context,
    builder: (_) =>
        _SceneTakeawaysSheet(takeaways: takeaways, sceneTitle: sceneTitle),
  );
}

/// Capítulo:versículo de uma referência ("Mateus 6:24", "Gn 1.3-5").
final _chapterVerse = RegExp(r'(\d+)\s*[:.]\s*(\d+)');

/// Ordena pelo versículo quando todas as frases são do mesmo livro; senão,
/// mantém a ordem das perguntas.
List<SceneTakeaway> inTextOrder(List<SceneTakeaway> items) {
  if (items.length < 2) return items;
  String? book;
  final keys = <int>[];
  for (final t in items) {
    final ref = t.reference;
    final m = ref == null ? null : _chapterVerse.firstMatch(ref);
    if (m == null) return items;
    final b = ref!.substring(0, m.start).trim().toLowerCase();
    if (book != null && b != book) return items;
    book = b;
    keys.add(int.parse(m.group(1)!) * 1000 + int.parse(m.group(2)!));
  }
  final order = List<int>.generate(items.length, (i) => i)
    ..sort((x, y) {
      final c = keys[x].compareTo(keys[y]);
      return c != 0 ? c : x.compareTo(y);
    });
  return [for (final i in order) items[i]];
}

/// "Mateus 6:24" → "Mateus 6" (o capítulo, para abrir no leitor).
String? chapterOf(String? reference) {
  if (reference == null) return null;
  final m = _chapterVerse.firstMatch(reference);
  if (m == null) return null;
  final book = reference.substring(0, m.start).trim();
  if (book.isEmpty) return null;
  return '$book ${m.group(1)}';
}

class _SceneTakeawaysSheet extends StatefulWidget {
  final List<SceneTakeaway> takeaways;
  final String? sceneTitle;

  const _SceneTakeawaysSheet({required this.takeaways, this.sceneTitle});

  @override
  State<_SceneTakeawaysSheet> createState() => _SceneTakeawaysSheetState();
}

class _SceneTakeawaysSheetState extends State<_SceneTakeawaysSheet>
    with SingleTickerProviderStateMixin {
  late final List<SceneTakeaway> _seen = inTextOrder(
    widget.takeaways.where((t) => !t.missed).toList(),
  );
  late final List<SceneTakeaway> _missed = inTextOrder(
    widget.takeaways.where((t) => t.missed).toList(),
  );
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: AppMotion.slow + AppMotion.stagger * (_count + 1) * 2,
  );

  int get _count => _seen.length + _missed.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_enter.status == AnimationStatus.dismissed) {
      if (AppMotion.reduced(context)) {
        _enter.value = 1;
      } else {
        _enter.forward();
      }
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  /// Cada parada entra um passo depois da anterior.
  Animation<double> _slot(int i) {
    final total = _enter.duration!.inMilliseconds;
    final start = (AppMotion.stagger.inMilliseconds * 2 * i) / total;
    final end = (start + AppMotion.slow.inMilliseconds / total).clamp(0.0, 1.0);
    return CurvedAnimation(
      parent: _enter,
      curve: Interval(start.clamp(0.0, 1.0), end, curve: AppMotion.enter),
    );
  }

  Widget _reveal(int i, Widget child) {
    final t = _slot(i);
    return FadeTransition(
      opacity: t,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).animate(t),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = (widget.sceneTitle ?? '').trim();
    final first = _seen.isNotEmpty ? _seen.first : _missed.firstOrNull;
    final chapter = chapterOf(first?.reference);
    var slot = 0;
    return AppSheetPanel(
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSheetHeader(
            eyebrow: title.isEmpty ? null : title,
            title: l10n.takeawaysTitle,
            subtitle: l10n.takeawaysSubtitle,
          ),
          const SizedBox(height: AppSpace.lg),
          for (var i = 0; i < _seen.length; i++)
            _reveal(
              slot++,
              _Stop(item: _seen[i], index: i + 1, last: i == _seen.length - 1),
            ),
          if (_missed.isNotEmpty) ...[
            if (_seen.isNotEmpty) const SizedBox(height: AppSpace.md),
            _reveal(slot, SectionLabel(l10n.takeawaysReviewLabel)),
            const SizedBox(height: AppSpace.md),
            for (var i = 0; i < _missed.length; i++)
              _reveal(
                slot++,
                _Stop(
                  item: _missed[i],
                  index: null,
                  last: i == _missed.length - 1,
                ),
              ),
          ],
          if (chapter != null) ...[
            const SizedBox(height: AppSpace.md),
            _reveal(
              slot + 1,
              CopperCta(
                label: l10n.takeawaysReadChapter(chapter),
                leading: CinematicGlyph.book,
                onTap: () {
                  ActHaptics.tap();
                  BibleReaderScreen.open(context, chapter);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Uma parada do caminho: marco numerado à esquerda com um fio descendo
/// pela parada; à direita a referência, a frase e o versículo escrito.
class _Stop extends StatefulWidget {
  final SceneTakeaway item;

  /// Número da parada; nulo = "Para rever" (marco de repetir).
  final int? index;
  final bool last;

  const _Stop({required this.item, required this.index, required this.last});

  @override
  State<_Stop> createState() => _StopState();
}

class _StopState extends State<_Stop> {
  static const _marker = 24.0;

  late final Future<String?> _verse = _load();

  Future<String?> _load() async {
    final ref = widget.item.reference;
    if (ref == null) return null;
    try {
      return await BibleService.instance.passageText(ref);
    } catch (_) {
      return null;
    }
  }

  void _open() {
    final ref = widget.item.reference;
    if (ref == null) return;
    ActHaptics.tap();
    showVerseStudyFromReference(context, ref, source: 'celebration_takeaway');
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final item = widget.item;
    final ref = item.reference;
    final missed = widget.index == null;
    final accent = missed ? a.textSecondary : AppRoles.presence;

    final marker = Container(
      width: _marker,
      height: _marker,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: accent.withValues(alpha: missed ? 0.12 : 0.18),
        border: Border.all(color: accent, width: 1.5),
      ),
      child: missed
          ? CinematicIcon(
              glyph: CinematicGlyph.refresh,
              size: 14,
              accent: accent,
              framed: false,
            )
          : Text(
              '${widget.index}',
              style: AppTypography.label(
                size: 12,
                weight: FontWeight.w800,
                color: accent,
              ),
            ),
    );

    // O fio desce pelo Stack, não por IntrinsicHeight: a citação cresce
    // animada (AnimatedSize) e a altura intrínseca não acompanha.
    return Stack(
      children: [
        Positioned(
          left: (_marker - 2) / 2,
          top: _marker + 4,
          bottom: 4,
          width: 2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            marker,
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  onTap: ref == null ? null : _open,
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: widget.last ? 0 : AppSpace.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: _marker,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  ref ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.label(
                                    size: 12,
                                    weight: FontWeight.w800,
                                    color: accent,
                                  ),
                                ),
                              ),
                              if (ref != null)
                                CinematicIcon(
                                  glyph: CinematicGlyph.chevron,
                                  size: AppMetrics.chipIcon,
                                  accent: a.textSecondary,
                                  framed: false,
                                ),
                            ],
                          ),
                        ),
                        Text(
                          item.text,
                          style: AppTypography.body(
                            size: 14,
                            height: 1.35,
                            weight: FontWeight.w600,
                            color: a.text,
                          ),
                        ),
                        _VerseQuote(future: _verse, accent: accent),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// O versículo como está escrito, em citação: fio à esquerda, letra de
/// Bíblia. Aparece quando carrega; sem texto, some.
class _VerseQuote extends StatelessWidget {
  final Future<String?> future;
  final Color accent;

  const _VerseQuote({required this.future, required this.accent});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return FutureBuilder<String?>(
      future: future,
      builder: (context, snap) {
        final text = (snap.data ?? '').trim();
        return AnimatedSize(
          duration: AppMotion.standard,
          curve: AppMotion.enter,
          alignment: Alignment.topCenter,
          child: AnimatedOpacity(
            duration: AppMotion.gentle,
            opacity: text.isEmpty ? 0 : 1,
            child: text.isEmpty
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: AppSpace.xs),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.md,
                        AppSpace.xs,
                        AppSpace.sm,
                        AppSpace.xs,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: accent.withValues(alpha: 0.5),
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        '“$text”',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.verse(
                          size: 15,
                          height: 1.3,
                          weight: FontWeight.w500,
                          fontStyle: FontStyle.italic,
                          color: a.textSecondary,
                        ),
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}
