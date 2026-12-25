import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

/// Resposta do servidor a um código de Peregrino+
/// (functions/plus_codes.js). Só [done] gasta o código.
enum PlusCodeOutcome {
  done,
  invalid,
  used,
  expired,
  cancelled,
  already,
  hasPlus,
  tooMany,
  needsAccount,
  failed,
}

class PlusCodeResult {
  final PlusCodeOutcome outcome;

  /// [PlusCodeOutcome.done]: até quando o Plus vale.
  /// [PlusCodeOutcome.expired]: quando o código venceu.
  final DateTime? date;

  const PlusCodeResult(this.outcome, [this.date]);

  static PlusCodeResult success(Map<String, dynamic> data) =>
      PlusCodeResult(PlusCodeOutcome.done, _date(data['untilMs']));

  /// Lê o motivo em `details.reason`; motivo desconhecido vira [failed].
  static PlusCodeResult refusal(Object? details) {
    final map = details is Map ? details : const <Object?, Object?>{};
    return switch (map['reason']) {
      'invalid' => const PlusCodeResult(PlusCodeOutcome.invalid),
      'used' => const PlusCodeResult(PlusCodeOutcome.used),
      'expired' => PlusCodeResult(
        PlusCodeOutcome.expired,
        _date(map['expiresMs']),
      ),
      'cancelled' => const PlusCodeResult(PlusCodeOutcome.cancelled),
      'already' => const PlusCodeResult(PlusCodeOutcome.already),
      'hasPlus' => const PlusCodeResult(PlusCodeOutcome.hasPlus),
      'tooMany' => const PlusCodeResult(PlusCodeOutcome.tooMany),
      'account' => const PlusCodeResult(PlusCodeOutcome.needsAccount),
      _ => const PlusCodeResult(PlusCodeOutcome.failed),
    };
  }

  static DateTime? _date(Object? ms) =>
      ms is num ? DateTime.fromMillisecondsSinceEpoch(ms.toInt()) : null;
}

class PlusCodeService {
  PlusCodeService._();
  static final instance = PlusCodeService._();

  /// App Store 3.1.1: no iPhone, código próprio não libera assinatura (lá
  /// são os offer codes da Apple). O campo segue só com o passe de trilha.
  static bool get available => defaultTargetPlatform != TargetPlatform.iOS;

  Future<PlusCodeResult> redeem(String code) async {
    try {
      final res = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('redeemPlusCode')
          .call<Map<String, dynamic>>({'code': code})
          .timeout(const Duration(seconds: 45));
      return PlusCodeResult.success(res.data);
    } on FirebaseFunctionsException catch (e) {
      debugPrint('PlusCodeService.redeem: ${e.code} ${e.message}');
      return PlusCodeResult.refusal(e.details);
    } catch (e) {
      debugPrint('PlusCodeService.redeem: $e');
      return const PlusCodeResult(PlusCodeOutcome.failed);
    }
  }
}
