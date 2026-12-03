import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:play_install_referrer/play_install_referrer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'invite_deep_link_service.dart';

/// Android: o código que veio na loja (site → Play Store com `referrer=`)
/// chega ao app na primeira abertura depois de instalar, sem a pessoa abrir
/// o link de novo. `stway_i=CODIGO` (link pessoal) ou `stway_passe=CODIGO`
/// (passe de trilha). Lê uma vez por instalação.
class InstallReferrerService {
  InstallReferrerService._();

  static const _prefsRead = 'install_referrer.read';

  static Future<void> readOnce() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_prefsRead) ?? false) return;
      final details = await PlayInstallReferrer.installReferrer;
      await prefs.setBool(_prefsRead, true);
      apply(details.installReferrer);
    } catch (e) {
      // Sem Play Services ou loja lenta: tenta de novo na próxima abertura.
      debugPrint('InstallReferrer: $e');
    }
  }

  /// `stway_i=ABCDEFG` / `stway_passe=ABCDEFGH` (o resto é da Play Store).
  @visibleForTesting
  static ({String? invite, String? passe}) parse(String? raw) {
    if (raw == null || raw.isEmpty) return (invite: null, passe: null);
    Map<String, String> params;
    try {
      params = Uri.splitQueryString(raw);
    } catch (_) {
      return (invite: null, passe: null);
    }
    final invite = InviteDeepLinkService.cleanInviteLinkCode(params['stway_i']);
    final passe = InviteDeepLinkService.findTrailGiftCode(
      params['stway_passe'],
    );
    return (invite: invite, passe: passe);
  }

  static void apply(String? raw) {
    final codes = parse(raw);
    final links = InviteDeepLinkService.instance;
    if (codes.invite != null && links.pendingInviteLinkCode == null) {
      links.holdInviteLinkCode(codes.invite!);
    }
    if (codes.passe != null && links.pendingTrailGiftCode == null) {
      links.holdTrailGiftCode(codes.passe!);
    }
  }
}
