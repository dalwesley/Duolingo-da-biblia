import 'package:flutter/material.dart';

/// Texto longo no palco da entrada da cena começa pelos primeiros
/// versículos; o trecho inteiro abre pelo selo da referência no topo do
/// palco, como em todo palco (sem botão próprio aqui). Um bloco de 800
/// caracteres em letra de leitura grande, logo de cara, assustava quem
/// acabou de chegar. As perguntas trazem o próprio trecho, então nada se
/// perde se a pessoa começar sem abrir.
class StageLeadText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const StageLeadText({super.key, required this.text, required this.style});

  /// A partir daqui o palco abre só com o começo.
  static const longAt = 420;

  /// O começo: frases inteiras até perto de [target] caracteres (no mínimo
  /// [min]); sem fim de frase no caminho, corta na palavra. Nulo quando o
  /// texto é curto e cabe inteiro.
  static String? leadOf(String text, {int target = 240, int min = 110}) {
    final t = text.trim();
    if (t.length <= longAt) return null;
    // Fim de frase primeiro; só sem ele, ponto e vírgula ou dois-pontos.
    int? cutAt(RegExp ends) {
      int? cut;
      for (final m in ends.allMatches(t)) {
        final at = m.end;
        if (at < min) continue;
        if (at > target + 80) break;
        cut = at;
        if (at >= target) break;
      }
      return cut;
    }

    var cut = cutAt(RegExp(r'[.!?](?=\s)')) ?? cutAt(RegExp(r'[;:](?=\s)'));
    if (cut == null) {
      final space = t.lastIndexOf(' ', target);
      cut = space > min ? space : target;
    }
    var lead = t.substring(0, cut).trim();
    // Termina em dois-pontos ou ponto e vírgula: reticências no lugar.
    lead = lead.replaceFirst(RegExp(r'[;:,]$'), '');
    return lead.endsWith('.') || lead.endsWith('?') || lead.endsWith('!')
        ? '$lead …'
        : '$lead…';
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      leadOf(text) ?? text,
      textAlign: TextAlign.center,
      style: style,
    );
  }
}
