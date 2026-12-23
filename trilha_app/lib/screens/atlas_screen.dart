import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/atlas.dart';
import '../data/mission_study.dart';
import '../l10n/app_language.dart';
import '../services/analytics_service.dart';
import '../services/content_catalog_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/day_phase.dart';
import '../utils/layout_utils.dart';
import '../widgets/act_feel.dart';
import '../widgets/app_segmented_tabs.dart';
import '../widgets/atlas_sheets.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/immersive_background.dart';
import '../widgets/relic_panel.dart';
import '../widgets/top_bar.dart';
import '../widgets/user_avatar.dart';
import '../widgets/ui_primitives.dart';
import 'coming_soon_screen.dart';

/// Abre a tela Atlas (pessoas e lugares).
void openAtlas(BuildContext context, {required String source}) {
  ActHaptics.tap();
  unawaited(
    AnalyticsService.instance.logEvent('atlas_open', {'source': source}),
  );
  Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => const AtlasScreen()));
}

/// Ids de pessoas e lugares das cenas que a pessoa já concluiu.
Future<Set<String>> atlasDiscovered(List<String> completedSlugs) async {
  if (completedSlugs.isEmpty) return const {};
  final trails = await ContentCatalogService.instance.getTrails();
  final refs = <String>[];
  final wanted = completedSlugs.toSet();
  for (final trail in trails) {
    for (final mod in trail.modules) {
      for (final mission in mod.missions) {
        if (!wanted.contains(mission.slug)) continue;
        final ref =
            MissionStudy.forSlug(mission.slug)?.passageRef ?? mission.hookRef;
        if (ref != null && ref.trim().isNotEmpty) refs.add(ref);
      }
    }
  }
  return AtlasRepository.instance.discovered(refs);
}

String _fold(String s) {
  const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  const to = 'aaaaaeeeeiiiiooooouuuucn';
  final lower = s.toLowerCase();
  final out = StringBuffer();
  for (final ch in lower.split('')) {
    final i = from.indexOf(ch);
    out.write(i >= 0 ? to[i] : ch);
  }
  return out.toString();
}

class AtlasScreen extends StatelessWidget {
  const AtlasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select(
      (ProgressService p) => p.settings.appearanceMode,
    );
    final appearance = AppearanceStyle.resolve(mode);
    final l10n = context.l10n;

