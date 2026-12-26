import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/curated_trails.dart';
import '../data/entry_trails.dart';
import '../l10n/app_language.dart';
import '../data/question_bank.dart';
import '../data/season_walk_catalog.dart';
import '../data/trail_art.dart';
import '../data/trail_repository.dart';
import '../models/scene_takeaway.dart';
import '../models/caravan_pilgrim_profile.dart';
import '../models/difficulty.dart';
import '../models/pilgrim_medals.dart';
import '../services/scene_checkpoint_service.dart';
import '../services/app_update_service.dart';
import '../services/analytics_service.dart';
import '../services/backend_service.dart';
import '../services/companion_service.dart';
import '../services/corner_service.dart';
import '../services/league_service.dart';
import '../services/progress_service.dart';
import '../services/remote_config_service.dart';
import '../services/sound_service.dart';
import '../services/room_service.dart';
import '../theme/app_theme.dart';
import '../utils/difficulty_visuals.dart';
import '../utils/store_rating_pace.dart';
import '../utils/appearance.dart';
import '../utils/day_phase.dart';
import '../utils/difficulty_trails.dart';
import '../utils/mascot_messages.dart';
import '../models/trail.dart';
import '../services/bible_service.dart';
import '../widgets/journey.dart';
import '../widgets/store_rating_sheet.dart';
import '../widgets/book_finished_sheet.dart';
import '../utils/plus_access.dart';
import '../utils/trail_progress.dart';
import '../utils/tomorrow_hook.dart';
import '../models/corner_challenge.dart';
import '../widgets/act_feel.dart';
import '../widgets/companion_invite_prompt_sheet.dart';
import '../widgets/cinematic_icon.dart';
import '../utils/app_glyphs.dart';
import '../widgets/cloud_mascot.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/immersive_background.dart';
import '../widgets/invite_qr_sheet.dart';
import '../widgets/mascot_bubble.dart';
import '../widgets/anan_speech.dart';
import '../widgets/postcard.dart';
import '../widgets/relic_panel.dart';
import '../widgets/reminder_prompt_sheet.dart';
import '../widgets/scene_takeaways_sheet.dart';
import '../widgets/share_seal_card.dart';
import '../widgets/streak_repair_banner.dart';
import 'home_screen.dart';
import 'main_shell.dart';
import '../widgets/ui_primitives.dart';
import '../widgets/set_piece.dart';
import '../widgets/user_avatar.dart';
import '../services/subscription_service.dart';
import 'lesson_screen.dart';
import 'paywall_screen.dart';
import 'trail_map_screen.dart';
import 'support_screen.dart';
import '../services/advent_prize_service.dart';
import '../utils/quiet_error.dart';

class CelebrationScreen extends StatefulWidget {
  final String missionSlug;
  final int steps;
  final int correct;
  final int total;
  final String trailSlug;
  final bool isBoss;
  final bool isReplay;
  final bool perfect;

  /// Lâmpadas acabaram: tentativa — não fecha a cena nem conta na semana.
  final bool failed;
  final String? todayInsight;

  /// Título da cena, para o postal.
  final String? sceneTitle;

  /// Referência bíblica do postal (vazia = postal sem marca na Bíblia).
  /// `null` = este fim não dá postal (prática, revisão).
  final String? postcardRef;

  /// A cena veio pela própria trilha: a 1ª feita a põe em Minhas trilhas.
  final bool choosesTrail;

  /// O que a pessoa viu no texto (frases de acerto) e o que ficou para rever.
  final List<SceneTakeaway> takeaways;

  /// Cena do Advento (temporada): sem "Próxima cena" de outra trilha — sem
  /// Plus, a trilha da cena não passa na vaga e o amanhã caía na trilha
  /// ativa (Ansiedade). A saída volta para a tela da temporada.
  final bool fromSeasonWalk;

  /// Cena aberta pelo grupo: conta no grupo, não na trilha de origem.
  final bool fromGroup;

  /// Cena feita fora da própria trilha (Caminhada, grupo).
  bool get outsideTrail => fromSeasonWalk || fromGroup;

  const CelebrationScreen({
    super.key,
    required this.missionSlug,
    required this.steps,
    required this.correct,
    required this.total,
    required this.trailSlug,
    this.isBoss = false,
    this.isReplay = false,
    this.perfect = false,
    this.failed = false,
    this.todayInsight,
    this.sceneTitle,
    this.postcardRef,
    this.choosesTrail = false,
    this.takeaways = const [],
    this.fromSeasonWalk = false,
    this.fromGroup = false,
  });

  @override
  State<CelebrationScreen> createState() => _CelebrationScreenState();
}

