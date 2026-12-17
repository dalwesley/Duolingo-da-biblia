import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_language.dart';
import '../screens/month_close_screen.dart';
import '../services/month_close_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'cinematic_icon.dart';
import 'profile_section.dart';
import 'ui_primitives.dart';

/// Títulos da Caravana no perfil (o próprio e o dos outros): o que cada
/// fechamento de mês deu. Some quando não há nenhum.
class CaravanTitlesCard extends StatefulWidget {
  final String uid;

  const CaravanTitlesCard({super.key, required this.uid});

  @override
  State<CaravanTitlesCard> createState() => _CaravanTitlesCardState();
}

class _CaravanTitlesCardState extends State<CaravanTitlesCard> {
  List<MonthAward> _awards = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant CaravanTitlesCard old) {
    super.didUpdateWidget(old);
    if (old.uid != widget.uid) _load();
  }

  Future<void> _load() async {
    final list = await MonthCloseService.instance.titlesOf(widget.uid);
    if (mounted) setState(() => _awards = list);
  }

  @override
  Widget build(BuildContext context) {
    if (_awards.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.section),
      child: ProfileSection(
        accent: AppRoles.reward,
        glyph: CinematicGlyph.podium,
        title: context.l10n.profileTitlesHeading,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < _awards.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpace.sm),
              _AwardRow(award: _awards[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _AwardRow extends StatelessWidget {
  final MonthAward award;

  const _AwardRow({required this.award});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final y = int.tryParse(award.month.substring(0, 4)) ?? 2026;
    final m = int.tryParse(award.month.substring(5, 7)) ?? 1;
    final when = DateFormat(
      'MMM yyyy',
      l10n.localeName,
    ).format(DateTime(y, m)).replaceAll('.', '');
    final name = monthAwardName(context, award.type, place: award.place);
    final mode = switch (award.mode) {
      'semente' => l10n.modeSementeLabel,
      'caminhada' => l10n.modeCaminhadaLabel,
      'profundezas' => l10n.modeProfundezasLabel,
      _ => null,
    };
    // Guardião com a Bíblia escondida no perfil: sem número.
    final value = award.hidden
        ? null
        : monthAwardLine(context, award.type, award.value);
    return Row(
      children: [
        CinematicIcon(
          glyph: monthAwardGlyph(award.type),
          size: AppMetrics.iconSm,
          accent: AppRoles.reward,
          framed: false,
        ),
        const SizedBox(width: AppSpace.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mode == null ? name : '$name · $mode',
                style: AppTypography.body(
                  size: 14,
                  weight: FontWeight.w700,
                  color: a.text,
                ),
              ),
              Text(
                value == null ? when : '$when · $value',
                style: AppTypography.body(size: 12, color: a.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
