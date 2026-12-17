import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../l10n/app_language.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'cinematic_icon.dart';
import 'cloud_mascot.dart';
import 'immersive_background.dart';

/// Tokens visuais compartilhados — barras, labels e badges iguais em toda a app.
class AppMetrics {
  /// Altura das barras de progresso (chunky / 3D).
  static const progressHeight = 16.0;

  /// Padding padrão dos cards de conteúdo.
  static const cardPadding = EdgeInsets.all(AppSpace.lg);

  /// Padding compacto (listas / rows).
  static const cardPaddingCompact = EdgeInsets.symmetric(
    horizontal: AppSpace.lg,
    vertical: AppSpace.md,
  );

  /// Raio padrão dos cards.
  static const cardRadius = AppRadii.lg;

  /// Raio do card hero / destaque.
  static const heroRadius = AppRadii.xl;

  /// Palco da próxima missão na Home — precisa ocupar o primeiro viewport,
  /// não parecer mais um tile na lista.
  static double heroStageHeight(double screenHeight) =>
      (screenHeight * 0.58).clamp(400.0, 580.0);

  /// Ícone leading em listas (quests, trilhas).
  static const leadingIcon = 40.0;

  /// Ícone compacto em badges/chips.
  static const chipIcon = 14.0;

  /// Escala de ícone solto (sem poço). Nada fora dela.
  static const iconSm = 16.0;
  static const iconMd = 20.0;
  static const iconLg = 24.0;

  /// Ícone de herói de sheet / estado vazio / celebração.
  static const iconHero = 56.0;

  /// Raio do [UserAvatar]: pequeno (lista densa, grupo), médio (row),
  /// grande (palco da companhia / perfil de alguém).
  static const avatarSm = 16.0;
  static const avatarMd = 20.0;
  static const avatarLg = 30.0;

  /// Retrato de identidade: cartão do peregrino ([avatarXl]) e herói do
  /// perfil ([avatarHero]). Só nesses dois lugares.
  static const avatarXl = 40.0;
  static const avatarHero = 52.0;

  /// Espessura de borda dos painéis.
  static const cardBorderWidth = 2.5;

  /// Borda de destaque — amarelo do CTA por padrão (nunca ≤0.5: vira “dourado”).
  static Color accentBorder({double alpha = 0.85, Color? color}) =>
      (color ?? AppColors.accent).withValues(alpha: alpha.clamp(0.55, 1.0));

  /// Fill suave sobre accent (chips) — borda separada via [accentBorder].
  static Color accentFill({double alpha = 0.18, Color? color}) =>
      (color ?? AppColors.accent).withValues(alpha: alpha);

  /// Sombra de painel — lip duro embaixo + soft ambient.
  /// [hardLip] false: só o halo, sem a faixa preta que parece outro card.
  /// Sombra de card — macia, cai longe da luz ([AppLight.shadow]).
  /// [hardLip] fica só por compatibilidade: o lábio duro saiu do app.
  static List<BoxShadow> cardShadow({
    bool elevated = false,
    bool accent = false,
    Color? tint,
    bool hardLip = false,
  }) => AppLight.shadow(elevated: elevated);

  /// Lábio duro claro das placas secundárias — mesmo das placas de
  /// resposta da cena; o lábio preto sumia sobre a página escura.
  static List<BoxShadow> plateLip(AppearanceStyle a, Color fill) =>
      accentGlow(color: Color.alphaBlend(a.text.withValues(alpha: 0.35), fill));

  /// Brilho do CTA ouro — o mesmo do botão do site
  /// (`0 12px 34px rgba(247,187,1,.26)`).
  /// Jogo fosco: o "brilho" vira degrau sólido no tom escuro do botão.
  static List<BoxShadow> accentGlow({
    double blur = 34,
    double alpha = 0.26,
    Offset offset = const Offset(0, 12),
    Color? color,
  }) => [
    BoxShadow(
      color: color == null
          ? AppColors.accentDark
          : Color.lerp(color, Colors.black, 0.35)!,
      offset: const Offset(0, 4),
      blurRadius: 0,
    ),
  ];
}

/// Botão CTA ouro — ação principal em cards, sheets e telas.
///
/// Mesmo padrão do botão do site (`.btn-gold`): fill [AppColors.accent],
/// raio [AppRadii.md], altura fixa (52; 44 quando [dense]), texto normal
/// (sem caixa alta), brilho dourado embaixo e leve aperto no toque.
class CopperCta extends StatefulWidget {
  final String label;

  /// Segunda linha, curta. O par fica junto, ao lado do ícone, e cada
  /// linha cabe inteira — para um rótulo que não entra numa linha só
  /// (o card estreito do mapa).
  final String? subtitle;
  final VoidCallback? onTap;
  final CinematicGlyph? trailing;
  final CinematicGlyph? leading;

