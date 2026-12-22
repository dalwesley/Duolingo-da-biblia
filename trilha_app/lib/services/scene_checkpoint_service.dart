import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ponto de parada dentro de uma cena: quem sai no meio volta na mesma
/// pergunta, com as mesmas perguntas, lamparinas e acertos.
///
/// Fica só no aparelho (SharedPreferences), uma entrada por cena. Vale por
/// [ttl]; depois a cena recomeça do início. Terminar a cena apaga.
class SceneCheckpoint {
  final String missionSlug;
  final String difficulty;
  final List<String> pickedIds;
  final List<String> exerciseIds;
  final int index;
  final Map<int, bool> results;

  /// Atos acertados depois de errar (a barra pinta de verde).
  final Set<int> solved;
  final Set<int> requeued;
  final int lamps;

  /// Acertos depois de errar (+5 cada): o placar não dá para refazer a
  /// partir de [results], que guarda só a primeira resposta.
  final int late;
  final bool mistake;
  final bool reviewInserted;
  final int savedAtMs;

  /// Como a cena foi aberta: Caminhada, Desafio, grupo e "repetir" passam
  /// por cima da trava da trilha. A volta pelo cartão "cena parada" abre
  /// pela rota comum, então a parada lembra isso para não travar no meio.
  final bool skipTrailLock;
  final bool plusGateDone;
  final bool fromSeasonWalk;

  /// Aberta pelo grupo: conta no grupo, não na trilha de origem.
  final bool fromGroup;

  /// A cena estava livre do Peregrino+ quando começou (trilha grátis ou
  /// cena de amostra). Só assim a volta termina sem a trava, mesmo que a
  /// trilha tenha virado Plus depois; quem passou pela trava com o Plus
  /// (ou pela liberação de alguém) confere de novo ao voltar.
  final bool plusFreeAtStart;

  /// Conta que parou a cena (null = visitante ou parada antiga). Outra
  /// conta no mesmo aparelho não retoma a cena dela.
  final String? ownerUid;

  const SceneCheckpoint({
    required this.missionSlug,
    required this.difficulty,
    required this.pickedIds,
    required this.exerciseIds,
    required this.index,
    required this.results,
    this.solved = const {},
    required this.requeued,
    required this.lamps,
    this.late = 0,
    required this.mistake,
    required this.reviewInserted,
    required this.savedAtMs,
    this.skipTrailLock = false,
    this.plusGateDone = false,
    this.fromSeasonWalk = false,
    this.fromGroup = false,
    this.plusFreeAtStart = false,
    this.ownerUid,
  });

  Map<String, dynamic> toJson() => {
    'm': missionSlug,
    'd': difficulty,
    'p': pickedIds,
    'e': exerciseIds,
    'i': index,
    'r': {for (final e in results.entries) '${e.key}': e.value},
    's': solved.toList(),
    'q': requeued.toList(),
    'l': lamps,
    'n': late,
    'x': mistake,
    'v': reviewInserted,
    't': savedAtMs,
    if (skipTrailLock) 'o': true,
    if (plusGateDone) 'g': true,
    if (fromSeasonWalk) 'w': true,
    if (fromGroup) 'k': true,
    if (plusFreeAtStart) 'f': true,
    if (ownerUid != null) 'u': ownerUid,
  };

