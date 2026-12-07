import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../models/corner_challenge.dart';
import '../services/backend_service.dart';
import '../services/corner_service.dart';
import '../services/league_service.dart';
import '../screens/fornalha_screen.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_glyphs.dart';
import '../utils/appearance.dart';
import 'cinematic_icon.dart';
import 'cloud_mascot.dart';
import 'corner_home_card.dart';
import 'corner_pick_sheet.dart';
import 'ember_field.dart';
import 'immersive_background.dart';
import 'profile_section.dart';
import 'ui_primitives.dart';

/// Retângulo do desafio: o que é, quanto resta, os dois no fio e a cena.
/// Na Caravana e na Home, a partir do primeiro. Toque abre o card completo.
class DesafioEntry extends StatelessWidget {
  final VoidCallback onTap;

  /// Abre a cena do desafio direto da Home (botão "Jogar agora").
  final ValueChanged<String>? onOpenMission;

  const DesafioEntry({super.key, required this.onTap, this.onOpenMission});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final backend = context.watch<BackendService>();
    final progress = context.watch<ProgressService>();
    final corners = context.watch<CornerService>();
    final uid = backend.uid ?? '';
    final challenge = corners.face;
    if (challenge == null || uid.isEmpty) return const SizedBox.shrink();

    final them = challenge.peerName(uid);
    final incoming =
        challenge.status == CornerStatus.pending && challenge.iAmOpponent(uid);
    final waiting =
        challenge.status == CornerStatus.pending &&
        challenge.iAmChallenger(uid);
    final settled =
        challenge.isClosed || (!challenge.isCurrent && !incoming && !waiting);
    final live = challenge.status == CornerStatus.active;
    final fornalha = challenge.isFornalha;
    final days = fornalha
        ? (challenge.isFornalhaToday ? 1 : 2)
        : LeagueService.daysLeft();
    final when = fornalha
        ? challenge.titleFor(uid)
        : days <= 1
        ? CornerCopy.closesToday
        : CornerCopy.daysLeft(days);

    final meDone = live || settled ? challenge.iDone(uid) : false;
    final themDone = live || settled ? challenge.theyDone(uid) : false;
    final pending = incoming || waiting;

    // Cada lado tem a sua luz: eu no ouro (mesmo tom dos meus traços), o
    // outro no tom frio do cromo. Fornalha: as duas ardem.
    final myTone = fornalha ? cornerFornalhaEmber : AppRoles.reward;
    final theirTone = fornalha ? cornerFornalhaEmber : a.chrome;
    final stageTone = fornalha ? cornerFornalhaEmber : (live ? myTone : null);
    final leftTone = incoming ? theirTone : myTone;
    final rightTone = incoming ? myTone : theirTone;
    final title = challenge.baseTitleFor(uid);

    // A vez é minha enquanto vale e eu não joguei nem saí.
    final myTurn = live && !challenge.iDone(uid) && !challenge.iLeft(uid);
    final canPlayFornalha = fornalha && myTurn && challenge.isFornalhaToday;
    final mySlug = challenge.missionSlugOf(uid);
    final canWalk =
        !fornalha &&
        myTurn &&
        onOpenMission != null &&
        challenge.opensFor(uid, mySlug);
    // Botão só no momento quente: o outro já jogou, a semana fecha hoje ou
    // é o dia da Fornalha. No resto, o "Sua vez" sob o retrato basta e o
    // amarelo fica com a cena do dia.
    final hot = challenge.theyDone(uid) || days <= 1 || canPlayFornalha;
    final showCta = hot && (canPlayFornalha || canWalk);

    // Linha de pressão: só quando um lado andou (ou o desafio fechou).
    final pressure =
        !pending &&
            (settled ||
                challenge.iDone(uid) ||
                challenge.theyDone(uid) ||
                challenge.theyLeft(uid))
        ? challenge.subline(uid)
        : null;
    final theyAhead = myTurn && challenge.theyDone(uid);

