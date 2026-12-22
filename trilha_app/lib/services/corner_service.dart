import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/corner_challenge.dart';
import 'analytics_service.dart';
import 'backend_service.dart';
import 'fornalha_service.dart';
import 'moderation_service.dart';
import 'progress_service.dart';

/// Desafio na aba Juntos (sob Companhia) — duas pessoas no mesmo modo, cada
/// uma na próxima cena da própria trilha, até domingo.
/// Um desafio aberto por pessoa.
/// Sem rede, a escrita fica na fila do Firestore e sobe depois; a tela não
/// espera o servidor para seguir.
const _writeWait = Duration(seconds: 8);

class CornerService extends ChangeNotifier {
  CornerService(this.backend);

  final BackendService backend;

  List<CornerChallenge> mine = const [];
  bool loading = false;
  String? lastError;
  bool _cloudSynced = false;
  bool _loaded = false;

  // Chave antiga mantida: quem já viu a animação não vê de novo.
  static const _acceptSeenKey = 'corner_duel_seen_v1';
  final List<CornerChallenge> _acceptReveals = [];

  bool get isLoaded => _loaded;

  /// Travessia que eu propus e o outro aceitou — animação uma vez só.
  CornerChallenge? takeAcceptReveal() =>
      _acceptReveals.isEmpty ? null : _acceptReveals.removeAt(0);
  bool get cloudSynced => _cloudSynced;

  void markCloudUnsynced() {
    _cloudSynced = false;
    mine = const [];
    lastError = null;
    // Animação de aceite pendente era da sessão que caiu.
    _acceptReveals.clear();
    notifyListeners();
  }

  Future<void> init() async {
    await refresh();
    _loaded = true;
    notifyListeners();
  }

  String? get _uid => backend.uid;

  CornerChallenge? get homeCard {
    final uid = _uid;
    if (uid == null) return null;
    return CornerHomePick.of(mine, uid);
  }

  /// O par do retângulo. Só o desafio aberto — quem já fechou não volta para a foto.
  CornerChallenge? get face => homeCard;

  CornerRecord get record {
    final uid = _uid;
    if (uid == null) return const CornerRecord.empty();
    return CornerRecord.of(mine, uid);
  }

  CornerChallenge? withPeer(String uid) {
    for (final c in mine) {
      // Convite cancelado ou travessia de que eu saí liberam convidar de novo.
      if (c.isCancelled && c.isWithdrawn) continue;
      if (_uid != null && c.iLeft(_uid!)) continue;
      if (c.isFornalha) continue;
      if (c.involves(uid) && (c.isOpen || c.bothDone || c.isThisWeek)) {
        return c;
      }
    }
    return null;
  }

  /// Travessia ativa que abre [missionSlug] para mim, ou `null`. Se o par
  /// tem o Peregrino+, a cena abre para mim também.
  CornerChallenge? challengeOpening(String missionSlug) {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return null;
    for (final c in mine) {
      if (c.opensFor(uid, missionSlug)) return c;
    }
    return null;
  }

  /// Limite: 1 desafio de cenas por semana e 1 da Fornalha aberto por vez.
  /// [except] ignora o próprio convite ao aceitar.
  bool isBusy({String? except, CornerKind kind = CornerKind.scenes}) {
    final uid = _uid;
    if (uid == null) return false;
    for (final c in mine) {
      if (c.id != except && c.occupies(uid, kind)) return true;
    }
    return false;
  }

  /// O último desafio fechado com [peerId] foi uma derrota minha.
  bool isRevengeOn(String peerId) {
    final uid = _uid;
    if (uid == null) return false;
    return cornerIsRevenge(mine, uid, peerId);
  }