  static SceneCheckpoint? fromJson(Map<String, dynamic> j) {
    try {
      return SceneCheckpoint(
        missionSlug: j['m'] as String,
        difficulty: (j['d'] as String?) ?? '',
        pickedIds: (j['p'] as List).cast<String>(),
        exerciseIds: (j['e'] as List).cast<String>(),
        index: (j['i'] as num).toInt(),
        results: {
          for (final e in (j['r'] as Map).entries)
            int.parse(e.key as String): e.value as bool,
        },
        solved: {
          for (final v in (j['s'] as List?) ?? const []) (v as num).toInt(),
        },
        requeued: {for (final v in j['q'] as List) (v as num).toInt()},
        lamps: (j['l'] as num).toInt(),
        late: (j['n'] as num?)?.toInt() ?? 0,
        mistake: j['x'] == true,
        reviewInserted: j['v'] == true,
        savedAtMs: (j['t'] as num).toInt(),
        skipTrailLock: j['o'] == true,
        plusGateDone: j['g'] == true,
        fromSeasonWalk: j['w'] == true,
        fromGroup: j['k'] == true,
        plusFreeAtStart: j['f'] == true,
        ownerUid: j['u'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}

class SceneCheckpointService {
  SceneCheckpointService._();
  static final instance = SceneCheckpointService._();

  static const ttl = Duration(days: 7);
  static const _prefix = 'scene_checkpoint_v1:';
  static String _key(String slug) => '$_prefix$slug';

  /// Fora do app por mais que isso: a folha da cena parada volta a valer.
  static const nudgeAfterAway = Duration(minutes: 30);

  /// Conta logada agora (null = visitante). Trocável nos testes.
  @visibleForTesting
  String? Function() currentUid = _authUid;

  static String? _authUid() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null; // Firebase ainda não subiu (ou teste).
    }
  }

  /// A parada é desta conta? Visitante e parada antiga (sem dono) valem
  /// para quem estiver: a conta nova adota o que o visitante andou.
  static bool belongsTo(SceneCheckpoint cp, String? uid) =>
      cp.ownerUid == null || cp.ownerUid == uid;

  /// Cena parada mais recente (ou null). Hoje e Explorar escutam.
  final ValueNotifier<SceneCheckpoint?> latest = ValueNotifier(null);

  /// A folha "cena parada" ainda pode aparecer nesta abertura do app.
  bool _nudgeDue = true;
  DateTime? _awaySince;

  bool get nudgeDue => _nudgeDue;

  /// A folha apareceu (ou a pessoa acabou de sair da cena por conta própria):
  /// só volta na próxima abertura do app ou depois de [nudgeAfterAway] fora.
  void markNudged() => _nudgeDue = false;

  void noteAppPaused() => _awaySince ??= DateTime.now();

  void noteAppResumed() {
    final since = _awaySince;
    _awaySince = null;
    if (since != null && DateTime.now().difference(since) >= nudgeAfterAway) {
      _nudgeDue = true;
      unawaited(refreshLatest());
    }
  }

  /// Relê todas as cenas paradas e publica a mais recente em [latest].
  Future<SceneCheckpoint?> refreshLatest() async {
    final prefs = await SharedPreferences.getInstance();
    SceneCheckpoint? best;
    for (final key in prefs.getKeys()) {
      if (!key.startsWith(_prefix)) continue;
      final cp = await load(key.substring(_prefix.length));
      if (cp != null && (best == null || cp.savedAtMs > best.savedAtMs)) {
        best = cp;
      }
    }
    latest.value = best;
    return best;
  }

  Future<SceneCheckpoint?> load(String missionSlug) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(missionSlug));
    if (raw == null) return null;
    SceneCheckpoint? cp;
    try {
      cp = SceneCheckpoint.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      cp = null;
    }
    final age = cp == null
        ? ttl
        : DateTime.now().difference(
            DateTime.fromMillisecondsSinceEpoch(cp.savedAtMs),
          );
    if (cp == null || age >= ttl || cp.index <= 0) {
      await prefs.remove(_key(missionSlug));
      return null;
    }
    // De outra conta: não retoma (nem apaga — a dona pode voltar).
    if (!belongsTo(cp, currentUid())) return null;
    return cp;
  }

  /// Grava com a conta atual como dona.
  Future<void> save(SceneCheckpoint cp) async {
    final owned = SceneCheckpoint.fromJson({
      ...cp.toJson(),
      'u': ?currentUid(),
    });
    final entry = owned ?? cp;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(entry.missionSlug), jsonEncode(entry.toJson()));
    latest.value = entry;
  }

  /// Saída da conta: as cenas paradas eram dela.
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith(_prefix)) await prefs.remove(key);
    }
    latest.value = null;
  }

  Future<void> clear(String missionSlug) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(missionSlug));
    if (latest.value?.missionSlug == missionSlug) await refreshLatest();
  }

  /// Saída no meio da cena, para o painel (Aprendizado › Onde saem):
  /// `users/{uid}/private/data.sceneExits.{cena}` (privado: só o dono lê; o painel lê via funnelPrivate) = { act, total, day, n }. Um registro
  /// por cena (a última saída), com contador. Sem conta, não grava.
  Future<void> recordExit(
    String missionSlug, {
    required int act,
    required int total,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || missionSlug.isEmpty) return;
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    final day = '${now.year}-${two(now.month)}-${two(now.day)}';
    final key = missionSlug.replaceAll('.', '_');
    try {
      await FirebaseFirestore.instance.doc('users/$uid/private/data').set({
        'sceneExits': {
          key: {
            'act': act,
            'total': total,
            'day': day,
            'n': FieldValue.increment(1),
          },
        },
      }, SetOptions(merge: true));
    } catch (_) {
      // Painel só; nunca atrapalha a saída.
    }
  }
}