  /// Marca no lugar do glifo à esquerda — o Anan no botão do herói.
  final Widget? leadingMark;
  final bool expanded;
  final EdgeInsetsGeometry? padding;
  final bool showArrow;
  final bool dense;

  /// Herói: mais alto e com letra maior (card "Continuar" da Hoje).
  final bool large;

  /// Só desenho — o toque é do pai (ex.: o card inteiro é o botão).
  /// Fica em opacidade cheia mesmo sem [onTap].
  final bool decorative;

  /// Brilho dourado. Ligado por padrão (padrão do site); desligue em
  /// listas densas onde vários botões ficam lado a lado.
  final bool showGlow;
  final bool busy;

  /// 0–1: o fundo enche da esquerda para a direita (contagem até avançar).
  final double? progress;

  /// Cantos do botão.
  final double radius;

  static const height = 52.0;
  static const denseHeight = 44.0;
  static const largeHeight = 60.0;

  const CopperCta({
    super.key,
    required this.label,
    this.subtitle,
    this.onTap,
    this.trailing = CinematicGlyph.forward,
    this.leading,
    this.leadingMark,
    this.expanded = true,
    this.padding,
    this.showArrow = false,
    this.dense = false,
    this.large = false,
    this.decorative = false,
    this.showGlow = true,
    this.busy = false,
    this.progress,
    this.radius = AppRadii.md,
  });

  /// Texto do botão: Nunito 700, espaçamento leve — como no site.
  static TextStyle labelStyle({double size = 16, Color? color}) =>
      AppTypography.title(
        size: size,
        weight: FontWeight.w800,
        color: color ?? AppColors.inkOnAccent,
      ).copyWith(letterSpacing: 0, height: 1.1);

  @override
  State<CopperCta> createState() => _CopperCtaState();
}

class _CopperCtaState extends State<CopperCta> {
  bool _down = false;

  /// Parte cheia em ouro; o resto em ouro apagado, como uma barra dentro do botão.
  static LinearGradient _fillGradient(double t) {
    final dim = Color.lerp(AppRoles.action, Colors.black, 0.32)!;
    return LinearGradient(
      colors: [AppRoles.action, AppRoles.action, dim, dim],
      stops: [0, t, t, 1],
    );
  }

