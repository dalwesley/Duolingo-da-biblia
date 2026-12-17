import '../l10n/l10n_global.dart';

/// Baús de marco na jornada (25 / 50 / 75 / 100%).
class TrailMilestone {
  final int percent;
  final int stepsReward;
  final String title;
  final String subtitle;

  const TrailMilestone({
    required this.percent,
    required this.stepsReward,
    required this.title,
    required this.subtitle,
  });

  String chestId(String trailSlug) => '$trailSlug:$percent';

  static List<TrailMilestone> get all => [
    TrailMilestone(
      percent: 25,
      stepsReward: 40,
      title: L10n.current.questMilestone25Title,
      subtitle: L10n.current.questMilestone25Subtitle,
    ),
    TrailMilestone(
      percent: 50,
      stepsReward: 70,
      title: L10n.current.questMilestone50Title,
      subtitle: L10n.current.questMilestone50Subtitle,
    ),
    TrailMilestone(
      percent: 75,
      stepsReward: 100,
      title: L10n.current.questMilestone75Title,
      subtitle: L10n.current.questMilestone75Subtitle,
    ),
    TrailMilestone(
      percent: 100,
      stepsReward: 150,
      title: L10n.current.questMilestone100Title,
      subtitle: L10n.current.questMilestone100Subtitle,
    ),
  ];
}
