import 'package:flutter/material.dart';
import '../l10n/app_language.dart';
import 'package:provider/provider.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'cinematic_icon.dart';
import 'icon_well.dart';
import 'ui_primitives.dart';
import 'user_avatar.dart';

/// Altura mínima do chrome inline (sem AppBar — evita espaço morto).
const double kTopBarInlineHeight = 48;

/// Só a barra com botão voltar fica fixa. Sem voltar, ela sobe com a tela.
bool topBarStaysFixed(Widget? bar) => bar is TopBar && bar.onBack != null;

/// Escala de texto no chrome: a leitura escala até 1.35, a barra sobe só até aqui.
const double kTopBarMaxTextScale = 1.2;

/// Superfície própria da barra — só quando a tela tem papel próprio (leitor
/// bíblico: a barra e o dock seguem o papel da leitura). Sem ela, a barra usa
/// o chrome do app ([AppearanceStyle.navBarFill]).
class TopBarSurface {
  final Color fill;
  final Color border;
  final Color ink;
  final Color inkMuted;

  const TopBarSurface({
    required this.fill,
    required this.border,
    required this.ink,
    required this.inkMuted,
  });
}

class TopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;

  /// A tinta da barra segue o papel da aparência, não estes flags.
  final bool immersive;
  final bool dark;
  final bool inline;

  /// Saudação em cima + nome em destaque (home).
  final bool personalGreeting;

  /// Foto do usuário (home) — toque abre o perfil.
  final String? photoUrl;
  final VoidCallback? onProfileTap;
  final CinematicGlyph leadingGlyph;
  final IconData? leadingIcon;

  /// Marca leading (ícone da aba). Desligado em Config — o nav já basta.
  final bool showLeading;

  /// Avatar à direita (ex.: perfil com botão voltar).
  final bool showTrailingAvatar;

  /// Cor do leading/back. Padrão [AppRoles.chrome] — igual em todas as abas.
  final Color? chromeAccent;

  /// Cor do título (ex.: luz do modo no gesto da cena). Só no modo [inline].
  final Color? titleColor;

  /// Papel próprio da barra (ex.: leitor bíblico). Só no modo [inline].
  final TopBarSurface? surface;

  /// Ação à direita (ex.: ajustes no perfil).
  final VoidCallback? onTrailingTap;
  final CinematicGlyph? trailingGlyph;

  /// Slot livre à direita (ex.: lâmpadas no treino). Ganha de [onTrailingTap].
  final Widget? trailing;

  /// Widget no lugar do título (ex.: os passos da cena no gesto). O título
  /// segue como rótulo de acessibilidade.
  final Widget? center;

  /// Toque no título (ex.: trocar livro no leitor). Mostra um chevron.
  final VoidCallback? onTitleTap;

  /// Faixa dentro da barra, sob a linha do título (ex.: passos da cena).
  /// Só no modo [inline].
  final Widget? bottom;

  /// [bottom] em linha própria, de borda a borda da barra (a barra cresce).
  final bool bottomFull;

  /// Cantos da barra e do voltar (padrão: curvatura do app).
  final double? radius;

  const TopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.immersive = false,
    this.dark = false,
    this.inline = false,
    this.personalGreeting = false,
    this.photoUrl,
    this.onProfileTap,
    this.leadingGlyph = CinematicGlyph.spark,
    this.leadingIcon,
    this.showLeading = true,
    this.showTrailingAvatar = false,
    this.chromeAccent,
    this.titleColor,
    this.center,
    this.surface,
    this.onTrailingTap,
    this.trailingGlyph,
    this.trailing,
    this.onTitleTap,
    this.bottom,
    this.bottomFull = false,
    this.radius = AppRadii.scene,
  });

  @override
  Size get preferredSize => Size.fromHeight(inline ? kTopBarInlineHeight : 56);

  @override
  Widget build(BuildContext context) {
    final appearance = Appearance.of(context);
    // A barra tem papel próprio (navBarFill). A tinta segue esse papel,
    // não o céu atrás — immersive/dark ficam na API das telas.
    final onDark = appearance.onDark;
    final showAvatar = personalGreeting && onProfileTap != null;
    final userName = context.select((ProgressService p) => p.userName);
    final portraitStyle = context.select(
      (ProgressService p) => p.settings.portraitStyle,
    );

    // Chrome não herda a escala máxima da leitura — evita overflow em toda TopBar.
    final mark = chromeAccent ?? appearance.chrome;
    final chrome = MediaQuery.withClampedTextScaling(
      maxScaleFactor: kTopBarMaxTextScale,
      child: inline
          ? _InlineChrome(
              appearance: appearance,
              onDark: onDark,
              title: title,
              subtitle: subtitle,
              personalGreeting: personalGreeting,
              showAvatar: showAvatar,
              photoUrl: photoUrl,
              userName: userName,
              portraitStyle: portraitStyle,
              onProfileTap: onProfileTap,
              onBack: onBack,
              leadingGlyph: leadingGlyph,
              leadingIcon: leadingIcon,
              showLeading: showLeading,
              showTrailingAvatar: showTrailingAvatar,
              chromeAccent: mark,
              titleColor: titleColor,
              center: center,
              surface: surface,
              onTrailingTap: onTrailingTap,
              trailingGlyph: trailingGlyph,
              trailing: trailing,
              onTitleTap: onTitleTap,
              bottom: bottom,
              bottomFull: bottomFull,
              radius: radius,
            )
          : AppBar(
              primary: true,
              automaticallyImplyLeading: false,
              toolbarHeight: _appBarToolbarHeight(context),
              backgroundColor: appearance.navBarFill.withValues(alpha: 1),
              surfaceTintColor: Colors.transparent,
              elevation: 8,
              shadowColor: Colors.black.withValues(alpha: 0.35),
              scrolledUnderElevation: 0,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppMetrics.cardRadius),
                ),
                side: BorderSide(color: appearance.navBarBorder),
              ),
              leadingWidth: 56,
              leading: onBack != null
                  ? IconButton(
                      onPressed: onBack,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 36,
                        height: 36,
                      ),
                      visualDensity: VisualDensity.compact,
                      icon: _BackGlyph(accent: mark, radius: radius),
                    )
                  : Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Center(
                        child: _MenuMark(
                          glyph: leadingGlyph,
                          icon: leadingIcon,
                          accent: mark,
                        ),
                      ),
                    ),
              title: _TitleBlock(
                title: title,
                subtitle: subtitle,
                personalGreeting: personalGreeting,
                onDark: onDark,
                onTap: onTitleTap,
              ),
              actions: showTrailingAvatar
                  ? [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Center(
                          child: UserAvatar(
                            photoUrl: photoUrl,
                            name: userName,
                            radius: AppMetrics.avatarSm,
                            style: portraitStyle,
                          ),
                        ),
                      ),
                    ]
                  : onTrailingTap != null
                  ? [
                      IconButton(
                        onPressed: onTrailingTap,
                        tooltip: context.l10n.settingsTitle,
                        icon: CinematicIcon(
                          glyph: trailingGlyph ?? CinematicGlyph.tune,
                          size: 32,
                          accent: mark,
                          glowing: false,
                        ),
                      ),
                    ]
                  : null,
            ),
    );

    return chrome;
  }

  double _appBarToolbarHeight(BuildContext context) {
    final scale = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: kTopBarMaxTextScale).scale(1);
    final titleH = 20 * 1.15 * scale;
    final subH = subtitle != null || personalGreeting ? 11 * 1.1 * scale : 0.0;
    return (titleH + subH + 16).clamp(56.0, 72.0);
  }
}

