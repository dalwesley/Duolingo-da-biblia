import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../services/backend_service.dart';
import '../models/difficulty.dart';
import '../services/progress_service.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/app_glyphs.dart';
import '../utils/difficulty_visuals.dart';
import '../utils/day_phase.dart';
import '../utils/layout_utils.dart';
import '../widgets/act_feel.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/home_notices_sheet.dart';
import '../widgets/immersive_background.dart';
import '../widgets/esh_mascot.dart';
import '../widgets/ui_primitives.dart';
import '../widgets/user_avatar.dart';
import 'me_screen.dart';
import 'paywall_screen.dart';

/// Laboratório da nova Home (só debug).
///
/// Pessoa no céu, meta do dia, herói e a fila na ordem.
class HomeLab {
  HomeLab._();

  /// Liga o laboratório no lugar da aba Hoje (só em debug).
  static const on = false;

  static bool get active => kDebugMode && on;
}

enum _Moment { cena, advento, fornalha, grupo, completo }

/// Tom do momento no papel do look: vivo no Médio e no Escuro,
/// escurecido no Claro, como a borda e o rótulo das outras abas.
Color _tone(AppearanceStyle a, Color accent) =>
    a.onDark ? accent : a.ink(accent);

Color _rewardInk(AppearanceStyle a) =>
    a.onDark ? AppRoles.reward : a.ink(AppRoles.reward);

/// Azul de céu do Advento — distinto do azul de presença do descanso.
const _advent = Color(0xFF8CC8F0);

const _dayOrder = [
  _Moment.cena,
  _Moment.advento,
  _Moment.grupo,
  _Moment.fornalha,
];

/// O que sobe quando o momento aberto fecha.
_Moment? _nextMoment(_Moment current, List<_Moment> done) {
  if (current == _Moment.completo) return null;
  final skip = {...done, current};
  for (final m in _dayOrder) {
    if (!skip.contains(m)) return m;
  }
  return null;
}

Color _accentOf(_Moment m) => switch (m) {
  _Moment.cena => AppRoles.presence,
  _Moment.advento => _advent,
  _Moment.fornalha => AppColors.ember,
  _Moment.grupo => AppColors.cedar,
  _Moment.completo => AppRoles.chrome,
};

class _Fact {
  final CinematicGlyph glyph;
  final String text;

  const _Fact(this.glyph, this.text);
}

class _Stage {
  final String art;
  final Alignment focus;
  final String eyebrow;
  final String title;
  final String line;
  final String? cta;
  final int steps;
  final String stepsTail;
  final bool until;
  final List<_Fact> facts;

  /// 0 = pintura clara, 1 = quase apagada (a Fornalha cede o lugar ao fogo).
  final double dim;

  const _Stage({
    required this.art,
    required this.eyebrow,
    required this.title,
    required this.line,
    required this.cta,
    required this.steps,
    required this.stepsTail,
    this.until = true,
    this.facts = const [],
    this.focus = const Alignment(0, -0.15),
    this.dim = 0.12,
  });
}

_Stage _stageOf(_Moment m) => switch (m) {
  _Moment.cena => const _Stage(
    art: 'assets/art/scene_gen-05-eden.jpg',
    eyebrow: 'Cena 4 de 12',
    title: 'Não é bom estar só',
    line: 'Gênesis 2:18–24 · ~3 min',
    cta: 'Começar · 3 min',
    steps: 42,
    stepsTail: 'passos',
    facts: [
      _Fact(CinematicGlyph.book, 'Gênesis 2:18–24'),
      _Fact(CinematicGlyph.hourglass, '~3 min'),
    ],
  ),
  _Moment.advento => const _Stage(
    art: 'assets/art/scene_gen12-04-alianca-estrelas.jpg',
    focus: Alignment(0, -0.05),
    eyebrow: 'Advento · dia 16 de 26',
    title: 'O anjo visita Maria',
    line: '23 peregrinos · 1 hoje',
    cta: 'Fazer o dia 16',
    steps: 40,
    stepsTail: 'passos · medalha Meio do caminho',
    facts: [
      _Fact(CinematicGlyph.people, '23 peregrinos'),
      _Fact(CinematicGlyph.calendar, '1 hoje'),
    ],
  ),
  _Moment.fornalha => const _Stage(
    art: 'assets/art/scene_daniel-palacio-02-a-fornalha.jpg',
    focus: Alignment(0, 0.1),
    dim: 0.62,
    eyebrow: 'Fornalha · hoje',
    title: 'Você aguenta o calor?',
    line: 'Acerte 2 e o dia acende.',
    cta: 'Entrar na fornalha',
    steps: 60,
    stepsTail: 'passos',
    facts: [
      _Fact(CinematicGlyph.flame, 'Acerte 2'),
      _Fact(CinematicGlyph.spark, 'o dia acende'),
    ],
  ),
  _Moment.grupo => const _Stage(
    art: 'assets/art/scene_salmos-louvor-02-o-senhor-e-o-meu-pas.jpg',
    focus: Alignment(0, 0.2),
    eyebrow: 'Seu grupo',
    title: 'Salmo 23',
    line: 'Leitura da semana',
    cta: 'Ler com o grupo',
    steps: 35,
    stepsTail: 'passos para o grupo',
    until: false,
    facts: [_Fact(CinematicGlyph.people, '3 de 5 já leram')],
  ),
  _Moment.completo => const _Stage(
    art: 'assets/art/scene_gen-04-descanso.jpg',
    dim: 0.28,
    eyebrow: 'Hoje',
    title: 'Dia completo',
    line: 'Descanse. O caminho continua amanhã.',
    cta: null,
    steps: 157,
    stepsTail: 'passos hoje · sequência de 1',
    until: false,
  ),
};

