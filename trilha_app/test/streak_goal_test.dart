import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/models/streak_goal.dart';

void main() {
  int now(int streak, {int base = 7}) =>
      StreakGoal.current(base: base, streak: streak);

  test('goal holds until the day it is met', () {
    expect(now(0), 7);
    expect(now(6), 7);
    expect(now(7), 7);
  });

  test('next mark takes over the day after', () {
    expect(now(8), 14);
    expect(now(14), 14);
    expect(now(15), 30);
    expect(now(31), 50);
    expect(now(365), 365);
    expect(now(366), 730);
  });

  test('a broken streak goes back to the chosen goal', () {
    expect(now(0, base: 14), 14);
    expect(now(1, base: 3), 3);
    expect(now(4, base: 3), 7);
    expect(now(31, base: 30), 50);
  });
}
