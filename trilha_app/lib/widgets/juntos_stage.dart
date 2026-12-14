import 'package:flutter/material.dart';

import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'cinematic_icon.dart';
import 'pilgrim_profile_cover.dart';
import 'postcard.dart';
import 'profile_section.dart';
import 'ui_primitives.dart';

/// Capa do Perfil: a cena escolhida (se ainda é uma cena feita) ou a mais
/// recente. Também pinta o fundo dos palcos de Juntos.
String? profileCoverSceneOf(ProgressService p) {
  final chosen = p.settings.coverScene;
  if (chosen != null && p.completedMissions.contains(chosen)) return chosen;
  final days = <String, String>{...p.missionCompletedOn, ...p.postcardsOn};
  String? best;
  String bestDay = '';
  for (final e in days.entries) {
    final day = e.value as String? ?? '';
    if (best == null || day.compareTo(bestDay) > 0) {
      best = e.key;
      bestDay = day;
    }
  }
  return best;
}

/// Palco de Juntos: o [ProfilePanel] com a pintura da capa do usuário ao
/// fundo, coberta pelo fundo do card que sobe de baixo — o conteúdo lê
/// sobre o liso, a cena respira em cima (como o hero da Bíblia).
class PaintedStage extends StatelessWidget {
  final Color accent;
  final String? sceneSlug;
  final Widget child;

  /// Selo no canto (glifo + nome do lugar), como o chip de posição da capa.
  final CinematicGlyph? chipGlyph;
  final String? chipLabel;

  const PaintedStage({
    super.key,
    required this.accent,
    required this.child,
    this.sceneSlug,
    this.chipGlyph,
    this.chipLabel,
  });

  @override
  Widget build(BuildContext context) {
    final slug = sceneSlug;
    final chipLabel = this.chipLabel;
    final a = Appearance.of(context);
    // Pé da pintura: o fundo do painel no céu atual (papel claro de dia,
    // noite à noite) — como nos cards de Explorar.
    final base = ProfilePanel.baseOf(a);
    return ProfilePanel(
      accent: accent,
      lit: true,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      backdrop: [
        if (slug != null)
          // Pintura no canto direito, sumindo para a esquerda (padrão da
          // etapa da Caravana): o texto lê à esquerda, a cena respira ao lado.
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 230,
            child: ShaderMask(
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [Colors.white, Colors.transparent],
                stops: [0.2, 1],
              ).createShader(r),
              blendMode: BlendMode.dstIn,
              child: FutureBuilder<SceneLookup>(
                future: SceneLookup.load(),
                builder: (context, snap) {
                  final art = snap.data?.artOf(slug);
                  return AnimatedOpacity(
                    opacity: art == null ? 0 : (a.onDark ? 0.5 : 0.7),
                    duration: const Duration(milliseconds: 420),
                    child: art == null
                        ? const SizedBox.shrink()
                        : SceneArtImage(
                            art,
                            veiled: false,
                            alignment: const Alignment(0.6, -0.3),
                          ),
                  );
                },
              ),
            ),
          ),
        // A noite sobe de baixo e cobre a pintura até o meio do palco.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    base.withValues(alpha: 0),
                    base.withValues(alpha: 0.35),
                    base.withValues(alpha: 0.8),
                  ],
                  stops: const [0, 0.6, 1],
                ),
              ),
            ),
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (chipLabel != null)
            Align(
              alignment: Alignment.centerLeft,
              child: StageChip(
                accent: accent,
                glyph: chipGlyph ?? CinematicGlyph.people,
                label: chipLabel,
              ),
            ),
          child,
        ],
      ),
    );
  }
}

/// Palco padrão das abas de Juntos (Companhia, Desafio, Caravana e
/// Grupos): mesma moldura pintada, mesmo título, frase, miolo e ações —
/// cada aba muda só a cor ([accent]) e o que vai no miolo.
class JuntosHero extends StatelessWidget {
  final Color accent;

  /// Pintura ao fundo (a capa do Perfil); sem ela, só a moldura de luz.
  final String? sceneSlug;
  final String title;
  final String body;

  /// Passos ([StageSteps]), relógio… entre a frase e as ações.
  final Widget? middle;

  /// Botões, na ordem: o principal ([CopperCta]) e os secundários.
  final List<Widget> actions;

  /// Troca as ações por um spinner.
  final bool loading;

  /// Aviso de erro logo abaixo das ações.
  final Widget? notice;

  /// Linha no topo do palco (selo do lugar, menu…), acima do título.
  final Widget? header;

  const JuntosHero({
    super.key,
    required this.accent,
    required this.title,
    required this.body,
    this.sceneSlug,
    this.middle,
    this.actions = const [],
    this.loading = false,
    this.notice,
    this.header,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return PaintedStage(
      accent: accent,
      sceneSlug: sceneSlug,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header case final header?) ...[
            header,
            const SizedBox(height: AppSpace.sm),
          ],
          // Padrão compacto: título à esquerda, frase curta logo abaixo.
          Text(
            title,
            style: AppTypography.title(size: 20, color: a.text, height: 1.15),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: AppTypography.body(
              size: 14,
              height: 1.4,
              color: a.textSecondary,
            ),
          ),
          if (middle case final middle?) ...[
            const SizedBox(height: AppSpace.md),
            middle,
          ],
          if (loading) ...[
            const SizedBox(height: AppSpace.lg),
            const AppSpinner(),
          ] else if (actions.isNotEmpty) ...[
            const SizedBox(height: AppSpace.lg),
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpace.sm),
              actions[i],
            ],
          ],
          if (notice case final notice?) ...[
            const SizedBox(height: 14),
            notice,
          ],
        ],
      ),
    );
  }
}

