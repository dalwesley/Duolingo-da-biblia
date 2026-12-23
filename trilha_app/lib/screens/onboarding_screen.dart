import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/trail.dart';
import '../l10n/app_language.dart';
import '../models/user_intent.dart';
import '../services/analytics_service.dart';
import '../services/backend_service.dart';
import '../services/league_service.dart';
import '../services/progress_service.dart';
import '../services/sound_service.dart';
import '../services/tilt_parallax.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../widgets/act_feel.dart';
import '../widgets/brand_trail.dart';
import '../widgets/genesis_hero.dart';
import '../widgets/exercise_feedback_dialog.dart';
import '../widgets/exercise_panel.dart';
import '../widgets/genesis_hold.dart';
import '../widgets/immersive_background.dart';
import '../widgets/cloud_mascot.dart';
import '../widgets/ui_primitives.dart';
import 'login_screen.dart';
import 'main_shell.dart';

/// Onboarding STWAY: da dor à primeira cena, em três telas.
///
/// 1. Prólogo (Gênesis 1:1–3): passa sozinho, sem toque nem botão, e
///    termina no Anan se apresentando; segue direto para a dor. "Já tenho
///    conta" fica no topo, pequeno (antes era o único botão por 15–20 s e
///    muita gente nova entrava por ele).
/// 2. Espelho da dor: a pessoa marca onde está hoje.
/// 3. Virada + demonstração na mesma tela: o título da virada e a linha do
///    que muda aqui no topo, uma pergunta de verdade do palco embaixo. O
///    acerto abre a 1ª cena ("Começar minha 1ª cena").
///
/// "Pular" vai direto à 1ª cena. Horário do lembrete, permissão de
/// notificação ("Seu caminho"), conta e Peregrino+ ficam para depois da
/// 1ª cena (celebração e Home).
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

