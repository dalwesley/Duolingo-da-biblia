import 'package:flutter/material.dart';

import '../data/season_walk_catalog.dart';
import '../l10n/app_language.dart';
import '../services/remote_config_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'cinematic_icon.dart';
import 'immersive_background.dart';
import 'ui_primitives.dart';

/// Os benefícios do Peregrino+ — fonte única de ícone, título e frase.
/// Toda tela que lista o Plus usa [PlusPerkCard]; nada de lista própria.
enum PlusPerk {
  panorama,
  manyTrails,
  themeTrails,
  season,
  readingPlans,
  reinforce,
  groups,
  giftTrail,
  postcards,
  yearReview,
  badge,
  recognition;

  /// Estação no Plus só quando a campanha da vez não é presente (Advento
  /// 2026 é de todos): a lista mostra só o que o Plus abre de fato.
  static bool get seasonIsPlus => !SeasonWalkCatalog.current().isGift;

  /// Retrospectiva no Plus só quando ela já abriu (Remote Config
  /// `year_review_from`): não se vende o que ainda não dá para ver.
  static bool get yearReviewIsOpen =>
      RemoteConfigService.instance.yearReviewOpen;

  static bool _now(PlusPerk p) => switch (p) {
    PlusPerk.season => seasonIsPlus,
    PlusPerk.yearReview => yearReviewIsOpen,
    // Grupos desligados no Remote Config: a aba diz "em breve", então o
    // Plus não vende.
    PlusPerk.groups => RemoteConfigService.instance.groupsEnabled,
    _ => true,
  };

  /// Todos os que valem agora.
  static List<PlusPerk> get available => [
    for (final p in values)
      if (_now(p)) p,
  ];

  /// Destaques que valem agora.
  static List<PlusPerk> get availableHighlights => [
    for (final p in highlights)
      if (_now(p)) p,
  ];

  /// Os que abrem as listas curtas (ofertas, aviso, perfil).
  static const highlights = [
    PlusPerk.panorama,
    PlusPerk.manyTrails,
    PlusPerk.themeTrails,
    PlusPerk.season,
    PlusPerk.readingPlans,
    PlusPerk.reinforce,
    PlusPerk.groups,
    PlusPerk.giftTrail,
  ];

  CinematicGlyph get glyph => switch (this) {
    PlusPerk.panorama => CinematicGlyph.scroll,
    PlusPerk.manyTrails => CinematicGlyph.compass,
    PlusPerk.themeTrails => CinematicGlyph.path,
    PlusPerk.season => CinematicGlyph.calendar,
    PlusPerk.readingPlans => CinematicGlyph.book,
    PlusPerk.reinforce => CinematicGlyph.target,
    PlusPerk.badge => CinematicGlyph.gift,
    PlusPerk.recognition => CinematicGlyph.heart,
    PlusPerk.postcards => CinematicGlyph.share,
    PlusPerk.yearReview => CinematicGlyph.star,
    PlusPerk.giftTrail => CinematicGlyph.people,
    PlusPerk.groups => CinematicGlyph.home,
  };

  /// Cor própria de cada benefício, para a lista não virar um bloco só
  /// de dourado.
  Color get accent => switch (this) {
    PlusPerk.panorama => AppColors.accentBright,
    PlusPerk.manyTrails => AppColors.glow,
    PlusPerk.themeTrails => AppColors.sprout,
    PlusPerk.season => AppColors.cedar,
    PlusPerk.readingPlans => AppColors.orchid,
    PlusPerk.reinforce => AppColors.coral,
    PlusPerk.badge => AppColors.medalGold,
    PlusPerk.recognition => AppColors.heart,
    PlusPerk.postcards => AppColors.iceSoft,
    PlusPerk.yearReview => AppColors.accentBright,
    PlusPerk.giftTrail => AppColors.clay,
    PlusPerk.groups => AppColors.medalDiamond,
  };

  String title(AppLocalizations l10n) => switch (this) {
    PlusPerk.panorama => l10n.paywallPerkPanoramaTitle,
    PlusPerk.manyTrails => l10n.paywallPerkManyTrailsTitle,
    PlusPerk.themeTrails => l10n.paywallPerkThemesTitle,
    PlusPerk.season => l10n.paywallPerkSeasonTitle,
    PlusPerk.readingPlans => l10n.paywallPerkPlansTitle,
    PlusPerk.reinforce => l10n.paywallPerkReinforceTitle,
    PlusPerk.badge => l10n.paywallPerkBadgeTitle,
    PlusPerk.recognition => l10n.paywallPerkRecognitionTitle,
    PlusPerk.postcards => l10n.paywallPerkPostcardsTitle,
    PlusPerk.yearReview => l10n.paywallPerkYearReviewTitle,
    PlusPerk.giftTrail => l10n.paywallPerkGiftTitle,
    PlusPerk.groups => l10n.paywallPerkGroupsTitle,
  };

