import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_language.dart';
import '../screens/paywall_screen.dart';
import '../services/analytics_service.dart';
import '../screens/plus_promo_notice_screen.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/plus_offers.dart';
import 'act_feel.dart';
import 'app_sheet.dart';
import 'cloud_mascot.dart';
import 'confetti_overlay.dart';
import 'plus_perks.dart';
import 'cinematic_icon.dart';
import 'ui_primitives.dart';
import '../utils/app_glyphs.dart';

const _prefsShown = 'plusOffersShown';
const _prefsLastWeek = 'plusOfferLastWeek';

/// Ofertas já vistas e a semana da última, neste aparelho.
Future<({Set<String> shown, String? lastWeek})> loadPlusOfferState() async {
  final prefs = await SharedPreferences.getInstance();
  return (
    shown: (prefs.getStringList(_prefsShown) ?? const <String>[]).toSet(),
    lastWeek: prefs.getString(_prefsLastWeek),
  );
}

/// Laboratório: esquece as ofertas vistas neste aparelho.
Future<void> resetPlusOfferState() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_prefsShown);
  await prefs.remove(_prefsLastWeek);
}

Future<void> _markShown(PlusOfferKind kind, String week) async {
  final prefs = await SharedPreferences.getInstance();
  final shown = (prefs.getStringList(_prefsShown) ?? const <String>[]).toSet()
    ..add(kind.name);
  await prefs.setStringList(_prefsShown, shown.toList());
  await prefs.setString(_prefsLastWeek, week);
}

/// Folha de oferta do Peregrino+. Grava como vista ao abrir.
Future<void> showPlusOfferSheet(
  BuildContext context, {
  required PlusOfferKind kind,
  required String week,
  DateTime? promoUntil,
}) async {
  await _markShown(kind, week);
  AnalyticsService.instance.logOfferSheet(kind: kind.source, action: 'view');
  if (!context.mounted) return;
  // Fim da promoção: aviso grande, em tela inteira.
  if (kind == PlusOfferKind.promoEnded ||
      kind == PlusOfferKind.promoEndingSoon) {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PlusPromoNoticeScreen(
          kind: kind,
          promoUntil: promoUntil ?? DateTime.now(),
        ),
      ),
    );
    return;
  }
  ActHaptics.confirm();
  await showAppSheet<void>(
    context,
    builder: (_) => _PlusOfferSheet(kind: kind),
  );
}

/// Oferta das 7 cenas e convite de retorno: comemoração + Peregrino+.
class _PlusOfferSheet extends StatelessWidget {
  final PlusOfferKind kind;

  const _PlusOfferSheet({required this.kind});

  bool get _winback =>
      kind == PlusOfferKind.winbackEarly || kind == PlusOfferKind.winbackLate;

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final sub = context.watch<SubscriptionService>();
    final annual = sub.annualOnSale;
    final trial = annual == null ? null : sub.trialDaysFor(annual);
    final perMonth = annual?.storeProduct.pricePerMonthString;

    return AppSheetPanel(
      tint: AppRoles.reward,
      background: const ConfettiOverlay(active: true, cinematic: true),
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.screen,
        AppSpace.xl,
        AppSpace.screen,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetHeader(
            leading: const CloudMascot(face: CloudFace.sucesso, size: 104),
            eyebrow: l10n.paywallTitle,
            eyebrowColor: AppRoles.reward,
            title: _winback
                ? l10n.plusOfferWinbackTitle
                : l10n.plusOfferScenesTitle(PlusOffers.scenesForOffer),
            center: true,
            celebration: true,
          ),
          const SizedBox(height: AppSpace.md),
          if (!_winback) ...[
            const _SceneMarks(count: PlusOffers.scenesForOffer),
            const SizedBox(height: AppSpace.md),
          ],
          Text(
            _winback ? l10n.plusOfferWinbackBody : l10n.plusOfferScenesBody,
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: 14,
              height: 1.45,
              color: a.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          const PlusPerkCard(),
          const SizedBox(height: AppSpace.xl),
          CopperCta(
            label: trial != null
                ? l10n.plusOfferTryFree(trial)
                : l10n.weeklyReviewSeePlus,
            expanded: true,
            onTap: () {
              AnalyticsService.instance.logOfferSheet(
                kind: kind.source,
                action: 'cta',
              );
              final nav = Navigator.of(context);
              nav.pop();
              nav.push(
                MaterialPageRoute<void>(
                  builder: (_) => PaywallScreen(source: kind.source),
                ),
              );
            },
          ),
          if (perMonth != null) ...[
            const SizedBox(height: 6),
            Text(
              l10n.plusOfferFromPrice(perMonth),
              textAlign: TextAlign.center,
              style: AppTypography.body(size: 12, color: a.textFaint),
            ),
          ],
          const SizedBox(height: AppSpace.sm),
          TextCta(
            label: l10n.commonNotNow,
            color: a.textFaint,
            onTap: () {
              AnalyticsService.instance.logOfferSheet(
                kind: kind.source,
                action: 'dismiss',
              );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

/// "7 de 7": a conquista em marcas, não só no título.
class _SceneMarks extends StatelessWidget {
  final int count;

  const _SceneMarks({required this.count});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.plusOfferScenesTitle(count),
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppRoles.reward,
                ),
                alignment: Alignment.center,
                child: const CinematicIcon(
                  glyph: AppGlyphs.check,
                  size: AppMetrics.iconSm,
                  accent: AppRoles.onReward,
                  framed: false,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
