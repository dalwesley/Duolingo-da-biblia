import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/services/month_close_service.dart';

void main() {
  test('monthToShow: o mês anterior, do dia 2 ao 15', () {
    expect(MonthCloseService.monthToShow(DateTime(2027, 1, 1)), isNull);
    expect(MonthCloseService.monthToShow(DateTime(2027, 1, 2)), '2026-12');
    expect(MonthCloseService.monthToShow(DateTime(2027, 1, 15)), '2026-12');
    expect(MonthCloseService.monthToShow(DateTime(2027, 1, 16)), isNull);
    expect(MonthCloseService.monthToShow(DateTime(2027, 3, 5)), '2027-02');
  });

  test('MonthClose lê pódio, títulos, empate e dupla', () {
    final close = MonthClose.fromMap('2026-12', {
      'walkers': 17,
      'podium': {
        'all': [
          {'uid': 'a', 'name': 'Ana', 'steps': 900, 'place': 1},
          {'uid': 'b', 'name': 'Bia', 'steps': 500, 'place': 2},
        ],
      },
      'titles': {
        'constante': {
          'value': 15,
          'winners': [
            {'uid': 'a', 'name': 'Ana'},
            {'uid': 'c', 'name': 'Caio'},
          ],
        },
        'guardiao': {
          'value': 72,
          'winners': [
            {'uid': 'd', 'name': 'Dani', 'book': '2rs', 'hidden': true},
          ],
        },
        'companheiro': {
          'value': 10,
          'pairs': [
            {
              'members': [
                {'uid': 'b', 'name': 'Bia'},
                {'uid': 'e', 'name': 'Edu'},
              ],
            },
          ],
        },
        'desconhecido': {'value': 1, 'winners': []},
      },
    });
    expect(close.walkers, 17);
    expect(close.podiums.single.key, 'all');
    expect(close.placeOf('b'), 2);
    expect(close.placeOf('z'), 0);
    expect(close.titles.keys, {
      MonthAwardType.constante,
      MonthAwardType.guardiao,
      MonthAwardType.companheiro,
    });
    expect(close.titlesOf('a').map((t) => t.type), [MonthAwardType.constante]);
    expect(close.titlesOf('e').map((t) => t.type), [
      MonthAwardType.companheiro,
    ]);
    expect(
      close.titles[MonthAwardType.guardiao]!.winners.single.hidden,
      isTrue,
    );
    expect(close.isEmpty, isFalse);
  });

  test('pódio por modo: só os modos com gente, na ordem dos modos', () {
    final close = MonthClose.fromMap('2027-01', {
      'podium': {
        'profundezas': [
          {'uid': 'a', 'steps': 800, 'place': 1},
        ],
        'caminhada': [],
        'semente': [
          {'uid': 'b', 'steps': 300, 'place': 1},
        ],
      },
    });
    expect(close.podiums.map((e) => e.key), ['semente', 'profundezas']);
    expect(MonthClose.fromMap('2027-01', const {}).isEmpty, isTrue);
  });

  test('MonthAward lê a entrada do perfil e ignora lixo', () {
    final a = MonthAward.fromMap({
      'm': '2026-12',
      't': 'podium',
      'v': 900,
      'place': 1,
      'mode': 'profundezas',
    })!;
    expect(
      [a.month, a.type, a.value, a.place, a.mode],
      ['2026-12', MonthAwardType.podium, 900, 1, 'profundezas'],
    );
    expect(MonthAward.fromMap({'m': '2026-12', 't': 'nada'}), isNull);
    expect(MonthAward.fromMap('x'), isNull);
  });

  test(
    'MonthJourney: lê a meta e as cenas por dia; fechamento antigo vem vazio',
    () {
      final c = MonthClose.fromMap('2026-12', {
        'walkers': 17,
        'journey': {
          'scenes': 346,
          'goal': 290,
          'goalDay': 11,
          'daily': [61, 44, 'x', 7],
        },
      });
      expect(c.journey.scenes, 346);
      expect(c.journey.goal, 290);
      expect(c.journey.goalMet, isTrue);
      expect(c.journey.daily, [61, 44, 0, 7]);
      final old = MonthClose.fromMap('2026-11', {'walkers': 3});
      expect(old.journey.isEmpty, isTrue);
      expect(old.journey.goalMet, isFalse);
    },
  );
}
