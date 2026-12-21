import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/l10n/app_language.dart';
import 'package:trilha_app/services/progress_service.dart';
import 'package:trilha_app/theme/app_theme.dart';
import 'package:trilha_app/widgets/streak_repair_banner.dart';

void main() {
  testWidgets('celebration repair is a quiet row, not a second gold CTA', (
    tester,
  ) async {
    final progress = ProgressService();
    progress.streakRepairPending = true;
    progress.brokenStreak = 4;
    progress.lastPlayedDate = DateTime.now().toIso8601String().substring(0, 10);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: progress,
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.dark,
          home: const Scaffold(body: StreakRepairCelebrationCard()),
        ),
      ),
    );

    expect(find.text('4 dias ainda podem voltar'), findsOneWidget);
    expect(find.text('Continue com 5 · 1× neste mês'), findsOneWidget);
    expect(find.text('Recuperar'), findsOneWidget);
    expect(find.text('REPARAR SEQUÊNCIA'), findsNothing);
    expect(find.text('Recomeçar do 1'), findsNothing);
  });

  test(
    'repair works before or after today\'s scene and expires after a gap',
    () async {
      SharedPreferences.setMockInitialValues({});
      String key(int daysAgo) => DateTime.now()
          .subtract(Duration(days: daysAgo))
          .toIso8601String()
          .substring(0, 10);

      final progress = ProgressService()
        ..streakRepairPending = true
        ..brokenStreak = 6
        ..streak = 1
        ..lastPlayedDate = key(1);

      expect(progress.showStreakRepairOffer, isTrue);
      expect(progress.streakRepairRestored, 7);
      expect(await progress.claimStreakRepair(), isTrue);
      expect(progress.streak, 7);
      expect(
        progress.wasRepairedOnDate(
          DateTime.now().subtract(const Duration(days: 2)),
        ),
        isTrue,
      );
      expect(progress.showStreakRepairOffer, isFalse);

      // Jogou depois do recomeço sem reparar: a oferta segue e soma os dias.
      final kept = ProgressService()
        ..streakRepairPending = true
        ..brokenStreak = 6
        ..streak = 2
        ..lastPlayedDate = key(0);
      expect(kept.showStreakRepairOffer, isTrue);
      expect(kept.streakRepairRestored, 8);
      expect(
        kept.streakRepairMissedDay!.day,
        DateTime.now().subtract(const Duration(days: 2)).day,
      );
      kept.streak = ProgressService.streakRepairWindowDays + 1;
      expect(kept.showStreakRepairOffer, isFalse);

      final stale = ProgressService()
        ..streakRepairPending = true
        ..brokenStreak = 6
        ..streak = 1
        ..lastPlayedDate = key(2);
      expect(stale.showStreakRepairOffer, isFalse);
      expect(await stale.claimStreakRepair(), isFalse);
    },
  );

  test('streakNow: quem sumiu vê 0; gravada fica para o reparo', () {
    String key(int daysAgo) => DateTime.now()
        .subtract(Duration(days: daysAgo))
        .toIso8601String()
        .substring(0, 10);
    final p = ProgressService()
      ..streak = 12
      ..lastPlayedDate = key(5);
    expect(p.streakNow, 0);
    expect(p.streak, 12);
    p.lastPlayedDate = key(1);
    expect(p.streakNow, 12);
    p.lastPlayedDate = key(0);
    expect(p.streakNow, 12);
  });

  test('dia coberto pelo gelo e nova falta: sem reparo, recomeça', () async {
    SharedPreferences.setMockInitialValues({});
    String key(int daysAgo) => DateTime.now()
        .subtract(Duration(days: daysAgo))
        .toIso8601String()
        .substring(0, 10);
    final p = ProgressService()
      ..streak = 8
      ..lastPlayedDate = key(2)
      ..frozenDates = [key(2)]
      ..streakFreezeAvailable = false
      ..streakRepairAvailable = true;
    await p.completeMission('gen-01', 50, mode: 'semente');
    expect(p.streak, 1);
    expect(p.showStreakRepairOffer, isFalse);
  });

  test('freezeWillCover só promete o gelo quando ele age', () {
    String key(int daysAgo) => DateTime.now()
        .subtract(Duration(days: daysAgo))
        .toIso8601String()
        .substring(0, 10);
    final p = ProgressService()
      ..streak = 1
      ..lastPlayedDate = key(1)
      ..streakFreezeAvailable = true;
    expect(p.freezeWillCover, isFalse); // sequência de 1 dia
    p.streak = 5;
    expect(p.freezeWillCover, isTrue);
    p
      ..frozenDates = [key(1)]
      ..playDates = [key(2)];
    expect(p.freezeWillCover, isFalse); // último dia já foi gelo
    expect(p.lastWalkedDate, key(2));
  });

  test('dia jogado em outro aparelho sai do gelo no merge', () async {
    SharedPreferences.setMockInitialValues({});
    String key(int daysAgo) => DateTime.now()
        .subtract(Duration(days: daysAgo))
        .toIso8601String()
        .substring(0, 10);
    final other = ProgressService()
      ..streak = 6
      ..lastPlayedDate = key(1)
      ..playDates = [key(2), key(1)];
    final stale = ProgressService()
      ..streak = 5
      ..lastPlayedDate = key(1)
      ..playDates = [key(2)]
      ..frozenDates = [key(1)];
    await stale.applyFromCloud(other.toCloudMap());
    expect(stale.frozenDates, isNot(contains(key(1))));
    expect(stale.playedOnDate(DateTime.now().subtract(const Duration(days: 1))), isTrue);
  });
}
