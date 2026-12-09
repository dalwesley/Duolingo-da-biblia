import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/models/scene_score.dart';

void main() {
  test('total rounds once and never passes the server cap', () {
    // c=1, 3 late, Compreensão: partes arredondadas davam 61; teto 60.
    const s = SceneScore(
      firstTry: 1,
      late: 3,
      lampsLit: 1,
      bonusAsked: true,
      bonusRight: true,
      mode: 'caminhada',
    );
    expect(s.total, 60);
    for (final mode in ['semente', 'caminhada', 'profundezas', null]) {
      for (var t = 1; t <= 10; t++) {
        for (var c = 0; c <= t; c++) {
          final best = SceneScore(
            firstTry: c,
            late: t - c,
            lampsLit: c,
            bonusAsked: true,
            bonusRight: true,
            mode: mode,
          );
          final cap =
              ((10 * c + 5 * t + (c < 1 ? 10 : 10 * c)) *
                      SceneScore.modeMultiplier(mode))
                  .round();
          expect(best.total <= cap, isTrue, reason: '$mode c=$c t=$t');
        }
      }
    }
  });
}