class HomeLabScreen extends StatefulWidget {
  final VoidCallback? onOpenDesafio;
  final VoidCallback? onOpenLeague;

  const HomeLabScreen({super.key, this.onOpenDesafio, this.onOpenLeague});

  @override
  State<HomeLabScreen> createState() => _HomeLabScreenState();
}

class _HomeLabScreenState extends State<HomeLabScreen>
    with TickerProviderStateMixin {
  _Moment _moment = _Moment.cena;
  final List<_Moment> _done = [];
  bool _opened = false;
  late final AnimationController _fire = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    // A meta real já conta a cena de hoje. O palco não reabre nela.
    if (!context.read<ProgressService>().dailyGoalMet) return;
    if (_done.contains(_Moment.cena)) return;
    _done.add(_Moment.cena);
    _moment = _nextMoment(_Moment.cena, _done) ?? _Moment.completo;
  }

  @override
  void dispose() {
    _fire.dispose();
    super.dispose();
  }

  bool get _goalMet => _done.contains(_Moment.cena);

  /// O fluxo aberto desce para a fila, cinza e sem toque.
  /// O primeiro que ainda espera sobe para o lugar dele.
  void _finish() {
    if (_moment == _Moment.completo || _done.contains(_moment)) return;
    setState(() {
      _done.add(_moment);
      _moment = _nextMoment(_moment, _done) ?? _Moment.completo;
    });
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.screen,
        top + 8,
        AppSpace.screen,
        scrollPaddingBelowNav(context),
      ),
      children: [
        _Identity(
          done: _done,
          onOpenDesafio: widget.onOpenDesafio,
          onOpenLeague: widget.onOpenLeague,
          onFocus: (moment) {
            if (_done.contains(moment)) return;
            setState(() => _moment = moment);
          },
        ),
        const SizedBox(height: 12),
        _DayMeta(
          goalMet: _goalMet,
          steps: _stageOf(_moment).steps,
          until: _stageOf(_moment).until,
        ),
        const SizedBox(height: 12),
        _Hero(
          moment: _moment,
          done: _done,
          next: _nextMoment(_moment, _done),
          fire: _fire,
          onFinish: _finish,
          onSelect: (moment) {
            if (moment == _moment) return;
            setState(() => _moment = moment);
          },
        ),
        const SizedBox(height: 16),
        const _GroupPulse(),
        const SizedBox(height: 12),
        const _VerseLine(),
      ],
    );
  }
}

/// Pessoa no céu, fora de card — o card de baixo é a meta.
/// A foto abre o perfil. À direita: a marca do Plus (se for) e o sino.
class _Identity extends StatelessWidget {
  final List<_Moment> done;
  final VoidCallback? onOpenDesafio;
  final VoidCallback? onOpenLeague;
  final ValueChanged<_Moment> onFocus;

  const _Identity({
    required this.done,
    required this.onOpenDesafio,
    required this.onOpenLeague,
    required this.onFocus,
  });