class _CelebrationScreenState extends State<CelebrationScreen>
    with TickerProviderStateMixin {
  bool _saved = false;

  /// Sequência antes desta missão — o número anima de ontem para hoje.
  int? _streakBefore;

  /// A sequência subiu agora (primeira missão do dia): momento próprio.
  bool _streakUp = false;
  bool _trailComplete = false;
  int _awardedSteps = 0;

  /// Desconto da meta do dia no card de passos ("Além da meta · 50%").
  String? _stepsLabel;
  bool _leaving = false;
  String? _medalLine;

  /// Ritmo: a meta do dia fechou agora, ou a cena valeu menos por já ter
  /// passado dela ("amanhã voltam a valer 100%").
  String? _paceLine;

  /// Prêmio de constância pago por esta cena (meta batida agora).
  int _constancyPrize = 0;
  int _constancyRun = 0;
  CharacterSeal? _newSeal;

  /// Fala do Anan que mostra a escada dos modos a quem foi bem em
  /// Observação (no lugar da fala comum, até [_modeHintMax] vezes).
  String? _modeHint;
  static const _modeHintMax = 3;
  static const _modeHintSeenKey = 'mode_hint_seen';

  /// Postal revelado por esta cena (1ª vez), mostrado depois da contagem.
  Postcard? _newPostcard;
  CornerChallenge? _closedCorner;
  final _stageKey = GlobalKey();
  final _cloudKey = GlobalKey();
  Offset? _rainSource;
  double _rainSpan = 0;
  bool _rainLocked = false;
  bool _rainCapturePending = false;
  TrailDifficulty? _currentMode;
  TrailDifficulty? _nextMode;
  DifficultyMeta? _nextMeta;
  TomorrowHook? _hook;
  bool _hookResolved = false;

  late final AnimationController _entrance;
  late final AnimationController _pulse;
  late final AnimationController _count;
  late final AnimationController _claimPop;

  late final Animation<double> _heroScale;
  late final Animation<double> _heroGlow;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _bodyOpacity;
  late final Animation<Offset> _bodySlide;
  late final Animation<double> _statsOpacity;
  late final Animation<Offset> _statsSlide;
  late final Animation<double> _ctaOpacity;
  late final Animation<Offset> _ctaSlide;
  late final Animation<double> _countProgress;
  late final Animation<double> _claimScale;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
    // Após a entrada, congela o fôlego da atmosfera — loop infinito
    // competia com I/O de completeMission e com o restante da UI.
    Future<void>.delayed(const Duration(milliseconds: 4200), () {
      if (!mounted || !_pulse.isAnimating) return;
      _pulse.stop();
      _pulse.value = 0.5;
    });
    _count = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _claimPop = AnimationController(vsync: this, duration: AppMotion.slow);
    _claimScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.14,
        ).chain(CurveTween(curve: AppMotion.pop)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.14,
          end: 1.0,
        ).chain(CurveTween(curve: AppMotion.enter)),
        weight: 55,
      ),
    ]).animate(_claimPop);

    _heroScale = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.55, curve: AppMotion.spring),
    );
    _heroGlow = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.45, curve: AppMotion.enter),
    );
    _titleOpacity = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.28, 0.58, curve: AppMotion.enter),
    );
    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.28, 0.62, curve: AppMotion.enter),
          ),
        );
    _bodyOpacity = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.38, 0.68, curve: AppMotion.enter),
    );
    _bodySlide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.38, 0.72, curve: AppMotion.enter),
          ),
        );
    _statsOpacity = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.48, 0.78, curve: AppMotion.enter),
    );
    _statsSlide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.48, 0.82, curve: AppMotion.enter),
          ),
        );
    _ctaOpacity = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.62, 1.0, curve: AppMotion.enter),
    );
    _ctaSlide = Tween<Offset>(begin: const Offset(0, 0.28), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.62, 1.0, curve: AppMotion.enter),
          ),
        );
    _countProgress = CurvedAnimation(parent: _count, curve: AppMotion.enter);

    _count.addStatusListener((status) {
      if (status != AnimationStatus.completed || !mounted) return;
      if (widget.failed || _awardedSteps <= 0) return;
      ActHaptics.confirm();
      _claimPop.forward(from: 0);
    });

    _entrance.forward();
    Future<void>.delayed(const Duration(milliseconds: 520), () {
      if (mounted) _count.forward();
    });
  }

  @override
  void dispose() {
    _entrance.dispose();
    _pulse.dispose();
    _count.dispose();
    _claimPop.dispose();
    super.dispose();
  }

  bool _entryForkShown = false;

  /// Resultado da folha no fim da porta (motivo → Plus ou caminho grátis).
  static const _forkNone = 0;
  static const _forkNavigated = 1;
  static const _forkDismissed = 2;

  /// Fim da trilha do motivo, sem o Plus, com destino do Plus: oferece o
  /// Plus ou o caminho grátis. A flag só grava depois de uma escolha
  /// real — dismiss volta à Home e Continuar pode mostrar a folha de novo.
  Future<int> _offerEntryFork() async {
    if (_entryForkShown || _noProgress) return _forkNone;
    // Toque duplo na saída enquanto a folha carrega/está aberta: o 2º
    // toque não abre outra folha nem navega por baixo dela.
    if (_forkBusy) return _forkNavigated;
    _forkBusy = true;
    try {
      return await _offerEntryForkOnce();
    } finally {
      _forkBusy = false;
    }
  }

  bool _forkBusy = false;

  Future<int> _offerEntryForkOnce() async {
    final canon = EntryTrails.continuesTo[widget.missionSlug];
    final freeSlug = EntryTrails.freeContinuesTo[widget.missionSlug];
    if (canon == null || freeSlug == null) return _forkNone;
    if (context.read<SubscriptionService>().plusFeaturesOpen) {
      return _forkNone;
    }
    final progress = context.read<ProgressService>();
    final trails = await TrailRepository().getTrails();
    if (!mounted) return _forkNone;
    final plusTrail = trails.where((t) => t.slug == canon).firstOrNull;
    if (plusTrail == null || !PlusAccess.trailIsPlus(plusTrail)) {
      return _forkNone;
    }
    final completed = progress.completedMissions;
    bool walkable(Trail t) =>
        !t.comingSoon &&
        !PlusAccess.trailIsPlus(t) &&
        !TrailProgress.isTrailCompleted(
          t,
          completed,
          clearedTrailModes: progress.clearedTrailModes,
        ) &&
        TrailProgress.isTrailUnlocked(
          t,
          trails,
          completed,
          clearedTrailModes: progress.clearedTrailModes,
        );
    final freeTrail =
        trails.where((t) => t.slug == freeSlug && walkable(t)).firstOrNull ??
        TrailProgress.findActiveTrail(
          trails,
          completed,
          clearedTrailModes: progress.clearedTrailModes,
          borrowed: progress.borrowedMissions,
          plusOpen: false,
        );
    if (freeTrail == null) return _forkNone;
    // Direto no paywall: assinar segue em [plusTrail]; o caminho grátis
    // (capítulo a capítulo) fica no rodapé do próprio paywall.
    _entryForkShown = true;
    _leaving = true;
    unawaited(
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              PaywallScreen(source: 'entry_fork', freeTrail: freeTrail),
        ),
      ),
    );
    return _forkNavigated;
  }

  /// Visitante (sem conta): depois da 1ª cena o caminho é salvar — o
  /// shell leva ao login. Nada de mapa nem próxima cena antes disso.
  bool get _isGuest => !context.read<BackendService>().isSignedIn;

  Future<void> _leaveCelebration({required bool toTrailMap}) async {
    if (_leaving) return;
    if (widget.fromSeasonWalk) {
      _leaving = true;
      try {
        await _offerRetentionPrompts();
      } catch (e, st) {
        quietError(e, st, 'scene:retention-prompts');
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      return;
    }
    final toMap = toTrailMap && !(_isGuest && !widget.failed);
    final fork = await _offerEntryFork();
    if (fork == _forkNavigated) return;
    if (fork == _forkDismissed) {
      _leaving = true;
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
      return;
    }
    if (_leaving) return;
    _leaving = true;
    try {
      await _offerRetentionPrompts();
    } catch (e, st) {
      quietError(e, st, 'scene:retention-prompts');
    }
    if (!mounted) return;
    if (toMap) {
      final canon = EntryTrails.continuesTo[widget.missionSlug];
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => TrailMapScreen(slug: canon ?? widget.trailSlug),
        ),
      );
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  /// Depois do ritmo do dia: o principal vira "Outros caminhos" (folha com
  /// Fornalha, grupo, Desafio e estação sobre a Home), se houver algum.
  bool _offersOtherPaths(ProgressService progress) =>
      _hook != null &&
      !widget.fromSeasonWalk &&
      progress.rhythmReached &&
      HomeScreen.hasGamePaths;

  Future<void> _openOtherPaths() async {
    await _leaveCelebration(toTrailMap: false);
    MainShell.goToday();
    HomeScreen.showGamePaths();
  }

  Future<void> _openTomorrow() async {
    if (_leaving) return;
    if (_isGuest) {
      await _leaveCelebration(toTrailMap: false);
      return;
    }
    final fork = await _offerEntryFork();
    if (fork == _forkNavigated) return;
    if (fork == _forkDismissed) {
      _leaving = true;
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
      return;
    }
    if (_leaving) return;
    final slug = (_hook?.missionSlug ?? '').trim();
    if (slug.isEmpty) {
      await _leaveCelebration(toTrailMap: true);
      return;
    }
    _leaving = true;
    try {
      await _askReminderOnce();
    } catch (e, st) {
      quietError(e, st, 'scene:ask-reminder');
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => LessonScreen(missionSlug: slug)),
    );
  }

  /// Replay e tentativa sem lâmpadas: não gravam progresso da cena.
  bool _paidAsReplay = false;
  bool get _noProgress => widget.isReplay || widget.failed;

  /// Mesma cena que acabou de passar pelas travas: nem progresso nem Plus
  /// se aplicam de novo (dia grátis da Caminhada, cena liberada pelo líder).
  void _retryScene() {
    if (_leaving) return;
    _leaving = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => LessonScreen(
          missionSlug: widget.missionSlug,
          skipTrailLock: true,
          plusGateDone: true,
          fromSeasonWalk: widget.fromSeasonWalk,
          fromGroup: widget.fromGroup,
        ),
      ),
    );
  }

  /// Próxima leitura desta cena, aberta e ainda não feita — o convite
  /// "Descer mais fundo". Só em trilha com camadas e cena bem-sucedida.
  TrailDifficulty? _deeperLayer(ProgressService progress) {
    if (widget.failed || !trailUsesDifficultyBank(widget.trailSlug)) {
      return null;
    }
    return progress.nextSceneLayer(widget.trailSlug, widget.missionSlug);
  }

  /// A mesma cena, uma camada abaixo: só esta cena muda de leitura.
  void _descend(TrailDifficulty d) {
    if (_leaving) return;
    _leaving = true;
    ActHaptics.tap();
    final progress = context.read<ProgressService>();
    final trailMode = progress.difficultyForTrail(widget.trailSlug);
    progress.pickSceneLayer(
      widget.missionSlug,
      d.id == trailMode ? null : d.id,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => LessonScreen(
          missionSlug: widget.missionSlug,
          skipTrailLock: true,
          plusGateDone: true,
          fromSeasonWalk: widget.fromSeasonWalk,
          fromGroup: widget.fromGroup,
        ),
      ),
    );
  }

  /// Dia 0: depois da 1ª cena concluída, uma vez só, o Peregrino+ aparece
  /// (fechável). Quem já é Plus não vê.
  Future<void> _offerFirstScenePlus() async {
    if (widget.failed || widget.isReplay) return;
    if (context.read<SubscriptionService>().hasPlus) return;
    final prefs = await SharedPreferences.getInstance();
    const key = 'plus_first_scene_offer_shown';
    if (prefs.getBool(key) ?? false) return;
    await prefs.setBool(key, true);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const PaywallScreen(source: 'first_scene'),
      ),
    );
  }

  /// Convite de Companhia, uma vez só, já na 1ª cena: quem caminha com
  /// alguém volta mais. Visitante espera ter conta (o convite precisa dela).
  /// Null: a folha não apareceu; true: o convite foi criado.
  Future<bool?> _offerCompanion() async {
    final progress = context.read<ProgressService>();
    final companions = context.read<CompanionService>();
    if (!companionInviteDue(
      enabled: RemoteConfigService.instance.companionEnabled,
      signedIn: !_isGuest,
      sceneCounted: !_noProgress,
      alreadyOffered: progress.companionInviteOffered,
      hasCompanion: companions.companions.isNotEmpty,
    )) {
      return null;
    }
    final code = await showCompanionInvitePromptSheet(
      context,
      dayTwo: progress.streak >= 2,
    );
    final created = code != null && code.isNotEmpty;
    unawaited(
      AnalyticsService.instance.logCompanionPrompt(
        invited: created,
        scenes: progress.playedMissions.length,
      ),
    );
    if (!mounted || !created) return created;
    final invite = companions.companions
        .where((c) => c.code == code)
        .firstOrNull;
    await showInviteQrSheet(
      context,
      code: code,
      title: context.l10n.celebrationInviteTitle,
      subtitle: context.l10n.celebrationInviteSubtitle,
      inviterName: progress.publicUserName,
      trailGift: invite?.giftCode != null,
    );
    return true;
  }

  Future<void> _offerRetentionPrompts() async {
    // "Seu caminho" (dia 1 de 7, horário, notificação) vem antes da oferta
    // Plus: firmar o hábito pesa mais na volta de amanhã que a venda, e
    // quem fecha o paywall já tem o lembrete.
    final progress = context.read<ProgressService>();
    var shownSheet = !progress.notificationsPrompted;
    await _askReminderOnce();
    if (!mounted) return;
    final invited = await _offerCompanion();
    if (!mounted) return;
    shownSheet = shownSheet || invited != null;
    // Quem acabou de chamar alguém sai com o convite na mão: a oferta Plus
    // fica para a próxima saída de cena.
    if (invited != true) await _offerFirstScenePlus();
    if (_noProgress) return;
    if (!mounted || shownSheet) return;
    await _askStoreRatingIfDue();
  }

  /// Convite neutro para avaliar na loja — só depois de uma cena boa, sem
  /// outra folha na mesma saída nem o aviso de atualização na sessão.
  Future<void> _askStoreRatingIfDue() async {
    if (_noProgress || _isGuest) return;
    if (AppUpdateService.promptShownThisSession) return;
    final progress = context.read<ProgressService>();
    final due = await StoreRatingPace.load(
      now: DateTime.now(),
      scenesDone: progress.playedMissions.length,
      accountAgeDays: progress.accountAgeDays,
      correct: widget.correct,
      total: widget.total,
      perfect: widget.perfect,
    );
    if (!due || !mounted) return;
    await showStoreRatingSheet(context);
  }

  /// Lembrete “até amanhã” — 1ª cena, no toque de sair (Home, mapa ou
  /// próxima cena). Quem fecha o app direto recebe o pedido na Home.
  Future<void> _askReminderOnce() async {
    if (_noProgress || widget.failed) return;
    final progress = context.read<ProgressService>();
    if (progress.notificationsPrompted) return;
    await showReminderPromptSheet(
      context,
      source: 'celebration',
      showPath: true,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_saved) {
      _saved = true;
      final progress = context.read<ProgressService>();
      // A festa usa a vez da folha; a Home não empilha outra na volta.
      progress.markPostSceneQuiet();
      final firstSealEncounter =
          !widget.failed &&
          CharacterSeals.unlocksOn(widget.missionSlug, progress.playedMissions);
      final sceneMode = progress.difficultyForScene(
        widget.trailSlug,
        widget.missionSlug,
      );
      // Dia do Advento/Quaresma feito por dentro da Caminhada: vale como
      // cena nova uma vez por dia da campanha, mesmo já feita na trilha.
      final seasonDay = widget.fromSeasonWalk && !widget.failed
          ? SeasonWalkCatalog.dayKeyFor(widget.missionSlug)
          : null;
      _awardedSteps = progress.sceneAward(
        widget.missionSlug,
        widget.steps,
        isReplay: _noProgress,
        mode: sceneMode,
        correct: widget.correct,
        seasonDay: seasonDay,
      );
      final replaysLeftBefore = progress.replaysLeftToday;
      // Camada nova (outro modo) paga cheio: não é "Refeita · 35%".
      // Trilha zerada e refeita num modo já pago também é refeita.
      _paidAsReplay =
          !widget.failed &&
          progress.paysReplayRate(
            widget.missionSlug,
            isReplay: widget.isReplay,
            mode: sceneMode,
            seasonDay: seasonDay,
          );
      final postcardRef = widget.postcardRef;
      if (!widget.failed &&
          !_noProgress &&
          postcardRef != null &&
          !progress.postcardsOn.containsKey(widget.missionSlug)) {
        _newPostcard = Postcard(
          slug: widget.missionSlug,
          title: widget.sceneTitle ?? '',
          ref: postcardRef,
          insight: (widget.todayInsight ?? '').trim(),
          art: TrailArt.ofScene(widget.trailSlug, widget.missionSlug),
          on: DateTime.now(),
        );
      }
      if (widget.failed) {
        _hookResolved = true;
      } else {
        unawaited(_resolveTomorrowHook(progress));
      }
      // A tela mostrava a sequência viva (0 depois de um intervalo).
      _streakBefore = progress.streakNow;
      final walkedBefore = progress.walkedToday;
      // Fanfarra junto da entrada do herói — não espera rede/salvamento.
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!mounted) return;
        if (widget.failed) return;
        if (widget.perfect) {
          SoundService.instance.playStreak();
        } else {
          SoundService.instance.playComplete(boss: widget.isBoss);
        }
      });
      // Serviços lidos agora: o resto roda depois de awaits e pode
      // seguir com a tela já fechada.
      final backend = context.read<BackendService>();
      final league = context.read<LeagueService>();
      final rooms = context.read<RoomService>();
      final corners = context.read<CornerService>();
      progress
          .completeMission(
            widget.missionSlug,
            widget.steps,
            isReplay: _noProgress,
            correct: widget.correct,
            total: widget.total,
            alsoComplete: {...CuratedTrails.linkedScenes(widget.missionSlug)},
            mode: trailUsesDifficultyBank(widget.trailSlug)
                ? progress.difficultyForScene(
                        widget.trailSlug,
                        widget.missionSlug,
                      ) ??
                      TrailDifficulty.semente.id
                : null,
            layerDone: !widget.failed,
            seasonDay: seasonDay,
            outsideTrail: widget.outsideTrail,
            postcardRef: _newPostcard == null ? null : widget.postcardRef,
            chooseTrail: widget.choosesTrail ? widget.trailSlug : null,
          )
          .then((awarded) async {
            // Cena gravada: agora a parada pode sair (a cena a mantinha até
            // aqui para um fechamento do app não perder tudo).
            unawaited(
              SceneCheckpointService.instance.clear(widget.missionSlug),
            );
            if (mounted) setState(() => _awardedSteps = awarded);
            if (!mounted) return;
            final l10n = context.l10n;
            if (widget.missionSlug == ProgressService.practiceMistakesSlug) {
              setState(() => _stepsLabel = l10n.celebrationStatStepsReview);
            } else if (_paidAsReplay && replaysLeftBefore == 0) {
              setState(() {
                _paidAsReplay = false;
                _stepsLabel = l10n.celebrationStatStepsReplayDone;
              });
            }
            // Dia da Caminhada refeito também pode ser a 1ª cena nova do dia.
            if (!_noProgress || seasonDay != null) {
              if (progress.lastConstancyPrize > 0) {
                setState(() {
                  _constancyPrize = progress.lastConstancyPrize;
                  _constancyRun = progress.lastConstancyRun;
                });
              }
              // Chegou ao ritmo de hoje: sugere mudar de caminho (a cena
              // continua valendo cheio; nada fecha), se houver outro.
              if (progress.rhythmReached &&
                  !widget.fromSeasonWalk &&
                  HomeScreen.hasGamePaths) {
                setState(
                  () => _paceLine = l10n.celebrationRhythmLine(
                    progress.scenesToday,
                  ),
                );
              }
            }
            if (mounted &&
                !walkedBefore &&
                progress.streak > (_streakBefore ?? 0)) {
              setState(() => _streakUp = true);
              // O número do card de sequência sobe com a contagem: o toque e
              // o som marcam a subida.
              Future.delayed(const Duration(milliseconds: 700), () {
                if (!mounted) return;
                ActHaptics.success();
                SoundService.instance.playStreak();
              });
            }
            if (mounted && !widget.failed && !_noProgress) {
              unawaited(_runSetPieces(progress));
            }
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);
            // Depois do Natal a Home já conta até a próxima; a que acabou
            // há pouco ainda credita o dia atrasado.
            final campaigns = [
              SeasonWalkCatalog.current(today),
              ?SeasonWalkCatalog.justEnded(today),
            ];
            for (final campaign in campaigns) {
              // Falha não credita o dia da Caminhada; refazer a cena, sim.
              if (widget.failed) break;
              for (final d in campaign.days) {
                if (d.missionSlug != widget.missionSlug) continue;
                final date = d.dateOn(campaign.start);
                if (date.isAfter(today)) continue;
                final ymd =
                    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                // A cena é grátis na trilha: quem fez, fez — o dia da
                // Caminhada é creditado mesmo sem Plus (a entrada pela
                // temporada e a revisão seguem do Peregrino+). Assinar
                // depois encontra a caminhada andando, não zerada.
                await progress.markWalkDate(campaign.id, ymd);
                break;
              }
            }
            if (!widget.failed) {
              unawaited(
                AdventPrizeService.instance.sceneFinished(widget.missionSlug),
              );
            }
            if (!widget.failed) {
              // Dia em que a cena foi feita (refazer conta) e aviso ao grupo
              // na hora: a cena marcada pelo grupo ou o dia do propósito
              // ficam feitos sem esperar a pessoa abrir a aba Juntos.
              await progress.markSceneDone({
                widget.missionSlug,
                ...CuratedTrails.linkedScenes(widget.missionSlug),
              });
              unawaited(
                rooms
                    .syncStudyDone(progress)
                    .then((_) => rooms.syncPlan(progress))
                    .catchError((Object e) {
                      debugPrint('celebration group sync failed: $e');
                    }),
              );
            }
            if (firstSealEncounter && mounted) {
              final seal = CharacterSeals.forMission(widget.missionSlug);
              if (seal != null) setState(() => _newSeal = seal);
            }
            // Grava na hora — o debounce de 2s perdia o dia ao reiniciar o app.
            {
              await backend.saveNow(
                progress,
                LeagueService.weekKey(),
                roomCode: rooms.activeCode,
                league: league,
              );
              try {
                final catalog = await TrailRepository().getTrails();
                final profile = CaravanPilgrimProfile.fromProgress(
                  progress: progress,
                  uid: backend.uid ?? '',
                );
                final line = PilgrimMedals.celebrationLine(
                  profile: profile,
                  catalog: catalog,
                  trailSlug: widget.trailSlug,
                  perfect: widget.perfect,
                  ctx: PilgrimMedalEvalContext.fromProgress(progress),
                );
                if (mounted && line != null) {
                  setState(() {
                    _medalLine = line.isNearMiss
                        ? line.actionMessage
                        : line.monitorMessage;
                  });
                }
              } catch (e, st) {
                quietError(e, st, 'scene:complete-medals');
              }
            }
            AnalyticsService.instance.logLessonComplete(
              missionSlug: widget.missionSlug,
              trailSlug: widget.trailSlug,
              correct: widget.correct,
              total: widget.total,
              steps: awarded > 0 ? awarded : _awardedSteps,
              isBoss: widget.isBoss,
              isReplay: widget.isReplay,
              perfect: widget.perfect,
            );
            if (!_noProgress) {
              await corners.reportMissionComplete(
                progress: progress,
                missionSlug: widget.missionSlug,
                correct: widget.correct,
                total: widget.total,
                sceneSteps: awarded > 0 ? awarded : _awardedSteps,
              );
              // Mostra a travessia desta cena assim que eu chego — fechada
              // ("Chegaram juntos") ou ainda esperando a outra pessoa.
              final uid = backend.uid ?? '';
              CornerChallenge? closed;
              for (final c in corners.mine) {
                if (c.missionSlugOf(uid) == widget.missionSlug &&
                    c.isThisWeek &&
                    c.iDone(uid)) {
                  closed = c;
                  break;
                }
              }
              if (closed != null &&
                  mounted &&
                  RemoteConfigService.instance.challengeEnabled) {
                setState(() => _closedCorner = closed);
              }
            }
            if (widget.failed) return;
            final ttv = await progress.markFirstLessonIfNeeded(
              trailSlug: widget.trailSlug,
              missionSlug: widget.missionSlug,
            );
            if (ttv != null) {
              unawaited(
                AnalyticsService.instance.logFirstLessonComplete(
                  missionSlug: widget.missionSlug,
                  trailSlug: widget.trailSlug,
                  ttvSeconds: ttv,
                ),
              );
            }
            // Marca o modo vencido mesmo se a tela já saiu; setState é guardado.
            await _resolveModeSuggestion(progress);
          });
    }
  }

  Future<void> _resolveTomorrowHook(ProgressService progress) async {
    if (_hookResolved && _hook != null) return;
    if (widget.fromSeasonWalk) {
      if (mounted) setState(() => _hookResolved = true);
      return;
    }
    final plusOpen = context.read<SubscriptionService>().plusFeaturesOpen;
    try {
      final catalog = await TrailRepository().getTrails();
      final completed = [
        ...progress.completedMissions,
        if (!widget.outsideTrail &&
            !progress.completedMissions.contains(widget.missionSlug))
          widget.missionSlug,
      ];
      final hook = TomorrowHook.resolve(
        trails: catalog,
        completed: completed,
        clearedTrailModes: progress.clearedTrailModes,
        trailModes: progress.activeTrailModes,
        pinnedModes: progress.pinnedTrailDifficulties,
        chosenAt: progress.trailChosenAt,
        seeded: progress.trailChoicesSeeded,
        completedOn: progress.missionCompletedOn,
        borrowed: progress.borrowedMissions,
        justFinishedSlug: widget.missionSlug,
        plusOpen: plusOpen,
      );
      if (hook == null) {
        // Promessa antiga não fica no lembrete nem no widget.
        await progress.setNextScene(title: '', tease: '');
        if (mounted) setState(() => _hookResolved = true);
        return;
      }
      final hydrated = (await hook.withReaderVerse()).withToday(
        widget.todayInsight,
      );
      await progress.setNextScene(
        title: hydrated.title,
        tease: hydrated.trailer,
        todayInsight: hydrated.todayInsight,
        echoQuestion: hydrated.echoQuestion,
        saveInsight: true,
      );
      if (mounted) {
        setState(() {
          _hook = hydrated;
          _hookResolved = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _hookResolved = true);
    }
  }

  /// Grandes momentos depois que a celebração assenta: marco de sequência
  /// e fim de trilha. Cada um acontece uma vez só, em sequência.
  Future<void> _runSetPieces(ProgressService progress) async {
    final pieces = <SetPiece>[];
    final l10n = context.l10n;

    final ids = <String>[];
    final streak = progress.streak;
    final goal = progress.streakGoalNow;
    final streakId = 'streak:$streak';
    if (_streakUp &&
        SetPieceMemory.isStreakMilestone(streak, goal: goal) &&
        !await SetPieceMemory.seen(streakId)) {
      ids.add(streakId);
      pieces.add(
        SetPiece(
          eyebrow: l10n.setPieceStreakEyebrow,
          title: l10n.setPieceStreakTitle(streak),
          line: streak == goal
              ? l10n.setPieceStreakGoalLine
              : l10n.setPieceStreakLine(streak),
          glyph: CinematicGlyph.flame,
          light: AppRoles.streak,
          cta: l10n.commonContinue,
          sound: SetPieceSound.streak,
        ),
      );
    }

    // Parada nova da jornada (marcada quando o momento aparece).
    final arrived = await JourneyMemory.pending(progress.steps);
    if (arrived != null && mounted) {
      ids.add('journey:${arrived.number}');
      pieces.add(journeySetPiece(context, arrived));
    }

    final trail = await TrailRepository().getTrailBySlug(widget.trailSlug);
    if (trail != null &&
        TrailProgress.isTrailCompleted(trail, progress.completedMissions)) {
      final banked = trailUsesDifficultyBank(widget.trailSlug);
      final modeId = banked
          ? (progress.difficultyForTrail(widget.trailSlug) ??
                TrailDifficulty.semente.id)
          : null;
      final mode = modeId == null ? null : TrailDifficulty.fromId(modeId);
      final trailId = 'trailEnd:${widget.trailSlug}:${modeId ?? 'base'}';
      if (!await SetPieceMemory.seen(trailId)) {
        ids.add(trailId);
        pieces.add(
          SetPiece(
            eyebrow: l10n.setPieceTrailEyebrow,
            title: trail.localizedTitle,
            line: mode == null
                ? l10n.setPieceTrailLineBase
                : l10n.setPieceTrailLine(mode.labelPt),
            glyph: CinematicGlyph.flag,
            light: AppRoles.presence,
            cta: l10n.commonContinue,
            sound: SetPieceSound.crossing,
          ),
        );
      }
    }

    // O postal já se revelou na Hoje (carimbo na pintura); aqui ficam só
    // os marcos raros. O lembrete vem no toque de sair.
    if (pieces.isEmpty) return;
    // Deixa a celebração contar os passos antes de chamar a cena grande.
    await Future<void>.delayed(const Duration(milliseconds: 2600));
    // Saiu (ou outra rota cobriu a tela) durante a espera: não abre por cima.
    if (!mounted || _leaving) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    for (var i = 0; i < pieces.length; i++) {
      if (!mounted || _leaving) return;
      if (ModalRoute.of(context)?.isCurrent == false) return;
      final journey = ids[i].startsWith('journey:')
          ? int.tryParse(ids[i].substring('journey:'.length))
          : null;
      // A chegada conta como vista ao aparecer, mesmo sem tocar o CTA.
      if (journey != null) await JourneyMemory.mark(journey);
      if (!mounted) return;
      if (await showSetPiece(context, pieces[i])) {
        await SetPieceMemory.claim(ids[i]);
      }
    }
  }

  Future<void> _resolveModeSuggestion(ProgressService progress) async {
    if (!trailUsesDifficultyBank(widget.trailSlug)) return;
    await QuestionBank.instance.ensureLoaded();
    if (!QuestionBank.instance.hasBankForTrail(widget.trailSlug)) return;

    final currentId =
        progress.difficultyForTrail(widget.trailSlug) ??
        TrailDifficulty.semente.id;
    final current =
        TrailDifficulty.fromId(currentId) ?? TrailDifficulty.semente;

    final trail = await TrailRepository().getTrailBySlug(widget.trailSlug);
    final complete =
        trail != null &&
        TrailProgress.isTrailCompleted(trail, progress.completedMissions);

    if (complete) {
      await progress.markTrailModeCleared(widget.trailSlug, current.id);
      if (mounted) setState(() => _trailComplete = true);
      await _sealBookOfChapterTrail(progress, trail);
    } else if (current == TrailDifficulty.semente) {
      await _resolveModeHint(progress);
    }

    // Sugere próximo modo só após concluir a trilha neste modo.
    final next = current.next;
    if (!complete || next == null) return;

    final meta = await QuestionBank.instance.metaFor(next);
    if (!mounted) return;
    setState(() {
      _currentMode = current;
      _nextMode = next;
      _nextMeta = meta;
    });
  }

  /// Foi bem em Observação no meio da trilha: o Anan conta que há mais
  /// duas leituras. Quem já domina Observação ouve que pode começar a
  /// próxima trilha em Compreensão.
  Future<void> _resolveModeHint(ProgressService progress) async {
    if (widget.failed || widget.isBoss || _noProgress) return;
    if (widget.total <= 0 || widget.correct * 100 < widget.total * 80) return;
    if (_newSeal != null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final seen = prefs.getInt(_modeHintSeenKey) ?? 0;
      if (seen >= _modeHintMax) return;
      await prefs.setInt(_modeHintSeenKey, seen + 1);
    } catch (_) {
      return;
    }
    if (!mounted) return;
    final l10n = context.l10n;
    setState(() {
      _modeHint = progress.observationMastered
          ? l10n.mascotModeHintMastered
          : l10n.mascotModeHint;
    });
  }

  /// Trilha capítulo a capítulo (`<livro>-cap`) terminada: o livro ganha o
  /// selo de concluído, com a festa curta se for novidade.
  Future<void> _sealBookOfChapterTrail(
    ProgressService progress,
    Trail trail,
  ) async {
    if (!trail.slug.endsWith('-cap')) return;
    final ref = [for (final m in trail.modules) ...m.missions]
        .map((m) => m.hookRef?.trim() ?? '')
        .firstWhere((r) => r.isNotEmpty, orElse: () => '');
    if (ref.isEmpty) return;
    try {
      final bible = BibleService.instance;
      final at = await bible.resolve(ref);
      final books = await bible.books();
      if (at == null || at.bookIndex < 0 || at.bookIndex >= books.length) {
        return;
      }
      final book = books[at.bookIndex];
      if (!await progress.markBookFinished(book.abbrev)) return;
      if (!mounted) return;
      await showBookFinishedSheet(context, bookName: book.name);
    } catch (e) {
      debugPrint('Selo do livro (trilha ${trail.slug}) falhou: $e');
    }
  }

  Future<void> _acceptNextMode({required bool replayThisStep}) async {
    if (_leaving) return;
    final next = _nextMode;
    if (next == null) return;
    _leaving = true;
    final progress = context.read<ProgressService>();
    final trail = await TrailRepository().getTrailBySlug(widget.trailSlug);
    if (!mounted) return;
    await progress.setTrailDifficulty(
      widget.trailSlug,
      next.id,
      missionSlugs: trail?.missionSlugs ?? const [],
    );
    if (!mounted) return;

    if (replayThisStep) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => LessonScreen(missionSlug: widget.missionSlug),
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => TrailMapScreen(slug: widget.trailSlug)),
    );
  }

  String? get _todayLine {
    final fromHook = (_hook?.todayInsight ?? '').trim();
    if (fromHook.isNotEmpty) return fromHook;
    final fromLesson = (widget.todayInsight ?? '').trim();
    return fromLesson.isEmpty ? null : fromLesson;
  }

  /// Cena fechada: a nuvem de sucesso é a origem da chuva.
  /// Selo novo ocupa o topo no lugar dela.
  bool get _cloudRain => !widget.failed && _newSeal == null;

  void _scheduleRainSource() {
    if (_rainLocked || _rainCapturePending || !_cloudRain) return;
    _rainCapturePending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rainCapturePending = false;
      if (!mounted || _rainLocked || !_cloudRain) return;
      // Espera a nuvem assentar — o slide de entrada muda a posição na tela.
      if (_entrance.value < 0.62) {
        _scheduleRainSource();
        return;
      }
      final cloud = _cloudKey.currentContext?.findRenderObject() as RenderBox?;
      final stage = _stageKey.currentContext?.findRenderObject() as RenderBox?;
      if (cloud == null || !cloud.hasSize || stage == null || !stage.hasSize) {
        _scheduleRainSource();
        return;
      }
      final y = cloud.size.height * 0.8;
      final left = cloud.localToGlobal(
        Offset(cloud.size.width * 0.04, y),
        ancestor: stage,
      );
      final right = cloud.localToGlobal(
        Offset(cloud.size.width * 0.96, y),
        ancestor: stage,
      );
      setState(() {
        _rainSource = Offset(
          ((left.dx + right.dx) / 2 / stage.size.width).clamp(0.0, 1.0),
          (left.dy / stage.size.height).clamp(0.0, 1.0),
        );
        _rainSpan = ((right.dx - left.dx) / stage.size.width).clamp(0.2, 1.0);
        _rainLocked = true;
      });
    });
  }

  CinematicGlyph get _heroGlyph {
    if (widget.failed) return CinematicGlyph.lamp;
    final seal = _newSeal;
    if (seal != null) return seal.glyph;
    if (widget.perfect) return AppGlyphs.travessia;
    if (widget.isBoss) return CinematicGlyph.podium;
    return CinematicGlyph.check;
  }

  /// Herói por papel: selo, sem erro e Travessia são recompensa; cena
  /// concluída é acerto; cena que não fechou fica neutra.
  Color get _heroAccent {
    if (widget.failed) return AppRoles.chrome;
    return AppRoles.presence;
  }

  String get _kicker {
    if (widget.failed) return CelebrationCopy.failedKicker;
    if (_newSeal != null) return context.l10n.celebrationSealKicker;
    return CelebrationCopy.kicker(
      perfect: widget.perfect,
      isReplay: widget.isReplay,
      isBoss: widget.isBoss,
    );
  }

  String get _headline {
    if (widget.failed) return CelebrationCopy.failedHeadline;
    if (_newSeal != null) return _newSeal!.name;
    return CelebrationCopy.headline(
      perfect: widget.perfect,
      isReplay: widget.isReplay,
      isBoss: widget.isBoss,
    );
  }

  Widget _centerBeat({
    required bool compact,
    required ProgressService progress,
    required bool isBoss,
    required int pct,
  }) {
    if (widget.failed) {
      return MascotBubble(
        face: CloudFace.erro,
        message: CelebrationCopy.failedDetail,
      );
    }
    if (_hook != null) {
      return _TomorrowBeat(
        hook: _hook!,
        compact: compact,
        streak: progress.streak,
        goal: progress.streakGoalNow,
        reminderHour: progress.settings.reminderHour,
      );
    }
    if (!_hookResolved) {
      return const _TomorrowBeatSkeleton();
    }
    return MascotBubble(
      showFace: false,
      message: MascotMessages.celebration(
        isBoss: isBoss,
        pct: pct,
        perfect: widget.perfect,
        isReplay: widget.isReplay,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // A festa grava medalhas, missão e sequência em série (vários notify):
    // só reconstrói quando algo que ela mostra muda.
    context.select(
      (ProgressService p) => (
        streak: p.streak,
        streakGoal: p.streakGoalNow,
        repair: p.showStreakRepairOffer,
        today: p.missionsToday,
        rhythm: p.rhythmReached,
        userName: p.publicUserName,
        steps: p.steps,
      ),
    );
    final progress = context.read<ProgressService>();
    final pct = widget.total > 0
        ? ((widget.correct / widget.total) * 100).round()
        : 100;
    final isBoss = widget.isBoss;
    final showModeUp = _nextMode != null && _nextMeta != null;
    final mode = context.select(
      (ProgressService p) => p.settings.appearanceMode,
    );
    final appearance = AppearanceStyle.resolve(mode);
    final heroAccent = _heroAccent;
    if (_cloudRain) _scheduleRainSource();

    return Appearance(
      mode: mode,
      style: appearance,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: appearance.systemOverlay,
        child: Scaffold(
          backgroundColor: DayPhaseHelper.scaffoldBackground(appearance.phase),
          body: ImmersiveBackground(
            appearance: appearance,
            child: Stack(
              key: _stageKey,
              fit: StackFit.expand,
              children: [
                // Luz cinematográfica — bloom + raios suaves. Camada própria:
                // respirar a luz não repinta o conteúdo por cima.
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_pulse, _heroGlow]),
                    builder: (context, _) {
                      final breath =
                          (math.sin(_pulse.value * math.pi * 2) + 1) / 2;
                      final reveal = _heroGlow.value;
                      return IgnorePointer(
                        child: CustomPaint(
                          painter: _CelebrationAtmospherePainter(
                            accent: heroAccent,
                            gold: AppRoles.presence,
                            breath: breath,
                            reveal: reveal,
                            perfect: widget.perfect,
                            focusY: 0.22,
                          ),
                          size: Size.infinite,
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxHeight < 820;
                      // A nuvem cede a altura que falta: em tela baixa,
                      // herói, números, Amanhã e botões cabem sem rolar.
                      final cloudSize = math
                          .min(
                            MediaQuery.sizeOf(context).width * 0.52,
                            constraints.maxHeight * (compact ? 0.2 : 0.24),
                          )
                          .clamp(compact ? 112.0 : 150.0, 228.0);
                      final hero = _HeroBeat(
                        cloudKey: _cloudRain ? _cloudKey : null,
                        cloudSize: cloudSize,
                        glyph: _heroGlyph,
                        accent: heroAccent,
                        perfect: widget.perfect,
                        isBoss: widget.isBoss,
                        compact: compact || (_hook?.hasEcho ?? false),
                        pulse: _pulse,
                        scale: _heroScale,
                        claimScale: _claimScale,
                        kicker: _kicker,
                        headline: _headline,
                        insight: (_hook?.hasEcho ?? false) ? null : _todayLine,
                        medalLine: _medalLine ?? _paceLine,
                        constancyPrize: _constancyPrize,
                        constancyRun: _constancyRun,
                        count: _countProgress,
                        awardedSteps: _awardedSteps,
                        // Cena refeita paga 35%: o card diz, não esconde.
                        stepsLabel: _paidAsReplay && !widget.failed
                            ? context.l10n.celebrationStatStepsReplay
                            : _stepsLabel,
                        streak: progress.streak,
                        streakFrom: _streakUp ? _streakBefore : null,
                        pct: pct,
                        denseStats: true,
                        // A fala dos modos vale até em tela baixa: é rara
                        // (3 vezes) e a coluna rola se faltar espaço.
                        mascot: widget.failed || (_hook?.hasEcho ?? false)
                            ? null
                            : _modeHint ??
                                  (compact
                                      ? null
                                      : MascotMessages.celebration(
                                          isBoss: isBoss,
                                          pct: pct,
                                          perfect: widget.perfect,
                                          isReplay: widget.isReplay,
                                        )),
                      );
                      Widget titled(Widget child) => FadeTransition(
                        opacity: _titleOpacity,
                        child: SlideTransition(
                          position: _titleSlide,
                          child: child,
                        ),
                      );
                      final topBlocks = <Widget>[
                        if (_newSeal != null)
                          titled(
                            ScaleTransition(
                              scale: _heroScale,
                              child: ShareSealCard(seal: _newSeal!),
                            ),
                          )
                        else
                          for (final block in hero.blocks(context))
                            titled(block),
                        // Sem Amanhã, a fala do Anan já está sob a nuvem:
                        // nada de segundo cartão de texto. Em tela baixa a
                        // nuvem não fala, então o cartão fica.
                        if (widget.failed ||
                            _hook != null ||
                            !_hookResolved ||
                            compact)
                          FadeTransition(
                            opacity: _bodyOpacity,
                            child: SlideTransition(
                              position: _bodySlide,
                              child: GlassCard(
                                color: _CelebrationPlate.fill,
                                tint: AppRoles.presence,
                                elevated: true,
                                padding: EdgeInsets.fromLTRB(
                                  (_hook?.hasEcho ?? false) ? 22 : 20,
                                  (_hook?.hasEcho ?? false)
                                      ? (compact ? 22 : 28)
                                      : (compact ? 16 : 20),
                                  (_hook?.hasEcho ?? false) ? 22 : 20,
                                  (_hook?.hasEcho ?? false)
                                      ? (compact ? 20 : 24)
                                      : (compact ? 14 : 18),
                                ),
                                child: _centerBeat(
                                  compact: compact,
                                  progress: progress,
                                  isBoss: isBoss,
                                  pct: pct,
                                ),
                              ),
                            ),
                          ),
                      ];
                      const pad = EdgeInsets.fromLTRB(24, 8, 24, 12);
                      // Itens espalhados por igual: o mesmo vão entre nuvem,
                      // números, sequência, Amanhã e botões. Se não couber,
                      // rola em vez de cortar.
                      return SingleChildScrollView(
                        padding: pad,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - pad.vertical,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (final block in topBlocks)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: block,
                                ),
                              if (showModeUp && _newSeal == null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: FadeTransition(
                                    opacity: _statsOpacity,
                                    child: SlideTransition(
                                      position: _statsSlide,
                                      child: _ModeUpgradeCard(
                                        trailComplete: _trailComplete,
                                        currentLabel:
                                            _currentMode?.labelPt ??
                                            TrailDifficulty.semente.labelPt,
                                        nextLabel: _nextMeta!.label,
                                        nextSubtitle: _nextMeta!.subtitle,
                                        onTryStep: () => _acceptNextMode(
                                          replayThisStep: true,
                                        ),
                                        onSwitchTrail: _trailComplete
                                            ? () => _acceptNextMode(
                                                replayThisStep: false,
                                              )
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                              if (widget.takeaways.isNotEmpty &&
                                  !widget.failed &&
                                  _newSeal == null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: FadeTransition(
                                    opacity: _statsOpacity,
                                    child: _TakeawaysRow(
                                      takeaways: widget.takeaways,
                                      onTap: () => showSceneTakeawaysSheet(
                                        context,
                                        takeaways: widget.takeaways,
                                        sceneTitle: widget.sceneTitle,
                                      ),
                                    ),
                                  ),
                                ),
                              if (_closedCorner != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _CornerClosedBeat(
                                    challenge: _closedCorner!,
                                    myUid: context.read<BackendService>().uid,
                                  ),
                                ),
                              FadeTransition(
                                opacity: _ctaOpacity,
                                child: SlideTransition(
                                  position: _ctaSlide,
                                  child: Column(
                                    children: [
                                      if (progress.showStreakRepairOffer) ...[
                                        const StreakRepairCelebrationCard(),
                                        const SizedBox(height: AppSpace.md),
                                      ],
                                      // Antes do ritmo do dia (2–3 cenas):
                                      // o principal é seguir. Depois, o
                                      // principal é "Outros caminhos"
                                      // (folha com Fornalha, grupo,
                                      // Desafio, estação); a próxima cena
                                      // fica como escolha.
                                      if (widget.failed) ...[
                                        CopperCta(
                                          label: context.l10n.commonTryAgain,
                                          onTap: _retryScene,
                                        ),
                                        const SizedBox(height: 10),
                                        GhostCta(
                                          label:
                                              context.l10n.celebrationBackToMap,
                                          onTap: () => _leaveCelebration(
                                            toTrailMap: true,
                                          ),
                                        ),
                                      ] else if (_hook != null &&
                                          !progress.rhythmReached) ...[
                                        CopperCta(
                                          label: context.l10n.commonNextScene,
                                          onTap: _openTomorrow,
                                        ),
                                        const SizedBox(height: 10),
                                        GhostCta(
                                          label:
                                              context.l10n.celebrationBackHome,
                                          onTap: () => _leaveCelebration(
                                            toTrailMap: false,
                                          ),
                                        ),
                                      ] else ...[
                                        // "Te vejo amanhã" mora no cartão.
                                        CopperCta(
                                          label: widget.fromSeasonWalk
                                              ? context.l10n.commonContinue
                                              : _offersOtherPaths(progress)
                                              ? context
                                                    .l10n
                                                    .celebrationOtherPaths
                                              : !_hookResolved || _hook != null
                                              ? context.l10n.celebrationBackHome
                                              : (EntryTrails.continuesTo
                                                        .containsKey(
                                                          widget.missionSlug,
                                                        )
                                                    ? context
                                                          .l10n
                                                          .commonContinue
                                                    : context
                                                          .l10n
                                                          .celebrationBackToMap),
                                          trailing: null,
                                          onTap: _offersOtherPaths(progress)
                                              ? _openOtherPaths
                                              : () => _leaveCelebration(
                                                  toTrailMap:
                                                      _hookResolved &&
                                                      _hook == null,
                                                ),
                                        ),
                                        if (_hook != null) ...[
                                          const SizedBox(height: 10),
                                          GhostCta(
                                            label: context.l10n.commonNextScene,
                                            fill: _CelebrationPlate.fill,
                                            foreground: _CelebrationPlate.ink,
                                            borderColor: _CelebrationPlate.line
                                                .withValues(alpha: 0.55),
                                            onTap: _openTomorrow,
                                          ),
                                        ],
                                      ],
                                      if (_deeperLayer(progress)
                                          case final deeper?) ...[
                                        const SizedBox(height: 4),
                                        TextCta(
                                          label:
                                              '${context.l10n.layerDeeperCta} · '
                                              '${context.l10n.layerDeeperHint(deeper.labelPt)}',
                                          leading: DifficultyVisuals.glyphFor(
                                            deeper,
                                          ),
                                          color: DifficultyVisuals.accentFor(
                                            deeper,
                                          ),
                                          onTap: () => _descend(deeper),
                                        ),
                                      ],
                                      if ((_trailComplete ||
                                              (_hook?.trailJustCompleted ??
                                                  false)) &&
                                          context
                                              .watch<SubscriptionService>()
                                              .supportConfigured) ...[
                                        const SizedBox(height: 4),
                                        TextCta(
                                          label: context
                                              .l10n
                                              .celebrationHelpContinue,
                                          leading: CinematicGlyph.gift,
                                          color: appearance.textFaint,
                                          onTap: () => openSupport(context),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (!widget.failed && (!_cloudRain || _rainSource != null))
                  ConfettiOverlay(
                    active: true,
                    cinematic: true,
                    source: _cloudRain ? _rainSource : null,
                    sourceSpan: _cloudRain ? _rainSpan : 0,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Placa clara da festa. Acompanha a nuvem; o céu da tela continua escuro.
abstract final class _CelebrationPlate {
  static const fill = Color(0xFFF4F7FB);
  static const ink = AppColors.text;
  static const muted = AppColors.textMuted;
  static const line = Color(0xFF7E96AE);
}

/// Topo da celebração — emblema, vitória e os três cartões da primeira tela.
class _HeroBeat extends StatelessWidget {
  final Key? cloudKey;
  final double cloudSize;
  final CinematicGlyph glyph;
  final Color accent;
  final bool perfect;
  final bool isBoss;
  final bool compact;
  final bool denseStats;
  final AnimationController pulse;
  final Animation<double> scale;
  final Animation<double>? claimScale;
  final String kicker;
  final String headline;
  final String? insight;
  final String? medalLine;

  /// Prêmio de constância desta cena (0 = não bateu a meta agora) e os dias
  /// seguidos com meta que ele pagou.
  final int constancyPrize;
  final int constancyRun;
  final Animation<double> count;
  final int awardedSteps;

  /// Rótulo do card de passos quando houve desconto (ex.: cena refeita).
  final String? stepsLabel;
  final int streak;

  /// Sequência de ontem — quando subiu hoje, o número parte dela.
  final int? streakFrom;
  final int pct;
  final String? mascot;

  const _HeroBeat({
    this.cloudKey,
    this.cloudSize = 200,
    required this.glyph,
    required this.accent,
    required this.perfect,
    required this.isBoss,
    required this.compact,
    required this.pulse,
    required this.scale,
    required this.kicker,
    required this.headline,
    required this.count,
    required this.awardedSteps,
    required this.streak,
    required this.pct,
    this.claimScale,
    this.streakFrom,
    this.denseStats = false,
    this.insight,
    this.medalLine,
    this.mascot,
    this.stepsLabel,
    this.constancyPrize = 0,
    this.constancyRun = 0,
  });

  /// Os blocos do herói, sem respiro entre eles: a tela de celebração os
  /// espalha por igual na altura (nuvem, números, sequência, recado).
  List<Widget> blocks(BuildContext context) {
    final a = Appearance.of(context);
    final emblemSize = compact ? 72.0 : 118.0;
    final iconSize = compact ? 28.0 : 44.0;
    // Cena fechada — limpa, bônus ou Travessia — é a nuvem. A lâmpada fica
    // só quando a cena não fechou. Título, "Cena limpa" e a linha da
    // medalha saem: a cara já diz o resultado.
    final successCloud = glyph != CinematicGlyph.lamp;
    final showKicker = !successCloud && !perfect && kicker.trim().isNotEmpty;
    final hasLine = (insight ?? '').trim().isNotEmpty;
    final hasSpeech = (mascot ?? '').trim().isNotEmpty;
    return [
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: scale,
            child: successCloud
                ? CloudMascot(
                    key: cloudKey,
                    face: CloudFace.sucesso,
                    size: cloudSize,
                  )
                : RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: pulse,
                      builder: (context, child) {
                        final breath =
                            (math.sin(pulse.value * math.pi * 2) + 1) / 2;
                        return _CelebrationEmblem(
                          accent: accent,
                          perfect: perfect,
                          breath: breath,
                          size: emblemSize,
                          child: child!,
                        );
                      },
                      child: RepaintBoundary(
                        child: CinematicIcon(
                          glyph: glyph,
                          size: iconSize,
                          accent: perfect
                              ? AppColors.inkOnAccent
                              : AppColors.night,
                          framed: false,
                        ),
                      ),
                    ),
                  ),
          ),
          // Um cartão só, preso à nuvem: a linha da cena como título e,
          // embaixo, a fala do Anan.
          if (hasLine || hasSpeech) ...[
            SizedBox(height: compact ? 8 : 12),
            AnanSpeechBubble(
              padding: EdgeInsets.fromLTRB(
                18,
                compact ? 12 : 16,
                18,
                compact ? 12 : 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasLine)
                    Text(
                      insight!.trim(),
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.display(
                        size: compact ? 18 : 21,
                        height: 1.2,
                        weight: FontWeight.w900,
                        color: AnanSpeechBubble.ink,
                      ),
                    ),
                  if (hasLine && hasSpeech) ...[
                    const SizedBox(height: 10),
                    Container(
                      height: 1,
                      width: 48,
                      color: AnanSpeechBubble.line.withValues(alpha: .35),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (hasSpeech)
                    Text(
                      mascot!.trim(),
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        size: hasLine ? 14 : 15,
                        weight: hasLine ? FontWeight.w600 : FontWeight.w700,
                        height: 1.4,
                        color: hasLine
                            ? AnanSpeechBubble.muted
                            : AnanSpeechBubble.ink,
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (showKicker) ...[
            SizedBox(height: compact ? 6 : 12),
            SectionLabel(kicker),
          ],
          if (!successCloud) ...[
            SizedBox(height: showKicker ? 6 : (compact ? 8 : 12)),
            Text(
              headline,
              textAlign: TextAlign.center,
              style: AppTypography.display(
                size: compact ? 20 : 28,
                height: 1.12,
                weight: FontWeight.w900,
                color: a.text,
              ),
            ),
          ],
          if (isBoss) ...[
            const SizedBox(height: 10),
            _ComboChip(
              label: context.l10n.crossingChip,
              color: AppRoles.presence,
            ),
          ],
          if (!successCloud && (medalLine ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            _MedalProgressLine(text: medalLine!.trim()),
          ],
        ],
      ),
      AnimatedBuilder(
        animation: count,
        builder: (context, _) {
          final t = count.value;
          final stepsShown = (awardedSteps * t).round();
          final from = streakFrom;
          final streakShown = from != null
              ? (from + (streak - from) * t).round()
              : (streak * t).round();
          final pctShown = (pct * t).round();
          return Row(
            children: [
              Expanded(
                child: _StatCard(
                  glyph: AppGlyphs.steps,
                  value: '+$stepsShown',
                  label: stepsLabel ?? context.l10n.celebrationStatSteps,
                  color: AppGlyphs.stepsColor,
                  dense: denseStats || compact,
                  claimScale: claimScale,
                ),
              ),
              SizedBox(width: denseStats || compact ? 6 : AppSpace.sm),
              Expanded(
                child: _StatCard(
                  glyph: CinematicGlyph.flame,
                  value: context.l10n.celebrationStatStreakValue(streakShown),
                  label: context.l10n.celebrationStatStreak,
                  color: AppRoles.streak,
                  dense: denseStats || compact,
                ),
              ),
              SizedBox(width: denseStats || compact ? 6 : AppSpace.sm),
              Expanded(
                child: _StatCard(
                  glyph: CinematicGlyph.check,
                  value: '$pctShown%',
                  label: context.l10n.celebrationStatAccuracy,
                  color: AppRoles.success,
                  dense: denseStats || compact,
                ),
              ),
            ],
          );
        },
      ),
      // Primeira cena do dia: o prêmio de constância aparece com o valor,
      // no tom de recompensa (tudo que dá passos mostra quanto).
      if (constancyPrize > 0)
        FadeTransition(
          opacity: count,
          child: Center(
            child: SoftBadge(
              text: context.l10n.celebrationConstancy(
                constancyRun,
                constancyPrize,
              ),
              accent: AppGlyphs.stepsColor,
              // Amarelo sobre amarelo claro não se lê: fundo cheio, tinta escura.
              solid: true,
            ),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final parts = blocks(context);
    return Column(
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0) SizedBox(height: compact ? 10 : 14),
          parts[i],
        ],
      ],
    );
  }
}

/// A chama acende: "+1 dia", a sequência nova e quanto falta para o
/// compromisso firmado no onboarding. Entra depois da contagem, com som.
class _TomorrowBeatSkeleton extends StatelessWidget {
  const _TomorrowBeatSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TomorrowKicker(label: context.l10n.celebrationTomorrowKicker),
        const SizedBox(height: 88),
      ],
    );
  }
}

class _TomorrowKicker extends StatelessWidget {
  final String label;

  const _TomorrowKicker({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: RelicHairline(accent: _CelebrationPlate.line)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: SectionLabel(label, size: 12, color: _CelebrationPlate.muted),
        ),
        const Expanded(child: RelicHairline(accent: _CelebrationPlate.line)),
      ],
    );
  }
}

/// Spoiler da próxima cena — centro da mesma tela.
class _TomorrowBeat extends StatelessWidget {
  final TomorrowHook hook;

  /// Tela baixa: título e frase um passo menores, respiros mais curtos.
  final bool compact;
  final int streak;
  final int goal;
  final int reminderHour;

  const _TomorrowBeat({
    required this.hook,
    this.compact = false,
    required this.streak,
    required this.goal,
    required this.reminderHour,
  });

  @override
  Widget build(BuildContext context) {
    if (hook.hasEcho) {
      return _EchoBeat(
        hook: hook,
        streak: streak,
        goal: goal,
        reminderHour: reminderHour,
      );
    }
    final pull = hook.trailer;
    final ref = (hook.hookRef ?? '').trim();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TomorrowKicker(label: hook.kicker),
        if (hook.trailJustCompleted &&
            (hook.trailTitle ?? '').trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          SectionLabel(
            hook.trailTitle!.trim(),
            color: _CelebrationPlate.muted,
            size: 10,
          ),
        ] else if (ref.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            ref,
            textAlign: TextAlign.center,
            style: AppTypography.label(
              size: 11,
              letterSpacing: 1.4,
              color: _CelebrationPlate.muted,
            ),
          ),
        ],
        SizedBox(height: compact ? 10 : 16),
        Text(
          hook.title,
          textAlign: TextAlign.center,
          style: AppTypography.display(
            size: compact ? 24 : 28,
            height: 1.08,
            weight: FontWeight.w900,
            color: _CelebrationPlate.ink,
          ),
        ),
        if (pull.isNotEmpty) ...[
          SizedBox(height: compact ? 8 : 12),
          Text(
            pull,
            textAlign: TextAlign.center,
            style: AppTypography.verse(
              size: compact ? 16 : 18,
              height: compact ? 1.3 : 1.38,
              fontStyle: FontStyle.italic,
              color: _CelebrationPlate.ink,
            ),
          ),
        ],
      ],
    );
  }
}

/// Cliffhanger bíblico — descoberta de hoje + pergunta aberta + título de amanhã.
class _EchoBeat extends StatelessWidget {
  final TomorrowHook hook;
  final int streak;
  final int goal;
  final int reminderHour;

  const _EchoBeat({
    required this.hook,
    required this.streak,
    required this.goal,
    required this.reminderHour,
  });

  @override
  Widget build(BuildContext context) {
    final planted = (hook.todayInsight ?? '').trim();
    final question = (hook.echoQuestion ?? '').trim();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TomorrowKicker(label: context.l10n.celebrationEchoKicker),
        const SizedBox(height: 18),
        Text(
          planted,
          textAlign: TextAlign.center,
          style: AppTypography.display(
            size: 28,
            height: 1.18,
            weight: FontWeight.w900,
            color: _CelebrationPlate.ink,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          question,
          textAlign: TextAlign.center,
          style: AppTypography.verse(
            size: 20,
            height: 1.42,
            fontStyle: FontStyle.italic,
            color: _CelebrationPlate.ink,
          ),
        ),
      ],
    );
  }
}

/// Emblema herói — anéis de pulso + glow respirando.
class _CelebrationEmblem extends StatelessWidget {
  final Color accent;
  final bool perfect;
  final double breath;
  final double size;
  final Widget child;

  const _CelebrationEmblem({
    required this.accent,
    required this.perfect,
    required this.breath,
    required this.size,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final ringColor = perfect ? AppRoles.reward : accent;
    final ring = size * 0.77;
    final glow = size * 0.70;
    final core = size * 0.67;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (var i = 0; i < 3; i++)
            Transform.scale(
              scale: 0.72 + i * 0.22 + breath * 0.06 * (i + 1),
              child: Container(
                width: ring,
                height: ring,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ringColor.withValues(
                      alpha: (0.28 - i * 0.08) * (0.55 + breath * 0.45),
                    ),
                    width: 1.4,
                  ),
                ),
              ),
            ),
          Container(
            width: glow,
            height: glow,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  (perfect ? AppRoles.reward : accent).withValues(
                    alpha: 0.1 + breath * 0.04,
                  ),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Container(
            width: core,
            height: core,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: perfect ? AppRoles.reward : accent,
              boxShadow: AppTheme.glow(
                perfect ? AppRoles.reward : accent,
                blur: 10,
              ),
            ),
            child: Center(child: child),
          ),
        ],
      ),
    );
  }
}

/// Atmosfera — bloom central, raios e poeira de luz.
class _CelebrationAtmospherePainter extends CustomPainter {
  final Color accent;
  final Color gold;
  final double breath;
  final double reveal;
  final bool perfect;
  final double focusY;

  _CelebrationAtmospherePainter({
    required this.accent,
    required this.gold,
    required this.breath,
    required this.reveal,
    required this.perfect,
    this.focusY = 0.28,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * focusY);
    final a = reveal.clamp(0.0, 1.0);

    // Bloom principal
    final bloomR = size.width * (0.55 + breath * 0.04);
    canvas.drawCircle(
      center,
      bloomR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            (perfect ? gold : accent).withValues(
              alpha: (0.08 + breath * 0.03) * a,
            ),
            (perfect ? gold : accent).withValues(alpha: 0.03 * a),
            Colors.transparent,
          ],
          stops: const [0.0, 0.35, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: bloomR)),
    );

    // Segundo glow (âmbar / teal)
    final secondary = Offset(size.width * 0.72, size.height * 0.18);
    final secR = size.width * 0.38;
    canvas.drawCircle(
      secondary,
      secR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            gold.withValues(alpha: (0.05 + breath * 0.02) * a),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: secondary, radius: secR)),
    );

    // Raios suaves do herói
    final rayPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * (math.pi * 2 / 10) + breath * 0.08;
      final len = size.width * (0.22 + (i.isEven ? 0.1 : 0.04));
      final inner = size.width * 0.09;
      final p1 =
          center + Offset(math.cos(angle) * inner, math.sin(angle) * inner);
      final p2 =
          center +
          Offset(
            math.cos(angle) * (inner + len),
            math.sin(angle) * (inner + len),
          );
      rayPaint.shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0.05 * a * (0.5 + breath * 0.2)),
          Colors.transparent,
        ],
      ).createShader(Rect.fromPoints(p1, p2));
      canvas.drawLine(p1, p2, rayPaint);
    }

    // Vinheta inferior — foco no herói
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.18 * a),
            Colors.black.withValues(alpha: 0.42 * a),
          ],
          stops: const [0.35, 0.7, 1.0],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant _CelebrationAtmospherePainter old) =>
      old.breath != breath ||
      old.reveal != reveal ||
      old.accent != accent ||
      old.perfect != perfect ||
      old.focusY != focusY;
}

