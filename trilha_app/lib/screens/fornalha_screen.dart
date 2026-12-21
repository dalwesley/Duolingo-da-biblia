import '../utils/app_glyphs.dart';
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../models/exercise.dart';
import '../services/corner_service.dart';
import '../services/analytics_service.dart';
import '../services/backend_service.dart';
import '../services/companion_service.dart';
import '../services/fornalha_service.dart';
import '../services/invite_deep_link_service.dart';
import '../services/notification_service.dart';
import '../services/progress_service.dart';
import '../services/room_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/day_phase.dart';
import '../widgets/anan_speech.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/cloud_mascot.dart';
import '../widgets/esh_mascot.dart';
import '../widgets/fornalha_flames.dart';
import '../widgets/fornalha_share_card.dart';
import '../widgets/exercise_feedback_dialog.dart';
import '../widgets/exercise_panel.dart';
import '../widgets/furnace_painter.dart';
import '../widgets/immersive_background.dart';
import '../widgets/top_bar.dart';
import '../widgets/ui_primitives.dart';
import '../widgets/user_avatar.dart';

/// Abre a Fornalha de hoje.
Future<void> openFornalha(BuildContext context) {
  return Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => const FornalhaScreen()));
}

/// Entrada pelo fogo (apresentação da Fornalha): a tela nasce do clarão,
/// em fade, e pula o "Leia antes de entrar" que a apresentação já contou.
/// No domingo o aviso fica: ele traz a temperatura da semana.
Route<void> fornalhaRouteFromFire() {
  return PageRouteBuilder<void>(
    transitionDuration: AppMotion.slow,
    reverseTransitionDuration: AppMotion.standard,
    pageBuilder: (_, _, _) => const FornalhaScreen(skipIntro: true),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: AppMotion.enter),
      child: child,
    ),
  );
}

enum _Phase { loading, unavailable, intro, quiz, sending, result }

/// Fornalha (Dn 3): um trecho e 5 perguntas, as mesmas para todos no dia.
/// Uma tentativa por pergunta, sem lâmpadas, sem passos; conta como dia
/// caminhado. O servidor corrige de novo e guarda o resultado.
class FornalhaScreen extends StatefulWidget {
  const FornalhaScreen({super.key, this.skipIntro = false});

  /// Veio da apresentação: vai direto ao trecho (menos no domingo).
  final bool skipIntro;

  @override
  State<FornalhaScreen> createState() => _FornalhaScreenState();
}

