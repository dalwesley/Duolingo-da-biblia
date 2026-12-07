import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Selo da sigla de um livro bíblico: peça cheia na cor do gênero, com brilho
/// em cima, degrau escuro embaixo e luz quando o livro já tem leitura.
/// Padrão único para toda lista de livros (Bíblia, perfil, planos).
class BookSeal extends StatelessWidget {
  final String abbrev;
  final Color tone;
  final bool lit;
  final double width;
  final double height;

  const BookSeal({
    super.key,
    required this.abbrev,
    required this.tone,
    this.lit = false,
    this.width = 42,
    this.height = 30,
  });

  @override
  Widget build(BuildContext context) {
    final label = abbrev.toUpperCase();
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(tone, Colors.white, 0.18)!,
            Color.lerp(tone, Colors.black, 0.22)!,
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border(
          bottom: BorderSide(
            color: Color.lerp(tone, Colors.black, 0.45)!,
            width: 3,
          ),
        ),
        boxShadow: lit
            ? [BoxShadow(color: tone.withValues(alpha: 0.45), blurRadius: 10)]
            : null,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.clip,
        style: AppTypography.label(
          size: label.length > 3 ? 10 : 11,
          letterSpacing: 0.4,
          color: const Color(0xFF1E1A14),
        ),
      ),
    );
  }
}
