import 'package:intl/intl.dart';

import '../l10n/app_language.dart';
import '../l10n/l10n_global.dart';
import '../services/fornalha_service.dart';
import '../services/progress_service.dart';
import '../utils/plus_access.dart';
import '../utils/trail_progress.dart';
import 'difficulty.dart';
import 'trail.dart';
import 'steps_rules.g.dart';

String cornerWeekStart([DateTime? now]) {
  final d = now ?? DateTime.now();
  final monday = DateTime(
    d.year,
    d.month,
    d.day,
  ).subtract(Duration(days: d.weekday - 1));
  return monday.toIso8601String().substring(0, 10);
}

/// Dia da Fornalha (Brasília, UTC−3), igual a `FornalhaService.dayKey`.
String cornerBrDay([DateTime? now]) => (now ?? DateTime.now())
    .toUtc()
    .subtract(const Duration(hours: 3))
    .toIso8601String()
    .substring(0, 10);

/// Dia seguinte a [day] (`YYYY-MM-DD`).
String cornerNextDay(String day) {
  final d = DateTime.utc(
    int.parse(day.substring(0, 4)),
    int.parse(day.substring(5, 7)),
    int.parse(day.substring(8, 10)),
  ).add(const Duration(days: 1));
  return d.toIso8601String().substring(0, 10);
}

/// Par de pessoas, na mesma ordem para os dois lados (histórico do par).
String cornerPairKey(String a, String b) =>
    a.compareTo(b) <= 0 ? '${a}_$b' : '${b}_$a';

/// Tipo do Desafio. Cenas: cada um faz a própria próxima cena até domingo.
/// Fornalha: os dois jogam a Fornalha de amanhã; quem acerta mais vence.
enum CornerKind {
  scenes,
  fornalha;

  static CornerKind of(String? raw) =>
      raw == CornerKind.fornalha.name ? CornerKind.fornalha : CornerKind.scenes;
}

/// Quem chega (faz a cena combinada até domingo) dobra os passos da cena
/// na jornada — soma no total, não no ranking da Caravana. O dobro vale
/// [cornerSceneDoublesPerWeek] vez por semana (seg–dom); depois disso, e
/// como piso, quem chega ganha isto.
const cornerArrivalBonusSteps = StepsRules.cornerArrivalBonus;

/// Quantos desafios de Cenas por semana dobram a cena.
const cornerSceneDoublesPerWeek = StepsRules.cornerSceneDoublesPerWeek;

/// Prêmio de chegar na cena do desafio: os passos da cena de novo
/// ([sceneSteps], nunca menos que [cornerArrivalBonusSteps]) quando ainda
/// há dobro na semana; senão [cornerArrivalBonusSteps].
int cornerArrivalAward({required int sceneSteps, required bool doubleLeft}) {
  if (!doubleLeft) return cornerArrivalBonusSteps;
  return sceneSteps > cornerArrivalBonusSteps
      ? sceneSteps
      : cornerArrivalBonusSteps;
}

/// Desafio da Fornalha vale aposta, só na jornada (o ranking da Caravana
/// fica com os passos por acerto inteiros):
/// - venceu: dobra os passos de acerto do dia;
/// - perdeu: devolve metade deles;
/// - empate: [cornerFornalhaTieSteps] para cada;
/// - o outro não jogou: [cornerFornalhaWalkoverSteps] (W.O.).
const cornerFornalhaTieSteps = StepsRules.cornerFornalhaTie;

/// Passos por acerto da Fornalha (o servidor usa o mesmo em
/// functions/fornalha.js). Fonte de [ProgressService.fornalhaStepsPerCorrect].
const cornerFornalhaStepsPerCorrect = StepsRules.fornalhaStepsPerCorrect;

/// Venceu por W.O. na Fornalha (o outro não jogou o dia).
const cornerFornalhaWalkoverSteps = StepsRules.cornerFornalhaWalkover;

/// Desafios Fornalha deste dia em diante só pagam a aposta depois que o
/// servidor conferiu os dois lados (`verifiedAt`, functions/fornalha.js
/// verifyCorner). Os de antes seguem como eram (o servidor não marcava).
const cornerVerifiedSince = '2026-12-22';

/// Textos do Desafio — duas pessoas no mesmo modo, cada uma na sua cena,
/// até domingo.
///
/// Disputa amigável: cada um que chega ganha os passos; se os dois chegam,
/// os dois ganham. "Perdeu" é não chegar a tempo, não o outro levar o seu.
/// Vocabulário: "desafio", "chegar", "cena", "chamar", "+N passos",
/// nome da pessoa.
class CornerCopy {
  static AppLocalizations get _l => L10n.current;

  // Ações.
  static String get ctaInvite => _l.cornerCtaInvite;
  static String get holdInvite => _l.cornerHoldInvite;
  static String get holdAccept => _l.cornerHoldAccept;
  static String get decline => _l.commonNotNow;
  static String get walk => _l.cornerWalk;
  static String get withdraw => _l.cornerWithdraw;
  static String get withdrawConfirm => _l.cornerWithdrawConfirm;
  static String get withdrawKeep => _l.commonCancel;

  // Rótulos.
  static String get kicker => _l.cornerKicker;
  static String get incomingTitle => _l.cornerIncomingTitle;
  static String get reward => _l.commonPlusSteps(cornerArrivalBonusSteps);

  /// Corpo do card de Cenas: o dobro, ou o fixo se o dobro da semana já foi.
  static String scenesCardBody({required bool doubleLeft}) => doubleLeft
      ? _l.juntosChallengeScenesCardBody
      : _l.juntosChallengeScenesCardBodyUsed(cornerArrivalBonusSteps);
  static String plusSteps(int count) => _l.commonPlusSteps(count);
  static String minusSteps(int count) => _l.cornerMinusSteps(count);
  static String get deadline => _l.cornerDeadline;
  static String get closesToday => _l.cornerClosesToday;
  static String daysLeft(int days) => _l.cornerDaysLeft(days);
  static String get arrivedMark => _l.cornerArrivedMark;
  static String get onTheWay => _l.cornerOnTheWay;
  static String get yourTurn => _l.cornerYourTurn;
  static String get playNow => _l.cornerPlayNow;
  static String rivalry(int mine, int theirs) => _l.cornerRivalry(mine, theirs);
  static String get didNotPlay => _l.cornerDidNotPlay;
  static String get leftMark => _l.cornerLeftMark;