    // Confronto contra esta pessoa: vitórias × derrotas nos que fecharam.
    final peer = challenge.peerId(uid);
    var wins = 0;
    var losses = 0;
    for (final r in CornerScoreboard.of(corners.mine, uid).closed) {
      if (r.challenge.id == challenge.id || r.challenge.peerId(uid) != peer) {
        continue;
      }
      if (r.mark == CornerResultMark.won) wins++;
      if (r.mark == CornerResultMark.lost || r.mark == CornerResultMark.left) {
        losses++;
      }
    }
    final rivalry = wins + losses > 0 ? CornerCopy.rivalry(wins, losses) : null;

    return Semantics(
      button: true,
      label: context.l10n.cornerChallengeWith(CornerCopy.firstName(them)),
      excludeSemantics: !showCta,
      child: GlassCard(
        // Palco discreto: brilho baixo para não disputar com o hero de cima;
        // a vida está atrás dos retratos, não na borda.
        glow: fornalha ? 0.8 : (live ? 0.55 : 0.3),
        tint: stageTone,
        backdrop: fornalha && !settled
            ? const EmberField(color: cornerFornalhaEmber, count: 14)
            : null,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardHeader(
              label: CornerCopy.kicker,
              accent: stageTone,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (challenge.revenge) ...[
                    _RevengeSeal(tone: myTone, fornalha: fornalha),
                    const SizedBox(width: AppSpace.sm),
                  ],
                  if (!settled && !fornalha) ...[
                    SoftBadge(
                      text: when,
                      accent: days <= 1 ? AppRoles.risk : a.chrome,
                    ),
                    const SizedBox(width: AppSpace.sm),
                  ],
                  ListChevron(color: a.textFaint),
                ],
              ),
            ),
            if (title.trim().isNotEmpty || rivalry != null) ...[
              const SizedBox(height: AppSpace.sm),
              Padding(
                padding: const EdgeInsets.only(left: 13),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.display(size: 20, color: a.text)
                            .copyWith(
                              shadows: fornalha
                                  ? [
                                      Shadow(
                                        color: cornerFornalhaEmber.withValues(
                                          alpha: 0.6,
                                        ),
                                        blurRadius: 14,
                                      ),
                                    ]
                                  : null,
                            ),
                      ),
                    ),
                    if (rivalry != null) ...[
                      const SizedBox(width: AppSpace.sm),
                      Text(
                        rivalry,
                        style: AppTypography.label(
                          size: 11,
                          letterSpacing: 0.3,
                          weight: FontWeight.w800,
                          color: wins > losses
                              ? AppRoles.success
                              : wins < losses
                              ? AppRoles.risk
                              : a.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpace.lg),
            // A luz mora atrás dos retratos (pinta além da fileira; a borda
            // do card recorta).
            CustomPaint(
              painter: _DuelLightPainter(
                left: leftTone,
                right: rightTone,
                leftLit: incoming ? themDone : meDone,
                rightLit: incoming ? meDone : themDone,
                muted: pending || settled,
                onDark: a.onDark,
              ),
              child: CornerPairRow(
                myName: progress.publicUserName,
                theirName: them,
                myPhoto: backend.userPhotoUrl,
                theirPhoto: challenge.peerPhoto(uid),
                mySeed: uid,
                portrait: progress.settings.portraitStyle,
                incoming: incoming,
                awaitingAccept: pending,
                awaitLabel: incoming
                    ? CornerCopy.incomingFrom(them)
                    : waiting
                    ? CornerCopy.waitingOn(them)
                    : null,
                meDone: meDone,
                themDone: themDone,
                meLeft: challenge.iLeft(uid),
                themLeft: challenge.theyLeft(uid),
                showStatus: live || settled,
                open: live,
                meDays: (live || settled) && !fornalha
                    ? challenge.myWalkDays(uid, progress.playDates)
                    : null,
                themDays: (live || settled) && !fornalha
                    ? challenge.daysOf(challenge.peerId(uid)).length
                    : null,
              ),
            ),
            if (pressure != null && pressure.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpace.md),
              _PressureLine(
                text: pressure,
                tone: theyAhead
                    ? myTone
                    : challenge.iDone(uid)
                    ? AppRoles.success
                    : a.textSecondary,
                glyph: theyAhead
                    ? (fornalha ? CinematicGlyph.flame : CinematicGlyph.bolt)
                    : challenge.iDone(uid)
                    ? CinematicGlyph.check
                    : null,
              ),
            ],
            if (showCta) ...[
              const SizedBox(height: AppSpace.md),
              CopperCta(
                label: canPlayFornalha
                    ? CornerCopy.fornalhaPlay
                    : CornerCopy.playNow,
                leading: canPlayFornalha
                    ? CinematicGlyph.flame
                    : CinematicGlyph.path,
                trailing: null,
                dense: true,
                onTap: () {
                  if (canPlayFornalha) {
                    openFornalha(context);
                  } else {
                    onOpenMission?.call(mySlug);
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Uma linha sob os dois: quem já jogou, quem falta, o placar da Fornalha.
class _PressureLine extends StatelessWidget {
  final String text;
  final Color tone;
  final CinematicGlyph? glyph;

  const _PressureLine({required this.text, required this.tone, this.glyph});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (glyph != null) ...[
          CinematicIcon(
            glyph: glyph!,
            size: AppMetrics.chipIcon,
            accent: tone,
            framed: false,
          ),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: 13,
              height: 1.3,
              weight: FontWeight.w700,
              color: tone,
            ),
          ),
        ),
      ],
    );
  }
}

/// Selo de revanche no cabeçalho: curto, no tom de quem pediu.
class _RevengeSeal extends StatelessWidget {
  final Color tone;
  final bool fornalha;