  Future<void> refresh() async {
    if (!backend.isActive) {
      mine = const [];
      _cloudSynced = false;
      notifyListeners();
      return;
    }
    loading = true;
    notifyListeners();
    try {
      final uid = _uid!;
      final snap = await FirebaseFirestore.instance
          .collection('corners')
          .where('participantIds', arrayContains: uid)
          .get();
      // Convite pendente de quem eu bloqueei não aparece.
      final moderation = ModerationService.instance;
      mine = snap.docs
          .map(_tryFromDoc)
          .nonNulls
          .where(
            (c) =>
                !(c.status == CornerStatus.pending &&
                    c.opponentId == uid &&
                    moderation.isBlocked(c.challengerId)),
          )
          .toList();
      lastError = null;
      _cloudSynced = true;
      await _collectAcceptReveals(uid);
    } catch (e) {
      debugPrint('CornerService.refresh: $e');
      lastError = null;
    } finally {
      loading = false;
      _loaded = true;
      notifyListeners();
    }
  }

  Future<void> _collectAcceptReveals(String uid) async {
    final accepted = [
      for (final c in mine)
        if (c.iAmChallenger(uid) &&
            c.isCurrent &&
            c.status == CornerStatus.active)
          c,
    ];
    if (accepted.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getStringList(_acceptSeenKey) ?? const <String>[];
    final fresh = [
      for (final c in accepted)
        if (!seen.contains(c.id) && !_acceptReveals.any((r) => r.id == c.id)) c,
    ];
    if (fresh.isEmpty) return;
    _acceptReveals.addAll(fresh);
    final keep = [...seen, for (final c in fresh) c.id];
    await prefs.setStringList(
      _acceptSeenKey,
      keep.length > 40 ? keep.sublist(keep.length - 40) : keep,
    );
  }

  /// Desafio na Fornalha de amanhã (Brasília). A Fornalha é a mesma para
  /// todos: não depende de modo nem de trilha.
  Future<CornerChallenge?> proposeFornalha({
    required String opponentId,
    required String opponentName,
    required String myName,
    String? opponentPhotoUrl,
  }) {
    final day = cornerNextDay(cornerBrDay());
    // Docs de clientes antigos leem os campos da cena: vão com o nome da
    // Fornalha e sem cena (não abrem nada).
    final title = CornerCopy.fornalhaTomorrow;
    final scene = CornerScene(
      trailSlug: '',
      trailTitle: CornerCopy.kindFornalha,
      missionSlug: '',
      missionTitle: title,
      moduleTitle: CornerCopy.kindFornalha,
    );
    return propose(
      opponentId: opponentId,
      opponentName: opponentName,
      myName: myName,
      proposal: CornerProposal(mode: '', mine: scene, theirs: scene),
      opponentPhotoUrl: opponentPhotoUrl,
      kind: CornerKind.fornalha,
      fornalhaDay: day,
    );
  }

  Future<CornerChallenge?> propose({
    required String opponentId,
    required String opponentName,
    required String myName,
    required CornerProposal proposal,
    String? opponentPhotoUrl,
    CornerKind kind = CornerKind.scenes,
    String? fornalhaDay,
  }) async {
    lastError = null;
    final uid = _uid;
    if (!backend.isActive || uid == null) {
      lastError = CornerCopy.needsCloud;
      notifyListeners();
      return null;
    }
    if (opponentId.isEmpty || opponentId == uid) {
      lastError = CornerCopy.sendFailed;
      notifyListeners();
      return null;
    }
    if (isBusy(kind: kind)) {
      lastError = kind == CornerKind.fornalha
          ? CornerCopy.fornalhaBusy
          : CornerCopy.busyWeek;
      notifyListeners();
      return null;
    }
    try {
      final ref = FirebaseFirestore.instance.collection('corners').doc();
      final weekStart = cornerWeekStart();
      final pairKey = cornerPairKey(uid, opponentId);
      final revenge = isRevengeOn(opponentId);
      await ref
          .set({
            'challengerId': uid,
            'challengerName': myName,
            'challengerPhotoUrl': ?backend.userPhotoUrl,
            'opponentId': opponentId,
            'opponentName': opponentName,
            'opponentPhotoUrl': ?opponentPhotoUrl,
            'participantIds': [uid, opponentId],
            'trailSlug': proposal.trailSlug,
            'trailTitle': proposal.trailTitle,
            'missionSlug': proposal.missionSlug,
            'missionTitle': proposal.missionTitle,
            'moduleTitle': proposal.moduleTitle,
            'mode': proposal.mode,
            'opponentTrailSlug': proposal.theirs.trailSlug,
            'opponentTrailTitle': proposal.theirs.trailTitle,
            'opponentMissionSlug': proposal.theirs.missionSlug,
            'opponentMissionTitle': proposal.theirs.missionTitle,
            'opponentModuleTitle': proposal.theirs.moduleTitle,
            'weekStart': weekStart,
            'status': CornerStatus.pending.name,
            'kind': kind.name,
            'fornalhaDay': ?fornalhaDay,
            'pairKey': pairKey,
            'revenge': revenge,
            'createdAt': FieldValue.serverTimestamp(),
          })
          .timeout(_writeWait, onTimeout: () {});
      final created = CornerChallenge(
        id: ref.id,
        challengerId: uid,
        challengerName: myName,
        opponentId: opponentId,
        opponentName: opponentName,
        trailSlug: proposal.trailSlug,
        trailTitle: proposal.trailTitle,
        missionSlug: proposal.missionSlug,
        missionTitle: proposal.missionTitle,
        moduleTitle: proposal.moduleTitle,
        mode: proposal.mode,
        opponentTrailSlug: proposal.theirs.trailSlug,
        opponentTrailTitle: proposal.theirs.trailTitle,
        opponentMissionSlug: proposal.theirs.missionSlug,
        opponentMissionTitle: proposal.theirs.missionTitle,
        opponentModuleTitle: proposal.theirs.moduleTitle,
        weekStart: weekStart,
        status: CornerStatus.pending,
        challengerPhotoUrl: backend.userPhotoUrl,
        opponentPhotoUrl: opponentPhotoUrl,
        kind: kind,
        fornalhaDay: fornalhaDay,
        pairKey: pairKey,
        revenge: revenge,
      );
      mine = [...mine, created];
      notifyListeners();
      unawaited(
        AnalyticsService.instance.logEvent('corner_propose', {
          'trail_slug': proposal.trailSlug,
          'mission_slug': proposal.missionSlug,
          'mode': proposal.mode,
          'kind': kind.name,
          'revenge': revenge ? 1 : 0,
          'same_trail': proposal.mine.trailSlug == proposal.theirs.trailSlug
              ? 1
              : 0,
        }),
      );
      return created;
    } catch (e) {
      debugPrint('CornerService.propose: $e');
      lastError = CornerCopy.sendFailed;
      notifyListeners();
      return null;
    }
  }

  /// Fornalha de [day] já jogada: vale o que o servidor aceitou (as regras
  /// recusam o aceite com `fornalha/{day}/players/{uid}`). Resultado só
  /// do aparelho: recusado pelo servidor não conta; entrega ainda pendente
  /// conta (o placar já é conhecido aqui). Sem rede, fica o do aparelho.
  Future<bool> _fornalhaPlayedBeforeAccept(String day) async {
    final fornalha = FornalhaService.instance;
    final onServer = await fornalha.playedOnServer(day, _uid);
    if (onServer == true) return true;
    final local = await fornalha.localResult(day, _uid);
    if (local == null || local.refused) return false;
    if (!local.submitted) return true;
    // Entregue e aceito pelo aparelho, mas o servidor diz que não há
    // jogada: confia no servidor. Sem resposta dele, no aparelho.
    return onServer == null;
  }

  Future<bool> accept(String id) async {
    final kind =
        mine.where((c) => c.id == id).firstOrNull?.kind ?? CornerKind.scenes;
    if (isBusy(except: id, kind: kind)) {
      lastError = CornerCopy.busyAccept;
      notifyListeners();
      return false;
    }
    // Fornalha já jogada: as regras recusam o aceite (o placar do outro lado
    // já era conhecido). Avisa antes de tentar.
    final pending = mine.where((c) => c.id == id).firstOrNull;
    final pendingDay = pending?.fornalhaDay;
    if (pending != null && pending.isFornalha && pendingDay != null) {
      if (await _fornalhaPlayedBeforeAccept(pendingDay)) {
        lastError = CornerCopy.fornalhaPlayedAccept;
        notifyListeners();
        return false;
      }
    }
    // Quem aceita grava o próprio retrato — o outro lado passa a vê-lo.
    final ok = await _setStatus(
      id,
      status: CornerStatus.active,
      event: 'corner_accept',
      extra: {'opponentPhotoUrl': ?backend.userPhotoUrl},
    );
    // Fornalha do dia já jogada antes de aceitar: o placar entra agora.
    final c = mine.where((c) => c.id == id).firstOrNull;
    final day = c?.fornalhaDay;
    if (ok && c != null && c.isFornalha && day != null) {
      final fornalha = FornalhaService.instance;
      final played = await fornalha.myResult(day, _uid);
      // Entrega recusada (dia fechado) não tem placar: não conta.
      if (played != null && !played.refused) {
        // Mesmos passos que a Fornalha deu (domingo soma a de fogo).
        final sunday = FornalhaWeek.weekdayOf(day) == 6;
        final week = sunday ? await fornalha.weekOf(day, _uid) : null;
        await reportFornalha(
          day: day,
          correct: played.score,
          total: played.total,
          daySteps: played.daySteps(
            sunday: sunday,
            heatBeforeSunday: week?.heatBeforeSunday ?? 0,
          ),
        );
      }
    }
    return ok;
  }

  Future<bool> decline(String id) async {
    return _setStatus(
      id,
      status: CornerStatus.declined,
      event: 'corner_decline',
    );
  }

  /// Quem convidou cancela o convite, ou qualquer um sai da travessia.
  ///
  /// Sair não encerra para o outro: ele segue e ainda pode chegar. Só fecha
  /// se o outro já chegou ou também saiu. Status lido na transação.
  Future<bool> withdraw(String id) async {
    lastError = null;
    final uid = _uid;
    if (!backend.isActive || uid == null) return false;
    final ref = FirebaseFirestore.instance.doc('corners/$id');
    try {
      final next = await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final c = _fromDoc(snap);
        final CornerStatus next;
        if (c.status == CornerStatus.pending) {
          next = CornerStatus.declined;
        } else if (c.status == CornerStatus.active) {
          if (c.theyLeft(uid)) {
            // Os dois saíram depois do aceite: fecha valendo (não é convite
            // cancelado), cada um com a marca de quem saiu.
            next = CornerStatus.settled;
          } else if (c.theyDone(uid)) {
            next = CornerStatus.settled;
          } else {
            next = CornerStatus.active;
          }
        } else {
          throw StateError('corner $id já fechado');
        }
        tx.set(ref, {
          'status': next.name,
          if (!c.isWithdrawn) 'withdrawnBy': uid,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        return next;
      });
      mine = [
        for (final c in mine)
          if (c.id == id)
            c.copyWith(status: next, withdrawnBy: c.isWithdrawn ? null : uid)
          else
            c,
      ];
      notifyListeners();
      unawaited(
        AnalyticsService.instance.logEvent('corner_withdraw', {
          'status': next.name,
        }),
      );
      return true;
    } catch (e) {
      debugPrint('CornerService.withdraw: $e');
      lastError = CornerCopy.actionFailed;
      await refresh();
      return false;
    }
  }

  Future<bool> _setStatus(
    String id, {
    required CornerStatus status,
    required String event,
    Map<String, Object> extra = const {},
  }) async {
    lastError = null;
    final uid = _uid;
    if (!backend.isActive || uid == null) return false;
    try {
      final ref = FirebaseFirestore.instance.doc('corners/$id');
      final data = {
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
        ...extra,
      };
      if (status == CornerStatus.active || status == CornerStatus.declined) {
        // Aceitar ou recusar só vale sobre convite ainda aberto: lista velha
        // não ressuscita convite que quem chamou já cancelou.
        await FirebaseFirestore.instance.runTransaction((tx) async {
          final snap = await tx.get(ref);
          if (_fromDoc(snap).status != CornerStatus.pending) {
            throw StateError('corner $id não está mais aberto');
          }
          tx.set(ref, data, SetOptions(merge: true));
        });
      } else {
        await ref
            .set(data, SetOptions(merge: true))
            .timeout(_writeWait, onTimeout: () {});
      }
      mine = [
        for (final c in mine)
          if (c.id == id)
            c.copyWith(
              status: status,
              opponentPhotoUrl: extra['opponentPhotoUrl'] as String?,
            )
          else
            c,
      ];
      notifyListeners();
      unawaited(AnalyticsService.instance.logEvent(event));
      return true;
    } catch (e) {
      debugPrint('CornerService.$event: $e');
      lastError = CornerCopy.actionFailed;
      notifyListeners();
      return false;
    }
  }

  Future<void> reportMissionComplete({
    required ProgressService progress,
    required String missionSlug,
    required int correct,
    required int total,
    int sceneSteps = 0,
  }) async {
    final uid = _uid;
    if (!backend.isActive || uid == null) return;
    CornerChallenge? match;
    for (final c in mine) {
      if (c.opensFor(uid, missionSlug)) {
        match = c;
        break;
      }
    }
    if (match == null) {
      await refresh();
      for (final c in mine) {
        if (c.opensFor(uid, missionSlug)) {
          match = c;
          break;
        }
      }
    }
    await _reportWalkDays(progress, uid);
    if (match == null) return;

    final iAmChallenger = match.iAmChallenger(uid);
    final now = DateTime.now().toIso8601String();
    // Fecha quando o outro já se resolveu (chegou ou saiu).
    final theyAlready = match.theyDone(uid) || match.theyLeft(uid);
    final nextStatus = theyAlready ? CornerStatus.settled : CornerStatus.active;
    // Prêmio: dobra os passos da cena, 1× por semana; depois, o fixo.
    final doubleLeft = progress.cornerDoubleLeft();
    final bonus = cornerArrivalAward(
      sceneSteps: sceneSteps,
      doubleLeft: doubleLeft,
    );
    final payload = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
      'status': nextStatus.name,
      if (iAmChallenger) ...{
        'challengerDoneAt': now,
        'challengerCorrect': correct,
        'challengerTotal': total,
        'challengerBonus': bonus,
      } else ...{
        'opponentDoneAt': now,
        'opponentCorrect': correct,
        'opponentTotal': total,
        'opponentBonus': bonus,
      },
    };
    try {
      await FirebaseFirestore.instance
          .doc('corners/${match.id}')
          .set(payload, SetOptions(merge: true));
      mine = [
        for (final c in mine)
          if (c.id == match.id)
            iAmChallenger
                ? c.copyWith(
                    status: nextStatus,
                    challengerDoneAt: now,
                    challengerCorrect: correct,
                    challengerTotal: total,
                    challengerBonus: bonus,
                  )
                : c.copyWith(
                    status: nextStatus,
                    opponentDoneAt: now,
                    opponentCorrect: correct,
                    opponentTotal: total,
                    opponentBonus: bonus,
                  )
          else
            c,
      ];
      notifyListeners();
      await progress.claimCornerArrivalBonus(
        match.id,
        amount: bonus,
        usesDouble: doubleLeft,
      );
      unawaited(
        AnalyticsService.instance.logEvent('corner_complete', {
          'mission_slug': missionSlug,
          'settled': theyAlready ? 1 : 0,
        }),
      );
    } catch (e) {
      debugPrint('CornerService.reportMissionComplete: $e');
    }
  }

