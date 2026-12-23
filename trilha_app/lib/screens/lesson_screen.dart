import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/bible_canonical_groups.dart';
import '../data/curated_trails.dart';
import '../data/mission_study.dart';
import '../l10n/app_language.dart';
import '../data/question_bank.dart';
import '../data/season_walk_catalog.dart';
import '../data/trail_art.dart';
import '../data/trail_repository.dart';
import '../models/scene_score.dart';
import '../models/steps_rules.g.dart';
import '../models/difficulty.dart';
import '../models/scene_takeaway.dart';
import '../models/corner_challenge.dart';
import '../models/study_room.dart';
import '../models/trail.dart';
import '../services/plus_log.dart';
import '../services/analytics_service.dart';
import '../services/backend_service.dart';
import '../services/bible_service.dart';
import '../services/content_catalog_service.dart';
import '../services/corner_service.dart';
import '../services/progress_service.dart';
import '../widgets/stage_lead_text.dart';
import '../widgets/bonus_intro.dart';
import '../services/room_service.dart';
import '../services/session_composer.dart';
import '../services/sound_service.dart';
import '../services/subscription_service.dart';
import 'paywall_screen.dart';
import '../theme/app_theme.dart';
import '../utils/plus_access.dart';
import '../utils/appearance.dart';
import '../utils/difficulty_visuals.dart';
import '../utils/day_phase.dart';
import '../utils/layout_utils.dart';
import '../utils/palco_verse.dart';
import '../utils/trail_progress.dart';
import '../widgets/anan_speech.dart';
import '../widgets/anan_guide.dart';
import '../utils/guest_gate.dart';
import '../widgets/postcard.dart';
import '../widgets/act_feel.dart';
import '../widgets/app_sheet.dart';
import '../widgets/free_slot_gate.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/cloud_mascot.dart';
import '../services/advent_prize_service.dart';
import '../services/scene_checkpoint_service.dart';
import '../widgets/scene_study_panel.dart';
import '../widgets/exercise_feedback_dialog.dart';
import '../widgets/today_facts.dart';
import '../widgets/share_insight_card.dart';
import '../widgets/postcard_share.dart';
import '../widgets/today_stage.dart';
import '../widgets/exercise_panel.dart';
import '../widgets/lamps_bar.dart';
import '../widgets/brand_flip_card.dart';
import '../widgets/stage_plate.dart';
import '../widgets/ui_primitives.dart';
import '../widgets/immersive_background.dart';
import '../widgets/top_bar.dart';
import '../widgets/verse_fill_panel.dart';
import '../widgets/mission_listen_button.dart';
import '../screens/celebration_screen.dart';
import '../screens/main_shell.dart';
import '../services/tts_service.dart';
import '../widgets/set_piece.dart';
import '../widgets/verse_study_sheet.dart';
import '../widgets/atlas_sheets.dart';
import '../widgets/stage_tag.dart';
import '../screens/difficulty_picker_screen.dart';

/// Sessão única: entrada → atos → (micro) → insight → (prática) → saída.
/// Estudo longo pré-quiz removido ([docs/SESSAO_TREINO.md]).
enum _Phase { intro, quiz, micro, insight, life }

/// O Anan chamando: na primeira vez (ensina o toque) ou quando a pessoa
/// travou (erro, ou parada há um tempo).
enum _AnanCall { none, teach, stuck }

/// O que a pessoa escolheu na ajuda do Anan e precisa voltar para a cena.

class LessonScreen extends StatefulWidget {
  final String missionSlug;
  final bool practiceMode;
  final bool skipTrailLock;
  final Mission? missionOverride;
  final List<String>? questionIdsOverride;

  /// Lição que só o Peregrino+ abre (revisões, reforço). A checagem mora
  /// aqui também — não só no botão que empurra a rota.
  final bool requiresPlus;

  /// O fluxo que abriu a cena já decidiu o Peregrino+ (Caminhada: dias
  /// 1–3 grátis, 4+ conferido na tela da temporada; tentar de novo a cena
  /// que acabou de passar pela trava).
  final bool plusGateDone;

  /// Laboratório: pula intro/gestos e abre na placa Hoje (insight).
  final bool startAtInsight;

  /// Laboratório: mostra o slide do postal mesmo em prática (só UI).
  final bool previewPostal;

  /// Cena aberta pelo Advento (ou outra temporada): a celebração volta
  /// para a temporada e não oferece a próxima cena de outra trilha.
  final bool fromSeasonWalk;

  /// Cena aberta pelo grupo (propósito ou estudo da semana): conta no
  /// grupo, não na trilha de origem ([ProgressService.borrowedMissions]).
  final bool fromGroup;

  const LessonScreen({
    super.key,
    required this.missionSlug,
    this.practiceMode = false,
    this.skipTrailLock = false,
    this.missionOverride,
    this.questionIdsOverride,
    this.requiresPlus = false,
    this.plusGateDone = false,
    this.startAtInsight = false,
    this.previewPostal = false,
    this.fromSeasonWalk = false,
    this.fromGroup = false,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen>
    with SingleTickerProviderStateMixin {
  final _repo = TrailRepository();
  Mission? _baseMission;
  Mission? _mission;
  String? _trailSlug;

  /// "Novo Testamento › Mateus › Cena 3" — onde a pessoa está, na entrada.
  String? _address;

  /// A cena veio pela própria trilha (não Caminhada, grupo ou Desafio).
  bool _choosesTrail = false;

  /// Toque duplo no Continuar: celebração e Bônus valem uma vez só.
  bool _celebrationPushed = false;
  bool _microDone = false;
  List<String> _pickedIds = [];
  List<Exercise> _exercises = [];
  String _closingInsight = '';
  bool _celebrationForced = false;
  bool _mistakeInSession = false;
  bool _reviewInserted = false;
  DifficultyMeta? _difficultyMeta;

  _Phase _phase = _Phase.intro;
  int _questionIndex = 0;
  String? _selected;
  bool? _isCorrect;
  int _combo = 0;

  /// Último acerto foi de primeira (o card mostra o ×N da bônus).
  bool _lastFirstTry = false;

  /// Tela "Bônus!" antes da pergunta bônus.
  bool _bonusIntro = false;

  /// Acertos depois de errar (in loco ou na volta do fim): +5 cada.
  int _lateRights = 0;

  /// Pergunta bônus: null = não apareceu; true/false = acertou ou não.
  BonusResult? _bonus;

  /// Erros no ato atual: o 1º pede tentar de novo; o 2º oferece pular
  /// (a pergunta volta no fim da cena, sem revelar a resposta).
  int _wrongsHere = 0;

  /// O veredito atual oferece pular para o fim da cena.
  bool _skipNow = false;

  /// O veredito atual revela a resposta — só no erro da volta no fim.
  bool _revealNow = false;

  /// Atos que são a volta de uma pergunta pulada — não contam no placar.
  final Set<int> _requeuedSlots = {};

  DateTime? _actStartedAt;
  bool _showFeedback = false;
  bool _busy = false;
  int _lamps = ProgressService.maxLamps;

  /// Uma lâmpada por pergunta da cena + [ProgressService.spareLamps] de
  /// folga (a revisão extra não acende outra). Todo erro apaga uma.
  int _lampCount = ProgressService.maxLamps;
  bool _hintUsed = false;
  Set<String> _eliminated = {};

  _AnanCall _ananCall = _AnanCall.none;

  /// Guia do Anan: entrada (palco, Estudar, Ouvir, Começar) e 1ª pergunta
  /// (barra, palco, Anan). Uma vez por conta (users/{uid}.sceneGuideSeen).
  bool _guideOn = false;
  bool _guideRunning = false;

  /// Guia aberto agora: camada no topo do Stack da cena (não rota), para o
  /// toque no alvo vivo chegar no elemento de verdade.
  _GuideRun? _guideRun;

  /// O Anan da pergunta chama durante a fala dele no guia.
  bool _guideBeckon = false;

  /// Guia: cada mudança desvira a carta da entrada (volta à frente).
  int _stageFlip = 0;
  final _gIntroAnan = GlobalKey();
  final _gIntroBubble = GlobalKey();
  final _gBubble = GlobalKey();
  final _gIntroStage = GlobalKey();
  final _gIntroStudy = GlobalKey();
  final _gIntroListen = GlobalKey();
  final _gIntroStart = GlobalKey();
  final _gBar = GlobalKey();
  final _gBoard = GlobalKey();
  final _gAnswers = GlobalKey();
  final _gAnan = GlobalKey();
  Timer? _ananIdle;
  static const _ananIdleAfter = Duration(seconds: 18);
  bool _outOfLamps = false;

  /// Índice da lâmpada que acabou de apagar — flash vermelho no HUD.
  int? _lampFlashOff;

  /// Primeira tentativa de cada ato (true acertou, false errou): placar,
  /// bônus e revisão contam só ela.
  final Map<int, bool> _results = {};

  /// Atos acertados depois de errar (na hora ou na volta do fim): a barra
  /// pinta de verde, porque o custo do erro já saiu nas lâmpadas.
  final Set<int> _solved = {};

  /// "Acertou!" em cena por um instante antes do próximo ato.
  final bool _insightOnConnect = false;

  late final AnimationController _impactFlash;
  bool _impactPositive = true;

  /// Dificuldade com que a cena foi montada — o ponto de parada só vale
  /// para a mesma (trocar o modo recomeça a cena).
  String _checkpointDifficulty = '';

  /// Cena comum (não prática, laboratório nem lista pronta): guarda o
  /// ponto de parada e volta nele.
  bool get _resumable =>
      !widget.practiceMode &&
      widget.questionIdsOverride == null &&
      widget.missionOverride == null &&
      !widget.startAtInsight;

  /// Flags de entrada da parada desta cena (ver [_load]): quem volta pelo
  /// cartão "cena parada" entra pela rota comum, sem elas.
  bool _resumedSkipLock = false;
  bool _resumedPlusGate = false;
  bool _resumedSeasonWalk = false;
  bool _resumedGroup = false;

  /// Volta a uma cena parada no meio. Quem já começou a cena termina a
  /// cena, mesmo que a trilha tenha virado Peregrino+ depois (Panorama).
  /// A cena seguinte pede o Plus normalmente.
  bool _resumedMidScene = false;

  /// A parada retomada começou com a cena livre do Peregrino+ (ver
  /// [SceneCheckpoint.plusFreeAtStart]).
  bool _resumedPlusFree = false;

  /// Esta cena começou livre do Peregrino+ (vai na parada).
  bool _plusFreeAtStart = false;

  bool get _skipTrailLock => widget.skipTrailLock || _resumedSkipLock;
  bool get _plusGateDone => widget.plusGateDone || _resumedPlusGate;
  bool get _fromSeasonWalk => widget.fromSeasonWalk || _resumedSeasonWalk;
  bool get _fromGroup => widget.fromGroup || _resumedGroup;

  /// Cena feita fora da própria trilha: conta só onde foi feita.
  bool get _outsideTrail => _fromSeasonWalk || _fromGroup;

  void _saveCheckpoint() {
    if (!_resumable || _exercises.isEmpty || _questionIndex <= 0) return;
    unawaited(
      SceneCheckpointService.instance.save(
        SceneCheckpoint(
          missionSlug: widget.missionSlug,
          difficulty: _checkpointDifficulty,
          pickedIds: _pickedIds,
          exerciseIds: _exercises.map((e) => e.id).toList(),
          index: _questionIndex,
          results: Map.of(_results),
          solved: Set.of(_solved),
          requeued: Set.of(_requeuedSlots),
          lamps: _lamps,
          late: _lateRights,
          mistake: _mistakeInSession,
          reviewInserted: _reviewInserted,
          savedAtMs: DateTime.now().millisecondsSinceEpoch,
          skipTrailLock: _skipTrailLock,
          plusGateDone: _plusGateDone,
          fromSeasonWalk: _fromSeasonWalk,
          fromGroup: _fromGroup,
          plusFreeAtStart: _plusFreeAtStart,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _impactFlash = AnimationController(vsync: this, duration: AppMotion.gentle);
    _load();
    // Advento: a cena do dia vale como prova do prêmio (o servidor confere).
    if (!widget.practiceMode) {
      unawaited(AdventPrizeService.instance.sceneOpened(widget.missionSlug));
    }
  }

  @override
  void dispose() {
    _impactFlash.dispose();
    _ananIdle?.cancel();
    TtsService.instance.stop();
    super.dispose();
  }

  /// A cena pode abrir pelo lado do Peregrino+? Sim com o Plus, na
  /// amostra (1ª cena da trilha) ou quando quem paga a liberou: o líder no
  /// estudo da semana do grupo, o par na Travessia. Uma cena por vez — a
  /// seguinte da trilha volta a pedir o Plus.
  Future<bool> _plusAllows(
    Trail trail, {
    CornerChallenge? corner,
    StudyRoom? roomStudy,
  }) async {
    if (!PlusAccess.trailIsPlus(trail)) return true;
    final slug = widget.missionSlug;
    if (!PlusAccess.missionNeedsPlus(trail, slug)) {
      PlusLog.log(
        'trava',
        'trilha temática ${trail.slug} · cena $slug: amostra grátis (1ª cena)',
      );
      return true;
    }
    if (context.read<SubscriptionService>().plusFeaturesOpen) {
      PlusLog.log(
        'trava',
        'trilha temática ${trail.slug} · cena $slug: Plus aberto, liberada',
      );
      return true;
    }
    final backend = context.read<BackendService>();
    final uid = backend.uid;
    final grantor = roomStudy != null
        ? (id: roomStudy.ownerId, name: roomStudy.ownerName)
        : corner != null && uid != null
        ? (id: corner.peerId(uid), name: corner.peerName(uid))
        : null;
    if (grantor == null || grantor.id.isEmpty || grantor.id == uid) {
      PlusLog.log(
        'trava',
        'trilha temática ${trail.slug} · cena $slug: sem Plus, paywall',
      );
      return false;
    }
    final granted = await backend.pilgrimHasPlus(grantor.id);
    PlusLog.log(
      'trava',
      'trilha temática ${trail.slug} · cena $slug: '
          '${roomStudy != null ? 'estudo do grupo' : 'Travessia'} de '
          '${PlusLog.shortUid(grantor.id)} — '
          '${granted ? 'tem Plus, liberada' : 'sem Plus, paywall'}',
    );
    if (granted && mounted) {
      unawaited(
        showAppToastFor(
          context,
          message: context.l10n.lessonPlusGrantedBy(grantor.name),
          glyph: CinematicGlyph.gift,
          tone: AppToastTone.accent,
        ),
      );
    }
    return granted;
  }

  Future<void> _load() async {
    // Visitante que já fez a 1ª cena: cena nova só com conta. A tela de
    // salvar toma o lugar da cena; "Agora não" volta para onde estava.
    if (GuestGate.blocksScene(
      context,
      missionSlug: widget.missionSlug,
      practice: widget.practiceMode,
    )) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(
          context,
        ).pushReplacement(GuestGate.saveRoute(context, reason: 'scene'));
      });
      return;
    }
    if (widget.requiresPlus) {
      final open = context.read<SubscriptionService>().plusFeaturesOpen;
      PlusLog.log(
        'trava',
        'cena ${widget.missionSlug} exige Plus: ${open ? 'liberada' : 'paywall'}',
      );
    }
    if (widget.requiresPlus &&
        !context.read<SubscriptionService>().plusFeaturesOpen) {
      // Ainda no initState: navega só depois do primeiro frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => const PaywallScreen(source: 'lesson_gate'),
          ),
        );
      });
      return;
    }
    await ContentCatalogService.instance.ensureLoaded();
    if (!mounted) return;
    final progress = context.read<ProgressService>();

