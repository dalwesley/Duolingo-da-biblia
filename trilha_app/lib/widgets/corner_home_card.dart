import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../models/corner_challenge.dart';
import '../screens/fornalha_screen.dart';
import '../services/backend_service.dart';
import '../services/corner_service.dart';
import '../services/league_service.dart';
import '../services/moderation_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_glyphs.dart';
import '../utils/appearance.dart';
import 'cinematic_icon.dart';
import 'corner_withdraw.dart';
import 'corner_burst.dart';
import 'crossing_burst.dart';
import 'ember_field.dart';
import 'immersive_background.dart';
import 'juntos_chrome.dart';
import 'ui_primitives.dart';
import 'user_avatar.dart';
import 'user_moderation_sheet.dart';

/// Desafio — duas pessoas, a mesma cena, a bandeira no meio.
///
/// Lê-se de cima para baixo: quem atravessa com quem (e quem já chegou), a cena,
/// quanto tempo resta na semana e a única ação que importa agora.
class CornerHomeCard extends StatelessWidget {
  final CornerChallenge challenge;
  final VoidCallback? onWalk;

  /// Convite aceito ou recusado — quem abriu o card numa folha a fecha aqui.
  final VoidCallback? onSettled;

  /// Aba Desafio: as ações saem do card e vão para baixo dele, como no
  /// Grupo e na Companhia. Na folha da Home ficam dentro.
  final bool actionsBelow;

  /// Rodapé dentro do card, antes de sair (aba Desafio: o placar).
  final Widget? footer;

  const CornerHomeCard({
    super.key,
    required this.challenge,
    this.onWalk,
    this.onSettled,
    this.actionsBelow = false,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final uid = context.watch<BackendService>().uid ?? '';
    final progress = context.watch<ProgressService>();
    final backend = context.watch<BackendService>();
    final incoming =
        challenge.status == CornerStatus.pending && challenge.iAmOpponent(uid);
    final waiting =
        challenge.status == CornerStatus.pending &&
        challenge.iAmChallenger(uid);
    final fornalha = challenge.isFornalha;
    // Fornalha: joga no dia combinado (o card abre a Fornalha direto).
    final canPlayFornalha =
        fornalha &&
        challenge.status == CornerStatus.active &&
        challenge.isFornalhaToday &&
        !challenge.iDone(uid) &&
        !challenge.iLeft(uid);
    final canWalk =
        canPlayFornalha ||
        (challenge.opensFor(uid, challenge.missionSlugOf(uid)) &&
            onWalk != null);
    final settled =
        challenge.isClosed || (!challenge.isCurrent && !incoming && !waiting);
    final live = challenge.status == CornerStatus.active;

    final myName = progress.publicUserName;
    final theirName = challenge.peerName(uid);
    final days = LeagueService.daysLeft();
    final when = days <= 1 ? CornerCopy.closesToday : CornerCopy.daysLeft(days);

    final whisper = incoming
        ? CornerCopy.incomingFrom(theirName)
        : waiting
        ? CornerCopy.waitingOn(theirName)
        : settled ||
              challenge.iDone(uid) ||
              challenge.theyDone(uid) ||
              challenge.theyLeft(uid)
        ? challenge.subline(uid)
        : CornerCopy.withPeer(theirName);

    final hasCta = incoming || canWalk;
    final acceptBlocked =
        incoming &&
        context.watch<CornerService>().isBusy(
          except: challenge.id,
          kind: challenge.kind,
        );
    final canWithdraw = !settled && challenge.canWithdraw(uid);

    void primary() {
      if (canPlayFornalha) {
        openFornalha(context);
        return;
      }
      onWalk?.call();
    }

    Future<void> accept() async {
      final corners = context.read<CornerService>();
      await showCornerBurst(
        context,
        peerName: theirName,
        peerPhoto: challenge.peerPhoto(uid),
        caption: CornerCopy.burstAccepted,
        kicker: challenge.titleFor(uid),
      );
      if (await corners.accept(challenge.id) && context.mounted) {
        onSettled?.call();
      }
    }

    Future<void> decline() async {
      final ok = await context.read<CornerService>().decline(challenge.id);
      if (ok && context.mounted) onSettled?.call();
    }

    void withdraw() =>
        confirmCornerWithdraw(context, challenge: challenge, myUid: uid);

    final meDone = live || settled ? challenge.iDone(uid) : false;
    final themDone = live || settled ? challenge.theyDone(uid) : false;
    final meLeft = challenge.iLeft(uid);
    final themLeft = challenge.theyLeft(uid);

    /// Dentro do card: rodapé com TextCta. Embaixo: CTAs largos, mesmo
    /// arranjo do Grupo (amarelo, depois os de saída).
    List<Widget> actions({required bool inside}) => [
      if (incoming) ...[
        if (fornalha) ...[
          const SizedBox(height: AppSpace.md),
          // A aposta antes de aceitar: quem recebe sabe o que arrisca.
          Text(
            context.l10n.cornerFornalhaStakeRule(cornerFornalhaTieSteps),
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: 12,
              height: 1.35,
              weight: FontWeight.w700,
              color: AppRoles.reward,
            ),
          ),
        ],
        const SizedBox(height: AppSpace.lg),
        HoldToConfirmCta(
          label: CornerCopy.holdAccept,
          leading: CinematicGlyph.check,
          onConfirm: acceptBlocked ? null : accept,
        ),
        if (acceptBlocked) ...[
          const SizedBox(height: 6),
          Text(
            fornalha ? CornerCopy.fornalhaBusy : CornerCopy.busyAccept,
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 12, color: a.textSecondary),
          ),
        ],
      ] else if (canWalk) ...[
        SizedBox(height: inside ? AppSpace.lg : AppSpace.md),
        CopperCta(
          label: canPlayFornalha ? CornerCopy.fornalhaPlay : CornerCopy.walk,
          leading: canPlayFornalha ? CinematicGlyph.flame : CinematicGlyph.path,
          trailing: null,
          dense: true,
          onTap: primary,
        ),
      ],
      if (incoming) ...[
        if (inside) ...[
          const SizedBox(height: AppSpace.xs),
          Center(
            child: TextCta(label: CornerCopy.decline, onTap: decline),
          ),
        ] else ...[
          const SizedBox(height: AppSpace.sm),
          GhostCta(
            label: CornerCopy.decline,
            leading: AppGlyphs.close,
            expanded: true,
            onTap: decline,
          ),
        ],
      ] else if (canWithdraw && inside) ...[
        SizedBox(height: hasCta ? AppSpace.xs : AppSpace.md),
        Center(
          child: TextCta(
            label: CornerCopy.withdraw,
            danger: true,
            onTap: withdraw,
          ),
        ),
      ],
    ];

