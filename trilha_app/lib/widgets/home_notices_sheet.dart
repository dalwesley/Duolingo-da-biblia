import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../models/corner_challenge.dart';
import '../services/backend_service.dart';
import '../services/companion_service.dart';
import '../services/corner_service.dart';
import '../services/fornalha_service.dart';
import '../services/recognition_service.dart';
import '../services/remote_config_service.dart';
import '../services/room_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/content_filter.dart';
import '../utils/guest_gate.dart';
import 'act_feel.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'cloud_mascot.dart';
import 'fornalha_sheet.dart';
import 'ui_primitives.dart';

/// O que a folha do sino pode trazer. O laboratório manda os exemplos
/// do dia; o que já existe na conta (desafio, convite, Fornalha) entra
/// no lugar do exemplo.
enum HomeNoticeKind {
  desafio,
  grupo,
  fornalha,
  companhia,
  reconhecimento,
  advento,
}

class HomeNotice {
  final HomeNoticeKind kind;
  final CinematicGlyph glyph;
  final Color accent;
  final String title;
  final String? body;
  final VoidCallback onOpen;

  const HomeNotice({
    required this.kind,
    required this.glyph,
    required this.accent,
    required this.title,
    required this.body,
    required this.onOpen,
  });
}

/// Junta o que pede atenção agora. Chamar no `build`: usa `context.watch`.
class HomeNotices {
  HomeNotices._();

  static List<HomeNotice> collect(
    BuildContext context, {
    required List<HomeNotice> lab,
    VoidCallback? onOpenDesafio,
    VoidCallback? onOpenLeague,
  }) {
    final l10n = context.l10n;
    final rc = context.watch<RemoteConfigService>();
    final backend = context.watch<BackendService>();
    final uid = backend.uid ?? '';
    final live = <HomeNoticeKind, List<HomeNotice>>{};

    void put(HomeNotice notice) {
      live.putIfAbsent(notice.kind, () => []).add(notice);
    }

    final challenge = context.watch<CornerService>().homeCard;
    if (rc.challengeEnabled && uid.isNotEmpty && challenge != null) {
      final them = challenge.peerName(uid);
      final first = CornerCopy.firstName(them);
      final incoming =
          challenge.status == CornerStatus.pending &&
          challenge.iAmOpponent(uid);
      put(
        HomeNotice(
          kind: HomeNoticeKind.desafio,
          glyph: CinematicGlyph.sword,
          accent: AppRoles.duel,
          title: l10n.cornerChallengeWith(first.isEmpty ? them : first),
          body: incoming
              ? CornerCopy.incomingFrom(them)
              : challenge.subline(uid),
          onOpen: () => onOpenDesafio?.call(),
        ),
      );
    }

    final rooms = context.watch<RoomService>();
    if (rooms.groupsOpen(rc.groupsEnabled)) {
      for (final invite in rooms.incoming) {
        final from = CornerCopy.firstName(invite.fromName);
        put(
          HomeNotice(
            kind: HomeNoticeKind.grupo,
            glyph: CinematicGlyph.people,
            accent: AppColors.cedar,
            title: invite.roomName,
            body: l10n.groupInviteBody(
              from.isEmpty ? invite.fromName : from,
              invite.kind.label,
            ),
            onOpen: () => onOpenLeague?.call(),
          ),
        );
      }
    }

    if (rc.fornalhaEnabled && backend.isActive && !GuestGate.isGuest(context)) {
      final done = FornalhaService.instance.knownResult(
        FornalhaService.dayKey(),
        backend.uid,
      );
      if (done == null) {
        put(
          HomeNotice(
            kind: HomeNoticeKind.fornalha,
            glyph: CinematicGlyph.flame,
            accent: AppColors.ember,
            title: l10n.fornalhaCardTitle,
            body: l10n.fornalhaCardBody,
            onOpen: () =>
                showFornalhaSheet(context, onChallenge: onOpenDesafio),
          ),
        );
      } else {
        // Já feita hoje: o exemplo do laboratório não repete a Fornalha.
        live.putIfAbsent(HomeNoticeKind.fornalha, () => []);
      }
    }

    final companions = context.watch<CompanionService>();
    if (rc.companionEnabled) {
      for (final invite in companions.incomingInvites) {
        final from = CornerCopy.firstName(invite.fromName);
        put(
          HomeNotice(
            kind: HomeNoticeKind.companhia,
            glyph: CinematicGlyph.heart,
            accent: AppRoles.presence,
            title: l10n.companionInviteLabel,
            body: l10n.companionInviteBody(
              from.isEmpty ? invite.fromName : from,
            ),
            onOpen: () => onOpenLeague?.call(),
          ),
        );
      }
      final nudge = companions.incomingNudge;
      if (nudge != null) {
        final rawName = nudge.incomingNudgeFromName?.trim();
        final from = CornerCopy.firstName(
          (rawName == null || rawName.isEmpty) ? nudge.displayName : rawName,
        );
        final rawMessage = nudge.incomingNudgeMessage?.trim();
        final message =
            rawMessage != null &&
                rawMessage.isNotEmpty &&
                ContentFilter.isAllowed(rawMessage)
            ? rawMessage
            : null;
        final who = from.isEmpty ? nudge.displayName : from;
        put(
          HomeNotice(
            kind: HomeNoticeKind.companhia,
            glyph: CinematicGlyph.bell,
            accent: AppColors.clay,
            title: l10n.juntosWavedAtYou(who),
            body: message,
            onOpen: () => onOpenLeague?.call(),
          ),
        );
      }
    }

    final recognitions = context.watch<RecognitionService>().incoming;
    for (final item in recognitions.take(4)) {
      put(
        HomeNotice(
          kind: HomeNoticeKind.reconhecimento,
          glyph: CinematicGlyph.heart,
          accent: AppRoles.reward,
          title: item.headline,
          body: item.subjectLabel,
          onOpen: () => onOpenLeague?.call(),
        ),
      );
    }

    const order = [
      HomeNoticeKind.desafio,
      HomeNoticeKind.grupo,
      HomeNoticeKind.fornalha,
      HomeNoticeKind.companhia,
      HomeNoticeKind.reconhecimento,
      HomeNoticeKind.advento,
    ];
    final out = <HomeNotice>[];
    for (final kind in order) {
      final found = live[kind];
      if (found != null) {
        out.addAll(found);
        continue;
      }
      for (final notice in lab) {
        if (notice.kind == kind) out.add(notice);
      }
    }
    return out;
  }
}