  const _RevengeSeal({required this.tone, required this.fornalha});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        color: tone.withValues(alpha: 0.14),
        border: Border.all(color: tone.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CinematicIcon(
            glyph: fornalha ? AppGlyphs.fornalha : AppGlyphs.desafio,
            size: 12,
            accent: tone,
            framed: false,
          ),
          const SizedBox(width: 4),
          Text(
            CornerCopy.revenge.toUpperCase(),
            style: AppTypography.label(
              size: 10,
              letterSpacing: 0.8,
              weight: FontWeight.w800,
              color: tone,
            ),
          ),
        ],
      ),
    );
  }
}

/// Luz do duelo: uma poça atrás de cada retrato (cada um no seu tom), uma
/// coluna fina de luz na bandeira e o chão em que os dois caminham.
/// Estático: o único movimento do card é a bandeira respirando.
class _DuelLightPainter extends CustomPainter {
  final Color left;
  final Color right;
  final bool leftLit;
  final bool rightLit;
  final bool muted;
  final bool onDark;

  const _DuelLightPainter({
    required this.left,
    required this.right,
    required this.leftLit,
    required this.rightLit,
    required this.muted,
    required this.onDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final k = (muted ? 0.55 : 1.0) * (onDark ? 1.0 : 0.7);
    // Centro dos retratos: topo da fileira + meio retrato; metade do _Walker.
    const y = AppMetrics.avatarLg;
    const inset = 42.0;

    void pool(Offset c, Color tone, bool lit) {
      final r = 110.0;
      final rect = Rect.fromCircle(center: c, radius: r);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              tone.withValues(alpha: (lit ? 0.34 : 0.22) * k),
              tone.withValues(alpha: 0.06 * k),
              Colors.transparent,
            ],
            stops: const [0, 0.5, 1],
          ).createShader(rect),
      );
    }

    const lc = Offset(inset, y);
    final rc = Offset(w - inset, y);
    pool(lc, leftLit ? AppRoles.success : left, leftLit);
    pool(rc, rightLit ? AppRoles.success : right, rightLit);

    // Chão: faixa que acende sob os dois e some nas pontas.
    final floorY = y + 30;
    final floor = Rect.fromLTWH(-40, floorY - 18, w + 80, 36);
    canvas.drawRect(
      floor,
      Paint()
        ..shader = LinearGradient(
          colors: [
            left.withValues(alpha: 0.0),
            left.withValues(alpha: 0.10 * k),
            Colors.white.withValues(alpha: 0.05 * k),
            right.withValues(alpha: 0.10 * k),
            right.withValues(alpha: 0.0),
          ],
          stops: const [0, 0.22, 0.5, 0.78, 1],
        ).createShader(floor),
    );

    // Coluna da bandeira: luz que desce do alto até o meio do fio.
    final col = Rect.fromLTWH(w / 2 - 36, y - 160, 72, 184);
    canvas.drawRect(
      col,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.white.withValues(alpha: 0.05 * k),
            Colors.white.withValues(alpha: 0.10 * k),
            Colors.transparent,
          ],
          stops: const [0, 0.45, 0.85, 1],
        ).createShader(col)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
  }

  @override
  bool shouldRepaint(covariant _DuelLightPainter old) =>
      old.left != left ||
      old.right != right ||
      old.leftLit != leftLit ||
      old.rightLit != rightLit ||
      old.muted != muted ||
      old.onDark != onDark;
}

