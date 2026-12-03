import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'invite_deep_link_service.dart';

/// Resultado do resgate do link pessoal de outra pessoa.
enum InviteLinkClaim { attributed, notCounted, retryLater }

/// Link pessoal de convite (functions/invite_link.js): o próprio link para
/// compartilhar e o resgate do link de quem convidou.
class InviteLinkService {
  InviteLinkService._();
  static final instance = InviteLinkService._();

  static const _prefsOwn = 'invite_link.own.';

  FirebaseFunctions get _fns =>
      FirebaseFunctions.instanceFor(region: 'us-central1');

  /// `https://stway.com.br/i/CODIGO` da conta [uid], ou null sem rede na
  /// primeira vez (o código fica guardado no aparelho depois).
  Future<String?> myLink(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    var code = prefs.getString('$_prefsOwn$uid');
    if (code == null) {
      try {
        final res = await _fns
            .httpsCallable('inviteLinkCode')
            .call<Map<String, dynamic>>()
            .timeout(const Duration(seconds: 8));
        code = InviteDeepLinkService.cleanInviteLinkCode(
          res.data['code'] as String?,
        );
        if (code != null) await prefs.setString('$_prefsOwn$uid', code);
      } catch (e) {
        debugPrint('InviteLinkService.myLink: $e');
        return null;
      }
    }
    return code == null ? null : InviteDeepLinkService.inviteLinkUrl(code);
  }

  /// Resgata [code] na conta atual. Devolve o resultado e o primeiro nome
  /// de quem convidou (vazio se não veio).
  Future<(InviteLinkClaim, String)> claim(String code) async {
    try {
      final res = await _fns
          .httpsCallable('claimInviteLink')
          .call<Map<String, dynamic>>({'code': code})
          .timeout(const Duration(seconds: 10));
      final name = (res.data['inviterName'] as String?) ?? '';
      return (
        res.data['attributed'] == true
            ? InviteLinkClaim.attributed
            : InviteLinkClaim.notCounted,
        name,
      );
    } on FirebaseFunctionsException catch (e) {
      // Código que não existe ou inválido: não adianta tentar de novo.
      if (e.code == 'not-found' || e.code == 'invalid-argument') {
        return (InviteLinkClaim.notCounted, '');
      }
      debugPrint('InviteLinkService.claim: ${e.code} ${e.message}');
      return (InviteLinkClaim.retryLater, '');
    } catch (e) {
      debugPrint('InviteLinkService.claim: $e');
      return (InviteLinkClaim.retryLater, '');
    }
  }
}
