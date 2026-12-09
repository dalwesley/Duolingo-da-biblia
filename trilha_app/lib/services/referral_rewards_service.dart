import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mês de Peregrino+ ganho porque alguém assinou pelo seu convite.
class ReferralReward {
  /// Primeiro nome de quem assinou (pode vir vazio).
  final String name;

  /// O mês ficou guardado (quem convidou já tinha Plus).
  final bool kept;
  final int atMs;

  const ReferralReward({
    required this.name,
    required this.kept,
    required this.atMs,
  });
}

/// Pessoa nova que entrou pelo seu convite
/// (`referralRewards/{uid}/people/{pessoa}`, functions/referral.js).
class BroughtPerson {
  final String uid;

  /// Primeiro nome no momento em que entrou (pode vir vazio).
  final String name;

  /// Por onde entrou: companhia · grupo · passe · link.
  final String via;
  final int atMs;

  /// Assinou o Peregrino+ (quem convidou ganhou o mês).
  final bool plus;

  const BroughtPerson({
    required this.uid,
    required this.name,
    required this.via,
    required this.atMs,
    required this.plus,
  });
}

/// Saldo de `referralRewards/{uid}` (functions/referral.js grava; o dono
/// só lê). [banked] = meses guardados para quando o Plus acabar.
class ReferralRewardsService extends ChangeNotifier {
  ReferralRewardsService._();
  static final instance = ReferralRewardsService._();

  int banked = 0;
  int earnedTotal = 0;
  ReferralReward? last;
  String? _uid;

  /// Contas novas que entraram pelo convite (o resumo soma).
  int broughtCount = 0;

  /// As mais recentes primeiro ([loadPeople]); null = ainda não leu.
  List<BroughtPerson>? people;

  /// Lista "quem você trouxe" (até [limit], mais recentes primeiro).
  Future<void> loadPeople(String? uid, {int limit = 100}) async {
    if (uid == null || uid.isEmpty) return;
    try {
      final snap = await FirebaseFirestore.instance
          .collection('referralRewards/$uid/people')
          .orderBy('at', descending: true)
          .limit(limit)
          .get();
      people = [
        for (final d in snap.docs)
          BroughtPerson(
            uid: d.id,
            name: (d.data()['name'] as String?)?.trim() ?? '',
            via: (d.data()['via'] as String?) ?? '',
            atMs: (d.data()['at'] as num?)?.toInt() ?? 0,
            plus: d.data()['plus'] == true,
          ),
      ];
      notifyListeners();
    } catch (e) {
      debugPrint('referralRewards people: $e');
    }
  }

  static String _seenKey(String uid) => 'referral_reward_seen_$uid';

  /// Relê o saldo. Devolve o mês ganho que esta pessoa ainda não viu
  /// (uma vez por mês ganho); null se nada novo.
  Future<ReferralReward?> refresh(String? uid) async {
    if (uid == null || uid.isEmpty) {
      if (_uid != null) {
        _uid = null;
        banked = 0;
        earnedTotal = 0;
        broughtCount = 0;
        people = null;
        last = null;
        notifyListeners();
      }
      return null;
    }
    try {
      final snap = await FirebaseFirestore.instance
          .doc('referralRewards/$uid')
          .get();
      final data = snap.data() ?? const <String, dynamic>{};
      // Outra conta: a lista de quem a anterior trouxe não fica na tela.
      if (_uid != uid) people = null;
      _uid = uid;
      banked = (data['banked'] as num?)?.toInt() ?? 0;
      earnedTotal = (data['earnedTotal'] as num?)?.toInt() ?? 0;
      broughtCount = (data['broughtCount'] as num?)?.toInt() ?? 0;
      final raw = data['lastReward'];
      last = raw is Map && raw['at'] is num
          ? ReferralReward(
              name: (raw['name'] as String?) ?? '',
              kept: raw['kept'] == true,
              atMs: (raw['at'] as num).toInt(),
            )
          : null;
      notifyListeners();
      final reward = last;
      if (reward == null) return null;
      final prefs = await SharedPreferences.getInstance();
      final seen = prefs.getInt(_seenKey(uid)) ?? 0;
      if (reward.atMs <= seen) return null;
      await prefs.setInt(_seenKey(uid), reward.atMs);
      return reward;
    } catch (e) {
      debugPrint('referralRewards: $e');
      return null;
    }
  }
}