/// O que está valendo, o placar e cada desafio que já fechou.
class CornerBoard extends StatelessWidget {
  final ValueChanged<String> onOpenMission;

  /// Mantido na API; o CTA de abrir a caravana mora no pai.
  final VoidCallback onOpenCaravana;

  /// Ignorado: o vazio sempre aparece como [EmptyState].
  @Deprecated('Ignored — the empty state always renders.')
  final bool hideEmptyChrome;

  /// Falso: sem desafio nenhum não desenha nada — o quadro de explicação
  /// acima já diz "Nenhum desafio ainda".
  final bool showEmpty;

  const CornerBoard({
    super.key,
    required this.onOpenMission,
    required this.onOpenCaravana,
    this.showEmpty = true,
    @Deprecated('Ignored — the empty state always renders.')
    this.hideEmptyChrome = false,
  });

  @override
  Widget build(BuildContext context) {
    final backend = context.watch<BackendService>();
    final corners = context.watch<CornerService>();
    final uid = backend.uid ?? '';

    if (!backend.isActive) {
      return const _BoardEmptyCard(bodyIsCloud: true);
    }
    if (corners.loading && corners.mine.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: AppSpace.xxxl),
        child: AppSpinner(),
      );
    }

    final board = CornerScoreboard.of(corners.mine, uid);
    if (board.isEmpty) {
      return showEmpty ? const _BoardEmptyCard() : const SizedBox.shrink();
    }

    final a = Appearance.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Sem [showEmpty] o palco acima já diz que não há desafio aberto.
        if (board.open.isEmpty && showEmpty) ...[
          Text(
            CornerCopy.boardIdle,
            style: AppTypography.body(size: 14, color: a.textSecondary),
          ),
          const SizedBox(height: AppSpace.xl),
        ] else
          for (var i = 0; i < board.open.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpace.md),
            CornerHomeCard(
              challenge: board.open[i],
              onWalk: () => onOpenMission(board.open[i].missionSlugOf(uid)),
              actionsBelow: true,
              // O placar mora no primeiro card aberto.
              footer: i == 0 && board.closed.isNotEmpty
                  ? _ClosedArchive(
                      results: board.closed,
                      uid: uid,
                      embedded: true,
                      accent: board.open[i].isFornalha
                          ? cornerFornalhaEmber
                          : AppRoles.reward,
                    )
                  : null,
            ),
          ],
        if (board.closed.isNotEmpty && board.open.isEmpty) ...[
          _ClosedArchive(results: board.closed, uid: uid),
        ],
      ],
    );
  }
}

/// Vazio do desafio — o Anan triste (ninguém ainda), no mesmo card das
/// outras listas.
class _BoardEmptyCard extends StatelessWidget {
  final bool bodyIsCloud;

  const _BoardEmptyCard({this.bodyIsCloud = false});

  @override
  Widget build(BuildContext context) {
    return ProfilePanel(
      accent: AppRoles.navTrails,
      padding: EdgeInsets.zero,
      child: EmptyState(
        mark: const CloudMascot(face: CloudFace.triste, size: 96),
        title: CornerCopy.boardEmptyTitle,
        body: bodyIsCloud ? CornerCopy.needsCloud : CornerCopy.boardEmptyBody,
      ),
    );
  }
}