  List<HomeNotice> _labNotices() {
    HomeNotice ofMoment(_Moment m) {
      final stage = _stageOf(m);
      final kind = switch (m) {
        _Moment.grupo => HomeNoticeKind.grupo,
        _Moment.fornalha => HomeNoticeKind.fornalha,
        _ => HomeNoticeKind.advento,
      };
      return HomeNotice(
        kind: kind,
        glyph: _momentGlyph(m),
        accent: _accentOf(m),
        title: m == _Moment.grupo ? 'Seu grupo' : _momentLabel(m),
        body: stage.title,
        onOpen: () => onFocus(m),
      );
    }

    return [
      if (!done.contains(_Moment.grupo)) ofMoment(_Moment.grupo),
      if (!done.contains(_Moment.fornalha)) ofMoment(_Moment.fornalha),
      if (!done.contains(_Moment.advento)) ofMoment(_Moment.advento),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.select(
      (ProgressService p) => (
        userName: p.userName,
        portraitStyle: p.settings.portraitStyle,
        streak: p.streak,
      ),
    );
    final account = context.select(
      (BackendService b) => (photoUrl: b.userPhotoUrl, uid: b.uid),
    );
    final plus = context.select((SubscriptionService s) => s.hasPlus);
    final l10n = context.l10n;
    final a = Appearance.of(context);
    final noName = ProgressService.isPlaceholderUserName(progress.userName);
    final name = noName
        ? l10n.homeDefaultName
        : progress.userName.trim().split(' ').first;
    final notices = HomeNotices.collect(
      context,
      lab: _labNotices(),
      onOpenDesafio: onOpenDesafio,
      onOpenLeague: onOpenLeague,
    );

    return Row(
      children: [
        Semantics(
          button: true,
          label: l10n.homeOpenProfile(name),
          child: GestureDetector(
            onTap: () {
              ActHaptics.tap();
              openMeProfile(context);
            },
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: UserAvatar(
                  name: progress.userName,
                  photoUrl: account.photoUrl,
                  seed: account.uid,
                  style: progress.portraitStyle,
                  radius: AppMetrics.avatarMd,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DayPhaseHelper.greeting(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  size: 12,
                  weight: FontWeight.w600,
                  color: a.textSecondary,
                  height: 1.0,
                ),
              ),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.display(
                        size: 20,
                        color: a.text,
                        height: 1.05,
                      ),
                    ),
                  ),
                  if (progress.streak > 0) ...[
                    const SizedBox(width: 8),
                    _StreakPill(days: progress.streak),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (plus) ...[
          _SkyAction(
            glyph: AppGlyphs.plus,
            accent: AppRoles.reward,
            label: 'Peregrino+',
            onTap: () {
              ActHaptics.tap();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PaywallScreen(source: 'home_plus'),
                ),
              );
            },
          ),
          const SizedBox(width: 6),
        ],
        _SkyAction(
          glyph: CinematicGlyph.bell,
          accent: a.chrome,
          label: notices.isEmpty
              ? 'Notificações'
              : 'Notificações, ${notices.length}',
          alert: notices.isNotEmpty,
          onTap: () {
            ActHaptics.tap();
            showHomeNoticesSheet(context, notices);
          },
        ),
      ],
    );
  }
}

/// Botão redondo no céu da Home (Plus e sino).
class _SkyAction extends StatelessWidget {
  final CinematicGlyph glyph;
  final Color accent;
  final String label;
  final VoidCallback onTap;
  final bool alert;

