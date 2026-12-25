import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../services/analytics_service.dart';
import '../services/invite_deep_link_service.dart';
import '../services/plus_code_service.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../utils/guest_gate.dart';
import 'accept_invite_sheet.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'cloud_mascot.dart';
import 'trail_gift.dart';
import 'ui_primitives.dart';

/// "Tenho um código" (Perfil e tela do Plus): um campo só para o passe de
/// trilha e para o código de Peregrino+.
Future<void> enterCode(BuildContext context) async {
  if (!PlusCodeService.available) return enterTrailGiftCode(context);
  final l10n = context.l10n;
  final code = await showAcceptInviteSheet(
    context,
    subtitle: l10n.plusCodeSheetSubtitle,
    ctaLabel: l10n.plusCodeCta,
    extract: (raw) =>
        InviteDeepLinkService.findPlusCode(raw) ??
        InviteDeepLinkService.findTrailGiftCode(raw),
    // Cabe a mensagem inteira colada; a folha acha o código nela.
    maxLength: null,
    scan: false,
  );
  if (code == null || code.isEmpty || !context.mounted) return;
  if (InviteDeepLinkService.findTrailGiftCode(code) != null) {
    return redeemTrailGiftLink(context, code);
  }
  // O que não é passe vai para o servidor só com a forma certa.
  final plus = InviteDeepLinkService.findPlusCode(code);
  if (plus == null) {
    return _refuse(context, const PlusCodeResult(PlusCodeOutcome.invalid));
  }
  await redeemPlusCode(context, plus);
}

bool _redeeming = false;

/// Resgata [code] na conta atual. Visitante: o código fica guardado, a tela
/// de salvar abre e o shell resgata depois do login.
Future<void> redeemPlusCode(BuildContext context, String code) async {
  if (GuestGate.isGuest(context)) {
    InviteDeepLinkService.instance.holdPlusCode(code);
    await GuestGate.requireAccount(context, reason: 'plus_code');
    return;
  }
  if (_redeeming) return;
  _redeeming = true;
  final sub = context.read<SubscriptionService>();
  final navigator = Navigator.of(context, rootNavigator: true);
  final wait = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: AppColors.scrim,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(child: CircularProgressIndicator()),
    ),
  );
  unawaited(navigator.push(wait));
  PlusCodeResult result;
  try {
    result = await PlusCodeService.instance.redeem(code);
    // Também na recusa: a resposta de um resgate que deu certo pode ter se
    // perdido, e aí a loja já mostra o Plus.
    if (result.outcome != PlusCodeOutcome.invalid) {
      await sub.refreshCustomerInfo();
    }
  } catch (_) {
    result = const PlusCodeResult(PlusCodeOutcome.failed);
  } finally {
    _redeeming = false;
    if (wait.isActive) navigator.removeRoute(wait);
  }
  unawaited(
    AnalyticsService.instance.logEvent('plus_code', {
      'result': result.outcome.name,
    }),
  );
  if (!context.mounted) return;
  if (result.outcome != PlusCodeOutcome.done) return _refuse(context, result);
  await showAppSheet<void>(
    context,
    builder: (_) => PlusCodeDoneSheet(until: result.date),
  );
}

Future<void> _refuse(BuildContext context, PlusCodeResult result) =>
    showAppToastFor(
      context,
      message: plusCodeRefusal(context.l10n, result),
      glyph: CinematicGlyph.gift,
      tone: AppToastTone.warn,
    );

/// Frase de cada recusa.
String plusCodeRefusal(AppLocalizations l10n, PlusCodeResult result) =>
    switch (result.outcome) {
      PlusCodeOutcome.invalid => l10n.plusCodeInvalid,
      PlusCodeOutcome.used => l10n.plusCodeUsed,
      PlusCodeOutcome.expired =>
        result.date == null
            ? l10n.plusCodeExpired
            : l10n.plusCodeExpiredOn(_day(l10n, result.date!)),
      PlusCodeOutcome.cancelled => l10n.plusCodeCancelled,
      PlusCodeOutcome.already => l10n.plusCodeAlready,
      PlusCodeOutcome.hasPlus => l10n.plusCodeHasPlus,
      PlusCodeOutcome.tooMany => l10n.plusCodeTooMany,
      PlusCodeOutcome.needsAccount => l10n.plusCodeNeedsAccount,
      PlusCodeOutcome.failed || PlusCodeOutcome.done => l10n.plusCodeFailed,
    };

String _day(AppLocalizations l10n, DateTime date) =>
    DateFormat.MMMMd(l10n.localeName).format(date);

/// Peregrino+ liberado: Anan feliz, até quando vale e que não renova.
class PlusCodeDoneSheet extends StatelessWidget {
  final DateTime? until;

  const PlusCodeDoneSheet({super.key, required this.until});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppSheetPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetHeader(
            face: CloudFace.feliz,
            center: true,
            title: until == null
                ? l10n.plusCodeDoneTitle
                : l10n.plusCodeDoneTitleUntil(_day(l10n, until!)),
            subtitle: l10n.plusCodeDoneBody,
          ),
          const SizedBox(height: AppSpace.lg),
          CopperCta(
            label: l10n.commonContinue,
            trailing: null,
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
