import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../services/auto_advance_prefs.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'exercise_feedback_dialog.dart' show AutoAdvanceRing;
import 'ui_primitives.dart';

/// Folha do avanço automático: abre quando a pessoa marca "Avançar
/// sozinho" no painel de acerto. Mostra o que acontece (prévia viva do
/// botão) e deixa escolher quantos segundos a contagem dura.
Future<void> showAutoAdvanceSheet(BuildContext context) {
  return showAppSheet<void>(
    context,
    useRootNavigator: true,
    builder: (_) => const _AutoAdvanceSheet(),
  );
}

class _AutoAdvanceSheet extends StatelessWidget {
  const _AutoAdvanceSheet();

  @override
  Widget build(BuildContext context) {
    final prefs = AutoAdvancePrefs.instance;
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: prefs,
      builder: (context, _) => AppSheetPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSheetHeader(
              center: true,
              title: l10n.settingsAutoAdvance,
              subtitle: l10n.settingsAutoAdvanceOn(prefs.seconds),
            ),
            const SizedBox(height: AppSpace.lg),
            _AutoAdvancePreview(enabled: true, seconds: prefs.seconds),
            const SizedBox(height: AppSpace.lg),
            SectionLabel(
              l10n.settingsAutoAdvanceTimeLabel,
              color: Appearance.of(context).textFaint,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.sm),
            Semantics(
              container: true,
              label: l10n.settingsAutoAdvanceTimeLabel,
              child: Row(
                children: [
                  for (final (i, s) in AutoAdvancePrefs.choices.indexed) ...[
                    if (i > 0) const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: prefs.seconds == s,
                        inMutuallyExclusiveGroup: true,
                        child: AppSelectChip(
                          label: l10n.settingsAutoAdvanceSeconds(s),
                          selected: prefs.seconds == s,
                          fill: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 12,
                          ),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(AppRadii.md),
                          ),
                          fontWeight: FontWeight.w700,
                          onTap: () {
                            if (prefs.seconds == s) return;
                            ActHaptics.tap();
                            prefs.setSeconds(s);
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            CopperCta(
              label: l10n.commonContinue,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Prévia viva do fim de um acerto: o mesmo botão Continuar da cena. Ligado,
/// o fundo enche e o anel conta os segundos escolhidos, em loop; desligado,
/// o botão fica parado com a seta, esperando o toque.
class _AutoAdvancePreview extends StatefulWidget {
  final bool enabled;
  final int seconds;

  const _AutoAdvancePreview({required this.enabled, required this.seconds});

  @override
  State<_AutoAdvancePreview> createState() => _AutoAdvancePreviewState();
}

class _AutoAdvancePreviewState extends State<_AutoAdvancePreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.seconds),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_AutoAdvancePreview old) {
    super.didUpdateWidget(old);
    if (old.seconds != widget.seconds) {
      _c.duration = Duration(seconds: widget.seconds);
    }
    if (old.seconds != widget.seconds || old.enabled != widget.enabled) {
      _c.value = 0;
      _sync();
    }
  }

  void _sync() {
    final still = MediaQuery.disableAnimationsOf(context);
    if (widget.enabled && !still) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: a.insetFill,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(color: a.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const CinematicIcon(
                  glyph: CinematicGlyph.check,
                  size: 16,
                  accent: AppRoles.success,
                  framed: false,
                ),
                const SizedBox(width: 6),
                Text(
                  context.l10n.settingsAutoAdvancePreview,
                  style: AppTypography.label(
                    size: 11,
                    letterSpacing: 1.1,
                    color: a.textFaint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    CopperCta(
                      label: context.l10n.commonContinue,
                      decorative: true,
                      dense: true,
                      showGlow: false,
                      showArrow: false,
                      trailing: widget.enabled ? null : CinematicGlyph.forward,
                      progress: widget.enabled ? _c.value : null,
                    ),
                    if (widget.enabled)
                      Positioned(
                        right: 10,
                        child: Transform.scale(
                          scale: 0.85,
                          child: AutoAdvanceRing(
                            progress: _c.value,
                            total: Duration(seconds: widget.seconds),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