  const _SkyAction({
    required this.glyph,
    required this.accent,
    required this.label,
    required this.onTap,
    this.alert = false,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              CinematicIcon(
                glyph: glyph,
                size: 36,
                accent: accent,
                radius: null,
                glowing: false,
              ),
              if (alert)
                Positioned(
                  top: 2,
                  right: 2,
                  child: AlertDot(
                    size: 9,
                    color: AppColors.streak,
                    ring: a.onDark ? const Color(0xFF142033) : Colors.white,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayMeta extends StatelessWidget {
  final bool goalMet;
  final int steps;
  final bool until;

  const _DayMeta({
    required this.goalMet,
    required this.steps,
    required this.until,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final pulse = context.select(
      (ProgressService p) => (
        gelos: p.streakFreezeAvailable ? 1 : 0,
        streak: p.streak,
        goal: p.settings.dailyGoal < 1 ? 1 : p.settings.dailyGoal,
        done: p.walkedToday ? p.missionsToday : 0,
      ),
    );
    final scenesGoal = pulse.goal;
    final scenesDone = pulse.done.clamp(0, scenesGoal);
    final scenesWord = scenesGoal == 1 ? 'cena' : 'cenas';
    final gold = _rewardInk(a);
    // A cena é a meta. Os outros momentos somam passos, sem esse fecho.
    final stepsLine = until && !goalMet
        ? '+$steps passos até a meta diária'
        : '+$steps passos';
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _MetaRing(value: scenesDone / scenesGoal),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Meta Diária',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title(size: 16, color: a.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$scenesDone/$scenesGoal $scenesWord',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(
                        size: 12,
                        weight: FontWeight.w600,
                        color: a.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _Stat(
                glyph: CinematicGlyph.flame,
                value: '${pulse.streak}',
                hint: pulse.streak == 1 ? 'dia' : 'dias',
                accent: AppRoles.streak,
              ),
              const SizedBox(width: 6),
              _Stat(
                glyph: CinematicGlyph.frost,
                value: '${pulse.gelos}',
                hint: 'Gelo',
                accent: AppColors.ice,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WeekDays(),
              SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: _RewardBar(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            stepsLine,
            maxLines: 2,
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: 12,
              weight: FontWeight.w800,
              color: gold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Anel da meta. O preenchimento é o quanto da meta de cenas já foi feito.
class _MetaRing extends StatelessWidget {
  final double value;

  const _MetaRing({required this.value});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final shown = value <= 0 ? 0.04 : value.clamp(0.0, 1.0);
    return SizedBox(
      width: 40,
      height: 40,
      child: CircularProgressIndicator(
        value: shown,
        strokeWidth: 3.5,
        strokeCap: StrokeCap.round,
        backgroundColor: a.progressTrack,
        color: AppRoles.reward,
      ),
    );
  }
}

/// Barra dourada ao lado da semana. O texto de passos fica embaixo dela.
class _RewardBar extends StatelessWidget {
  const _RewardBar();

  @override
  Widget build(BuildContext context) {
    final gold = AppRoles.reward;
    return Container(
      height: 10,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        gradient: LinearGradient(
          colors: [
            Color.lerp(gold, const Color(0xFF8A5A10), 0.28)!,
            gold,
            Color.lerp(gold, Colors.white, 0.28)!,
          ],
        ),
      ),
    );
  }
}

class _StreakPill extends StatelessWidget {
  final int days;

  const _StreakPill({required this.days});

  @override
  Widget build(BuildContext context) {
    final gold = _tone(Appearance.of(context), AppRoles.streak);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: gold.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadii.scene),
        border: Border.all(color: gold.withValues(alpha: 0.65)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 2, 8, 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CinematicIcon(
              glyph: CinematicGlyph.flame,
              size: 13,
              accent: gold,
              framed: false,
            ),
            const SizedBox(width: 3),
            Text(
              days == 1 ? '1 dia' : '$days dias',
              style: AppTypography.body(
                size: 12,
                weight: FontWeight.w800,
                color: gold,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final CinematicGlyph glyph;
  final String value;
  final String hint;
  final Color accent;

  const _Stat({
    required this.glyph,
    required this.value,
    required this.hint,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: a.insetFill,
        borderRadius: BorderRadius.circular(AppRadii.scene),
        border: Border.all(color: a.insetBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CinematicIcon(glyph: glyph, size: 13, accent: accent, framed: false),
          const SizedBox(width: 4),
          Text(value, style: AppTypography.title(size: 12, color: a.text)),
          const SizedBox(width: 3),
          Text(
            hint,
            style: AppTypography.body(size: 11, color: a.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Semana da sequência, compacta. Check = caminhou, chama = dia reparado,
/// gelo = dia coberto. O resto é só a letra.
class _WeekDays extends StatelessWidget {
  const _WeekDays();

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();
    final today = DateTime.now();
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final tag = Localizations.localeOf(context).toLanguageTag();
    final narrow = DateFormat('EEEEE', tag);
    _DayMark markFor(DateTime day) {
      final isToday =
          day.year == today.year &&
          day.month == today.month &&
          day.day == today.day;
      final walked = progress.playedOnDate(day);
      final frozen = progress.wasFrozenOnDate(day);
      if (frozen) return _DayMark.frozen;
      if (!walked && progress.wasRepairedOnDate(day)) return _DayMark.flame;
      if (walked) return _DayMark.walked;
      if (isToday) return _DayMark.today;
      return _DayMark.empty;
    }

    final dash = Appearance.of(context).textFaint.withValues(alpha: 0.45);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < 7; i++) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: SizedBox(
                width: 8,
                height: 2,
                child: DecoratedBox(decoration: BoxDecoration(color: dash)),
              ),
            ),
          _WeekDay(
            letter: narrow
                .format(DateTime(monday.year, monday.month, monday.day + i))
                .toUpperCase(),
            mark: markFor(DateTime(monday.year, monday.month, monday.day + i)),
          ),
        ],
      ],
    );
  }
}

enum _DayMark { empty, today, walked, flame, frozen }

class _WeekDay extends StatelessWidget {
  final String letter;
  final _DayMark mark;

  const _WeekDay({required this.letter, required this.mark});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final hot =
        mark == _DayMark.walked ||
        mark == _DayMark.flame ||
        mark == _DayMark.today;
    final frozen = mark == _DayMark.frozen;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: hot
                ? AppRoles.reward
                : frozen
                ? AppColors.ice.withValues(alpha: 0.22)
                : a.progressTrack,
          ),
          child: switch (mark) {
            _DayMark.walked => const CinematicIcon(
              glyph: CinematicGlyph.check,
              size: 12,
              accent: AppColors.inkOnAccent,
              framed: false,
            ),
            _DayMark.flame || _DayMark.today => const CinematicIcon(
              glyph: CinematicGlyph.flame,
              size: 12,
              accent: AppColors.inkOnAccent,
              framed: false,
            ),
            _DayMark.frozen => const CinematicIcon(
              glyph: CinematicGlyph.frost,
              size: 12,
              accent: AppColors.ice,
              framed: false,
            ),
            _DayMark.empty => null,
          },
        ),
        const SizedBox(height: 3),
        Text(
          letter,
          style: AppTypography.label(
            size: 10,
            letterSpacing: 0,
            weight: FontWeight.w700,
            color: a.textFaint,
          ),
        ),
      ],
    );
  }
}

/// O dia inteiro é um lugar. A trilha escolhe o momento; a pintura
/// é o corpo do card, de borda a borda.
class _Hero extends StatelessWidget {
  final _Moment moment;
  final List<_Moment> done;
  final _Moment? next;
  final Animation<double> fire;
  final VoidCallback onFinish;
  final ValueChanged<_Moment> onSelect;

  const _Hero({
    required this.moment,
    required this.done,
    required this.next,
    required this.fire,
    required this.onFinish,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final accent = _accentOf(moment);
    final tone = _tone(a, accent);
    final resting = moment == _Moment.completo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassCard(
          borderColor: tone.withValues(
            alpha: resting ? 0.35 : (a.onDark ? 0.8 : 0.55),
          ),
          tint: tone,
          glow: resting ? 0.22 : 0.7,
          padding: EdgeInsets.zero,
          child: AnimatedSize(
            duration: AppMotion.standard,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: AppMotion.gentle,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [...previous, ?current],
              ),
              child: _FlowCard(
                key: ValueKey(moment),
                moment: moment,
                next: next,
                fire: fire,
                onFinish: onFinish,
              ),
            ),
          ),
        ),
        _DayList(moment: moment, done: done, onSelect: onSelect),
      ],
    );
  }
}

String _momentLabel(_Moment m) => switch (m) {
  _Moment.cena => 'Cena',
  _Moment.advento => 'Advento',
  _Moment.fornalha => 'Fornalha',
  _Moment.grupo => 'Grupo',
  _Moment.completo => 'Dia completo',
};

CinematicGlyph _momentGlyph(_Moment m) => switch (m) {
  _Moment.cena => CinematicGlyph.path,
  _Moment.advento => CinematicGlyph.star,
  _Moment.fornalha => CinematicGlyph.flame,
  _Moment.grupo => CinematicGlyph.people,
  _Moment.completo => CinematicGlyph.check,
};

/// Selo sobre a pintura. "Cena do Dia" é a etapa, não a meta.
String _momentBadge(_Moment m) => switch (m) {
  _Moment.cena => 'Cena do Dia',
  _Moment.advento => 'Advento',
  _Moment.fornalha => 'Fornalha',
  _Moment.grupo => 'Seu Grupo',
  _Moment.completo => 'Dia completo',
};

/// O que ainda não está no palco. O toque sobe o item para a pintura.
class _DayList extends StatelessWidget {
  final _Moment moment;
  final List<_Moment> done;
  final ValueChanged<_Moment> onSelect;

  const _DayList({
    required this.moment,
    required this.done,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final waiting = <({int index, _Moment moment})>[
      for (var i = 0; i < _dayOrder.length; i++)
        if (_dayOrder[i] != moment) (index: i + 1, moment: _dayOrder[i]),
    ];
    if (waiting.isEmpty) return const SizedBox.shrink();
    final replaceAt = waiting.indexWhere((w) => !done.contains(w.moment));
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('Ainda pelo caminho', size: 11),
                    const SizedBox(height: 2),
                    Text(
                      '(Próximas metas de hoje)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(
                        size: 11,
                        weight: FontWeight.w600,
                        height: 1.1,
                        color: a.textFaint,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const _PalcoHint(),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < waiting.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == waiting.length - 1 ? 0 : 8),
              child: _DayRow(
                index: waiting[i].index,
                moment: waiting[i].moment,
                done: done.contains(waiting[i].moment),
                replace: i == replaceAt,
                onTap: () => onSelect(waiting[i].moment),
              ),
            ),
        ],
      ),
    );
  }
}

/// Lembrete do gesto: tocar um item troca o que está no palco.
class _PalcoHint extends StatelessWidget {
  const _PalcoHint();

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final ink = a.textSecondary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: a.onDark ? Colors.white.withValues(alpha: 0.05) : a.insetFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ink.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          'Toque para alternar o Palco',
          maxLines: 1,
          style: AppTypography.body(
            size: 11,
            weight: FontWeight.w700,
            height: 1.0,
            color: ink,
          ),
        ),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  final int index;
  final _Moment moment;
  final bool done;
  final bool replace;
  final VoidCallback onTap;

