import '../l10n/l10n_global.dart';
import '../services/invite_deep_link_service.dart';
import 'steps_rules.g.dart';

/// Um companheiro de caminhada (accountability 1:1, não ranking).
class WalkCompanion {
  final String code;
  final String displayName;
  final int sharedDays;
  final String? lastSharedDate;
  final bool iWalkedToday;
  final bool theyWalkedToday;
  final bool awaitingPartner;
  final bool isHost;

  /// True quando o convidado já completou a 1ª missão (dispara recompensa ao host).
  final bool guestFirstMissionDone;

  /// Último dia em que o parceiro publicou um passo (`YYYY-MM-DD`).
  final String? theyLastWalkDate;

  /// Último dia em que o parceiro abriu/sincronizou a companhia.
  final String? theyLastSeenDate;

  /// Passos semanais denormalizados no doc da companhia.
  final int myWeeklySteps;
  final int theirWeeklySteps;

  /// Aceno recebido do parceiro (ele te chamou de volta).
  final String? incomingNudgeFromName;
  final String? incomingNudgeMessage;
  final String? incomingNudgeDay;

  /// Já acenei hoje neste par.
  final bool iNudgedToday;

  /// Uid do parceiro, para reconhecer a caminhada dele.
  final String? partnerUid;

  /// Dias (`YYYY-MM-DD`) em que eu caminhei nesta semana.
  final List<String> myWalkDates;

  /// Dias (`YYYY-MM-DD`) em que o parceiro caminhou nesta semana.
  final List<String> theirWalkDates;

  /// Passe de trilha aberto que vai com o convite (quem chamou tem o
  /// Peregrino+): quem aceitar escolhe uma trilha do Plus.
  final String? giftCode;

  /// Mês (`YYYY-MM`) em que a dupla já usou o reatar do cordão.
  final String? cordRepairMonth;

  /// Dia (`YYYY-MM-DD`) que faltou e foi reatado: fica fora dos dias juntos.
  final String? cordRepairedDay;

  static const milestones = [3, 7, 14, 30, 60, 100];

  const WalkCompanion({
    required this.code,
    required this.displayName,
    required this.sharedDays,
    this.lastSharedDate,
    required this.iWalkedToday,
    required this.theyWalkedToday,
    required this.awaitingPartner,
    required this.isHost,
    this.theyLastWalkDate,
    this.theyLastSeenDate,
    this.myWeeklySteps = 0,
    this.theirWeeklySteps = 0,
    this.guestFirstMissionDone = false,
    this.incomingNudgeFromName,
    this.incomingNudgeMessage,
    this.incomingNudgeDay,
    this.iNudgedToday = false,
    this.partnerUid,
    this.myWalkDates = const [],
    this.theirWalkDates = const [],
    this.giftCode,
    this.cordRepairMonth,
    this.cordRepairedDay,
  });

  /// Ambos caminharam hoje — a companhia está viva.
  bool get bothWalkedToday => iWalkedToday && theyWalkedToday;

  /// Eu caminhei; ainda espero o outro.
  bool get waitingOnThem =>
      iWalkedToday && !theyWalkedToday && !awaitingPartner;

  /// Eles caminharam; eu ainda não.
  bool get waitingOnMe => !iWalkedToday && theyWalkedToday && !awaitingPartner;

  /// Dias desde o último passo do parceiro (null se nunca caminhou).
  int? get theyDaysSinceWalk => _daysSince(theyLastWalkDate);

  /// Dias desde a última visita/sync do parceiro (null se nunca).
  int? get theyDaysSinceSeen => _daysSince(theyLastSeenDate);

  /// Melhor proxy de “não entra”: seen, senão last walk.
  int? get theyDaysAway {
    final seen = theyDaysSinceSeen;
    final walk = theyDaysSinceWalk;
    if (seen == null && walk == null) return null;
    if (seen == null) return walk;
    if (walk == null) return seen;
    return seen < walk ? seen : walk;
  }