    Mission? mission = widget.missionOverride;
    String? trailSlug;
    String? moduleTitle;
    String? address;

    if (mission != null) {
      trailSlug = 'genesis-1-11';
      moduleTitle = 'A Criação';
    } else {
      mission = await _repo.getMissionBySlug(widget.missionSlug);
      trailSlug = await _repo.getTrailSlugForMission(widget.missionSlug);
      if (trailSlug != null) {
        final trail = await _repo.getTrailBySlug(trailSlug);
        if (trail != null) {
          // Endereço da entrada: coleção › trilha › Cena N.
          final n = trail.missionSlugs.indexOf(widget.missionSlug);
          if (n >= 0 && mounted) {
            address = context.l10n.sceneAddress(
              trail.journey.label,
              trail.localizedTitle,
              n + 1,
            );
          }
          for (final mod in trail.modules) {
            if (mod.missions.any((m) => m.slug == widget.missionSlug)) {
              moduleTitle = mod.localizedTitle;
              break;
            }
          }
        }
      }
    }

    if (!mounted) return;
    if (mission == null) {
      Navigator.of(context).pop();
      return;
    }

    // Após seed, o pull completo de 8k pode demorar — baixa só a trilha (ou o banco emprestado).
    final bankTrail = (mission.bankTrailSlug ?? '').trim().isNotEmpty
        ? mission.bankTrailSlug
        : trailSlug;
    if (bankTrail != null && bankTrail.isNotEmpty) {
      await ContentCatalogService.instance.ensureTrailBank(bankTrail);
      if (!mounted) return;
    }
    // Síntese de A Promessa: perguntas do app, postas no banco agora.
    final curatedIds = await CuratedTrails.prepareQuestions(mission.slug);
    if (!mounted) return;

