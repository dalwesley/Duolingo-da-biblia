import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_language.dart';
import '../screens/fornalha_screen.dart';
import '../services/backend_service.dart';
import '../services/fornalha_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'crossing_burst.dart';
import 'esh_mascot.dart';
import 'fire_takeover.dart';
import 'fornalha_intro.dart';
import 'furnace_painter.dart';
import 'immersive_background.dart';
import 'ui_primitives.dart';

/// Fornalha de hoje numa folha, não num card da Home: chega sozinha uma vez
/// por dia (enquanto não foi feita) e depois espera na linha "Mais para hoje".
/// Assim a Home não divide a atenção com a cena do dia.
/// Volta quando a pessoa sai da folha ou, se entrou, da própria Fornalha.
Future<void> showFornalhaSheet(BuildContext context) async {
  ActHaptics.tap();
  // Primeira vez: Ato 1, a apresentação em tela cheia, no lugar da folha.
  if (!await _introSeen()) {
    if (!context.mounted) return;
    await _markIntroSeen();
    if (context.mounted) await showFornalhaIntro(context);
    return;
  }
  if (!context.mounted) return;
  // Carrega antes de abrir: sem isso a folha nascia "a fazer" e virava
  // "feita" quando o resultado chegava. Rede lenta: abre com o que tiver e
  // a própria folha espera (sem mostrar o estado errado).
  final day = FornalhaService.dayKey();
  final uid = context.read<BackendService>().uid;
  _FornalhaData? data;
  try {
    data = await _FornalhaData.load(
      day,
      uid,
    ).timeout(const Duration(seconds: 3));
  } catch (_) {}
  if (!context.mounted) return;
  // Como saiu da folha: null = fechou; true = entrou pelo fogo (a fazer);
  // false = foi ver o resultado (já feita).
  bool? throughFire;
  var hot = false;
  await showAppSheet<void>(
    context,
    useRootNavigator: true,
    builder: (ctx) => _FornalhaSheet(
      initial: data,
      onEnter: (fire, isHot) {
        throughFire = fire;
        hot = isHot;
        Navigator.of(ctx).pop();
      },
    ),
  );
  if (!context.mounted || throughFire == null) return;
  if (throughFire!) {
    // Fecha a folha e, junto, o fogo sobe e toma a tela.
    await enterFornalhaThroughFire(context, hot: hot);
  } else {
    await openFornalha(context);
  }
}

const _prefsOfferedDay = 'fornalha_offered_day';
const _prefsIntroSeen = 'fornalha_intro_seen';

Future<bool> _introSeen() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefsIntroSeen) ?? false;
  } catch (_) {
    return true;
  }
}

Future<void> _markIntroSeen() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsIntroSeen, true);
  } catch (_) {}
}

/// A folha chega sozinha uma vez por dia (dia de Brasília, igual à Fornalha)
/// para cada conta do aparelho.
Future<bool> takeFornalhaOffer(String? uid) async {
  final prefs = await SharedPreferences.getInstance();
  final mark = '${uid ?? 'anon'}|${FornalhaService.dayKey()}';
  if (prefs.getString(_prefsOfferedDay) == mark) return false;
  await prefs.setString(_prefsOfferedDay, mark);
  return true;
}

/// Laboratório: a folha automática volta a aparecer hoje.
Future<void> resetFornalhaOffer() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_prefsOfferedDay);
  await prefs.remove(_prefsIntroSeen);
}

/// Saída da folha: [throughFire] = entrou segurando (clarão); senão foi ver
/// o resultado. [hot] = domingo (fogo azul no clarão).
typedef _OnEnter = void Function(bool throughFire, bool hot);

/// O que a folha precisa para saber em que estado nascer.
class _FornalhaData {
  const _FornalhaData(this.day, this.result, this.today, this.week);

  final String day;
  final FornalhaResult? result;
  final FornalhaDay? today;
  final FornalhaWeek? week;

  static Future<_FornalhaData> load(String day, String? uid) async {
    final r = await Future.wait([
      FornalhaService.instance.myResult(day, uid),
      FornalhaService.instance.loadDay(day),
      FornalhaService.instance.weekOf(day, uid),
    ]);
    return _FornalhaData(
      day,
      r[0] as FornalhaResult?,
      r[1] as FornalhaDay?,
      r[2] as FornalhaWeek?,
    );
  }
}

class _FornalhaSheet extends StatelessWidget {
  const _FornalhaSheet({required this.onEnter, this.initial});

  final _OnEnter onEnter;
  final _FornalhaData? initial;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Center(child: SheetGrabber()),
          ),
          _FornalhaPanel(onEnter: onEnter, initial: initial),
        ],
      ),
    );
  }
}