  const _DayRow({
    required this.index,
    required this.moment,
    required this.done,
    required this.replace,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = _accentOf(moment);
    final stage = _stageOf(moment);
    final badge = _momentBadge(moment);
    const ink = AppColors.textOnDark;
    final titleInk = done ? ink.withValues(alpha: 0.55) : ink;
    final disc = done
        ? ink.withValues(alpha: 0.16)
        : Color.lerp(accent, const Color(0xFF0A1424), 0.22)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ink.withValues(alpha: done ? 0.08 : 0.16)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Material(
          color: const Color(0xFF0C1422),
          child: InkWell(
            onTap: () {
              ActHaptics.tap();
              onTap();
            },
            child: Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: done ? 0.35 : 1,
                    child: Image.asset(
                      stage.art,
                      fit: BoxFit.cover,
                      alignment: Alignment(0.72, stage.focus.y),
                    ),
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xF20C1422),
                          Color(0xE60C1422),
                          Color(0x660C1422),
                          Color(0x000C1422),
                        ],
                        stops: [0.0, 0.42, 0.68, 1.0],
                      ),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 68),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: disc,
                          ),
                          child: CinematicIcon(
                            glyph: done
                                ? CinematicGlyph.check
                                : _momentGlyph(moment),
                            size: 17,
                            accent: done ? ink.withValues(alpha: 0.7) : ink,
                            framed: false,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$index. $badge · ${stage.title}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.title(
                                  size: 14,
                                  height: 1.15,
                                  color: titleInk,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text.rich(
                                TextSpan(
                                  children: done
                                      ? [
                                          TextSpan(
                                            text: 'Feito',
                                            style: AppTypography.body(
                                              size: 12,
                                              weight: FontWeight.w700,
                                              height: 1.1,
                                              color: ink.withValues(alpha: 0.5),
                                            ),
                                          ),
                                        ]
                                      : [
                                          TextSpan(
                                            text: '+${stage.steps} passos',
                                            style: AppTypography.body(
                                              size: 12,
                                              weight: FontWeight.w800,
                                              height: 1.1,
                                              color: AppRoles.reward,
                                            ),
                                          ),
                                          TextSpan(
                                            text:
                                                ' · Toque para colocar no palco',
                                            style: AppTypography.body(
                                              size: 12,
                                              weight: FontWeight.w600,
                                              height: 1.1,
                                              color: ink.withValues(
                                                alpha: 0.72,
                                              ),
                                            ),
                                          ),
                                        ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (replace) ...[
                          const SizedBox(width: 8),
                          const _ReplacePill(),
                        ],
                      ],
                    ),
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

class _ReplacePill extends StatelessWidget {
  const _ReplacePill();

  @override
  Widget build(BuildContext context) {
    const ink = AppColors.textOnDark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCC101826),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ink.withValues(alpha: 0.38)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Text(
          'Substituir Palco',
          style: AppTypography.body(
            size: 11,
            weight: FontWeight.w700,
            height: 1.0,
            color: ink,
          ),
        ),
      ),
    );
  }
}

