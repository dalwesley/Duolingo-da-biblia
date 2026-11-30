import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/models/difficulty.dart';
import 'package:trilha_app/services/progress_service.dart';

/// Oferta de Compreensão: 40+ respostas em Observação com 90%+ de acerto
/// de primeira liberam Compreensão na entrada de uma trilha nova.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  ProgressService withObservation(int correct, int total) {
    final p = ProgressService();
    // Dividido em dois gestos: a soma vale para todos.
    final half = total ~/ 2;
    final halfOk = correct ~/ 2;
    p.answerTotal = {
      'semente.tap': half,
      'semente.choice': total - half,
      'caminhada.tap': 50,
    };
    p.answerCorrect = {
      'semente.tap': halfOk,
      'semente.choice': correct - halfOk,
      'caminhada.tap': 50,
    };
    return p;
  }

  const trail = 'genesis-1-11';

  test('soma só as respostas de Observação', () {
    final p = withObservation(36, 40);
    expect(p.observationAnswers, (correct: 36, total: 40));
  });

  test('menos de 40 respostas não libera, mesmo com 100%', () {
    final p = withObservation(39, 39);
    expect(p.observationMastered, isFalse);
    expect(
      p.isDifficultyUnlocked(trail, TrailDifficulty.caminhada),
      isFalse,
    );
  });

  test('abaixo de 90% não libera', () {
    final p = withObservation(35, 40);
    expect(p.observationMastered, isFalse);
    expect(p.isPlacementOffer(trail), isFalse);
  });

  test('40 respostas com 90% liberam Compreensão em trilha nova', () {
    final p = withObservation(36, 40);
    expect(p.observationMastered, isTrue);
    expect(p.isPlacementOffer(trail), isTrue);
    expect(p.isDifficultyUnlocked(trail, TrailDifficulty.caminhada), isTrue);
    // Interpretação continua pedindo Compreensão concluída.
    expect(
      p.isDifficultyUnlocked(trail, TrailDifficulty.profundezas),
      isFalse,
    );
  });

  test('não libera no meio de uma trilha já em Observação', () async {
    final p = withObservation(40, 40);
    await p.setTrailDifficulty(trail, TrailDifficulty.semente.id);
    expect(p.isPlacementOffer(trail), isFalse);
    expect(
      p.isDifficultyUnlocked(trail, TrailDifficulty.caminhada),
      isFalse,
    );
  });

  test('aceitar grava Compreensão, que segue liberada', () async {
    final p = withObservation(40, 40);
    await p.setTrailDifficulty(trail, TrailDifficulty.caminhada.id);
    expect(p.storedDifficultyForTrail(trail), TrailDifficulty.caminhada.id);
    expect(p.isPlacementOffer(trail), isFalse);
    // Mesmo se o acerto cair depois, o modo gravado não fica bloqueado.
    p.answerTotal = {'semente.tap': 100};
    p.answerCorrect = {'semente.tap': 10};
    expect(p.isDifficultyUnlocked(trail, TrailDifficulty.caminhada), isTrue);
    // Observação não conta como concluída.
    expect(p.hasClearedMode(trail, TrailDifficulty.semente.id), isFalse);
  });

  test('sem domínio, Compreensão só com Observação concluída', () {
    final p = withObservation(10, 20);
    p.clearedTrailModes = {
      trail: [TrailDifficulty.semente.id],
    };
    expect(p.isDifficultyUnlocked(trail, TrailDifficulty.caminhada), isTrue);
    expect(p.isPlacementOffer(trail), isFalse);
  });
}
