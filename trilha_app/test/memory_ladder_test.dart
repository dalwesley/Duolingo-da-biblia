import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/data/memory_ladder.dart';
import 'package:trilha_app/data/memory_verses.dart';
import 'package:trilha_app/models/steps_rules.g.dart';
import 'package:trilha_app/services/progress_service.dart';

void main() {
  const verse =
      'Lâmpada para os meus pés é a tua palavra e luz para o meu caminho.';

  group('tokenize', () {
    test('keeps punctuation glued to the word', () {
      final t = MemoryLadder.tokenize(verse);
      expect(t.length, 15);
      expect(t.last.core, 'caminho');
      expect(t.last.trail, '.');
      expect(t.first.lead, '');
    });

    test('quotes, hyphens and dashes', () {
      final t = MemoryLadder.tokenize('“Vinde a mim, dá-lhe — agora!”');
      expect(t.first.lead, '“');
      expect(t.first.core, 'Vinde');
      expect(t[2].core, 'mim');
      expect(t[2].trail, ',');
      expect(t[3].core, 'dá-lhe');
      expect(t[4].isWord, isFalse);
      expect(t.last.core, 'agora');
      expect(t.last.trail, '!”');
    });
  });

  group('hiddenAt', () {
    final t = MemoryLadder.tokenize(verse);

    test('rung 1 hides nothing, rung 4 hides every word', () {
      expect(MemoryLadder.hiddenAt(t, 1), isEmpty);
      expect(MemoryLadder.hiddenAt(t, 4).length, 15);
    });

    test('rung 2 hides a third, heavy words first, in reading order', () {
      final h = MemoryLadder.hiddenAt(t, 2);
      expect(h.length, 5);
      expect([...h]..sort(), h);
      final words = [for (final i in h) t[i].core];
      expect(words, containsAll(['Lâmpada', 'palavra', 'caminho']));
      for (final w in words) {
        expect(MemoryLadder.stopWords.contains(w.toLowerCase()), isFalse);
      }
    });

    test('rung 3 hides more and keeps rung 2 blanks', () {
      final h2 = MemoryLadder.hiddenAt(t, 2);
      final h3 = MemoryLadder.hiddenAt(t, 3);
      expect(h3.length, 10);
      expect(h3, containsAll(h2));
    });

    test('a one-word verse still gets a blank', () {
      final one = MemoryLadder.tokenize('Jesus chorou.');
      expect(MemoryLadder.hiddenAt(one, 2).length, 1);
    });
  });

  group('levels', () {
    test('where the ladder starts', () {
      expect(MemoryLadder.rungsFor(0), [1, 2, 3, 4, 5]);
      expect(MemoryLadder.rungsFor(1), [3, 4]);
      expect(MemoryLadder.rungsFor(2), [3, 4]);
      expect(MemoryLadder.rungsFor(4), [4]);
    });

    test('pass climbs, miss drops, never out of 0..5', () {
      expect(MemoryLadder.nextLevel(0, passed: true), 1);
      expect(MemoryLadder.nextLevel(5, passed: true), 5);
      expect(MemoryLadder.nextLevel(0, passed: false), 0);
      expect(MemoryLadder.nextLevel(3, passed: false), 2);
    });

    test('review spacing', () {
      expect(MemoryLadder.intervalDays(0, 1, passed: true), 1);
      expect(MemoryLadder.intervalDays(1, 2, passed: true), 3);
      expect(MemoryLadder.intervalDays(2, 3, passed: true), 7);
      expect(MemoryLadder.intervalDays(3, 4, passed: true), 14);
      expect(MemoryLadder.intervalDays(4, 5, passed: true), 30);
      expect(MemoryLadder.intervalDays(5, 5, passed: true), 60);
      expect(MemoryLadder.intervalDays(3, 2, passed: false), 1);
    });

    test('error allowance grows with blanks', () {
      expect(MemoryLadder.allowedErrors(10), 1);
      expect(MemoryLadder.allowedErrors(30), 3);
    });
  });

  group('deck and progress', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('first deck: three new verses, no reviews', () {
      final p = ProgressService();
      final plan = MemoryDeckPlan.build(p, today: 100);
      expect(plan.reviews, isEmpty);
      expect(plan.fresh.length, MemoryLadder.maxNew);
      expect(plan.fresh.first, MemoryVerseCatalog.curated.first.id);
    });

    test('old score without date is due now; dated verse waits', () {
      final p = ProgressService()
        ..memoryScores = {
          'sl119_105': 3,
          'jo3_16': 2,
          'due:jo3_16': MemoryLadder.today() + 5,
        };
      final today = MemoryLadder.today();
      expect(p.isMemoryDue('sl119_105', today: today), isTrue);
      expect(p.isMemoryDue('jo3_16', today: today), isFalse);
      expect(p.isMemoryDue('jo3_16', today: today + 5), isTrue);
      final plan = MemoryDeckPlan.build(p, today: today);
      expect(plan.reviews, ['sl119_105']);
      expect(plan.fresh, isNot(contains('jo3_16')));
      expect(MemoryDeckPlan.dueCount(p, today: today), 1);
    });

    test('recordMemoryLadder sets level, due date and keeps firm', () async {
      final p = ProgressService()..memoryScores = {'fp4_13': 4};
      final today = MemoryLadder.today();
      expect((await p.recordMemoryLadder('fp4_13', passed: true)).level, 5);
      expect(p.memoryDueDay('fp4_13'), today + 30);
      expect(p.memoryMastered, contains('fp4_13'));
      expect((await p.recordMemoryLadder('fp4_13', passed: false)).level, 4);
      expect(p.memoryDueDay('fp4_13'), today + 1);
      // Firme fica guardado (medalhas e retrospectiva).
      expect(p.memoryMastered, contains('fp4_13'));
    });
  });

  group('steps', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    int memoryEntries(ProgressService p) => p.sceneLog.keys
        .where((k) => k.startsWith(ProgressService.memoryLogPrefix))
        .length;

    test(
      'each verse pays by kind, logs for the ranking, holds the streak',
      () async {
        final p = ProgressService()..memoryScores = {'fp4_13': 4, 'jo3_16': 2};
        final before = p.steps;

        final fresh = await p.recordMemoryLadder('sl119_105', passed: true);
        expect(fresh.steps, StepsRules.memoryPerNewPass);
        final firm = await p.recordMemoryLadder('fp4_13', passed: true);
        expect(
          firm.steps,
          StepsRules.memoryPerReviewPass + StepsRules.memoryFirmBonus,
        );
        final slip = await p.recordMemoryLadder('jo3_16', passed: false);
        expect(slip.steps, StepsRules.memoryPerReviewTry);

        expect(p.steps - before, fresh.steps + firm.steps + slip.steps);
        expect(memoryEntries(p), 3);
        final firmEntry = p.sceneLog.values.firstWhere((e) => e['m'] == 1);
        expect(firmEntry['s'], firm.steps);
        // Memorizar não é cena: nada de cena do dia nem de ritmo.
        expect(p.scenesToday, 0);
        // Segura a sequência, mas não é dia caminhado (decisão 2026-12-23:
        // nada de Companhia, Cordão nem grupo).
        expect(p.streak, 1);
        expect(p.walkedToday, isFalse);
        expect(p.isStreakAtRisk, isFalse);
        expect(p.playDates, isEmpty);
        expect(p.playedOnDate(DateTime.now()), isTrue);
        expect(p.lastWalkedDate, isNull);
      },
    );

    test('stops paying at the daily cap and the verse cap', () async {
      final p = ProgressService();
      var paid = 0;
      for (var i = 0; i < StepsRules.memoryVersesPerDay + 4; i++) {
        paid += (await p.recordMemoryLadder('bm:jo:1:$i', passed: true)).steps;
      }
      expect(paid, StepsRules.memoryPaidPerDay);
      expect(p.memoryStepsLeftToday, 0);
      expect(
        memoryEntries(p),
        lessThanOrEqualTo(StepsRules.memoryVersesPerDay),
      );
    });

    test('memory and review keys carry the time, not a per-device counter', () async {
      final p = ProgressService();
      await p.recordMemoryLadder('jo3_16', passed: true);
      await p.recordMemoryLadder('sl23_1', passed: true);
      final keys = p.sceneLog.keys
          .where((k) => k.startsWith(ProgressService.memoryLogPrefix))
          .toList();
      expect(keys.toSet().length, 2);
      for (final k in keys) {
        expect(int.tryParse(k.split(':').last), greaterThan(1000000000000));
      }
    });

    test('memoryScores merge keeps the newest pass of each verse', () {
      // Escorregou no aparelho A (mais novo); B ainda tem o nível 4.
      final a = {'v': 3, 'due:v': 101, 'at:v': 2000};
      final b = {'v': 4, 'due:v': 114, 'at:v': 1000, 'w': 2, 'due:w': 105};
      final merged = ProgressService.mergeMemoryScores(b, a);
      expect(merged['v'], 3);
      expect(merged['due:v'], 101);
      expect(merged['at:v'], 2000);
      // Verso sem hora nos dois: o maior, como antes.
      expect(
        ProgressService.mergeMemoryScores({'w': 2, 'due:w': 105}, {'w': 3})['w'],
        3,
      );
      expect(merged['w'], 2);
    });

    test('a held day turns walked with a Fornalha, streak counted once', () async {
      final p = ProgressService();
      await p.recordMemoryLadder('jo3_16', passed: true);
      expect(p.walkedToday, isFalse);
      await p.markFornalhaPlayed();
      final today = DateTime.now().toIso8601String().substring(0, 10);
      expect(p.walkedToday, isTrue);
      expect(p.playDates, [today]);
      expect(p.lastWalkedDate, today);
      expect(p.streak, 1);
    });
  });
}
