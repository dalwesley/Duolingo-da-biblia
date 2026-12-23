import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_language.dart';
import '../models/pilgrim_medal_catalog.dart';
import '../services/backend_service.dart';
import '../services/invite_link_service.dart';
import '../services/referral_rewards_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'cinematic_icon.dart';
import 'juntos_stage.dart';
import 'profile_section.dart';
import 'ui_primitives.dart';
import 'user_avatar.dart';

/// "Quem você trouxe": contas novas que entraram pelo convite desta pessoa
/// (functions/referral.js), a caminho da medalha Convite (1 · 10 · 100), e
/// o lembrete de que assinatura de quem chegou vale 1 mês de Peregrino+.
/// Só no próprio perfil: a lista é do dono (rules).
class BroughtPeopleCard extends StatefulWidget {
  const BroughtPeopleCard({super.key});

  @override
  State<BroughtPeopleCard> createState() => _BroughtPeopleCardState();
}

class _BroughtPeopleCardState extends State<BroughtPeopleCard> {
  static const _preview = 5;
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    final uid = context.read<BackendService>().uid;
    final svc = ReferralRewardsService.instance;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await svc.refresh(uid);
      await svc.loadPeople(uid);
    });
  }

  Future<void> _share() async {
    final l10n = context.l10n;
    final uid = context.read<BackendService>().uid;
    final link = uid == null
        ? null
        : await InviteLinkService.instance.myLink(uid);
    if (!mounted) return;
    // Sem o link pessoal, quem instalar não conta como trazido: melhor
    // avisar e tentar de novo do que mandar o link da loja.
    if (link == null) {
      unawaited(showAppToastFor(context, message: l10n.offlineNoInternet));
      return;
    }
    await SharePlus.instance.share(
      ShareParams(
        text: l10n.juntosCaravanShareText(link),
        subject: l10n.juntosCaravanShareSubject,
      ),
    );
  }

  /// Próximo degrau da medalha Convite, ou null se já tem todos.
  static int? _nextTarget(int count) {
    for (final t in PilgrimMedalCatalog.inviteTargets) {
      if (count < t) return t;
    }
    return null;
  }

  /// Nome da medalha Convite do degrau [target] (Porta aberta, Casa cheia,
  /// Pescador de gente).
  String _medalName(int target) {
    final l10n = context.l10n;
    final i = PilgrimMedalCatalog.inviteTargets.indexOf(target);
    return switch (i) {
      0 => l10n.medalInvite1Title,
      1 => l10n.medalInvite10Title,
      _ => l10n.medalInvite100Title,
    };
  }

  String _via(String via) {
    final l10n = context.l10n;
    return switch (via) {
      'companhia' => l10n.broughtViaCompanion,
      'grupo' => l10n.broughtViaGroup,
      'passe' => l10n.broughtViaGift,
      _ => l10n.broughtViaLink,
    };
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: ReferralRewardsService.instance,
      builder: (context, _) {
        final svc = ReferralRewardsService.instance;
        final people = svc.people ?? const <BroughtPerson>[];
        // O resumo e a lista podem divergir por instantes: vale o maior.
        final count = svc.broughtCount > people.length
            ? svc.broughtCount
            : people.length;
        final next = _nextTarget(count);
        final shown = _showAll ? people : people.take(_preview).toList();

        final empty = count == 0;

        return ProfileSection(
          accent: AppRoles.navTogether,
          glyph: CinematicGlyph.people,
          title: l10n.broughtTitle,
          // Vazio: o convite fala no corpo, sem legenda que corta.
          caption: empty ? null : l10n.broughtCount(count),
          lit: empty,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (empty) ...[
                Text(
                  l10n.broughtPitchTitle,
                  style: AppTypography.title(size: 17, color: a.text),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  l10n.broughtPitch,
                  style: AppTypography.body(size: 14, color: a.textSecondary),
                ),
                const SizedBox(height: AppSpace.md),
                // Recompensas sempre à vista: a medalha da primeira pessoa
                // e o mês de Plus por quem assinar (qualquer convite).
                StageSteps(
                  steps: [
                    (
                      CinematicGlyph.door,
                      _medalName(next ?? 1),
                      AppRoles.navTogether,
                    ),
                    (
                      CinematicGlyph.gift,
                      l10n.broughtTilePlusTitle,
                      AppRoles.reward,
                    ),
                  ],
                  details: [
                    l10n.broughtTileMedalDetail(next ?? 1),
                    l10n.broughtTilePlusDetail,
                  ],
                ),
              ] else ...[
                if (next != null) ...[
                  Text(
                    l10n.broughtNextMedal(count, next, _medalName(next)),
                    style: AppTypography.body(size: 13, color: a.textSecondary),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  AppProgressBar(
                    value: count / next,
                    color: AppRoles.navTogether,
                  ),
                  const SizedBox(height: AppSpace.md),
                ],
                for (final p in shown) _PersonRow(person: p, via: _via(p.via)),
                if (!_showAll && people.length > _preview)
                  TextCta(
                    label: l10n.broughtSeeAll(people.length),
                    onTap: () => setState(() => _showAll = true),
                  ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  l10n.referralInviteLine,
                  style: AppTypography.body(size: 13, color: AppRoles.reward),
                ),
              ],
              if (svc.earnedTotal > 0) ...[
                const SizedBox(height: AppSpace.xs),
                Text(
                  l10n.broughtMonthsEarned(svc.earnedTotal),
                  style: AppTypography.body(size: 13, color: a.textSecondary),
                ),
              ],
              const SizedBox(height: AppSpace.md),
              CopperCta(
                label: l10n.broughtInvite,
                leading: CinematicGlyph.share,
                expanded: true,
                onTap: _share,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PersonRow extends StatelessWidget {
  final BroughtPerson person;
  final String via;

  const _PersonRow({required this.person, required this.via});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final name = person.name.isEmpty ? l10n.pilgrimFallbackName : person.name;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Row(
        children: [
          UserAvatar(name: name, seed: person.uid, radius: 16),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title(size: 14, color: a.text),
                ),
                Text(
                  via,
                  style: AppTypography.body(size: 12, color: a.textSecondary),
                ),
              ],
            ),
          ),
          if (person.plus)
            SoftBadge(
              text: l10n.broughtPlusBadge,
              accent: AppRoles.reward,
              solid: true,
            ),
        ],
      ),
    );
  }
}
