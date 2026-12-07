import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../services/tts_service.dart';
import '../widgets/cinematic_icon.dart';
import '../utils/appearance.dart';
import '../widgets/ui_primitives.dart';

/// Ouvir passagem + insight (~90 s). Mesmo TTS da aba Bíblia.
class MissionListenButton extends StatelessWidget {
  final String? verse;
  final String? insight;
  final Color accent;

  const MissionListenButton({
    super.key,
    this.verse,
    this.insight,
    required this.accent,
  });

  static String script({
    String? verse,
    String? insight,
    required AppLocalizations l10n,
  }) {
    final passage = (verse ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
    final hoje = (insight ?? '').trim();
    final parts = <String>[
      if (passage.isNotEmpty) passage,
      if (hoje.isNotEmpty) l10n.seasonTodayInsight(hoje),
    ];
    return parts.join('. ');
  }

  /// Toca ou para a leitura (o botão e o guia do Anan usam o mesmo).
  static void toggle(AppLocalizations l10n, {String? verse, String? insight}) {
    if (TtsService.instance.isSpeaking) {
      TtsService.instance.stop();
      return;
    }
    // Versículo do palco (JFAAL) em voz PT; insight na língua do app —
    // cada parte com a sua voz.
    final passage = (verse ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
    final hoje = (insight ?? '').trim();
    TtsService.instance.speakSequence(
      [
        if (passage.isNotEmpty) passage,
        if (hoje.isNotEmpty) l10n.seasonTodayInsight(hoje),
      ],
      languages: [
        if (passage.isNotEmpty) 'pt',
        if (hoje.isNotEmpty) l10n.localeName,
      ],
      key: 'mission',
    );
  }

  bool _hasText(AppLocalizations l10n) =>
      script(verse: verse, insight: insight, l10n: l10n).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!_hasText(l10n)) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: TtsService.instance,
      builder: (context, _) {
        final speaking = TtsService.instance.isSpeaking;
        return GhostCta(
          label: speaking
              ? context.l10n.lessonListenStop
              : context.l10n.lessonListen,
          leading: speaking ? CinematicGlyph.stop : CinematicGlyph.echo,
          expanded: true,
          // Tinted in the mode color so the intro page is not grey.
          // Neutral, opaque (a translucent fill lets the lip show through),
          // with the same hard bottom edge as the Começar button.
          fill: Color.alphaBlend(
            Appearance.of(context).text.withValues(alpha: 0.07),
            Appearance.of(context).stageFill,
          ),
          // Edge = lighter grey so it reads on the dark page (the fill's
          // own darker tone would vanish there). No outline, like Começar.
          lipColor: Color.alphaBlend(
            Appearance.of(context).text.withValues(alpha: 0.35),
            Appearance.of(context).stageFill,
          ),
          borderColor: Colors.transparent,
          onTap: () => toggle(l10n, verse: verse, insight: insight),
        );
      },
    );
  }
}