    // Revanche vira selo, não prefixo — sob as espadas, entre os nomes.
    final revengeBadge = SoftBadge(
      text: CornerCopy.revenge,
      glyph: fornalha ? AppGlyphs.fornalha : AppGlyphs.desafio,
      accent: fornalha ? cornerFornalhaEmber : AppRoles.reward,
    );

    // Aba Desafio: sair é botão no pé do card, não solto embaixo.
    final withdrawInCard = actionsBelow && !incoming && canWithdraw;

    final card = GlassCard(
      // Fornalha: o card inteiro arde (borda, brilho e brasas subindo).
      // Cena: o palco de sempre.
      glow: fornalha ? 1.0 : (live ? 0.7 : null),
      tint: fornalha ? cornerFornalhaEmber : null,
      backdrop: fornalha ? const EmberField(color: cornerFornalhaEmber) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (incoming)
            Align(
              alignment: Alignment.centerRight,
              child: UserModerationButton(
                uid: challenge.peerId(uid),
                name: theirName,
                source: UserReportSource.corner,
                onDone: (outcome) {
                  // Convite de quem foi bloqueado some na próxima leitura.
                  if (outcome == ModerationOutcome.blocked && context.mounted) {
                    context.read<CornerService>().refresh();
                  }
                },
              ),
            ),
          CornerPairRow(
            centerBelow: challenge.revenge ? revengeBadge : null,
            myName: myName,
            theirName: theirName,
            myPhoto: backend.userPhotoUrl,
            theirPhoto: challenge.peerPhoto(uid),
            mySeed: backend.uid,
            portrait: progress.settings.portraitStyle,
            incoming: incoming,
            awaitingAccept: incoming || waiting,
            awaitLabel: incoming || waiting ? whisper : null,
            meDone: meDone,
            themDone: themDone,
            meLeft: meLeft,
            themLeft: themLeft,
            showStatus: live || settled,
            open: live,
            meDays: (live || settled) && !fornalha
                ? challenge.myWalkDays(uid, progress.playDates)
                : null,
            themDays: (live || settled) && !fornalha
                ? challenge.daysOf(challenge.peerId(uid)).length
                : null,
          ),
          // Revanche fora do meio só no convite (lá o meio é a ampulheta).
          if (challenge.revenge && (incoming || waiting)) ...[
            const SizedBox(height: AppSpace.md),
            Center(child: revengeBadge),
            const SizedBox(height: AppSpace.sm),
          ] else
            const SizedBox(height: AppSpace.sm),
          Text(
            challenge.baseTitleFor(uid),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.display(size: 24, color: a.text).copyWith(
              shadows: fornalha
                  ? [
                      Shadow(
                        color: cornerFornalhaEmber.withValues(alpha: 0.7),
                        blurRadius: 18,
                      ),
                    ]
                  : null,
            ),
          ),
          if (!(incoming || waiting)) ...[
            const SizedBox(height: 4),
            Text(
              whisper,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.body(
                size: 13,
                height: 1.35,
                color: a.textSecondary,
              ),
            ),
          ],
          if (!settled && !fornalha) ...[
            const SizedBox(height: AppSpace.md),
            _WeekFuse(daysLeft: days, label: when),
          ],
          if (footer != null) ...[const SizedBox(height: AppSpace.xl), footer!],
          if (!actionsBelow) ...actions(inside: true),
          if (withdrawInCard) ...[
            const SizedBox(height: AppSpace.xl),
            GhostCta(
              label: CornerCopy.withdraw,
              leading: AppGlyphs.close,
              danger: true,
              expanded: true,
              onTap: withdraw,
            ),
          ],
        ],
      ),
    );
    if (!actionsBelow) return card;
    final below = actions(inside: false);
    if (below.isEmpty) return card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [card, ...below],
    );
  }
}