enum _ArchiveFilter { all, won, lost }

class _ClosedArchive extends StatefulWidget {
  final List<CornerResult> results;
  final String uid;

  /// Dentro do card do desafio: sem painel próprio.
  final bool embedded;

  /// Cor do cabeçalho "Seus desafios" (vermelho no card da Fornalha).
  final Color accent;

  const _ClosedArchive({
    required this.results,
    required this.uid,
    this.embedded = false,
    this.accent = AppRoles.reward,
  });

  @override
  State<_ClosedArchive> createState() => _ClosedArchiveState();
}

class _ClosedArchiveState extends State<_ClosedArchive> {
  _ArchiveFilter? _filter;

  int get _wonCount => widget.results
      .where(
        (r) =>
            r.mark == CornerResultMark.won ||
            r.mark == CornerResultMark.together,
      )
      .length;

  int get _lostCount => widget.results
      .where(
        (r) =>
            r.mark == CornerResultMark.lost || r.mark == CornerResultMark.left,
      )
      .length;

  List<CornerResult> get _visible {
    final f = _filter;
    if (f == null) return const [];
    return switch (f) {
      _ArchiveFilter.all => widget.results,
      _ArchiveFilter.won => [
        for (final r in widget.results)
          if (r.mark == CornerResultMark.won ||
              r.mark == CornerResultMark.together)
            r,
      ],
      _ArchiveFilter.lost => [
        for (final r in widget.results)
          if (r.mark == CornerResultMark.lost ||
              r.mark == CornerResultMark.left)
            r,
      ],
    };
  }

  Widget _maybePanel(Widget child) => widget.embedded
      ? child
      : ProfilePanel(
          accent: AppRoles.reward,
          padding: AppMetrics.cardPadding,
          child: child,
        );

  void _tap(_ArchiveFilter next) {
    setState(() => _filter = _filter == next ? null : next);
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final visible = _visible;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _maybePanel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ScoreOwner(accent: widget.accent),
              const SizedBox(height: AppSpace.md),
              Row(
                children: [
                  _FilterCell(
                    value: _wonCount,
                    label: CornerCopy.tallyWon,
                    tone: AppRoles.success,
                    selected: _filter == _ArchiveFilter.won,
                    onTap: _wonCount == 0
                        ? null
                        : () => _tap(_ArchiveFilter.won),
                  ),
                  _FilterDot(a: a),
                  _FilterCell(
                    value: _lostCount,
                    label: CornerCopy.tallyLost,
                    tone: AppRoles.risk,
                    selected: _filter == _ArchiveFilter.lost,
                    onTap: _lostCount == 0
                        ? null
                        : () => _tap(_ArchiveFilter.lost),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_filter != null) ...[
          const SizedBox(height: AppSpace.md),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
              child: Text(
                context.l10n.cornerBoardFilterEmpty,
                textAlign: TextAlign.center,
                style: AppTypography.body(size: 13, color: a.textSecondary),
              ),
            )
          else
            _ClosedList(results: visible, uid: widget.uid),
        ],
      ],
    );
  }
}

/// Cabeçalho do placar: "Seus desafios" centralizado, com fios dos lados —
/// o retrato já está no card, aqui basta dizer de quem é.
class _ScoreOwner extends StatelessWidget {
  final Color accent;

  const _ScoreOwner({required this.accent});

  @override
  Widget build(BuildContext context) {
    // Fios que acendem perto do rótulo e somem nas pontas.
    Widget rule(bool toRight) => Expanded(
      child: Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: toRight ? Alignment.centerLeft : Alignment.centerRight,
            end: toRight ? Alignment.centerRight : Alignment.centerLeft,
            colors: [accent.withValues(alpha: 0.7), Colors.transparent],
          ),
        ),
      ),
    );
    return Row(
      children: [
        rule(false),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
          child: Text(
            CornerCopy.scoreMine.toUpperCase(),
            style: AppTypography.label(size: 11, color: accent),
          ),
        ),
        rule(true),
      ],
    );
  }
}

class _FilterDot extends StatelessWidget {
  final AppearanceStyle a;

