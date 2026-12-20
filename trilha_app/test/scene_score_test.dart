import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/models/scene_score.dart';

void main() {
  SceneScore s(int first, int late, {Object? bonus, String? mode}) =>
      SceneScore(
        firstTry: first,
        late: late,
        lampsLit: first,
        bonus: switch (bonus) {
          true => BonusResult.right,
          false => BonusResult.wrong,
          BonusResult b => b,
          _ => null,
        },
        mode: mode,
      );

  test('cena de 5 em Observação: 125 perfeita, 20 a menos por erro', () {
    expect(s(5, 0, bonus: true).total, 125);
    expect(s(4, 1, bonus: true).total, 105);
    expect(s(3, 2, bonus: true).total, 85);
    expect(s(2, 3, bonus: true).total, 65);
    expect(s(0, 5, bonus: true).total, 35);
  });

  test('errou a bônus (2+ lacunas): nada', () {
    expect(s(5, 0, bonus: false).total, 75);
    expect(s(4, 1, bonus: false).total, 65);
    expect(s(0, 5, bonus: false).total, 25);
  });

  test('bônus com um erro: metade', () {
    expect(s(5, 0, bonus: BonusResult.almost).total, 100);
    expect(s(4, 1, bonus: BonusResult.almost).total, 85);
    expect(s(0, 5, bonus: BonusResult.almost).total, 30);
    expect(SceneScore.bonusHalfValue(4, 'profundezas'), 40);
  });

  test('resultado da bônus pelas lacunas erradas', () {
    BonusResult r(int misses, int blanks) =>
        BonusResult.of(misses: misses, blanks: blanks);
    expect(r(0, 3), BonusResult.right);
    expect(r(1, 3), BonusResult.almost);
    expect(r(2, 3), BonusResult.wrong);
    expect(r(3, 3), BonusResult.wrong);
    expect(r(1, 2), BonusResult.almost);
    expect(r(1, 1), BonusResult.wrong);
  });

  test('modo multiplica tudo', () {
    expect(s(5, 0, bonus: true, mode: 'caminhada').total, 188);
    expect(s(5, 0, bonus: true, mode: 'profundezas').total, 250);
    expect(SceneScore.bonusValue(4, 'profundezas'), 80);
  });

  test('Travessia de 8 perfeita: 200', () {
    expect(s(8, 0, bonus: true).total, 200);
  });

  test('ritmo: mediana dos dias de jogo, entre 2 e 3', () {
    expect(SceneScore.rhythmOf([]), 2);
    expect(SceneScore.rhythmOf([1, 1, 2, 1, 1]), 2);
    expect(SceneScore.rhythmOf([2, 3, 2, 2, 8]), 2);
    expect(SceneScore.rhythmOf([3, 4, 3, 5, 3]), 3);
    expect(SceneScore.rhythmOf([10, 12]), 3);
  });

  test('prêmio de constância: 10 × dias seguidos, sem teto', () {
    expect(SceneScore.constancyPrize(0), 0);
    expect(SceneScore.constancyPrize(1), 10);
    expect(SceneScore.constancyPrize(31), 310);
  });
}
