import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../screens/month_close_screen.dart';
import '../services/month_close_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'cinematic_icon.dart';
import 'immersive_background.dart';
import 'ui_primitives.dart';

/// Topo da aba Caravana do dia 2 ao 15: o mês anterior fechou. Toque abre
/// o resumo em stories (dá para rever quantas vezes quiser).
class MonthCloseCard extends StatefulWidget {
  const MonthCloseCard({super.key});

  @override
  State<MonthCloseCard> createState() => _MonthCloseCardState();
}

class _MonthCloseCardState extends State<MonthCloseCard> {
  MonthClose? _close;

  @override
  void initState() {
    super.initState();
    final month = MonthCloseService.monthToShow();
    if (month == null) return;
    MonthCloseService.instance.fetch(month).then((close) {
      if (!mounted || close == null || close.isEmpty) return;
      setState(() => _close = close);
    });
  }

  @override
  Widget build(BuildContext context) {
    final close = _close;
    if (close == null) return const SizedBox.shrink();
    final a = Appearance.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: GlassCard(
        padding: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
          onTap: () {
            ActHaptics.tap();
            openMonthClose(context, close);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.md,
            ),
            child: Row(
              children: [
                CinematicIcon(
                  glyph: CinematicGlyph.podium,
                  size: AppMetrics.iconSm,
                  accent: AppRoles.reward,
                  framed: false,
                ),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Text(
                    l10n.monthCloseSheetTitle(
                      monthCloseName(context, close.month),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      size: 14,
                      weight: FontWeight.w700,
                      color: a.text,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                Text(
                  l10n.monthCloseCardCta.toUpperCase(),
                  style: AppTypography.body(
                    size: 11,
                    weight: FontWeight.w800,
                    color: AppRoles.reward,
                  ),
                ),
                const SizedBox(width: 2),
                ListChevron(color: a.textFaint, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
