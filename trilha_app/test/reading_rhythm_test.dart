import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/data/guided_reading_plans.dart';
import 'package:trilha_app/data/reading_motives.dart';
import 'package:trilha_app/models/bible_reading_plan.dart';
import 'package:trilha_app/utils/reading_rhythm.dart';

void main() {
  // Quinta-feira, 10 de dezembro de 2026.
  final now = DateTime(2026, 12, 10, 21);

  group('ReadingRhythm', () {
    test('week runs Monday to Sunday and counts read days', () {
      final r = ReadingRhythm({'2026-12-07', '2026-12-09', '2026-12-10'});
      expect(r.week(now), [true, false, true, true, false, false, false]);
      expect(r.daysThisWeek(now), 3);
    });

    test('goal weeks in a row: unfinished current week does not break', () {
      final r = ReadingRhythm({
        // Semana de 30/11: 4 dias. Semana de 23/11: 4 dias.
        '2026-11-30', '2026-12-01', '2026-12-02', '2026-12-03',
        '2026-11-23', '2026-11-24', '2026-11-25', '2026-11-26',
        // Semana atual: só 1.
        '2026-12-07',
      });
      expect(r.goalWeeksInARow(now), 2);
    });

    test('best run finds the longest streak', () {
      final r = ReadingRhythm({
        '2026-11-01',
        '2026-11-02',
        '2026-11-03',
        '2026-11-10',
        '2026-11-11',
      });
      expect(r.bestRun(), 3);
      expect(const ReadingRhythm({}).bestRun(), 0);
    });

    test('days this month', () {
      final r = ReadingRhythm({'2026-12-01', '2026-12-09', '2026-11-30'});
      expect(r.daysThisMonth(now), 2);
    });

    test('pace counts only since the plan started', () {
      // Plano começou há 7 dias e leu 7: ritmo cheio, não 7/28.
      final days = {
        for (var i = 0; i < 7; i++)
          ReadingRhythm.ymd(DateTime(2026, 12, 4 + i)),
      };
      final pace = ReadingRhythm(
        days,
      ).perWeek(now, since: DateTime(2026, 12, 4));
      expect(pace, closeTo(7, 0.01));
    });

    test('finish date follows the pace', () {
      expect(
        ReadingRhythm.finishDate(now, remainingDays: 8, perWeek: 4),
        DateTime(2026, 12, 24),
      );
      expect(
        ReadingRhythm.finishDate(now, remainingDays: 8, perWeek: 0),
        isNull,
      );
    });

    test('heatmap marks future days as null', () {
      final grid = const ReadingRhythm({}).heatmap(now, weeks: 2);
      expect(grid.length, 2);
      expect(grid.last[3], false); // quinta (hoje)
      expect(grid.last[4], isNull); // sexta
    });
  });

  group('BibleReadingPlan', () {
    test('motive, why and history survive a round trip', () {
      const plan = BibleReadingPlan(
        active: true,
        order: BibleReadingOrder.canonical,
        minutesPerDay: 15,
        cursor: 3,
        lastCompletedDay: '2026-12-10',
        completedDays: 3,
        startedAt: '2026-12-08',
        guidedId: 'paz-7',
        motive: 'paz',
        why: 'para dormir melhor',
        history: ['2026-12-08', '2026-12-09', '2026-12-10'],
      );
      final back = BibleReadingPlan.fromMap(plan.toMap());
      expect(back.motive, 'paz');
      expect(back.why, 'para dormir melhor');
      expect(back.history, plan.history);
    });

    test('old saved plan without the new fields still reads', () {
      final back = BibleReadingPlan.fromMap({
        'v': BibleReadingPlan.schema,
        'active': true,
        'order': 'canonical',
        'cursor': 0,
        'startedAt': '2026-12-01',
      });
      expect(back.active, isTrue);
      expect(back.motive, isNull);
      expect(back.history, isEmpty);
    });
  });

  group('catalog', () {
    test('every plan has a motive and every motive a plan', () {
      for (final p in GuidedReadingPlan.all) {
        expect(p.motives, isNotEmpty, reason: p.id);
        for (final m in p.motives) {
          expect(ReadingMotive.byId(m), isNotNull, reason: '${p.id}: $m');
        }
      }
      for (final m in ReadingMotive.all) {
        final any =
            m.fits(null) || GuidedReadingPlan.all.any((p) => m.fits(p.id));
        expect(any, isTrue, reason: m.id);
      }
    });

    test('thematic plans have one chapter per day for their length', () {
      // Capítulos por livro no cânon protestante.
      const counts = [
        50, 40, 27, 36, 34, 24, 21, 4, 31, 24, 22, 25, 29, 36, 10, 13, 10, //
        42, 150, 31, 12, 8, 66, 52, 5, 48, 12, 14, 3, 9, 1, 4, 7, 3, 3, 3, //
        2, 14, 4, 28, 16, 24, 21, 28, 16, 16, 13, 6, 6, 4, 4, 5, 3, 6, 4, //
        3, 1, 13, 5, 5, 3, 5, 1, 1, 1, 22,
      ];
      expect(counts.length, 66);
      for (final p in GuidedReadingPlan.all) {
        final days = p.build(counts);
        expect(days.length, p.days, reason: p.id);
        expect(days.every((d) => d.isNotEmpty), isTrue, reason: p.id);
      }
      final year = GuidedReadingPlan.byId('biblia-365')!.build(counts);
      expect(year.fold<int>(0, (n, d) => n + d.length), 1189);
    });
  });
}