  /// Quem caminhou num dia civil: esquerda = eu, direita = o parceiro.
  ///
  /// Dias futuros ficam vazios. A sequência de dias juntos marca os dois,
  /// mesmo quando a lista da semana ainda não foi gravada.
  CompanionDayPresence presenceOn(
    DateTime day, {
    DateTime? now,
    Iterable<String> alsoMine = const [],
  }) {
    if (awaitingPartner) return CompanionDayPresence.empty;
    final clock = now ?? DateTime.now();
    final today = DateTime(clock.year, clock.month, clock.day);
    final date = DateTime(day.year, day.month, day.day);
    if (date.isAfter(today)) return CompanionDayPresence.empty;

    final key = _dateKey(date);
    final mine = {...myWalkDates, ...alsoMine};
    final theirs = {...theirWalkDates};
    final theirLast = theyLastWalkDate;
    if (theirLast != null && theirLast.isNotEmpty) theirs.add(theirLast);
    if (key == _dateKey(today)) {
      if (iWalkedToday) mine.add(key);
      if (theyWalkedToday) theirs.add(key);
    }
    if (_sharedDateKeys().contains(key)) {
      mine.add(key);
      theirs.add(key);
    }
    return CompanionDayPresence(
      me: mine.contains(key),
      them: theirs.contains(key),
    );
  }

  /// Dias desta semana (seg–dom, até hoje) em que a bolinha fecha inteira.
  int bothWalkedThisWeek({
    DateTime? now,
    Iterable<String> alsoMine = const [],
  }) {
    final clock = now ?? DateTime.now();
    final monday = DateTime(
      clock.year,
      clock.month,
      clock.day,
    ).subtract(Duration(days: clock.weekday - 1));
    var n = 0;
    for (var i = 0; i < 7; i++) {
      final mark = presenceOn(
        monday.add(Duration(days: i)),
        now: clock,
        alsoMine: alsoMine,
      );
      if (mark.both) n++;
    }
    return n;
  }

  Set<String> _sharedDateKeys() {
    if (sharedDays <= 0) return const {};
    final last = _parseYmd(lastSharedDate ?? '');
    if (last == null) return const {};
    final keys = <String>{};
    // Calendário, não 24h: no início do horário de verão o dia tem 23h e
    // subtrair 24h pulava um dia. O dia reatado não foi junto: pula.
    for (
      var back = 0;
      keys.length < sharedDays && back < sharedDays + 2;
      back++
    ) {
      final key = _dateKey(DateTime(last.year, last.month, last.day - back));
      if (key == cordRepairedDay) continue;
      keys.add(key);
    }
    return keys;
  }

  // ---- Cordão (Ec 4:12) ---------------------------------------------------

  /// Estado do cordão agora (veja [CordState]).
  CordState cordState([DateTime? now]) {
    if (awaitingPartner || sharedDays <= 0) return CordState.none;
    final clock = now ?? DateTime.now();
    final day = DateTime(clock.year, clock.month, clock.day);
    final last = lastSharedDate ?? '';
    if (last == _dateKey(day) || bothWalkedToday) return CordState.firm;
    if (last == _dateKey(DateTime(day.year, day.month, day.day - 1))) {
      return clock.hour >= CompanionCord.frayHour
          ? CordState.fraying
          : CordState.waiting;
    }
    if (last == _dateKey(DateTime(day.year, day.month, day.day - 2)) &&
        cordRepairAvailable(clock)) {
      return CordState.repairable;
    }
    return CordState.broken;
  }

  /// O reatar do mês ainda está livre.
  bool cordRepairAvailable([DateTime? now]) {
    final clock = now ?? DateTime.now();
    return cordRepairMonth != CompanionCord.monthKey(clock);
  }

  /// Dias do cordão que valem agora (0 se arrebentou de vez).
  int cordDays([DateTime? now]) => switch (cordState(now)) {
    CordState.none || CordState.broken => 0,
    _ => sharedDays,
  };

  /// Passos de hoje para cada um: o que já rendeu (cordão firme) ou o que
  /// rende se os dois fizerem a cena hoje.
  int cordRewardToday([DateTime? now]) {
    final state = cordState(now);
    final day = state == CordState.firm ? sharedDays : cordDays(now) + 1;
    return CompanionCord.dayReward(day) +
        (state == CordState.firm ? 0 : CompanionCord.milestoneReward(day));
  }