  // Animação.
  static String get burstSent => _l.cornerBurstSent;
  static String get burstAccepted => _l.cornerBurstAccepted;
  static String get burstLeft => _l.cornerBurstLeft;

  static String acceptedBy(String name) {
    final first = firstName(name);
    if (first.isEmpty) return burstAccepted;
    return _l.cornerAcceptedBy(first);
  }

  // Resultado.
  static String get togetherHeadline => _l.cornerTogether;
  static String get youArrivedHeadline => _l.cornerYouArrived;
  static String get noneHeadline => _l.cornerNoneHeadline;
  static String get togetherLine => _l.cornerTogetherLine;
  static String get noneLine => _l.cornerNoneLine;
  static String get cancelled => _l.cornerCancelled;

  /// Primeiro nome, ou "A outra pessoa" (início de frase).
  static String _who(String name) {
    final first = firstName(name);
    return first.isEmpty ? _l.cornerOtherPerson : first;
  }

  /// Primeiro nome, ou "a outra pessoa" (meio de frase).
  static String _whoLower(String name) {
    final first = firstName(name);
    return first.isEmpty ? _l.cornerOtherPersonLower : first;
  }

  static String theyArrivedHeadline(String name) =>
      _l.cornerTheyArrived(_who(name));

  // Bloqueios e erros.
  // Fornalha e revanche.
  static String get kindScenes => _l.cornerKindScenes;
  static String get kindFornalha => _l.cornerKindFornalha;
  static String get fornalhaInvite => _l.cornerFornalhaInvite;
  static String get fornalhaBusy => _l.cornerFornalhaBusy;
  static String get fornalhaNeedsUpdate => _l.cornerFornalhaNeedsUpdate;
  static String get fornalhaPlay => _l.cornerFornalhaPlay;
  static String get fornalhaTomorrow => _l.cornerFornalhaTomorrow;
  static String get fornalhaToday => _l.cornerFornalhaToday;
  static String get fornalhaTie => _l.cornerFornalhaTie;
  static String get fornalhaYouWon => _l.cornerFornalhaYouWon;
  static String fornalhaTheyWon(String name) =>
      _l.cornerFornalhaTheyWon(_who(name));
  static String fornalhaScore(int mine, int theirs) =>
      _l.cornerFornalhaScore(mine, theirs);
  static String get revenge => _l.cornerRevenge;
  static String get askRevenge => _l.cornerAskRevenge;
  static String revengeTitle(String title) => _l.cornerRevengeTitle(title);

  static String get needsCloud => _l.cornerNeedsCloud;
  static String get busyWeek => _l.cornerBusyWeek;
  static String get pickBlockedOpen => _l.cornerPickBlockedOpen;
  static String get scoreMine => _l.cornerScoreMine;
  static String get busyAccept => _l.cornerBusyAccept;
  static String get fornalhaPlayedAccept => _l.cornerFornalhaPlayedAccept;
  static String get sendFailed => _l.cornerSendFailed;
  static String get actionFailed => _l.cornerActionFailed;
  static String get differentMode => _l.cornerDifferentMode;
  static String get noCorner => _l.cornerNoCorner;

  static String get sameStretch => _l.cornerSameStretch;

  static String inviteTitle(String mission) => _l.cornerInviteTitle(mission);

  static String firstName(String name) {
    final t = name.trim();
    if (t.isEmpty) return '';
    return t.split(RegExp(r'\s+')).first;
  }

  static String incomingFrom(String name) {
    final first = firstName(name);
    if (first.isEmpty) return _l.cornerIncomingFromAnon;
    return _l.cornerIncomingFrom(first);
  }

  static String withPeer(String name) {
    final first = firstName(name);
    if (first.isEmpty) return deadline;
    return _l.cornerWithPeer(first);
  }

  static String waitingOn(String name) {
    final first = firstName(name);
    if (first.isEmpty) return _l.cornerWaitingOnAnon;
    return _l.cornerWaitingOn(first);
  }

  static String waitingArrival(String name) =>
      _l.cornerWaitingArrival(_whoLower(name));

  static String theyAhead(String name) => _l.cornerTheyAhead(_who(name));

  static String theyLeft(String name) => _l.cornerTheyLeft(_who(name));

  static String theyLeftClosed(String name) =>
      _l.cornerTheyLeftClosed(_who(name));

  static String get youLeft => _l.cornerYouLeft;

  static String declinedBy(String name) {
    final first = firstName(name);
    if (first.isEmpty) return _l.cornerDeclinedAnon;
    return _l.cornerDeclinedBy(first);
  }

  // Sair.
  static String get withdrawTitle => _l.cornerWithdrawTitle;

  static String withdrawBody(String name, {required bool pending}) {
    if (pending) return _l.cornerWithdrawPending(_whoLower(name));
    return _l.cornerWithdrawBody(_who(name));
  }

  static String recordLine({required int arrived, required int together}) {
    if (arrived == 0) return '';
    final a = _l.cornerRecordArrived(arrived);
    if (together == 0) return a;
    return '$a · ${_l.cornerRecordTogether(together)}';
  }

  // Placar da aba Desafio.
  static String get tallyWon => _l.cornerTallyWon;
  static String get tallyLost => _l.cornerTallyLost;
  static String get tallyChallenge => _l.cornerKicker;
  static String get tallyChallenges => _l.cornerRecordChapter;
  static String get tallyTogether => _l.cornerTallyTogether;
  static String get markLeft => _l.cornerLeftMark;
  static String get boardEmptyTitle => _l.cornerBoardEmptyTitle;
  static String get boardEmptyBody => _l.cornerBoardEmptyBody;
  static String get boardPickCta => _l.cornerBoardPickCta;
  static String get pickTitle => _l.cornerPickTitle;
  static String get pickSubtitle => _l.cornerPickSubtitle;
  static String get pickEmpty => _l.cornerPickEmpty;
  static String get searching => _l.cornerPickSearching;
  static String get pickCta => _l.cornerPickCta;
  static String get boardIdle => _l.cornerBoardIdle;
  static String get stripIdle => _l.cornerStripIdle;