class _InlineChrome extends StatelessWidget {
  final AppearanceStyle appearance;
  final bool onDark;
  final String title;
  final String? subtitle;
  final bool personalGreeting;
  final bool showAvatar;
  final String? photoUrl;
  final String userName;
  final PortraitStyle portraitStyle;
  final VoidCallback? onProfileTap;
  final VoidCallback? onBack;
  final CinematicGlyph leadingGlyph;
  final IconData? leadingIcon;
  final bool showLeading;
  final bool showTrailingAvatar;
  final Color chromeAccent;
  final Color? titleColor;
  final TopBarSurface? surface;
  final VoidCallback? onTrailingTap;
  final CinematicGlyph? trailingGlyph;
  final Widget? trailing;

  /// Widget no lugar do título (ex.: os passos da cena no gesto). O título
  /// segue como rótulo de acessibilidade.
  final Widget? center;
  final VoidCallback? onTitleTap;
  final Widget? bottom;

  /// [bottom] em linha própria, de borda a borda da barra (a barra cresce).
  final bool bottomFull;

  /// Cantos da barra e do voltar; nulo = barra padrão e voltar redondo.
  final double? radius;

  const _InlineChrome({
    required this.appearance,
    required this.onDark,
    required this.title,
    required this.subtitle,
    required this.personalGreeting,
    required this.showAvatar,
    required this.photoUrl,
    required this.userName,
    required this.portraitStyle,
    required this.onProfileTap,
    required this.onBack,
    required this.leadingGlyph,
    required this.leadingIcon,
    required this.showLeading,
    required this.showTrailingAvatar,
    required this.chromeAccent,
    this.titleColor,
    this.center,
    this.surface,
    this.onTrailingTap,
    this.trailingGlyph,
    this.trailing,
    this.onTitleTap,
    this.bottom,
    this.bottomFull = false,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final row = _row();
    return Material(
      color: Colors.transparent,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(radius ?? AppMetrics.cardRadius),
      child: Container(
        constraints: const BoxConstraints(minHeight: kTopBarInlineHeight),
        // Com faixa: a linha sobe um pouco e a faixa encaixa na sobra de
        // baixo, sob o título — a barra não cresce.
        padding: bottom == null
            ? const EdgeInsets.symmetric(horizontal: 4, vertical: 4)
            : const EdgeInsets.fromLTRB(4, 2, 4, 6),
        decoration: BoxDecoration(
          color: surface?.fill ?? appearance.navBarFill.withValues(alpha: 1),
          borderRadius: BorderRadius.circular(radius ?? AppMetrics.cardRadius),
          border: Border.all(color: surface?.border ?? appearance.navBarBorder),
        ),
        child: bottom == null
            ? row
            : bottomFull
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  row,
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: bottom!,
                  ),
                ],
              )
            : Stack(
                clipBehavior: Clip.none,
                children: [
                  row,
                  // Começa no título (voltar 36 + 8) e vai até a borda das
                  // lâmpadas.
                  Positioned(
                    left: onBack != null ? 44 : 10,
                    right: 6,
                    bottom: 2,
                    child: bottom!,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _row() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (onBack != null) ...[
          GestureDetector(
            onTap: onBack,
            behavior: HitTestBehavior.opaque,
            child: _BackGlyph(accent: chromeAccent, radius: radius),
          ),
          const SizedBox(width: 8),
        ] else if (showAvatar) ...[
          UserAvatar(
            photoUrl: photoUrl,
            name: userName,
            radius: AppMetrics.avatarSm,
            onTap: onProfileTap,
            style: portraitStyle,
          ),
          const SizedBox(width: 10),
        ] else if (showLeading) ...[
          _MenuMark(
            glyph: leadingGlyph,
            icon: leadingIcon,
            accent: chromeAccent,
          ),
          const SizedBox(width: 8),
        ] else ...[
          const SizedBox(width: 10),
        ],
        Expanded(
          child: center != null
              ? Semantics(label: title, child: center)
              : _TitleBlock(
                  title: title,
                  subtitle: subtitle,
                  personalGreeting: personalGreeting,
                  onDark: onDark,
                  onTap: onTitleTap,
                  surface: surface,
                  color: titleColor,
                ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ] else if (showTrailingAvatar) ...[
          const SizedBox(width: 8),
          UserAvatar(
            photoUrl: photoUrl,
            name: userName,
            radius: AppMetrics.avatarSm,
            style: portraitStyle,
          ),
        ] else if (onTrailingTap != null) ...[
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onTrailingTap,
            behavior: HitTestBehavior.opaque,
            child: CinematicIcon(
              glyph: trailingGlyph ?? CinematicGlyph.tune,
              size: 36,
              accent: chromeAccent,
              glowing: false,
            ),
          ),
        ],
      ],
    );
  }
}

class _BackGlyph extends StatelessWidget {
  final Color? accent;
  final double? radius;