class _ModeUpgradeCard extends StatelessWidget {
  final bool trailComplete;
  final String currentLabel;
  final String nextLabel;
  final String nextSubtitle;
  final VoidCallback onTryStep;
  final VoidCallback? onSwitchTrail;

  const _ModeUpgradeCard({
    required this.trailComplete,
    required this.currentLabel,
    required this.nextLabel,
    required this.nextSubtitle,
    required this.onTryStep,
    this.onSwitchTrail,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.section,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            trailComplete
                ? l10n.celebrationModeDone(currentLabel)
                : l10n.celebrationSceneDoneIn(currentLabel),
            textAlign: TextAlign.center,
            style: AppTypography.title(size: 16, color: a.text),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            trailComplete
                ? l10n.celebrationModeRetryPrompt(nextLabel, nextSubtitle)
                : l10n.celebrationModeTryPrompt(nextLabel),
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: 13,
              height: 1.35,
              color: a.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpace.md),
          CopperCta(
            label: trailComplete
                ? l10n.celebrationModeReviewCta(nextLabel)
                : l10n.celebrationModeTryCta(nextLabel),
            trailing: null,
            onTap: onTryStep,
          ),
          if (onSwitchTrail != null) ...[
            const SizedBox(height: AppSpace.sm),
            TextCta(
              label: l10n.celebrationModeSwitchCta(nextLabel),
              color: a.textSecondary,
              onTap: onSwitchTrail,
            ),
          ],
        ],
      ),
    );
  }
}

