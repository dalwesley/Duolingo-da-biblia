import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../services/intro_prefs.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';

/// "Não mostrar de novo", acima do botão das apresentações em tela cheia.
/// Grava na hora (a Fornalha sai pelo fogo, sem passar por um "fechar"),
/// e lembra que Ajustes liga e desliga todas.
class IntroDismissCheck extends StatefulWidget {
  const IntroDismissCheck({
    super.key,
    required this.intro,
    required this.accent,
  });

  final AppIntro intro;
  final Color accent;

  @override
  State<IntroDismissCheck> createState() => _IntroDismissCheckState();
}

class _IntroDismissCheckState extends State<IntroDismissCheck> {
  bool _on = false;

  @override
  void initState() {
    super.initState();
    IntroPrefs.dismissed(widget.intro).then((v) {
      if (mounted && v != _on) setState(() => _on = v);
    });
  }

  void _toggle() {
    ActHaptics.tap();
    setState(() => _on = !_on);
    IntroPrefs.setDismissed(widget.intro, _on);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = Appearance.of(context);
    final accent = widget.accent;
    return Semantics(
      checked: _on,
      button: true,
      label: l10n.introDontShowAgain,
      hint: l10n.introSettingsHint,
      excludeSemantics: true,
      child: InkWell(
        onTap: _toggle,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: AppMotion.quick,
                      curve: AppMotion.enter,
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: _on ? accent : Colors.transparent,
                        border: Border.all(
                          color: _on
                              ? accent
                              : ink.textSecondary.withValues(alpha: 0.7),
                          width: 1.6,
                        ),
                      ),
                      child: AnimatedOpacity(
                        duration: AppMotion.quick,
                        opacity: _on ? 1 : 0,
                        child: const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Color(0xFF0B1118),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      l10n.introDontShowAgain,
                      style: AppTypography.body(
                        size: 14,
                        weight: FontWeight.w700,
                        color: ink.text,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.introSettingsHint,
                  textAlign: TextAlign.center,
                  style: AppTypography.body(size: 12, color: ink.textFaint),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