  const _BackGlyph({this.accent, this.radius});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final accent = this.accent ?? a.chrome;
    // Chrome neutro: o selo sólido passava o aço por IconWell.vivid e o
    // voltar virava um botão azul. Neutro = véu leve + glifo na tinta.
    if (accent == a.chrome) {
      return Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: a.text.withValues(alpha: 0.06),
          borderRadius: radius == null ? null : BorderRadius.circular(radius!),
          shape: radius == null ? BoxShape.circle : BoxShape.rectangle,
          border: Border.all(color: a.text.withValues(alpha: 0.2)),
        ),
        child: CinematicIcon(
          glyph: CinematicGlyph.back,
          size: 22,
          accent: a.text,
          framed: false,
        ),
      );
    }
    return CinematicIcon(
      glyph: CinematicGlyph.back,
      size: 36,
      accent: accent,
      glowing: false,
      radius: radius,
    );
  }
}

/// Ícone da seção atual — mesmo glifo e traço do menu inferior.
class _MenuMark extends StatelessWidget {
  final CinematicGlyph glyph;
  final IconData? icon;
  final Color? accent;

  const _MenuMark({this.glyph = CinematicGlyph.spark, this.icon, this.accent});

  @override
  Widget build(BuildContext context) {
    final accent = this.accent ?? Appearance.of(context).chrome;
    const size = 36.0;
    if (icon != null) {
      return IconWell(
        size: size,
        accent: accent,
        child: Icon(icon, size: size * 0.48, color: Colors.white),
      );
    }
    return CinematicIcon(
      glyph: glyph,
      size: size,
      accent: accent,
      glowing: false,
    );
  }
}