    // Cena parada no meio: já passou pela trava quando começou. Volta com
    // as mesmas flags de entrada (Caminhada, Desafio, grupo, repetir).
    if (_resumable) {
      final parked = await SceneCheckpointService.instance.load(
        widget.missionSlug,
      );
      if (!mounted) return;
      if (parked != null) {
        _resumedSkipLock = parked.skipTrailLock;
        _resumedPlusGate = parked.plusGateDone;
        _resumedSeasonWalk = parked.fromSeasonWalk;
        _resumedGroup = parked.fromGroup;
        _resumedPlusFree = parked.plusFreeAtStart;
        _resumedMidScene = true;
      }
    }
    if (_skipTrailLock) {
      PlusLog.log(
        'trava',
        'cena ${widget.missionSlug} aberta por fluxo próprio '
            '(Caminhada, repetir): trava de trilha não se aplica',
      );
    }
    // Deep link / rota direta: não deixa pular unlock de trilha ou passo.
    // Caminhada, repetir, estudo do grupo e Travessia ativa já autorizaram
    // a cena — a trava de progresso não se aplica. A do Peregrino+ sim.
    final corner = widget.practiceMode
        ? null
        : context.read<CornerService>().challengeOpening(widget.missionSlug);
    final roomStudy = widget.practiceMode
        ? null
        : context.read<RoomService>().roomStudying(widget.missionSlug);
    // Reserva depois do seletor: ver bloco abaixo.
    String? pendingTrailReserve;
    if (!widget.practiceMode &&
        widget.missionOverride == null &&
        trailSlug != null) {
      final trails = await _repo.getTrails();
      if (!mounted) return;
      final trail = trails.where((t) => t.slug == trailSlug).firstOrNull;
      if (trail != null) {
        final visibleCompleted = progress.completedMissionsForTrail(
          trailSlug: trail.slug,
          missionSlugs: trail.missionSlugs,
        );
        final alreadyDone = visibleCompleted.contains(widget.missionSlug);
        // Feita só por empréstimo (A Promessa via cena de origem) não fura
        // a trava do Plus: o progresso mostra, mas jogar aqui pede Plus.
        final playedHere =
            alreadyDone &&
            !progress.borrowedMissions.contains(widget.missionSlug);
        if (!_skipTrailLock && corner == null && roomStudy == null) {
          final unlockedTrail = TrailProgress.isTrailUnlocked(
            trail,
            trails,
            visibleCompleted,
            clearedTrailModes: progress.clearedTrailModes,
          );
          final unlockedMission = TrailProgress.isMissionUnlocked(
            widget.missionSlug,
            trail.missionSlugs,
            visibleCompleted,
          );
          if (!unlockedTrail || (!unlockedMission && !alreadyDone)) {
            await showAppToastFor(
              context,
              message: context.l10n.lessonLocked,
              glyph: CinematicGlyph.lock,
              tone: AppToastTone.warn,
            );
            if (!mounted) return;
            Navigator.of(context).pop();
            return;
          }
        }
        // Trilha temática: da 2ª cena em diante só com o Peregrino+, em
        // qualquer caminho (mapa, Home, deep link, grupo, Travessia). Fica
        // de fora o que o fluxo já decidiu (Caminhada, [requiresPlus]), a
        // cena já feita, que sempre se pode repetir, e a cena parada no
        // meio que começou livre (a trilha virou Plus depois). A parada que
        // passou pela trava com o Plus confere de novo: o Plus pode ter
        // acabado.
        final freeNow =
            !PlusAccess.trailIsPlus(trail) ||
            !PlusAccess.missionNeedsPlus(trail, widget.missionSlug);
        final resumedFree = _resumedMidScene && _resumedPlusFree;
        _plusFreeAtStart = freeNow || resumedFree;
        if (resumedFree && !_plusGateDone) {
          PlusLog.log(
            'trava',
            'cena ${widget.missionSlug} parada no meio: termina sem a trava '
                'do Peregrino+',
          );
        }
        if (!_plusGateDone &&
            !resumedFree &&
            !widget.requiresPlus &&
            !playedHere &&
            !await _plusAllows(trail, corner: corner, roomStudy: roomStudy)) {
          if (!mounted) return;
          await Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const PaywallScreen(source: 'trail'),
            ),
          );
          return;
        }
        if (!mounted) return;
        // Cena aberta pela própria trilha: conta para Minhas trilhas e
        // pede a vaga do grátis. Fica de fora o que outro fluxo abriu
        // (Caminhada, grupo, Desafio).
        _choosesTrail =
            !_skipTrailLock &&
            !_plusGateDone &&
            !widget.requiresPlus &&
            corner == null &&
            roomStudy == null;
        if (_choosesTrail &&
            !alreadyDone &&
            // Jogar cena não feita conta a vaga, mesmo em trilha
            // concluída: o mapa já pode ter zerado o modo seguinte.
            !await ensureFreeSlotAllows(
              context,
              trail,
              trails: trails,
              reopening: true,
            )) {
          return;
        }
        if (!mounted) return;
        // Reserva depois do seletor (abaixo): voltar no modo não grava a vaga.
        if (_choosesTrail && !alreadyDone) {
          pendingTrailReserve = trail.slug;
        }
      }
    }

    final usesBank = QuestionBank.instance.hasBankForTrail(bankTrail);

    Trail? trailForMode;
    if (usesBank && bankTrail != null) {
      if ((mission.bankTrailSlug ?? '').isEmpty) {
        if (!mounted) return;
        final ok = await DifficultyPickerScreen.ensureSelected(
          context,
          trailSlug: bankTrail,
        );
        if (!mounted) return;
        if (!ok) {
          Navigator.of(context).pop();
          return;
        }
      }
      trailForMode = await _repo.getTrailBySlug(bankTrail);
      if (!mounted) return;
      await context.read<ProgressService>().advancePastClearedMode(
        bankTrail,
        missionSlugs: trailForMode?.missionSlugs ?? const [],
      );
    }

    if (!mounted) return;
    // Grátis: a vaga fecha só depois do seletor (quando houver). Sem banco,
    // fecha aqui — a intro já está no ar.
    final reserveSlug = pendingTrailReserve;
    if (reserveSlug != null) {
      await progress.reserveTrailChoice(reserveSlug);
      if (!mounted) return;
    }
    final freshProgress = context.read<ProgressService>();
    final diffNow = (bankTrail == null || bankTrail.isEmpty)
        ? ''
        : (freshProgress.difficultyForScene(bankTrail, widget.missionSlug) ??
              '');
    final saved = _resumable
        ? await SceneCheckpointService.instance.load(widget.missionSlug)
        : null;
    if (!mounted) return;
    final resume = saved != null && saved.difficulty == diffNow ? saved : null;
    final slugs = trailForMode?.missionSlugs ?? const <String>[];
    var sceneIndex = slugs.indexOf(mission.slug);
    if (sceneIndex < 0) sceneIndex = slugs.indexOf(widget.missionSlug);
    final plan = await SessionComposer.compose(
      mission: mission,
      missionSlug: widget.missionSlug,
      trailSlug: bankTrail ?? trailSlug,
      moduleTitle: moduleTitle,
      usesBank: usesBank,
      progress: freshProgress,
      practiceMode: widget.practiceMode,
      questionIdsOverride:
          widget.questionIdsOverride ??
          (resume != null && resume.pickedIds.isNotEmpty
              ? resume.pickedIds
              : curatedIds),
      sceneIndex: sceneIndex,
    );

    if (!mounted) return;

    if (plan.isEmpty) {
      await _showLoadError();
      if (!mounted) return;
      Navigator.of(context).pop();
      return;
    }

    // Volta na pergunta onde parou: mesmas perguntas, na mesma ordem.
    // Faltou alguma (banco mudou, revisão extra) → recomeça do início.
    List<Exercise>? restored;
    if (resume != null) {
      final byId = {for (final e in plan.acts) e.id: e};
      final list = <Exercise>[];
      for (final id in resume.exerciseIds) {
        var e = byId[id];
        // A revisão extra não está no plano: busca a mesma pergunta no banco.
        if (e == null && resume.reviewInserted && id.isNotEmpty) {
          final q = QuestionBank.instance.bankQuestionsCacheOrEmpty
              .where((q) => q.id == id)
              .firstOrNull;
          if (q != null) {
            e = await PalcoVerse.hydrate(
              PalcoVerse.apply(SessionComposer.fromBankQuestion(q)),
            );
            if (!mounted) return;
          }
        }
        if (e == null) {
          list.clear();
          break;
        }
        list.add(e);
      }
      if (list.isNotEmpty && resume.index < list.length) restored = list;
    }
    if (saved != null && restored == null) {
      unawaited(SceneCheckpointService.instance.clear(widget.missionSlug));
      // Parada descartada (outro modo, perguntas mudaram): a cena recomeça
      // como aberta agora; as marcas de entrada da parada (grupo,
      // Caminhada) não valem para ela.
      _resumedGroup = false;
      _resumedSeasonWalk = false;
      _resumedMidScene = false;
      _resumedPlusFree = false;
    }

    final hooks = await _resolveHooks(mission, acts: plan.acts);
    if (!mounted) return;
    AnalyticsService.instance.logLessonStart(
      missionSlug: widget.missionSlug,
      trailSlug: trailSlug,
      difficulty: plan.difficultyMeta?.difficulty.id,
    );

    setState(() {
      _baseMission = mission!;
      _trailSlug = trailSlug;
      _address = address;
      _pickedIds = plan.bankQuestionIds;
      _exercises = restored ?? List<Exercise>.from(plan.acts);
      _checkpointDifficulty = diffNow;
      _closingInsight = plan.insight;
      _celebrationForced = false;
      _mistakeInSession = false;
      _reviewInserted = false;
      _difficultyMeta = plan.difficultyMeta;
      _lampCount =
          plan.acts.where((e) => !e.type.isRevealOnly).length.clamp(1, 99) +
          ProgressService.spareLamps;
      _lamps = _lampCount;
      if (restored != null && resume != null) {
        _questionIndex = resume.index;
        _results
          ..clear()
          ..addAll(resume.results);
        _solved
          ..clear()
          ..addAll(resume.solved);
        _requeuedSlots
          ..clear()
          ..addAll(resume.requeued);
        _mistakeInSession = resume.mistake;
        _reviewInserted = resume.reviewInserted;
        _lateRights = resume.late;
        // Zero lâmpadas fica zero: a cena salva sem lâmpada acabou.
        _lamps = resume.lamps.clamp(0, _lampCount);
        _outOfLamps = _lamps == 0;
      }
      // Lab: vai direto à placa Hoje quando há frase; senão cai na intro.
      _phase = widget.startAtInsight && plan.insight.trim().isNotEmpty
          ? _Phase.insight
          : _Phase.intro;
      _mission = Mission(
        slug: mission.slug,
        title: mission.localizedTitle,
        subtitle: context.l10n.lessonDuration,
        intro: mission.localizedIntro,
        type: mission.type,
        questions: mission.questions,
        exercises: plan.acts,
        objective: mission.localizedObjective,
        centralInsight: plan.insight.isNotEmpty ? plan.insight : null,
        hookRef: hooks.ref,
        hookVerse: hooks.verse,
        hookNote: hooks.note,
        echoQuestion: mission.localizedEchoQuestion,
        hookThread: hooks.thread,
        bankSection: mission.bankSection,
        bankTrailSlug: mission.bankTrailSlug,
      );
    });
    if (!mounted) return;
    // Eco usa o título PT canônico (persistência), não o overlay.
    unawaited(freshProgress.clearEchoIfArrived(mission.title));
    if (mission.isBoss) unawaited(_openCrossing(mission));
    _guideOn =
        restored == null && _guideWanted(freshProgress, isBoss: mission.isBoss);
    if (restored != null && _outOfLamps) {
      // Saiu depois de apagar a última lâmpada: a cena fecha como falha,
      // sem voltar a uma pergunta que não aceita mais resposta.
      _startQuiz();
      _finishLesson(forced: true);
      return;
    }
    if (restored != null) {
      // Retomada vai direto à pergunta: o palco já foi lido.
      _startQuiz();
      unawaited(
        AnalyticsService.instance.logEvent('lesson_resume', {
          'mission': widget.missionSlug,
          'index': _questionIndex,
        }),
      );
      unawaited(
        showAppToastFor(
          context,
          message: context.l10n.lessonResumeToast(
            _questionIndex + 1,
            _itemCount,
          ),
          glyph: CinematicGlyph.lamp,
          // Voltar à cena é boa notícia: Anan alegre, não o triste da lâmpada.
          face: CloudFace.feliz,
        ),
      );
    }
    // Quem fez a demonstração do onboarding já viu um palco: a entrada
    // fica sem guia; o da 1ª pergunta (passos, lâmpadas, gesto) continua.
    if (_guideOn &&
        _phase == _Phase.intro &&
        !freshProgress.takeSkipSceneIntroGuide()) {
      unawaited(_runIntroGuide());
    }
  }

  /// Quem não tem o check do guia passa por ele — fora da Travessia, do
  /// laboratório e da revisão. Com conta, só depois de a nuvem chegar
  /// (o check pode estar lá, vindo de outro aparelho).
  bool _guideWanted(ProgressService progress, {required bool isBoss}) {
    if (isBoss || widget.practiceMode || widget.startAtInsight) return false;
    if (progress.sceneGuideReplay) return true;
    if (progress.sceneGuideSeen) return false;
    return progress.canPersistCloud || GuestGate.isGuest(context);
  }

  /// Espera a tela assentar (entrada animada) antes de medir os alvos.
  Future<bool> _guideSettle(Duration wait) async {
    await Future<void>.delayed(wait);
    if (!mounted || !_guideOn || _guideRunning) return false;
    final route = ModalRoute.of(context);
    // Outra folha por cima (Travessia, aviso): o guia não disputa.
    return route?.isCurrent ?? false;
  }

  void _logGuide(String part, String step, int index) {
    unawaited(
      AnalyticsService.instance.logEvent('scene_guide_step', {
        'mission_slug': widget.missionSlug,
        'part': part,
        'step': step,
        'index': index,
      }),
    );
  }

  Future<void> _endGuide(String part, AnanGuideEnd end) async {
    unawaited(
      AnalyticsService.instance.logEvent('scene_guide_end', {
        'mission_slug': widget.missionSlug,
        'part': part,
        'skipped': end == AnanGuideEnd.skipped ? 1 : 0,
      }),
    );
    if (end == AnanGuideEnd.skipped || part == 'quiz') {
      _guideOn = false;
      if (!mounted) return;
      await context.read<ProgressService>().markSceneGuideSeen();
    }
  }

  Future<AnanGuideEnd> _showGuide(_GuideRun run) {
    setState(() => _guideRun = run);
    return run.done.future;
  }

  void _finishGuide(AnanGuideEnd end) {
    final run = _guideRun;
    if (run == null) return;
    setState(() => _guideRun = null);
    if (!run.done.isCompleted) run.done.complete(end);
  }

  /// Entrada da cena: o Anan retoma a conversa e mostra o palco.
  Future<void> _runIntroGuide() async {
    if (!await _guideSettle(const Duration(milliseconds: 650))) return;
    if (!mounted || _phase != _Phase.intro) return;
    final l10n = context.l10n;
    final progress = context.read<ProgressService>();
    final steps = [
      AnanGuideStep(
        id: 'hello',
        target: _gIntroAnan,
        text: l10n.lessonGuideHello,
      ),
      // Os da entrada são vivos: o toque faz a coisa de verdade (virar o
      // palco, abrir Estudar, ouvir) e Começar começa.
      AnanGuideStep(
        id: 'stage',
        target: _gIntroStage,
        text: l10n.lessonGuideStage,
        live: true,
      ),
      AnanGuideStep(
        id: 'study',
        target: _gIntroStudy,
        text: l10n.lessonGuideStudy,
        live: true,
      ),
      AnanGuideStep(
        id: 'listen',
        target: _gIntroListen,
        text: l10n.lessonGuideListen,
        live: true,
      ),
      AnanGuideStep(
        id: 'start',
        target: _gIntroStart,
        text: l10n.lessonGuideStart,
        live: true,
      ),
    ].where((s) => s.target?.currentContext != null).toList();
    if (steps.isEmpty) return;
    // Estudar entra no guia: o aviso solto de Strong não precisa vir depois.
    if (steps.any((s) => s.id == 'study')) {
      unawaited(progress.markStrongTeachOffered());
    }
    _guideRunning = true;
    final end = await _showGuide(
      _GuideRun(
        part: 'intro',
        steps: steps,
        speaker: _gIntroAnan,
        bubble: _gIntroBubble,
        onStep: (i) {
          _logGuide('intro', steps[i].id, i);
          // Saiu do palco: a carta volta para a frente (Estudar e o texto
          // moram nela).
          if (mounted && steps[i].id != 'stage') {
            setState(() => _stageFlip++);
          }
        },
      ),
    );
    _guideRunning = false;
    if (!mounted) return;
    await _endGuide('intro', end);
  }

  /// Fala do guia sobre as respostas: muda com o gesto da pergunta.
  String _guideAnswersText(Exercise ex) {
    final l10n = context.l10n;
    return switch (ex.type) {
      ExerciseType.trueFalse => l10n.lessonGuideAnswersTrueFalse,
      ExerciseType.order => l10n.lessonGuideAnswersOrder,
      ExerciseType.match ||
      ExerciseType.connect => l10n.lessonGuideAnswersPairs,
      ExerciseType.complete ||
      ExerciseType.tap ||
      ExerciseType.findInText => l10n.lessonGuideAnswersWord,
      ExerciseType.classify => l10n.lessonGuideAnswersClassify,
      _ => l10n.lessonGuideAnswersChoice,
    };
  }

  /// 1ª pergunta: passos e lâmpadas, o palco, as respostas e o Anan.
  Future<void> _runQuizGuide() async {
    if (!await _guideSettle(const Duration(milliseconds: 800))) return;
    if (!mounted || _phase != _Phase.quiz || _questionIndex != 0) return;
    if (_selected != null || _showFeedback) return;
    final l10n = context.l10n;
    final steps = [
      AnanGuideStep(id: 'bar', target: _gBar, text: l10n.lessonGuideBar),
      AnanGuideStep(id: 'board', target: _gBoard, text: l10n.lessonGuideBoard),
      AnanGuideStep(
        id: 'answers',
        target: _gAnswers,
        text: _guideAnswersText(_exercise),
      ),
      if (_ananHelps)
        // Vivo: o toque no Anan abre a folha de ajuda de verdade.
        AnanGuideStep(
          id: 'anan',
          target: _gAnan,
          text: l10n.lessonGuideHelp,
          live: true,
        ),
    ].where((s) => s.target?.currentContext != null).toList();
    if (steps.isEmpty) return;
    _ananIdle?.cancel();
    _guideRunning = true;
    final end = await _showGuide(
      _GuideRun(
        part: 'quiz',
        steps: steps,
        speaker: _gAnan,
        bubble: _gBubble,
        onStep: (i) {
          _logGuide('quiz', steps[i].id, i);
          if (!mounted) return;
          final beckon = steps[i].id == 'anan';
          if (beckon != _guideBeckon) setState(() => _guideBeckon = beckon);
        },
      ),
    );
    _guideRunning = false;
    if (!mounted) return;
    setState(() => _guideBeckon = false);
    await _endGuide('quiz', end);
    if (!mounted) return;
    _armAnan();
  }

  /// Travessia: o primeiro passo em cada uma abre como um grande momento.
  /// Só marca como visto no Começar. Voltar fecha cena + mapa e vai à Hoje.
  Future<void> _openCrossing(Mission mission) async {
    final id = 'crossing:${mission.slug}';
    if (await SetPieceMemory.seen(id)) return;
    if (!mounted) return;
    final l10n = context.l10n;
    final confirmed = await showSetPiece(
      context,
      SetPiece(
        eyebrow: l10n.setPieceCrossingEyebrow,
        title: mission.localizedTitle,
        line: l10n.lessonIntroBossPulse(_exercises.length),
        glyph: CinematicGlyph.crown,
        light: AppRoles.presence,
        cta: l10n.commonStart,
      ),
    );
    if (!mounted) return;
    if (confirmed) {
      await SetPieceMemory.claim(id);
      return;
    }
    Navigator.of(context).popUntil((r) => r.isFirst);
    MainShell.goToday();
  }

  /// Entrada bíblica: missão → estudo → atos. Leitura na tradução escolhida.
  Future<({String? ref, String? verse, String? note, String? thread})>
  _resolveHooks(Mission mission, {List<Exercise> acts = const []}) async {
    final study = _studyFor(mission);
    var entrance = SessionComposer.resolveEntrance(
      mission: mission,
      studyRef: study?.passageRef,
      studyVerse: study?.passageText,
      studyContext: study?.localizedContext,
      acts: acts,
    );
    final ref = (entrance.ref ?? '').trim();
    var verse = (entrance.verse ?? '').trim();
    if (ref.isNotEmpty) {
      final full = await BibleService.instance.passageText(
        ref,
        translationId: BibleService.palcoTranslationId,
      );
      // Passagem inteira: o palco rola, nada de "…" no meio do versículo.
      if (full != null && full.trim().isNotEmpty) verse = full.trim();
    }
    return (
      ref: ref.isNotEmpty ? ref : null,
      verse: verse.isNotEmpty ? verse : null,
      note: entrance.note,
      thread: null,
    );
  }

  MissionStudy? _studyFor(Mission mission) {
    if (widget.practiceMode) return null;
    return MissionStudy.forSlug(widget.missionSlug) ??
        MissionStudy.forSlug(mission.resolvedBankSection);
  }

  /// Estudo da cena para o menu do Anan: vale também na prática (refazer a
  /// cena); reforço e revisão misturam cenas e não têm um estudo só.
  MissionStudy? get _helpStudy {
    final mission = _mission;
    return MissionStudy.forSlug(widget.missionSlug) ??
        (mission == null
            ? null
            : MissionStudy.forSlug(mission.resolvedBankSection));
  }

  int get _maxLamps => _lampCount;

  String? get _modeId => _difficultyMeta?.difficulty.id;

  /// Passos da cena até agora. [withLamps]: no fim, as lâmpadas acesas
  /// (nunca mais que os acertos de primeira: sair no meio não paga
  /// lâmpada de pergunta não feita).
  SceneScore _sceneScore({required bool withLamps, bool full = false}) {
    final first = _correctCount;
    return SceneScore(
      firstTry: first,
      late: _lateRights,
      lampsLit: withLamps ? _lamps.clamp(0, first) : 0,
      bonus: _bonus,
      mode: _modeId,
      rate: full ? 1 : _rate,
    );
  }

  /// Fração que a cena paga (refeita ou depois da meta), fixada na
  /// entrada: os passos já aparecem com ela desde o início.
  double? _rateCache;
  double get _rate {
    final cached = _rateCache;
    if (cached != null) return cached;
    final slug = _mission?.slug;
    if (slug == null) return 1;
    final progress = context.read<ProgressService>();
    return _rateCache = progress.sceneRate(
      slug,
      isReplay: _isReplayRun(progress),
      mode: _modeId,
      seasonDay: _seasonDay,
    );
  }

  /// Dia da Caminhada desta cena, quando aberta por dentro dela: vale como
  /// cena nova uma vez por dia da campanha (mesma regra da festa).
  String? get _seasonDay =>
      _fromSeasonWalk ? SeasonWalkCatalog.dayKeyFor(widget.missionSlug) : null;

  /// Aviso na entrada quando a cena vale menos que cheia.
  String? get _rateNote {
    if (widget.missionSlug == ProgressService.practiceMistakesSlug) {
      final progress = context.read<ProgressService>();
      final left = progress.reviewAnswersLeftToday;
      return left == 0
          ? context.l10n.lessonRateReviewDone(StepsRules.reviewPaidPerDay)
          : context.l10n.lessonRateReview(StepsRules.reviewPerRight, left);
    }
    final r = _rate;
    if (r >= 1) return null;
    final pct = (r * 100).round();
    final progress = context.read<ProgressService>();
    final replay = progress.paysReplayRate(
      _mission!.slug,
      isReplay: _isReplayRun(progress),
      mode: _modeId,
      seasonDay: _seasonDay,
    );
    // Passos exatos (todas de primeira, lâmpadas acesas, bônus certa),
    // com a regra em % ao lado.
    final questions = _scoredItemCount > 0
        ? _scoredItemCount
        : SceneScore.sceneQuestions;
    final steps = (SceneScore.maxSteps(questions, _modeId) * r).round();
    if (replay && progress.replaysLeftToday == 0) {
      return context.l10n.lessonRateReplayDone(StepsRules.replayPaidPerDay);
    }
    return replay && r == StepsRules.replayFactor
        ? context.l10n.lessonRateReplay(steps, pct)
        : context.l10n.lessonRateExtra(steps, pct);
  }

  /// Passos que o último acerto rendeu: diferença do total da cena antes
  /// e depois dele, então a soma do que aparece bate com o total.
  /// A última resposta rendeu passos (não é a pergunta já acertada antes
  /// de sair e voltar).
  bool _lastPaid = false;

  int get _lastAnswerSteps {
    if (!_lastPaid) return 0;
    final now = _sceneScore(withLamps: false);
    final before = SceneScore(
      firstTry: _lastFirstTry ? now.firstTry - 1 : now.firstTry,
      late: _lastFirstTry ? now.late : now.late - 1,
      lampsLit: 0,
      mode: _modeId,
      rate: _rate,
    );
    return now.questionSteps - before.questionSteps;
  }

  int get _itemCount => _exercises.length;

  int get _scoredItemCount => [
    for (var i = 0; i < _exercises.length; i++)
      if (!_exercises[i].type.isRevealOnly && !_requeuedSlots.contains(i)) i,
  ].length;

  /// Acertos de primeira — tentar de novo e a volta no fim não contam.
  int get _correctCount => _results.entries
      .where((e) => e.value && !_requeuedSlots.contains(e.key))
      .length;

  /// Ato de onde saiu a volta no fim [slot] (a mesma pergunta, antes).
  int? _requeueOrigin(int slot) {
    final ex = _exercises[slot];
    for (var i = 0; i < slot; i++) {
      if (_requeuedSlots.contains(i)) continue;
      final other = _exercises[i];
      if (identical(other, ex) || (ex.id.isNotEmpty && other.id == ex.id)) {
        return i;
      }
    }
    return null;
  }

  Exercise get _exercise => _exercises[_questionIndex];

  /// Chrome dos gestos: neutro. Ouro = CTA; glow = acerto.
  /// Cor do modo fica no mapa / seletor.
  Color get _gestureChrome => Appearance.of(context).chrome;

  /// Luz do modo nos gestos: lacuna, rótulo, palco e progresso. No papel
  /// claro vira o tom escuro (verde claro some no branco).
  Color get _modeLight {
    final d = _difficultyMeta?.difficulty;
    if (d == null) return _gestureChrome;
    final tone = DifficultyVisuals.accentFor(d);
    return Appearance.of(context).onDark
        ? tone
        : DifficultyVisuals.onLight(tone);
  }

  ({String reference, String text})? get _board {
    final hookT = (_mission?.hookVerse ?? '').trim();
    final hookR = (_mission?.hookRef ?? '').trim();
    if (hookT.length >= 12) return (reference: hookR, text: hookT);
    return _microVerse();
  }

  /// A dica existe neste gesto (some na Travessia).
  bool get _hintOffered =>
      !(_mission?.isBoss ?? false) && _exercise.supportsHint;

  /// A dica ainda pode ser pedida agora.
  bool get _hintOpen =>
      _hintOffered && !_hintUsed && _selected == null && !_showFeedback;

  /// O Anan abre o texto da cena. A dica mora no verso do balão.
  bool get _ananHelps => _board != null;

  /// Pergunta nova (ou de volta): o Anan convida até o primeiro toque e,
  /// se a pessoa ficar parada, oferece ajuda.
  void _armAnan({bool stuck = false}) {
    _ananIdle?.cancel();
    if (_phase != _Phase.quiz || !_ananHelps) {
      if (_ananCall != _AnanCall.none) {
        setState(() => _ananCall = _AnanCall.none);
      }
      return;
    }
    final found = context.read<ProgressService>().ananHelpFound;
    final call = !found
        ? _AnanCall.teach
        : (stuck ? _AnanCall.stuck : _AnanCall.none);
    if (call != _ananCall) setState(() => _ananCall = call);
    if (call != _AnanCall.none) return;
    _ananIdle = Timer(_ananIdleAfter, () {
      if (!mounted || _phase != _Phase.quiz || _guideRunning) return;
      if (_selected != null || _showFeedback) return;
      setState(() => _ananCall = _AnanCall.stuck);
    });
  }

  /// Texto da cena no Anan: reler, ouvir e estudar — sem sair do fluxo.
  Future<void> _openHelp(String source) async {
    final board = _board;
    if (board == null) return;
    // Tocou no Anan durante o guia: aprendeu o gesto, o guia termina aqui
    // (a pista vira o balão, que o guia cobria).
    if (_guideRun?.part == 'quiz') _finishGuide(AnanGuideEnd.done);
    final from = switch (_ananCall) {
      _AnanCall.teach => 'teach',
      _AnanCall.stuck => 'nudge',
      _AnanCall.none => source,
    };
    context.read<ProgressService>().markAnanHelpFound();
    _ananIdle?.cancel();
    if (_ananCall != _AnanCall.none) {
      setState(() => _ananCall = _AnanCall.none);
    }
    unawaited(
      AnalyticsService.instance.logEvent('anan_help_open', {
        'mission_slug': widget.missionSlug,
        'index': _questionIndex,
        'source': from,
        'after_error': _isCorrect == false || _wrongsHere > 0 ? 1 : 0,
        'hint_open': _hintOpen ? 1 : 0,
      }),
    );
    final study = _helpStudy;
    final exit = await showAppSheet<_HelpExit>(
      context,
      builder: (_) => _AnanHelpSheet(
        reference: board.reference,
        text: board.text,
        accent: _gestureChrome,
        study: study,
        missionSlug: widget.missionSlug,
      ),
    );
    TtsService.instance.stop();
    if (exit == _HelpExit.atlas && mounted) {
      await showAtlasPassageSheet(
        context,
        reference: board.reference,
        source: 'lesson',
      );
    }
    if (exit == _HelpExit.deeper && study != null && mounted) {
      await showSceneStudySheet(
        context,
        study: study,
        missionSlug: widget.missionSlug,
      );
    }
  }

  /// Primeiro verso do balão: marca a dica como usada (analytics + estado).
  void _revealHint() {
    if (!_hintOpen) return;
    unawaited(
      AnalyticsService.instance.logEvent('anan_hint_use', {
        'mission_slug': widget.missionSlug,
        'index': _questionIndex,
        'source': 'bubble',
      }),
    );
    _useHint();
  }

  /// Seu mapa: o acerto conta no grupo canônico do livro da pergunta
  /// (cenas emprestadas contam pelo texto, não pela trilha que as costura).
  Future<void> _recordDomain(
    ProgressService progress,
    String? reference,
    String mode,
    bool correct,
  ) async {
    if (reference == null || reference.trim().isEmpty) return;
    final ref = await BibleService.instance.resolve(
      reference,
      translationId: BibleService.palcoTranslationId,
    );
    final group = ref == null
        ? null
        : BibleCanonicalGroups.ofBook(ref.bookIndex);
    if (group == null) return;
    progress.recordDomainAnswer(group: group.id, mode: mode, correct: correct);
  }

  Future<void> _select(String optionId) async {
    await _selectExercise(optionId);
  }

  Future<void> _selectExercise(String optionId) async {
    if (_selected != null || _phase != _Phase.quiz || _showFeedback || _busy) {
      return;
    }
    final ex = _exercise;
    if (!ex.type.isRevealOnly && _outOfLamps) return;
    if (_eliminated.contains(optionId)) return;
    _busy = true;
    _ananIdle?.cancel();
    if (_ananCall == _AnanCall.stuck) _ananCall = _AnanCall.none;

    if (ex.type.isRevealOnly) {
      SoundService.instance.playCorrect();
      setState(() {
        _selected = optionId;
        _isCorrect = true;
        _showFeedback = false;
      });
      _busy = false;
      _finishLesson();
      return;
    }

    final correct = ex.checkAnswer(optionId);
    final slot = _questionIndex;
    final requeued = _requeuedSlots.contains(slot);
    final firstTry = !_results.containsKey(slot);
    // Retomada na pergunta já acertada (saiu durante o feedback): o +10 já
    // está no placar; responder de novo não paga outra vez.
    final alreadyRight = _results[slot] == true;
    final attempt = _wrongsHere + 1;
    _results.putIfAbsent(slot, () => correct);
    // Acerto depois de errar paga +5 uma vez por pergunta: voltar pela
    // parada na mesma pergunta (já em [_solved]) não soma de novo.
    if (correct &&
        !alreadyRight &&
        (!firstTry || requeued) &&
        !_solved.contains(slot)) {
      _lateRights++;
    }
    if (correct && !firstTry) _solved.add(slot);
    // A volta no fim acertada pinta também o passo de onde a pergunta saiu.
    if (correct && requeued) {
      final origin = _requeueOrigin(slot);
      if (origin != null) _solved.add(origin);
    }
    _lastFirstTry = correct && firstTry && !requeued;
    _lastPaid = correct && !alreadyRight;
    if (correct) {
      SoundService.instance.playCorrect();
      _combo++;
      if (_combo >= 2) ActHaptics.success();
    } else {
      SoundService.instance.playWrong();
      _combo = 0;
      _mistakeInSession = true;
      _wrongsHere++;
    }
    // A resposta só aparece quando a volta no fim também erra.
    final reveal = !correct && requeued;
    // V/F não tem segunda chance útil: o 1º erro já manda para o fim.
    final skip =
        !correct &&
        !requeued &&
        (_wrongsHere >= 2 || ex.type == ExerciseType.trueFalse);

    _impactPositive = correct;
    _impactFlash.forward(from: 0);
    if (!mounted) {
      _busy = false;
      return;
    }
    setState(() {
      _selected = optionId;
      _isCorrect = correct;
      _revealNow = reveal;
      _skipNow = skip;
      // Todo erro apaga lâmpada: tentar de novo e a volta no fim também
      // custam (sem isso, o 2º chute saía de graça).
      if (!correct) {
        final lost = _lamps - 1;
        _lamps = (_lamps - 1).clamp(0, _maxLamps);
        if (lost >= 0) _lampFlashOff = lost;
        if (_lamps == 0) _outOfLamps = true;
      }
      _showFeedback = false;
    });
    // Erro e lâmpada já contam: um fechamento forçado não devolve a lâmpada.
    if (!correct) _saveCheckpoint();
    if (_lampFlashOff != null) {
      Future.delayed(const Duration(milliseconds: 520), () {
        if (!mounted) return;
        if (_lampFlashOff != null) setState(() => _lampFlashOff = null);
      });
    }

    final progress = context.read<ProgressService>();
    if (!correct && progress.takeLampsTeach()) {
      final left = _lamps;
      final msg = context.l10n.lessonLampsLeft(left <= 0 ? 0 : left);
      showAppToastFor(context, message: msg, glyph: CinematicGlyph.lamp);
    }
    final trackBankId =
        ex.id.isNotEmpty && (_pickedIds.contains(ex.id) || widget.practiceMode);
    if (trackBankId) {
      // Só o acerto de primeira tira a pergunta da revisão.
      if (!correct && firstTry && !requeued) {
        unawaited(
          progress.recordMistake(ex.id, answer: ex.labelForAnswer(optionId)),
        );
      } else if (firstTry && !requeued) {
        unawaited(progress.clearMistake(ex.id));
      }
    }
    final elapsed = _actStartedAt == null
        ? 0
        : DateTime.now().difference(_actStartedAt!).inMilliseconds;
    // Placar de acerto conta só a primeira tentativa da pergunta original.
    if (firstTry && !requeued) {
      final mode = _difficultyMeta?.difficulty.id;
      if (mode != null && !widget.practiceMode) {
        progress.recordAnswer(
          mode: mode,
          type: ex.statType,
          correct: correct,
          trailSlug: _trailSlug,
        );
        unawaited(_recordDomain(progress, ex.reference, mode, correct));
      }
      unawaited(
        AnalyticsService.instance.logQuestionAnswered(
          missionSlug: widget.missionSlug,
          trailSlug: _trailSlug,
          questionId: ex.id.isNotEmpty
              ? ex.id
              : '${widget.missionSlug}_e$_questionIndex',
          questionIndex: _questionIndex,
          correct: correct,
          hintUsed: _hintUsed,
          difficulty: _difficultyMeta?.difficulty.id,
          isBoss: _mission?.isBoss ?? false,
        ),
      );
    }
    unawaited(
      AnalyticsService.instance.logExerciseComplete(
        missionSlug: widget.missionSlug,
        type: ex.statType,
        skill: ex.skill,
        index: _questionIndex,
        correct: correct,
        attempt: attempt,
        requeued: requeued,
        revealed: reveal,
        elapsedMs: elapsed,
        difficulty: _difficultyMeta?.difficulty.id,
      ),
    );

    // Acerto e erro caem no mesmo painel: o acerto espera a faísca subir,
    // e mostra o porquê (feedbackCorrect) em vez de sumir sozinho.
    await Future.delayed(Duration(milliseconds: correct ? 520 : 420));
    _busy = false;
    if (mounted) setState(() => _showFeedback = true);
  }

  void _useHint() {
    if (_mission?.isBoss == true) return;
    if (_hintUsed || _selected != null || _showFeedback) return;
    final ex = _exercise;
    // Banco V3: frase no verso do balão; nenhuma opção some.
    if (ex.textHint != null) {
      setState(() => _hintUsed = true);
      return;
    }
    // Banco antigo sem frase: remove um distrator.
    final correctId = ex.resolvedCorrectAnswer.trim();
    final wrong = ex.effectiveOptions
        .where((o) => o.id != correctId && !_eliminated.contains(o.id))
        .toList();
    if (wrong.isEmpty || correctId.isEmpty) return;
    final hasCorrect = ex.effectiveOptions.any((o) => o.id == correctId);
    if (!hasCorrect) return;
    wrong.shuffle();
    setState(() {
      _hintUsed = true;
      _eliminated = {..._eliminated, wrong.first.id};
    });
  }

  MissionStudy? get _study => _mission == null ? null : _studyFor(_mission!);

  int get _answeredCount => _questionIndex + (_selected != null ? 1 : 0);

  void _goToCelebration({required bool forced}) {
    if (_mission == null) return;
    if (_resumable) {
      // A parada só sai depois que a celebração grava a cena: fechar o app
      // no versículo bônus ou no "Hoje" não perde mais a cena inteira (a
      // volta reabre na última pergunta). Sem lâmpadas, não há o que salvar.
      if (_outOfLamps) {
        unawaited(SceneCheckpointService.instance.clear(widget.missionSlug));
      } else {
        _saveCheckpoint();
      }
    }
    // Atos → (micro) → insight → (prática IRL) → saída.
    if (!forced &&
        _phase != _Phase.micro &&
        _phase != _Phase.insight &&
        _phase != _Phase.life &&
        !widget.practiceMode &&
        !_insightOnConnect &&
        _canOfferMicro()) {
      setState(() {
        _celebrationForced = forced;
        _showFeedback = false;
        _selected = null;
        _isCorrect = null;
        _phase = _Phase.micro;
        _bonusIntro = true;
      });
      return;
    }
    if (_closingInsight.trim().isNotEmpty &&
        _phase != _Phase.insight &&
        _phase != _Phase.life &&
        !_insightOnConnect) {
      setState(() {
        _celebrationForced = forced;
        _showFeedback = false;
        _selected = null;
        _isCorrect = null;
        _phase = _Phase.insight;
      });
      return;
    }
    if (_shouldOfferLife()) {
      setState(() {
        _celebrationForced = forced;
        _showFeedback = false;
        _selected = null;
        _isCorrect = null;
        _phase = _Phase.life;
      });
      return;
    }
    _pushCelebration(forced: forced);
  }

  bool _shouldOfferLife() {
    if (_phase == _Phase.life) return false;
    if (widget.practiceMode || _outOfLamps) return false;
    final challenge = _study?.lifeChallenge;
    if (challenge == null) return false;
    final slug = _mission?.slug;
    if (slug == null || slug.isEmpty) return false;
    return !context.read<ProgressService>().didLifeChallenge(slug);
  }

  void _finishInsight() {
    if (_shouldOfferLife()) {
      setState(() => _phase = _Phase.life);
      return;
    }
    _pushCelebration(forced: _celebrationForced);
  }

  Future<void> _completeLife({required bool marked}) async {
    final slug = _mission?.slug;
    if (marked && slug != null && slug.isNotEmpty) {
      await context.read<ProgressService>().markLifeChallenge(slug);
      AnalyticsService.instance.logEvent('life_challenge_done', {
        'mission': slug,
      });
    } else if (slug != null) {
      AnalyticsService.instance.logEvent('life_challenge_skip', {
        'mission': slug,
      });
    }
    if (!mounted) return;
    _pushCelebration(forced: _celebrationForced || _outOfLamps);
  }

  bool _isReplayRun(ProgressService progress) =>
      widget.practiceMode ||
      (_baseMission != null &&
          (progress.isSessionReplayMission(_baseMission!.slug) ||
              progress.isMissionCompleted(_baseMission!.slug) ||
              // Feita fora e aberta de novo fora: refeita. Na trilha, é nova.
              (_outsideTrail &&
                  progress.borrowedMissions.contains(_baseMission!.slug))));

  /// Postal: só cena de verdade (prática não revela). A referência vem do
  /// estudo; sem ele, a do versículo de entrada — se for referência mesmo.
  String get _postcardRef => [_study?.passageRef, _mission?.hookRef]
      .map((r) => (r ?? '').trim())
      .firstWhere((r) => RegExp(r'\d').hasMatch(r), orElse: () => '');

  /// Livro do carimbo quando esta cena rende postal novo — mesma regra da
  /// celebração, que grava o postal. Null: a Hoje não carimba.
  String? _newPostcardBook(ProgressService progress) {
    if (_mission == null || _outOfLamps) return null;
    final ref = _postcardRef;
    if (ref.isEmpty) return null;
    // Lab: força o slide do postal na placa Hoje, sem gravar.
    if (widget.previewPostal) {
      return Postcard(
        slug: _mission!.slug,
        title: '',
        ref: ref,
        insight: '',
        art: null,
        on: DateTime.now(),
      ).book;
    }
    if (_isReplayRun(progress) ||
        progress.postcardsOn.containsKey(_mission!.slug)) {
      return null;
    }
    return Postcard(
      slug: _mission!.slug,
      title: '',
      ref: ref,
      insight: '',
      art: null,
      on: DateTime.now(),
    ).book;
  }

  void _pushCelebration({required bool forced}) {
    if (_mission == null || _celebrationPushed) return;
    _celebrationPushed = true;
    final total = _scoredItemCount.clamp(1, 999);
    final progress = context.read<ProgressService>();
    if (!widget.practiceMode && _pickedIds.isNotEmpty) {
      progress.markQuestionsUsed(_pickedIds);
    }
    final isReplay = _isReplayRun(progress);
    final postcardRef = _postcardRef;
    final maxLamps = _maxLamps;
    // Cheio: completeMission aplica o desconto da refeita (mesma regra
    // do servidor); a tela já mostrou os valores com ele.
    final steps = _sceneScore(withLamps: true, full: true).total;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => CelebrationScreen(
          missionSlug: _mission!.slug,
          steps: steps,
          correct: _correctCount,
          total: forced ? _answeredCount.clamp(1, total) : total,
          trailSlug: _trailSlug ?? 'genesis-1-11',
          isBoss: _mission!.isBoss,
          isReplay: isReplay,
          perfect: !forced && _correctCount == total && _lamps == maxLamps,
          failed: _outOfLamps && !widget.practiceMode,
          todayInsight: _mission!.centralInsight,
          sceneTitle: _mission!.title,
          postcardRef: widget.practiceMode ? null : postcardRef,
          choosesTrail: _choosesTrail,
          fromSeasonWalk: _fromSeasonWalk,
          fromGroup: _fromGroup,
          takeaways: SceneTakeaway.fromSession(
            exercises: _exercises,
            results: _results,
            requeued: _requeuedSlots,
          ),
        ),
      ),
    );
  }

  void _finishLesson({bool forced = false}) {
    // Atos → (micro) → insight → saída.
    _goToCelebration(forced: forced);
  }

  /// Bônus fecha toda cena com versículo. Não é a lacuna do Completar: lá
  /// é uma palavra; aqui a pessoa monta a frase com várias.
  bool _canOfferMicro() => _microVerse() != null;

  /// Palco da missão — nunca um verso de outra trilha (ex.: Salmos no meio de Gênesis).
  ({String reference, String text})? _microVerse() {
    final study = _study;
    final studyText = study?.passageText.trim() ?? '';
    final studyRef = study?.passageRef.trim() ?? '';
    if (studyText.length >= 20) {
      return (
        reference: studyRef.isNotEmpty
            ? studyRef
            : context.l10n.lessonVerseFallback,
        text: studyText,
      );
    }

    final hookText = (_mission?.hookVerse ?? '').trim();
    final hookRef = (_mission?.hookRef ?? '').trim();
    if (hookText.length >= 20) {
      return (
        reference: hookRef.isNotEmpty
            ? hookRef
            : context.l10n.lessonVerseFallback,
        text: hookText,
      );
    }

    for (final ex in _exercises) {
      final t = (ex.passageText ?? '').trim();
      if (t.length >= 20) {
        final r = (ex.reference ?? '').trim();
        return (reference: r.isNotEmpty ? r : hookRef, text: t);
      }
    }
    return null;
  }

  Future<void> _completeMicro(BonusResult result) async {
    if (_microDone) return;
    _microDone = true;
    // A bônus entra nos passos da cena (10 × acertos de primeira; um erro,
    // metade; mais, nada) — paga na festa, junto com o resto.
    setState(() => _bonus = result);
    if (!mounted) return;
    // Micro → insight → (prática) → saída.
    if (_closingInsight.trim().isNotEmpty && !_insightOnConnect) {
      setState(() {
        _showFeedback = false;
        _selected = null;
        _isCorrect = null;
        _phase = _Phase.insight;
      });
      return;
    }
    if (_shouldOfferLife()) {
      setState(() {
        _showFeedback = false;
        _selected = null;
        _isCorrect = null;
        _phase = _Phase.life;
      });
      return;
    }
    _pushCelebration(forced: _celebrationForced || _outOfLamps);
  }

  void _logExerciseStart() {
    if (_exercises.isEmpty) return;
    _actStartedAt = DateTime.now();
    final ex = _exercise;
    AnalyticsService.instance.logExerciseStart(
      missionSlug: widget.missionSlug,
      type: ex.statType,
      skill: ex.skill,
      index: _questionIndex,
    );
  }

  Future<void> _showLoadError() {
    return showAppDialog<void>(
      context,
      builder: (ctx) => AppDialog(
        leading: const CloudMascot(face: CloudFace.erro, size: 112),
        content: Text(ctx.l10n.lessonLoadError),
        actions: [
          CopperCta(
            label: ctx.l10n.commonGotIt,
            dense: true,
            trailing: null,
            onTap: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
  }

  void _startQuiz() {
    // Começar aceso no guia: a entrada termina aqui.
    if (_guideRun?.part == 'intro') _finishGuide(AnanGuideEnd.done);
    TtsService.instance.stop();
    if (_exercises.isEmpty) {
      unawaited(_showLoadError());
      return;
    }
    setState(() {
      _phase = _Phase.quiz;
    });
    _logExerciseStart();
    _armAnan();
    if (_guideOn) {
      unawaited(_runQuizGuide());
    } else {
      unawaited(_maybeTeachStrong());
    }
  }

  /// Uma vez: ensina Strong a partir da referência do palco.
  Future<void> _maybeTeachStrong() async {
    if (widget.practiceMode) return;
    final progress = context.read<ProgressService>();
    if (progress.strongTeachOffered) return;
    final ref = (_mission?.hookRef ?? '').trim();
    if (ref.isEmpty) return;
    await progress.markStrongTeachOffered();
    if (!mounted) return;
    final open = await showAppSheet<bool>(
      context,
      builder: (ctx) => AppSheetPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSheetHeader(
              eyebrow: ctx.l10n.verseStudyEyebrow,
              title: ctx.l10n.lessonStrongTeachTitle,
              subtitle: ctx.l10n.lessonStrongTeachBody,
              center: true,
            ),
            const SizedBox(height: 20),
            CopperCta(
              label: ctx.l10n.lessonStrongTeachCta,
              onTap: () => Navigator.pop(ctx, true),
              leading: CinematicGlyph.book,
            ),
            const SizedBox(height: 8),
            GhostCta(
              label: ctx.l10n.commonNotNow,
              expanded: true,
              onTap: () => Navigator.pop(ctx, false),
            ),
          ],
        ),
      ),
    );
    if (open == true && mounted) {
      await showVerseStudyFromReference(context, ref, source: 'lesson_teach');
    }
  }

  Future<void> _openStrongFromRef(String reference) async {
    final ref = reference.trim();
    if (ref.isEmpty) return;
    ActHaptics.tap();
    await showVerseStudyFromReference(context, ref, source: 'lesson_ref');
  }

  /// [skip]: o aluno escolheu deixar a pergunta para o fim da cena.
  void _continue({bool skip = false}) {
    // Revisão extra ainda carregando: um segundo toque fecharia a cena
    // sem ela.
    if (_mission == null || _insertingReview) return;
    _impactFlash
      ..stop()
      ..value = 0;

    if (_outOfLamps) {
      _finishLesson(forced: true);
      return;
    }

    if (_isCorrect == false && !_exercise.type.isRevealOnly) {
      // Tentar de novo na hora; o versículo segue no palco.
      if (!_revealNow && !(skip && _skipNow)) {
        setState(() {
          _showFeedback = false;
          _selected = null;
          _isCorrect = null;
          _hintUsed = false;
          _eliminated = {};
        });
        _armAnan(stuck: true);
        return;
      }
      // Pular: a pergunta volta no fim da cena (uma vez só).
      if (skip && _skipNow) {
        final ex = _exercise;
        setState(() {
          _exercises = [..._exercises, ex];
          _requeuedSlots.add(_exercises.length - 1);
        });
        unawaited(
          AnalyticsService.instance.logEvent('exercise_skip', {
            'mission_slug': widget.missionSlug,
            'type': ex.type.wireId,
            'index': _questionIndex,
          }),
        );
      }
    }

    if (_questionIndex < _itemCount - 1) {
      final next = _questionIndex + 1;
      setState(() {
        _showFeedback = false;
        _questionIndex = next;
        _selected = null;
        _isCorrect = null;
        _hintUsed = false;
        _eliminated = {};
        _wrongsHere = 0;
        _skipNow = false;
        _revealNow = false;
      });
      _logExerciseStart();
      _armAnan();
      _saveCheckpoint();
    } else if (_mistakeInSession &&
        !_reviewInserted &&
        _requeuedSlots.isEmpty) {
      // A revisão extra só entra quando nenhuma pergunta já voltou no fim.
      unawaited(_insertReview());
    } else {
      _finishLesson();
    }
  }

  bool _insertingReview = false;

  Future<void> _insertReview() async {
    if (_reviewInserted || _mission == null) return;
    _reviewInserted = true;
    _insertingReview = true;
    try {
      await _insertReviewNow();
    } finally {
      _insertingReview = false;
    }
  }

  Future<void> _insertReviewNow() async {
    // Mesmo banco do compose: trilha emprestada e seção própria da cena.
    final base = _baseMission;
    final borrowed = (base?.bankTrailSlug ?? '').trim();
    final bankTrail = borrowed.isNotEmpty
        ? borrowed
        : (_trailSlug ?? 'genesis-1-11');
    final diffId =
        _difficultyMeta?.difficulty ??
        TrailDifficulty.fromId(
          context.read<ProgressService>().difficultyForScene(
            bankTrail,
            widget.missionSlug,
          ),
        ) ??
        TrailDifficulty.semente;
    final rev = SessionComposer.reviewFromBank(
      missionSlug: base?.resolvedBankSection ?? widget.missionSlug,
      difficulty: diffId,
      trailSlug: bankTrail,
      usedInSession: _exercises.map((e) => e.id).toSet(),
      // Por gesto visto: Toque com lacuna bloqueia o Completar também.
      usedTypes: _exercises.map(SessionComposer.exerciseSlot).toSet(),
    );
    if (rev == null) {
      _reviewInserted = false;
      _finishLesson();
      return;
    }
    final hydrated = await PalcoVerse.hydrate(rev);
    if (!mounted) return;
    setState(() {
      _exercises = [..._exercises, hydrated];
      _showFeedback = false;
      _questionIndex = _exercises.length - 1;
      _selected = null;
      _isCorrect = null;
      _hintUsed = false;
      _eliminated = {};
      _wrongsHere = 0;
      _skipNow = false;
      _revealNow = false;
    });
    _logExerciseStart();
    _armAnan();
  }

  /// Sair no meio da missão perde o progresso de hoje — pergunta antes.
  bool get _guardExit => _phase != _Phase.intro;

  Future<void> _confirmExit() async {
    if (!_guardExit) {
      Navigator.pop(context);
      return;
    }
    ActHaptics.tap();
    final total = _itemCount.clamp(1, 999);
    final leave = await showAppSheet<bool>(
      context,
      builder: (context) => _ExitSheet(
        act: (_questionIndex + 1).clamp(1, total),
        total: total,
        resumable: _resumable,
      ),
    );
    if (leave != true || !mounted) return;
    _saveCheckpoint();
    // Saiu por conta própria: a folha "cena parada" espera a próxima volta.
    SceneCheckpointService.instance.markNudged();
    unawaited(
      SceneCheckpointService.instance.recordExit(
        widget.missionSlug,
        act: _questionIndex + 1,
        total: total,
      ),
    );
    unawaited(
      AnalyticsService.instance.logEvent('lesson_abandon', {
        'mission': widget.missionSlug,
        'index': _questionIndex,
        'phase': _phase.name,
      }),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.select(
      (ProgressService p) => p.settings.appearanceMode,
    );
    final appearance = AppearanceStyle.resolve(mode);

    if (_mission == null || _baseMission == null) {
      return Scaffold(
        backgroundColor: DayPhaseHelper.scaffoldBackground(appearance.phase),
        body: ImmersiveBackground(
          appearance: appearance,
          child: const AppSpinner(),
        ),
      );
    }

    final mission = _mission!;
    final total = _itemCount.clamp(1, 999);
    final accent = _gestureChrome;
    final modeLabel =
        _difficultyMeta?.label ??
        (mission.isBoss
            ? context.l10n.lessonBoss
            : context.l10n.lessonPractice);

    return Appearance(
      mode: mode,
      style: appearance,
      child: PopScope(
        canPop: !_guardExit && _guideRun == null,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          // Voltar com o guia aberto: pula o guia, não sai da cena.
          if (_guideRun != null) {
            _finishGuide(AnanGuideEnd.skipped);
            return;
          }
          _confirmExit();
        },
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: appearance.systemOverlay,
          child: Scaffold(
            backgroundColor: DayPhaseHelper.scaffoldBackground(
              appearance.phase,
            ),
            body: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: AmbientAtmosphere(phase: appearance.phase),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          // Sombra de palco só no céu escuro; no Claro
                          // ela só sujava o azul.
                          colors: appearance.onDark
                              ? [
                                  Colors.black.withValues(alpha: 0.1),
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.38),
                                ]
                              : [
                                  Colors.transparent,
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.06),
                                ],
                          stops: const [0, 0.4, 1],
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpace.screen,
                          AppSpace.sm,
                          AppSpace.screen,
                          0,
                        ),
                        // O guia acende barra + faixa de passos juntas: a
                        // fala cita os dois.
                        child: Column(
                          key: _gBar,
                          children: [
                            TopBar(
                              inline: true,
                              immersive: true,
                              dark: true,
                              title: switch (_phase) {
                                _Phase.intro => modeLabel,
                                // O tipo do gesto; o passo já está na faixa.
                                _Phase.quiz => _exercise.taskPromptLabel,
                                _Phase.micro => context.l10n.lessonBonusValue(
                                  SceneScore.bonusValue(
                                    _correctCount,
                                    _modeId,
                                    rate: _rate,
                                  ),
                                ),
                                _Phase.insight => context.l10n.commonToday,
                                _Phase.life => context.l10n.lessonLifeEyebrow,
                              },
                              subtitle: switch (_phase) {
                                _Phase.intro => _address,
                                // Modo sob o gesto (Observação…): diz
                                // onde a pessoa está, como no rótulo de
                                // seção.
                                _Phase.quiz => modeLabel,
                                // O pedido já está no balão do Anan.
                                _Phase.micro => null,
                                _Phase.insight =>
                                  context.l10n.lessonInsightSubtitle,
                                _Phase.life => context.l10n.lessonLifeSubtitle,
                              },
                              onBack: _confirmExit,
                              leadingGlyph: CinematicGlyphResolver.forMission(
                                mission.title,
                                isBoss: mission.isBoss,
                              ),
                              // No gesto, só o título acende na luz do
                              // modo; o voltar fica no chrome neutro do
                              // app (amarelo é ação, verde gritava).
                              chromeAccent: _phase == _Phase.quiz
                                  ? null
                                  : accent,
                              // Bônus: o título é o valor em passos,
                              // em ouro (recompensa).
                              titleColor: switch (_phase) {
                                _Phase.quiz => _modeLight,
                                _Phase.micro => AppRoles.reward,
                                _ => null,
                              },
                              // Passos da cena no lugar do título: a
                              // altura da faixa volta para o palco.
                              // O texto da cena e a dica moram no Anan.
                              // Sem recuo extra: o cartão fica à mesma
                              // distância da borda que o voltar.
                              trailing: _phase == _Phase.quiz
                                  ? LampCounter(
                                      current: _lamps,
                                      max: _maxLamps,
                                      accent: AppRoles.presence,
                                      flame: AppRoles.lamp,
                                      atRisk: _lamps <= 1 && !_outOfLamps,
                                      flashing: _lampFlashOff != null,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 8),
                            // Passos da cena logo abaixo da barra do topo.
                            if (_phase == _Phase.quiz)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpace.screen,
                                ),
                                child: _ActProgress(
                                  total: total,
                                  index: _questionIndex,
                                  results: _results,
                                  solved: _solved,
                                  accent: _modeLight,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ContentFrame(
                          child: switch (_phase) {
                            // Ato sai para a esquerda, o próximo entra pela direita.
                            // Tentar de novo não troca a chave: a pergunta fica e só o
                            // estado local reinicia (mantendo a ordem montada).
                            // Um filho só: empilhar o painel anterior (com pulse
                            // vivo) + o novo dobrava o custo de paint na troca.
                            _Phase.quiz => AnimatedSwitcher(
                              duration: AppMotion.standard,
                              switchInCurve: AppMotion.enter,
                              switchOutCurve: AppMotion.exit,
                              layoutBuilder: (current, _) =>
                                  current ?? const SizedBox.shrink(),
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0.08, 0),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                );
                              },
                              child: RepaintBoundary(
                                key: ValueKey(
                                  'act-${_exercise.id}-$_questionIndex',
                                ),
                                child: ExercisePanel(
                                  key: ValueKey(
                                    '${_exercise.id}-$_questionIndex',
                                  ),
                                  exercise: _exercise,
                                  selected: _selected,
                                  isCorrect: _isCorrect,
                                  showFeedback: _showFeedback,
                                  onSelect: _select,
                                  accent: _modeLight,
                                  hintText: _hintOffered || _hintUsed
                                      ? _exercise.textHint
                                      : null,
                                  onRevealHint: _hintOpen ? _revealHint : null,
                                  eliminatedIds: _eliminated,
                                  onAnan: _ananHelps
                                      ? () => _openHelp('tap')
                                      : null,
                                  // O guia ensina o toque no Anan; ele só
                                  // balança quando chama, sem legenda.
                                  ananBeckon:
                                      _guideBeckon ||
                                      _ananCall != _AnanCall.none,
                                  // Convite no balão: em toda pergunta até o
                                  // primeiro toque no Anan; depois, só na
                                  // primeira da cena, para lembrar.
                                  ananCaption:
                                      _ananHelps &&
                                          (_questionIndex == 0 ||
                                              !context
                                                  .read<ProgressService>()
                                                  .ananHelpFound)
                                      ? context.l10n.lessonAnanBubbleInvite
                                      : null,
                                  ananKey: _questionIndex == 0 ? _gAnan : null,
                                  bubbleKey: _questionIndex == 0
                                      ? _gBubble
                                      : null,
                                  stageKey: _questionIndex == 0
                                      ? _gBoard
                                      : null,
                                  answersKey: _questionIndex == 0
                                      ? _gAnswers
                                      : null,
                                  outOfLamps: _outOfLamps,
                                  revealCorrect:
                                      _revealNow && _isCorrect == false,
                                  index: _questionIndex,
                                  total: total,
                                  insightFallback: mission.centralInsight,
                                  boardText: _board?.text,
                                  boardRef: _board?.reference,
                                  stageArt: _trailSlug == null
                                      ? null
                                      : TrailArt.of(_trailSlug!),
                                ),
                              ),
                            ),
                            _Phase.micro => () {
                              final v = _microVerse();
                              if (v == null) return const SizedBox.shrink();
                              final ref = v.reference;
                              final text = v.text;
                              return VerseFillPanel(
                                key: const ValueKey('micro'),
                                reference: ref,
                                verseText: text,
                                accent: _modeLight,
                                onDone: _completeMicro,
                                rightSteps: SceneScore.bonusValue(
                                  _correctCount,
                                  _modeId,
                                  rate: _rate,
                                ),
                                halfSteps: SceneScore.bonusHalfValue(
                                  _correctCount,
                                  _modeId,
                                  rate: _rate,
                                ),
                              );
                            }(),
                            _Phase.intro => _IntroPanel(
                              key: const ValueKey('intro'),
                              mission: mission,
                              accent: _modeLight,
                              guide: (
                                anan: _gIntroAnan,
                                bubble: _gIntroBubble,
                                stage: _gIntroStage,
                                study: _gIntroStudy,
                                listen: _gIntroListen,
                                start: _gIntroStart,
                              ),
                              stageFlip: _stageFlip,
                              rateNote: _rateNote,
                              onStart: _startQuiz,
                              onStudyRef: () {
                                final r = (mission.hookRef ?? '').trim();
                                if (r.isEmpty) return;
                                unawaited(_openStrongFromRef(r));
                              },
                            ),
                            _Phase.insight => _InsightPanel(
                              key: const ValueKey('insight'),
                              text: _closingInsight,
                              facts: _study?.localizedFacts ?? const [],
                              passageRef:
                                  _study?.passageRef ?? mission.hookRef ?? '',
                              passageText: _study?.passageText ?? '',
                              art: TrailArt.ofScene(
                                _trailSlug ?? '',
                                widget.missionSlug,
                              ),
                              veiled: !context
                                  .read<ProgressService>()
                                  .postcardsOn
                                  .containsKey(widget.missionSlug),
                              stampBook: _newPostcardBook(
                                context.read<ProgressService>(),
                              ),
                              missionSlug: widget.missionSlug,
                              sceneTitle: mission.localizedTitle,
                              accent: accent,
                              onContinue: _finishInsight,
                            ),
                            _Phase.life => _LifeChallengePanel(
                              key: const ValueKey('life'),
                              challenge: _study!.lifeChallenge!,
                              accent: accent,
                              onDone: () => _completeLife(marked: true),
                              onLater: () => _completeLife(marked: false),
                            ),
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                if (_phase == _Phase.intro)
                  const Positioned(
                    left: -140,
                    top: -140,
                    child: IgnorePointer(
                      child: RepaintBoundary(
                        child: Opacity(opacity: 0.02, child: _ActWarmup()),
                      ),
                    ),
                  ),
                if (_phase == _Phase.quiz)
                  AnimatedBuilder(
                    animation: _impactFlash,
                    builder: (context, _) {
                      if (_impactFlash.value <= 0 || _impactFlash.value >= 1) {
                        return const SizedBox.shrink();
                      }
                      return Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: const Alignment(0, -0.2),
                                radius: 1.1,
                                colors: [
                                  (_impactPositive
                                          ? AppRoles.action
                                          : AppRoles.error)
                                      .withValues(
                                        alpha:
                                            (1 - _impactFlash.value) *
                                            (_impactPositive ? 0.28 : 0.22),
                                      ),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                if (_phase == _Phase.quiz &&
                    _showFeedback &&
                    _selected != null &&
                    _isCorrect != null)
                  Positioned.fill(
                    child: ExerciseFeedbackDialog(
                      exercise: _exercise,
                      selected: _selected!,
                      isCorrect: _isCorrect!,
                      isLast:
                          _outOfLamps ||
                          (_isCorrect == true && _questionIndex >= total - 1),
                      accent: accent,
                      combo: _combo,
                      stepsSoFar: _isCorrect == true ? _lastAnswerSteps : 0,
                      bonusMultiplier:
                          _isCorrect == true &&
                              _lastFirstTry &&
                              !widget.practiceMode
                          ? _correctCount
                          : null,
                      outOfLamps: _outOfLamps,
                      revealAnswer: _revealNow,
                      willRequeue: _skipNow,
                      onContinue: _continue,
                      onSkip: () => _continue(skip: true),
                      onReadPassage: _board == null
                          ? null
                          : () => _openHelp('feedback'),
                      missionSlug: widget.missionSlug,
                      trailSlug: _trailSlug,
                      difficulty: _difficultyMeta?.difficulty.id,
                      practiceMode: widget.practiceMode,
                    ),
                  ),
                if (_phase == _Phase.micro && _bonusIntro)
                  Positioned.fill(
                    child: BonusIntro(
                      marks: [
                        for (var i = 0; i < _exercises.length; i++)
                          if (!_exercises[i].type.isRevealOnly &&
                              !_requeuedSlots.contains(i))
                            _results[i] == true,
                      ],
                      base: SceneScore.bonusPerFirstTry,
                      steps: SceneScore.bonusValue(
                        _correctCount,
                        _modeId,
                        rate: _rate,
                      ),
                      halfSteps: SceneScore.bonusHalfValue(
                        _correctCount,
                        _modeId,
                        rate: _rate,
                      ),
                      modeLabel: _difficultyMeta?.label,
                      modeMultiplier: SceneScore.modeMultiplier(_modeId),
                      rate: _rate,
                      onDone: () {
                        if (mounted) setState(() => _bonusIntro = false);
                      },
                    ),
                  ),
                if (_guideRun case final g?)
                  Positioned.fill(
                    child: AnanGuide(
                      key: ValueKey('guide-${g.part}'),
                      steps: g.steps,
                      speaker: g.speaker,
                      bubble: g.bubble,
                      onStep: g.onStep,
                      onEnd: _finishGuide,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra de atos, fina: acerto verde, erro vermelho, passo atual laranja.
class _ActProgress extends StatelessWidget {
  final int total;
  final int index;
  final Map<int, bool> results;

  /// Atos acertados depois de errar: verde como o acerto de primeira.
  final Set<int> solved;
  final Color accent;

  const _ActProgress({
    required this.total,
    required this.index,
    required this.results,
    required this.solved,
    required this.accent,
  });

  static const _current = Color(0xFFFF9F1C);
  // AppRoles.success é azul; acerto aqui é verde vivo.
  static const _right = Color(0xFF5CC97E);

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final track = Color.lerp(a.progressTrack, accent, 0.22)!;
    return Semantics(
      label: context.l10n.lessonQuestionProgress(index + 1, total),
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Builder(
                builder: (context) {
                  final state = solved.contains(i) ? true : results[i];
                  final c = switch (state) {
                    true => _right,
                    false => AppRoles.error,
                    // Laranja puro: o ember (#FF7A45) lia como vermelho.
                    null => i == index ? _current : track,
                  };
                  final bar = AnimatedContainer(
                    duration: AppMotion.gentle,
                    curve: AppMotion.enter,
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      color: c,
                    ),
                  );
                  // Passo em jogo pisca até a resposta; a resposta que
                  // cai no passo dá um estalo (cresce e assenta).
                  if (i == index && results[i] == null) {
                    return _StepBlink(child: bar);
                  }
                  if (state == null) return bar;
                  return _SegmentPop(
                    key: ValueKey('seg-$i-$state'),
                    child: bar,
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Estalo do passo da barra quando a resposta cai nele (uma vez).
class _SegmentPop extends StatelessWidget {
  final Widget child;

  const _SegmentPop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.gentle,
      child: child,
      builder: (context, t, child) => Transform.scale(
        scaleY: 1 + 0.6 * math.sin(math.pi * t),
        scaleX: 1 + 0.06 * math.sin(math.pi * t),
        child: child,
      ),
    );
  }
}

/// Como a folha do Anan foi fechada: "Para aprofundar" abre a folha do
/// estudo da cena logo depois.
enum _HelpExit { deeper, atlas }

/// Texto da cena no Anan: reler e aprofundar — um CTA ouro volta à pergunta.
/// Pista mora no balão; ouvir, no palco; Strong, só na entrada da cena.
class _AnanHelpSheet extends StatelessWidget {
  final String reference;
  final String text;
  final Color accent;
  final MissionStudy? study;
  final String missionSlug;

  const _AnanHelpSheet({
    required this.reference,
    required this.text,
    required this.accent,
    required this.study,
    required this.missionSlug,
  });

  @override
  Widget build(BuildContext context) {
    final hasText = text.trim().isNotEmpty;
    final ref = reference.trim();
    final maxVerseH = MediaQuery.sizeOf(context).height * 0.28;

    return AppSheetPanel(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.md,
        AppSpace.xl,
        AppSpace.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!hasText)
            AppSheetHeader(
              center: true,
              title: context.l10n.lessonAnanHelpLabel,
            )
          else ...[
            AnanSpeech(
              face: CloudFace.feliz,
              ananSize: 64,
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.l10n.lessonPassageTitle.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: AppTypography.body(
                      size: 12,
                      weight: FontWeight.w800,
                      color: AnanSpeechBubble.mark,
                    ),
                  ),
                  if (ref.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      ref,
                      textAlign: TextAlign.center,
                      style: AppTypography.title(
                        size: 18,
                        color: AnanSpeechBubble.ink,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpace.sm),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: maxVerseH),
                    child: SingleChildScrollView(
                      child: Text(
                        text,
                        textAlign: TextAlign.center,
                        style: AppTypography.verse(
                          size: 18,
                          weight: FontWeight.w600,
                          height: 1.55,
                          color: AnanSpeechBubble.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (study case final study? when SceneStudy.hasContent(study)) ...[
              const SizedBox(height: AppSpace.md),
              GhostCta(
                label: context.l10n.sceneStudyCta,
                leading: CinematicGlyph.lamp,
                expanded: true,
                onTap: () => Navigator.pop(context, _HelpExit.deeper),
              ),
            ],
            if (ref.isNotEmpty) ...[
              const SizedBox(height: AppSpace.md),
              GhostCta(
                label: context.l10n.atlasPassageTitle,
                leading: CinematicGlyph.compass,
                expanded: true,
                onTap: () => Navigator.pop(context, _HelpExit.atlas),
              ),
            ],
          ],
          const SizedBox(height: AppSpace.lg),
          CopperCta(
            label: context.l10n.lessonBackToQuestion,
            trailing: null,
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

/// Confirmação de saída no meio da missão.
class _ExitSheet extends StatelessWidget {
  final int act;
  final int total;

  /// Cena comum guarda o ponto; prática e listas prontas recomeçam.
  final bool resumable;

  const _ExitSheet({
    required this.act,
    required this.total,
    required this.resumable,
  });

  @override
  Widget build(BuildContext context) {
    return AppSheetPanel(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.md,
        AppSpace.xl,
        AppSpace.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSheetHeader(
            face: CloudFace.triste,
            center: true,

            title: context.l10n.lessonExitTitle,
            subtitle: resumable
                ? context.l10n.lessonExitBody(act, total)
                : context.l10n.lessonExitBodyFresh(act, total),
          ),
          const SizedBox(height: 20),
          CopperCta(
            label: context.l10n.commonContinue,
            trailing: null,
            onTap: () => Navigator.pop(context, false),
          ),
          const SizedBox(height: 10),
          GhostCta(
            label: context.l10n.lessonExitAnyway,
            danger: true,
            expanded: true,
            onTap: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
  }
}

/// Âncoras do guia do Anan na entrada da cena.
typedef _IntroGuideKeys = ({
  GlobalKey anan,
  GlobalKey bubble,
  GlobalKey stage,
  GlobalKey study,
  GlobalKey listen,
  GlobalKey start,
});

class _IntroPanel extends StatelessWidget {
  final Mission mission;
  final Color accent;
  final VoidCallback onStart;
  final VoidCallback? onStudyRef;
  final _IntroGuideKeys? guide;

  /// Cena que paga menos que cheia (extra ou refeita): o Anan avisa.
  final String? rateNote;

  /// Guia: cada mudança desvira a carta (volta à frente).
  final int stageFlip;

  const _IntroPanel({
    super.key,
    required this.mission,
    required this.accent,
    required this.onStart,
    this.onStudyRef,
    this.guide,
    this.stageFlip = 0,
    this.rateNote,
  });

  /// Texto do palco da entrada (o mesmo que o Ouvir lê).
  static String stageTextOf(Mission mission) {
    final verse = (mission.hookVerse ?? '').trim();
    if (verse.isNotEmpty) return verse;
    final note = (mission.hookNote ?? '').trim();
    final fallbackIntro = mission.intro.trim();
    return note.isEmpty && fallbackIntro.isNotEmpty ? fallbackIntro : '';
  }

  @override
  Widget build(BuildContext context) {
    final ref = (mission.hookRef ?? '').trim();
    final note = (mission.hookNote ?? '').trim();
    final stageText = stageTextOf(mission);
    final a = Appearance.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Abertura no mesmo cabeçalho dos gestos: o Anan apresenta a cena.
          AnanSideSpeech(
            ananKey: guide?.anan,
            bubbleKey: guide?.bubble,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mission.title,
                  style: AppTypography.title(
                    size: 18,
                    height: 1.15,
                    color: AnanSpeechBubble.ink,
                  ),
                ),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    note,
                    style: AppTypography.body(
                      size: 14,
                      height: 1.4,
                      weight: FontWeight.w600,
                      color: AnanSpeechBubble.muted,
                    ),
                  ),
                ],
                if (rateNote != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(AppRadii.scene),
                    ),
                    child: Text(
                      rateNote!,
                      style: AppTypography.body(
                        size: 13,
                        weight: FontWeight.w800,
                        color: AnanSpeechBubble.ink,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: Column(
              // Como nos gestos: palco colado no balão (mesmo respiro da
              // barra ao balão); a folga sobra acima dos botões.
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (stageText.isNotEmpty)
                  Flexible(
                    fit: FlexFit.loose,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpace.sm,
                        bottom: 8,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxHeight: stageMaxHeight,
                        ),
                        child: SizedBox.expand(
                          key: guide?.stage,
                          child: _WitnessPlate(
                            accent: accent,
                            reference: ref,
                            brandBack: true,
                            studyKey: guide?.study,
                            flipSignal: stageFlip,
                            onStudy: ref.isEmpty ? null : onStudyRef,
                            onOpenReading: ref.isEmpty
                                ? null
                                : () => showStageReading(context, [
                                    ExercisePassage(ref: ref, text: stageText),
                                  ], accent),
                            // Versículo como nos gestos: centrado, letra
                            // de leitura nítida (mesmo estilo do palco).
                            // Texto longo abre pelos primeiros versículos.
                            child: StageLeadText(
                              text: stageText,
                              style: readingVerseStyle(a, 24),
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  const Spacer(),
                KeyedSubtree(
                  key: guide?.listen,
                  child: MissionListenButton(
                    verse: stageText,
                    insight: mission.centralInsight,
                    accent: accent,
                  ),
                ),
                const SizedBox(height: 10),
                KeyedSubtree(
                  key: guide?.start,
                  child: CopperCta(
                    label: context.l10n.commonStart,
                    onTap: onStart,
                    trailing: null,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Prática IRL depois do insight — só aparece se o study tem dailyChallenge.
class _LifeChallengePanel extends StatelessWidget {
  final LifeChallenge challenge;
  final Color accent;
  final VoidCallback onDone;
  final VoidCallback onLater;

  const _LifeChallengePanel({
    super.key,
    required this.challenge,
    required this.accent,
    required this.onDone,
    required this.onLater,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpace.sm),
          Expanded(
            child: StagePlate(
              accent: accent,
              tint: true,
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionLabel(
                    context.l10n.lessonLifeEyebrow,
                    size: 12,
                    color: a.sectionLabel,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    challenge.title,
                    style: AppTypography.title(size: 20, color: a.text),
                  ),
                  if (challenge.description.trim().isNotEmpty &&
                      challenge.description.trim() !=
                          challenge.title.trim()) ...[
                    const SizedBox(height: 12),
                    Text(
                      challenge.description,
                      style: AppTypography.body(
                        size: 15,
                        color: a.textSecondary,
                      ),
                    ),
                  ],
                  const Spacer(),
                  Text(
                    context.l10n.lessonLifeSubtitle,
                    style: AppTypography.body(size: 13, color: a.textFaint),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          CopperCta(
            label: context.l10n.lessonLifeDone,
            onTap: onDone,
            trailing: null,
          ),
          const SizedBox(height: 10),
          GhostCta(label: context.l10n.lessonLifeLater, onTap: onLater),
          const SizedBox(height: AppSpace.sm),
        ],
      ),
    );
  }
}

/// Fim da cena: a placa Hoje ([TodayStage]) e, quando o estudo traz, os
/// fatos que a pessoa leva ([TodayFacts]). Com postal novo, carrossel
/// frase ↔ postal e CTA de compartilhar conforme o slide.
class _InsightPanel extends StatefulWidget {
  final String text;
  final List<StudyFact> facts;
  final String passageRef;
  final String passageText;
  final String? art;
  final bool veiled;
  final String? stampBook;
  final String missionSlug;
  final String sceneTitle;
  final Color accent;
  final VoidCallback onContinue;

  const _InsightPanel({
    super.key,
    required this.text,
    required this.accent,
    required this.onContinue,
    required this.missionSlug,
    required this.sceneTitle,
    this.facts = const [],
    this.passageRef = '',
    this.passageText = '',
    this.art,
    this.veiled = true,
    this.stampBook,
  });

  @override
  State<_InsightPanel> createState() => _InsightPanelState();
}

class _InsightPanelState extends State<_InsightPanel> {
  final _pages = PageController();
  int _page = 0;

  /// Um compartilhar por vez: o 2º toque abriria outra folha do sistema.
  bool _sharing = false;

  Future<void> _guardShare(Future<void> Function() run) async {
    if (_sharing) return;
    _sharing = true;
    try {
      await run();
    } finally {
      _sharing = false;
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Postcard? get _postcard {
    final book = (widget.stampBook ?? '').trim();
    if (book.isEmpty) return null;
    final insight = widget.text.trim();
    if (insight.isEmpty) return null;
    return Postcard(
      slug: widget.missionSlug,
      title: widget.sceneTitle,
      ref: widget.passageRef.trim(),
      insight: insight,
      art: widget.art,
      on: DateTime.now(),
    );
  }

  bool get _hasPostal => _postcard != null;

  /// Uma das três falas do Anan — muda com o dia, sem repetir sempre a mesma.
  String _shareNudge(AppLocalizations l10n) {
    return switch (DateTime.now().day % 3) {
      0 => l10n.todayShareNudgeA,
      1 => l10n.todayShareNudgeB,
      _ => l10n.todayShareNudgeC,
    };
  }

  Widget? _ananNudge(BuildContext context) {
    if (widget.text.trim().isEmpty) return null;
    final l10n = context.l10n;
    return AnanSideSpeech(
      face: CloudFace.feliz,
      child: _nudgeText(
        l10n,
        mark: AnanSpeechBubble.mark,
        ink: AnanSpeechBubble.ink,
      ),
    );
  }

  /// A fala do Anan dentro da placa "O que o texto diz".
  Widget? _ananInFacts(BuildContext context) {
    if (widget.text.trim().isEmpty) return null;
    final a = Appearance.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          const CloudMascot(face: CloudFace.feliz, size: 44, react: false),
          const SizedBox(width: 12),
          Expanded(
            child: _nudgeText(context.l10n, mark: a.textSecondary, ink: a.text),
          ),
        ],
      ),
    );
  }

  Widget _nudgeText(
    AppLocalizations l10n, {
    required Color mark,
    required Color ink,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.todayShareNudgeMark,
          style: AppTypography.body(
            size: 12,
            weight: FontWeight.w800,
            color: mark,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _shareNudge(l10n),
          style: AppTypography.body(size: 15, height: 1.3, color: ink),
        ),
      ],
    );
  }

  Future<void> _shareInsight() async {
    AnalyticsService.instance.logEvent('today_share', {'source': 'scene_end'});
    await shareTodayCard(
      context,
      insight: widget.text,
      verseRef: widget.passageRef,
      art: widget.art,
      facts: [for (final f in widget.facts) f.text],
    );
    final ref = widget.passageRef.trim();
    if (!mounted || ref.isEmpty) return;
    await context.read<ProgressService>().recordSharedVerse(ref);
  }

  Future<void> _sharePostcard() async {
    final card = _postcard;
    if (card == null) return;
    AnalyticsService.instance.logEvent('today_share', {
      'source': 'scene_end_postcard',
    });
    await sharePostcardFlow(context, card);
  }

  Widget? _shareButton(BuildContext context) {
    if (widget.text.trim().isEmpty) return null;
    final onPostal = _hasPostal && _page == 1;
    return GhostCta(
      label: onPostal
          ? context.l10n.todaySharePostcard
          : context.l10n.todayShareInsight,
      leading: CinematicGlyph.share,
      expanded: true,
      onTap: () => _guardShare(onPostal ? _sharePostcard : _shareInsight),
    );
  }

  Widget _dots(AppearanceStyle a) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 2; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          AnimatedContainer(
            duration: AppMotion.quick,
            width: _page == i ? 18 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: _page == i
                  ? AppRoles.reward
                  : a.textFaint.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
          ),
        ],
      ],
    );
  }

  Widget _postalSlide(Postcard postcard, double height) {
    final a = Appearance.of(context);
    final width = (height * 0.72).clamp(200.0, 320.0);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: a.cardFillSoft,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: a.cardBorder),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(
              context.l10n.todayPostcardSlideHint,
              style: AppTypography.body(
                size: 12,
                weight: FontWeight.w800,
                color: AppRoles.reward,
              ).copyWith(letterSpacing: 1.2),
            ),
          ),
          Expanded(
            child: Center(
              child: Transform.rotate(
                angle: -0.03,
                child: PostcardView(
                  postcard: postcard,
                  width: width,
                  reveal: 1,
                  postmark: 1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _stageCarousel({required double? stageHeight}) {
    final postcard = _postcard;
    final stage = TodayStage(
      insight: widget.text,
      art: widget.art,
      veiled: widget.veiled,
      stampBook: widget.stampBook,
      reference: widget.passageRef,
      on: DateTime.now(),
      accent: widget.accent,
      showCloud: widget.text.trim().isEmpty,
      height: stageHeight,
    );
    if (postcard == null) return stage;

    return LayoutBuilder(
      builder: (context, box) {
        final h = stageHeight ?? box.maxHeight;
        final a = Appearance.of(context);
        return Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  stageHeight == null
                      ? stage
                      : SizedBox(height: h, child: stage),
                  _postalSlide(postcard, h),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _dots(a),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final anan = widget.facts.isEmpty ? _ananNudge(context) : null;
    final share = _shareButton(context);
    final stageH = widget.facts.isEmpty
        ? null
        : (MediaQuery.sizeOf(context).height * 0.38).clamp(280.0, 340.0);
    final carousel = _stageCarousel(stageHeight: stageH);
    final cta = CopperCta(
      label: context.l10n.commonContinue,
      onTap: widget.onContinue,
      trailing: null,
    );
    final actions = <Widget>[
      if (share != null) ...[share, const SizedBox(height: AppSpace.sm)],
      cta,
    ];
    if (widget.facts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpace.sm),
            Expanded(child: carousel),
            if (anan != null) ...[const SizedBox(height: AppSpace.md), anan],
            const SizedBox(height: AppSpace.md),
            ...actions,
            const SizedBox(height: AppSpace.sm),
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpace.sm),
                  SizedBox(
                    height: (stageH ?? 320) + (_hasPostal ? 28 : 0),
                    child: carousel,
                  ),
                  const SizedBox(height: AppSpace.md),
                  TodayFacts(
                    header: _ananInFacts(context),
                    facts: widget.facts,
                    passageRef: widget.passageRef,
                    passageText: widget.passageText,
                    accent: widget.accent,
                  ),
                  const SizedBox(height: AppSpace.lg),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: actions,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Palco do versículo. Com [brandBack], um toque gira a carta e mostra a marca.
class _WitnessPlate extends StatelessWidget {
  final Color accent;
  final String? reference;
  final Widget child;
  final bool brandBack;
  final VoidCallback? onStudy;

  /// Toque na etiqueta do versículo: abre o trecho em corpo de leitura.
  final VoidCallback? onOpenReading;
  final GlobalKey? studyKey;
  final int flipSignal;

  const _WitnessPlate({
    required this.accent,
    required this.child,
    this.reference,
    this.brandBack = false,
    this.onStudy,
    this.onOpenReading,
    this.studyKey,
    this.flipSignal = 0,
  });

  @override
  Widget build(BuildContext context) {
    final face = _face(context);
    if (!brandBack) return face;
    return BrandFlipCard(accent: accent, front: face, flipSignal: flipSignal);
  }

  Widget _face(BuildContext context) {
    final ref = (reference ?? '').trim();
    // Mesmo palco dos gestos: a mesma etiqueta e o mesmo toque.
    final tag = VerseTag(reference: ref, onTap: onOpenReading);
    return StagePlate(
      accent: accent,
      tint: true,
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ref.isNotEmpty) ...[
            onStudy == null
                ? Center(child: tag)
                : Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: tag,
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Mesmo formato da etiqueta do versículo; amarelo =
                      // ação (Original abre o Strong).
                      KeyedSubtree(
                        key: studyKey,
                        child: Builder(
                          builder: (context) {
                            final ink = Appearance.of(
                              context,
                            ).ink(AppRoles.action);
                            return StageTag(
                              icon: CinematicIcon(
                                glyph: CinematicGlyph.book,
                                size: 15,
                                accent: ink,
                                framed: false,
                              ),
                              label: context.l10n.lessonStudyRefCta,
                              color: ink,
                              lit: true,
                              onTap: onStudy,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
            const SizedBox(height: 14),
          ],
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(child: child),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Pinta fora da tela no intro para aquecer shaders do veredito.
class _ActWarmup extends StatelessWidget {
  const _ActWarmup();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CloudMascot(face: CloudFace.erro, size: 64),
        const CloudMascot(face: CloudFace.sucesso, size: 64),
        const CinematicIcon(
          glyph: CinematicGlyph.refresh,
          size: 18,
          accent: AppColors.inkOnAccent,
          framed: false,
        ),
        Transform.translate(
          offset: const Offset(6, 0),
          child: const SizedBox(width: 48, height: 48),
        ),
        const SizedBox(
          width: 18,
          height: 18,
          // Determinado: aquece o shader do arco sem animar para sempre
          // (o indeterminado repintava a intro a cada frame).
          child: CircularProgressIndicator(
            value: 0.7,
            strokeWidth: 2,
            color: AppColors.inkOnAccent,
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: Appearance.of(context).stageFill,
            borderRadius: BorderRadius.circular(AppMetrics.heroRadius),
            boxShadow: AppMetrics.cardShadow(elevated: true),
          ),
          child: const SizedBox(width: 120, height: 64),
        ),
      ],
    );
  }
}

/// Um guia do Anan aberto na cena: a parte (entrada ou 1ª pergunta), as
/// falas e quem fala.
class _GuideRun {
  final String part;
  final List<AnanGuideStep> steps;
  final GlobalKey speaker;
  final GlobalKey bubble;
  final ValueChanged<int> onStep;
  final done = Completer<AnanGuideEnd>();

  _GuideRun({
    required this.part,
    required this.steps,
    required this.speaker,
    required this.bubble,
    required this.onStep,
  });
}

/// Pulso do passo em jogo: some e volta devagar. Sem animação do sistema,
/// fica aceso parado.
class _StepBlink extends StatefulWidget {
  final Widget child;

  const _StepBlink({required this.child});

  @override
  State<_StepBlink> createState() => _StepBlinkState();
}

class _StepBlinkState extends State<_StepBlink>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return FadeTransition(
      opacity: Tween<double>(
        begin: 1,
        end: 0.3,
      ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}
