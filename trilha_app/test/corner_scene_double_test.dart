import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/models/corner_challenge.dart';
import 'package:trilha_app/services/progress_service.dart';

void main() {
  group('cornerArrivalAward', () {
    test('doubles the scene steps while the week still has a double', () {
      expect(cornerArrivalAward(sceneSteps: 150, doubleLeft: true), 150);
    });

    test('never pays less than the fixed bonus', () {
      expect(
        cornerArrivalAward(sceneSteps: 5, doubleLeft: true),
        cornerArrivalBonusSteps,
      );
    });

    test('pays the fixed bonus once the week double is used', () {
      expect(
        cornerArrivalAward(sceneSteps: 200, doubleLeft: false),
        cornerArrivalBonusSteps,
      );
    });
  });

  group('ProgressService corner double', () {
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
    });

    test('one double per week, then the fixed bonus', () async {
      final p = ProgressService();
      final start = p.steps;
      expect(p.cornerDoubleLeft(), isTrue);

      final first = cornerArrivalAward(
        sceneSteps: 120,
        doubleLeft: p.cornerDoubleLeft(),
      );
      await p.claimCornerArrivalBonus('a', amount: first, usesDouble: true);
      expect(p.steps, start + 120);
      expect(p.cornerDoubleLeft(), cornerSceneDoublesPerWeek > 1);

      final second = cornerArrivalAward(
        sceneSteps: 120,
        doubleLeft: p.cornerDoubleLeft(),
      );
      expect(second, cornerArrivalBonusSteps);
      await p.claimCornerArrivalBonus('b', amount: second);
      expect(p.steps, start + 120 + cornerArrivalBonusSteps);
    });

    test('same challenge never pays twice', () async {
      final p = ProgressService();
      expect(
        await p.claimCornerArrivalBonus('a', amount: 100, usesDouble: true),
        isTrue,
      );
      expect(
        await p.claimCornerArrivalBonus('a', amount: 100, usesDouble: true),
        isFalse,
      );
      expect(p.cornerDoubleCount, 1);
    });

    test('a new week resets the double', () {
      final p = ProgressService()
        ..cornerDoubleWeek = '2000-01-03'
        ..cornerDoubleCount = cornerSceneDoublesPerWeek;
      expect(p.cornerDoubleLeft('2000-01-03'), isFalse);
      expect(p.cornerDoubleLeft('2000-01-10'), isTrue);
    });
  });
}