/// Vermelho da Fornalha nos cards de desafio (mesma brasa do Esh).
const cornerFornalhaEmber = Color(0xFFFF5A1F);

/// Pavio da semana: um traço por dia, os que restam acesos.
class _WeekFuse extends StatelessWidget {
  final int daysLeft;
  final String label;

  const _WeekFuse({required this.daysLeft, required this.label});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final urgent = daysLeft <= 1;
    final tone = urgent ? AppRoles.risk : a.chrome;
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              for (var i = 0; i < 7; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadii.hair),
                      color: i >= 7 - daysLeft ? tone : a.progressTrack,
                      boxShadow: i >= 7 - daysLeft
                          ? [
                              BoxShadow(
                                color: tone.withValues(alpha: 0.4),
                                blurRadius: 6,
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: AppSpace.md),
        Text(
          label,
          style: AppTypography.label(size: 11, letterSpacing: 0.4, color: tone),
        ),
      ],
    );
  }
}

/// Os dois lado a lado; fio e espadas só depois de aceito.
/// Também no retângulo do Desafio na Home ([DesafioEntry]).
class CornerPairRow extends StatelessWidget {
  final String myName;
  final String theirName;
  final String? myPhoto;
  final String? theirPhoto;
  final String? mySeed;
  final PortraitStyle portrait;
  final bool incoming;
  final bool awaitingAccept;
  final String? awaitLabel;
  final bool meDone;
  final bool themDone;
  final bool meLeft;
  final bool themLeft;
  final bool showStatus;

  /// Desafio valendo: quem ainda não jogou vê "Sua vez" / "Falta jogar".
  /// Fechado: "Não jogou".
  final bool open;

  /// Sob as espadas, entre os dois nomes (ex.: selo de revanche).
  final Widget? centerBelow;

  /// Dias caminhados na semana do desafio — com eles o fio vira 7 traços por
  /// lado, acesos do retrato até a bandeira. Sem eles, o fio de sempre.
  final int? meDays;
  final int? themDays;

