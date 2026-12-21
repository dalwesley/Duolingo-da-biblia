import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/services/progress_service.dart';

void main() {
  group('fornalhaDayPayable', () {
    test('after the last paid day always pays', () {
      expect(ProgressService.fornalhaDayPayable('2026-12-21', null, []), isTrue);
      expect(
        ProgressService.fornalhaDayPayable('2026-12-21', '2026-12-20', ['2026-12-20']),
        isTrue,
      );
    });

    test('a day already paid never pays again', () {
      expect(
        ProgressService.fornalhaDayPayable('2026-12-20', '2026-12-21', ['2026-12-20', '2026-12-21']),
        isFalse,
      );
    });

    test('late arrival inside the tracked window pays once', () {
      expect(
        ProgressService.fornalhaDayPayable('2026-12-20', '2026-12-21', ['2026-12-19', '2026-12-21']),
        isTrue,
      );
    });

    test('before the list existed (or older than it): old rule, no pay', () {
      expect(ProgressService.fornalhaDayPayable('2026-12-20', '2026-12-21', []), isFalse);
      expect(
        ProgressService.fornalhaDayPayable('2026-12-20', '2026-12-21', ['2026-12-21']),
        isFalse,
      );
    });
  });

  group('keepsReadDay', () {
    test('re-read on day 1 keeps the previous month date', () {
      expect(ProgressService.keepsReadDay('2026-12-15', '2027-01-01'), isTrue);
    });

    test('from day 2, or same month, or older months, the date moves', () {
      expect(ProgressService.keepsReadDay('2026-12-15', '2027-01-02'), isFalse);
      expect(ProgressService.keepsReadDay('2027-01-01', '2027-01-01'), isFalse);
      expect(ProgressService.keepsReadDay('2026-10-15', '2026-12-01'), isFalse);
      expect(ProgressService.keepsReadDay(null, '2027-01-01'), isFalse);
    });
  });

  group('markFornalhaPlayed', () {
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
    });

    test('marks today walked before the steps arrive; steps still pay once', () async {
      final p = ProgressService();
      final start = p.steps;
      await p.markFornalhaPlayed();
      expect(p.lastPlayedDate, isNotNull);
      expect(p.streak, 1);
      expect(p.steps, start);
      // Marcar de novo no mesmo dia não soma.
      await p.markFornalhaPlayed();
      expect(p.streak, 1);
      // A entrega subiu: os passos entram, a sequência continua 1.
      final paid = await p.recordFornalhaDay('2026-12-21', 30);
      expect(paid, 30);
      expect(p.streak, 1);
      expect(await p.recordFornalhaDay('2026-12-21', 30), 0);
    });
  });
}