  /// Dias da semana da caravana (seg–dom) em que os dois caminharam juntos.
  int togetherDaysThisWeek([DateTime? now]) {
    if (awaitingPartner || sharedDays <= 0) return 0;
    final d = now ?? DateTime.now();
    final today = _dateKey(d);
    final lastRaw = lastSharedDate ?? (bothWalkedToday ? today : null);
    if (lastRaw == null || lastRaw.isEmpty) return 0;
    final last = _parseYmd(lastRaw);
    if (last == null) return 0;
    final monday = DateTime(
      d.year,
      d.month,
      d.day,
    ).subtract(Duration(days: d.weekday - 1));
    if (last.isBefore(monday)) return 0;
    final spanned = last.difference(monday).inDays + 1;
    final n = sharedDays < spanned ? sharedDays : spanned;
    return n.clamp(0, 7);
  }

  /// Domingo: os dois caminharam e a dupla cobriu seg–dom.
  bool coveredLeagueWeekTogether([DateTime? now]) {
    if (awaitingPartner || !bothWalkedToday) return false;
    final d = now ?? DateTime.now();
    if (d.weekday != DateTime.sunday) return false;
    return togetherDaysThisWeek(d) >= 7;
  }

  /// Próximo marco de dias juntos (3, 7, 14…).
  int get nextMilestone {
    for (final m in milestones) {
      if (sharedDays < m) return m;
    }
    return ((sharedDays ~/ 50) + 1) * 50;
  }

  /// Progresso 0–1 até o próximo marco.
  double get milestoneProgress {
    final target = nextMilestone;
    if (target <= 0) return 0;
    return (sharedDays / target).clamp(0.0, 1.0);
  }

  String get statusLine {
    final l = L10n.current;
    if (awaitingPartner) return l.companionAwaitingCode;
    if (bothWalkedToday) {
      return sharedDays <= 1
          ? l.companionWalkedTogetherToday
          : l.companionDaysTogether(sharedDays);
    }
    if (waitingOnThem) {
      final delay = delayCopy;
      if (delay != null) return delay.statusLine;
      return l.companionWaveFor(displayName);
    }
    if (waitingOnMe) return l.companionYourTurn(displayName);
    final delay = delayCopy;
    if (delay != null) return delay.statusLine;
    return l.companionNextStepTogether;
  }

  /// Linha curta sob o status — presença, não ranking de passos.
  String? get insightLine {
    if (awaitingPartner) return null;
    final delay = delayCopy;
    if (delay != null) return delay.insight;
    if (bothWalkedToday) {
      final n = togetherDaysThisWeek();
      if (n > 0 && n < 7) return L10n.current.companionWeekDays(n);
      if (coveredLeagueWeekTogether()) {
        return L10n.current.companionWeekClosed;
      }
    }
    return null;
  }

  /// Copy por faixa de atraso do parceiro (1–3 / 4–6 / 7+).
  CompanionDelayCopy? get delayCopy {
    if (awaitingPartner || theyWalkedToday) return null;
    final away = theyDaysAway;
    if (away == null || away < 1) return null;
    final l = L10n.current;
    final them = displayName.trim().isEmpty
        ? l.companionFallbackName
        : displayName.trim().split(' ').first;
    final footer = InviteDeepLinkService.openAppFooter();
    if (away <= 3) {
      return CompanionDelayCopy(
        daysAway: away,
        tier: CompanionDelayTier.fresh,
        headline: l.companionDelayFreshHeadline,
        statusLine: away == 1
            ? l.companionPartnerNotYet(them)
            : l.companionPartnerAwayAfterStep(them, away),
        insight: l.companionDelayFreshInsight,
        shareCardLine: l.companionDaysWithoutStudy(away),
        shareBody: '${l.companionShareFresh(them)}\n\n$footer'.trim(),
      );
    }
    if (away <= 6) {
      return CompanionDelayCopy(
        daysAway: away,
        tier: CompanionDelayTier.dusty,
        headline: l.companionDelayDustyHeadline,
        statusLine: l.companionPartnerAway(them, away),
        insight: l.companionDelayDustyInsight,
        shareCardLine: l.companionDaysWithoutStudy(away),
        shareBody: '${l.companionShareDusty(them, away)}\n\n$footer'.trim(),
      );
    }
    return CompanionDelayCopy(
      daysAway: away,
      tier: CompanionDelayTier.lost,
      headline: l.companionDelayLostHeadline,
      statusLine: l.companionPartnerAway(them, away),
      insight: l.companionDelayLostInsight,
      shareCardLine: l.companionDaysWithoutStudy(away),
      shareBody: '${l.companionShareLost(them, away)}\n\n$footer'.trim(),
    );
  }