/// Linha que abre "O que você viu no texto" — curta para não roubar a tela.
class _TakeawaysRow extends StatelessWidget {
  final List<SceneTakeaway> takeaways;
  final VoidCallback onTap;

  const _TakeawaysRow({required this.takeaways, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final seen = takeaways.where((t) => !t.missed).length;
    final label = seen > 0
        ? context.l10n.takeawaysRow(seen)
        : context.l10n.takeawaysRowReviewOnly;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onTap,
        child: GlassCard(
          color: _CelebrationPlate.fill,
          tint: _CelebrationPlate.line,
          padding: AppMetrics.cardPaddingCompact,
          child: Row(
            children: [
              CinematicIcon(
                glyph: CinematicGlyph.book,
                size: AppMetrics.chipIcon,
                accent: AppRoles.presence,
                framed: false,
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.title(
                    size: 14,
                    color: _CelebrationPlate.ink,
                  ),
                ),
              ),
              CinematicIcon(
                glyph: CinematicGlyph.chevron,
                size: AppMetrics.chipIcon,
                accent: _CelebrationPlate.muted,
                framed: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CornerClosedBeat extends StatelessWidget {
  final CornerChallenge challenge;
  final String? myUid;

  const _CornerClosedBeat({required this.challenge, this.myUid});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final mine = myUid == null || challenge.iAmChallenger(myUid!)
        ? challenge.challengerName
        : challenge.opponentName;
    final theirs = myUid == null || challenge.iAmChallenger(myUid!)
        ? challenge.opponentName
        : challenge.challengerName;
    return GlassCard(
      padding: AppMetrics.cardPaddingCompact,
      child: Row(
        children: [
          SizedBox(
            width: 22 + AppMetrics.avatarMd * 2,
            height: AppMetrics.avatarMd * 2,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  child: UserAvatar(
                    name: mine,
                    seed: myUid ?? mine,
                    radius: AppMetrics.avatarMd,
                    style: PortraitStyle.avatar,
                  ),
                ),
                Positioned(
                  left: 22,
                  child: UserAvatar(
                    name: theirs,
                    seed: theirs,
                    radius: AppMetrics.avatarMd,
                    style: PortraitStyle.avatar,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  challenge.headline(myUid ?? ''),
                  style: AppTypography.title(size: 14, color: a.text),
                ),
                const SizedBox(height: 2),
                Text(
                  challenge.subline(myUid ?? ''),
                  style: AppTypography.body(size: 12, color: a.textSecondary),
                ),
                if (challenge.missionTitleOf(myUid ?? '').isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    challenge.missionTitleOf(myUid ?? ''),
                    style: AppTypography.body(size: 11, color: a.textFaint),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MedalProgressLine extends StatelessWidget {
  final String text;

  const _MedalProgressLine({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: AppTypography.label(
        size: 12,
        letterSpacing: 0.35,
        color: AppColors.medalGold.withValues(alpha: 0.88),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final CinematicGlyph glyph;
  final String value;
  final String label;
  final Color color;
  final bool dense;
  final Animation<double>? claimScale;

  const _StatCard({
    required this.glyph,
    required this.value,
    required this.label,
    required this.color,
    this.dense = false,
    this.claimScale,
  });

  @override
  Widget build(BuildContext context) {
    final claim = claimScale;
    Widget card = GlassCard(
      color: _CelebrationPlate.fill,
      padding: EdgeInsets.symmetric(
        vertical: dense ? 8 : AppSpace.section,
        horizontal: dense ? 6 : AppSpace.sm,
      ),
      radius: dense ? AppRadii.sm : AppRadii.md,
      tint: _CelebrationPlate.line,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CinematicIcon(
            glyph: glyph,
            size: dense ? AppMetrics.chipIcon : AppMetrics.iconMd,
            accent: color,
            framed: false,
          ),
          SizedBox(height: dense ? 2 : AppSpace.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: AppTypography.title(
                size: dense ? 16 : 20,
                weight: FontWeight.w900,
                color: _CelebrationPlate.ink,
              ),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label(
              size: 10,
              weight: FontWeight.w600,
              letterSpacing: 0.3,
              color: _CelebrationPlate.muted,
            ),
          ),
        ],
      ),
    );
    if (claim != null) {
      card = AnimatedBuilder(
        animation: claim,
        builder: (context, child) =>
            Transform.scale(scale: claim.value, child: child),
        child: card,
      );
    }
    return card;
  }
}

class _ComboChip extends StatelessWidget {
  final String label;
  final Color color;

  const _ComboChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return SoftBadge(text: label, accent: color, textColor: color);
  }
}
