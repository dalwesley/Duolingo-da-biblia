import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/models/scene_score.dart';

void main() {
  SceneScore s(int first, int late, {bool? bonus, String? mode}) => SceneScore(
    firstTry: first,
    late: late,
    lampsLit: first,
    bonusAsked: bonus != null,
    bonusRight: bonus ?? false,
    mode: mode,
  );

  test('cena de 5 em Observação: 125 perfeita, 20 a menos por erro', () {
    expect(s(5, 0, bonus: true).total, 125);
    expect(s(4, 1, bonus: true).total, 105);
    expect(s(3, 2, bonus: true).total, 85);
    expect(s(2, 3, bonus: true).total, 65);
    expect(s(0, 5, bonus: true).total, 35);
  });

  test('errou a bônus: metade', () {
    expect(s(5, 0, bonus: false).total, 100);
    expect(s(4, 1, bonus: false).total, 85);
    expect(s(0, 5, bonus: false).total, 30);
  });

  test('modo multiplica tudo', () {
    expect(s(5, 0, bonus: true, mode: 'caminhada').total, 188);
    expect(s(5, 0, bonus: true, mode: 'profundezas').total, 250);
    expect(SceneScore.bonusValue(4, 'profundezas'), 80);
  });

  test('Travessia de 8 perfeita: 200', () {
    expect(s(8, 0, bonus: true).total, 200);
  });

  test('meta do dia: tudo, metade, 10%', () {
    expect(SceneScore.goalFactor(2, 2), 1);
    expect(SceneScore.goalFactor(3, 2), 0.5);
    expect(SceneScore.goalFactor(4, 2), 0.5);
    expect(SceneScore.goalFactor(5, 2), 0.1);
    // Meta acima de 5 vale 5.
    expect(SceneScore.goalFactor(6, 9), 0.5);
  });
}