/// Ato 2 da Fornalha: a folha de todo dia (o Ato 1, a apresentação, fica
/// em fornalha_intro.dart). A fazer: título que muda com a semana, as brasas
/// lacradas das perguntas de hoje e o botão de segurar — o fogo cresce
/// enquanto segura. Feita: o placar, a semana e quando acende a próxima.
class _FornalhaPanel extends StatefulWidget {
  const _FornalhaPanel({required this.onEnter, this.initial});

  final _OnEnter onEnter;

  /// Já carregado antes de abrir (o normal). Sem ele, a folha espera.
  final _FornalhaData? initial;

  @override
  State<_FornalhaPanel> createState() => _FornalhaPanelState();
}

class _FornalhaPanelState extends State<_FornalhaPanel>
    with SingleTickerProviderStateMixin {
  static const _ember = Color(0xFFFF7A2F);
  static const _hotAccent = Color(0xFF9CC4FF);

  late final AnimationController _fire = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );
  String _day = FornalhaService.dayKey();
  FornalhaResult? _result;
  FornalhaDay? _today;
  FornalhaWeek? _week;

  /// Até saber se já entrou hoje, não mostra nem "a fazer" nem "feita".
  bool _loaded = false;
  bool _pressed = false;
  Timer? _clock;

  /// Quanto o botão de segurar já encheu: o fogo cresce junto.
  final ValueNotifier<double> _hold = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    final d = widget.initial;
    if (d != null && d.day == _day) {
      _result = d.result;
      _today = d.today;
      _week = d.week;
      _loaded = true;
    } else {
      _refresh();
    }
    // Relógio da próxima Fornalha (só aparece depois de entrar).
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted && _result != null) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Movimento reduzido: brasas paradas, a pintura continua.
    if (MediaQuery.disableAnimationsOf(context)) {
      _fire.stop();
    } else if (!_fire.isAnimating) {
      _fire.repeat();
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    _fire.dispose();
    _hold.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    _day = FornalhaService.dayKey();
    final uid = context.read<BackendService>().uid;
    final d = await _FornalhaData.load(_day, uid);
    if (!mounted) return;
    setState(() {
      _result = d.result;
      _today = d.today;
      _week = d.week;
      _loaded = true;
    });
  }

  /// Já feita: toque abre o resultado.
  void _open() {
    ActHaptics.tap();
    widget.onEnter(false, _today?.hot ?? false);
  }

  /// A fazer: segurou até o fim, entra pelo fogo.
  void _enter() {
    _hold.value = 1;
    widget.onEnter(true, _today?.hot ?? false);
  }

  void _onHold(double p) {
    // Encheu: o botão zera antes de avisar; o fogo fica no alto.
    if (_hold.value >= 1) return;
    _hold.value = p;
  }

  /// O desafio de hoje no título: muda com a semana.
  String _challengeTitle(AppLocalizations l10n, {required bool hot}) {
    final heat = _week?.heat ?? 0;
    if (hot) {
      return heat > 0
          ? l10n.fornalhaAct2Sunday(heat)
          : l10n.fornalhaAct2SundayCold;
    }
    if (FornalhaWeek.weekdayOf(_day) == 5) return l10n.fornalhaAct2Saturday;
    if (heat == 0) return l10n.fornalhaAct2FirstDay;
    return l10n.fornalhaAct2Lit(heat);
  }

  /// Tempo até a meia-noite de Brasília (UTC−3), quando acende a próxima.
  String _untilNext() {
    final brNow = DateTime.now().toUtc().subtract(const Duration(hours: 3));
    final midnight = DateTime.utc(brNow.year, brNow.month, brNow.day + 1);
    final left = midnight.difference(brNow);
    final h = left.inHours;
    final m = left.inMinutes % 60;
    if (h == 0) return '${m}min';
    return '${h}h ${m.toString().padLeft(2, '0')}min';
  }

  @override
  Widget build(BuildContext context) {
    // Virou o dia com a Home aberta: o resultado de ontem não vale.
    if (FornalhaService.dayKey() != _day) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _refresh();
      });
    }
    if (!_loaded) return const _FornalhaLoading();
    final l10n = context.l10n;
    final ink = AppearanceStyle.resolve(AppearanceMode.night);
    final r = _result;
    final done = r != null;
    final hot = _today?.hot ?? false;
    final week = _week;
    // Domingo feito: a temperatura que valeu é a do resultado (servidor).
    final heat = done && hot ? r.heat : (week?.heat ?? 0);
    final accent = hot ? _hotAccent : AppRoles.lamp;
    // Domingo: 6 comuns (4 acendem) e a pergunta de fogo por último.
    final count = hot
        ? FornalhaWeek.sundayPlain
        : (_today?.questions.length ?? 3);
    final goal = hot ? FornalhaWeek.sundayMin : 2;

    final kicker = hot ? l10n.fornalhaHotKicker : l10n.fornalhaCardKicker;
    // Mesma regra do servidor (2/3 da grade; domingo, das 6 comuns).
    final lit =
        done &&
        FornalhaWeek.dayLit(
          hot ? FornalhaWeek.sundayPlainGrid(r.grid) : r.grid,
        );
    final title = done
        ? (lit ? l10n.fornalhaDoneLit : l10n.fornalhaDoneOut)
        : _challengeTitle(l10n, hot: hot);
    // O convite (sem o trecho: quem lê é a pergunta), ou o placar e quando
    // volta.
    final body = done
        ? '${l10n.fornalhaDoneMarks(r.score, r.total)}\n'
              '${l10n.fornalhaDoneNext(_untilNext())}'
        : hot
        ? l10n.fornalhaCardTestHot
        : l10n.fornalhaCardTest(count);
    final stake = done
        ? l10n.fornalhaDoneSteps(
            r.daySteps(
              sunday: hot,
              heatBeforeSunday: week?.heatBeforeSunday ?? 0,
            ),
          )
        : l10n.fornalhaStakeGoal(goal, count);
    final stakeDetail = done
        ? null
        : hot
        ? l10n.fornalhaStakePerRightHot(
            FornalhaWeek.sundayStepsPerCorrect,
            FornalhaWeek.fireStepsPerX,
          )
        : l10n.fornalhaStakePerRight(FornalhaWeek.stepsPerCorrect);
    // Esh no canto do fogo: desafia antes; depois, alegre se acendeu o dia
    // (2 de 3; domingo 5 de 7), triste se não.
    final eshFace = !done
        ? EshFace.sorriso
        : (lit ? EshFace.feliz : EshFace.triste);
    final weekLabel = hot
        ? l10n.fornalhaSundayLabelHot
        : l10n.fornalhaSundayLabel;

    return Semantics(
      label: [
        title,
        body,
        stake,
        ?stakeDetail,
        '$weekLabel: $heat×',
      ].join('. '),
      // A fazer: o card só se lê; entrar é o botão de segurar.
      button: done,
      excludeSemantics: done,
      child: GestureDetector(
        onTapDown: done ? (_) => setState(() => _pressed = true) : null,
        onTapUp: done ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: done ? () => setState(() => _pressed = false) : null,
        onTap: done ? _open : null,
        child: AnimatedScale(
          scale: _pressed ? 0.985 : 1,
          duration: AppMotion.quick,
          curve: AppMotion.enter,
          child: GlassCard(
            radius: AppMetrics.heroRadius,
            elevated: true,
            tint: hot ? _hotAccent : _ember,
            glow: done ? 0.4 : 0.8,
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                AppMetrics.heroRadius - AppMetrics.cardBorderWidth,
              ),
              child: Stack(
                children: [
                  // Boca da fornalha: fundo de carvão, calor por baixo.
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF0B0605), Color(0xFF1C0A04)],
                        ),
                      ),
                    ),
                  ),
                  // Dia quente: o carvão puxa para o azul do fogo mais forte.
                  if (hot)
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x00101A3A), Color(0x99101A3A)],
                          ),
                        ),
                      ),
                    ),
                  // Chamas, brasas e cinza subindo (tudo desenhado).
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ValueListenableBuilder<double>(
                        valueListenable: _hold,
                        builder: (context, hold, _) => RepaintBoundary(
                          child: CustomPaint(
                            painter: FurnacePainter(
                              _fire,
                              // Domingo: o fogo tem o tamanho da temperatura;
                              // segurar o botão aviva o fogo.
                              intensity: done
                                  ? 0.45
                                  : (hot
                                            ? 0.45 +
                                                  0.55 *
                                                      heat /
                                                      FornalhaWeek.maxHeat
                                            : 1) *
                                        (1 + 0.7 * hold),
                              hot: hot,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Véu sob o texto; o fogo fica mais vivo à direita.
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xB30B0605),
                              Color(0x660B0605),
                              Color(0x000B0605),
                            ],
                            stops: [0.0, 0.45, 0.75],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: AppMetrics.cardPadding,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SectionLabel(
                                    kicker,
                                    size: 10,
                                    color: accent,
                                    maxLines: 1,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.display(
                                      size: 26,
                                      color: ink.text,
                                      height: 1.05,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    body,
                                    maxLines: done ? 3 : 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.body(
                                      size: 14,
                                      height: 1.35,
                                      color: ink.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ExcludeSemantics(
                              child: EshMascot(
                                face: eshFace,
                                flame: hot ? EshFlame.azul : EshFlame.vermelho,
                                size: 68,
                                fire: done ? null : _fire,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // A fazer: as perguntas de hoje, lacradas, e a meta.
                        // Feita: a mesma fila, brasa = acerto, cinza = erro.
                        _SealedEmbers(
                          count: done ? r.grid.length : count,
                          grid: done ? r.grid : null,
                          pulse: done ? null : _fire,
                          hot: hot,
                          label: stake,
                          detail: stakeDetail,
                          ink: ink,
                        ),
                        const SizedBox(height: 20),
                        // A semana: um grau por dia, o número à direita
                        // (só depois do primeiro grau: 0× soa como derrota).
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Text(
                                weekLabel,
                                style: AppTypography.body(
                                  size: 12,
                                  weight: FontWeight.w700,
                                  color: ink.textSecondary,
                                ),
                              ),
                            ),
                            if (heat > 0)
                              Text(
                                '$heat×',
                                style: AppTypography.display(
                                  size: 22,
                                  color: accent,
                                  height: 1,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _Thermometer(
                          days: week?.days ?? List<bool?>.filled(7, null),
                          played: week?.played ?? const [],
                          monday: FornalhaWeek.mondayOf(_day),
                          today: FornalhaWeek.weekdayOf(_day),
                          accent: accent,
                          ink: ink,
                          pulse: done ? null : _fire,
                        ),
                        const SizedBox(height: 22),
                        if (done)
                          CopperCta(label: l10n.fornalhaSeeResult, onTap: _open)
                        else
                          HoldToConfirmCta(
                            label: l10n.fornalhaHoldEnter,
                            leading: CinematicGlyph.flame,
                            onProgress: _onHold,
                            onConfirm: _enter,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rede lenta: o carvão da fornalha, sem texto, até saber o estado de hoje.
class _FornalhaLoading extends StatelessWidget {
  const _FornalhaLoading();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: AppMetrics.heroRadius,
      elevated: true,
      tint: const Color(0xFFFF7A2F),
      glow: 0.4,
      padding: EdgeInsets.zero,
      child: const SizedBox(
        height: 320,
        child: Center(
          child: AppSpinner(inline: true, color: Color(0xFFFF7A2F)),
        ),
      ),
    );
  }
}

/// As perguntas de hoje como brasas lacradas: cada uma respira no seu tempo,
/// esperando ser aberta. Ao lado, a meta e o que vale.
/// Com [grid] ("101"): o resultado, brasa acesa = acerto, cinza = erro.
class _SealedEmbers extends StatelessWidget {
  const _SealedEmbers({
    required this.count,
    required this.hot,
    required this.label,
    required this.ink,
    this.pulse,
    this.grid,
    this.detail,
  });

  final int count;
  final Animation<double>? pulse;
  final String? grid;
  final bool hot;
  final String label;
  final String? detail;
  final AppearanceStyle ink;

  @override
  Widget build(BuildContext context) {
    final core = hot ? const Color(0xFFF4F9FF) : const Color(0xFFFFC34D);
    final rim = hot ? const Color(0xFF4A7BFF) : const Color(0xFFFF5A1F);
    final size = count > 3 ? 14.0 : 18.0;
    Widget row() => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) SizedBox(width: count > 3 ? 6 : 8),
          _ember(i, size, core, rim),
        ],
      ],
    );
    final p = pulse;
    final d = detail;
    return Row(
      children: [
        if (p == null)
          row()
        else
          AnimatedBuilder(animation: p, builder: (context, _) => row()),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  size: 13,
                  weight: FontWeight.w800,
                  height: 1.25,
                  color: ink.text,
                ),
              ),
              if (d != null) ...[
                const SizedBox(height: 2),
                Text(
                  d,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    size: 12,
                    weight: FontWeight.w700,
                    color: ink.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _ember(int i, double size, Color core, Color rim) {
    final g = grid;
    // Erro: brasa apagada, só cinza com um fio de calor na borda.
    if (g != null && (i >= g.length || g[i] != '1')) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF2A2522),
          border: Border.all(color: rim.withValues(alpha: 0.28)),
        ),
      );
    }
    final p = pulse;
    // Sem pulso (resultado): acesa e parada.
    final b = p == null
        ? 0.8
        : (math.sin((p.value * 5 + i * 0.37) * math.pi * 2) + 1) / 2;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Color.lerp(rim, core, 0.4 + 0.6 * b)!,
            rim.withValues(alpha: 0.85),
            const Color(0xFF2A1105),
          ],
          stops: const [0.0, 0.6, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: rim.withValues(alpha: 0.25 + 0.4 * b),
            blurRadius: 6 + 8 * b,
          ),
        ],
      ),
    );
  }
}