Future<void> showHomeNoticesSheet(
  BuildContext context,
  List<HomeNotice> items,
) {
  return showAppSheet<void>(
    context,
    builder: (sheet) => _HomeNoticesSheet(items: items),
  );
}

class _HomeNoticesSheet extends StatelessWidget {
  final List<HomeNotice> items;

  const _HomeNoticesSheet({required this.items});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final empty = items.isEmpty;
    return AppSheetPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetHeader(
            title: 'Notificações',
            subtitle: empty
                ? 'Quando chegar um desafio, um convite ou a Fornalha, aparece aqui.'
                : null,
            face: empty ? CloudFace.triste : CloudFace.feliz,
          ),
          if (!empty) ...[
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.5,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: items.length,
                separatorBuilder: (_, _) => const ListDivider(indent: 52),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _NoticeRow(
                    item: item,
                    onTap: () {
                      ActHaptics.tap();
                      final open = item.onOpen;
                      Navigator.of(context).pop();
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => open(),
                      );
                    },
                  );
                },
              ),
            ),
          ] else
            const SizedBox(height: 4),
          if (!empty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                items.length == 1 ? '1 por agora' : '${items.length} por agora',
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  size: 12,
                  weight: FontWeight.w600,
                  color: a.textFaint,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NoticeRow extends StatelessWidget {
  final HomeNotice item;
  final VoidCallback onTap;

  const _NoticeRow({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Semantics(
      button: true,
      label: item.body == null ? item.title : '${item.title}. ${item.body}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                CinematicIcon(
                  glyph: item.glyph,
                  size: 36,
                  accent: item.accent,
                  radius: null,
                  glowing: false,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.title(size: 15, color: a.text),
                      ),
                      if (item.body case final body?) ...[
                        const SizedBox(height: 2),
                        Text(
                          body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body(
                            size: 13,
                            height: 1.3,
                            color: a.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                CinematicIcon(
                  glyph: CinematicGlyph.chevron,
                  size: AppMetrics.iconSm,
                  accent: a.textFaint,
                  framed: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
