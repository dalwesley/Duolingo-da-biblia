import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/services/progress_service.dart';

/// Cena feita fora da própria trilha (Caminhada, grupo) conta só onde foi
/// feita: não entra nas cenas da trilha de origem nem a abre.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('cena do grupo fica emprestada, fora da trilha', () async {
    final p = ProgressService();
    await p.completeMission('fp-02', 100, mode: 'semente', outsideTrail: true);
    expect(p.completedMissions, isNot(contains('fp-02')));
    expect(p.borrowedMissions, contains('fp-02'));
    expect(p.isMissionCompleted('fp-02'), isFalse);
    expect(p.scenePlayed('fp-02'), isTrue);
    expect(p.playedMissions, contains('fp-02'));
    expect(p.sceneDoneSince('fp-02', '2000-01-01'), isTrue);
  });

  test('refazer por fora é refeita; na trilha conta como nova', () async {
    final p = ProgressService();
    final first = await p.completeMission(
      'fp-02',
      100,
      mode: 'semente',
      outsideTrail: true,
    );
    expect(first, 100);
    final again = await p.completeMission(
      'fp-02',
      100,
      mode: 'semente',
      outsideTrail: true,
    );
    expect(again, lessThan(100));
    expect(p.completedMissions, isNot(contains('fp-02')));

    // Na própria trilha: entra nas cenas, sai do empréstimo e não paga
    // a cena duas vezes (já paga pelo grupo).
    final inTrail = await p.completeMission('fp-02', 100, mode: 'semente');
    expect(inTrail, lessThan(100));
    expect(p.completedMissions, contains('fp-02'));
    expect(p.borrowedMissions, isNot(contains('fp-02')));
  });

  test(
    'dia da Caminhada paga pela chave do dia; a trilha paga a cena',
    () async {
      final p = ProgressService();
      const day = 'advento-2026:d17';
      final walk = await p.completeMission(
        'fp-02',
        100,
        mode: 'semente',
        seasonDay: day,
        outsideTrail: true,
      );
      expect(walk, 100);
      expect(p.sceneLog.containsKey('$day@semente'), isTrue);
      expect(p.sceneLog.containsKey('fp-02@semente'), isFalse);
      expect(p.completedMissions, isNot(contains('fp-02')));

      final inTrail = await p.completeMission('fp-02', 100, mode: 'semente');
      expect(inTrail, 100);
      expect(p.completedMissions, contains('fp-02'));
    },
  );

  test(
    'cena ligada fica emprestada e não paga de novo na trilha dela',
    () async {
      final p = ProgressService();
      await p.completeMission(
        'promessa-04',
        100,
        mode: 'semente',
        alsoComplete: const ['gen12-04'],
      );
      expect(p.completedMissions, contains('promessa-04'));
      expect(p.completedMissions, isNot(contains('gen12-04')));
      expect(p.borrowedMissions, contains('gen12-04'));

      final later = await p.completeMission('gen12-04', 100, mode: 'semente');
      expect(later, lessThan(100));
      expect(p.completedMissions, contains('gen12-04'));
      expect(p.borrowedMissions, isNot(contains('gen12-04')));
    },
  );

  test('nuvem com a cena nas duas listas: o empréstimo vale', () async {
    final p = ProgressService();
    await p.applyFromCloud({
      'version': 2,
      'completedMissions': ['gen-01', 'gen12-04'],
      'borrowedMissions': ['gen12-04'],
    });
    expect(p.completedMissions, ['gen-01']);
    expect(p.borrowedMissions, ['gen12-04']);
  });

  test('migração: dia do Advento feito antes da regra sai da trilha', () async {
    final p = ProgressService();
    // Advento 2026 começa em 29/11: dia 17 = 15/12 (fp-02-humildade).
    p.seasonWalkDays = {
      'advento-2026': ['2026-12-15'],
    };
    p.completedMissions = ['gen-01-criador', 'fp-02-humildade'];
    p.missionCompletedOn = {
      'gen-01-criador': '2026-11-02',
      'fp-02-humildade': '2026-12-15',
    };
    await p.applyFromCloud({'version': 2});
    expect(p.completedMissions, ['gen-01-criador']);
    expect(p.borrowedMissions, ['fp-02-humildade']);

    // Uma vez por aparelho: jogada depois na trilha, fica na trilha.
    await p.completeMission('fp-02-humildade', 100, mode: 'semente');
    await p.applyFromCloud({'version': 2});
    expect(p.completedMissions, contains('fp-02-humildade'));
  });

  test('migração: grava o espelho local antes de marcar como feita', () async {
    final p = ProgressService()..bindCacheUid('u1');
    p.seasonWalkDays = {
      'advento-2026': ['2026-12-15'],
    };
    p.completedMissions = ['fp-02-humildade'];
    p.missionCompletedOn = {'fp-02-humildade': '2026-12-15'};
    await p.applyFromCloud({'version': 2});
    final cache = await p.readLocalCache(forUid: 'u1');
    expect(cache?['borrowedMissions'], ['fp-02-humildade']);
    expect(cache?['completedMissions'], isEmpty);
  });

  test('migração: trilha escolhida antes do dia fica como está', () async {
    final p = ProgressService();
    p.seasonWalkDays = {
      'advento-2026': ['2026-12-15'],
    };
    p.completedMissions = ['fp-02-humildade'];
    p.missionCompletedOn = {'fp-02-humildade': '2026-12-15'};
    p.trailChosenAt = {'filipenses': '2026-12-01T10:00:00.000'};
    await p.applyFromCloud({'version': 2});
    expect(p.completedMissions, ['fp-02-humildade']);
    expect(p.borrowedMissions, isEmpty);
  });

  test('outro aparelho com a cena ainda emprestada não a tira da trilha', () async {
    // Aparelho B: fez fp-02 pelo grupo e guardou a nuvem nesse estado.
    final b = ProgressService();
    await b.completeMission('fp-02', 100, mode: 'semente', outsideTrail: true);
    final oldCloud = b.toCloudMap();

    // Aparelho A: mesma conta, depois jogou fp-02 na própria trilha.
    final a = ProgressService();
    await a.applyFromCloud(oldCloud);
    await a.completeMission('fp-02', 100, mode: 'semente');
    expect(a.completedMissions, contains('fp-02'));

    // B recebe a nuvem de A; A recebe de volta a de B (ainda velha).
    await b.applyFromCloud(a.toCloudMap());
    await a.applyFromCloud(oldCloud);
    for (final p in [a, b]) {
      expect(p.completedMissions, contains('fp-02'));
      expect(p.borrowedMissions, isNot(contains('fp-02')));
    }
  });
}