    return Appearance(
      mode: mode,
      style: appearance,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: appearance.systemOverlay,
        child: Scaffold(
          backgroundColor: DayPhaseHelper.scaffoldBackground(appearance.phase),
          body: ImmersiveBackground(
            appearance: appearance,
            frameChild: false,
            child: Column(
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
                    dark: true,
                    title: l10n.atlasTitle,
                    subtitle: l10n.atlasSubtitle,
                    onBack: () => Navigator.pop(context),
                    leadingGlyph: CinematicGlyph.compass,
                  ),
                ),
                Expanded(
                  child: ContentFrame(
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        AppSpace.screen,
                        AppSpace.afterTopBar,
                        AppSpace.screen,
                        MediaQuery.viewPaddingOf(context).bottom + AppSpace.xxl,
                      ),
                      children: const [AtlasPane()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Conteúdo do Atlas (pessoas e lugares) sem rolagem própria: entra na
/// lista da aba Atlas da Bíblia e na [AtlasScreen].
class AtlasPane extends StatefulWidget {
  const AtlasPane({super.key});

  @override
  State<AtlasPane> createState() => _AtlasPaneState();
}

class _AtlasPaneState extends State<AtlasPane> {
  AtlasData? _data;
  Set<String> _found = const {};
  int _tab = 0;
  String _query = '';
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final data = await AtlasRepository.instance.load();
    if (!mounted) return;
    setState(() => _data = data);
    final slugs = context.read<ProgressService>().completedMissions;
    final found = await atlasDiscovered(slugs);
    if (!mounted) return;
    setState(() => _found = found);
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpace.xxl),
        child: AppSpinner(),
      );
    }
    return _body(context, data);
  }

  Widget _body(BuildContext context, AtlasData data) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final places = _tab == 1;
    final all = places ? data.places : data.people;
    final q = _fold(_query.trim());

    final List<Widget> cards;
    if (q.isNotEmpty) {
      final hits = all
          .where(
            (e) =>
                _fold(e.displayName(lang)).contains(q) ||
                _fold(e.nameEn).contains(q) ||
                e.altNames.any((n) => _fold(n).contains(q)),
          )
          .take(80)
          .toList();
      cards = [
        hits.isEmpty
            ? EmptyState(title: l10n.atlasNoResults)
            : _EntityCard(
                entities: hits,
                lang: lang,
                found: _found,
                places: places,
              ),
      ];
    } else {
      final found = all.where((e) => _found.contains(e.id)).toList();
      final rest = all.where((e) => !_found.contains(e.id)).take(60).toList();
      cards = [
        if (found.isNotEmpty) ...[
          _EntityCard(
            title: l10n.atlasFound,
            entities: found,
            lang: lang,
            found: _found,
            places: places,
          ),
          const SizedBox(height: AppSpace.md),
        ],
        _EntityCard(
          title: l10n.atlasMostCited,
          entities: rest,
          lang: lang,
          found: _found,
          places: places,
        ),
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Mesmo trilho das ordens da Bíblia (Canônica/Cronológica…).
        AppSegmentedTabs.bar(
          index: _tab,
          onChanged: (i) {
            if (i == _tab) return;
            ActHaptics.tap();
            setState(() => _tab = i);
          },
          items: [
            (
              label: l10n.atlasPeople,
              glyph: CinematicGlyph.people,
              mark: null,
              alert: false,
            ),
            (
              label: l10n.atlasPlaces,
              glyph: CinematicGlyph.compass,
              mark: null,
              alert: false,
            ),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        GlassCard(
          padding: const EdgeInsets.all(AppSpace.sm),
          child: TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            textCapitalization: TextCapitalization.words,
            style: AppTypography.body(size: 14, color: a.text),
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              isDense: true,
              hintText: l10n.atlasSearchHint,
              prefixIcon: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: CinematicIcon(
                  glyph: CinematicGlyph.search,
                  size: AppMetrics.iconSm,
                  accent: a.textFaint,
                  framed: false,
                ),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 40),
              suffixIcon: _query.trim().isEmpty
                  ? null
                  : AppCloseButton(
                      tooltip: l10n.commonClose,
                      color: a.textFaint,
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        ...cards,
        const SizedBox(height: AppSpace.md),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
          child: InkWell(
            onTap: () {
              ActHaptics.tap();
              openComingSoon(
                context,
                ComingSoonFeature.explore,
                source: 'atlas',
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
              child: Row(
                children: [
                  CinematicIcon(
                    glyph: CinematicGlyph.hourglass,
                    size: AppMetrics.iconSm,
                    accent: a.place,
                    framed: false,
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: Text(
                      l10n.atlasSoonRow,
                      style: AppTypography.body(
                        size: 14,
                        weight: FontWeight.w700,
                        color: a.text,
                      ),
                    ),
                  ),
                  ListChevron(color: a.textFaint, size: 16),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Text(
          l10n.atlasAttribution,
          textAlign: TextAlign.center,
          style: AppTypography.body(size: 11, color: a.textFaint),
        ),
      ],
    );
  }
}

/// Card de nomes no desenho da lista de livros da Bíblia: título dentro do
/// card, filete, linhas com selo.
class _EntityCard extends StatelessWidget {
  final String? title;
  final List<AtlasEntity> entities;
  final String lang;
  final Set<String> found;
  final bool places;

  const _EntityCard({
    this.title,
    required this.entities,
    required this.lang,
    required this.found,
    required this.places,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
      child: GlassCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.lg,
                  AppSpace.lg,
                  AppSpace.lg,
                  AppSpace.md,
                ),
                child: RelicChapter(
                  title: title!,
                  accent: a.place,
                  divided: false,
                ),
              ),
              const ListDivider(),
            ] else
              const SizedBox(height: AppSpace.xs),
            for (final e in entities)
              _EntityRow(
                entity: e,
                lang: lang,
                found: found.contains(e.id),
                tone: a.place,
              ),
            const SizedBox(height: AppSpace.xs),
          ],
        ),
      ),
    );
  }
}

class _EntityRow extends StatelessWidget {
  final AtlasEntity entity;
  final String lang;
  final bool found;
  final Color tone;

  const _EntityRow({
    required this.entity,
    required this.lang,
    required this.found,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final name = entity.displayName(lang);
    final brief = entity.displayBrief(lang);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          ActHaptics.tap();
          showAtlasEntitySheet(context, entity, source: 'atlas_list');
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.sm,
          ),
          child: Row(
            children: [
              // Pessoa = inicial no círculo, como as pessoas de Juntos;
              // lugar = ícone no poço, como as linhas de Ajustes.
              entity.isPlace
                  ? CinematicIcon(
                      glyph: CinematicGlyph.compass,
                      size: 36,
                      accent: tone,
                      glowing: false,
                    )
                  : UserAvatar(
                      name: name,
                      radius: 18,
                      style: PortraitStyle.letter,
                      borderColor: found ? AppRoles.success : null,
                    ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.title(size: 14, color: a.text),
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),
                        if (found) ...[
                          CinematicIcon(
                            glyph: CinematicGlyph.check,
                            size: AppMetrics.chipIcon,
                            accent: AppRoles.success,
                            framed: false,
                          ),
                          const SizedBox(width: AppSpace.xs),
                        ],
                        Text(
                          context.l10n.atlasVersesShort(entity.refs.length),
                          style: AppTypography.body(
                            size: 12,
                            weight: FontWeight.w600,
                            color: a.textFaint,
                          ),
                        ),
                        const SizedBox(width: AppSpace.xs),
                        ListChevron(color: a.textFaint),
                      ],
                    ),
                    if (brief.isNotEmpty)
                      Text(
                        brief,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 12,
                          color: a.textSecondary,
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
