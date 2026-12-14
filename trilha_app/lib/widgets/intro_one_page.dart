import 'package:flutter/material.dart';

/// Corpo das apresentações em tela cheia (Fornalha, Juntos): tudo numa
/// página só, sem rolar e sem rodapé fixo. O "Não mostrar de novo" e o botão
/// vêm no fim do próprio conteúdo.
///
/// Sobrou altura: os [Spacer]s de [children] dividem a sobra. Faltou: a
/// página inteira encolhe junto até caber (nada fica cortado nem escondido
/// atrás de rolagem).
class IntroOnePage extends StatelessWidget {
  const IntroOnePage({
    super.key,
    required this.padding,
    required this.children,
  });

  final EdgeInsets padding;

  /// Recebe `compact` (tela baixa): mascote e título menores, rótulos extras
  /// fora.
  final List<Widget> Function(BuildContext context, bool compact) children;

  /// Abaixo disto (altura do corpo inteiro, botão incluído) a versão enxuta
  /// entra antes de precisar encolher.
  static const compactBelow = 740.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final compact = box.maxHeight < compactBelow;
        final width = (box.maxWidth - padding.horizontal).clamp(
          0.0,
          double.infinity,
        );
        final height = (box.maxHeight - padding.vertical).clamp(
          0.0,
          double.infinity,
        );
        return Padding(
          padding: padding,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: width,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: height),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children(context, compact),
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