  /// Uma linha da faixa: o desafio aberto, ou o placar se não houver.
  static String stripLine({
    CornerChallenge? live,
    required String uid,
    required int days,
    required int won,
    required int lost,
  }) {
    if (live != null) {
      final first = firstName(live.peerName(uid));
      final name = first.isEmpty ? _l.cornerSomeone : first;
      if (live.status == CornerStatus.pending && live.iAmOpponent(uid)) {
        return _l.cornerStripInvitedYou(name);
      }
      if (live.status == CornerStatus.pending) {
        return _l.cornerStripWaiting(name);
      }
      if (live.iDone(uid)) return _l.cornerYouArrived;
      if (live.theyDone(uid)) return _l.cornerTheyArrived(name);
      if (days <= 1) return closesToday;
      return daysLeft(days);
    }
    if (won == 0 && lost == 0) return stripIdle;
    if (lost == 0) return _l.cornerStripWon(won);
    if (won == 0) return _l.cornerStripLost(lost);
    return '${_l.cornerStripWon(won)} · ${_l.cornerStripLost(lost)}';
  }

  static String get resultLeft => _l.cornerResultLeft;

  static String resultWon(String name, int steps) =>
      _l.cornerResultWon(_whoLower(name), steps);

  static String resultTogether(String name, int? steps) {
    final line = _l.cornerResultTogether(_whoLower(name));
    return steps == null || steps <= 0
        ? line
        : '$line · ${_l.commonPlusSteps(steps)}';
  }

  static String resultNone(String name) => _l.cornerResultNone(_whoLower(name));

  static String resultTheyArrived(String name) =>
      _l.cornerResultTheyArrived(_who(name));

  static String resultTheyLeftMissed(String name) =>
      _l.cornerResultTheyLeftMissed(_who(name));
}

/// Uma cena do desafio: a próxima da trilha que a pessoa está caminhando.
class CornerScene {
  final String trailSlug;
  final String trailTitle;
  final String missionSlug;
  final String missionTitle;
  final String moduleTitle;

  const CornerScene({
    required this.trailSlug,
    required this.trailTitle,
    required this.missionSlug,
    required this.missionTitle,
    required this.moduleTitle,
  });
}

/// Proposta de desafio: o modo em comum e a cena de cada um.
class CornerProposal {
  /// Modo (id do banco: semente/caminhada/profundezas) em que os dois estão.
  final String mode;
  final CornerScene mine;
  final CornerScene theirs;

  const CornerProposal({
    required this.mode,
    required this.mine,
    required this.theirs,
  });

  String get trailSlug => mine.trailSlug;
  String get trailTitle => mine.trailTitle;
  String get missionSlug => mine.missionSlug;
  String get missionTitle => mine.missionTitle;
  String get moduleTitle => mine.moduleTitle;
}

/// Porta do desafio: os dois caminhando uma trilha no mesmo modo
/// (Observação/Compreensão/Interpretação). Trilha e cena podem ser
/// diferentes — cada um faz a própria próxima cena.
class CornerMatch {
  /// Ignora a exigência de mesmo modo (o limite de 1 desafio vale sempre).
  static const forceOpenForPreview = false;

  static CornerProposal? propose({
    required List<Trail> catalog,
    required List<String> myCompleted,
    required Map<String, List<String>> myClearedModes,
    Map<String, String> myTrailModes = const {},
    required List<String> theirCompleted,
    required Map<String, List<String>> theirClearedModes,
    Map<String, String> theirTrailModes = const {},
    bool myPlus = true,
    bool theirPlus = true,
  }) {
    final mine = _walkingTrail(
      catalog,
      myCompleted,
      myClearedModes,
      canOpen: (t) => myPlus || !PlusAccess.trailIsPlus(t),
    );
    final theirs = _walkingTrail(
      catalog,
      theirCompleted,
      theirClearedModes,
      canOpen: (t) => theirPlus || !PlusAccess.trailInPlus(t),
    );
    if (mine == null || theirs == null) return null;

    final myMode = modeOf(mine.slug, myTrailModes, myClearedModes);
    final theirMode = modeOf(theirs.slug, theirTrailModes, theirClearedModes);
    if (myMode != theirMode) return null;

    final myScene = _nextScene(mine, myCompleted);
    final theirScene = _nextScene(theirs, theirCompleted);
    if (myScene == null || theirScene == null) return null;

    return CornerProposal(mode: myMode, mine: myScene, theirs: theirScene);
  }

  /// Modo atual da trilha: o gravado, ou o próximo se aquele já foi selado.
  static String modeOf(
    String trailSlug,
    Map<String, String> trailModes,
    Map<String, List<String>> clearedModes,
  ) {
    return TrailProgress.openDifficultyId(
          activeDifficultyId:
              trailModes[trailSlug] ?? TrailDifficulty.semente.id,
          clearedModes: clearedModes[trailSlug] ?? const [],
        ) ??
        TrailDifficulty.semente.id;
  }

  static CornerScene? _nextScene(Trail trail, List<String> completed) {
    final next = TrailProgress.getCurrentMission(trail, completed);
    if (next == null) return null;
    return _sceneOf(trail, next);
  }

  static CornerScene _sceneOf(Trail trail, Mission mission) {
    String moduleTitle = trail.localizedTitle;
    for (final mod in trail.modules) {
      if (mod.missions.any((m) => m.slug == mission.slug)) {
        moduleTitle = mod.localizedTitle;
        break;
      }
    }
    return CornerScene(
      trailSlug: trail.slug,
      trailTitle: trail.localizedTitle,
      missionSlug: mission.slug,
      missionTitle: mission.localizedTitle,
      moduleTitle: moduleTitle,
    );
  }

