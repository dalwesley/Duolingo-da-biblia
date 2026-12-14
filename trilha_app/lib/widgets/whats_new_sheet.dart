import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_language.dart';
import '../services/progress_service.dart';
import '../services/remote_config_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/layout_utils.dart';
import 'anan_speech.dart';
import 'home_brand_backdrop.dart';
import 'immersive_background.dart';
import 'cinematic_icon.dart';
import 'cloud_mascot.dart';
import 'ui_primitives.dart';

/// Novidades da versão: uma tela inteira, uma vez, na primeira abertura depois de
/// atualizar. Quem acabou de instalar não vê (não há "novo" para essa
/// pessoa). A cada versão com novidades, troque [_release] e [_items].
class WhatsNew {
  WhatsNew._();

  static const _release = '1.1.1';
  static const _key = 'whats_new_seen';

  /// Folha anterior. Quem não a viu (veio de 1.0.50 ou antes, ou a 1.1.0
  /// nem chegou à loja) recebe as novidades dela depois das desta versão.
  static const _previous = '1.1.0';

  // Cada item: ícone, cor (ícone e cartão), título curto e uma linha.
  // Recompensa em passos sempre no título ou na linha.
  // Recurso atrás de flag só entra com a flag ligada (não anunciar o que a
  // pessoa não consegue abrir).
  static List<(CinematicGlyph, Color, String, String)> _items(
    AppLocalizations l, {
    required bool withPrevious,
    required RemoteConfigService rc,
  }) => [
    // 1.1.1
    (
      CinematicGlyph.book,
      AppRoles.navBible,
      l.whatsNew111PlansTitle,
      l.whatsNew111PlansBody,
    ),
    (
      CinematicGlyph.lamp,
      AppRoles.lamp,
      l.whatsNew111LampsTitle,
      l.whatsNew111LampsBody,
    ),
    if (withPrevious) ...[
      // 1.1.0: o que dá passos, nome do recurso no título.
      if (rc.fornalhaEnabled)
        (
          CinematicGlyph.flame,
          AppRoles.streak,
          l.whatsNew110FornalhaTitle,
          l.whatsNew110FornalhaBody,
        ),
      if (rc.fornalhaEnabled && rc.challengeEnabled)
        (
          CinematicGlyph.target,
          AppRoles.duel,
          l.whatsNew110DuelTitle,
          l.whatsNew110DuelBody,
        ),
      (
        CinematicGlyph.gem,
        AppRoles.comprehension,
        l.whatsNew110ScenesTitle,
        l.whatsNew110ScenesBody,
      ),
      if (rc.companionEnabled)
        (
          CinematicGlyph.heart,
          AppRoles.heart,
          l.whatsNew110CompanionTitle,
          l.whatsNew110CompanionBody,
        ),
      (
        CinematicGlyph.share,
        AppRoles.reward,
        l.whatsNew110InviteTitle,
        l.whatsNew110InviteBody,
      ),
      (
        CinematicGlyph.mountain,
        AppRoles.navTrails,
        l.whatsNew110JourneyTitle,
        l.whatsNew110JourneyBody,
      ),
      (
        CinematicGlyph.bookmark,
        AppRoles.success,
        l.whatsNew110SavedTitle,
        l.whatsNew110SavedBody,
      ),
      (
        CinematicGlyph.scroll,
        AppRoles.interpretation,
        l.whatsNew110OriginalTitle,
        l.whatsNew110OriginalBody,
      ),
    ],
  ];

  /// Laboratório: abre a folha agora, sem mexer na marca.
  /// Mostra também as da versão anterior.
  static Future<void> preview(BuildContext context) =>
      _open(context, withPrevious: true);

  static Future<void> _open(
    BuildContext context, {
    required bool withPrevious,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _WhatsNewScreen(withPrevious: withPrevious),
    ),
  );

