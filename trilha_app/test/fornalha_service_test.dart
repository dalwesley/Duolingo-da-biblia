import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/models/exercise.dart';
import 'package:trilha_app/services/progress_service.dart';
import 'package:trilha_app/services/fornalha_service.dart';

void main() {
  test('dia da Fornalha é o de Brasília', () {
    // 02:30 UTC = 23:30 do dia anterior em Brasília.
    expect(
      FornalhaService.dayKey(DateTime.utc(2026, 12, 2, 2, 30)),
      '2026-12-01',
    );
    expect(
      FornalhaService.dayKey(DateTime.utc(2026, 12, 2, 3, 0)),
      '2026-12-02',
    );
  });

  test('doc do servidor vira o dia com as perguntas', () {
    final day = FornalhaDay.fromDoc('2026-12-02', {
      'trail': 'amos-cap',
      'section': 'amc-01',
      'passageRef': 'Amós 1:3–8',
      'passages': [
        {'ref': 'Amós 1:3–8', 'text': 'Assim diz o Senhor'},
      ],
      'players': 3,
      'questions': [
        {
          'id': 'q1',
          'type': 'choice',
          'difficulty': 'semente',
          'question': 'Quem fala?',
          'options': [
            {'id': 'a', 'text': 'O Senhor'},
            {'id': 'b', 'text': 'Amós'},
          ],
          'correctOptionId': 'a',
          'correctAnswer': 'a',
        },
        {'sem': 'id'},
      ],
    });
    expect(day, isNotNull);
    expect(day!.questions.single.id, 'q1');
    expect(day.passages.single.ref, 'Amós 1:3–8');
    expect(day.players, 3);
    expect(FornalhaDay.fromDoc('x', {'questions': []}), isNull);
  });

  test('grade em emoji não entrega a resposta', () {
    final r = FornalhaResult.fromMap({'grid': '11011', 'score': 4})!;
    expect(r.emojiGrid, '🔥🔥⬛🔥🔥');
    expect(r.total, 5);
    expect(r.submitted, isTrue);
  });

  test('Fornalha dá os passos do dia uma vez por dia', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final p = ProgressService();
    final before = p.steps;
    expect(await p.recordFornalhaDay('2026-12-02', 20), 20);
    expect(p.steps, before + 20);
    expect(p.monthlySteps, 20);
    expect(p.weeklyScenes, 0);
    expect(await p.recordFornalhaDay('2026-12-02', 30), 0);
    expect(p.steps, before + 20);
    // Teto: domingo perfeito a 7×.
    expect(await p.recordFornalhaDay('2026-12-06', 9999), 260);
  });

  test('passos do dia iguais ao servidor', () {
    expect(FornalhaWeek.dayStepsOf('101', sunday: false), 20);
    expect(FornalhaWeek.dayStepsOf('1111111', sunday: true, heat: 7), 260);
    expect(FornalhaWeek.dayStepsOf('1111110', sunday: true, heat: 3), 150);
    expect(FornalhaWeek.fireSteps(0, right: true), 20);
    expect(FornalhaWeek.fireSteps(5, right: false), 50);
  });

  test('multiplicador da semana igual ao servidor', () {
    expect(FornalhaWeek.weekdayOf('2026-12-07'), 0);
    expect(FornalhaWeek.weekdayOf('2026-12-13'), 6);
    expect(FornalhaWeek.mondayOf('2026-12-10'), '2026-12-07');
    expect(FornalhaWeek.dayLit('110'), isTrue);
    expect(FornalhaWeek.dayLit('100'), isFalse);
    expect(FornalhaWeek.dayLit('11110'), isTrue);
    FornalhaResult res(String grid) => FornalhaResult(
      score: '1'.allMatches(grid).length,
      grid: grid,
      total: grid.length,
    );
    // Quinta, ainda sem jogar: seg acesa, ter 1 de 3 (não muda), qua faltou.
    final w = FornalhaWeek.from('2026-12-10', [res('111'), res('100'), null]);
    expect(w.days, [true, false, false, null, null, null, null]);
    expect(w.heat, 1);
    // 0 de 3 apaga um; nunca abaixo de 0×.
    expect(FornalhaWeek.heatOf(['111', '000', '000']), 0);
    // Domingo com 4 de 6 acende o 7º (a de fogo não conta).
    final sunday = FornalhaWeek.from('2026-12-13', [
      for (var i = 0; i < 6; i++) res('110'),
      res('1111000'),
    ]);
    expect(sunday.heatBeforeSunday, 6);
    expect(sunday.heat, 7);
  });

  test('domingo vem do doc da Fornalha', () {
    final doc = {
      'trail': 't',
      'section': 's',
      'questions': [
        {'id': 'q1', 'type': 'choice', 'difficulty': 'caminhada'},
      ],
    };
    expect(FornalhaDay.fromDoc('2026-12-13', doc)?.sunday, isFalse);
    expect(
      FornalhaDay.fromDoc('2026-12-13', {...doc, 'sunday': true})?.sunday,
      isTrue,
    );
  });

  test('app novo não lê o gabarito do doc; o feedback usa o do servidor', () {
    final day = FornalhaDay.fromDoc('2026-12-02', {
      'trail': 'amos-cap',
      'section': 'amc-01',
      'questions': [
        {
          'id': 'q1',
          'type': 'choice',
          'difficulty': 'semente',
          'question': 'O que o Senhor diz sobre Damasco?',
          'options': [
            {'id': 'a', 'text': 'Que vai castigar'},
            {'id': 'b', 'text': 'Que vai perdoar'},
            {'id': 'c', 'text': 'Que vai esquecer'},
            {'id': 'd', 'text': 'Que vai partir'},
          ],
          'correctOptionId': 'b',
          'correctAnswer': 'b',
          'feedbackCorrect': 'Isso.',
        },
      ],
    })!;
    final raw = day.rawQuestions['q1']!;
    expect(raw['correctAnswer'], isNull);
    expect(raw['correctOptionId'], '');
    expect(day.questions.single.correctOptionId, '');
    final ex = FornalhaService.exerciseFor(day, day.questions.single);
    expect(ex.type, ExerciseType.choice);
    // Nada acende como certo e nenhuma opção some antes da correção.
    expect(ex.correctAnswer, '');
    expect(ex.options.map((o) => o.id).toSet(), {'a', 'b', 'c', 'd'});
    final keyed = FornalhaService.withKey(
      ex,
      day,
      FornalhaCheck.fromMap({
        'correct': false,
        'expected': 'b',
        'answer': 'a',
        'key': {'correctOptionId': 'b', 'feedbackCorrect': 'Isso.'},
      })!,
    );
    expect(keyed.correctAnswer, 'b');
    expect(keyed.feedbackCorrect, 'Isso.');
    expect(keyed.options.map((o) => o.id), ex.options.map((o) => o.id));
    expect(keyed.revealText, 'Que vai perdoar');
  });
}