  /// Primeiro nome do parceiro, para copy.
  String get partnerFirstName {
    final n = displayName.trim();
    // 'Companheiro' / 'Aguardando' são valores gravados, não texto de tela.
    if (n.isEmpty || n == 'Companheiro' || n == 'Aguardando') {
      return L10n.current.companionFallbackName;
    }
    return n.split(' ').first;
  }

  /// Mensagens curtas do aceno — o parceiro lê no app.
  List<String> get nudgePresets {
    final l = L10n.current;
    final away = theyDaysAway ?? 0;
    if (away >= 7) {
      return [
        l.companionDelayLostHeadline,
        l.companionPresetResume,
        l.companionPresetStepCome,
      ];
    }
    if (away >= 4) {
      return [
        l.companionPresetMissed,
        l.companionPresetComeBack,
        l.companionPresetStepCome,
      ];
    }
    return [
      l.companionPresetOnTrail,
      l.companionPresetYoursNext,
      l.companionPresetWalkToday,
    ];
  }

  /// Aceno visível pra mim (ainda não caminhei hoje).
  bool get hasIncomingNudge =>
      !awaitingPartner &&
      !iWalkedToday &&
      (incomingNudgeFromName?.trim().isNotEmpty ?? false);

  /// Texto para compartilhar e chamar atenção (WhatsApp etc.).
  String nudgeShareText() {
    final delay = delayCopy;
    if (delay != null) return delay.shareBody;
    final l = L10n.current;
    final them = displayName.trim().isEmpty
        ? l.companionShareFallbackName
        : displayName.trim().split(' ').first;
    return '${l.companionShareDefault(them)}\n\n'
            '${InviteDeepLinkService.openAppFooter()}'
        .trim();
  }

  /// Parceiro em atraso — card empoeirado (como na home).
  bool get theyAreDusty =>
      !awaitingPartner && !theyWalkedToday && (theyDaysAway ?? 0) >= 1;