  static String? blockReason({
    required List<Trail> catalog,
    required List<String> myCompleted,
    required Map<String, List<String>> myClearedModes,
    Map<String, String> myTrailModes = const {},
    required List<String> theirCompleted,
    required Map<String, List<String>> theirClearedModes,
    Map<String, String> theirTrailModes = const {},
    bool myPlus = true,
    bool theirPlus = true,
  }) {
    if (propose(
          catalog: catalog,
          myCompleted: myCompleted,
          myClearedModes: myClearedModes,
          myTrailModes: myTrailModes,
          theirCompleted: theirCompleted,
          theirClearedModes: theirClearedModes,
          theirTrailModes: theirTrailModes,
          myPlus: myPlus,
          theirPlus: theirPlus,
        ) !=
        null) {
      return null;
    }
    final mine = _walkingTrail(
      catalog,
      myCompleted,
      myClearedModes,
      canOpen: (t) => myPlus || !PlusAccess.trailIsPlus(t),
    );
    final theirs = _walkingTrail(
      catalog,
      theirCompleted,
      theirClearedModes,
      canOpen: (t) => theirPlus || !PlusAccess.trailInPlus(t),
    );
    if (mine == null || theirs == null) return CornerCopy.noCorner;
    return CornerCopy.differentMode;
  }

  /// Trilha já começada e ainda aberta. Se ninguém começou, cai na ativa da Home.
  /// [canOpen]: sem o Peregrino+, trilha do Plus (Panorama, temas) fica de
  /// fora — a cena do desafio tem de ser uma que a pessoa consegue abrir.
  static Trail? _walkingTrail(
    List<Trail> catalog,
    List<String> completed,
    Map<String, List<String>> cleared, {
    required bool Function(Trail) canOpen,
  }) {
    Trail? started;
    for (final trail in catalog) {
      if (trail.comingSoon || trail.missionSlugs.isEmpty) continue;
      if (!canOpen(trail)) continue;
      if (!TrailProgress.isTrailUnlocked(
        trail,
        catalog,
        completed,
        clearedTrailModes: cleared,
      )) {
        continue;
      }
      if (TrailProgress.isTrailCompleted(
        trail,
        completed,
        clearedTrailModes: cleared,
      )) {
        continue;
      }
      if (!trail.missionSlugs.any(completed.contains)) continue;
      started ??= trail;
    }
    if (started != null) return started;
    // A ativa da Home; se ela pede o Plus que a pessoa não tem, a ativa
    // do grátis (a mesma que a Home dela mostra).
    var fallback = TrailProgress.findActiveTrail(
      catalog,
      completed,
      clearedTrailModes: cleared,
    );
    if (fallback != null && !canOpen(fallback)) {
      fallback = TrailProgress.findActiveTrail(
        catalog,
        completed,
        clearedTrailModes: cleared,
        plusOpen: false,
      );
    }
    if (fallback == null || !canOpen(fallback)) return null;
    if (TrailProgress.isTrailCompleted(
      fallback,
      completed,
      clearedTrailModes: cleared,
    )) {
      return null;
    }
    return fallback;
  }

  /// Cena qualquer para o preview — não usa o gate real.
  static CornerProposal fallbackProposal({
    required List<Trail> catalog,
    required List<String> myCompleted,
    required Map<String, List<String>> myClearedModes,
    Map<String, String> myTrailModes = const {},
  }) {
    final mine =
        _walkingTrail(
          catalog,
          myCompleted,
          myClearedModes,
          canOpen: (_) => true,
        ) ??
        catalog.where((t) => t.missionSlugs.isNotEmpty).firstOrNull;
    if (mine == null) {
      final l = L10n.current;
      final scene = CornerScene(
        trailSlug: 'preview',
        trailTitle: l.commonTrail,
        missionSlug: 'preview-cena',
        missionTitle: l.commonScene,
        moduleTitle: l.commonModule,
      );
      return CornerProposal(
        mode: TrailDifficulty.semente.id,
        mine: scene,
        theirs: scene,
      );
    }
    final next =
        TrailProgress.getCurrentMission(mine, myCompleted) ??
        mine.modules.first.missions.first;
    final scene = _sceneOf(mine, next);
    return CornerProposal(
      mode: modeOf(mine.slug, myTrailModes, myClearedModes),
      mine: scene,
      theirs: scene,
    );
  }
}

enum CornerStatus { pending, active, declined, settled }

/// Como o desafio terminou, do meu ponto de vista.
enum CornerOutcome { together, onlyMe, onlyThem, none }

class CornerChallenge {
  final String id;
  final String challengerId;
  final String challengerName;
  final String opponentId;
  final String opponentName;
  final String trailSlug;
  final String trailTitle;
  final String missionSlug;
  final String missionTitle;
  final String moduleTitle;

  /// Modo do desafio (semente/caminhada/profundezas); vazio em docs antigos.
  final String mode;

  /// Cena de quem foi chamado. Os campos sem prefixo (trailSlug, missionSlug…)
  /// são a cena de quem chamou; docs antigos (mesma cena) não têm estes.
  final String? opponentTrailSlug;
  final String? opponentTrailTitle;
  final String? opponentMissionSlug;
  final String? opponentMissionTitle;
  final String? opponentModuleTitle;
  final String weekStart;
  final CornerStatus status;
  final String? challengerDoneAt;
  final String? opponentDoneAt;
  final int? challengerCorrect;
  final int? challengerTotal;
  final int? opponentCorrect;
  final int? opponentTotal;

  /// Fornalha: passos do dia de cada um (domingo inclui a pergunta de
  /// fogo). `null` em desafios antigos: a aposta cai em acertos × passos.
  final int? challengerDaySteps;
  final int? opponentDaySteps;

  /// Passos que cada um ganhou ao chegar (dobro da cena ou o fixo).
  final int? challengerBonus;
  final int? opponentBonus;

  /// Quem saiu. Convite cancelado → `declined`; desafio aceito segue
  /// `active` para quem ficou.
  final String? withdrawnBy;

  /// Retratos gravados no convite (quem convida) e no aceite (quem aceita).
  final String? challengerPhotoUrl;
  final String? opponentPhotoUrl;

  /// Dias da semana do desafio (1 = seg … 7 = dom) em que cada um caminhou —
  /// os traços do fio até a bandeira.
  final List<int> challengerDays;
  final List<int> opponentDays;

  /// Cenas (docs antigos) ou Fornalha.
  final CornerKind kind;

  /// Fornalha: o dia que os dois jogam (`YYYY-MM-DD`, Brasília).
  final String? fornalhaDay;