class _GroupPulse extends StatelessWidget {
  const _GroupPulse();

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final cedar = _tone(a, AppColors.cedar);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel('Grupo', size: 11),
        const SizedBox(height: 8),
        GlassCard(
          child: Row(
            children: [
              CinematicIcon(
                glyph: CinematicGlyph.people,
                size: 40,
                accent: cedar,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '3 de 5 já leram',
                      style: AppTypography.title(size: 14, color: a.text),
                    ),
                    Text(
                      '+35 passos',
                      style: AppTypography.body(
                        size: 12,
                        weight: FontWeight.w800,
                        color: _rewardInk(a),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VerseLine extends StatelessWidget {
  const _VerseLine();

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel('Versículo', size: 11),
        const SizedBox(height: 8),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Text(
            'O Senhor é o meu pastor; nada me faltará. · Salmo 23:1',
            style: AppTypography.body(size: 14, color: a.text),
          ),
        ),
      ],
    );
  }
}

class _Hair extends StatelessWidget {
  const _Hair();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: Appearance.of(context).divider),
      child: const SizedBox(height: 1, width: double.infinity),
    );
  }
}

class _FlowCard extends StatelessWidget {
  final _Moment moment;
  final _Moment? next;
  final Animation<double> fire;
  final VoidCallback onFinish;