  /// Fornalha do dia [day] entregue: grava os acertos no desafio da
  /// Fornalha combinado para esse dia (se houver). Fecha quando o outro já
  /// jogou ou saiu.
  Future<CornerChallenge?> reportFornalha({
    required String day,
    required int correct,
    required int total,
    int? daySteps,
  }) async {
    final uid = _uid;
    if (!backend.isActive || uid == null) return null;
    // Quem convidou pode jogar antes do aceite: o placar já fica gravado.
    bool fits(CornerChallenge c) =>
        c.isFornalha &&
        c.fornalhaDay == day &&
        (c.status == CornerStatus.active ||
            (c.status == CornerStatus.pending && c.iAmChallenger(uid))) &&
        !c.iDone(uid) &&
        !c.iLeft(uid);
    var match = mine.where(fits).firstOrNull;
    if (match == null) {
      await refresh();
      match = mine.where(fits).firstOrNull;
    }
    if (match == null) return null;
    final iAmChallenger = match.iAmChallenger(uid);
    final now = DateTime.now().toIso8601String();
    final theyAlready = match.theyDone(uid) || match.theyLeft(uid);
    final nextStatus = match.status == CornerStatus.pending
        ? CornerStatus.pending
        : theyAlready
        ? CornerStatus.settled
        : CornerStatus.active;
    try {
      await FirebaseFirestore.instance
          .doc('corners/${match.id}')
          .set({
            'updatedAt': FieldValue.serverTimestamp(),
            'status': nextStatus.name,
            if (iAmChallenger) ...{
              'challengerDoneAt': now,
              'challengerCorrect': correct,
              'challengerTotal': total,
              'challengerDaySteps': ?daySteps,
            } else ...{
              'opponentDoneAt': now,
              'opponentCorrect': correct,
              'opponentTotal': total,
              'opponentDaySteps': ?daySteps,
            },
          }, SetOptions(merge: true))
          .timeout(_writeWait, onTimeout: () {});
      final updated = iAmChallenger
          ? match.copyWith(
              status: nextStatus,
              challengerDoneAt: now,
              challengerCorrect: correct,
              challengerTotal: total,
              challengerDaySteps: daySteps,
            )
          : match.copyWith(
              status: nextStatus,
              opponentDoneAt: now,
              opponentCorrect: correct,
              opponentTotal: total,
              opponentDaySteps: daySteps,
            );
      mine = [
        for (final c in mine)
          if (c.id == match.id) updated else c,
      ];
      notifyListeners();
      unawaited(
        AnalyticsService.instance.logEvent('corner_fornalha_done', {
          'correct': correct,
          'settled': theyAlready ? 1 : 0,
        }),
      );
      return updated;
    } catch (e) {
      debugPrint('CornerService.reportFornalha: $e');
      return null;
    }
  }