  /// [cornerPairKey] dos dois: histórico do par.
  final String? pairKey;

  /// Quem chamou tinha perdido o último desafio com essa pessoa.
  final bool revenge;

  /// Fornalha: o servidor conferiu os dois lados com as entregas do dia
  /// (ISO; `null` = ainda não). Só o servidor grava.
  final String? verifiedAt;

  const CornerChallenge({
    required this.id,
    required this.challengerId,
    required this.challengerName,
    required this.opponentId,
    required this.opponentName,
    required this.trailSlug,
    required this.trailTitle,
    required this.missionSlug,
    required this.missionTitle,
    required this.moduleTitle,
    this.mode = '',
    this.opponentTrailSlug,
    this.opponentTrailTitle,
    this.opponentMissionSlug,
    this.opponentMissionTitle,
    this.opponentModuleTitle,
    required this.weekStart,
    required this.status,
    this.challengerDoneAt,
    this.opponentDoneAt,
    this.challengerCorrect,
    this.challengerTotal,
    this.opponentCorrect,
    this.opponentTotal,
    this.challengerDaySteps,
    this.opponentDaySteps,
    this.challengerBonus,
    this.opponentBonus,
    this.withdrawnBy,
    this.challengerPhotoUrl,
    this.opponentPhotoUrl,
    this.challengerDays = const [],
    this.opponentDays = const [],
    this.kind = CornerKind.scenes,
    this.fornalhaDay,
    this.pairKey,
    this.revenge = false,
    this.verifiedAt,
  });

  CornerChallenge copyWith({
    CornerStatus? status,
    String? withdrawnBy,
    String? opponentPhotoUrl,
    List<int>? challengerDays,
    List<int>? opponentDays,
    String? challengerDoneAt,
    String? opponentDoneAt,
    int? challengerCorrect,
    int? challengerTotal,
    int? opponentCorrect,
    int? opponentTotal,
    int? challengerDaySteps,
    int? opponentDaySteps,
    int? challengerBonus,
    int? opponentBonus,
  }) {
    return CornerChallenge(
      id: id,
      challengerId: challengerId,
      challengerName: challengerName,
      opponentId: opponentId,
      opponentName: opponentName,
      trailSlug: trailSlug,
      trailTitle: trailTitle,
      missionSlug: missionSlug,
      missionTitle: missionTitle,
      moduleTitle: moduleTitle,
      mode: mode,
      opponentTrailSlug: opponentTrailSlug,
      opponentTrailTitle: opponentTrailTitle,
      opponentMissionSlug: opponentMissionSlug,
      opponentMissionTitle: opponentMissionTitle,
      opponentModuleTitle: opponentModuleTitle,
      weekStart: weekStart,
      status: status ?? this.status,
      challengerDoneAt: challengerDoneAt ?? this.challengerDoneAt,
      opponentDoneAt: opponentDoneAt ?? this.opponentDoneAt,
      challengerCorrect: challengerCorrect ?? this.challengerCorrect,
      challengerTotal: challengerTotal ?? this.challengerTotal,
      opponentCorrect: opponentCorrect ?? this.opponentCorrect,
      opponentTotal: opponentTotal ?? this.opponentTotal,
      challengerDaySteps: challengerDaySteps ?? this.challengerDaySteps,
      opponentDaySteps: opponentDaySteps ?? this.opponentDaySteps,
      challengerBonus: challengerBonus ?? this.challengerBonus,
      opponentBonus: opponentBonus ?? this.opponentBonus,
      withdrawnBy: withdrawnBy ?? this.withdrawnBy,
      challengerPhotoUrl: challengerPhotoUrl,
      opponentPhotoUrl: opponentPhotoUrl ?? this.opponentPhotoUrl,
      challengerDays: challengerDays ?? this.challengerDays,
      opponentDays: opponentDays ?? this.opponentDays,
      kind: kind,
      fornalhaDay: fornalhaDay,
      pairKey: pairKey,
      revenge: revenge,
      verifiedAt: verifiedAt,
    );
  }

  bool get isFornalha => kind == CornerKind.fornalha;

  /// Data para ordenar o histórico.
  String get sortDay => isFornalha ? (fornalhaDay ?? weekStart) : weekStart;

  /// Ainda valendo: a semana do desafio de cenas, ou até o fim do dia da
  /// Fornalha combinada.
  bool get isCurrent {
    if (!isFornalha) return isThisWeek;
    final day = fornalhaDay;
    if (day == null || day.isEmpty) return false;
    return cornerBrDay().compareTo(day) <= 0;
  }

  /// Fornalha: hoje é o dia combinado (dá para jogar valendo).
  bool get isFornalhaToday => isFornalha && fornalhaDay == cornerBrDay();

  int? correctOf(String uid) =>
      uid == challengerId ? challengerCorrect : opponentCorrect;

  int? dayStepsOf(String uid) =>
      uid == challengerId ? challengerDaySteps : opponentDaySteps;

  /// Passos que [uid] ganhou ao chegar. `null` em desafios antigos.
  int? bonusOf(String uid) =>
      uid == challengerId ? challengerBonus : opponentBonus;

  /// Título do card: a cena de cada um, ou a Fornalha do dia.
  String titleFor(String uid) {
    final base = baseTitleFor(uid);
    return revenge ? CornerCopy.revengeTitle(base) : base;
  }

  /// Título sem o prefixo de revanche — o card mostra a revanche num selo.
  String baseTitleFor(String uid) => isFornalha
      ? (isFornalhaToday
            ? CornerCopy.fornalhaToday
            : CornerCopy.fornalhaTomorrow)
      : missionTitleOf(uid);

  static String _or(String? value, String fallback) =>
      value == null || value.isEmpty ? fallback : value;

  /// A cena de [uid] neste desafio (cada um faz a sua).
  String missionSlugOf(String uid) =>
      uid == opponentId ? _or(opponentMissionSlug, missionSlug) : missionSlug;

  String missionTitleOf(String uid) => uid == opponentId
      ? _or(opponentMissionTitle, missionTitle)
      : missionTitle;

  String trailSlugOf(String uid) =>
      uid == opponentId ? _or(opponentTrailSlug, trailSlug) : trailSlug;