class _TitleBlock extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool personalGreeting;
  final bool onDark;
  final VoidCallback? onTap;
  final TopBarSurface? surface;
  final Color? color;

  const _TitleBlock({
    required this.title,
    required this.subtitle,
    required this.personalGreeting,
    required this.onDark,
    this.onTap,
    this.surface,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final block = _titleColumn(a);
    if (onTap == null) return block;
    return Semantics(
      button: true,
      label: subtitle == null ? title : '$title, $subtitle',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: [
            Flexible(child: block),
            const SizedBox(width: 2),
            RotatedBox(
              quarterTurns: 1,
              child: ListChevron(
                size: 16,
                color: surface?.inkMuted ?? a.textFaint,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titleColumn(AppearanceStyle a) {
    if (personalGreeting) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (subtitle != null)
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(
                size: 11,
                color: a.textSecondary,
                weight: FontWeight.w600,
                height: 1.05,
              ).copyWith(letterSpacing: 0.3),
            ),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.display(
              size: 20,
              height: 1.05,
              color: surface?.ink ?? a.text,
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.display(
            size: 20,
            height: 1.05,
            color:
                color ??
                surface?.ink ??
                (onDark ? AppColors.textOnDark : AppColors.text),
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(
              size: 11,
              height: 1.05,
              color:
                  surface?.inkMuted ??
                  (onDark ? a.textFaint : AppColors.textMuted),
            ),
          ),
      ],
    );
  }
}