class _FornalhaScreenState extends State<FornalhaScreen>
    with SingleTickerProviderStateMixin {
  // Tom da Fornalha (o mesmo da apresentação): carvão, brasa por baixo,
  // acento de fogo. Domingo (dia quente) é azul.
  static const _coal = Color(0xFF0B0605);
  static const _ember = Color(0xFFFF7A2F);
  static const _hotEmber = Color(0xFF9CC4FF);

  /// Brasa baixa no pé da tela e a chama do Esh (laço contínuo).
  late final AnimationController _fire = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );

  bool get _hot => _fornalha?.hot ?? false;
  Color get _accent => _hot ? _hotEmber : _ember;
  EshFlame get _flame => _hot ? EshFlame.azul : EshFlame.vermelho;

  final _service = FornalhaService.instance;
  late final String _day = FornalhaService.dayKey();

  _Phase _phase = _Phase.loading;
  FornalhaDay? _fornalha;
  List<Exercise> _exercises = const [];
  FornalhaResult? _result;
  FornalhaWeek? _week;

  int _index = 0;
  String? _selected;
  bool? _isCorrect;
  bool _showFeedback = false;
  bool _busy = false;

  /// Resposta guardada sem conferir (sem internet): feedback neutro, a
  /// entrega corrige depois.
  bool _held = false;

  /// Pergunta já conferida pelo servidor, com o gabarito (só o feedback
  /// usa; o painel segue sem ele para não mudar de cara no meio).
  final Map<String, Exercise> _keyed = {};
  final Map<String, String> _answers = {};
  final StringBuffer _grid = StringBuffer();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _fire.stop();
    } else if (!_fire.isAnimating) {
      _fire.repeat();
    }
  }

  @override
  void dispose() {
    _fire.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _phase = _Phase.loading);
    final uid = context.read<BackendService>().uid;
    final mine = await _service.myResult(_day, uid);
    if (!mounted) return;
    if (mine != null) {
      // Entrega que ficou pendente (sem internet): tenta de novo.
      final sent = mine.submitted
          ? mine
          : await _service.retryPending(_day, uid);
      if (!mounted) return;
      final day = await _service.loadDay(_day);
      if (!mounted) return;
      _fornalha = day;
      // Entregue com resposta sem conferir: os passos entram agora que o
      // servidor corrigiu.
      final graded = sent ?? mine;
      if (graded.submitted && await _service.takeUnrecorded(_day, uid)) {
        if (!mounted) return;
        // Recusada (dia fechado) não conta: só tira a marca.
        if (!graded.refused) await _recordDay(graded);
      }
      if (!mounted) return;
      setState(() {
        _result = graded;
        _phase = _Phase.result;
      });
      return;
    }
    final day = await _service.loadDay(_day);
    final week = await _service.weekOf(_day, uid);
    final partial = await _service.readPartial(_day, uid);
    if (!mounted) return;
    _week = week;
    if (day == null) {
      setState(() => _phase = _Phase.unavailable);
      return;
    }
    // Opções embaralhadas igual para quem jogar o mesmo dia. Sem gabarito:
    // cada resposta é conferida no servidor (fornalhaCheck).
    final rng = Random(_day.hashCode);
    final exercises = [
      for (final q in day.questions)
        FornalhaService.exerciseFor(day, q, rng: rng),
    ];
    // Jogo interrompido (saiu no meio): as respostas dadas valem e o jogo
    // segue da próxima pergunta — sair não dá uma nova tentativa.
    final resumeAt = partial == null
        ? 0
        : partial.grid.length.clamp(0, exercises.length);
    _answers
      ..clear()
      ..addAll(partial?.answers ?? const {});
    _grid
      ..clear()
      ..write(partial?.grid.substring(0, resumeAt) ?? '');
    setState(() {
      _fornalha = day;
      _exercises = exercises;
      _index = resumeAt.clamp(0, exercises.length - 1);
      _phase = _Phase.intro;
    });
    if (resumeAt >= exercises.length) {
      // Respondeu tudo e saiu antes de entregar: entrega agora.
      unawaited(_submitAll());
    } else if (resumeAt > 0 || (widget.skipIntro && !day.hot)) {
      _start();
    }
  }

  void _start() {
    AnalyticsService.instance.logEvent('fornalha_start', {'day': _day});
    setState(() => _phase = _Phase.quiz);
  }

  Exercise get _exercise => _exercises[_index];

  /// Domingo: a 7ª pergunta é a de fogo (vale 20 × o multiplicador).
  bool get _isFireQuestion =>
      (_fornalha?.sunday ?? false) &&
      _exercises.length > FornalhaWeek.sundayPlain &&
      _index == FornalhaWeek.sundayPlain;

  /// Multiplicador na hora da pergunta de fogo: o da semana mais o domingo.
  int get _fireHeat =>
      ((_week?.heatBeforeSunday ?? 0) +
              FornalhaWeek.dayDelta(
                FornalhaWeek.sundayPlainGrid(_grid.toString()),
              ))
          .clamp(0, FornalhaWeek.maxHeat);

  /// Troca a marca da última resposta na grade.
  void _markLast(String mark) {
    final g = _grid.toString();
    _grid
      ..clear()
      ..write(g.isEmpty ? '' : g.substring(0, g.length - 1))
      ..write(mark);
  }

  Future<void> _select(String optionId) async {
    if (_busy || _selected != null) return;
    _busy = true;
    final ex = _exercise;
    final uid = context.read<BackendService>().uid;
    final answer = ex.type == ExerciseType.order
        ? optionId
        : ex.canonicalizeAnswer(optionId);
    _answers[ex.id] = answer;
    // Na hora, antes de conferir: sair agora não apaga esta resposta.
    _grid.write(FornalhaService.pendingMark);
    unawaited(
      _service.savePartial(_day, uid, Map.of(_answers), _grid.toString()),
    );
    setState(() {
      _selected = optionId;
      _isCorrect = null;
      _held = false;
      _showFeedback = false;
    });
    // O servidor confere e grava a primeira resposta desta pergunta.
    final c = await _service.check(
      day: _day,
      questionId: ex.id,
      answer: answer,
    );
    if (!mounted) return;
    if (c != null) {
      // Vale a primeira resposta (outro aparelho pode ter respondido antes).
      if (c.answer.isNotEmpty) _answers[ex.id] = c.answer;
      _keyed[ex.id] = FornalhaService.withKey(ex, _fornalha, c);
      _markLast(c.correct ? '1' : '0');
      unawaited(
        _service.savePartial(_day, uid, Map.of(_answers), _grid.toString()),
      );
      if (c.correct) {
        SoundService.instance.playCorrect();
      } else {
        SoundService.instance.playWrong();
      }
    }
    final correct = c?.correct;
    setState(() {
      _isCorrect = correct;
      _held = c == null;
    });
    await Future.delayed(Duration(milliseconds: correct == true ? 520 : 420));
    _busy = false;
    if (mounted) setState(() => _showFeedback = true);
  }

  Future<void> _continue() async {
    if (_index < _exercises.length - 1) {
      setState(() {
        _index++;
        _selected = null;
        _isCorrect = null;
        _held = false;
        _showFeedback = false;
      });
      return;
    }
    await _submitAll();
  }

  Future<void> _submitAll() async {
    setState(() => _phase = _Phase.sending);
    final uid = context.read<BackendService>().uid;
    final progress = context.read<ProgressService>();
    final grid = _grid.toString();
    // Passos pendentes desde já: sair da tela durante o envio não os perde
    // (a Home paga quando a entrega estiver no servidor).
    await _service.markUnrecorded(_day, uid);
    // Jogou a Fornalha de hoje: o dia conta na sequência agora, mesmo que
    // a entrega (e os passos) só suba depois.
    if (_day == FornalhaService.dayKey()) await progress.markFornalhaPlayed();
    final result = await _service.finish(
      day: _day,
      uid: uid,
      answers: Map.of(_answers),
      grid: grid,
    );
    if (!mounted) return;
    if (result.refused) {
      // Dia fechado antes da entrega: não conferido, não conta nada.
      await _service.takeUnrecorded(_day, uid);
    } else if (!result.submitted) {
      // Entrega não subiu (sem internet, erro do servidor), mesmo com cada
      // resposta já conferida: os passos esperam o servidor aceitar
      // (a marca fica; entram quando a entrega subir: Home ou a Fornalha
      // de novo). Pagar aqui deixava passos de um dia que o servidor pode
      // recusar.
    } else if (await _service.takeUnrecorded(_day, uid)) {
      await _recordDay(result);
    }
    if (!mounted) return;
    AnalyticsService.instance.logEvent('fornalha_done', {
      'day': _day,
      'score': result.score,
    });
    // Entregue: relê o dia para a contagem de quem entrou já incluir a
    // própria pessoa (o doc foi lido antes de jogar).
    final fresh = result.submitted ? await _service.loadDay(_day) : null;
    if (!mounted) return;
    setState(() {
      if (fresh != null) _fornalha = fresh;
      _result = result;
      _phase = _Phase.result;
    });
  }

  /// Passos do dia no progresso e placar do Desafio Fornalha.
  Future<void> _recordDay(FornalhaResult result) async {
    // Os passos que o servidor deu; sem internet, a mesma conta no aparelho.
    final steps = result.daySteps(
      sunday: _fornalha?.sunday ?? false,
      heatBeforeSunday: _week?.heatBeforeSunday ?? 0,
    );
    await context.read<ProgressService>().recordFornalhaDay(
      _day,
      steps,
      medal: result.medal,
      session: _day == FornalhaService.dayKey(),
    );
    // Desafio na Fornalha deste dia: grava os acertos (o outro vê o placar).
    if (mounted) {
      final corners = context.read<CornerService>();
      final progress = context.read<ProgressService>();
      // O outro já jogou: o resultado sai agora e o prêmio também.
      unawaited(
        corners
            .reportFornalha(
              day: _day,
              correct: result.score,
              total: result.total,
              daySteps: steps,
            )
            .then((_) => corners.claimFornalhaResults(progress)),
      );
    }
  }

  String _dateLabel(BuildContext context) {
    final d = DateTime.tryParse(_day);
    if (d == null) return _day;
    return DateFormat.MMMd(context.l10n.localeName).format(d);
  }

  Future<void> _share(FornalhaResult r) async {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final d = DateTime.tryParse(_day);
    final short = d == null ? _day : DateFormat('dd/MM').format(d);
    final card = d == null
        ? _day
        : DateFormat(
            'd MMM',
            locale,
          ).format(d).replaceAll('.', '').toUpperCase();
    AnalyticsService.instance.logEvent('fornalha_share', {'day': _day});
    await shareFornalhaCard(
      context,
      result: r,
      dateLabel: card,
      hot: _hot,
      players: _fornalha?.players ?? 0,
      text: FornalhaShareCard.shareText(
        context,
        result: r,
        date: short,
        hot: _hot,
        url: InviteDeepLinkService.fornalhaHttpsUrl,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A Fornalha tem papel próprio: sempre o visual escuro, sobre o carvão.
    const look = AppearanceStyle(
      look: AppearanceLook.night,
      phase: DayPhase.night,
    );
    return Appearance(
      style: look,
      mode: AppearanceMode.night,
      child: Scaffold(
        backgroundColor: _coal,
        body: ImmersiveBackground(
          frameChild: false,
          appearance: look,
          background: _furnace(),
          child: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.screen,
                      ),
                      child: TopBar(
                        inline: true,
                        immersive: true,
                        dark: true,
                        title: l10n.fornalhaTitle,
                        subtitle: _dateLabel(context),
                        onBack: () => Navigator.pop(context),
                        leadingGlyph: CinematicGlyph.flame,
                        chromeAccent: _accent,
                      ),
                    ),
                    Expanded(child: _body(context)),
                  ],
                ),
                if (_phase == _Phase.quiz &&
                    _showFeedback &&
                    _selected != null &&
                    _held)
                  Positioned.fill(
                    child: _HeldAnswer(
                      accent: _accent,
                      mascot: _esh(size: 96),
                      onContinue: _continue,
                    ),
                  ),
                if (_phase == _Phase.quiz &&
                    _showFeedback &&
                    _selected != null &&
                    _isCorrect != null)
                  Positioned.fill(
                    child: ExerciseFeedbackDialog(
                      exercise: _keyed[_exercise.id] ?? _exercise,
                      selected: _selected!,
                      isCorrect: _isCorrect!,
                      isLast: _index >= _exercises.length - 1,
                      accent: _accent,
                      // Uma tentativa: o erro já mostra a resposta.
                      revealAnswer: true,
                      onContinue: _continue,
                      missionSlug: 'fornalha-$_day',
                      trailSlug: _fornalha?.trail,
                      mascot: _esh(size: 96),
                      tone: _accent,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Boca da fornalha: carvão em cima, calor e brasa baixa por baixo.
  Widget _furnace() {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _hot
                  ? const [_coal, Color(0xFF0C1230)]
                  : const [_coal, Color(0xFF1C0A04)],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: 0.22,
            widthFactor: 1,
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: FurnacePainter(_fire, intensity: 0.45, hot: _hot),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// O Esh faz a pergunta: sorrindo ao perguntar, feliz no acerto, triste
  /// no erro.
  Widget _esh({double size = AnanSideSpeech.ananSize}) {
    final face = switch (_isCorrect) {
      null => EshFace.sorriso,
      true => EshFace.feliz,
      false => EshFace.triste,
    };
    return EshMascot(face: face, flame: _flame, size: size, fire: _fire);
  }

  Widget _body(BuildContext context) {
    return switch (_phase) {
      // Carregando e enviando: o Esh, não a nuvem do Anan.
      _Phase.loading || _Phase.sending => Center(
        child: EshMascot(
          face: EshFace.sorriso,
          flame: _flame,
          size: 88,
          fire: _fire,
        ),
      ),
      _Phase.unavailable => _Unavailable(onRetry: _load, fire: _fire),
      _Phase.intro => _Intro(
        fornalha: _fornalha!,
        fire: _fire,
        heat: _week?.heat ?? 0,
        onStart: _start,
      ),
      _Phase.quiz => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isFireQuestion) _FireBanner(heat: _fireHeat, accent: _accent),
            Expanded(
              child: ExercisePanel(
                key: ValueKey('${_exercise.id}-$_index'),
                exercise: _exercise,
                selected: _selected,
                isCorrect: _isCorrect,
                showFeedback: _showFeedback,
                onSelect: _select,
                accent: _accent,
                speaker: _esh(),
                index: _index,
                total: _exercises.length,
                revealCorrect: _isCorrect == false,
                // O verso da própria pergunta (o trecho do dia pode não cobrir
                // um versículo vizinho que ela cita).
                boardText:
                    _exercise.passageText ??
                    _fornalha?.passages.firstOrNull?.text,
                boardRef:
                    _exercise.reference ?? _fornalha?.passages.firstOrNull?.ref,
              ),
            ),
          ],
        ),
      ),
      _Phase.result => _Result(
        day: _day,
        fire: _fire,
        flame: _flame,
        accent: _accent,
        result: _result!,
        sunday: _fornalha?.sunday ?? FornalhaWeek.weekdayOf(_day) == 6,
        heatBeforeSunday: _week?.heatBeforeSunday ?? 0,
        players: _fornalha?.players ?? 0,
        onShare: () => _share(_result!),
        onDone: () => Navigator.pop(context),
      ),
    };
  }
}

