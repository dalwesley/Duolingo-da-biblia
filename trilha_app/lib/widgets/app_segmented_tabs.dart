import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'cinematic_icon.dart';
import 'ui_primitives.dart';

/// Uma opção do [AppSegmentedTabs].
///
/// [mark] = leading próprio (ex.: bandeira de idioma); senão [glyph].
/// [alert] acende um ponto na aba quando ela não está ativa.
typedef AppSegmentTab = ({
  String label,
  CinematicGlyph? glyph,
  Widget? mark,
  bool alert,
});

/// O controle segmentado do app: trilho arredondado com 2 a 4 opções e
/// uma pílula na ativa. Use em qualquer tela (Juntos, Bíblia, Ajustes,
/// folhas de estudo…) em vez de montar um à mão.
///
/// [accent] = cromático do bloco (`place` no topo das abas, `presence`
/// social, `reward` disputa). Sem valor: neutro do tema.
/// [index] negativo deixa todas apagadas.
///
/// Quando os nomes não cabem lado a lado e todas as opções têm ícone, o
/// controle fica compacto sozinho: a ativa cresce com o nome, as outras
/// ficam só no ícone. [compact] força um dos dois jeitos.
///
/// No topo de uma aba (Juntos, Bíblia, Ajustes) use [AppSegmentedTabs.bar]:
/// tinta do lugar e trilho na cor da barra, igual em todas.
class AppSegmentedTabs extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  final List<AppSegmentTab> items;

  /// Cromático do bloco. Sem valor: neutro do tema (chrome no escuro,
  /// azul de seleção no papel).
  final Color? accent;

  /// Fundo do trilho. Sem valor, o poço translúcido
  /// ([AppearanceStyle.insetFill]) — bom dentro de cards e folhas. No topo
  /// de uma aba, sobre a arte, use [AppearanceStyle.cardFill] (a cor da
  /// barra): o desenho não atravessa o texto.
  final Color? fill;

  /// `null` (padrão) decide pelo espaço; `true`/`false` força.
  final bool? compact;

  /// Barra do topo de uma aba: [accent] = lugar, [fill] = cor da barra.
  final bool bar;

  const AppSegmentedTabs({
    super.key,
    required this.index,
    required this.onChanged,
    required this.items,
    this.accent,
    this.fill,
    this.compact,
  }) : bar = false,
       assert(
         items.length >= 2 && items.length <= 4,
         'AppSegmentedTabs leva de 2 a 4 opções.',
       );

  /// Barra de abas no topo de uma tela, logo abaixo do título.
  const AppSegmentedTabs.bar({
    super.key,
    required this.index,
    required this.onChanged,
    required this.items,
    this.compact,
  }) : bar = true,
       accent = null,
       fill = null,
       assert(
         items.length >= 2 && items.length <= 4,
         'AppSegmentedTabs leva de 2 a 4 opções.',
       );

  static const double _height = 52;
  static const double _inset = 4;

  /// Largura de uma aba só com ícone no modo compacto.
  static const double _iconSlot = 52;

  /// Folga lateral de cada aba (4 de cada lado).
  static const double _tabPad = 8;
  static const double _iconGap = 5;

  static TextStyle _labelStyle(bool selected, Color color) =>
      AppTypography.label(
        size: 13,
        letterSpacing: 0.2,
        weight: selected ? FontWeight.w900 : FontWeight.w700,
        color: color,
      );

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final raw = accent ?? (bar ? a.place : (a.onDark ? a.chrome : a.selected));
    final track = fill ?? (bar ? a.cardFill : null);
    // No escuro, tons pastel apagam a aba ativa: sobe a saturação.
    final tone = a.onDark ? _vivid(raw) : raw;
    return Container(
      height: _height,
      padding: const EdgeInsets.all(_inset),
      decoration: BoxDecoration(
        color: track ?? a.insetFill,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        // No escuro a borda do poço (6%) some sobre a arte: o trilho
        // precisa de contorno para a aba inativa parecer tocável.
        border: Border.all(
          color: track != null
              ? a.cardBorder
              : a.onDark
              ? AppColors.textOnDark.withValues(alpha: 0.12)
              : a.insetBorder,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final n = items.length;
          final selected = index >= 0 && index < n;
          if (_useCompact(context, c.maxWidth)) {
            return _compactRow(context, a, c.maxWidth, tone, selected);
          }
          final slot = c.maxWidth / n;
          return Stack(
            children: [
              if (selected)
                AnimatedPositioned(
                  duration: AppMotion.gentle,
                  curve: AppMotion.settle,
                  left: slot * index,
                  top: 0,
                  bottom: 0,
                  width: slot,
                  child: Container(decoration: _pill(a, tone)),
                ),
              Row(
                children: [
                  for (var i = 0; i < n; i++)
                    Expanded(child: _tab(context.l10n, a, i, items[i], tone)),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  /// Compacto só quando todas têm ícone (senão a aba apagada ficaria
  /// vazia) e algum nome não cabe na sua fatia igual do trilho.
  bool _useCompact(BuildContext context, double width) {
    final everyHasIcon = items.every((t) => t.glyph != null || t.mark != null);
    if (!everyHasIcon) return false;
    if (compact != null) return compact!;
    final slot = width / items.length;
    final scaler = MediaQuery.textScalerOf(context);
    final style = _labelStyle(true, Colors.black);
    for (final t in items) {
      final text = TextPainter(
        text: TextSpan(text: t.label, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final need = text.width + AppMetrics.iconSm + _iconGap + _tabPad;
      text.dispose();
      if (need > slot) return true;
    }
    return false;
  }

  static Color _vivid(Color c) {
    final hsl = HSLColor.fromColor(c);
    if (hsl.saturation < 0.08) return c;
    return hsl
        .withSaturation(hsl.saturation.clamp(0.75, 1.0))
        .withLightness(hsl.lightness.clamp(0.58, 0.7))
        .toColor();
  }

  BoxDecoration _pill(AppearanceStyle a, Color tone) => BoxDecoration(
    color: Color.lerp(a.cardFill, tone, 0.20)!,
    borderRadius: BorderRadius.circular(AppRadii.md),
    border: Border.all(color: tone, width: 1.5),
    // Sem halo colorido: só a sombra curta que descola a aba do trilho.
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.22),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );

  Widget _compactRow(
    BuildContext context,
    AppearanceStyle a,
    double width,
    Color tone,
    bool selected,
  ) {
    final n = items.length;
    final active = selected ? index : -1;
    final icon = math.min(_iconSlot, width / n);
    final wide = selected ? width - icon * (n - 1) : icon;
    final l10n = context.l10n;
    return Stack(
      children: [
        if (selected)
          AnimatedPositioned(
            duration: AppMotion.gentle,
            curve: AppMotion.settle,
            left: icon * active,
            top: 0,
            bottom: 0,
            width: wide,
            child: Container(decoration: _pill(a, tone)),
          ),
        Row(
          children: [
            for (var i = 0; i < n; i++)
              AnimatedContainer(
                duration: AppMotion.gentle,
                curve: AppMotion.settle,
                width: i == active ? wide : icon,
                child: _tab(l10n, a, i, items[i], tone, showLabel: i == active),
              ),
          ],
        ),
      ],
    );
  }

  Widget _tab(
    AppLocalizations l10n,
    AppearanceStyle a,
    int i,
    AppSegmentTab item,
    Color tone, {
    bool showLabel = true,
  }) {
    final selected = i == index;
    // Ativo = tinta do accent; idle = texto de apoio do tema. O ícone
    // inativo (50% no escuro) sumia sobre a arte e o rótulo não lia.
    final ink = selected ? tone : a.textSecondary;
    final leading =
        item.mark ??
        (item.glyph != null
            ? CinematicIcon(
                glyph: item.glyph!,
                size: AppMetrics.iconSm,
                accent: ink,
                framed: false,
              )
            : null);
    return Semantics(
      button: true,
      selected: selected,
      label: item.alert ? l10n.juntosChromeTabAlert(item.label) : item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(i),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: _tabPad / 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        leading,
                        if (item.alert && !selected)
                          Positioned(
                            right: -3,
                            top: -2,
                            child: AlertDot(size: 8, ring: a.insetFill),
                          ),
                      ],
                    ),
                    if (showLabel) const SizedBox(width: _iconGap),
                  ],
                  if (showLabel || leading == null)
                    AnimatedDefaultTextStyle(
                      duration: AppMotion.quick,
                      style: _labelStyle(selected, ink),
                      child: Text(item.label),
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
