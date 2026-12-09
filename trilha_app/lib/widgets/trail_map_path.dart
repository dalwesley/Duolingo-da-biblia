import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../data/trail_art.dart';
import '../l10n/app_language.dart';
import '../models/difficulty.dart';
import '../models/trail.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/difficulty_visuals.dart';
import '../utils/genesis_theme.dart';
import '../utils/trail_progress.dart';
import 'act_feel.dart';
import 'cinematic_icon.dart';
import 'cloud_mascot.dart';
import 'journey_station_card.dart';
import 'ui_primitives.dart';
import 'winding_trail.dart';

/// Cenas de uma etapa como cards numa curva — mesmo padrão do mapa do reino.
class TrailMapPath extends StatelessWidget {
  final List<Mission> missions;
  final int startGlobalIndex;
  final List<String> allSlugs;
  final List<String> completedMissions;
  final GenesisModuleTheme? theme;
  final Color? modeAccent;
  final void Function(String slug)? onMissionTap;

  /// Presa na cena [currentSlug] — o mapa rola até ela ao abrir.
  final GlobalKey? currentKey;
  final String? currentSlug;

  /// Cenas que pedem o Peregrino+ (trilha temática, da 2ª em diante, sem
  /// Plus). Continuam tocáveis: o toque leva ao paywall.
  final bool Function(String slug)? plusLocked;

  /// Toque numa cena que pede o Plus: abre a compra, não a cena.
  final void Function(String slug)? onPlusTap;

  /// Toque numa cena ainda fechada pela ordem: explica o que falta.
  final void Function(String slug)? onLockedTap;

  /// Trilha dona destas cenas — a pintura do card.
  final String trailSlug;

  /// Nome do modo ativo ("Observação"), sob o título de cada cena.
  final String? modeLabel;

  /// Postal da cena já revelado; sem ele, a pintura aparece velada.
  /// `null` = nenhuma pintura velada.
  final bool Function(String slug)? revealed;

  /// Leituras (camadas) já feitas em cada cena — mostra "●●○" no cartão.
  /// `null` = trilha sem camadas.
  final List<String> Function(String slug)? layersFor;

  /// Toque numa cena já feita (com camadas): abre a folha das leituras.
  final void Function(String slug, String title, String eyebrow)? onDoneTap;

  /// Volta da cena: a que acabou de ser feita sela (gema nova estoura) e a
  /// que abriu acende logo depois. Null fora desse momento.
  final String? justCleared;
  final String? justOpened;

  const TrailMapPath({
    super.key,
    required this.missions,
    required this.startGlobalIndex,
    required this.allSlugs,
    required this.completedMissions,
    required this.trailSlug,
    this.theme,
    this.modeAccent,
    this.modeLabel,
    this.onMissionTap,
    this.currentKey,
    this.currentSlug,
    this.plusLocked,
    this.onPlusTap,
    this.onLockedTap,
    this.revealed,
    this.layersFor,
    this.onDoneTap,
    this.justCleared,
    this.justOpened,
  });

  bool _completed(String slug) => completedMissions.contains(slug);

  bool _unlocked(String slug) =>
      TrailProgress.isMissionUnlocked(slug, allSlugs, completedMissions);

  @override
  Widget build(BuildContext context) {
    if (missions.isEmpty) return const SizedBox.shrink();

    final a = Appearance.of(context);
    final accent = modeAccent ?? theme?.pathActive ?? a.chrome;
    final glow = Color.lerp(accent, Colors.white, 0.22)!;
    final track = Color.lerp(
      // Claro: trilho em tinta (sem puxar para o branco, some no céu).
      a.onDark
          ? Color.lerp(a.progressTrack, AppColors.textOnDark, 0.42)!
          : a.text.withValues(alpha: 0.22),
      accent,
      0.32,
    )!;

    return FlowingWindingTrail(
      walked: accent,
      track: track,
      waveOffset: startGlobalIndex,
      edgeInset: 2,
      // Pegadas só no trecho concluído. À frente, tracejado fino.
      showAhead: false,
      walker: const WindingWalker(
        child: CloudMascot(face: CloudFace.feliz, size: 56, react: false),
      ),
      stops: [
        for (var i = 0; i < missions.length; i++)
          _stop(context, i, accent, glow),
      ],
    );
  }