/// Resposta guardada sem conferir (sem internet): nem certo nem errado. A
/// entrega corrige quando a conexão voltar.
class _HeldAnswer extends StatelessWidget {
  const _HeldAnswer({
    required this.accent,
    required this.mascot,
    required this.onContinue,
  });

  final Color accent;
  final Widget mascot;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.screen),
        child: GlassCard(
          tint: accent,
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              mascot,
              const SizedBox(height: AppSpace.md),
              Text(
                l10n.fornalhaPending,
                textAlign: TextAlign.center,
                style: AppTypography.body(size: 15),
              ),
              const SizedBox(height: AppSpace.lg),
              CopperCta(
                label: l10n.commonContinue,
                expanded: true,
                onTap: onContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Domingo: faixa da pergunta de fogo, com o quanto ela vale agora.
class _FireBanner extends StatelessWidget {
  const _FireBanner({required this.heat, required this.accent});

  final int heat;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = FornalhaWeek.fireSteps(heat, right: true);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm, bottom: AppSpace.sm),
      child: GlassCard(
        tint: AppGlyphs.fornalhaHotColor,
        glow: 0.7,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const CinematicIcon(
              glyph: CinematicGlyph.flame,
              size: 26,
              accent: AppGlyphs.fornalhaHotColor,
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.fornalhaFireKicker,
                    style: AppTypography.label(color: accent),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.fornalhaFireValue(heat < 1 ? 1 : heat, steps),
                    style: AppTypography.title(size: 16),
                  ),
                  Text(
                    l10n.fornalhaFireHalf,
                    style: AppTypography.body(size: 12, color: _ash),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({
    required this.fornalha,
    required this.fire,
    required this.heat,
    required this.onStart,
  });

  final FornalhaDay fornalha;
  final Animation<double> fire;
  final int heat;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.screen,
        AppSpace.md,
        AppSpace.screen,
        AppSpace.xl,
      ),
      children: [
        AnanSpeech(
          face: CloudFace.feliz,
          mascot: EshMascot(
            face: EshFace.sorriso,
            flame: fornalha.hot ? EshFlame.azul : EshFlame.vermelho,
            size: 88,
            fire: fire,
          ),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.fornalhaIntroTitle,
                textAlign: TextAlign.center,
                style: AppTypography.display(
                  size: 24,
                  color: AnanSpeechBubble.ink,
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                l10n.fornalhaIntroBody(FornalhaWeek.stepsPerCorrect),
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  size: 14,
                  color: AnanSpeechBubble.muted,
                ),
              ),
            ],
          ),
        ),
        if (fornalha.hot) ...[
          const SizedBox(height: AppSpace.md),
          GlassCard(
            tint: AppGlyphs.fornalhaHotColor,
            glow: 0.6,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CinematicIcon(
                  glyph: CinematicGlyph.flame,
                  size: 28,
                  accent: AppGlyphs.fornalhaHotColor,
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.fornalhaHotTitle,
                        style: AppTypography.title(size: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.fornalhaHotBody(heat),
                        style: AppTypography.body(size: 13, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpace.lg),
        for (final p in fornalha.passages) ...[
          Text(
            p.ref,
            style: AppTypography.display(size: 16, color: AppRoles.lamp),
          ),
          const SizedBox(height: 6),
          Text(p.text, style: AppTypography.body(size: 16, height: 1.55)),
          const SizedBox(height: AppSpace.lg),
        ],
        CopperCta(
          label: l10n.fornalhaStart,
          leading: CinematicGlyph.flame,
          expanded: true,
          onTap: onStart,
        ),
      ],
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({
    required this.day,
    required this.fire,
    required this.flame,
    required this.accent,
    required this.result,
    required this.sunday,
    required this.heatBeforeSunday,
    required this.players,
    required this.onShare,
    required this.onDone,
  });

  final String day;
  final Animation<double> fire;
  final EshFlame flame;
  final Color accent;
  final FornalhaResult result;

  /// Domingo: acende com [FornalhaWeek.sundayMin] das 6 comuns.
  final bool sunday;

  /// Domingo sem resposta do servidor: o multiplicador trazido da semana.
  final int heatBeforeSunday;
  final int players;
  final VoidCallback onShare;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = result;
    final perfect = r.score == r.total;
    // "Saiu da fornalha" só quando o dia acendeu — mesma regra do
    // servidor: 2 de 3 na semana, 4 das 6 comuns no domingo.
    final good = sunday
        ? FornalhaWeek.dayLit(FornalhaWeek.sundayPlainGrid(r.grid))
        : FornalhaWeek.dayLit(r.grid);
    final steps = r.daySteps(
      sunday: sunday,
      heatBeforeSunday: heatBeforeSunday,
    );
    // Entrega recusada (dia fechado): grade à mostra, sem placar nem passos.
    final refused = r.refused;
    final verdict = refused
        ? l10n.fornalhaRefused
        : perfect
        ? l10n.fornalhaResultPerfect
        : good
        ? l10n.fornalhaResultGood
        : l10n.fornalhaResultLow;
    // Compartilhar e voltar ficam fixos no pé; o resto rola por cima.
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.screen,
              AppSpace.md,
              AppSpace.screen,
              AppSpace.lg,
            ),
            children: [
              AnanSpeech(
                face: good ? CloudFace.sucesso : CloudFace.feliz,
                rimColor: accent,
                mascot: EshMascot(
                  face: good ? EshFace.feliz : EshFace.sorriso,
                  flame: flame,
                  size: 88,
                  fire: fire,
                ),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      refused
                          ? l10n.fornalhaRefusedTitle
                          : l10n.fornalhaScore(r.score, r.total),
                      textAlign: TextAlign.center,
                      style: AppTypography.display(
                        size: 28,
                        color: AnanSpeechBubble.ink,
                      ),
                    ),
                    const SizedBox(height: AppSpace.md),
                    Center(
                      child: FornalhaFlames(
                        grid: r.grid,
                        hot: flame == EshFlame.azul,
                        size: 38,
                        animate: true,
                        onLight: true,
                      ),
                    ),
                    const SizedBox(height: AppSpace.md),
                    Text(
                      verdict,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        size: 14,
                        color: AnanSpeechBubble.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.md),
              if (refused)
                const SizedBox.shrink()
              else if (!r.submitted)
                Text(
                  l10n.fornalhaPending,
                  textAlign: TextAlign.center,
                  style: AppTypography.body(size: 13, color: _ash),
                )
              else if (players > 1)
                Text(
                  l10n.fornalhaPlayers(players),
                  textAlign: TextAlign.center,
                  style: AppTypography.body(size: 13, color: _ash),
                ),
              if (!refused) ...[
                const SizedBox(height: AppSpace.sm),
                Text(
                  l10n.fornalhaDoneSteps(steps),
                  textAlign: TextAlign.center,
                  style: AppTypography.title(size: 17, color: AppRoles.lamp),
                ),
              ],
              if (!refused && sunday && r.bonus > 0) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.fornalhaBonus(r.bonus),
                  textAlign: TextAlign.center,
                  style: AppTypography.body(size: 13, color: _ash),
                ),
              ],
              if (r.medal || r.hotSundays > 0) ...[
                const SizedBox(height: AppSpace.md),
                _MedalCard(result: r),
              ],
              const SizedBox(height: AppSpace.lg),
              _FriendsBoard(
                day: day,
                mine: r,
                accent: accent,
                hot: flame == EshFlame.azul,
              ),
              _NotifyAsk(accent: accent),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.screen,
            AppSpace.sm,
            AppSpace.screen,
            AppSpace.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CopperCta(
                label: l10n.fornalhaShare,
                leading: CinematicGlyph.share,
                expanded: true,
                onTap: onShare,
              ),
              const SizedBox(height: 10),
              GhostCta(
                label: l10n.fornalhaBack,
                expanded: true,
                foreground: accent,
                fill: Colors.transparent,
                borderColor: accent.withValues(alpha: 0.5),
                onTap: onDone,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.onRetry, required this.fire});

  final VoidCallback onRetry;
  final Animation<double> fire;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(AppSpace.screen),
      children: [
        AnanSpeech(
          face: CloudFace.triste,
          mascot: EshMascot(face: EshFace.triste, size: 88, fire: fire),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.fornalhaUnavailableTitle,
                textAlign: TextAlign.center,
                style: AppTypography.display(
                  size: 22,
                  color: AnanSpeechBubble.ink,
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                l10n.fornalhaUnavailableBody,
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  size: 14,
                  color: AnanSpeechBubble.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        CopperCta(label: l10n.commonTryAgain, expanded: true, onTap: onRetry),
      ],
    );
  }
}