  /// Laboratório: apaga a marca (a folha volta na próxima abertura).
  static Future<void> reset() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {}
  }

  /// Mostra se esta versão ainda não foi vista por quem já caminhava.
  static Future<void> maybeShow(BuildContext context) async {
    final SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      return;
    }
    final seen = prefs.getString(_key);
    if (seen == _release) return;
    if (!context.mounted) return;
    // O progresso local precisa estar lido para saber se a pessoa já
    // caminhava (senão quem atualiza passaria por quem acabou de instalar).
    final progress = context.read<ProgressService>();
    if (!progress.isLoaded) {
      final ready = Completer<void>();
      void once() {
        if (progress.isLoaded && !ready.isCompleted) ready.complete();
      }

      progress.addListener(once);
      await ready.future.timeout(const Duration(seconds: 10), onTimeout: () {});
      progress.removeListener(once);
      if (!progress.isLoaded || !context.mounted) return;
    }
    // Sem marca: vem de uma versão sem esta folha (mostra a quem já fez
    // alguma cena) ou acabou de instalar (só anota).
    final walked = progress.completedMissions.isNotEmpty;
    await prefs.setString(_key, _release);
    if (seen == null && !walked) return;
    if (!context.mounted) return;
    await _open(context, withPrevious: seen != _previous);
  }
}

class _WhatsNewScreen extends StatelessWidget {
  final bool withPrevious;

  const _WhatsNewScreen({required this.withPrevious});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mode = context.watch<ProgressService>().settings.appearanceMode;
    final a = AppearanceStyle.resolve(mode);
    final top = MediaQuery.viewPaddingOf(context).top;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    final items = WhatsNew._items(
      l10n,
      withPrevious: withPrevious,
      rc: context.watch<RemoteConfigService>(),
    );

    // A tela inteira rola: Anan, novidades e o botão no fim.
    return ImmersiveScaffold(
      mode: mode,
      style: a,
      frameBody: false,
      background: Stack(
        fit: StackFit.expand,
        children: [
          AmbientAtmosphere(phase: a.phase),
          HomeBrandBackdrop(style: a),
        ],
      ),
      body: ContentFrame(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.screen,
            top + AppSpace.lg,
            AppSpace.screen,
            AppSpace.xl + bottom,
          ),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: AppCloseButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: l10n.commonContinue,
              ),
            ),
            AnanSpeech(
              face: CloudFace.feliz,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.whatsNewEyebrow.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: AppTypography.body(
                      size: 12,
                      weight: FontWeight.w800,
                      color: AnanSpeechBubble.mark,
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    l10n.whatsNewTitle,
                    textAlign: TextAlign.center,
                    style: AppTypography.display(
                      size: 28,
                      color: AnanSpeechBubble.ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            for (var i = 0; i < items.length; i++)
              _WhatsNewRow(
                glyph: items[i].$1,
                tone: items[i].$2,
                title: items[i].$3,
                text: items[i].$4,
                textColor: a.text,
                fill: a.cardFill,
              ),
            const SizedBox(height: AppSpace.lg),
            CopperCta(
              label: l10n.commonContinue,
              expanded: true,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _WhatsNewRow extends StatelessWidget {
  final CinematicGlyph glyph;
  final String title;
  final String text;
  final Color tone;
  final Color textColor;
  final Color fill;

  const _WhatsNewRow({
    required this.glyph,
    required this.title,
    required this.text,
    required this.tone,
    required this.textColor,
    required this.fill,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.sm,
          AppSpace.sm,
          AppSpace.md,
          AppSpace.sm,
        ),
        decoration: BoxDecoration(
          // Base opaca do card + véu da cor: o fundo não vaza por trás.
          color: Color.alphaBlend(
            tone.withValues(alpha: 0.14),
            fill.withValues(alpha: 1),
          ),
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: tone.withValues(alpha: 0.40)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CinematicIcon(
              glyph: glyph,
              size: AppMetrics.leadingIcon,
              accent: tone,
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.body(
                      size: 15,
                      weight: FontWeight.w800,
                      height: 1.25,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    text,
                    style: AppTypography.body(
                      size: 13.5,
                      height: 1.35,
                      color: textColor.withValues(alpha: 0.82),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