  WindingStop _stop(BuildContext context, int i, Color accent, Color glow) {
    final mission = missions[i];
    final completed = _completed(mission.slug);
    final unlocked = _unlocked(mission.slug);
    final current = unlocked && !completed;
    final layers = layersFor?.call(mission.slug);
    final needsPlus = !completed && (plusLocked?.call(mission.slug) ?? false);
    final state = completed
        ? JourneyNodeState.completed
        : (current ? JourneyNodeState.current : JourneyNodeState.locked);
    final index = startGlobalIndex + i + 1;
    final roman = journeyRomanNumeral(index);
    // Cor do modo mais fundo já lido (verde, coral, orquídea); sem
    // camadas, a cor da trilha.
    final modeTone = layers == null || layers.isEmpty
        ? accent
        : DifficultyVisuals.accentFor(
            TrailDifficulty.fromId(layers.last) ?? TrailDifficulty.semente,
          );
    // Ícone e borda seguem o modo; a Travessia mantém a coroa amarela.
    final chrome = (current || completed)
        ? (mission.isBoss ? AppRoles.reward : modeTone)
        : null;
    final eyebrow = mission.isBoss
        ? context.l10n.trailMapCrossing
        : '${context.l10n.commonScene} $roman';
    final glyph = CinematicGlyphResolver.forMission(
      mission.localizedTitle,
      isBoss: mission.isBoss,
    );

    // Gemas: uma por modo, acesa na cor dele quando a leitura foi feita.
    final gems = layers == null
        ? null
        : [
            for (final d in TrailDifficulty.values)
              layers.contains(d.id) ? DifficultyVisuals.accentFor(d) : null,
          ];
    final cleared = mission.slug == justCleared;
    final opened = mission.slug == justOpened;
    final freshGem = cleared && layers != null && layers.isNotEmpty
        ? TrailDifficulty.values.indexWhere((d) => d.id == layers.last)
        : null;

    final card = JourneyStationCard(
      title: mission.localizedTitle,
      eyebrow: eyebrow,
      watermark: roman,
      glyph: glyph,
      art: TrailArt.ofScene(trailSlug, mission.slug),
      artVeiled: !(revealed?.call(mission.slug) ?? true),
      state: state,
      accent: accent,
      glow: glow,
      chrome: chrome,
      // Barra no tom do modo, nunca o amarelo da Travessia.
      meterColor: modeTone,
      // Fechada pela ordem e também paga: o toque é a compra, como o
      // status ("Só no Peregrino+") já diz.
      onTap: !unlocked && !(needsPlus && onPlusTap != null)
          ? (onLockedTap == null ? null : () => onLockedTap!(mission.slug))
          : needsPlus && onPlusTap != null
          ? () => onPlusTap!(mission.slug)
          : completed && onDoneTap != null
          ? () => onDoneTap!(mission.slug, mission.localizedTitle, eyebrow)
          : () => onMissionTap?.call(mission.slug),
      plusLocked: needsPlus,
      showMeter: true,
      currentSubtitle: modeLabel == null || layers != null
          ? null
          : context.l10n.modeNamed(modeLabel!),
      done: completed ? 1 : 0,
      total: 1,
      gems: completed ? gems : null,
      freshGem: freshGem == null || freshGem < 0 ? null : freshGem,
      statusLine: completed
          ? (layers == null
                ? context.l10n.trailsCleared
                : context.l10n.layerCount(layers.length))
          : needsPlus
          ? context.l10n.plusNoticeLockedHeader
          : (unlocked
                ? null
                : (mission.subtitle.trim().isEmpty
                      ? context.l10n.journeyBeyondHorizon
                      : mission.subtitle)),
      semanticsLabel: mission.localizedTitle,
    );

    return WindingStop(
      key: mission.slug == currentSlug ? currentKey : null,
      nodeSize: 72,
      passed: completed,
      centerAnchor: true,
      beacon: current,
      child: cleared || opened
          ? StationArrival(
              key: ValueKey('arrival-${mission.slug}-${cleared ? 'c' : 'o'}'),
              opened: opened,
              tone: opened ? (chrome ?? accent) : modeTone,
              child: card,
            )
          : card,
    );
  }
}

/// Momento da estação na volta da cena. Feita: o card dá um passo à frente
/// e assenta com um clarão no tom do modo. Aberta (a seguinte): espera a
/// feita selar, então cresce do recuo com quique, háptico e som.
class StationArrival extends StatefulWidget {
  final bool opened;
  final Color tone;
  final Widget child;

  const StationArrival({
    super.key,
    required this.opened,
    required this.tone,
    required this.child,
  });

  @override
  State<StationArrival> createState() => _StationArrivalState();
}

class _StationArrivalState extends State<StationArrival>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.opened
        ? AppMotion.scene + AppMotion.slow
        : AppMotion.scene,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _c.value = 1;
        return;
      }
      _c.forward();
      if (widget.opened) {
        // Mesmo frame do quique (depois da espera da feita).
        Future<void>.delayed(AppMotion.scene, () {
          if (!mounted) return;
          ActHaptics.success();
          SoundService.instance.playStreak();
        });
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final waitShare = widget.opened
        ? AppMotion.scene.inMilliseconds /
              (AppMotion.scene + AppMotion.slow).inMilliseconds
        : 0.0;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final p = ((_c.value - waitShare) / (1 - waitShare)).clamp(0.0, 1.0);
        final double scale;
        if (widget.opened) {
          // Recuada e apagada até a vez dela; então cresce com quique.
          scale = p == 0 ? 0.92 : 0.92 + 0.08 * AppMotion.pop.transform(p);
        } else {
          scale = 1 + 0.05 * math.sin(math.pi * p);
        }
        final flash = math.sin(math.pi * p);
        return Transform.scale(
          scale: scale,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
              boxShadow: flash <= 0
                  ? null
                  : [
                      BoxShadow(
                        color: widget.tone.withValues(alpha: 0.55 * flash),
                        blurRadius: 28 * flash,
                        spreadRadius: 2 * flash,
                      ),
                    ],
            ),
            child: child,
          ),
        );
      },
    );
  }
}