/// Placar da sua gente (companhia e grupo) na Fornalha de hoje. Só aparece
/// quando há alguém conhecido; quem ainda não entrou vira uma contagem.
class _FriendsBoard extends StatefulWidget {
  const _FriendsBoard({
    required this.day,
    required this.mine,
    required this.accent,
    required this.hot,
  });

  final String day;
  final FornalhaResult mine;
  final Color accent;
  final bool hot;

  @override
  State<_FriendsBoard> createState() => _FriendsBoardState();
}

class _FriendsBoardState extends State<_FriendsBoard> {
  late final Map<String, String> _people = _knownPeople();
  late final Future<Map<String, FornalhaResult>> _results = _people.isEmpty
      ? Future.value(const {})
      : FornalhaService.instance.resultsOf(widget.day, _people.keys);

  /// uid → nome de quem a pessoa conhece no app (sem ela mesma).
  Map<String, String> _knownPeople() {
    final me = context.read<BackendService>().uid;
    final out = <String, String>{};
    for (final c in context.read<CompanionService>().companions) {
      final uid = c.partnerUid;
      if (uid == null || uid.isEmpty || c.awaitingPartner) continue;
      out[uid] = c.displayName;
    }
    for (final m in context.read<RoomService>().members) {
      if (m.isUser || m.uid.isEmpty) continue;
      out.putIfAbsent(m.uid, () => m.name);
    }
    out.remove(me);
    return out;
  }