  /// Desafios da Fornalha fechados: aplica a aposta na jornada (vitória
  /// dobra, derrota devolve metade, empate e W.O. somam fixo). 1× por
  /// desafio (a lista de prêmios do progresso guarda o id). Só depois que o
  /// servidor conferiu o placar (`verifiedAt`, [CornerChallenge.stakeVerified]):
  /// placar escrito à mão no aparelho do outro não paga nem desconta.
  /// Devolve o saldo aplicado agora.
  Future<int> claimFornalhaResults(ProgressService progress) async {
    final uid = _uid;
    if (uid == null) return 0;
    var granted = 0;
    for (final c in mine) {
      final amount = c.fornalhaStake(
        uid,
        stepsPerCorrect: ProgressService.fornalhaStepsPerCorrect,
      );
      if (amount == null || amount == 0) continue;
      if (await progress.claimCornerArrivalBonus(c.id, amount: amount)) {
        granted += amount;
      }
    }
    return granted;
  }

  /// Grava os dias caminhados nesta semana em cada desafio ainda aberto — o
  /// outro lado vê os traços do meu fio acenderem até a bandeira.
  Future<void> _reportWalkDays(ProgressService progress, String uid) async {
    final days = roomWeekDays(progress.playDates);
    if (days.isEmpty) return;
    var changed = false;
    final next = <CornerChallenge>[];
    for (final c in mine) {
      final open =
          !c.isFornalha && c.isThisWeek && !c.isClosed && !c.iLeft(uid);
      if (!open || listEquals(c.daysOf(uid), days)) {
        next.add(c);
        continue;
      }
      final asChallenger = c.iAmChallenger(uid);
      try {
        await FirebaseFirestore.instance
            .doc('corners/${c.id}')
            .set({
              asChallenger ? 'challengerDays' : 'opponentDays': days,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true))
            .timeout(_writeWait, onTimeout: () {});
        next.add(
          asChallenger
              ? c.copyWith(challengerDays: days)
              : c.copyWith(opponentDays: days),
        );
        changed = true;
      } catch (e) {
        debugPrint('CornerService._reportWalkDays: $e');
        next.add(c);
      }
    }
    if (!changed) return;
    mine = next;
    notifyListeners();
  }