  const _FlowCard({
    super.key,
    required this.moment,
    required this.next,
    required this.fire,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final s = _stageOf(moment);
    final accent = _accentOf(moment);
    final resting = moment == _Moment.completo;
    final nextName = next == null ? null : _momentLabel(next!);
    final mode = moment == _Moment.cena ? context.select(_studyMode) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
          child: Row(
            children: [
              _ArtBadge(moment: moment),
              if (mode != null) ...[
                const Spacer(),
                const SizedBox(width: 8),
                _ModePill(mode: mode),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: _ArtBand(stage: s, moment: moment, accent: accent, fire: fire),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (s.cta != null)
                CopperCta(
                  label: s.cta!,
                  showArrow: false,
                  trailing: null,
                  leadingMark: const Icon(
                    Icons.play_arrow_rounded,
                    color: AppColors.inkOnAccent,
                    size: 22,
                  ),
                  onTap: () {
                    ActHaptics.tap();
                    onFinish();
                  },
                ),

              if (resting) ...[
                const SizedBox(height: 12),
                const _TomorrowRow(),
                const SizedBox(height: 12),
                const _Hair(),
                const SizedBox(height: 12),
                const _SuggestCard(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ArtBand extends StatelessWidget {
  final _Stage stage;
  final _Moment moment;
  final Color accent;
  final Animation<double> fire;

  const _ArtBand({
    required this.stage,
    required this.moment,
    required this.accent,
    required this.fire,
  });

  @override
  Widget build(BuildContext context) {
    final furnace = moment == _Moment.fornalha;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.scene),
      child: SizedBox(
        height: 248,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(stage.art, fit: BoxFit.cover, alignment: stage.focus),
            ColoredBox(color: Colors.black.withValues(alpha: stage.dim * 0.45)),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: furnace
                      ? const Alignment(0, -0.2)
                      : const Alignment(0.85, -0.35),
                  radius: 0.9,
                  colors: [
                    accent.withValues(alpha: furnace ? 0.28 : 0.12),
                    accent.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x66000000),
                    Color(0x00000000),
                    Color(0x99000000),
                    Color(0xE6000000),
                  ],
                  stops: [0, 0.38, 0.68, 1],
                ),
              ),
            ),
            if (furnace)
              Positioned(
                top: 10,
                right: 10,
                child: EshMascot(face: EshFace.sorriso, size: 64, fire: fire),
              ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stage.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.display(
                      size: 26,
                      height: 1.05,
                      color: AppColors.textOnDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _ArtLine(stage: stage),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Modo em que a pessoa está na trilha principal.
TrailDifficulty _studyMode(ProgressService p) {
  String? slug;
  if (p.trailChosenAt.isNotEmpty) {
    final chosen = p.trailChosenAt.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    slug = chosen.first.key;
  } else if (p.trailDifficulties.isNotEmpty) {
    slug = p.trailDifficulties.keys.first;
  }
  final id = slug == null
      ? TrailDifficulty.semente.id
      : (p.difficultyForTrail(slug) ?? TrailDifficulty.semente.id);
  return TrailDifficulty.fromId(id) ?? TrailDifficulty.semente;
}

/// Pill do modo: cor e ícone de Observação, Compreensão ou Interpretação.
class _ModePill extends StatelessWidget {
  final TrailDifficulty mode;

  const _ModePill({required this.mode});

  @override
  Widget build(BuildContext context) {
    final accent = DifficultyVisuals.accentFor(mode);
    final ink = DifficultyVisuals.inkOn(mode);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(AppRadii.scene),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CinematicIcon(
              glyph: DifficultyVisuals.glyphFor(mode),
              size: 13,
              accent: ink,
              framed: false,
            ),
            const SizedBox(width: 5),
            Text(
              mode.labelPt,
              style: AppTypography.body(
                size: 12,
                weight: FontWeight.w800,
                color: ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArtBadge extends StatelessWidget {
  final _Moment moment;

  const _ArtBadge({required this.moment});

  @override
  Widget build(BuildContext context) {
    const ink = AppColors.primaryDark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.textOnDark,
        borderRadius: BorderRadius.circular(AppRadii.scene),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CinematicIcon(
              glyph: _momentGlyph(moment),
              size: 13,
              accent: ink,
              framed: false,
            ),
            const SizedBox(width: 5),
            Text(
              _momentBadge(moment),
              style: AppTypography.body(
                size: 12,
                weight: FontWeight.w800,
                color: ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sobre a pintura: referência e tempo, e os passos num parágrafo abaixo.
class _ArtLine extends StatelessWidget {
  final _Stage stage;

  const _ArtLine({required this.stage});

  @override
  Widget build(BuildContext context) {
    final light = AppTypography.body(
      size: 12,
      weight: FontWeight.w700,
      color: AppColors.textOnDark,
    );
    final dim = light.copyWith(
      color: AppColors.textOnDark.withValues(alpha: 0.72),
    );
    final gold = light.copyWith(
      color: AppColors.accentBright,
      fontWeight: FontWeight.w800,
    );
    final facts = stage.facts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            style: light,
            children: [
              if (facts.isNotEmpty)
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: CinematicIcon(
                    glyph: facts.first.glyph,
                    size: 13,
                    accent: AppColors.textOnDark,
                    framed: false,
                  ),
                ),
              if (facts.isNotEmpty) const TextSpan(text: ' '),
              if (facts.isEmpty)
                TextSpan(text: stage.line)
              else
                for (var i = 0; i < facts.length; i++) ...[
                  TextSpan(text: facts[i].text),
                  if (i < facts.length - 1) TextSpan(text: ' · ', style: dim),
                ],
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text('+${stage.steps} ${stage.stepsTail}', style: gold),
      ],
    );
  }
}

class _TomorrowRow extends StatelessWidget {
  const _TomorrowRow();

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return InsetPanel(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.xs),
            child: Image.asset(
              'assets/art/scene_gen-05-eden.jpg',
              width: 48,
              height: 48,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Amanhã · 20h', size: 10),
                const SizedBox(height: 2),
                Text(
                  'Não é bom estar só',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title(size: 16, color: a.text),
                ),
                Text(
                  'Seguir caminhando · até +63 passos',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    size: 12,
                    weight: FontWeight.w800,
                    color: _rewardInk(a),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Convite no fim do dia: uma linha, sem virar outro herói.
class _SuggestCard extends StatelessWidget {
  const _SuggestCard();

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final cedar = _tone(a, AppColors.cedar);
    return Row(
      children: [
        CinematicIcon(
          glyph: CinematicGlyph.people,
          size: 18,
          accent: cedar,
          framed: true,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionLabel('Para você', size: 10, color: cedar),
              const SizedBox(height: 2),
              Text(
                'Caminha com alguém',
                style: AppTypography.title(size: 14, color: a.text),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        GhostCta(
          label: 'Chamar',
          leading: CinematicGlyph.people,
          fill: cedar.withValues(alpha: 0.14),
          foreground: cedar,
          borderColor: cedar.withValues(alpha: 0.55),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          onTap: () {},
        ),
      ],
    );
  }
}