  const _FilterDot({required this.a});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text('·', style: AppTypography.body(size: 18, color: a.textFaint)),
    );
  }
}

class _FilterCell extends StatelessWidget {
  final int value;
  final String label;
  final Color tone;
  final bool selected;
  final VoidCallback? onTap;

  const _FilterCell({
    required this.value,
    required this.label,
    required this.tone,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final canTap = onTap != null;
    final ink = !canTap
        ? a.textFaint
        : selected
        ? tone
        : value == 0
        ? a.textFaint
        : tone;

    return Expanded(
      child: Semantics(
        button: canTap,
        selected: selected,
        enabled: canTap,
        label: '$value $label',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadii.md),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  Text(
                    '$value',
                    // Nunito: a serifa do display desenha 1 e 0 como I e O.
                    style: AppTypography.title(
                      size: 24,
                      weight: FontWeight.w900,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppTypography.label(
                      size: 11,
                      letterSpacing: 0.3,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  AnimatedContainer(
                    duration: AppMotion.quick,
                    height: 2,
                    width: selected ? 28 : 0,
                    decoration: BoxDecoration(
                      color: selected ? tone : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadii.hair),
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

class _ClosedList extends StatelessWidget {
  final List<CornerResult> results;
  final String uid;

  const _ClosedList({required this.results, required this.uid});

  /// Ids dos resultados que levam o botão de revanche.
  static Set<String> revengeIds(
    List<CornerResult> results,
    Iterable<CornerChallenge> mine,
    String uid,
  ) {
    final seen = <String>{};
    final ids = <String>{};
    // [results] vem do mais novo para o mais velho.
    for (final r in results) {
      final peer = r.challenge.peerId(uid);
      if (!seen.add(peer)) continue;
      if (!r.canAskRevenge(uid)) continue;
      final busy = mine.any(
        (c) =>
            c.involves(peer) &&
            c.kind == r.challenge.kind &&
            c.isOpen &&
            !c.iLeft(uid),
      );
      if (!busy) ids.add(r.challenge.id);
    }
    return ids;
  }

  @override
  Widget build(BuildContext context) {
    final mine = context.watch<CornerService>().mine;
    final revenge = revengeIds(results, mine, uid);
    return ProfilePanel(
      accent: AppRoles.reward,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < results.length; i++) ...[
            if (i > 0) const ListDivider(indent: ListDivider.iconIndent),
            _ClosedRow(
              result: results[i],
              uid: uid,
              revenge: revenge.contains(results[i].challenge.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _ClosedRow extends StatelessWidget {
  final CornerResult result;
  final String uid;

  /// Mostra "Pedir revanche" (derrota mais recente com essa pessoa, sem
  /// outro desafio do mesmo tipo aberto com ela).
  final bool revenge;

  const _ClosedRow({
    required this.result,
    required this.uid,
    this.revenge = false,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final tone = switch (result.mark) {
      CornerResultMark.won => AppRoles.success,
      CornerResultMark.together => AppRoles.success,
      CornerResultMark.lost => AppRoles.risk,
      CornerResultMark.left => a.textFaint,
    };
    final glyph = switch (result.mark) {
      CornerResultMark.won => CinematicGlyph.check,
      CornerResultMark.together => CinematicGlyph.flag,
      CornerResultMark.lost => CinematicGlyph.wrong,
      CornerResultMark.left => CinematicGlyph.stop,
    };
    return Padding(
      padding: AppMetrics.cardPaddingCompact,
      child: Row(
        children: [
          CinematicIcon(
            glyph: glyph,
            size: AppMetrics.leadingIcon,
            accent: tone,
            framed: true,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.challenge.titleFor(uid),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title(size: 14, color: a.text),
                ),
                const SizedBox(height: 2),
                Text(
                  result.caption(uid),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(size: 12, color: a.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              SoftBadge(text: result.badge, accent: tone),
              if (revenge)
                TextCta(
                  label: CornerCopy.askRevenge,
                  color: AppRoles.action,
                  onTap: () => askCornerRevenge(context, result.challenge),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