  static String _dateKey(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static DateTime? _parseYmd(String yyyyMmDd) {
    final parts = yyyyMmDd.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  static int? _daysSince(String? yyyyMmDd) {
    if (yyyyMmDd == null || yyyyMmDd.isEmpty) return null;
    final last = _parseYmd(yyyyMmDd);
    if (last == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Arredonda: dia de 23h/25h (horário de verão) não perde um dia.
    return (today.difference(last).inHours / 24).round().clamp(0, 999);
  }
}

/// Quem pintou o dia: você, o parceiro, os dois, ou ninguém.
class CompanionDayPresence {
  final bool me;
  final bool them;

  const CompanionDayPresence({required this.me, required this.them});

  static const empty = CompanionDayPresence(me: false, them: false);

  bool get both => me && them;
  int get walkers => (me ? 1 : 0) + (them ? 1 : 0);
}

enum CompanionDelayTier { fresh, dusty, lost }

class CompanionDelayCopy {
  final int daysAway;
  final CompanionDelayTier tier;
  final String headline;
  final String statusLine;
  final String insight;
  final String shareCardLine;
  final String shareBody;

  const CompanionDelayCopy({
    required this.daysAway,
    required this.tier,
    required this.headline,
    required this.statusLine,
    required this.insight,
    required this.shareCardLine,
    required this.shareBody,
  });
}

/// Como está o cordão da dupla hoje.
enum CordState {
  /// Convite aberto ou nenhum dia juntos ainda.
  none,

  /// Os dois fizeram a cena hoje.
  firm,

  /// Ontem foi junto; hoje ainda falta alguém.
  waiting,

  /// Como [waiting], mas já é noite: o cordão está desfiando.
  fraying,

  /// Arrebentou ontem; se os dois fizerem a cena hoje, ele volta.
  repairable,

  /// Arrebentou: o próximo dia juntos recomeça do 1.
  broken,
}

/// Aparência do cordão pelo tamanho.
enum CordLook {
  /// Começo: fio de Deus e os fios de cada um, uma fibra só.
  twoStrands,

  /// Uma semana de cordão (7 dias).
  goldThread,

  /// Cordão de ouro (30 dias).
  goldCord,

  /// Cordão de ouro com brilho (100 dias).
  radiant,
}

/// Regras do cordão da Companhia (números em functions/steps_rules.json).
abstract final class CompanionCord {
  /// Depois desta hora, sem os dois, o cordão desfia.
  static const frayHour = 20;

  /// Marcos grandes que pagam passos, em ordem.
  static const milestoneDays = [7, 30, 100, 365];

  static String monthKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}';

  /// Passos de um dia juntos (cada um), no dia [day] do cordão. Fixo: o
  /// que cresce com o tempo é o bônus de cada mês e os marcos.
  static int dayReward(int day) =>
      day <= 0 ? 0 : StepsRules.companionCordDayReward;

  /// Mês do cordão em que cai o dia [day] (dias 1–30 = 1, 31–60 = 2...).
  static int monthOf(int day) =>
      day <= 0 ? 0 : (day - 1) ~/ StepsRules.companionCordMonthDays + 1;

  /// Bônus do mês, pago no 1º dia de cada mês do cordão (dias 1, 31,
  /// 61...): 10 no 1º mês, 20 no 2º, 30 no 3º, até o teto.
  static int monthStartReward(int day) {
    if (day <= 0 || (day - 1) % StepsRules.companionCordMonthDays != 0) {
      return 0;
    }
    final v = StepsRules.companionCordMonthStartStep * monthOf(day);
    return v > StepsRules.companionCordMonthStartMax
        ? StepsRules.companionCordMonthStartMax
        : v;
  }

  /// Prêmio do marco grande ao chegar exatamente no dia [day].
  static int bigMilestoneReward(int day) => switch (day) {
    7 => StepsRules.companionCordMilestone7,
    30 => StepsRules.companionCordMilestone30,
    100 => StepsRules.companionCordMilestone100,
    365 => StepsRules.companionCordMilestone365,
    _ => 0,
  };

  /// Tudo o que paga uma vez só no dia [day]: bônus do mês + marco grande.
  static int milestoneReward(int day) =>
      monthStartReward(day) + bigMilestoneReward(day);

  /// Próximo marco pago depois de [day], ou null depois do último.
  static int? nextMilestone(int day) {
    for (final m in milestoneDays) {
      if (day < m) return m;
    }
    return null;
  }

  static CordLook look(int days) {
    if (days >= StepsRules.companionCordRadiantDay) return CordLook.radiant;
    if (days >= StepsRules.companionCordGoldCordDay) return CordLook.goldCord;
    if (days >= StepsRules.companionCordGoldThreadDay) {
      return CordLook.goldThread;
    }
    return CordLook.twoStrands;
  }

  /// Passos de um pagamento: dia [day] do cordão, com os marcos que ficaram
  /// entre o último dia pago [paidDays] (mesma dupla) e [day].
  static ({int day, int milestone}) payout({
    required int day,
    required int? paidDays,
  }) {
    final from = paidDays != null && paidDays < day ? paidDays : day - 1;
    var milestone = 0;
    // Dias pulados entre dois pagamentos: bônus de mês e marcos vêm juntos.
    for (var d = from + 1; d <= day; d++) {
      milestone += milestoneReward(d);
    }
    return (day: dayReward(day), milestone: milestone);
  }
}
