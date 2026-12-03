import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'cinematic_icon.dart';
import 'ui_primitives.dart';

/// Campo "Buscar pelo nome" das listas de pessoas (convite de grupo,
/// desafio). A lista inicial mostra só parte da Caravana; buscar alcança
/// todo mundo.
class PeopleSearchField extends StatelessWidget {
  const PeopleSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.searching = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// Carregando a Caravana inteira: um spinner no lugar do "limpar".
  final bool searching;

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final hasText = controller.text.trim().isNotEmpty;
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      textCapitalization: TextCapitalization.words,
      style: AppTypography.body(size: 14, color: a.text),
      onChanged: onChanged,
      decoration: InputDecoration(
        isDense: true,
        hintText: context.l10n.groupCallSearchHint,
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
        suffixIcon: searching && hasText
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : hasText
            ? IconButton(
                tooltip: context.l10n.commonClose,
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
                icon: CinematicIcon(
                  glyph: CinematicGlyph.close,
                  size: AppMetrics.iconSm,
                  accent: a.textFaint,
                  framed: false,
                ),
              )
            : null,
      ),
    );
  }
}