enum _Beat { origin, pain, demo }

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

  /// Pulou ("Pular") direto para a 1ª cena, com os padrões.
  bool _skipped = false;

  /// O prólogo terminou (a fala do Anan está na tela): o botão de seguir
  /// aparece no rodapé. A pessoa lê no tempo dela.
  bool _originSpoken = false;

  // Escolhas do onboarding (salvas em _finish).
  _Pain? _pain;
  bool _demoSolved = false;
  int _demoMisses = 0;
  final _startedAt = DateTime.now();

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
    _Beat.origin => const Duration(milliseconds: 3000),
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
    _Beat.demo => TrailShot.rest.copyWith(
      exposure: 1,
      glow: 0.8,
      lit: 0.62,
      lamps: 1,
      stars: 0.8,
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

  /// "Pular": direto à 1ª cena, com os padrões (a dor marcada, se houver;
  /// senão a trilha do hábito).
  void _skip() {
    if (_finishing || _transitioning) return;
    _skipped = true;
    _logChoice('skip', _beat.name);
    unawaited(_finish());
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
        progress.settings.copyWith(streakGoal: streakGoal, intent: _intent),
      );
      // Horário e permissão de notificação vêm depois da 1ª cena ("Seu
      // caminho", na celebração), com o porquê: pedir antes de a pessoa
      // ver valor custava a entrada.
      await progress.setHasSeenOnboarding(true);
      // Home abre a 1ª cena sozinha (time-to-value). Quem acertou a
      // demonstração já viu um palco: a cena pula o guia de entrada.
      progress.requestOpenFirstScene(afterDemo: _demoSolved);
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

  /// A dor pede ao menos uma marcada; a demonstração, a resposta certa.
  bool get _canAdvance => switch (_beat) {
    _Beat.pain => _pain != null,
    _Beat.demo => _demoSolved,
    _ => true,
  };

  /// No prólogo, quem não tem conta vê "Já tenho conta" no topo (no
  /// lugar de "Pular"); com conta (rever introdução), "Pular".
  bool get _topIsLogin =>
      _beat == _Beat.origin && !context.read<BackendService>().isSignedIn;

  /// No prólogo o link do topo chega depois do texto das trevas, para não
  /// disputar a abertura.
  double get _topOpacity {
    if (_finishing) return 0;
    if (_beat != _Beat.origin) return 1;
    return ((_scene.value - 0.55) / 0.3).clamp(0.0, 1.0);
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
              child: _pain != null && _beat == _Beat.pain
                  ? _PainWorld(key: ValueKey(_pain), art: _pain!.art)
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
              // Sem botão: o prólogo passa sozinho e segue para a dor.
              child: GenesisHold(
                // Entre a barra do topo e o rodapé com o botão.
                topInset: MediaQuery.paddingOf(context).top + 54,
                bottomInset:
                    MediaQuery.paddingOf(context).bottom +
                    AppSpace.screen +
                    CopperCta.height +
                    16,
                onSpoken: () {
                  if (mounted) setState(() => _originSpoken = true);
                },
              ),
            ),
          AnimatedBuilder(
            animation: _scene,
            builder: (context, _) {
              // No prólogo o botão chega quando o Anan termina de falar;
              // na dor, junto com a cartela.
              final cta = _beat == _Beat.origin
                  ? (_originSpoken ? 1.0 : 0.0)
                  : const Interval(
                      0.64,
                      0.94,
                      curve: AppMotion.enter,
                    ).transform(_scene.value);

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
                              opacity: _topOpacity,
                              child: IgnorePointer(
                                ignoring: _topOpacity < 0.4 || _transitioning,
                                child: GestureDetector(
                                  onTap: _finishing
                                      ? null
                                      : (_topIsLogin ? _openLogin : _skip),
                                  behavior: HitTestBehavior.opaque,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    child: Text(
                                      _topIsLogin
                                          ? l10n.onboardingHaveAccount
                                          : l10n.commonSkip,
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
                    // Só a dor tem botão: o prólogo passa sozinho e a
                    // demonstração tem o do próprio ato.
                    // Na demonstração o "Abrindo…" fica no botão do painel.
                    if (_beat != _Beat.demo)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpace.screen,
                          8,
                          AppSpace.screen,
                          AppSpace.screen,
                        ),
                        child: IgnorePointer(
                          ignoring: _transitioning || _finishing || cta < 0.45,
                          child: AnimatedOpacity(
                            opacity: _finishing ? 1 : cta,
                            duration: _beat == _Beat.origin
                                ? AppMotion.slow
                                : Duration.zero,
                            child: AnimatedSlide(
                              offset: Offset(0, 0.35 * (1 - cta)),
                              duration: _beat == _Beat.origin
                                  ? AppMotion.slow
                                  : Duration.zero,
                              curve: AppMotion.enter,
                              child: CopperCta(
                                label: _finishing
                                    ? l10n.onboardingOpening
                                    : l10n.commonContinue,
                                busy: _finishing,
                                onTap: _finishing || !_canAdvance
                                    ? null
                                    : _goNext,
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
      _Beat.demo => _DemoBeat(
        key: ValueKey(_pain),
        scene: _scene,
        pain: _pain ?? _Pain.stops,
        onAnswer: _onDemo,
        onDone: _goNext,
        opening: _finishing,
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

  const _Stage({required this.child});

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
              children: [const Spacer(), child, const Spacer(flex: 4)],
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

/// Card da dor: superfície sólida (não se mistura com o fundo, que é a
/// mesma pintura) com uma janela para a pintura da trilha à direita.
/// Escolhido, a janela abre o card inteiro, a borda vira ouro e o card
/// abre uma linha sobre a trilha; os outros recuam.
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

  /// Mais clara que o fundo escurecido, para o card se separar dele.
  static const _surface = Color(0xFF1A2638);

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
            opacity: dimmed ? 0.72 : 1,
            duration: AppMotion.standard,
            child: AnimatedContainer(
              duration: AppMotion.standard,
              curve: AppMotion.enter,
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: radius,
                border: Border.all(
                  color: on
                      ? AppRoles.action
                      : Colors.white.withValues(alpha: 0.2),
                  width: on ? 1.6 : 1,
                ),
                // Sombra que destaca o card do fundo; escolhido, o brilho.
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                  if (on) ...AppMetrics.accentGlow(alpha: 0.35),
                ],
              ),
              child: ClipRRect(
                borderRadius: inner,
                child: Stack(
                  children: [
                    // A pintura: janela à direita; escolhido, o card todo.
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: AnimatedFractionallySizedBox(
                          duration: slow,
                          curve: AppMotion.move,
                          widthFactor: on ? 1 : 0.42,
                          heightFactor: 1,
                          child: Image.asset(
                            art,
                            fit: BoxFit.cover,
                            alignment: const Alignment(0, -0.2),
                            cacheWidth: _PainWorld.cacheWidth,
                          ),
                        ),
                      ),
                    ),
                    // Texto sempre na superfície sólida: a pintura só
                    // aparece de verdade à direita.
                    Positioned.fill(
                      child: AnimatedContainer(
                        duration: slow,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              _surface,
                              _surface.withValues(alpha: on ? 0.72 : 1),
                              _surface.withValues(alpha: on ? 0.1 : 0),
                            ],
                            stops: on
                                ? const [0.0, 0.55, 1.0]
                                : const [0.0, 0.58, 0.9],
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

/// O lugar da dor escolhida: a pintura da trilha em tela cheia, desfocada
/// e escurecida. Só clima: sem desfoque ela competia com os cards, que
/// mostram a mesma pintura.
class _PainWorld extends StatelessWidget {
  /// Mesma largura no card e no fundo: uma decodificação só por pintura.
  static const cacheWidth = 900;

  final String art;

  const _PainWorld({super.key, required this.art});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Parada: o desfoque não refaz a cada quadro.
        Transform.scale(
          scale: 1.12,
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Image.asset(
              art,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.3),
              cacheWidth: cacheWidth,
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primaryDark.withValues(alpha: 0.92),
                AppColors.primaryDark.withValues(alpha: 0.84),
                AppColors.primaryDark.withValues(alpha: 0.88),
                AppColors.primaryDark.withValues(alpha: 0.98),
              ],
              stops: const [0.0, 0.32, 0.62, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}

/// Virada + demonstração: no topo, o título da virada ("não é falta de
/// fé") e a linha do que muda aqui para a dor marcada; embaixo, um ato de
/// verdade, igual ao das cenas (o mesmo painel e o mesmo feedback), com um
/// versículo da trilha da dor. O acerto abre a 1ª cena.
class _DemoBeat extends StatefulWidget {
  final Animation<double> scene;
  final _Pain pain;
  final ValueChanged<bool> onAnswer;
  final VoidCallback onDone;

  /// A 1ª cena está abrindo: o botão do painel mostra "Abrindo…".
  final bool opening;

  const _DemoBeat({
    super.key,
    required this.scene,
    required this.pain,
    required this.onAnswer,
    required this.onDone,
    this.opening = false,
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
    final l10n = context.l10n;
    final height = MediaQuery.sizeOf(context).height;
    final short = height < 740;
    return Stack(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.screen,
                4,
                AppSpace.screen,
                0,
              ),
              child: Column(
                children: [
                  _Reveal(
                    scene: widget.scene,
                    from: 0.0,
                    to: 0.28,
                    rise: 8,
                    child: Text(
                      widget.pain.turnTitle(l10n),
                      textAlign: TextAlign.center,
                      style: AppTypography.display(
                        size: short ? 22 : 25,
                        height: 1.12,
                        weight: FontWeight.w900,
                        color: a.text,
                      ),
                    ),
                  ),
                  // Tela muito baixa: só o título; o palco precisa do espaço.
                  if (height >= 640) ...[
                    const SizedBox(height: 6),
                    _Reveal(
                      scene: widget.scene,
                      from: 0.08,
                      to: 0.36,
                      rise: 6,
                      child: Text(
                        widget.pain.answer(l10n),
                        textAlign: TextAlign.center,
                        style: AppTypography.body(
                          size: 14,
                          height: 1.4,
                          weight: FontWeight.w600,
                          color: a.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ],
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
                  // Mesma pintura da trilha da dor, como o palco da cena.
                  stageArt: widget.pain.art,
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
              continueLabel: context.l10n.onboardingDemoStart,
              busy: widget.opening,
              busyLabel: context.l10n.onboardingOpening,
              onContinue: _continue,
            ),
          ),
      ],
    );
  }
}
