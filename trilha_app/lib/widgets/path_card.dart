import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../models/trail_catalog.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_glyphs.dart';
import '../utils/appearance.dart';
import '../utils/realm_visuals.dart';
import 'act_feel.dart';
import 'cinematic_icon.dart';
import 'icon_well.dart';
import 'immersive_background.dart';
import 'realm_world_atmosphere.dart';
import 'ui_primitives.dart';

/// Card de caminho — o mesmo na aba (Bíblia, Temas, Vida Cristã, Estudo) e
/// dentro de cada porta: glifo, nome, o que há no caminho e o progresso.
/// Altura pelo conteúdo, nunca pelo espaço da tela — por isso o texto não
/// estoura em telas pequenas nem sobra vazio nas grandes.
class PathCard extends StatefulWidget {
  final TrailRealm sky;

  /// Paisagem pintada no lugar do céu animado, quando o card tem uma.
  final String? art;
  final CinematicGlyph glyph;
  final String? eyebrow;
  final String title;
  final String subtitle;
  final int trailCount;
  final int completedCount;
  final bool locked;
  final bool plus;
  final bool featured;
  final bool animate;

  /// Dentro da porta: descrição inteira por baixo do cabeçalho.
  final bool detailed;

  /// Troca o "N trilhas" do pé (uma trilha só: "N cenas").
  final String? countLabel;
  final VoidCallback onTap;

  const PathCard({
    super.key,
    required this.sky,
    this.art,
    required this.glyph,
    this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.trailCount,
    required this.completedCount,
    required this.locked,
    required this.plus,
    required this.featured,
    required this.animate,
    this.detailed = false,
    this.countLabel,
    required this.onTap,
  });

  double get ratio =>
      trailCount <= 0 ? 0 : (completedCount / trailCount).clamp(0.0, 1.0);

  @override
  State<PathCard> createState() => PathCardState();
}