  String trailTitleOf(String uid) =>
      uid == opponentId ? _or(opponentTrailTitle, trailTitle) : trailTitle;

  String moduleTitleOf(String uid) =>
      uid == opponentId ? _or(opponentModuleTitle, moduleTitle) : moduleTitle;

  bool get isThisWeek => weekStart == cornerWeekStart();

  bool get isWithdrawn => withdrawnBy != null && withdrawnBy!.isNotEmpty;

  /// Convite cancelado antes do aceite (ou recusado). Fornalha que passou
  /// do dia sem aceite também: quem jogou antes não ganha W.O.
  bool get isCancelled =>
      (status == CornerStatus.declined && !wasAccepted) ||
      (status == CornerStatus.pending && isClosed);

  /// Chegou a valer: aceito, ou alguém chegou depois do aceite. Na
  /// Fornalha quem convidou joga antes do aceite, então o lado dele chegado
  /// não prova aceite: cancelar ou ser recusado depois disso não vira W.O.
  bool get wasAccepted =>
      status == CornerStatus.active ||
      status == CornerStatus.settled ||
      _done(opponentDoneAt) ||
      (!isFornalha && _done(challengerDoneAt));

  bool iLeft(String uid) => withdrawnBy == uid;

  bool theyLeft(String uid) => isWithdrawn && withdrawnBy != uid;

  bool get isOpen =>
      isCurrent &&
      (status == CornerStatus.pending || status == CornerStatus.active);

  /// A minha cena desta semana — abre mesmo fora da ordem da trilha.
  bool opensFor(String uid, String missionSlug) {
    return !isFornalha &&
        status == CornerStatus.active &&
        isThisWeek &&
        missionSlugOf(uid) == missionSlug &&
        !iDone(uid) &&
        !iLeft(uid);
  }

  static bool authorizes(
    String missionSlug,
    String uid,
    Iterable<CornerChallenge> mine,
  ) {
    for (final c in mine) {
      if (c.opensFor(uid, missionSlug)) return true;
    }
    return false;
  }

  bool involves(String uid) => uid == challengerId || uid == opponentId;

  String peerId(String uid) => uid == challengerId ? opponentId : challengerId;

  String peerName(String uid) => ProgressService.displayName(
    uid == challengerId ? opponentName : challengerName,
  );

  String? peerPhoto(String uid) {
    final url = uid == challengerId ? opponentPhotoUrl : challengerPhotoUrl;
    return url == null || url.isEmpty ? null : url;
  }

  bool iAmChallenger(String uid) => uid == challengerId;

  bool iAmOpponent(String uid) => uid == opponentId;

  static bool _done(String? at) => at != null && at.isNotEmpty;

  /// Chegou = fez a cena a tempo.
  bool iDone(String uid) =>
      uid == challengerId ? _done(challengerDoneAt) : _done(opponentDoneAt);

  bool theyDone(String uid) => iDone(peerId(uid));

  List<int> daysOf(String uid) =>
      uid == challengerId ? challengerDays : opponentDays;

  /// Meus dias: na semana corrente vale o histórico local (já conta a cena de
  /// agora, antes de subir); desafio antigo usa o que ficou gravado.
  int myWalkDays(String uid, List<String> playDates) {
    if (!isThisWeek) return daysOf(uid).length;
    final week = weekStart;
    final days = <int>{};
    for (final raw in playDates) {
      if (raw.length < 10) continue;
      final key = raw.substring(0, 10);
      if (key.compareTo(week) < 0) continue;
      final d = DateTime.tryParse(key);
      if (d != null) days.add(d.weekday);
    }
    return days.length;
  }

  bool get bothDone => _done(challengerDoneAt) && _done(opponentDoneAt);

  /// Cada lado já se resolveu (chegou ou saiu) ou o domingo passou.
  bool get isClosed {
    if (status == CornerStatus.settled) return true;
    if (status == CornerStatus.declined) return true;
    if (status == CornerStatus.pending) return !isCurrent && isFornalha;
    if (!isCurrent) return true;
    bool resolved(String id, String? at) => _done(at) || withdrawnBy == id;
    return resolved(challengerId, challengerDoneAt) &&
        resolved(opponentId, opponentDoneAt);
  }

  /// Resultado final; null enquanto alguém ainda pode chegar.
  CornerOutcome? outcome(String uid) {
    if (!isClosed || isCancelled) return null;
    final me = iDone(uid);
    final them = theyDone(uid);
    // Fornalha: os dois jogaram, vence quem acertou mais; igual = empate.
    if (isFornalha && me && them) {
      final mine = correctOf(uid) ?? 0;
      final theirs = correctOf(peerId(uid)) ?? 0;
      if (mine > theirs) return CornerOutcome.onlyMe;
      if (theirs > mine) return CornerOutcome.onlyThem;
      return CornerOutcome.together;
    }
    if (me && them) return CornerOutcome.together;
    if (me) return CornerOutcome.onlyMe;
    if (them) return CornerOutcome.onlyThem;
    return CornerOutcome.none;
  }

  /// Aposta da Fornalha para [uid] depois de fechado: passos a somar (ou
  /// tirar, se negativo) na jornada. `null` enquanto não fechou, se não é
  /// Fornalha ou se eu não joguei (perder por W.O. não desconta).
  /// [stepsPerCorrect] = passos por acerto da Fornalha.
  int? fornalhaStake(String uid, {required int stepsPerCorrect}) {
    if (!isFornalha || isCancelled || !isClosed || !iDone(uid)) return null;
    if (!stakeVerified) return null;
    if (!theyDone(uid)) return cornerFornalhaWalkoverSteps;
    // Domingo vale dobro por acerto (functions/fornalha.js).
    final day = fornalhaDay;
    final sunday =
        day != null &&
        DateTime.parse('${day}T12:00:00Z').weekday == DateTime.sunday;
    final per = sunday
        ? StepsRules.fornalhaSundayStepsPerCorrect
        : stepsPerCorrect;
    // Passos reais do dia quando gravados (domingo soma a pergunta de fogo).
    // O doc é escrito pelos aparelhos: limita ao máximo possível do dia.
    final maxDay = sunday
        ? FornalhaWeek.sundayPlain * StepsRules.fornalhaSundayStepsPerCorrect +
              StepsRules.fornalhaFireStepsPerX * FornalhaWeek.maxHeat
        : FornalhaWeek.weekdayQuestions * stepsPerCorrect;
    final daySteps = (dayStepsOf(uid) ?? (correctOf(uid) ?? 0) * per).clamp(
      0,
      maxDay,
    );
    return switch (outcome(uid)) {
      CornerOutcome.onlyMe => daySteps,
      CornerOutcome.together => cornerFornalhaTieSteps,
      CornerOutcome.onlyThem => -(daySteps ~/ 2),
      _ => null,
    };
  }

