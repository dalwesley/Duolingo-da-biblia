import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'cinematic_icon.dart';
import 'ui_primitives.dart';

/// Etiqueta do topo do palco (versículo, Ouvir, lupa): o mesmo formato em
/// todo gesto e na abertura da cena. A cor vive no ícone, num véu no fundo
/// e na borda; o texto puxa um pouco dela.
class StageTag extends StatelessWidget {
  /// Ícone já pintado na cor da etiqueta.
  final Widget icon;

  /// Sem texto: só o ícone, num quadrado do mesmo respiro.
  final String? label;

  /// Cor do véu e da borda (a mesma do ícone).
  final Color color;

  /// Aceso: em uso (lendo em voz alta) ou chamando atenção (lupa).
  final bool lit;

  final VoidCallback? onTap;
  final String? semanticLabel;

  const StageTag({
    super.key,
    required this.icon,
    required this.color,
    this.label,
    this.lit = false,
    this.onTap,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final text = (label ?? '').trim();
    final tag = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: text.isEmpty
          ? const EdgeInsets.all(6)
          : const EdgeInsets.fromLTRB(10, 6, 12, 6),
      decoration: BoxDecoration(
        // Fundo firme: a etiqueta lê sobre a pintura do palco.
        color: Color.alphaBlend(
          color.withValues(alpha: lit ? 0.2 : 0.12),
          Appearance.of(context).stageFill.withValues(alpha: 0.92),
        ),
        borderRadius: BorderRadius.circular(AppRadii.scene),
        border: Border.all(color: color.withValues(alpha: lit ? 0.75 : 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(dimension: 15, child: Center(child: icon)),
          if (text.isNotEmpty) ...[
            const SizedBox(width: 6),
            Flexible(
              child: SectionLabel(
                text,
                // Texto puxa a cor sem virar roxo chapado.
                color: Color.lerp(Appearance.of(context).text, color, 0.4),
                size: 12,
                maxLines: 1,
              ),
            ),
          ],
        ],
      ),
    );
    final tap = onTap;
    if (tap == null) return tag;
    return Semantics(
      button: true,
      label: semanticLabel ?? text,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: tap,
        behavior: HitTestBehavior.opaque,
        child: tag,
      ),
    );
  }
}

/// Etiqueta do versículo no topo do palco: roxo da Bíblia, referência em
/// caixa alta. Com [onTap], ícone de "abrir" e o toque abre o trecho em
/// corpo de leitura; sem toque (dentro da própria folha), o livro.
/// Sem [reference], só o ícone de abrir, no mesmo formato.
class VerseTag extends StatelessWidget {
  final String? reference;
  final VoidCallback? onTap;

  const VerseTag({super.key, this.reference, this.onTap});

  @override
  Widget build(BuildContext context) {
    final ref = (reference ?? '').trim();
    if (ref.isEmpty && onTap == null) return const SizedBox.shrink();
    final ink = Appearance.of(context).ink(AppRoles.navBible);
    return StageTag(
      icon: onTap == null
          ? Icon(Icons.menu_book_rounded, size: 15, color: ink)
          : Icon(Icons.open_in_full_rounded, size: 13, color: ink),
      label: ref.isEmpty ? null : ref,
      color: ink,
      onTap: onTap,
      semanticLabel: ref.isEmpty ? context.l10n.exerciseZoomStage : ref,
    );
  }
}

/// Ouvir no topo do palco: lê [parts] em voz; toque de novo para. Mesma
/// etiqueta do versículo, em azul; acesa enquanto lê.
class ListenTag extends StatelessWidget {
  final List<String> parts;

  /// Só o ícone (palco estreito: a referência ao lado precisa do espaço).
  final bool compact;

  const ListenTag({super.key, required this.parts, this.compact = false});

  /// Chave da leitura do palco no [TtsService] (para parar ao sair).
  static const ttsKey = 'stage';

  void _toggle() {
    ActHaptics.tap();
    final tts = TtsService.instance;
    if (tts.isSpeaking) {
      tts.stop();
      return;
    }
    tts.speakSequence(parts, key: ttsKey);
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    // Azul firme: o glow clareado lia verde sobre o palco do modo.
    final accent = a.onDark ? AppColors.primaryLight : a.ink(AppColors.primary);
    return ListenableBuilder(
      listenable: TtsService.instance,
      builder: (context, _) {
        final speaking =
            TtsService.instance.sequenceKey == ttsKey &&
            TtsService.instance.isSpeaking;
        return StageTag(
          icon: CinematicIcon(
            glyph: speaking ? CinematicGlyph.stop : CinematicGlyph.echo,
            size: 15,
            accent: accent,
            framed: false,
          ),
          label: compact
              ? null
              : speaking
              ? context.l10n.lessonListenStop
              : context.l10n.stageListenShort,
          color: accent,
          lit: speaking,
          onTap: _toggle,
          semanticLabel: speaking
              ? context.l10n.lessonListenStop
              : context.l10n.lessonListen,
        );
      },
    );
  }
}