  String body(AppLocalizations l10n) => switch (this) {
    PlusPerk.panorama => l10n.paywallPerkPanoramaBody,
    PlusPerk.manyTrails => l10n.paywallPerkManyTrailsBody,
    PlusPerk.themeTrails => l10n.paywallPerkThemesBody,
    PlusPerk.season => l10n.paywallPerkSeasonBody,
    PlusPerk.readingPlans => l10n.paywallPerkPlansBody,
    PlusPerk.reinforce => l10n.paywallPerkReinforceBody,
    PlusPerk.badge => l10n.paywallPerkBadgeBody,
    PlusPerk.recognition => l10n.paywallPerkRecognitionBody,
    PlusPerk.postcards => l10n.paywallPerkPostcardsBody,
    PlusPerk.yearReview => l10n.paywallPerkYearReviewBody,
    PlusPerk.giftTrail => l10n.paywallPerkGiftBody,
    PlusPerk.groups => l10n.paywallPerkGroupsBody,
  };
}

/// Cartão do Peregrino+: superfície dos cards tingida de dourado com brilho
/// no topo, rótulo dourado em caixa alta, ícones emoldurados em dourado.
///
/// [detailed] mostra todos, com a frase de cada um (paywall); o compacto
/// mostra só [PlusPerk.highlights] e "e mais N". [locked] põe o
/// cadeado à direita (aviso de fim da promoção). [boxed] false tira o
/// fundo, para quando o cartão já está dentro de outro.
class PlusPerkCard extends StatelessWidget {
  final String? header;
  final bool detailed;
  final bool locked;
  final bool boxed;
  final Widget? footer;

  const PlusPerkCard({
    super.key,
    this.header,
    this.detailed = false,
    this.locked = false,
    this.boxed = true,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final iconSize = detailed ? AppMetrics.leadingIcon : AppMetrics.iconLg;
    final all = PlusPerk.available;
    final perks = detailed ? all : PlusPerk.availableHighlights;
    final more = all.length - perks.length;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          (header ?? l10n.plusPerksHeader).toUpperCase(),
          style: AppTypography.body(
            size: 12,
            weight: FontWeight.w800,
            color: AppRoles.reward,
          ),
        ),
        const SizedBox(height: AppSpace.md),
        for (var i = 0; i < perks.length; i++) ...[
          if (i > 0) SizedBox(height: detailed ? AppSpace.lg : 10),
          _PerkRow(
            perk: perks[i],
            iconSize: iconSize,
            detailed: detailed,
            locked: locked,
          ),
        ],
        if (more > 0) ...[
          const SizedBox(height: 10),
          Text(
            l10n.plusPerksMore(more),
            style: AppTypography.body(
              size: 13,
              weight: FontWeight.w700,
              color: Appearance.of(context).textSecondary,
            ),
          ),
        ],
        if (footer != null) ...[
          SizedBox(height: detailed ? AppSpace.lg : 10),
          footer!,
        ],
      ],
    );

    if (!boxed) return content;
    // Superfície sólida dos cards, puxada para o dourado, com brilho de
    // palco no topo — lê bem sobre a trilha do fundo.
    return GlassCard(
      tint: AppRoles.reward,
      glow: 0.5,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: content,
    );
  }
}

class _PerkRow extends StatelessWidget {
  final PlusPerk perk;
  final double iconSize;
  final bool detailed;
  final bool locked;

  const _PerkRow({
    required this.perk,
    required this.iconSize,
    required this.detailed,
    required this.locked,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: detailed
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        PlusPerkIcon(perk: perk, size: iconSize),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                perk.title(l10n),
                style: AppTypography.title(size: 15, color: a.text),
              ),
              if (detailed) ...[
                const SizedBox(height: 2),
                Text(
                  perk.body(l10n),
                  style: AppTypography.body(size: 13, color: a.textSecondary),
                ),
              ],
            ],
          ),
        ),
        if (locked)
          CinematicIcon(
            glyph: CinematicGlyph.lock,
            size: AppMetrics.iconMd,
            accent: a.textFaint,
            framed: false,
          ),
      ],
    );
  }
}

/// Ícone de benefício: o mesmo poço dos itens de Ajustes, na cor do
/// benefício.
class PlusPerkIcon extends StatelessWidget {
  final PlusPerk perk;
  final double size;

  const PlusPerkIcon({super.key, required this.perk, required this.size});

  @override
  Widget build(BuildContext context) =>
      CinematicIcon(glyph: perk.glyph, size: size, accent: perk.accent);
}