  /// O placar já pode pagar a aposta: o servidor conferiu os dois lados
  /// (`verifiedAt`), ou é desafio de antes de [cornerVerifiedSince].
  bool get stakeVerified {
    if (!isFornalha) return true;
    if (verifiedAt != null && verifiedAt!.isNotEmpty) return true;
    final day = fornalhaDay;
    return day != null && day.compareTo(cornerVerifiedSince) < 0;
  }

  /// Ainda dá para sair: convite meu aberto, ou desafio rolando e eu não
  /// cheguei nem saí.
  bool canWithdraw(String uid) {
    if (!isCurrent || isClosed) return false;
    if (status == CornerStatus.pending) return iAmChallenger(uid);
    return status == CornerStatus.active && !iDone(uid) && !iLeft(uid);
  }

  /// Ocupa a vaga da semana: desafio aberto em que eu não saí, ou convite
  /// meu esperando aceite. Convite recebido e não aceito não ocupa.
  /// Cenas e Fornalha têm vagas separadas: 1 de cenas por semana e
  /// 1 Fornalha aberta por vez.
  bool occupies(String uid, [CornerKind slot = CornerKind.scenes]) {
    if (kind != slot) return false;
    if (!isCurrent || isClosed || iLeft(uid)) return false;
    if (status == CornerStatus.active) return true;
    return status == CornerStatus.pending && iAmChallenger(uid);
  }

  String headline(String uid) {
    if (status == CornerStatus.pending) {
      if (iAmOpponent(uid)) return CornerCopy.incomingTitle;
      return CornerCopy.waitingOn(peerName(uid));
    }
    if (isCancelled) return CornerCopy.cancelled;
    if (isFornalha) {
      switch (outcome(uid)) {
        case CornerOutcome.together:
          if (bothDone) return CornerCopy.fornalhaTie;
        case CornerOutcome.onlyMe:
          return CornerCopy.fornalhaYouWon;
        case CornerOutcome.onlyThem:
          return CornerCopy.fornalhaTheyWon(peerName(uid));
        case CornerOutcome.none:
          return CornerCopy.noneHeadline;
        case null:
          return titleFor(uid);
      }
    }
    switch (outcome(uid)) {
      case CornerOutcome.together:
        return CornerCopy.togetherHeadline;
      case CornerOutcome.onlyMe:
        return CornerCopy.youArrivedHeadline;
      case CornerOutcome.onlyThem:
        return CornerCopy.theyArrivedHeadline(peerName(uid));
      case CornerOutcome.none:
        return CornerCopy.noneHeadline;
      case null:
        return CornerCopy.inviteTitle(missionTitleOf(uid));
    }
  }

  String subline(String uid) {
    if (status == CornerStatus.pending) {
      if (iAmOpponent(uid)) return CornerCopy.incomingFrom(peerName(uid));
      return isFornalha ? titleFor(uid) : CornerCopy.deadline;
    }
    if (isCancelled) {
      if (iLeft(uid)) return CornerCopy.youLeft;
      return iAmChallenger(uid)
          ? CornerCopy.declinedBy(peerName(uid))
          : CornerCopy.theyLeftClosed(peerName(uid));
    }
    final result = outcome(uid);
    if (result != null && isFornalha && bothDone) {
      return CornerCopy.fornalhaScore(
        correctOf(uid) ?? 0,
        correctOf(peerId(uid)) ?? 0,
      );
    }
    if (result != null) {
      if (result == CornerOutcome.together) return CornerCopy.togetherLine;
      if (iLeft(uid)) return CornerCopy.youLeft;
      if (theyLeft(uid)) return CornerCopy.theyLeftClosed(peerName(uid));
      return CornerCopy.noneLine;
    }
    if (iDone(uid)) return CornerCopy.waitingArrival(peerName(uid));
    if (theyLeft(uid)) return CornerCopy.theyLeft(peerName(uid));
    if (theyDone(uid)) return CornerCopy.theyAhead(peerName(uid));
    return CornerCopy.sameStretch;
  }
}

/// Placar curto de chegadas — o que fechou sem eu chegar fica na aba Desafio.
class CornerRecord {
  /// Desafios em que eu cheguei.
  final int arrived;

  /// Dessas, em quantas os dois chegaram.
  final int together;

  const CornerRecord({required this.arrived, required this.together});

  const CornerRecord.empty() : arrived = 0, together = 0;

  bool get isEmpty => arrived == 0;

  String get line =>
      CornerCopy.recordLine(arrived: arrived, together: together);

  String get whisper {
    if (arrived == 0) return '';
    if (together == arrived) return L10n.current.cornerWhisperTogether;
    return L10n.current.cornerWhisperEach;
  }

  static CornerRecord of(Iterable<CornerChallenge> mine, String uid) {
    var arrived = 0;
    var together = 0;
    for (final c in mine) {
      if (!c.iDone(uid)) continue;
      arrived++;
      if (c.bothDone) together++;
    }
    return CornerRecord(arrived: arrived, together: together);
  }
}

/// Como um desafio aceito fechou, do meu ponto de vista.
enum CornerResultMark { won, together, lost, left }

class CornerResult {
  final CornerChallenge challenge;
  final CornerResultMark mark;

  const CornerResult(this.challenge, this.mark);

  String get badge => switch (mark) {
    CornerResultMark.won => CornerCopy.tallyWon,
    CornerResultMark.together => CornerCopy.tallyTogether,
    CornerResultMark.lost => CornerCopy.tallyLost,
    CornerResultMark.left => CornerCopy.markLeft,
  };

