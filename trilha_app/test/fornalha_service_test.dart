import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  test('Fornalha dá 15 passos por acerto, uma vez por dia', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final p = ProgressService();
    final before = p.steps;
    expect(await p.recordFornalhaDay('2026-12-02', 4), 60);
    expect(p.steps, before + 60);
    expect(p.monthlySteps, 60);
    expect(p.weeklyScenes, 0);
    expect(await p.recordFornalhaDay('2026-12-02', 5), 0);
    expect(p.steps, before + 60);
    expect(await p.recordFornalhaDay('2026-12-03', 5), 75);
    // Domingo: acertos + bônus da temperatura, igual ao servidor.
    expect(await p.recordFornalhaDay('2026-12-06', 6, bonus: 70), 160);
  });

  test('graus da semana iguais ao servidor', () {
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
    // Quinta, ainda sem jogar: seg acesa, ter apagada (1 de 3), qua faltou.
    final w = FornalhaWeek.from('2026-12-10', [res('111'), res('100'), null]);
    expect(w.days, [true, false, false, null, null, null, null]);
    expect(w.heat, 1);
    // Domingo com 5 de 7 acende o 7º.
    final sunday = FornalhaWeek.from('2026-12-13', [
      for (var i = 0; i < 6; i++) res('110'),
      res('1111100'),
    ]);
    expect(sunday.heat, 7);
    expect(sunday.bonus, 70);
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
}
