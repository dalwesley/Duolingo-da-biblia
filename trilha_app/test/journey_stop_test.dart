import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/models/journey_stop.dart';

void main() {
  group('JourneyStop', () {
    test('thresholds grow 100 more per stop', () {
      expect(JourneyStop.threshold(1), 0);
      expect(JourneyStop.threshold(2), 150);
      expect(JourneyStop.threshold(3), 400);
      expect(JourneyStop.threshold(4), 750);
      expect(JourneyStop.threshold(5), 1200);
    });

    test('forSteps picks the last stop reached', () {
      expect(JourneyStop.forSteps(0).number, 1);
      expect(JourneyStop.forSteps(149).number, 1);
      expect(JourneyStop.forSteps(150).number, 2);
      expect(JourneyStop.forSteps(399).number, 2);
      expect(JourneyStop.forSteps(400).number, 3);
      expect(JourneyStop.forSteps(-10).number, 1);
    });

    test('progress and remaining to the next stop', () {
      final s = JourneyStop.forSteps(275);
      expect(s.from, 150);
      expect(s.to, 400);
      expect(s.remaining(275), 125);
      expect(s.progress(275), closeTo(0.5, 1e-9));
    });

    test('past the last place keeps counting on the last place', () {
      final s = JourneyStop.byNumber(JourneyStop.placeCount + 3);
      expect(s.beyondEnd, isTrue);
      expect(s.placeIndex, JourneyStop.placeCount - 1);
      expect(s.label, contains('${JourneyStop.placeCount + 3}'));
      expect(JourneyStop.byNumber(JourneyStop.placeCount).beyondEnd, isFalse);
    });

    test('every place has a name and a line', () {
      for (var n = 1; n <= JourneyStop.placeCount; n++) {
        final s = JourneyStop.byNumber(n);
        expect(s.name, isNotEmpty);
        expect(s.line, isNotEmpty);
      }
    });
  });
}
