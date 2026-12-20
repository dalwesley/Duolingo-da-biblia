import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/models/caravan_pilgrim_profile.dart';
import 'package:trilha_app/models/pilgrim_medals.dart';
import 'package:trilha_app/models/season_walk.dart';
import 'package:trilha_app/models/trail.dart';
import 'package:trilha_app/services/progress_service.dart';
import 'package:trilha_app/widgets/season_walk_together.dart';

Trail _trail(List<Mission> missions) => Trail(
  slug: 'mateus',
  title: 'Mateus',
  description: '',
  icon: '📖',
  order: 1,
  comingSoon: false,
  color: '#2F5D4A',
  modules: [TrailModule(title: 'Mod', icon: '🌍', missions: missions)],
);

Mission _mission(String slug, String type) => Mission(
  slug: slug,
  title: slug,
  intro: '',
  type: type,
  questions: const [],
);

Set<String> _rareIds(CaravanPilgrimProfile profile, List<Trail> catalog) => {
  for (final vault in PilgrimMedals.evaluateVaults(
    profile: profile,
    catalog: catalog,
  ))
    for (final s in vault.rareMedals)
      if (s.unlocked) s.def.id,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Ranking: cena paga uma vez por modo', () {
    test('trocar de modo e voltar não paga de novo no mês', () async {
      final p = ProgressService();
      await p.completeMission('cena-1', 50, mode: 'semente');
      // A primeira cena do dia traz o prêmio de constância junto (no
      // ranking só de 2027-01-01, como o servidor).
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final prize = ProgressService.dayRulesFrom.compareTo(today) <= 0
          ? p.lastConstancyPrize
          : 0;
      expect(p.currentMonthSteps, 50 + prize);

      // Troca de modo zera a trilha: a cena volta a ser "nova".
      p.completedMissions = [];
      await p.completeMission('cena-1', 75, mode: 'caminhada');
      expect(p.currentMonthSteps, 125 + prize, reason: 'modo novo conta');

      p.completedMissions = [];
      final journeyBefore = p.steps;
      await p.completeMission('cena-1', 50, mode: 'semente');
      expect(
        p.currentMonthSteps,
        125 + prize,
        reason: 'modo já pago não conta',
      );
      // Modo já pago rende como refeita (35%) e não conta cena do dia.
      expect(p.steps - journeyBefore, 18, reason: 'paga como refeita');
      expect(p.completedMissions, contains('cena-1'));
      expect(p.currentWeekScenes, 2);
    });
  });

  group('Cenas do dia (decisão 2026-12-18)', () {
    test('toda cena nova vale cheio, sem limite no dia', () async {
      final p = ProgressService();
      final paid = [
        for (var i = 1; i <= 8; i++)
          await p.completeMission('r-$i', 100, mode: 'semente'),
      ];
      expect(paid, List.filled(8, 100));
      expect(p.scenesToday, 8);
    });

    test('prêmio de constância na primeira cena nova do dia', () async {
      final p = ProgressService();
      await p.completeMission('c-1', 100, mode: 'semente');
      expect(p.lastConstancyPrize, 10);
      expect(p.lastConstancyRun, 1);
      await p.completeMission('c-2', 100, mode: 'semente');
      expect(p.lastConstancyPrize, 0);
    });

    test('ritmo: 2 sem histórico, aprende dos dias de jogo', () async {
      final p = ProgressService();
      expect(p.rhythm, 2);
      String daysAgo(int n) => ProgressService.addCivilDays(
        DateTime.now(),
        -n,
      ).toIso8601String().substring(0, 10);
      p.sceneLog = {
        for (var d = 1; d <= 3; d++)
          for (var i = 0; i < 4; i++) 'h$d-$i@semente': {'d': daysAgo(d)},
      };
      expect(p.rhythm, 3); // mediana 4, teto 3
      await p.completeMission('t-1', 100, mode: 'semente');
      await p.completeMission('t-2', 100, mode: 'semente');
      expect(p.daySceneDone, isTrue);
      expect(p.rhythmReached, isFalse);
      await p.completeMission('t-3', 100, mode: 'semente');
      expect(p.rhythmReached, isTrue);
    });

    test(
      'dia da Caminhada vale como cena nova uma vez, mesmo já feita',
      () async {
        final p = ProgressService();
        await p.completeMission('gen-01', 100, mode: 'semente');
        const day = 'advento-2026:d02';
        expect(
          p.paysReplayRate(
            'gen-01',
            isReplay: true,
            mode: 'semente',
            seasonDay: day,
          ),
          isFalse,
        );
        final paid = await p.completeMission(
          'gen-01',
          100,
          isReplay: true,
          mode: 'semente',
          seasonDay: day,
        );
        expect(paid, 100);
        expect(p.scenesToday, 2);
        expect(p.sceneLog.containsKey('$day@semente'), isTrue);
        // Refazer o mesmo dia: refeita.
        final again = await p.completeMission(
          'gen-01',
          100,
          isReplay: true,
          mode: 'semente',
          seasonDay: day,
        );
        expect(again, 35);
        expect(p.scenesToday, 2);
      },
    );

    test(
      'cena nova feita no dia da Caminhada não paga de novo no dia',
      () async {
        final p = ProgressService();
        const day = 'advento-2026:d03';
        expect(
          await p.completeMission(
            'gen-03',
            100,
            mode: 'semente',
            seasonDay: day,
          ),
          100,
        );
        expect(p.sceneLog.containsKey('gen-03@semente'), isTrue);
        expect(p.sceneLog.containsKey('$day@semente'), isFalse);
        expect(
          await p.completeMission(
            'gen-03',
            100,
            isReplay: true,
            mode: 'semente',
            seasonDay: day,
          ),
          35,
        );
      },
    );

    test('refeita: 35% nas 3 primeiras do dia, depois 0', () async {
      final p = ProgressService();
      await p.completeMission('x-1', 100, mode: 'semente');
      final paid = [
        for (var i = 0; i < 4; i++)
          await p.completeMission('x-1', 100, isReplay: true),
      ];
      expect(paid, [35, 35, 35, 0]);
    });

    test(
      'revisar erros: +10 por acerto, 12 pagos por dia, no registro',
      () async {
        final p = ProgressService();
        final s = ProgressService.practiceMistakesSlug;
        expect(await p.completeMission(s, 0, isReplay: true, correct: 8), 80);
        expect(await p.completeMission(s, 0, isReplay: true, correct: 8), 40);
        expect(await p.completeMission(s, 0, isReplay: true, correct: 8), 0);
        expect(p.reviewAnswersLeftToday, 0);
        final reviews = p.sceneLog.entries
            .where((e) => e.key.startsWith(ProgressService.reviewLogPrefix))
            .map((e) => e.value['c'])
            .toList();
        expect(reviews, [8, 4]);
        // Revisão não conta cena do dia.
        expect(p.scenesToday, 0);
      },
    );
  });

  group('Medalhas', () {
    test('Caminho usa a melhor sequência, não só a atual', () {
      const profile = CaravanPilgrimProfile(
        name: 'Ana',
        steps: 10,
        streak: 1,
        bestStreak: 15,
      );
      expect(profile.streakRecord, 15);
    });

    test('Travessia perfeita vale pelo tipo da cena, não pelo slug', () {
      final catalog = [
        _trail([_mission('a-queda', 'lesson'), _mission('o-diluvio', 'boss')]),
      ];
      final perfectBoss = CaravanPilgrimProfile(
        name: 'Ana',
        steps: 10,
        perfectMissions: const ['o-diluvio'],
      );
      final perfectLesson = CaravanPilgrimProfile(
        name: 'Ana',
        steps: 10,
        perfectMissions: const ['a-queda'],
      );
      expect(
        _rareIds(perfectBoss, catalog),
        contains('discovery:perfect_boss'),
      );
      expect(
        _rareIds(perfectLesson, catalog),
        isNot(contains('discovery:perfect_boss')),
      );
    });
  });

  group('Caminhada coletiva', () {
    final campaign = SeasonWalkCampaign(
      id: 'advento-2026',
      kind: SeasonWalkKind.advent,
      title: 'Advento',
      subtitle: '',
      start: DateTime(2026, 11, 29),
      days: [
        for (var i = 1; i <= 7; i++)
          SeasonWalkDay(
            index: i,
            missionSlug: 'cena-$i',
            trailSlug: 'mateus',
            title: 'Dia $i',
            insight: '',
          ),
      ],
    );

    test('aparece 21 dias antes e some depois do último dia', () {
      expect(
        SeasonWalkTogetherCard.visibleOn(campaign, DateTime(2026, 11, 7)),
        isFalse,
      );
      expect(
        SeasonWalkTogetherCard.visibleOn(campaign, DateTime(2026, 11, 8)),
        isTrue,
      );
      expect(
        SeasonWalkTogetherCard.visibleOn(campaign, DateTime(2026, 12, 5)),
        isTrue,
      );
      expect(
        SeasonWalkTogetherCard.visibleOn(campaign, DateTime(2026, 12, 6)),
        isFalse,
      );
    });

    test('conta os dias até o início', () {
      expect(
        SeasonWalkTogetherCard.daysUntilStart(campaign, DateTime(2026, 11, 26)),
        3,
      );
      expect(
        SeasonWalkTogetherCard.daysUntilStart(campaign, DateTime(2026, 12, 1)),
        0,
      );
    });
  });
}
