import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../cinematic/cinematic_resolver.dart';
import '../data/trail_repository.dart';
import '../models/trail.dart';
import '../l10n/app_language.dart';
import '../models/user_intent.dart';
import '../services/analytics_service.dart';
import '../services/backend_service.dart';
import '../services/league_service.dart';
import '../services/notification_service.dart';
import '../services/progress_service.dart';
import '../services/sound_service.dart';
import '../services/tilt_parallax.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/trail_visuals.dart';
import '../widgets/act_feel.dart';
import '../widgets/cinematic_backdrop.dart';
import '../widgets/brand_trail.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/genesis_hero.dart';
import '../widgets/exercise_feedback_dialog.dart';
import '../widgets/exercise_panel.dart';
import '../widgets/genesis_hold.dart';
import '../widgets/hero_card_atmosphere.dart';
import '../widgets/immersive_background.dart';
import '../widgets/cloud_mascot.dart';
import '../widgets/anan_speech.dart';
import '../widgets/ui_primitives.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import '../utils/app_glyphs.dart';

/// Onboarding STWAY: da dor à primeira cena.
///
/// Abre com o prólogo (Gênesis 1:1–3, a luz). Depois:
/// 1. Espelho da dor: a pessoa marca o que já aconteceu com ela.
/// 2. Virada da culpa: o Anan diz que não é falta de fé e o que muda aqui
///    para a dor marcada.
/// 3. Demonstração: uma pergunta de verdade no palco (Gênesis 1:1).
/// 4. Seu caminho: trilha de entrada pela dor, uma cena por dia, horário
///    do lembrete e 7 dias para firmar (segurar).
///
/// Ao firmar, a Home abre a 1ª cena sozinha. Permissão de lembrete, conta
/// e Peregrino+ ficam para depois da 1ª cena (celebração e Home).
class OnboardingScreen extends StatefulWidget {
  /// Acabou de entrar pelo login e a conta ainda não passou pela
  /// introdução (conta nova via "Já tenho conta", ou conta criada que saiu
  /// antes de firmar). O prólogo já foi visto: começa na dor, com a conta
  /// pronta. Sem isso a pessoa voltava ao começo e ia embora.
  final bool afterSignIn;

  const OnboardingScreen({super.key, this.afterSignIn = false});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

enum _Beat { origin, pain, turn, demo, path }

/// A dor que pesa mais hoje. Cada uma é a porta de uma trilha de entrada
/// (o motivo): uma escolha só.
enum _Pain {
  stops(UserIntent.habit, 'assets/art/trail_genesis-1-11.jpg'),
  confused(UserIntent.understand, 'assets/art/trail_entender-a-biblia.jpg'),
  far(UserIntent.know, 'assets/art/trail_conhecer-a-deus.jpg'),
  peace(UserIntent.peace, 'assets/art/trail_ansiedade.jpg');

  final UserIntent intent;

  /// Pintura da trilha de entrada: janela no card e, escolhida, o mundo.
  final String art;

  const _Pain(this.intent, this.art);

  String label(AppLocalizations l10n) => switch (this) {
    _Pain.stops => l10n.onboardingPainStops,
    _Pain.confused => l10n.onboardingPainConfused,
    _Pain.far => l10n.onboardingPainFar,
    _Pain.peace => l10n.onboardingPainPeace,
  };

  /// Linha que o card abre quando escolhido: a trilha que a dor abre.
  String detail(AppLocalizations l10n) => switch (this) {
    _Pain.stops => l10n.onboardingPainStopsDetail,
    _Pain.confused => l10n.onboardingPainConfusedDetail,
    _Pain.far => l10n.onboardingPainFarDetail,
    _Pain.peace => l10n.onboardingPainPeaceDetail,
  };

  /// A virada da culpa para esta dor.
  String turnTitle(AppLocalizations l10n) => switch (this) {
    _Pain.stops => l10n.onboardingTurnTitleStops,
    _Pain.confused => l10n.onboardingTurnTitleConfused,
    _Pain.far => l10n.onboardingTurnTitleFar,
    _Pain.peace => l10n.onboardingTurnTitlePeace,
  };

  /// Por que isso acontece (tira a culpa).
  String why(AppLocalizations l10n) => switch (this) {
    _Pain.stops => l10n.onboardingTurnWhyStops,
    _Pain.confused => l10n.onboardingTurnWhyConfused,
    _Pain.far => l10n.onboardingTurnWhyFar,
    _Pain.peace => l10n.onboardingTurnWhyPeace,
  };

  /// Demonstração: um versículo da trilha desta dor e a pergunta dele.
  String demoQuestion(AppLocalizations l10n) => switch (this) {
    _Pain.stops => l10n.onboardingDemoQuestion,
    _Pain.confused => l10n.onboardingDemoQuestionConfused,
    _Pain.far => l10n.onboardingDemoQuestionFar,
    _Pain.peace => l10n.onboardingDemoQuestionPeace,
  };

  String demoVerse(AppLocalizations l10n) => switch (this) {
    _Pain.stops => l10n.onboardingDemoVerse,
    _Pain.confused => l10n.onboardingDemoVerseConfused,
    _Pain.far => l10n.onboardingDemoVerseFar,
    _Pain.peace => l10n.onboardingDemoVersePeace,
  };

  String demoAnswer(AppLocalizations l10n) => switch (this) {
    _Pain.stops => l10n.onboardingDemoAnswer,
    _Pain.confused => l10n.onboardingDemoAnswerConfused,
    _Pain.far => l10n.onboardingDemoAnswerFar,
    _Pain.peace => l10n.onboardingDemoAnswerPeace,
  };

  String demoRef(AppLocalizations l10n) => switch (this) {
    _Pain.stops => l10n.onboardingDemoRef,
    _Pain.confused => l10n.onboardingDemoRefConfused,
    _Pain.far => l10n.onboardingDemoRefFar,
    _Pain.peace => l10n.onboardingDemoRefPeace,
  };

  /// Outras palavras do versículo, para tocar (separadas por "|").
  String demoOthers(AppLocalizations l10n) => switch (this) {
    _Pain.stops => l10n.onboardingDemoOthers,
    _Pain.confused => l10n.onboardingDemoOthersConfused,
    _Pain.far => l10n.onboardingDemoOthersFar,
    _Pain.peace => l10n.onboardingDemoOthersPeace,
  };

  /// O que o versículo diz para esta dor, depois do acerto.
  String demoRight(AppLocalizations l10n) => switch (this) {
    _Pain.stops => l10n.onboardingDemoRight,
    _Pain.confused => l10n.onboardingDemoRightConfused,
    _Pain.far => l10n.onboardingDemoRightFar,
    _Pain.peace => l10n.onboardingDemoRightPeace,
  };

  /// O que muda no Stway para esta dor (virada).
  String answer(AppLocalizations l10n) => switch (this) {
    _Pain.stops => l10n.onboardingTurnStops,
    _Pain.confused => l10n.onboardingTurnConfused,
    _Pain.far => l10n.onboardingTurnFar,
    _Pain.peace => l10n.onboardingTurnPeace,
  };
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  static const _beats = _Beat.values;