/// Selo de vidro escuro com o glifo na cor da seção.
class StageChip extends StatelessWidget {
  final Color accent;
  final CinematicGlyph glyph;
  final String label;

  const StageChip({
    super.key,
    required this.accent,
    required this.glyph,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
      decoration: BoxDecoration(
        color: a.onDark
            ? Colors.black.withValues(alpha: 0.42)
            : Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: accent.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CinematicIcon(
            glyph: glyph,
            size: 14,
            accent: a.onDark
                ? Color.lerp(accent, Colors.white, 0.2)!
                : a.ink(accent),
            framed: false,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label(
                size: 12,
                weight: FontWeight.w800,
                color: a.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Os três passos em fichas, cada uma acesa na sua cor. A ficha é
/// opaca: a pintura do palco não vaza por trás e o texto segue legível.
class StageSteps extends StatelessWidget {
  final List<(CinematicGlyph, String, Color)> steps;

  /// Uma linha de detalhe por passo (opcional): o rótulo vira título curto.
  final List<String>? details;

  /// Marca própria no lugar do glifo (ex.: espadas cruzadas), por passo.
  final List<Widget?>? marks;

  /// Trecho do detalhe em destaque, por passo (ex.: o número que importa,
  /// "7 a 365"): negrito e ouro, igual aos passos.
  final List<String?>? emphasis;

  const StageSteps({
    super.key,
    required this.steps,
    this.details,
    this.marks,
    this.emphasis,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpace.sm),
            Expanded(
              child: StageStepTile(
                step: steps[i],
                detail: details?[i],
                mark: marks?[i],
                emphasis: emphasis?[i],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Uma ficha de [StageSteps]: fundo sólido do painel com um véu da cor,
/// contorno na cor, selo cheio com o glifo claro e o rótulo embaixo.
class StageStepTile extends StatelessWidget {
  final (CinematicGlyph, String, Color) step;
  final String? detail;
  final Widget? mark;

  /// Trecho do texto em destaque ([StageSteps.emphasis]).
  final String? emphasis;

  const StageStepTile({
    super.key,
    required this.step,
    this.detail,
    this.mark,
    this.emphasis,
  });

  /// "+ 60 passos" / "+ 100 steps" / "+ 10 pasos": a recompensa dentro do
  /// texto, que ganha negrito e o ouro de [AppRoles.reward]. Também o mês
  /// de Plus ("1 mês grátis") e o prêmio do Desafio ("ganha passos").
  static final _stepsPattern = RegExp(
    r'\+\s?\d+(?:\s\p{L}+)?'
    r'|\d+\s(?:mês|mes|meses)\sgr[áa]tis'
    r'|\d+\sfree\smonths?'
    // Desafio: "ganha passos" / "earns steps" / "suma pasos".
    r'|ganha\spassos|earns\ssteps|suma\spasos',
    unicode: true,
  );

  /// O texto com cada trecho de passos destacado.
  static Widget _rich(
    String text, {
    required TextStyle style,
    required Color highlight,
    required int maxLines,
    String? emphasis,
  }) {
    final extra = emphasis == null || emphasis.isEmpty
        ? null
        : RegExp.escape(emphasis);
    final pattern = extra == null
        ? _stepsPattern
        : RegExp('$extra|${_stepsPattern.pattern}', unicode: true);
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in pattern.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      spans.add(
        TextSpan(
          text: m.group(0),
          style: TextStyle(color: highlight, fontWeight: FontWeight.w800),
        ),
      );
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return Text.rich(
      TextSpan(style: style, children: spans),
      textAlign: TextAlign.center,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }

  @override
  Widget build(BuildContext context) {
    final (glyph, label, color) = step;
    final a = Appearance.of(context);
    // No palco escuro o ouro puro; no papel claro, a tinta com contraste.
    final highlight = a.onDark ? AppRoles.reward : a.ink(AppRoles.reward);
    final base = ProfilePanel.baseOf(a);
    final veil = a.onDark ? 0.22 : 0.16;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.md),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(base, color, veil)!,
            Color.lerp(base, color, veil * 0.4)!,
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: a.onDark ? 0.28 : 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(color: Color.lerp(color, Colors.white, 0.35)!),
            ),
            alignment: Alignment.center,
            child:
                mark ??
                CinematicIcon(
                  glyph: glyph,
                  size: 15,
                  accent: Colors.white,
                  framed: false,
                ),
          ),
          const SizedBox(height: 6),
          if (detail case final detail?) ...[
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label(letterSpacing: 0, color: a.text),
            ),
            const SizedBox(height: 2),
            // O card cresce com o texto (a fileira iguala as alturas):
            // a recompensa nunca some atrás de reticências.
            _rich(
              detail,
              highlight: highlight,
              emphasis: emphasis,
              maxLines: 5,
              style: AppTypography.body(
                size: 12,
                height: 1.25,
                weight: FontWeight.w600,
                color: a.textSecondary,
              ),
            ),
          ] else
            _rich(
              label,
              highlight: highlight,
              maxLines: 4,
              style: AppTypography.body(
                size: 12,
                height: 1.25,
                weight: FontWeight.w700,
                color: a.text,
              ),
            ),
        ],
      ),
    );
  }
}