  const CornerPairRow({
    super.key,
    required this.myName,
    required this.theirName,
    required this.myPhoto,
    required this.theirPhoto,
    required this.mySeed,
    required this.portrait,
    required this.incoming,
    required this.awaitingAccept,
    this.awaitLabel,
    required this.meDone,
    required this.themDone,
    required this.meLeft,
    required this.themLeft,
    required this.showStatus,
    this.open = true,
    this.centerBelow,
    this.meDays,
    this.themDays,
  });

  @override
  Widget build(BuildContext context) {
    final leftName = incoming ? theirName : myName;
    final rightName = incoming ? myName : theirName;
    final leftPhoto = incoming ? theirPhoto : myPhoto;
    final rightPhoto = incoming ? myPhoto : theirPhoto;
    final leftSeed = incoming ? theirName : mySeed;
    final rightSeed = incoming ? mySeed : theirName;
    final leftDone = incoming ? themDone : meDone;
    final rightDone = incoming ? meDone : themDone;
    final leftLeft = incoming ? themLeft : meLeft;
    final rightLeft = incoming ? meLeft : themLeft;
    final leftDays = incoming ? themDays : meDays;
    final rightDays = incoming ? meDays : themDays;

    // Pendente: quem convidou fica sempre à esquerda do layout; some o
    // fio só do lado de quem ainda não aceitou (direita).
    final pendingEnds = awaitingAccept ? (BondEnd.dashed, BondEnd.gone) : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Walker(
          name: leftName,
          photo: leftPhoto,
          seed: leftSeed,
          portrait: portrait,
          done: leftDone,
          left: leftLeft,
          showStatus: showStatus,
          isMe: !incoming,
          open: open,
        ),
        Expanded(
          child: Column(
            children: [
              SizedBox(
                // Sem convite pendente: 60 = altura do retrato, o marco fica
                // na linha dos olhos.
                height: awaitingAccept ? 96 : AppMetrics.avatarLg * 2,
                child: Stack(
                  alignment: awaitingAccept
                      ? Alignment.topCenter
                      : Alignment.center,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: awaitingAccept ? 16 : 0,
                      bottom: awaitingAccept ? null : 0,
                      height: awaitingAccept ? 14 : null,
                      child: Center(
                        child:
                            pendingEnds == null &&
                                leftDays != null &&
                                rightDays != null
                            ? _RaceThread(
                                left: leftDone ? _raceDays : leftDays,
                                right: rightDone ? _raceDays : rightDays,
                                leftDone: leftDone,
                                rightDone: rightDone,
                              )
                            : pendingEnds != null
                            ? BondThread(
                                state: BondState.idle,
                                left: pendingEnds.$1,
                                right: pendingEnds.$2,
                                color: Appearance.of(context).chrome,
                              )
                            : _ClashBeams(
                                leftLit: leftDone,
                                rightLit: rightDone,
                              ),
                      ),
                    ),
                    if (awaitingAccept)
                      _WaitingMark(label: awaitLabel)
                    else
                      RaceMark(lit: leftDone && rightDone),
                  ],
                ),
              ),
              if (!awaitingAccept && centerBelow != null) ...[
                const SizedBox(height: AppSpace.sm),
                FittedBox(fit: BoxFit.scaleDown, child: centerBelow),
              ],
            ],
          ),
        ),
        _Walker(
          name: rightName,
          photo: rightPhoto,
          seed: rightSeed,
          portrait: portrait,
          done: rightDone,
          left: rightLeft,
          showStatus: showStatus,
          isMe: incoming,
          open: open,
        ),
      ],
    );
  }
}

const _raceDays = 7;

/// No lugar do fio: dois feixes que saem de cada retrato e afinam até as
/// espadas — fracos na pessoa, fortes no choque. Quem já jogou acende o seu.
class _ClashBeams extends StatelessWidget {
  final bool leftLit;
  final bool rightLit;

  const _ClashBeams({required this.leftLit, required this.rightLit});

  @override
  Widget build(BuildContext context) {
    final idle = Appearance.of(context).textFaint;
    return CustomPaint(
      size: const Size(double.infinity, 14),
      painter: _ClashBeamPainter(
        left: leftLit ? AppRoles.success : idle,
        right: rightLit ? AppRoles.success : idle,
        leftLit: leftLit,
        rightLit: rightLit,
      ),
    );
  }
}