  final _tilt = TiltParallax();
  late final AnimationController _scene;
  late final AnimationController _breath;
  late final AnimationController _world;
  late final AnimationController _cut;

  late int _index = widget.afterSignIn ? _Beat.pain.index : 0;
  bool _finishing = false;
  bool _transitioning = false;
  bool _landed = false;

  /// O prólogo acendeu (a pessoa segurou até a luz): o botão aparece.
  bool _originLit = false;

  /// Pulou ("Pular") direto para o caminho, com os padrões.
  bool _skipped = false;

  // Escolhas do onboarding (salvas em _finish).
  _Pain? _pain;
  bool _demoSolved = false;
  int _demoMisses = 0;
  int _reminderHour = 20;
  bool _hourTouched = false;
  final _startedAt = DateTime.now();

  /// Mesmos horários da folha de lembrete da Home.
  static const reminderHours = [7, 12, 20];

  /// Primeira meta curta, para ser cumprida.
  static const streakGoal = 7;

  /// Já anda uma trilha (rever introdução, reinstalação): a dor não muda o
  /// caminho, porque a Home segue a última trilha andada. O motivo salvo
  /// fica; trocar, só em Ajustes.
  bool _keepIntent = false;
  UserIntent? _savedIntent;

  late TrailShot _fromWorld = widget.afterSignIn
      ? _worldFor(_Beat.pain)
      : GenesisHero.endShot;
  late TrailShot _toWorld = _worldFor(_beat);

  _Beat get _beat => _beats[_index];

  /// Motivo que vai para os ajustes: a primeira dor marcada.
  UserIntent get _intent => _keepIntent && _savedIntent != null
      ? _savedIntent!
      : (_pain ?? _Pain.stops).intent;

  static Duration _durationFor(_Beat beat) => switch (beat) {
    _Beat.origin => const Duration(milliseconds: 6500),
    // A virada tem três tempos: riscar a frase, a virada, o Anan.
    _Beat.turn => const Duration(milliseconds: 4200),
    _ => const Duration(milliseconds: 1280),
  };

  // A trilha STWAY fica parada; a luz cresce a cada ato até o caminho
  // inteiro aceso.
  static TrailShot _worldFor(_Beat beat) => switch (beat) {
    _Beat.origin => GenesisHero.endShot,
    _Beat.pain => TrailShot.rest.copyWith(
      exposure: 0.9,
      glow: 0.85,
      lit: 0.18,
      stars: 0.9,
    ),
    _Beat.turn => TrailShot.rest.copyWith(
      exposure: 0.95,
      glow: 1,
      lit: 0.3,
      stars: 0.85,
    ),
    _Beat.demo => TrailShot.rest.copyWith(
      exposure: 1,
      glow: 0.7,
      lit: 0.62,
      lamps: 1,
      stars: 0.8,
    ),
    _Beat.path => TrailShot.rest.copyWith(
      exposure: 1,
      glow: 1,
      lit: 1,
      lamps: 1,
      stars: 0.75,
    ),
  };

  void _pickPain(_Pain pain) {
    if (pain == _pain) return;
    ActHaptics.confirm();
    // Outra dor, outro versículo na demonstração: começa de novo.
    setState(() {
      _pain = pain;
      _demoSolved = false;
      _demoMisses = 0;
    });
    _logChoice('pain', pain.name);
  }

  void _onDemo(bool right) {
    if (_demoSolved) return;
    if (right) {
      setState(() => _demoSolved = true);
    } else {
      _demoMisses++;
    }
    unawaited(
      AnalyticsService.instance.logEvent('onboarding_demo', {
        'result': right ? 'right' : 'wrong',
        'misses': _demoMisses,
      }),
    );
  }

  void _pickHour(int hour) {
    _hourTouched = true;
    if (hour == _reminderHour) return;
    ActHaptics.tap();
    setState(() => _reminderHour = hour);
    _logChoice('reminder_hour', hour);
  }

  void _openLogin() {
    unawaited(
      AnalyticsService.instance.logEvent('onboarding_have_account', const {}),
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LoginScreen(fromOnboarding: true),
      ),
    );
  }

  // Funil do onboarding: onde a pessoa para, o que escolhe, se conclui.
  void _logStep() => unawaited(
    AnalyticsService.instance.logEvent('onboarding_step', {
      'step': _index + 1,
      'name': _beat.name,
    }),
  );

  void _logChoice(String field, Object value) => unawaited(
    AnalyticsService.instance.logEvent('onboarding_choice', {
      'field': field,
      'value': '$value',
      'step': _beat.name,
    }),
  );