class PathCardState extends State<PathCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final card = widget;
    final visuals = RealmVisuals.of(card.sky);
    final page = Appearance.of(context);
    // No Claro o texto senta no papel. Médio e Escuro continuam com tinta clara
    // sobre o véu da pintura.
    final ink = page.look == AppearanceLook.morning
        ? page
        : AppearanceStyle.resolve(AppearanceMode.night);
    final plusTag =
        !card.locked &&
        card.plus &&
        !context.watch<SubscriptionService>().plusFeaturesOpen;
    final progressLabel = card.locked
        ? context.l10n.commonComingSoon
        : card.countLabel != null && card.completedCount == 0
        ? card.countLabel!
        : card.completedCount > 0
        ? context.l10n.trailsRealmTrailsDone(
            card.completedCount,
            card.trailCount,
          )
        : context.l10n.trailsRealmTrailCount(card.trailCount);
    final subtitle = card.subtitle.trim();
    final icon = CinematicIcon(
      glyph: card.glyph,
      size: 48,
      accent: visuals.accent,
    );
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (card.eyebrow != null) ...[
          SectionLabel(
            card.eyebrow!,
            size: 10,
            maxLines: 1,
            color: ink.textSecondary,
          ),
          const SizedBox(height: 2),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                card.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.display(
                  size: card.detailed ? 24 : 21,
                  color: ink.text,
                  height: 1.05,
                ),
              ),
            ),
            if (plusTag) ...[
              const SizedBox(width: AppSpace.xs),
              const CinematicIcon(
                glyph: CinematicGlyph.plus,
                size: AppMetrics.iconLg,
                framed: false,
              ),
            ],
          ],
        ),
      ],
    );
    Widget description(int maxLines) => Text(
      subtitle,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.body(
        size: 14,
        color: page.look == AppearanceLook.morning
            ? AppColors.text
            : ink.textSecondary,
      ),
    );
    final cleared =
        !card.locked &&
        card.trailCount > 0 &&
        card.completedCount >= card.trailCount;
    final footerText = Text(
      cleared
          ? '${context.l10n.trailsCleared} · $progressLabel'
          : progressLabel,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.body(
        size: 13,
        weight: FontWeight.w700,
        color: card.locked ? ink.textSecondary : ink.text,
      ),
    );
    // Porta toda caminhada: selo de check na cor do reino antes do rótulo.
    final footer = cleared
        ? Row(
            children: [
              IconWell(
                size: 20,
                accent: visuals.accent,
                child: const CinematicIcon(
                  glyph: AppGlyphs.check,
                  size: AppMetrics.chipIcon,
                  accent: Colors.white,
                  framed: false,
                ),
              ),
              const SizedBox(width: AppSpace.xs),
              Flexible(child: footerText),
            ],
          )
        : footerText;
    final bar = card.locked
        ? null
        : AppProgressBar(
            value: card.ratio,
            height: 6,
            color: visuals.accent,
            trackColor: visuals.accent.withValues(alpha: 0.28),
          );

    return Semantics(
      button: true,
      label: [
        card.title,
        if (plusTag)
          context.l10n.paywallTitle
        else if (subtitle.isNotEmpty)
          subtitle,
        if (cleared) context.l10n.trailsCleared,
        progressLabel,
      ].join('. '),
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          ActHaptics.confirm();
          card.onTap();
        },
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1,
          duration: AppMotion.quick,
          curve: AppMotion.enter,
          child: _JourneyCardFace(
            realm: card.sky,
            art: card.art,
            accent: visuals.accent,
            locked: card.locked,
            featured: card.featured,
            animate: card.animate,
            padding: card.detailed
                ? const EdgeInsets.all(AppSpace.lg)
                : const EdgeInsets.fromLTRB(
                    AppSpace.md,
                    AppSpace.md,
                    AppSpace.md,
                    AppSpace.md,
                  ),
            child: card.detailed
                // Dentro da porta: a descrição corre por baixo, na largura toda.
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          icon,
                          const SizedBox(width: AppSpace.lg),
                          Expanded(child: header),
                        ],
                      ),
                      // O texto para antes da pintura. O véu abre na direita,
                      // como nos cards da lista.
                      LayoutBuilder(
                        builder: (context, constraints) {
                          return Padding(
                            padding: EdgeInsets.only(
                              right: constraints.maxWidth * 0.32,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (subtitle.isNotEmpty) ...[
                                  const SizedBox(height: AppSpace.md),
                                  description(5),
                                ],
                                const SizedBox(height: AppSpace.md),
                                footer,
                                if (bar != null) ...[
                                  const SizedBox(height: AppSpace.sm),
                                  bar,
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  )
                // Na aba: compacto, uma linha de descrição e a seta à direita.
                : Row(
                    children: [
                      icon,
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            header,
                            const SizedBox(height: 2),
                            footer,
                            if (subtitle.isNotEmpty) ...[
                              const SizedBox(height: AppSpace.xs),
                              description(1),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.35),
                          border: Border.all(
                            color: ink.text.withValues(alpha: 0.25),
                          ),
                        ),
                        child: CinematicIcon(
                          glyph: card.locked
                              ? AppGlyphs.lock
                              : AppGlyphs.forward,
                          size: 18,
                          accent: card.locked ? ink.textSecondary : ink.text,
                          framed: false,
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

/// Fundo do card: paisagem pintada, ou o céu da área quando não há arte.
/// No Escuro a pintura fica como foi feita, com véu preto. No Claro e no
/// Médio a tinta da pintura não muda — só o véu acompanha o papel do céu,
/// para o card sentar na página sem lavar a ilustração de azul.
class _JourneyCardFace extends StatelessWidget {
  final TrailRealm realm;
  final String? art;
  final Color accent;
  final bool locked;
  final bool featured;
  final bool animate;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _JourneyCardFace({
    required this.realm,
    this.art,
    required this.accent,
    required this.locked,
    required this.featured,
    required this.animate,
    this.padding = const EdgeInsets.all(AppSpace.md),
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final page = Appearance.of(context);
    if (art case final asset? when page.look != AppearanceLook.night) {
      return _skyPlate(context, page, asset);
    }
    final night = AppearanceStyle.resolve(AppearanceMode.night);
    return GlassCard(
      padding: EdgeInsets.zero,
      tint: accent,
      glow: locked ? 0.15 : (featured ? 0.85 : 0.45),
      color: const Color(0xFF0A1018),
      child: Appearance(
        style: night,
        mode: AppearanceMode.night,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            if (art case final asset?) ...[
              // A luz da pintura fica à direita; o card mostra esse lado.
              Positioned.fill(
                // modulate evita saveLayer do Opacity em cima do bitmap.
                child: Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  alignment: _artFrame(asset),
                  color: locked ? const Color(0x73FFFFFF) : null,
                  colorBlendMode: locked ? BlendMode.modulate : null,
                  cacheWidth:
                      (MediaQuery.sizeOf(context).width *
                              MediaQuery.devicePixelRatioOf(context))
                          .round(),
                  cacheHeight: (200 * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                ),
              ),
              // Escurece da esquerda, onde ficam glifo e título, até a luz.
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xE606080C),
                        Color(0x9906080C),
                        Color(0x2606080C),
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
              ),
              // E o pé, onde a descrição e a barra correm pela largura toda.
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x0006080C), Color(0xB306080C)],
                      stops: [0.35, 1.0],
                    ),
                  ),
                ),
              ),
            ] else ...[
              Positioned.fill(
                child: RealmWorldAtmosphere(
                  realm: realm,
                  animate: animate && featured && !locked,
                  locked: locked,
                  featured: featured,
                ),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x5906080C),
                        Color(0x8C06080C),
                        Color(0xE606080C),
                      ],
                      stops: [0.0, 0.42, 1.0],
                    ),
                  ),
                ),
              ),
            ],
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }

  /// Claro e Médio: a ilustração fica na cor em que foi pintada.
  /// No Claro ela entra pela direita e o papel do céu guarda o texto.
  /// No Médio um véu da cor do card cobre a esquerda, e a luz da pintura
  /// à direita permanece sem filtro.
  Widget _skyPlate(BuildContext context, AppearanceStyle page, String asset) {
    final morning = page.look == AppearanceLook.morning;
    // Sem opacidade: no "Em breve" o azul do card vazava pela pintura
    // e o véu parecia ir até a borda.
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final image = Image.asset(
      asset,
      fit: BoxFit.cover,
      alignment: _artFrame(asset),
      cacheWidth: (MediaQuery.sizeOf(context).width * dpr).round(),
      cacheHeight: (200 * dpr).round(),
    );
    final scene = morning ? _paperWindow(image) : _afternoonVeil(page, image);
    return GlassCard(
      padding: EdgeInsets.zero,
      tint: accent,
      elevated: true,
      color: morning ? const Color(0xFFE7F0F8) : page.cardFill,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          AppMetrics.cardRadius - AppMetrics.cardBorderWidth,
        ),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(child: scene),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }

  /// Os cards da lista foram pintados com a luz à direita.
  /// No caminho, o assunto (rede, lâmpada, cidade) está à esquerda e a
  /// ponta direita é sempre um caminho ao anoitecer — por isso dois
  /// cards pareciam a mesma imagem.
  Alignment _artFrame(String asset) => asset.contains('/journey_')
      ? const Alignment(-0.55, 0)
      : Alignment.centerRight;

  /// Véu forte no ícone e caindo para a direita. No pé, um branco cobre
  /// a descrição — é a linha que entrava na pintura.
  Widget _paperWindow(Widget image) {
    const mist = Color(0xFFE7F0F8);
    return Stack(
      fit: StackFit.expand,
      children: [
        _veilFromIcon(image, mist, const [0.92, 0.90, 0.46, 0.04]),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x00FFFFFF),
                Color(0x00FFFFFF),
                Color(0xF5FFFFFF),
                Color(0xFFFFFFFF),
              ],
              stops: [0.0, 0.58, 0.82, 1.0],
            ),
          ),
        ),
      ],
    );
  }

  Widget _afternoonVeil(AppearanceStyle page, Widget image) {
    return _veilFromIcon(image, page.cardFill, const [0.98, 0.97, 0.50, 0.0]);
  }

  /// O pico fica na faixa do ícone (~22% da largura) e o véu diminui dali
  /// até a luz da pintura.
  Widget _veilFromIcon(Widget image, Color veil, List<double> alphas) {
    return Stack(
      fit: StackFit.expand,
      children: [
        image,
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                for (final alpha in alphas) veil.withValues(alpha: alpha),
              ],
              stops: const [0.0, 0.22, 0.55, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}