class _ClashBeamPainter extends CustomPainter {
  final Color left;
  final Color right;
  final bool leftLit;
  final bool rightLit;

  const _ClashBeamPainter({
    required this.left,
    required this.right,
    required this.leftLit,
    required this.rightLit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    // As espadas (46) ocupam o meio; cada feixe para a 6 da borda delas.
    final reach = (size.width - 46) / 2 - 6;
    if (reach <= 8) return;

    void beam(Color tone, bool lit, bool fromRight) {
      final x0 = fromRight ? size.width : 0.0;
      final x1 = fromRight ? size.width - reach : reach;
      final rect = Rect.fromPoints(Offset(x0, y - 4), Offset(x1, y + 4));
      final shader = LinearGradient(
        begin: fromRight ? Alignment.centerRight : Alignment.centerLeft,
        end: fromRight ? Alignment.centerLeft : Alignment.centerRight,
        colors: [
          tone.withValues(alpha: 0),
          tone.withValues(alpha: lit ? 0.95 : 0.45),
        ],
      ).createShader(rect);
      // Cunha: grossa no choque, ponta fina no retrato.
      final dir = fromRight ? -1.0 : 1.0;
      final h = lit ? 2.2 : 1.4;
      final wedge = Path()
        ..moveTo(x0, y)
        ..lineTo(x1 - dir * 2, y - h)
        ..quadraticBezierTo(x1 + dir * 1.5, y, x1 - dir * 2, y + h)
        ..close();
      if (lit) {
        canvas.drawPath(
          wedge,
          Paint()
            ..shader = shader
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
      }
      canvas.drawPath(wedge, Paint()..shader = shader);
    }

    beam(left, leftLit, false);
    beam(right, rightLit, true);
  }

  @override
  bool shouldRepaint(covariant _ClashBeamPainter old) =>
      old.left != left ||
      old.right != right ||
      old.leftLit != leftLit ||
      old.rightLit != rightLit;
}

/// Fio da corrida: um traço por dia da semana de cada lado, aceso do retrato
/// até a bandeira conforme a pessoa caminhou. Quem chegou acende o lado todo.
class _RaceThread extends StatelessWidget {
  final int left;
  final int right;
  final bool leftDone;
  final bool rightDone;

  const _RaceThread({
    required this.left,
    required this.right,
    required this.leftDone,
    required this.rightDone,
  });

  @override
  Widget build(BuildContext context) {
    return RaceDashes(
      left: left,
      right: right,
      leftTone: leftDone ? AppRoles.success : AppRoles.reward,
      rightTone: rightDone ? AppRoles.success : AppRoles.reward,
    );
  }
}

/// Os 7 traços de cada lado, acesos do retrato para o meio ([left] e
/// [right] = quantos). O meio fica livre para um [RaceMark] de 46.
/// Desafio (corrida da semana) e Companhia (dias de cada um na semana).
class RaceDashes extends StatelessWidget {
  final int left;
  final int right;
  final Color leftTone;
  final Color rightTone;

  const RaceDashes({
    super.key,
    required this.left,
    required this.right,
    required this.leftTone,
    required this.rightTone,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return CustomPaint(
      size: const Size(double.infinity, 14),
      painter: _RacePainter(
        left: left.clamp(0, _raceDays),
        right: right.clamp(0, _raceDays),
        leftTone: leftTone,
        rightTone: rightTone,
        idle: a.textFaint,
      ),
    );
  }
}

class _RacePainter extends CustomPainter {
  final int left;
  final int right;
  final Color leftTone;
  final Color rightTone;
  final Color idle;

  const _RacePainter({
    required this.left,
    required this.right,
    required this.leftTone,
    required this.rightTone,
    required this.idle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    // A bandeira (46) ocupa o meio; cada lado corre até a borda dela.
    final side = (size.width - 46) / 2 - 4;
    if (side <= 0) return;
    const gap = 3.0;
    final dash = (side - gap * (_raceDays - 1)) / _raceDays;
    if (dash <= 0) return;

    final off = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = idle.withValues(alpha: 0.35);

    void run(int lit, Color tone, bool fromRight) {
      final on = Paint()
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = tone;
      final glow = Paint()
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = tone.withValues(alpha: 0.2);
      for (var i = 0; i < _raceDays; i++) {
        final start = i * (dash + gap);
        final a = fromRight ? size.width - start - dash : start;
        final b = a + dash;
        final p1 = Offset(a + 1, y);
        final p2 = Offset(b - 1, y);
        if (i < lit) {
          canvas.drawLine(p1, p2, glow);
          canvas.drawLine(p1, p2, on);
        } else {
          canvas.drawLine(p1, p2, off);
        }
      }
    }

    run(left, leftTone, false);
    run(right, rightTone, true);
  }

  @override
  bool shouldRepaint(covariant _RacePainter old) =>
      old.left != left ||
      old.right != right ||
      old.leftTone != leftTone ||
      old.rightTone != rightTone ||
      old.idle != idle;
}

/// Ampulheta no meio enquanto o convite não foi aceito.
class _WaitingMark extends StatefulWidget {
  final String? label;

  const _WaitingMark({this.label});

  @override
  State<_WaitingMark> createState() => _WaitingMarkState();
}

class _WaitingMarkState extends State<_WaitingMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip;

  @override
  void initState() {
    super.initState();
    _flip = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Com movimento reduzido a ampulheta não gira: sem loop à toa.
    if (MediaQuery.disableAnimationsOf(context)) {
      _flip.stop();
    } else if (!_flip.isAnimating) {
      _flip.repeat();
    }
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final muted = a.textFaint;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final label = widget.label?.trim();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _flip,
          builder: (context, child) {
            final t = _flip.value;
            final turn = reduce
                ? 0.0
                : (t < 0.72
                      ? 0.0
                      : AppMotion.move.transform((t - 0.72) / 0.28));
            return Transform.rotate(angle: turn * math.pi, child: child);
          },
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: a.insetFill,
              border: Border.all(
                color: muted.withValues(alpha: 0.4),
                width: 1.4,
              ),
            ),
            child: Center(
              child: CinematicIcon(
                glyph: CinematicGlyph.hourglass,
                size: AppMetrics.iconMd,
                accent: muted,
                framed: false,
              ),
            ),
          ),
        ),
        if (label != null && label.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(
              size: 11,
              height: 1.25,
              weight: FontWeight.w700,
              color: a.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _Walker extends StatelessWidget {
  final String name;
  final String? photo;
  final String? seed;
  final PortraitStyle portrait;
  final bool done;
  final bool left;
  final bool showStatus;
  final bool isMe;
  final bool open;

  const _Walker({
    required this.name,
    required this.photo,
    required this.seed,
    required this.portrait,
    required this.done,
    required this.left,
    required this.showStatus,
    required this.isMe,
    required this.open,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final first = CornerCopy.firstName(name);
    final myTurn = open && isMe && !done && !left;
    return SizedBox(
      width: 84,
      child: Column(
        children: [
          JuntosHalo(
            size: AppMetrics.avatarLg * 2,
            lit: done,
            color: AppRoles.success,
            child: UserAvatar(
              name: name,
              photoUrl: photo,
              seed: seed,
              radius: AppMetrics.avatarLg,
              style: portrait,
              borderColor: done ? AppRoles.success : null,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            first.isEmpty ? '—' : first,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.label(
              size: 12,
              letterSpacing: 0.3,
              color: a.text,
            ),
          ),
          if (showStatus) ...[
            const SizedBox(height: 3),
            if (myTurn)
              // A única chamada do card: a sua vez, no amarelo da ação.
              _YourTurnChip()
            else
              Text(
                done
                    ? CornerCopy.arrivedMark
                    : left
                    ? CornerCopy.leftMark
                    : open
                    ? CornerCopy.onTheWay
                    : CornerCopy.didNotPlay,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label(
                  size: 10,
                  letterSpacing: 0.3,
                  weight: FontWeight.w700,
                  color: done ? AppRoles.success : a.textFaint,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// "Sua vez" sob o seu retrato: pílula amarela que respira devagar.
class _YourTurnChip extends StatefulWidget {
  @override
  State<_YourTurnChip> createState() => _YourTurnChipState();
}

class _YourTurnChipState extends State<_YourTurnChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _beat.stop();
    } else if (!_beat.isAnimating) {
      _beat.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const tone = AppRoles.reward;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _beat,
        builder: (context, child) {
          final t = AppMotion.move.transform(_beat.value);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              color: tone.withValues(alpha: 0.16 + 0.08 * t),
              border: Border.all(color: tone.withValues(alpha: 0.5 + 0.4 * t)),
              boxShadow: [
                BoxShadow(
                  color: tone.withValues(alpha: 0.12 + 0.2 * t),
                  blurRadius: 10,
                ),
              ],
            ),
            child: child,
          );
        },
        child: Text(
          CornerCopy.yourTurn,
          maxLines: 1,
          style: AppTypography.label(
            size: 10,
            letterSpacing: 0.4,
            weight: FontWeight.w800,
            color: tone,
          ),
        ),
      ),
    );
  }
}

/// Marco no meio do fio — respira sempre; acende inteiro no [litTone]
/// quando os dois chegam. Sem [glyph], as espadas cruzadas do Desafio.
class RaceMark extends StatefulWidget {
  final bool lit;
  final Color litTone;
  final CinematicGlyph? glyph;

  const RaceMark({
    super.key,
    required this.lit,
    this.litTone = AppRoles.success,
    this.glyph,
  });

  @override
  State<RaceMark> createState() => _RaceMarkState();
}

class _RaceMarkState extends State<RaceMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _glow = _pulse.drive(
      Tween<double>(
        begin: 0.4,
        end: 1,
      ).chain(CurveTween(curve: AppMotion.move)),
    );
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final boost = widget.lit ? 1.0 : 0.0;
    final tone = widget.lit ? widget.litTone : a.chrome;
    // Camada própria: a respiração em loop (sombra borrada + ícone) não
    // repinta o card inteiro a cada quadro.
    return RepaintBoundary(
      child: SizedBox(
        width: 46,
        height: 46,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            FadeTransition(
              opacity: _glow,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: tone.withValues(alpha: widget.lit ? 0.8 : 0.45),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: const SizedBox.square(dimension: 46),
              ),
            ),
            AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) {
                final t = AppMotion.move.transform(_pulse.value);
                return Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.lerp(
                      a.insetFill,
                      tone,
                      0.16 + 0.1 * t + 0.2 * boost,
                    ),
                    border: Border.all(
                      color: tone.withValues(alpha: 0.72 + 0.28 * t),
                      width: 1.4,
                    ),
                  ),
                  child: widget.glyph == null
                      ? CustomPaint(
                          painter: _CrossedSwordsPainter(
                            wave: _pulse.value,
                            color: tone,
                          ),
                        )
                      : Center(
                          child: CinematicIcon(
                            glyph: widget.glyph!,
                            size: AppMetrics.iconMd,
                            accent: tone,
                            framed: false,
                          ),
                        ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Duas espadas cruzadas — o duelo no meio do fio. Com [wave] as lâminas
/// se aproximam e afastam um grau, como quem mede o golpe.
class _CrossedSwordsPainter extends CustomPainter {
  final double wave;
  final Color color;

  const _CrossedSwordsPainter({required this.wave, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final len = size.width * 0.56;
    final swing = (wave - 0.5) * 0.06;
    _sword(canvas, c, len, -math.pi / 4 - swing);
    _sword(canvas, c, len, math.pi / 4 + swing);
  }

  /// Uma espada pelo centro [c], girada [angle] a partir da vertical,
  /// ponta para cima.
  void _sword(Canvas canvas, Offset c, double len, double angle) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    final half = len / 2;
    final blade = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    // Lâmina: estreita, ponta afiada.
    final guardY = half * 0.42;
    canvas.drawPath(
      Path()
        ..moveTo(0, -half)
        ..lineTo(1.6, -half + 3.5)
        ..lineTo(1.6, guardY)
        ..lineTo(-1.6, guardY)
        ..lineTo(-1.6, -half + 3.5)
        ..close(),
      blade,
    );
    // Guarda, cabo e pomo.
    canvas.drawLine(Offset(-4.5, guardY), Offset(4.5, guardY), stroke);
    canvas.drawLine(Offset(0, guardY), Offset(0, half - 2), stroke);
    canvas.drawCircle(Offset(0, half - 1), 1.8, blade);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CrossedSwordsPainter old) =>
      old.wave != wave || old.color != color;
}