  /// Um Desafio com campo de tipo errado (gravado de fora do app) fica de
  /// fora; não esvazia a lista inteira.
  static CornerChallenge? _tryFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    try {
      return _fromDoc(doc);
    } catch (e) {
      debugPrint('CornerService: desafio ${doc.id} ilegível: $e');
      return null;
    }
  }

  static CornerChallenge _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    return CornerChallenge(
      id: doc.id,
      challengerId: (d['challengerId'] as String?) ?? '',
      challengerName: (d['challengerName'] as String?) ?? '',
      opponentId: (d['opponentId'] as String?) ?? '',
      opponentName: (d['opponentName'] as String?) ?? '',
      trailSlug: (d['trailSlug'] as String?) ?? '',
      trailTitle: (d['trailTitle'] as String?) ?? '',
      missionSlug: (d['missionSlug'] as String?) ?? '',
      missionTitle: (d['missionTitle'] as String?) ?? '',
      moduleTitle: (d['moduleTitle'] as String?) ?? '',
      mode: (d['mode'] as String?) ?? '',
      opponentTrailSlug: d['opponentTrailSlug'] as String?,
      opponentTrailTitle: d['opponentTrailTitle'] as String?,
      opponentMissionSlug: d['opponentMissionSlug'] as String?,
      opponentMissionTitle: d['opponentMissionTitle'] as String?,
      opponentModuleTitle: d['opponentModuleTitle'] as String?,
      weekStart: (d['weekStart'] as String?) ?? '',
      status: _statusOf(d['status'] as String?),
      challengerDoneAt: _asStamp(d['challengerDoneAt']),
      opponentDoneAt: _asStamp(d['opponentDoneAt']),
      challengerCorrect: (d['challengerCorrect'] as num?)?.toInt(),
      challengerTotal: (d['challengerTotal'] as num?)?.toInt(),
      opponentCorrect: (d['opponentCorrect'] as num?)?.toInt(),
      opponentTotal: (d['opponentTotal'] as num?)?.toInt(),
      challengerDaySteps: (d['challengerDaySteps'] as num?)?.toInt(),
      opponentDaySteps: (d['opponentDaySteps'] as num?)?.toInt(),
      challengerBonus: (d['challengerBonus'] as num?)?.toInt(),
      opponentBonus: (d['opponentBonus'] as num?)?.toInt(),
      withdrawnBy: d['withdrawnBy'] as String?,
      challengerPhotoUrl: d['challengerPhotoUrl'] as String?,
      opponentPhotoUrl: d['opponentPhotoUrl'] as String?,
      challengerDays: _asDays(d['challengerDays']),
      opponentDays: _asDays(d['opponentDays']),
      kind: CornerKind.of(d['kind'] as String?),
      fornalhaDay: d['fornalhaDay'] as String?,
      pairKey: d['pairKey'] as String?,
      revenge: d['revenge'] == true,
      verifiedAt: _asStamp(d['verifiedAt']),
    );
  }

  static List<int> _asDays(dynamic value) {
    if (value is! List) return const [];
    return [
      for (final v in value)
        if (v is num && v >= 1 && v <= 7) v.toInt(),
    ];
  }

  static CornerStatus _statusOf(String? raw) {
    for (final s in CornerStatus.values) {
      if (s.name == raw) return s;
    }
    return CornerStatus.pending;
  }

  static String? _asStamp(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is Timestamp) return value.toDate().toIso8601String();
    return value.toString();
  }
}