  /// Aceito e encerrado, ou eu saí antes do domingo. Convite recusado fica de fora.
  static CornerResult? settle(CornerChallenge c, String uid) {
    if (!c.wasAccepted || c.isCancelled) return null;
    if (c.iLeft(uid) && !c.iDone(uid)) {
      return CornerResult(c, CornerResultMark.left);
    }
    if (!c.isClosed) return null;
    return switch (c.outcome(uid)) {
      CornerOutcome.together => CornerResult(c, CornerResultMark.together),
      CornerOutcome.onlyMe => CornerResult(c, CornerResultMark.won),
      CornerOutcome.onlyThem ||
      CornerOutcome.none => CornerResult(c, CornerResultMark.lost),
      null => null,
    };
  }

  /// Perdeu e pode pedir revanche (mesmo tipo, mesma pessoa).
  bool canAskRevenge(String uid) =>
      mark == CornerResultMark.lost &&
      !challenge.iLeft(uid) &&
      challenge.peerId(uid).isNotEmpty;

  String caption(String uid) {
    final c = challenge;
    final name = c.peerName(uid);
    if (c.isFornalha) {
      final when = c.fornalhaDay == null ? '' : weekLabel(c.fornalhaDay!);
      // O que a aposta deu: ganho ou desconto na linha.
      final stake = c.fornalhaStake(
        uid,
        stepsPerCorrect: cornerFornalhaStepsPerCorrect,
      );
      final prize = stake == null || stake == 0
          ? ''
          : ' · ${stake > 0 ? CornerCopy.plusSteps(stake) : CornerCopy.minusSteps(-stake)}';
      final rest = c.bothDone
          ? '${CornerCopy.kindFornalha} · ${CornerCopy.fornalhaScore(c.correctOf(uid) ?? 0, c.correctOf(c.peerId(uid)) ?? 0)}$prize'
          : c.headline(uid);
      return when.isEmpty ? rest : '$when · $rest';
    }
    final rest = switch (mark) {
      CornerResultMark.won => CornerCopy.resultWon(
        name,
        c.bonusOf(uid) ?? cornerArrivalBonusSteps,
      ),
      CornerResultMark.together => CornerCopy.resultTogether(
        name,
        c.bonusOf(uid),
      ),
      CornerResultMark.left => CornerCopy.resultLeft,
      CornerResultMark.lost =>
        c.theyLeft(uid)
            ? CornerCopy.resultTheyLeftMissed(name)
            : c.theyDone(uid)
            ? CornerCopy.resultTheyArrived(name)
            : CornerCopy.resultNone(name),
    };
    final when = weekLabel(c.weekStart);
    if (when.isEmpty) return rest;
    return '$when · $rest';
  }

  static String weekLabel(String weekStart) {
    final parts = weekStart.split('-');
    if (parts.length != 3) return '';
    final year = int.tryParse(parts[0]) ?? 2000;
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (month == null || day == null || month < 1 || month > 12) return '';
    return DateFormat(
      'd MMM',
      L10n.current.localeName,
    ).format(DateTime(year, month, day)).replaceAll('.', '');
  }
}

/// Aba Desafio: o que está valendo agora e o que já fechou.
class CornerScoreboard {
  final List<CornerChallenge> open;
  final List<CornerResult> closed;
  final int won;
  final int together;
  final int lost;

  const CornerScoreboard({
    required this.open,
    required this.closed,
    required this.won,
    required this.together,
    required this.lost,
  });

  bool get isEmpty => open.isEmpty && closed.isEmpty;

  static CornerScoreboard of(Iterable<CornerChallenge> mine, String uid) {
    final home = CornerHomePick.of(mine, uid);
    final open = <CornerChallenge>[];
    if (home != null) open.add(home);
    for (final c in mine) {
      if (!c.isOpen || c.iLeft(uid)) continue;
      if (home != null && c.id == home.id) continue;
      open.add(c);
    }

    final closed = <CornerResult>[];
    for (final c in mine) {
      final result = CornerResult.settle(c, uid);
      if (result != null) closed.add(result);
    }
    closed.sort((a, b) {
      final byWeek = b.challenge.sortDay.compareTo(a.challenge.sortDay);
      if (byWeek != 0) return byWeek;
      return b.challenge.id.compareTo(a.challenge.id);
    });

    var won = 0;
    var together = 0;
    var lost = 0;
    for (final r in closed) {
      switch (r.mark) {
        case CornerResultMark.together:
          won++;
          together++;
        case CornerResultMark.won:
          won++;
        case CornerResultMark.lost:
        case CornerResultMark.left:
          lost++;
      }
    }
    return CornerScoreboard(
      open: open,
      closed: closed,
      won: won,
      together: together,
      lost: lost,
    );
  }
}

/// Home só mostra o desafio vivo — o que fechou fica na aba Desafio.
class CornerHomePick {
  static CornerChallenge? of(Iterable<CornerChallenge> mine, String uid) {
    CornerChallenge? incoming;
    CornerChallenge? active;
    CornerChallenge? outgoing;
    for (final c in mine) {
      if (!c.isCurrent || c.isClosed || c.iLeft(uid)) continue;
      if (c.status == CornerStatus.pending && c.iAmOpponent(uid)) {
        incoming ??= c;
      } else if (c.status == CornerStatus.active) {
        active ??= c;
      } else if (c.status == CornerStatus.pending && c.iAmChallenger(uid)) {
        outgoing ??= c;
      }
    }
    // O desafio valendo vem antes: com ele, convites novos nem podem ser aceitos.
    return active ?? incoming ?? outgoing;
  }
}

/// Revanche: o último desafio fechado com [peerId] foi uma derrota minha.
bool cornerIsRevenge(
  Iterable<CornerChallenge> mine,
  String uid,
  String peerId,
) {
  CornerResult? last;
  for (final c in mine) {
    if (!c.involves(peerId)) continue;
    final r = CornerResult.settle(c, uid);
    if (r == null) continue;
    if (last == null || c.sortDay.compareTo(last.challenge.sortDay) > 0) {
      last = r;
    }
  }
  return last?.mark == CornerResultMark.lost;
}