/// A semana da fornalha: um grau por dia (S T Q Q S S D). Dia com 2 de 3
/// acende; o domingo com 5 de 7 acende o 7º.
class _Thermometer extends StatelessWidget {
  const _Thermometer({
    required this.days,
    this.played = const [],
    required this.monday,
    required this.today,
    required this.accent,
    required this.ink,
    this.pulse,
  });

  /// A fazer: a casa de hoje respira em brasa (laço do fogo do painel).
  final Animation<double>? pulse;

  final List<bool?> days;

  /// Entrou nesse dia: apagado mas jogado fica marcado (brasa fria),
  /// diferente de dia que faltou.
  final List<bool> played;
  final String monday;
  final int today;
  final Color accent;
  final AppearanceStyle ink;

  @override
  Widget build(BuildContext context) {
    final letter = DateFormat.EEEEE(context.l10n.localeName);
    return Row(
      children: [
        for (var i = 0; i < FornalhaWeek.maxHeat; i++) ...[
          if (i > 0) const SizedBox(width: 5),
          Expanded(child: _maybePulsing(i, _cell(i, letter))),
        ],
      ],
    );
  }

  /// Casa de hoje (ainda em aberto) com brilho de brasa que vai e volta.
  Widget _maybePulsing(int i, Widget cell) {
    final p = pulse;
    final open = i == today && (i >= days.length || days[i] == null);
    if (p == null || !open) return cell;
    return AnimatedBuilder(
      animation: p,
      builder: (context, child) {
        final b = (math.sin(p.value * math.pi * 2 * 6) + 1) / 2;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: const Color(
                  0xFFFF7A2F,
                ).withValues(alpha: 0.15 + 0.35 * b),
                blurRadius: 6 + 8 * b,
              ),
            ],
          ),
          child: child,
        );
      },
      child: cell,
    );
  }

  Widget _cell(int i, DateFormat letter) {
    final state = i < days.length ? days[i] : null;
    final lit = state == true;
    final out = state == false;
    // Jogou e não acendeu: brasa fria, marcada (não some como falta).
    final tried = out && i < played.length && played[i];
    final missed = out && !tried;
    final isToday = i == today && state == null;
    final sunday = i == 6;
    final name = letter
        .format(DateTime.parse('${FornalhaWeek.addDays(monday, i)}T12:00:00Z'))
        .toUpperCase();
    const ember = Color(0xFFFF7A2F);
    return AnimatedContainer(
      duration: AppMotion.quick,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: lit
            ? LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: sunday
                    ? const [Color(0xFF5B8CFF), Color(0xFFF2F8FF)]
                    : const [Color(0xFFFF5A1F), AppRoles.lamp],
              )
            : tried
            ? const LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0xFF8A3A12), Color(0xFF3A1E12)],
              )
            : null,
        color: lit || tried
            ? null
            : isToday
            ? accent.withValues(alpha: 0.16)
            : missed
            ? const Color(0xFF1E1A18)
            : ink.text.withValues(alpha: 0.12),
        border: Border.all(
          color: isToday
              ? accent
              : tried
              ? ember.withValues(alpha: 0.7)
              : sunday && !lit && !out
              // O domingo é o prêmio da semana: azul antes de acender.
              ? const Color(0xFF5B8CFF).withValues(alpha: 0.7)
              : ink.text.withValues(alpha: lit ? 0 : (missed ? 0.1 : 0.24)),
          width: isToday ? 1.6 : 1,
        ),
        boxShadow: lit
            ? [BoxShadow(color: accent.withValues(alpha: 0.5), blurRadius: 10)]
            : isToday
            ? [BoxShadow(color: accent.withValues(alpha: 0.3), blurRadius: 6)]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            name,
            style: AppTypography.body(
              size: 12,
              weight: FontWeight.w800,
              color: lit
                  ? const Color(0xFF2A1105)
                  : tried
                  ? const Color(0xFFFFD2A8)
                  : isToday
                  ? accent
                  : ink.text.withValues(alpha: missed ? 0.3 : 0.75),
            ),
          ),
          if (tried)
            Positioned(
              bottom: 3,
              child: Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: ember,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