  @override
  void initState() {
    super.initState();

    _scene = AnimationController(vsync: this, duration: _durationFor(_beat))
      ..addListener(_onSceneTick);

    // Loop começa em didChangeDependencies (respeita movimento reduzido).
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 7600),
    );

    _world = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _cut = AnimationController(vsync: this, duration: AppMotion.gentle);

    final progress = context.read<ProgressService>();
    _keepIntent =
        progress.lastMissionSlug != null || progress.trailChosenAt.isNotEmpty;
    _savedIntent = progress.settings.intent;
    // Quem já escolheu um horário (rever introdução) mantém o dele.
    if (progress.notificationsPrompted &&
        reminderHours.contains(progress.settings.reminderHour)) {
      _reminderHour = progress.settings.reminderHour;
    }

    // Já está no cache da splash; o fundo repinta a cada quadro.
    BrandTrail.ensureLoaded().then((_) {}, onError: (_) {});
    // Pinturas das trilhas prontas antes da dor (sem piscar ao escolher).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final pain in _Pain.values) {
        precacheImage(
          ResizeImage(AssetImage(pain.art), width: _PainWorld.cacheWidth),
          context,
        ).catchError((_) {});
      }
    });
    _scene.forward();
    _world.forward();
    _logStep();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Com movimento reduzido o fôlego fica parado: sem isso o fundo
    // (trilha em tela cheia) repintava a cada quadro sem mudar nada.
    // O acelerômetro também: cada leitura (50/s) reconstruía o fundo.
    if (MediaQuery.disableAnimationsOf(context)) {
      _breath.stop();
      _tilt.stop();
    } else if (!_breath.isAnimating) {
      _breath.repeat();
      _tilt.start();
    }
  }

  @override
  void dispose() {
    _scene.removeListener(_onSceneTick);
    _scene.dispose();
    _breath.dispose();
    _world.dispose();
    _cut.dispose();
    _tilt.dispose();
    super.dispose();
  }

  void _onSceneTick() {
    if (_landed || _scene.status != AnimationStatus.forward) return;
    // O prólogo tem a própria vibração (GenesisHold).
    if (_beat == _Beat.origin) return;
    if (_scene.value < 0.48) return;
    _landed = true;
    ActHaptics.tap();
  }

  Future<void> _goNext() async {
    if (_finishing || _transitioning || !_canAdvance) return;
    if (_beat == _Beat.pain) {
      unawaited(
        AnalyticsService.instance.logEvent('onboarding_pain', {
          'pain': _pain!.name,
          'trail': _pain!.intent.entryTrailSlug,
        }),
      );
    }
    if (_index >= _beats.length - 1) {
      await _finish();
      return;
    }
    await _cutTo(_index + 1);
  }

  /// "Pular": o caminho, com os padrões.
  void _skipToPath() {
    if (_finishing || _transitioning) return;
    _skipped = true;
    _logChoice('skip', _beat.name);
    unawaited(_cutTo(_Beat.path.index));
  }

  Future<void> _cutTo(int index) async {
    _transitioning = true;
    FocusManager.instance.primaryFocus?.unfocus();
    ActHaptics.light();

    await _cut.animateTo(
      1,
      duration: AppMotion.standard,
      curve: AppMotion.exit,
    );
    if (!mounted) return;

    final next = _beats[index];
    _scene.value = 0;
    _scene.duration = _durationFor(next);
    _landed = false;
    setState(() {
      _fromWorld = _toWorld;
      _index = index;
      _toWorld = _worldFor(next);
      _transitioning = false;
    });
    _logStep();
    _world.forward(from: 0);
    unawaited(
      _cut.animateTo(0, duration: AppMotion.slow, curve: AppMotion.enter),
    );
    unawaited(_scene.forward());
  }

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    unawaited(
      AnalyticsService.instance.logEvent('onboarding_complete', {
        'skipped': _skipped ? 1 : 0,
        'at_step': _beat.name,
        'pain': _pain?.name ?? 'none',
        'demo_solved': _demoSolved ? 1 : 0,
        'demo_misses': _demoMisses,
        'streak_goal': streakGoal,
        'reminder_hour': _reminderHour,
        'intent': _intent.name,
        'seconds': DateTime.now().difference(_startedAt).inSeconds,
      }),
    );
    ActHaptics.confirm();
    FocusManager.instance.primaryFocus?.unfocus();

    try {
      final progress = context.read<ProgressService>();
      final backend = context.read<BackendService>();
      final league = context.read<LeagueService>();
      await progress.updateSettings(
        progress.settings.copyWith(
          streakGoal: streakGoal,
          // Quem pulou sem ver a hora não escolheu: a folha do lembrete
          // sugere pelo período em que a pessoa caminhou.
          reminderHour: _skipped && !_hourTouched ? null : _reminderHour,
          intent: _intent,
        ),
      );
      // Firmou com hora escolhida → pede a notificação do sistema já aqui.
      // Quem sai antes da 1ª cena nunca via a folha da celebração e ficava
      // sem lembrete nem push. Recusou ou não deu para saber: a folha da
      // 1ª cena pergunta de novo, com o porquê.
      if (!_skipped && !progress.notificationsPrompted) {
        final granted = await NotificationService.instance.requestOsPermission(
          source: 'onboarding',
        );
        if (granted == true) {
          await progress.markNotificationsPrompted(enabled: true);
          await NotificationService.instance.syncFromProgress(progress);
        }
      }
      await progress.setHasSeenOnboarding(true);
      // Firmou → Home abre a 1ª cena sozinha (time-to-value).
      progress.requestOpenFirstScene();
      await backend.saveNow(progress, LeagueService.weekKey(), league: league);

      if (!mounted) return;
      await _cut.animateTo(1, duration: AppMotion.slow, curve: AppMotion.move);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          opaque: false,
          pageBuilder: (context, animation, secondaryAnimation) =>
              const MainShell(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: AppMotion.move,
                ),
                child: child,
              ),
          transitionDuration: AppMotion.scene,
        ),
      );
    } catch (e) {
      debugPrint('Onboarding finish failed: $e');
      if (!mounted) return;
      setState(() => _finishing = false);
    }
  }

  String _ctaLabel(AppLocalizations l10n) => switch (_beat) {
    _Beat.origin => l10n.commonStart,
    _Beat.turn => l10n.onboardingTurnCta,
    _Beat.pain || _Beat.demo => l10n.commonContinue,
    _Beat.path => l10n.onboardingPathCommit,
  };

  /// A dor pede ao menos uma marcada; a demonstração, a resposta certa.
  bool get _canAdvance => switch (_beat) {
    _Beat.pain => _pain != null,
    _Beat.demo => _demoSolved,
    _ => true,
  };

  bool get _showSkip => _beat != _Beat.path && !_finishing;

  double get _skipOpacity {
    if (!_showSkip) return 0;
    if (_beat != _Beat.origin) return 1;
    return ((_scene.value - 0.42) / 0.22).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    const mode = AppearanceMode.night;
    final appearance = AppearanceStyle.resolve(mode);
    final l10n = context.l10n;

    return ImmersiveScaffold(
      mode: mode,
      style: appearance,
      // Fundo repinta a cada quadro (fôlego, inclinação): camada própria
      // para não levar o texto e os botões junto.
      background: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: Listenable.merge([_world, _breath, _scene, _tilt]),
              builder: (context, _) => _WorldFrame(
                from: _fromWorld,
                to: _toWorld,
                reveal: _world.value,
                breath: _breath.value,
                scene: _scene.value,
                beat: _beat,
                tilt: _tilt.value,
              ),
            ),
          ),
          // A dor escolhida abre o lugar da trilha: o mundo vira a pintura
          // dela (na dor e na virada); depois volta ao caminho.
          RepaintBoundary(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 900),
              switchInCurve: AppMotion.enter,
              switchOutCurve: AppMotion.exit,
              layoutBuilder: (current, previous) => Stack(
                fit: StackFit.expand,
                children: [...previous, ?current],
              ),
              child:
                  _pain != null && (_beat == _Beat.pain || _beat == _Beat.turn)
                  ? _PainWorld(
                      key: ValueKey(_pain),
                      art: _pain!.art,
                      breath: _breath,
                    )
                  : const SizedBox.shrink(key: ValueKey('trail')),
            ),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_beat == _Beat.origin)
            Positioned.fill(
              child: GenesisHold(
                onLit: () {
                  if (mounted) setState(() => _originLit = true);
                },
              ),
            ),
          AnimatedBuilder(
            animation: _scene,
            builder: (context, _) {
              // Na abertura, o botão só vem depois que a luz se abre.
              // No prólogo o botão espera a luz; nos outros atos, entra
              // junto com a cartela.
              final cta = _beat == _Beat.origin
                  ? 1.0
                  : const Interval(
                      0.64,
                      0.94,
                      curve: AppMotion.enter,
                    ).transform(_scene.value);
              final ctaLabel = _ctaLabel(l10n);

              return SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 10, 8, 0),
                      child: SizedBox(
                        height: 36,
                        child: Row(
                          children: [
                            Expanded(
                              child: _FilmBar(
                                index: _index,
                                total: _beats.length,
                                scene: _scene,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Opacity(
                              opacity: _skipOpacity,
                              child: IgnorePointer(
                                ignoring: _skipOpacity < 0.4 || _transitioning,
                                child: GestureDetector(
                                  onTap: _finishing ? null : _skipToPath,
                                  behavior: HitTestBehavior.opaque,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    child: Text(
                                      l10n.commonSkip,
                                      style: AppTypography.body(
                                        size: 13,
                                        weight: FontWeight.w700,
                                        color: Appearance.of(context).textFaint,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(child: _buildBeat()),
                    // Na demonstração o ato real tem o próprio botão.
                    if (_beat != _Beat.demo || _finishing)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpace.screen,
                          8,
                          AppSpace.screen,
                          AppSpace.screen,
                        ),
                        child: IgnorePointer(
                          ignoring: _transitioning || _finishing || cta < 0.45,
                          child: Opacity(
                            opacity: _finishing ? 1 : cta,
                            child: Transform.translate(
                              offset: Offset(0, 18 * (1 - cta)),
                              child: _beat == _Beat.path && !_finishing
                                  ? _HoldCta(
                                      label: ctaLabel,
                                      holdingLabel: l10n.onboardingHolding,
                                      onDone: _goNext,
                                    )
                                  : Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (_beat != _Beat.origin || _originLit)
                                          _Arrive(
                                            child: CopperCta(
                                              label: _finishing
                                                  ? l10n.onboardingOpening
                                                  : ctaLabel,
                                              busy: _finishing,
                                              onTap: _finishing || !_canAdvance
                                                  ? null
                                                  : _goNext,
                                            ),
                                          ),
                                        // Visitante: quem reinstalou não
                                        // precisa refazer a 1ª cena.
                                        if (_beat == _Beat.origin &&
                                            !context
                                                .read<BackendService>()
                                                .isSignedIn) ...[
                                          const SizedBox(height: AppSpace.xs),
                                          TextCta(
                                            label: l10n.onboardingHaveAccount,
                                            color: Appearance.of(
                                              context,
                                            ).textFaint,
                                            onTap: _openLogin,
                                          ),
                                        ],
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: _cut,
            builder: (context, _) {
              final veil = _cut.value;
              if (veil <= 0.001) return const SizedBox.shrink();
              return IgnorePointer(
                ignoring: veil < 0.08,
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.88 * veil),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBeat() {
    return switch (_beat) {
      _Beat.origin => const SizedBox.expand(),
      _Beat.pain => _PainBeat(
        scene: _scene,
        selected: _pain,
        onPick: _pickPain,
        accountReady: widget.afterSignIn,
      ),
      _Beat.turn => _TurnBeat(scene: _scene, breath: _breath, pain: _pain),
      _Beat.demo => _DemoBeat(
        key: ValueKey(_pain),
        scene: _scene,
        pain: _pain ?? _Pain.stops,
        onAnswer: _onDemo,
        onDone: _goNext,
      ),
      _Beat.path => _PathBeat(
        scene: _scene,
        breath: _breath,
        intent: _intent,
        hour: _reminderHour,
        hours: reminderHours,
        onHour: _pickHour,
      ),
    };
  }
}

// ---------------------------------------------------------------------------
// Mundo
// ---------------------------------------------------------------------------

class _WorldFrame extends StatelessWidget {
  final TrailShot from;
  final TrailShot to;
  final double reveal;
  final double breath;
  final double scene;
  final _Beat beat;
  final Offset tilt;

  const _WorldFrame({
    required this.from,
    required this.to,
    required this.reveal,
    required this.breath,
    required this.scene,
    required this.beat,
    required this.tilt,
  });

  @override
  Widget build(BuildContext context) {
    // O prólogo pinta a si mesmo (GenesisHold), por cima.
    if (beat == _Beat.origin) return const ColoredBox(color: Colors.black);
    final sweep = math.sin(reveal * math.pi);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Arte parada; só a luz e o céu se movem.
        TrailScene(
          from: from,
          to: to,
          reveal: reveal,
          time: breath,
          tilt: tilt,
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: (0.4 * sweep).clamp(0.0, 1.0),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-1.35 + 2.7 * reveal, -0.35),
                    end: Alignment(-0.55 + 2.7 * reveal, 0.35),
                    colors: [
                      Colors.transparent,
                      Colors.white.withValues(alpha: 0.16),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primaryDark.withValues(alpha: 0.6),
                AppColors.primaryDark.withValues(alpha: 0.2),
                AppColors.primaryDark.withValues(alpha: 0.2),
                AppColors.primaryDark.withValues(alpha: 0.8),
              ],
              stops: const [0.0, 0.3, 0.66, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}

class _FilmBar extends StatelessWidget {
  final int index;
  final int total;
  final Animation<double> scene;

  const _FilmBar({
    required this.index,
    required this.total,
    required this.scene,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: scene,
      builder: (context, _) {
        return Row(
          children: List.generate(total, (i) {
            final fill = i < index
                ? 1.0
                : i == index
                ? scene.value
                : 0.0;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == total - 1 ? 0 : 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.hair),
                  child: SizedBox(
                    height: 2,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(color: Appearance.of(context).progressTrack),
                        FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: fill.clamp(0.0, 1.0),
                          child: ColoredBox(
                            color: Appearance.of(context).chrome,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

/// Linha que sobe e aparece dentro do intervalo da cartela.
class _Reveal extends StatelessWidget {
  final Animation<double> scene;
  final double from;
  final double to;
  final double rise;
  final double scaleFrom;
  final Widget child;

  const _Reveal({
    required this.scene,
    required this.from,
    required this.to,
    required this.child,
    this.rise = 16,
    this.scaleFrom = 1,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: scene,
      builder: (context, child) {
        final span = (to - from).clamp(0.01, 1.0);
        final raw = ((scene.value - from) / span).clamp(0.0, 1.0);
        final t = AppMotion.enter.transform(raw);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, rise * (1 - t)),
            child: Transform.scale(
              scale: scaleFrom + (1 - scaleFrom) * t,
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// Palco dos atos: a cartela fica no céu, acima da trilha.
class _Stage extends StatelessWidget {
  final Widget child;

  /// false = centraliza (prólogo em tela escura).
  final bool lift;

  const _Stage({required this.child, this.lift = true});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
          sliver: SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              children: [
                const Spacer(),
                child,
                Spacer(flex: lift ? 4 : 1),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Atos
// ---------------------------------------------------------------------------

/// Entra saindo da névoa: opacidade, desfoque e leve subida.
class _Mist extends StatelessWidget {
  final Animation<double> scene;
  final double from;
  final double to;
  final double rise;
  final Widget child;

  const _Mist({
    required this.scene,
    required this.from,
    required this.to,
    required this.child,
  }) : rise = 10;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: scene,
      builder: (context, child) {
        final raw = ((scene.value - from) / (to - from)).clamp(0.0, 1.0);
        final t = AppMotion.enter.transform(raw);
        // Sem blur por frame — fade + rise bastam e mantêm 60fps.
        final out = Transform.translate(
          offset: Offset(0, rise * (1 - t)),
          child: child,
        );
        return Opacity(opacity: t, child: out);
      },
      child: child,
    );
  }
}

class _Choice<T> {
  final T value;
  final String title;
  final String caption;

  const _Choice(this.value, this.title, this.caption);
}

/// Linha de escolhas: mesmos cantos do botão principal; borda fina, a
/// marcada ganha borda ouro e fundo ouro 10%. O detalhe vem embaixo.
class _ChoiceRow<T> extends StatelessWidget {
  final String label;
  final List<_Choice<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  const _ChoiceRow({
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final current = options.where((o) => o.value == selected).firstOrNull;
    return Column(
      children: [
        SectionLabel(label, color: a.textFaint),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _ChoicePill(
                  choice: options[i],
                  on: options[i].value == selected,
                  onTap: () => onChanged(options[i].value),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: AppMotion.standard,
          child: Text(
            current?.caption ?? '',
            key: ValueKey(current?.value),
            style: AppTypography.body(
              size: 13,
              weight: FontWeight.w600,
              color: a.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ChoicePill<T> extends StatelessWidget {
  final _Choice<T> choice;
  final bool on;
  final VoidCallback onTap;

  const _ChoicePill({
    required this.choice,
    required this.on,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Seleção = contorno claro ([AppRoles.selected]), não ouro.
    return Semantics(
      button: true,
      selected: on,
      label: '${choice.title}, ${choice.caption}',
      excludeSemantics: true,
      child: AppSelectChip(
        label: choice.title,
        selected: on,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        borderRadius: const BorderRadius.all(Radius.circular(AppRadii.md)),
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

/// Botão de compromisso: segurar para firmar.
///
/// Segurar é um gesto deliberado — a pessoa sente que assumiu algo, e
/// compromisso assumido é o que faz voltar amanhã. Leitor de tela: toque
/// simples firma direto. Mesmo formato do botão ouro do site.
class _HoldCta extends StatefulWidget {
  final String label;
  final String holdingLabel;
  final VoidCallback onDone;

  const _HoldCta({
    required this.label,
    required this.holdingLabel,
    required this.onDone,
  });

  @override
  State<_HoldCta> createState() => _HoldCtaState();
}

class _HoldCtaState extends State<_HoldCta>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..addListener(_onTick);
  int _tick = 0;
  bool _done = false;

  void _onTick() {
    // Vibração que cresce enquanto segura.
    final step = (_hold.value * 4).floor();
    if (_hold.status == AnimationStatus.forward && step > _tick) {
      _tick = step;
      ActHaptics.tap();
    }
    if (_hold.value >= 1 && !_done) {
      _done = true;
      ActHaptics.success();
      widget.onDone();
    }
  }

  void _start() {
    if (_done) return;
    ActHaptics.light();
    _hold.forward();
  }

  void _cancel() {
    if (_done) return;
    _tick = 0;
    _hold.animateBack(0, duration: AppMotion.standard, curve: AppMotion.enter);
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.md);
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      onTap: () {
        if (_done) return;
        _done = true;
        widget.onDone();
      },
      child: GestureDetector(
        onTapDown: (_) => _start(),
        onTapUp: (_) => _cancel(),
        onTapCancel: _cancel,
        child: AnimatedBuilder(
          animation: _hold,
          builder: (context, _) {
            final t = _hold.value;
            final ink = t > 0.5 ? AppRoles.onAction : AppRoles.action;
            return Transform.scale(
              scale: 1 - 0.02 * t,
              child: Container(
                height: CopperCta.height,
                decoration: BoxDecoration(
                  color: AppRoles.action.withValues(alpha: 0.1),
                  borderRadius: radius,
                  border: Border.all(color: AppRoles.action, width: 1.4),
                  boxShadow: AppMetrics.accentGlow(alpha: 0.12 + 0.3 * t),
                ),
                child: ClipRRect(
                  borderRadius: radius,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Ouro enchendo da esquerda para a direita.
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: t,
                        child: const ColoredBox(color: AppRoles.action),
                      ),
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CinematicIcon(
                              glyph: CinematicGlyph.lamp,
                              size: AppMetrics.iconMd,
                              accent: ink,
                              framed: false,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  t > 0 ? widget.holdingLabel : widget.label,
                                  maxLines: 1,
                                  style: CopperCta.labelStyle(color: ink),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StreakPath extends StatelessWidget {
  final int goal;
  final Animation<double> breath;

  const _StreakPath({required this.goal, required this.breath});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final dots = goal < 7 ? goal : 7;
    return Column(
      children: [
        SizedBox(
          height: 22,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < dots; i++) ...[
                if (i > 0)
                  Container(width: 14, height: 1.5, color: a.textFaint),
                if (i == 0)
                  AnimatedBuilder(
                    animation: breath,
                    builder: (context, _) {
                      final glow =
                          0.6 + 0.4 * math.sin(breath.value * math.pi * 2);
                      return Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: AppRoles.streak,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppRoles.streak.withValues(
                                alpha: 0.6 * glow,
                              ),
                              blurRadius: 14 * glow,
                            ),
                          ],
                        ),
                      );
                    },
                  )
                else
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: a.textFaint, width: 1.4),
                    ),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        SectionLabel(
          context.l10n.onboardingDayOneOf(goal),
          color: AppRoles.streak,
        ),
      ],
    );
  }
}

class _FirstMissionHero extends StatelessWidget {
  final Animation<double> breath;
  final UserIntent? intent;

  const _FirstMissionHero({required this.breath, this.intent});

  static const _genesis = 'genesis-1-11';

  @override
  Widget build(BuildContext context) {
    // Prévia do cartão herói: arte escura fixa — tinta clara em qualquer look.
    final a = AppearanceStyle.resolve(AppearanceMode.night);
    // A mesma cena que a Home vai abrir: a 1ª da trilha do motivo.
    final slug = intent?.entryTrailSlug ?? _genesis;
    return FutureBuilder<Trail?>(
      future: _trailOf(slug),
      builder: (context, snap) => _hero(context, a, slug, snap.data),
    );
  }

  /// Trilha do motivo, do catálogo (uma busca por slug).
  static final _trails = <String, Future<Trail?>>{};
  static Future<Trail?> _trailOf(String slug) =>
      _trails[slug] ??= slug == _genesis
      ? Future.value()
      : TrailRepository().getTrailBySlug(slug);

  Widget _hero(
    BuildContext context,
    AppearanceStyle a,
    String slug,
    Trail? entry,
  ) {
    final l10n = context.l10n;
    final mission = entry?.modules.first.missions.first;
    final title = mission?.localizedTitle ?? l10n.onboardingFirstSceneTitle;
    final trailTitle = entry?.localizedTitle ?? l10n.settingsGenesisTitle;
    final visuals = entry == null
        ? TrailVisuals.forSlug(_genesis)
        : TrailVisuals.forSlug(entry.slug, categoryId: entry.categoryId);
    final world = CinematicResolver.ambientForHome(
      trailSlug: entry == null ? _genesis : entry.slug,
      missionTitle: title,
      missionSlug: mission?.slug,
    );
    final style = HeroCardMoodStyle.of(HeroCardMood.alive, a);

    return Appearance(
      style: a,
      mode: AppearanceMode.night,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppMetrics.heroRadius),
          border: Border.all(color: style.border, width: style.borderWidth),
          boxShadow: AppMetrics.cardShadow(elevated: true),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppMetrics.heroRadius - 0.5),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedBuilder(
                animation: breath,
                builder: (context, child) {
                  final t = math.sin(breath.value * math.pi * 2);
                  final drift = math.cos(breath.value * math.pi * 2);
                  return Transform.scale(
                    scale: 1.12 + 0.04 * t,
                    child: Transform.translate(
                      offset: Offset(8 * t, 10 * drift),
                      child: child,
                    ),
                  );
                },
                child: HeroCardColorGrade(
                  mood: HeroCardMood.alive,
                  child: CinematicBackdrop(world: world),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.04),
                      Colors.black.withValues(alpha: 0.22),
                      Color.lerp(
                        a.cardFill,
                        Colors.black,
                        0.28,
                      )!.withValues(alpha: 0.88),
                    ],
                    stops: const [0.0, 0.38, 1.0],
                  ),
                ),
              ),
              const HeroCardAtmosphere(mood: HeroCardMood.alive),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        SoftBadge(
                          text: trailTitle,
                          glyph: visuals.glyph,
                          accent: AppRoles.chrome,
                          textColor: a.text,
                        ),
                        SoftBadge(
                          text: l10n.onboardingLamps(
                            ProgressService.normalQuestionCount +
                                ProgressService.spareLamps,
                          ),
                          glyph: AppGlyphs.lamp,
                          accent: AppRoles.chrome,
                          textColor: a.text,
                        ),
                      ],
                    ),
                    const Spacer(),
                    SectionLabel(l10n.homeHeroReady, color: style.label),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      style: AppTypography.display(
                        size: 28,
                        height: 1.08,
                        weight: FontWeight.w900,
                        color: a.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.onboardingFirstSceneMeta,
                      style: AppTypography.body(
                        size: 14,
                        weight: FontWeight.w600,
                        color: a.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Espelho da dor: a pessoa escolhe a frase que mais pesa hoje. Cada card é
/// uma janela para a trilha que a dor abre; escolher abre o card com uma
/// linha sobre a trilha, passa um brilho, o Anan reage e o mundo vira
/// aquele lugar.
class _PainBeat extends StatelessWidget {
  final Animation<double> scene;
  final _Pain? selected;
  final ValueChanged<_Pain> onPick;

  /// Entrou pelo login sem ter feito a introdução: diz que a conta está
  /// pronta, no lugar da dica.
  final bool accountReady;

  const _PainBeat({
    required this.scene,
    required this.selected,
    required this.onPick,
    this.accountReady = false,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final short = MediaQuery.sizeOf(context).height < 740;
    final pick = selected;

    return _Stage(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _Reveal(
            scene: scene,
            from: 0.02,
            to: 0.3,
            rise: 10,
            scaleFrom: 0.85,
            // Nova chave a cada escolha: o Anan entra de novo e reage.
            child: CloudMascot(
              key: ValueKey(pick),
              face: CloudFace.feliz,
              size: short ? 56 : 68,
              reactDelay: const Duration(milliseconds: 260),
            ),
          ),
          const SizedBox(height: 6),
          _Reveal(
            scene: scene,
            from: 0.1,
            to: 0.4,
            child: Text(
              l10n.onboardingPainQuestion,
              textAlign: TextAlign.center,
              style: AppTypography.display(
                size: short ? 28 : 32,
                height: 1.08,
                weight: FontWeight.w900,
                color: a.text,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _Reveal(
            scene: scene,
            from: 0.22,
            to: 0.5,
            child: AnimatedSwitcher(
              duration: AppMotion.standard,
              child: Text(
                accountReady
                    ? l10n.onboardingPainHintAccountReady
                    : l10n.onboardingPainHint,
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  size: 14,
                  weight: FontWeight.w700,
                  color: a.textSecondary,
                ),
              ),
            ),
          ),
          SizedBox(height: short ? 16 : 22),
          for (var i = 0; i < _Pain.values.length; i++) ...[
            if (i > 0) SizedBox(height: short ? 8 : 10),
            _Reveal(
              scene: scene,
              from: 0.3 + i * 0.07,
              to: 0.6 + i * 0.07,
              rise: 14,
              child: _PainCard(
                label: _Pain.values[i].label(l10n),
                detail: _Pain.values[i].detail(l10n),
                trail: l10n.onboardingPainOpens(
                  _Pain.values[i].intent.entryTrailLabel,
                ),
                art: _Pain.values[i].art,
                on: pick == _Pain.values[i],
                dimmed: pick != null && pick != _Pain.values[i],
                onTap: () => onPick(_Pain.values[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Card da dor: janela para a pintura da trilha. Escolhido, a pintura
/// acende, a borda vira ouro e o card abre uma linha sobre a trilha; os
/// outros recuam um pouco.
class _PainCard extends StatelessWidget {
  final String label;
  final String detail;
  final String trail;
  final String art;
  final bool on;
  final bool dimmed;
  final VoidCallback onTap;

  const _PainCard({
    required this.label,
    required this.detail,
    required this.trail,
    required this.art,
    required this.on,
    required this.dimmed,
    required this.onTap,
  });

  static const _shadow = [Shadow(color: Colors.black87, blurRadius: 8)];

  @override
  Widget build(BuildContext context) {
    final short = MediaQuery.sizeOf(context).height < 740;
    const radius = BorderRadius.all(Radius.circular(AppRadii.lg));
    const inner = BorderRadius.all(Radius.circular(AppRadii.lg - 1));
    const slow = Duration(milliseconds: 600);
    return Semantics(
      button: true,
      selected: on,
      label: on ? '$label. $trail. $detail' : label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: on ? 1.02 : (dimmed ? 0.985 : 1),
          duration: AppMotion.standard,
          curve: AppMotion.enter,
          child: AnimatedOpacity(
            opacity: dimmed ? 0.82 : 1,
            duration: AppMotion.standard,
            child: AnimatedContainer(
              duration: AppMotion.standard,
              curve: AppMotion.enter,
              decoration: BoxDecoration(
                color: AppColors.night,
                borderRadius: radius,
                border: Border.all(
                  color: on
                      ? AppRoles.action
                      : Colors.white.withValues(alpha: 0.12),
                  width: on ? 1.6 : 1,
                ),
                boxShadow: on ? AppMetrics.accentGlow(alpha: 0.35) : null,
              ),
              child: ClipRRect(
                borderRadius: inner,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AnimatedOpacity(
                        opacity: on ? 1 : 0.8,
                        duration: slow,
                        curve: AppMotion.enter,
                        child: Image.asset(
                          art,
                          fit: BoxFit.cover,
                          alignment: const Alignment(0, -0.2),
                          cacheWidth: _PainWorld.cacheWidth,
                        ),
                      ),
                    ),
                    // Texto sempre legível: escuro à esquerda (e embaixo,
                    // quando abre), a pintura respira à direita.
                    Positioned.fill(
                      child: AnimatedContainer(
                        duration: slow,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              AppColors.night.withValues(
                                alpha: on ? 0.78 : 0.72,
                              ),
                              AppColors.night.withValues(
                                alpha: on ? 0.4 : 0.32,
                              ),
                              AppColors.night.withValues(
                                alpha: on ? 0.05 : 0.08,
                              ),
                            ],
                            stops: const [0.0, 0.62, 1.0],
                          ),
                        ),
                      ),
                    ),
                    if (on) const Positioned.fill(child: _Shine()),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: short ? 60 : 68,
                        minWidth: double.infinity,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              maxLines: 2,
                              style: AppTypography.body(
                                size: on ? 18 : 17,
                                height: 1.25,
                                weight: FontWeight.w800,
                                color: Colors.white,
                              ).copyWith(shadows: _shadow),
                            ),
                            // Escolhido: abre uma linha sobre a trilha.
                            AnimatedSize(
                              duration: AppMotion.standard,
                              curve: AppMotion.move,
                              alignment: Alignment.topLeft,
                              child: on
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            trail,
                                            style: AppTypography.body(
                                              size: 13,
                                              weight: FontWeight.w800,
                                              color: AppRoles.action,
                                            ).copyWith(shadows: _shadow),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            detail,
                                            style: AppTypography.body(
                                              size: 15,
                                              height: 1.4,
                                              weight: FontWeight.w600,
                                              color: Colors.white.withValues(
                                                alpha: 0.92,
                                              ),
                                            ).copyWith(shadows: _shadow),
                                          ),
                                        ],
                                      ),
                                    )
                                  : const SizedBox(width: double.infinity),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Um brilho dourado que atravessa o card uma vez, quando ele acende.
class _Shine extends StatelessWidget {
  const _Shine();

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOut,
        builder: (context, t, _) => Opacity(
          opacity: math.sin(t * math.pi).clamp(0.0, 1.0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1.8 + 3.4 * t, -1),
                end: Alignment(-0.9 + 3.4 * t, 1),
                colors: [
                  Colors.transparent,
                  const Color(0xFFFFE7A0).withValues(alpha: 0.38),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// O lugar da dor escolhida: a pintura da trilha em tela cheia, escurecida
/// para o texto, com um zoom lento no ritmo do fôlego.
class _PainWorld extends StatelessWidget {
  /// Mesma largura no card e no fundo: uma decodificação só por pintura.
  static const cacheWidth = 900;

  final String art;
  final Animation<double> breath;

  const _PainWorld({super.key, required this.art, required this.breath});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: breath,
          builder: (context, child) => Transform.scale(
            scale: 1.08 + 0.03 * math.sin(breath.value * math.pi * 2),
            child: child,
          ),
          child: Image.asset(
            art,
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.3),
            cacheWidth: cacheWidth,
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primaryDark.withValues(alpha: 0.9),
                AppColors.primaryDark.withValues(alpha: 0.74),
                AppColors.primaryDark.withValues(alpha: 0.8),
                AppColors.primaryDark.withValues(alpha: 0.97),
              ],
              stops: const [0.0, 0.32, 0.62, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}

/// Virada da culpa. Em três tempos, dentro do lugar da dor escolhida:
/// a frase da pessoa volta e é riscada em ouro (a culpa sai); a virada
/// entra palavra por palavra ("Não é falta de fé."); e o Anan chega numa
/// luz quente, se apresenta e diz o que muda aqui para essa dor.
class _TurnBeat extends StatelessWidget {
  final Animation<double> scene;
  final Animation<double> breath;
  final _Pain? pain;

  const _TurnBeat({
    required this.scene,
    required this.breath,
    required this.pain,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final short = MediaQuery.sizeOf(context).height < 740;
    final chosen = pain ?? _Pain.stops;
    final title = chosen.turnTitle(l10n).split(' ');
    final ananSize = short ? 92.0 : 112.0;

    return _Stage(
      lift: false,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            children: [
              for (var i = 0; i < title.length; i++)
                _Mist(
                  scene: scene,
                  from: 0.26 + i * 0.035,
                  to: 0.36 + i * 0.035,
                  child: Text(
                    title[i],
                    style: AppTypography.display(
                      size: short ? 28 : 33,
                      height: 1.12,
                      weight: FontWeight.w900,
                      color: a.text,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _Reveal(
            scene: scene,
            from: 0.42,
            to: 0.56,
            rise: 8,
            child: Text(
              chosen.why(l10n),
              textAlign: TextAlign.center,
              style: AppTypography.body(
                size: 16,
                height: 1.5,
                weight: FontWeight.w600,
                color: a.textSecondary,
              ),
            ),
          ),
          SizedBox(height: short ? 14 : 22),
          // O Anan chega numa luz quente que respira atrás dele.
          SizedBox(
            height: ananSize * 1.05,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                AnimatedBuilder(
                  animation: Listenable.merge([scene, breath]),
                  builder: (context, _) {
                    final rise = AppMotion.enter.transform(
                      ((scene.value - 0.5) / 0.2).clamp(0.0, 1.0),
                    );
                    final pulse =
                        0.82 + 0.18 * math.sin(breath.value * math.pi * 2);
                    final d = ananSize * (1.2 + 1.3 * rise);
                    return Container(
                      width: d,
                      height: d,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppRoles.lamp.withValues(
                              alpha: 0.34 * rise * pulse,
                            ),
                            AppRoles.lamp.withValues(alpha: 0.08 * rise),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    );
                  },
                ),
                _Reveal(
                  scene: scene,
                  from: 0.52,
                  to: 0.68,
                  rise: 18,
                  scaleFrom: 0.8,
                  child: CloudMascot(
                    face: CloudFace.feliz,
                    size: ananSize,
                    reactDelay: const Duration(milliseconds: 2500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          _Reveal(
            scene: scene,
            from: 0.62,
            to: 0.78,
            rise: 10,
            scaleFrom: 0.94,
            child: AnanSpeechBubble(
              maxWidth: 380,
              child: Column(
                children: [
                  Text(
                    chosen.answer(l10n),
                    textAlign: TextAlign.center,
                    style: AppTypography.title(
                      size: 17,
                      height: 1.35,
                      color: AnanSpeechBubble.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(height: 1, width: 48, color: AnanSpeechBubble.line),
                  const SizedBox(height: 10),
                  Text(
                    l10n.onboardingTurnAnan,
                    textAlign: TextAlign.center,
                    style: AppTypography.body(
                      size: 13,
                      height: 1.45,
                      weight: FontWeight.w600,
                      color: AnanSpeechBubble.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Demonstração: um ato de verdade, igual ao das cenas (o mesmo painel e o
/// mesmo feedback), com um versículo da trilha da dor escolhida.
class _DemoBeat extends StatefulWidget {
  final Animation<double> scene;
  final _Pain pain;
  final ValueChanged<bool> onAnswer;
  final VoidCallback onDone;

  const _DemoBeat({
    super.key,
    required this.scene,
    required this.pain,
    required this.onAnswer,
    required this.onDone,
  });

  @override
  State<_DemoBeat> createState() => _DemoBeatState();
}

class _DemoBeatState extends State<_DemoBeat> {
  Exercise? _exercise;
  String? _selected;
  bool? _correct;
  bool _feedback = false;
  Timer? _show;

  static const _accent = AppRoles.observation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _exercise ??= _build(context.l10n);
  }

  Exercise _build(AppLocalizations l10n) {
    final pain = widget.pain;
    final others = pain.demoOthers(l10n).split('|');
    return Exercise(
      id: 'onboarding-demo-${pain.name}',
      type: ExerciseType.findInText,
      prompt: pain.demoQuestion(l10n),
      reference: pain.demoRef(l10n),
      passageText: pain.demoVerse(l10n),
      correctAnswer: 'a',
      options: [
        QuestionOption(id: 'a', text: pain.demoAnswer(l10n)),
        for (var i = 0; i < others.length; i++)
          QuestionOption(id: 'd$i', text: others[i]),
      ],
      feedbackCorrect: pain.demoRight(l10n),
      feedbackWrong: {
        for (var i = 0; i < others.length; i++) 'd$i': l10n.onboardingDemoWrong,
      },
      evidenceSpan: pain.demoAnswer(l10n),
    );
  }

  @override
  void dispose() {
    _show?.cancel();
    super.dispose();
  }

  void _select(String id) {
    final ex = _exercise;
    if (ex == null || _selected != null) return;
    final right = ex.checkAnswer(id);
    if (right) {
      SoundService.instance.playCorrect();
      ActHaptics.success();
    } else {
      SoundService.instance.playWrong();
      ActHaptics.error();
    }
    setState(() {
      _selected = id;
      _correct = right;
      _feedback = false;
    });
    widget.onAnswer(right);
    // Como na cena: o palco reage primeiro, o veredito vem depois.
    _show = Timer(const Duration(milliseconds: 420), () {
      if (mounted) setState(() => _feedback = true);
    });
  }

  void _continue() {
    if (_correct == true) {
      widget.onDone();
      return;
    }
    // Errou: tenta de novo, o versículo segue no palco.
    setState(() {
      _selected = null;
      _correct = null;
      _feedback = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ex = _exercise!;
    final a = Appearance.of(context);
    return Stack(
      children: [
        Column(
          children: [
            const SizedBox(height: 6),
            _Reveal(
              scene: widget.scene,
              from: 0.02,
              to: 0.3,
              child: SectionLabel(
                context.l10n.onboardingDemoKicker,
                color: a.textFaint,
              ),
            ),
            Expanded(
              child: _Reveal(
                scene: widget.scene,
                from: 0.1,
                to: 0.5,
                rise: 18,
                child: ExercisePanel(
                  exercise: ex,
                  selected: _selected,
                  isCorrect: _correct,
                  showFeedback: _feedback,
                  onSelect: _select,
                  accent: _accent,
                  index: 0,
                  total: 1,
                ),
              ),
            ),
          ],
        ),
        if (_feedback && _selected != null && _correct != null)
          Positioned.fill(
            child: ExerciseFeedbackDialog(
              exercise: ex,
              selected: _selected!,
              isCorrect: _correct!,
              isLast: false,
              accent: _accent,
              missionSlug: 'onboarding-demo',
              onContinue: _continue,
            ),
          ),
      ],
    );
  }
}

/// Seu caminho: a trilha de entrada da dor, uma cena por dia, 7 dias e o
/// horário do lembrete. O botão de segurar (no rodapé) firma.
class _PathBeat extends StatelessWidget {
  final Animation<double> scene;
  final Animation<double> breath;
  final UserIntent intent;
  final int hour;
  final List<int> hours;
  final ValueChanged<int> onHour;

  const _PathBeat({
    required this.scene,
    required this.breath,
    required this.intent,
    required this.hour,
    required this.hours,
    required this.onHour,
  });

  static String _moment(AppLocalizations l10n, int h) => switch (h) {
    < 11 => l10n.onboardingReminderMorning,
    < 17 => l10n.onboardingReminderNoon,
    _ => l10n.onboardingReminderNight,
  };

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final short = MediaQuery.sizeOf(context).height < 740;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.screen,
        4,
        AppSpace.screen,
        0,
      ),
      child: Column(
        children: [
          _Reveal(
            scene: scene,
            from: 0.02,
            to: 0.3,
            rise: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CloudMascot(
                  face: CloudFace.sucesso,
                  size: short ? 48 : 56,
                  reactDelay: const Duration(milliseconds: 420),
                ),
                const SizedBox(width: 10),
                Text(
                  l10n.onboardingPathTitle,
                  style: AppTypography.display(
                    size: short ? 28 : 32,
                    height: 1.05,
                    weight: FontWeight.w900,
                    color: a.text,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: short ? 10 : 14),
          Expanded(
            child: _Reveal(
              scene: scene,
              from: 0.12,
              to: 0.5,
              rise: 24,
              scaleFrom: 0.97,
              child: _FirstMissionHero(breath: breath, intent: intent),
            ),
          ),
          SizedBox(height: short ? 12 : 16),
          _Reveal(
            scene: scene,
            from: 0.3,
            to: 0.6,
            child: Column(
              children: [
                Text(
                  l10n.onboardingPathPace,
                  style: AppTypography.body(
                    size: 14,
                    weight: FontWeight.w700,
                    color: a.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                _StreakPath(
                  goal: _OnboardingScreenState.streakGoal,
                  breath: breath,
                ),
              ],
            ),
          ),
          SizedBox(height: short ? 12 : 18),
          _Reveal(
            scene: scene,
            from: 0.44,
            to: 0.76,
            child: _ChoiceRow<int>(
              label: l10n.onboardingPathWhen,
              options: [
                for (final h in hours)
                  _Choice(h, l10n.reminderHour(h), _moment(l10n, h)),
              ],
              selected: hour,
              onChanged: onHour,
            ),
          ),
        ],
      ),
    );
  }
}

/// O botão chega subindo e aparecendo (no prólogo, quando a luz abre).
class _Arrive extends StatelessWidget {
  final Widget child;

  const _Arrive({required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.slow,
      curve: AppMotion.enter,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