  @override
  Widget build(BuildContext context) {
    if (_people.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    return FutureBuilder<Map<String, FornalhaResult>>(
      future: _results,
      builder: (context, snap) {
        final results = snap.data;
        if (results == null) return const SizedBox.shrink();
        final rows = <(String name, FornalhaResult r, bool me)>[
          (l10n.fornalhaYou, widget.mine, true),
          for (final e in results.entries)
            (
              e.value.name.trim().isEmpty
                  ? (_people[e.key] ?? '')
                  : e.value.name.trim(),
              e.value,
              false,
            ),
        ]..sort((a, b) => b.$2.score.compareTo(a.$2.score));
        final waiting = _people.length - results.length;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.lg),
          child: _CoalCard(
            accent: widget.accent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardHeader(
                  label: l10n.fornalhaFriendsTitle,
                  accent: widget.accent,
                ),
                const SizedBox(height: AppSpace.sm),
                for (final (name, r, me) in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        UserAvatar(
                          name: name,
                          photoUrl: me ? null : r.photoUrl,
                          radius: 16,
                        ),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body(
                              size: 14,
                              weight: me ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ),
                        FornalhaFlames(grid: r.grid, hot: widget.hot, size: 16),
                        const SizedBox(width: AppSpace.sm),
                        Text(
                          '${r.score}/${r.total}',
                          style: AppTypography.title(size: 14),
                        ),
                      ],
                    ),
                  ),
                if (waiting > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.fornalhaFriendsWaiting(waiting),
                    style: AppTypography.body(size: 12, color: _ash),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// "Quer saber quando a próxima acender?" — só para quem está com os
/// lembretes desligados. O aviso da Fornalha entra no lembrete diário.
class _NotifyAsk extends StatefulWidget {
  const _NotifyAsk({required this.accent});

  final Color accent;

  @override
  State<_NotifyAsk> createState() => _NotifyAskState();
}

class _NotifyAskState extends State<_NotifyAsk> {
  bool _done = false;

  Future<void> _enable() async {
    final progress = context.read<ProgressService>();
    AnalyticsService.instance.logEvent('fornalha_notify_on', const {});
    await progress.markNotificationsPrompted(enabled: true);
    await NotificationService.instance.requestOsPermission(source: 'fornalha');
    await NotificationService.instance.syncFromProgress(progress);
    if (mounted) setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.read<ProgressService>();
    final on =
        progress.notificationsPrompted && progress.settings.notifications;
    if (on && !_done) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: _CoalCard(
        accent: widget.accent,
        child: _done
            ? Text(
                l10n.fornalhaNotifyDone,
                textAlign: TextAlign.center,
                style: AppTypography.body(size: 14, weight: FontWeight.w700),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.fornalhaNotifyTitle,
                    style: AppTypography.title(size: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.fornalhaNotifyBody,
                    style: AppTypography.body(size: 13, color: _ash),
                  ),
                  const SizedBox(height: AppSpace.md),
                  // Secundário: o amarelo da tela é o compartilhar.
                  GhostCta(
                    label: l10n.fornalhaNotifyCta,
                    leading: CinematicGlyph.bell,
                    expanded: true,
                    foreground: widget.accent,
                    fill: Colors.transparent,
                    borderColor: widget.accent.withValues(alpha: 0.5),
                    onTap: _enable,
                  ),
                ],
              ),
      ),
    );
  }
}

/// Medalha "Sem cheiro de fumaça" (Dn 3:27): 7 domingos seguidos a 7×.
/// Antes dela, mostra quantos domingos seguidos já foram.
class _MedalCard extends StatelessWidget {
  const _MedalCard({required this.result});

  final FornalhaResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = result;
    final count = r.hotSundays.clamp(0, FornalhaWeek.medalSundays);
    return GlassCard(
      tint: r.medal ? AppRoles.lamp : null,
      glow: r.medal ? 0.8 : null,
      child: Row(
        children: [
          CinematicIcon(
            glyph: r.medal ? CinematicGlyph.trophy : CinematicGlyph.flame,
            size: 36,
            accent: AppRoles.lamp,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.fornalhaMedalTitle,
                  style: AppTypography.title(size: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  r.medal
                      ? l10n.fornalhaMedalBody
                      : l10n.fornalhaHotSundays(
                          count,
                          FornalhaWeek.medalSundays,
                        ),
                  style: AppTypography.body(size: 13, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Cinza quente das falas de apoio na Fornalha (no lugar do azul do app).
const _ash = Color(0xFFBFAAA0);

/// Card da Fornalha: carvão com borda de brasa, no lugar do vidro azul.
class _CoalCard extends StatelessWidget {
  const _CoalCard({required this.accent, required this.child});

  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      color: Color.lerp(const Color(0xFF140A06), accent, 0.06),
      borderColor: accent.withValues(alpha: 0.3),
      child: child,
    );
  }
}
