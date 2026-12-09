import 'package:flutter/material.dart';

import '../models/walk_companion.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/companion_cord.dart';
import '../widgets/immersive_background.dart';
import '../widgets/profile_section.dart';
import '../widgets/top_bar.dart';
import '../widgets/ui_primitives.dart';

/// Laboratório: o cordão da Companhia em cada estado e tamanho, com dados
/// de mentira e relógio fixo (meio-dia, ou 21h no "desfiando"). Só em build
/// de desenvolvimento; textos fixos em português de propósito.
class CordLabScreen extends StatelessWidget {
  const CordLabScreen({super.key});

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static WalkCompanion _fake({
    required int days,
    required DateTime? lastShared,
    bool me = false,
    bool them = false,
    String? repairMonth,
  }) => WalkCompanion(
    code: 'LAB001',
    displayName: 'Ana Souza',
    sharedDays: days,
    lastSharedDate: lastShared == null ? null : _ymd(lastShared),
    iWalkedToday: me,
    theyWalkedToday: them,
    awaitingPartner: false,
    isHost: true,
    cordRepairMonth: repairMonth,
  );

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final t = DateTime.now();
    final noon = DateTime(t.year, t.month, t.day, 12);
    final night = DateTime(t.year, t.month, t.day, 21);
    DateTime ago(int n) => DateTime(t.year, t.month, t.day - n);
    final month = CompanionCord.monthKey(noon);

    final cases = <(String, WalkCompanion, DateTime)>[
      ('Começo: nenhum dia juntos', _fake(days: 0, lastShared: null), noon),
      (
        'Dia 3, firme (os dois fizeram)',
        _fake(days: 3, lastShared: ago(0), me: true, them: true),
        noon,
      ),
      (
        'Dia 5, falta você',
        _fake(days: 5, lastShared: ago(1), them: true),
        noon,
      ),
      (
        'Dia 5, falta a Ana',
        _fake(days: 5, lastShared: ago(1), me: true),
        noon,
      ),
      ('Dia 6, falta os dois', _fake(days: 6, lastShared: ago(1)), noon),
      ('Dia 6, desfiando (21h)', _fake(days: 6, lastShared: ago(1)), night),
      (
        'Arrebentou ontem, dá para reatar',
        _fake(days: 12, lastShared: ago(2)),
        noon,
      ),
      (
        'Arrebentou (reatar do mês já usado)',
        _fake(days: 12, lastShared: ago(2), repairMonth: month),
        noon,
      ),
      (
        'Dia 7, segunda fibra',
        _fake(days: 7, lastShared: ago(0), me: true, them: true),
        noon,
      ),
      (
        'Dia 21, quatro fibras',
        _fake(days: 21, lastShared: ago(0), me: true, them: true),
        noon,
      ),
      (
        'Dia 30, cordão de ouro',
        _fake(days: 30, lastShared: ago(0), me: true, them: true),
        noon,
      ),
      (
        'Dia 100, cordão que brilha',
        _fake(days: 100, lastShared: ago(0), me: true, them: true),
        noon,
      ),
      (
        'Dia 100, falta a Ana (sem brilho)',
        _fake(days: 100, lastShared: ago(1), me: true),
        noon,
      ),
    ];

    final payouts = <(String, CordPayout)>[
      ('Pagamento dia 3', const CordPayout(days: 3, day: 5, milestone: 0)),
      (
        'Pagamento dia 7 (marco)',
        const CordPayout(days: 7, day: 5, milestone: 30),
      ),
      (
        'Pagamento dia 30 (marco)',
        const CordPayout(days: 30, day: 5, milestone: 100),
      ),
      (
        'Pagamento dia 31 (bônus do 2º mês)',
        const CordPayout(days: 31, day: 5, milestone: 20),
      ),
      (
        'Pagamento dia 100 (marco)',
        const CordPayout(days: 100, day: 5, milestone: 300),
      ),
      (
        'Pagamento dia 365 (marco)',
        const CordPayout(days: 365, day: 5, milestone: 1000),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ImmersiveBackground(
        frameChild: false,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.screen,
                ),
                child: TopBar(
                  title: 'Cordão da Companhia',
                  subtitle: 'Prévia com dados de mentira',
                  onBack: () => Navigator.pop(context),
                  leadingGlyph: CinematicGlyph.chain,
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.screen,
                    AppSpace.md,
                    AppSpace.screen,
                    AppSpace.xl,
                  ),
                  children: [
                    Text(
                      'Avisos de passos (toque para ver o toast):',
                      style: AppTypography.body(
                        size: 13,
                        color: a.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                    for (final (label, payout) in payouts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.sm),
                        child: GhostCta(
                          label: label,
                          expanded: true,
                          onTap: () => showAppToastFor(
                            context,
                            message: cordPayoutMessage(context, payout),
                            glyph: CinematicGlyph.people,
                          ),
                        ),
                      ),
                    for (final (label, companion, clock) in cases) ...[
                      const SizedBox(height: AppSpace.lg),
                      SectionLabel(label),
                      const SizedBox(height: AppSpace.sm),
                      ProfilePanel(
                        accent: companion.cordState(clock) == CordState.firm
                            ? AppRoles.success
                            : AppRoles.presence,
                        padding: AppMetrics.cardPadding,
                        child: CompanionCordBlock(
                          companion: companion,
                          now: clock,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
