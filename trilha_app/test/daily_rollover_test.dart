import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/services/progress_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('cena de outro dia não libera o baú de hoje', () {
    final p = ProgressService()..lastMissionCompletedDate = '2000-01-01';
    expect(p.dailyChestAvailable, isFalse);
  });

  test('cena nova de hoje libera o baú do dia', () async {
    final p = ProgressService();
    await p.completeMission('gen-test-01', 40, correct: 3, total: 3);
    expect(p.dailyChestAvailable, isTrue);
  });

  test('cena nova não paga passos de tarefa (tarefas removidas)', () async {
    final p = ProgressService();
    final awarded = await p.completeMission(
      'gen-test-01',
      40,
      correct: 3,
      total: 3,
    );
    // Primeira cena nova do dia: entra o prêmio de constância.
    expect(p.steps, awarded + p.lastConstancyPrize);
    expect(p.lastConstancyPrize, 10);
  });

  test('rolloverIfNeeded vira a semana parada de ontem', () async {
    final p = ProgressService();
    await p.load();
    await Future<void>.delayed(Duration.zero);
    p
      ..weeklyWeek = '2000-01-03'
      ..weeklySteps = 50;
    var notified = 0;
    p.addListener(() => notified++);
    await p.rolloverIfNeeded();
    await Future<void>.delayed(Duration.zero);
    expect(p.weeklyWeek, isNot('2000-01-03'));
    expect(p.weeklySteps, 0);
    expect(p.lastWeekSteps, 50);
    expect(notified, greaterThan(0));

    notified = 0;
    await p.rolloverIfNeeded();
    await Future<void>.delayed(Duration.zero);
    expect(notified, 0, reason: 'nada virou: não salva nem notifica');
  });
}