  void _press(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final enabled = w.onTap != null && !w.busy;
    final lit = enabled || w.decorative;
    final pad =
        w.padding ?? const EdgeInsets.symmetric(horizontal: AppSpace.lg);
    final fontSize = w.dense ? 14.0 : (w.large ? 18.0 : 16.0);
    final glow = w.showGlow && lit
        ? (w.dense
              ? AppMetrics.accentGlow(
                  blur: 20,
                  alpha: 0.2,
                  offset: const Offset(0, 6),
                )
              : AppMetrics.accentGlow())
        : null;

    // Desligado não é "amarelo apagado" (vira oliva no céu): poço neutro.
    final off = !lit && !w.busy;
    final a = Appearance.of(context);
    final ink = off ? a.textFaint : AppColors.inkOnAccent;
    final child = AnimatedOpacity(
      duration: AppMotion.quick,
      opacity: 1,
      child: AnimatedSlide(
        offset: Offset(0, _down && glow != null ? 0.06 : 0),
        duration: const Duration(milliseconds: 60),
        child: Container(
          width: w.expanded ? double.infinity : null,
          constraints: BoxConstraints(
            minHeight: w.dense
                ? CopperCta.denseHeight
                : (w.large ? CopperCta.largeHeight : CopperCta.height),
          ),
          padding: pad,
          decoration: BoxDecoration(
            // Desligado = vidro fosco sobre o céu, não poço escuro (no
            // Médio o poço virava laje preta no pé da tela).
            color: off
                ? (a.onDark ? a.text.withValues(alpha: 0.08) : a.insetFill)
                : (w.progress == null ? AppRoles.action : null),
            gradient: off || w.progress == null
                ? null
                : _fillGradient(w.progress!.clamp(0.0, 1.0)),
            border: off ? Border.all(color: a.insetBorder) : null,
            borderRadius: BorderRadius.circular(w.radius),
            boxShadow: _down ? null : glow,
          ),
          child: w.expanded && w.subtitle == null && w.leadingMark == null
              ? CtaEdgeRow(
                  lead: w.busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.inkOnAccent,
                          ),
                        )
                      : (w.leading == null
                            ? null
                            : CinematicIcon(
                                glyph: w.leading!,
                                size: w.dense ? 16 : 18,
                                accent: ink,
                                framed: false,
                              )),
                  leadWidth: w.busy ? 18 : (w.dense ? 16 : 18),
                  trail: w.busy
                      ? null
                      : (w.showArrow || w.trailing != null
                            ? CinematicIcon(
                                glyph: w.showArrow
                                    ? CinematicGlyph.forward
                                    : w.trailing!,
                                size: w.showArrow ? 18 : 16,
                                accent: ink,
                                framed: false,
                              )
                            : null),
                  trailWidth: w.showArrow ? 18 : 16,
                  label: Text(
                    w.label,
                    textAlign: TextAlign.center,
                    style: CopperCta.labelStyle(size: fontSize, color: ink),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: w.expanded
                      ? MainAxisSize.max
                      : MainAxisSize.min,
                  children: [
                    if (w.busy) ...[
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.inkOnAccent,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ] else if (w.leadingMark != null) ...[
                      w.leadingMark!,
                      const SizedBox(width: 10),
                    ] else if (w.leading != null) ...[
                      CinematicIcon(
                        glyph: w.leading!,
                        size: w.subtitle != null ? 20 : (w.dense ? 16 : 18),
                        accent: ink,
                        framed: false,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      fit: w.subtitle == null ? FlexFit.tight : FlexFit.loose,
                      child: w.subtitle == null
                          ? Text(
                              w.label,
                              textAlign: TextAlign.center,
                              style: CopperCta.labelStyle(
                                size: fontSize,
                                color: ink,
                              ),
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  w.label,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: CopperCta.labelStyle(
                                    size: fontSize,
                                    color: ink,
                                  ),
                                ),
                                Text(
                                  w.subtitle!,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: CopperCta.labelStyle(
                                    size: fontSize,
                                    color: ink,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    if (!w.busy && w.showArrow) ...[
                      const SizedBox(width: 8),
                      CinematicIcon(
                        glyph: CinematicGlyph.forward,
                        size: 18,
                        accent: ink,
                        framed: false,
                      ),
                    ] else if (!w.busy && w.trailing != null) ...[
                      const SizedBox(width: 8),
                      CinematicIcon(
                        glyph: w.trailing!,
                        size: 16,
                        accent: ink,
                        framed: false,
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTap: enabled
            ? () {
                ActHaptics.tap();
                w.onTap!();
              }
            : null,
        onTapDown: enabled ? (_) => _press(true) : null,
        onTapUp: enabled ? (_) => _press(false) : null,
        onTapCancel: enabled ? () => _press(false) : null,
        child: child,
      ),
    );
  }
}

/// Miolo dos botões largos: ícone colado na borda esquerda, seta (se houver)
/// na direita e o rótulo centrado no botão inteiro — as duas pontas reservam
/// a mesma largura, então o texto não desliza quando só há ícone de um lado.
class CtaEdgeRow extends StatelessWidget {
  final Widget? lead;
  final double leadWidth;
  final Widget? trail;
  final double trailWidth;
  final Widget label;

  static const _gap = 8.0;

  const CtaEdgeRow({
    super.key,
    this.lead,
    this.leadWidth = 0,
    this.trail,
    this.trailWidth = 0,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    if (lead == null && trail == null) {
      return Row(children: [Expanded(child: label)]);
    }
    final slot =
        math.max(
          lead == null ? 0.0 : leadWidth,
          trail == null ? 0.0 : trailWidth,
        ) +
        _gap;
    return Row(
      children: [
        SizedBox(
          width: slot,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: lead,
          ),
        ),
        Expanded(child: label),
        SizedBox(
          width: slot,
          child: Align(alignment: AlignmentDirectional.centerEnd, child: trail),
        ),
      ],
    );
  }
}

/// Seta de lista — mesmo glifo em todas as rows.
class ListChevron extends StatelessWidget {
  final Color color;
  final double size;

  const ListChevron({super.key, required this.color, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return CinematicIcon(
      glyph: CinematicGlyph.chevron,
      size: size,
      accent: color,
      framed: false,
    );
  }
}

/// CTA secundário — contorno accent, fundo quase transparente.
class OutlineCta extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final CinematicGlyph? leading;
  final bool expanded;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final bool uppercase;

  const OutlineCta({
    super.key,
    required this.label,
    this.onTap,
    this.leading,
    this.expanded = true,
    this.padding = const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
    this.color,
    this.uppercase = false,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final ink = color ?? a.chrome;
    final enabled = onTap != null;
    final border = enabled
        ? ink.withValues(alpha: color != null ? 0.65 : 0.45)
        : (color != null ? ink.withValues(alpha: 0.35) : a.cardBorder);
    final textColor = enabled
        ? ink
        : (color != null ? ink.withValues(alpha: 0.75) : a.textFaint);

    final labelText = Text(
      uppercase ? label.toUpperCase() : label,
      textAlign: TextAlign.center,
      style: uppercase
          ? AppTypography.cta(size: 13, color: textColor)
          : CopperCta.labelStyle(size: 15, color: textColor),
    );

    final child = AnimatedOpacity(
      duration: AppMotion.quick,
      opacity: enabled || color != null ? 1 : 0.7,
      child: Container(
        width: expanded ? double.infinity : null,
        padding: padding,
        decoration: BoxDecoration(
          color: color != null
              ? ink.withValues(alpha: enabled ? 0.14 : 0.08)
              : a.text.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(color: border, width: 2),
          boxShadow: enabled ? AppMetrics.plateLip(a, a.stageFill) : null,
        ),
        child: expanded
            ? CtaEdgeRow(
                lead: leading == null
                    ? null
                    : CinematicIcon(
                        glyph: leading!,
                        size: 18,
                        accent: textColor,
                        framed: false,
                      ),
                leadWidth: 18,
                label: labelText,
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[
                    CinematicIcon(
                      glyph: leading!,
                      size: 18,
                      accent: textColor,
                      framed: false,
                    ),
                    const SizedBox(width: 8),
                  ],
                  labelText,
                ],
              ),
      ),
    );

    if (!enabled) return child;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          ActHaptics.tap();
          onTap!();
        },
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: child,
      ),
    );
  }
}

/// CTA fantasma — fill suave + borda (ações secundárias em settings, etc.).
class GhostCta extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final CinematicGlyph? leading;
  final bool danger;
  final bool expanded;
  final EdgeInsetsGeometry padding;

  /// Mesma altura e fonte do [CopperCta] — para quando os dois são
  /// escolhas lado a lado (ex.: tentar de novo / pular).
  final bool matchCopper;

  /// Fundo e tinta quando a placa precisa ser clara (celebração).
  final Color? fill;
  final Color? foreground;
  final Color? borderColor;

  /// Hard bottom lip in this color, like [CopperCta]'s edge.
  final Color? lipColor;

  const GhostCta({
    this.lipColor,
    super.key,
    required this.label,
    this.onTap,
    this.leading,
    this.danger = false,
    this.expanded = false,
    this.padding = const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
    this.matchCopper = false,
    this.fill,
    this.foreground,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final ink = foreground ?? (danger ? AppColors.error : a.text);
    final border =
        borderColor ??
        (danger ? AppColors.error.withValues(alpha: 0.6) : a.cardBorder);
    // Placa sólida: vermelho misturado à cor do card, nunca vidro — sobre a
    // pintura de fundo o botão some se o fundo for translúcido.
    final dangerFill = Color.alphaBlend(
      AppColors.error.withValues(alpha: a.onDark ? 0.16 : 0.08),
      a.cardFill,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                danger ? ActHaptics.confirm() : ActHaptics.tap();
                onTap!();
              },
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Container(
          width: expanded ? double.infinity : null,
          // Mesma família do CTA ouro (`.btn-ghost` do site): cantos 14,
          // altura mínima confortável, texto normal.
          constraints: BoxConstraints(
            minHeight: matchCopper ? CopperCta.height : 48,
          ),
          padding: padding,
          decoration: BoxDecoration(
            color: fill ?? (danger ? dangerFill : a.cardFillSoft),
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: border, width: 2),
            boxShadow: onTap == null
                ? null
                : (lipColor == null
                      ? AppMetrics.plateLip(a, a.stageFill)
                      : AppMetrics.accentGlow(color: lipColor)),
          ),
          child: CtaEdgeRow(
            lead: leading == null
                ? null
                : CinematicIcon(
                    glyph: leading!,
                    size: 16,
                    accent: ink,
                    framed: false,
                  ),
            leadWidth: 16,
            label: Text(
              label,
              textAlign: TextAlign.center,
              style: CopperCta.labelStyle(
                size: matchCopper ? 16 : 14,
                color: ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra de progresso chapada — fill sólido, sem bevel.
class AppProgressBar extends StatelessWidget {
  final double value;
  final Color? color;
  final Color? trackColor;
  final double height;

  const AppProgressBar({
    super.key,
    required this.value,
    this.color,
    this.trackColor,
    this.height = AppMetrics.progressHeight,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final fill = color ?? a.chrome;
    final track = trackColor ?? a.progressTrack;
    final t = value.clamp(0.0, 1.0);

    // Padrão da etapa da Caravana: trilho liso, preenchimento cheio e um
    // ponto de luz onde o progresso está.
    final knob = height + 6;
    return SizedBox(
      height: knob,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final fillWidth = w * t;
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: height,
                decoration: BoxDecoration(
                  color: track,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
              ),
              if (fillWidth > 0)
                Container(
                  width: fillWidth,
                  height: height,
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              if (t > 0 && t < 1)
                Positioned(
                  left: (fillWidth - knob / 2).clamp(0.0, w - knob),
                  child: Container(
                    width: knob,
                    height: knob,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: fill,
                      boxShadow: [
                        BoxShadow(
                          color: fill.withValues(alpha: 0.7),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Ação terciária em texto (agora não, atualizar, sair) — alvo ≥ 44dp,
/// sem competir com o CTA principal. Substitui TextButton no app.
class TextCta extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool danger;
  final CinematicGlyph? leading;
  final Color? color;

  const TextCta({
    super.key,
    required this.label,
    required this.onTap,
    this.danger = false,
    this.leading,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final base =
        color ??
        (danger ? AppColors.error.withValues(alpha: 0.9) : a.textMuted(0.72));
    final ink = onTap == null ? base.withValues(alpha: 0.4) : base;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  danger ? ActHaptics.confirm() : ActHaptics.tap();
                  onTap!();
                },
          borderRadius: BorderRadius.circular(AppRadii.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (leading != null) ...[
                    CinematicIcon(
                      glyph: leading!,
                      size: 16,
                      accent: ink,
                      framed: false,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        size: 13,
                        weight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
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

/// Poço dentro de um card — agrupa um trecho (semana, código, versão)
/// sem virar outro card: fundo mais fundo, borda quase invisível.
class InsetPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;

  const InsetPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.md),
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: a.insetFill,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: borderColor ?? a.insetBorder),
      ),
      child: child,
    );
  }
}

/// Eyebrow / rótulo de seção — o ÚNICO jeito de escrever texto pequeno em
/// maiúsculas. Escreva a string em caixa normal; ele caixa-alta sozinho.
/// Cor padrão [AppearanceStyle.sectionLabel]; accent só em destaque.
class SectionLabel extends StatelessWidget {
  final String text;
  final Color? color;
  final double size;
  final TextAlign? textAlign;
  final int? maxLines;

  const SectionLabel(
    this.text, {
    super.key,
    this.color,
    this.size = 11,
    this.textAlign,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Text(
      text.toUpperCase(),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : null,
      style: AppTypography.label(
        size: size,
        letterSpacing: 1.3,
        color:
            color ??
            (a.placeTint == null
                ? a.sectionLabel
                : Color.lerp(a.sectionLabel, a.place, 0.7)!),
      ),
    );
  }
}

/// Badge de contagem — pill compacto (`2/3`, `+40`).
class CountBadge extends StatelessWidget {
  final String text;
  final Color? color;
  final bool filled;

  const CountBadge(this.text, {super.key, this.color, this.filled = true});

  @override
  Widget build(BuildContext context) {
    final ink = color ?? Appearance.of(context).chrome;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: filled ? ink.withValues(alpha: 0.18) : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(
          color: filled
              ? ink.withValues(alpha: 0.7)
              : ink.withValues(alpha: 0.8),
          width: 1.5,
        ),
      ),
      child: Text(
        text,
        style: AppTypography.body(
          size: 12,
          weight: FontWeight.w900,
          color: ink,
          height: 1.1,
        ),
      ),
    );
  }
}

/// Chip/badge suave com glifo brand.
class SoftBadge extends StatelessWidget {
  final String text;
  final CinematicGlyph? glyph;
  final Color? accent;
  final Color? textColor;
  final bool bordered;

  /// Preenchido na cor do tom (recompensa, “Ativo”) — texto escuro.
  final bool solid;

  const SoftBadge({
    super.key,
    required this.text,
    this.glyph,
    this.accent,
    this.textColor,
    this.bordered = true,
    this.solid = false,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final tone = accent ?? a.chrome;
    final isBrand = tone.toARGB32() == AppColors.accent.toARGB32();
    final ink = solid ? AppColors.inkOnAccent : (textColor ?? a.text);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: solid ? tone : tone.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: bordered && !solid
            ? Border.all(
                color: isBrand
                    ? AppMetrics.accentBorder(alpha: 0.75)
                    : tone.withValues(alpha: 0.65),
                width: 1.5,
              )
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph != null) ...[
            CinematicIcon(
              glyph: glyph!,
              size: AppMetrics.chipIcon,
              accent: solid ? ink : tone,
              framed: false,
            ),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(
                size: 12,
                weight: FontWeight.w800,
                color: ink,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Título de card — o ÚNICO jeito de nomear um card: traço vertical na cor
/// do card + title 16, [trailing] à direita (badge, contagem, chevron).
/// Mesmo desenho de `RelicChapter(divided: false)`; sem ícone.
///
/// Não é para: eyebrow sobre manchete (use [SectionLabel] + display), rótulo
/// de sub-bloco num card de ajustes ([SectionLabel]) nem card de entrada com
/// ícone à esquerda (o ícone já marca o card).
class CardHeader extends StatelessWidget {
  final String label;
  final Widget? trailing;

  /// Cor do traço. Padrão: chrome. Passe o tom do card quando ele tem um.
  final Color? accent;

  const CardHeader({
    super.key,
    required this.label,
    this.trailing,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Semantics(
      header: true,
      child: Row(
        children: [
          Container(
            width: 3,
            height: 18,
            decoration: BoxDecoration(
              color: accent ?? a.place,
              borderRadius: BorderRadius.circular(AppRadii.hair),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.title(size: 16, color: a.text),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpace.sm),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Estilo do chip selecionável.
///
/// - [soft]: fill + borda (planos, ordem de livros)
/// - [solid]: tile ouro quando selecionado (abas de ranking)
/// - [ghost]: só destaque sutil no selecionado (segmentos em glass)
enum AppSelectChipStyle { soft, solid, ghost }

/// Pill de escolha compartilhado — Bíblia, plano, liga, etc.
///
/// Seleção é contorno claro ([AppRoles.selected]) — amarelo é só ação e
/// recompensa. Passe [accent] só quando a escolha é de um modo/área.
class AppSelectChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final AppSelectChipStyle style;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final double fontSize;
  final FontWeight fontWeight;
  final Color? unselectedColor;
  final Color? accent;

  /// Ocupa o espaço dado (grade): texto numa linha só, centrado e reduzido
  /// se não couber. Use com [AppChipGrid].
  final bool fill;

  const AppSelectChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.style = AppSelectChipStyle.soft,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadii.pill)),
    this.fontSize = 13,
    this.fontWeight = FontWeight.w800,
    this.unselectedColor,
    this.accent,
    this.fill = false,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final chrome = accent ?? a.selected;
    final gold = style == AppSelectChipStyle.solid && selected;
    final useCta = style != AppSelectChipStyle.soft;

    final Color ink;
    if (gold) {
      ink = AppColors.night;
    } else if (selected) {
      ink = chrome;
    } else {
      ink = unselectedColor ?? (useCta ? a.textMuted(0.7) : a.text);
    }

    final BoxDecoration decoration;
    switch (style) {
      case AppSelectChipStyle.solid:
        decoration = BoxDecoration(
          color: gold ? chrome : null,
          borderRadius: borderRadius,
        );
      case AppSelectChipStyle.soft:
        decoration = BoxDecoration(
          color: selected
              ? AppMetrics.accentFill(color: chrome, alpha: 0.12)
              : a.cardFillSoft,
          borderRadius: borderRadius,
          border: Border.all(
            color: selected
                ? AppMetrics.accentBorder(color: chrome, alpha: 0.7)
                : a.cardBorder,
          ),
        );
      case AppSelectChipStyle.ghost:
        decoration = BoxDecoration(
          color: selected
              ? (a.onDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : AppColors.primary.withValues(alpha: 0.10))
              : null,
          borderRadius: borderRadius,
          border: selected
              ? Border.all(
                  color: AppMetrics.accentBorder(color: chrome, alpha: 0.45),
                )
              : null,
        );
    }

    final style_ = useCta
        ? AppTypography.cta(size: fontSize, color: ink)
        : AppTypography.body(size: fontSize, weight: fontWeight, color: ink);
    final Widget text = fill
        ? Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: style_,
              ),
            ),
          )
        : Text(label, textAlign: TextAlign.center, style: style_);

    final body = Ink(padding: padding, decoration: decoration, child: text);
    if (onTap == null) return body;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        borderRadius: borderRadius,
        child: body,
      ),
    );
  }
}

/// Grade de [AppSelectChip] com [AppSelectChip.fill]: todas as células do
/// mesmo tamanho, a última linha alinhada à esquerda.
class AppChipGrid extends StatelessWidget {
  final int columns;
  final List<Widget> children;
  final double spacing;

  const AppChipGrid({
    super.key,
    required this.columns,
    required this.children,
    this.spacing = AppSpace.sm,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      if (rows.isNotEmpty) rows.add(SizedBox(height: spacing));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) SizedBox(width: spacing),
                Expanded(
                  child: i + c < children.length
                      ? children[i + c]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

/// Tile de escolha — contorno claro quando selecionado (metas, horários…).
class AppChoiceTile extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final Color? selectedAccent;

  const AppChoiceTile({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.selectedAccent,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: AnimatedContainer(
          duration: AppMotion.quick,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? (selectedAccent ?? a.selected).withValues(alpha: 0.12)
                : a.cardFillSoft,
            borderRadius: BorderRadius.circular(AppRadii.sm),
            border: Border.all(
              color: selected
                  ? (selectedAccent ?? a.selected)
                  : a.cardBorder.withValues(alpha: 0.55),
              width: selected ? 2 : 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

enum AppToastTone { accent, warn }

/// Cara da nuvem para um aviso que antes era faixa.
///
/// Erro quando o caminho não abre. Triste na lâmpada que some, ou num
/// cadeado que só guarda (sem tom de aviso). Feliz no gesto de companhia.
/// O resto que deu certo é sucesso.
CloudFace cloudFaceForNotice({
  required AppToastTone tone,
  required CinematicGlyph glyph,
}) {
  if (glyph == CinematicGlyph.wrong) return CloudFace.erro;
  if (glyph == CinematicGlyph.lamp) return CloudFace.triste;
  if (glyph == CinematicGlyph.lock) {
    return tone == AppToastTone.warn ? CloudFace.erro : CloudFace.triste;
  }
  if (tone == AppToastTone.warn) return CloudFace.erro;
  if (glyph == CinematicGlyph.heart ||
      glyph == CinematicGlyph.people ||
      glyph == CinematicGlyph.gift ||
      glyph == CinematicGlyph.flame ||
      glyph == CinematicGlyph.bell ||
      glyph == CinematicGlyph.crown ||
      glyph == CinematicGlyph.plus) {
    return CloudFace.feliz;
  }
  return CloudFace.sucesso;
}

/// Aviso no lugar da faixa — diálogo com a nuvem, até a pessoa fechar.
Future<void> showAppToastFor(
  BuildContext context, {
  required String message,
  CinematicGlyph glyph = CinematicGlyph.check,
  AppToastTone tone = AppToastTone.accent,
  CloudFace? face,
}) {
  if (!context.mounted) return Future<void>.value();
  final cloud = face ?? cloudFaceForNotice(tone: tone, glyph: glyph);
  return showDialog<void>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (ctx) {
      final a = Appearance.of(ctx);
      return Dialog(
        backgroundColor: a.cardFill,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpace.xxl,
          vertical: AppSpace.xxl,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sheet),
          side: BorderSide(
            color: a.cardBorder,
            width: AppMetrics.cardBorderWidth,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xxl,
            AppSpace.xxl,
            AppSpace.xxl,
            AppSpace.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: CloudMascot(face: cloud, size: 112)),
              const SizedBox(height: AppSpace.lg),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.body(size: 16, height: 1.4, color: a.text),
              ),
              const SizedBox(height: AppSpace.xl),
              CopperCta(
                label: ctx.l10n.commonGotIt,
                dense: true,
                trailing: null,
                onTap: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Divisória entre rows de um card — uma cor, 1px. [indent] alinha com o
/// texto quando a row tem ícone à esquerda.
class ListDivider extends StatelessWidget {
  final double indent;
  final double endIndent;

  const ListDivider({super.key, this.indent = 0, this.endIndent = 0});

  /// Recuo padrão para rows com ícone de [AppMetrics.leadingIcon].
  static const iconIndent = AppSpace.lg + AppMetrics.leadingIcon + AppSpace.md;

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Padding(
      padding: EdgeInsets.only(left: indent, right: endIndent),
      child: SizedBox(
        height: 1,
        width: double.infinity,
        child: ColoredBox(color: a.divider),
      ),
    );
  }
}

/// Ponto de novidade (aba, card, avatar). Um tamanho, um anel na cor da
/// superfície por baixo.
class AlertDot extends StatelessWidget {
  final Color color;
  final Color? ring;
  final double size;
  final bool glow;

  const AlertDot({
    super.key,
    this.color = AppColors.streak,
    this.ring,
    this.size = 9,
    this.glow = false,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: ring ?? a.cardFill, width: 1.5),
        boxShadow: glow
            ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 8)]
            : null,
      ),
    );
  }
}

/// Carregando. Em tela ou seção, é o Anan esperando (flutua); [inline]
/// (botão, linha) continua o anel de 18 — a nuvem não cabe ali.
class AppSpinner extends StatelessWidget {
  final Color? color;
  final bool inline;

  const AppSpinner({super.key, this.color, this.inline = false});

  @override
  Widget build(BuildContext context) {
    if (!inline) {
      return const Center(
        child: CloudMascot(face: CloudFace.carregando, size: 72),
      );
    }
    final color = this.color ?? Appearance.of(context).chrome;
    return SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(color: color, strokeWidth: 2),
    );
  }
}

/// Close / dismiss button — the only one. Same glyph, size and colour on
/// every sheet and screen. [onLight] for ivory plates, [onImage] for photos
/// and dark atmospheres (white glyph on a soft disc).
class AppCloseButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool onImage;
  final Color? color;
  final String? tooltip;

  const AppCloseButton({
    super.key,
    this.onPressed,
    this.onImage = false,
    this.color,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final ink = color ?? (onImage ? Colors.white : a.textSecondary);
    return IconButton(
      tooltip: tooltip ?? MaterialLocalizations.of(context).closeButtonTooltip,
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      style: onImage
          ? IconButton.styleFrom(
              backgroundColor: Colors.black.withValues(alpha: 0.32),
              fixedSize: const Size(40, 40),
            )
          : null,
      icon: CinematicIcon(
        glyph: CinematicGlyph.close,
        size: AppMetrics.iconMd,
        accent: ink,
        framed: false,
      ),
    );
  }
}

/// Steps reward — the only way to show "+N passos". Always glyph + number,
/// in the reward colour. [label] overrides the text (already localised).
class StepsReward extends StatelessWidget {
  final int steps;
  final String? label;
  final bool solid;
  final bool signed;

  const StepsReward({
    super.key,
    required this.steps,
    this.label,
    this.solid = true,
    this.signed = true,
  });

  @override
  Widget build(BuildContext context) {
    final sign = signed && steps > 0 ? '+' : '';
    return SoftBadge(
      text: label ?? '$sign$steps',
      glyph: CinematicGlyph.sneaker,
      accent: AppRoles.reward,
      solid: solid,
    );
  }
}

/// Título de sheet — o Anan, eyebrow opcional, título 20 e apoio. Use no
/// topo de todo [AppSheetPanel] comum; celebração usa [celebration]
/// (display 28).
///
/// Toda sheet tem o Anan: centralizada, a nuvem fica acima do título;
/// alinhada à esquerda, pequena ao lado dele. [face] escolhe a cara
/// (feliz por padrão). [leading] troca a nuvem por outra marca (ex.: a
/// própria nuvem maior); [cloud] false só quando a nuvem já está na sheet.
class AppSheetHeader extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? leading;
  final CloudFace face;
  final bool cloud;
  final Color? eyebrowColor;
  final bool center;
  final bool celebration;

  const AppSheetHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.leading,
    this.face = CloudFace.feliz,
    this.cloud = true,
    this.eyebrowColor,
    this.center = false,
    this.celebration = false,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final align = center ? TextAlign.center : TextAlign.start;
    final texts = Column(
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (eyebrow != null) ...[
          SectionLabel(eyebrow!, color: eyebrowColor, textAlign: align),
          const SizedBox(height: 6),
        ],
        Text(
          title,
          textAlign: align,
          style: celebration
              ? AppTypography.display(size: 28, color: a.text)
              : AppTypography.title(size: 20, color: a.text),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            textAlign: align,
            style: AppTypography.body(
              size: 14,
              height: 1.4,
              color: a.textSecondary,
            ),
          ),
        ],
      ],
    );
    final mark = leading ?? (cloud ? CloudMascot(face: face, size: 88) : null);
    if (center || leading != null || mark == null) {
      return Column(
        crossAxisAlignment: center
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (mark != null) ...[mark, const SizedBox(height: AppSpace.md)],
          texts,
        ],
      );
    }
    // Sheet de lista/formulário: nuvem pequena ao lado do título.
    return Row(
      children: [
        CloudMascot(face: face, size: 52),
        const SizedBox(width: AppSpace.md),
        Expanded(child: texts),
      ],
    );
  }
}

/// Estado vazio — o Anan, título, texto e CTA opcional.
///
/// Vazio é a nuvem triste (nada ainda) por padrão; [face] muda a cara
/// (feliz quando o vazio é boa notícia, erro quando não abriu). [mark]
/// troca a nuvem inteira (ex.: a nuvem num tamanho diferente).
class EmptyState extends StatelessWidget {
  final CloudFace face;
  final Widget? mark;
  final String title;
  final String? body;
  final Widget? action;

  const EmptyState({
    super.key,
    this.face = CloudFace.triste,
    this.mark,
    required this.title,
    this.body,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark ?? CloudMascot(face: face, size: 96),
          const SizedBox(height: AppSpace.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.title(size: 18, color: a.text),
          ),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(
              body!,
              textAlign: TextAlign.center,
              style: AppTypography.body(
                size: 14,
                height: 1.4,
                color: a.textSecondary,
              ),
            ),
          ],
          if (action != null) ...[const SizedBox(height: AppSpace.lg), action!],
        ],
      ),
    );
  }
}

/// Aviso de erro inline — o mesmo em todo o app. Glifo de erro, texto de
/// apoio (nunca vermelho solto) e, se houver [onRetry], "Tentar de novo".
///
/// [standalone]: card próprio numa lista ([GlassCard]); `false` quando o
/// erro fica dentro de outro card ([InsetPanel] com borda de erro).
class InlineNotice extends StatelessWidget {
  final String message;
  final Future<void> Function()? onRetry;
  final bool busy;
  final bool standalone;

  const InlineNotice({
    super.key,
    required this.message,
    this.onRetry,
    this.busy = false,
    this.standalone = true,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final row = Row(
      children: [
        const CloudMascot(face: CloudFace.erro, size: 32),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: Text(
            message,
            style: AppTypography.body(
              size: 13,
              height: 1.35,
              color: a.textSecondary,
            ),
          ),
        ),
        if (onRetry != null) ...[
          const SizedBox(width: AppSpace.sm),
          busy
              ? const SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(child: AppSpinner(inline: true)),
                )
              : TextCta(
                  label: context.l10n.commonTryAgain,
                  leading: CinematicGlyph.refresh,
                  onTap: onRetry,
                ),
        ],
      ],
    );
    if (standalone) {
      return GlassCard(padding: AppMetrics.cardPaddingCompact, child: row);
    }
    return InsetPanel(child: row);
  }
}
