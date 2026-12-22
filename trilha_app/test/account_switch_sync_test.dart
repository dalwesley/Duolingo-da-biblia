import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/models/bible_reading_plan.dart';
import 'package:trilha_app/services/progress_service.dart';
import 'package:trilha_app/services/scene_checkpoint_service.dart';

/// Troca de conta, saída de grupo e plano de leitura entre aparelhos.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('troca de conta no mesmo aparelho', () {
    test('sair zera a marca de reset: a nuvem da próxima conta entra', () async {
      final p = ProgressService();
      await p.resetProgress(epoch: 5000); // conta A zerou um dia
      expect(p.progressEpoch, 5000);
      await p.resetMemoryToDefaults();
      expect(p.progressEpoch, 0);
      // Conta B nunca zerou (marca 0): antes era ignorada.
      await p.applyFromCloud({
        'version': 2,
        'steps': 120,
        'completedMissions': ['gn-01'],
      });
      expect(p.steps, 120);
      expect(p.completedMissions, ['gn-01']);
    });

    test('visitante que zerou entra numa conta com nuvem', () async {
      final p = ProgressService();
      p.startGuestSession();
      await p.resetProgress(epoch: 9000);
      p.completedMissions = ['gn-01'];
      final cloud = <String, dynamic>{
        'version': 2,
        'progressEpoch': 0,
        'completedMissions': ['gn-02'],
      };
      p.adoptCloudEpoch(cloud);
      await p.applyFromCloud(cloud);
      expect(p.progressEpoch, 0);
      expect(p.completedMissions.toSet(), {'gn-01', 'gn-02'});
    });
  });

  group('grupo ativo entre aparelhos', () {
    test('saída mais nova vence o grupo do outro aparelho', () {
      final r = ProgressService.mergeActiveRoom(
        local: 'ABC123',
        localAt: 100,
        cloud: null,
        cloudAt: 200,
      );
      expect(r.code, isNull);
      expect(r.at, 200);
    });

    test('saída local mais nova não volta pela nuvem', () {
      final r = ProgressService.mergeActiveRoom(
        local: null,
        localAt: 300,
        cloud: 'ABC123',
        cloudAt: 200,
      );
      expect(r.code, isNull);
      expect(r.at, 300);
    });

    test('sem marca (app antigo): nuvem com código vence, vazia não apaga', () {
      expect(
        ProgressService.mergeActiveRoom(
          local: null,
          localAt: 0,
          cloud: 'abc123',
          cloudAt: 0,
        ).code,
        'ABC123',
      );
      expect(
        ProgressService.mergeActiveRoom(
          local: 'ABC123',
          localAt: 0,
          cloud: '',
          cloudAt: 0,
        ).code,
        'ABC123',
      );
    });

    test('applyFromCloud segue a saída feita no outro aparelho', () async {
      final p = ProgressService();
      await p.setSyncedRoomCode('ABC123');
      final mine = p.activeRoomCodeAt;
      expect(mine, greaterThan(0));
      await p.applyFromCloud({
        'version': 2,
        'activeRoomCode': null,
        'activeRoomCodeAt': mine + 1000,
      });
      expect(p.activeRoomCode, isNull);
      expect(p.toCloudMap()['activeRoomCodeAt'], mine + 1000);
    });
  });

  group('dupla que acabou', () {
    test('sai do progresso (a união da nuvem não a traz de volta)', () async {
      final p = ProgressService();
      p.companionCodes = ['AAAA', 'BBBB'];
      await p.dropCompanionCodes(['bbbb']);
      expect(p.companionCodes, ['AAAA']);
    });
  });

  group('plano de leitura entre aparelhos', () {
    BibleReadingPlan active({int cursor = 3, int changedAt = 0}) =>
        BibleReadingPlan(
          active: true,
          order: BibleReadingOrder.canonical,
          minutesPerDay: 15,
          cursor: cursor,
          lastCompletedDay: null,
          completedDays: cursor,
          startedAt: '2026-12-01',
          changedAt: changedAt,
        );

    test('encerrado num aparelho não volta pelo outro', () {
      final cleared = BibleReadingPlan.inactive.copyWith(changedAt: 2000);
      // A nuvem (aparelho A) encerrou depois; o local (B) ainda tinha o plano.
      final merged = BibleReadingPlan.merge(
        active(changedAt: 1000),
        cleared,
      );
      expect(merged.active, isFalse);
      // E ao contrário: B começou de novo depois de A encerrar.
      expect(
        BibleReadingPlan.merge(cleared, active(changedAt: 3000)).active,
        isTrue,
      );
    });

    test('plano de antes do campo perde para a mudança marcada', () {
      final cleared = BibleReadingPlan.inactive.copyWith(changedAt: 2000);
      expect(BibleReadingPlan.merge(active(), cleared).active, isFalse);
    });

    test('mesmo plano: o mais novo vale, mas o avanço não volta', () {
      final merged = BibleReadingPlan.merge(
        active(cursor: 9, changedAt: 1000),
        active(cursor: 4, changedAt: 2000).copyWith(reminderHour: 7),
      );
      expect(merged.reminderHour, 7);
      expect(merged.cursor, 9);
      expect(merged.completedDays, 9);
    });

    test('sem marca dos dois lados: regra antiga', () {
      expect(
        BibleReadingPlan.merge(active(), BibleReadingPlan.inactive).active,
        isTrue,
      );
    });

    test('changedAt sobe e volta no mapa', () {
      final back = BibleReadingPlan.fromMap(active(changedAt: 42).toMap());
      expect(back.changedAt, 42);
    });

    test('encerrar marca a mudança', () async {
      final p = ProgressService();
      await p.startGuidedReadingPlan('x');
      final started = p.bibleReadingPlan.changedAt;
      expect(started, greaterThan(0));
      await p.clearBibleReadingPlan();
      expect(p.bibleReadingPlan.active, isFalse);
      expect(p.bibleReadingPlan.changedAt, greaterThanOrEqualTo(started));
    });
  });

  group('cena parada por conta', () {
    SceneCheckpoint cp({String? owner}) => SceneCheckpoint(
      missionSlug: 'gn-02',
      difficulty: 'semente',
      pickedIds: const ['a'],
      exerciseIds: const ['a', 'b'],
      index: 1,
      results: const {0: true},
      requeued: const {},
      lamps: 3,
      mistake: false,
      reviewInserted: false,
      savedAtMs: DateTime.now().millisecondsSinceEpoch,
      ownerUid: owner,
      plusFreeAtStart: true,
    );

    test('outra conta não retoma; visitante vale para quem entrar', () async {
      final svc = SceneCheckpointService.instance;
      SharedPreferences.setMockInitialValues({
        'scene_checkpoint_v1:gn-02': jsonEncode(cp(owner: 'A').toJson()),
      });
      svc.currentUid = () => 'B';
      expect(await svc.load('gn-02'), isNull);
      svc.currentUid = () => 'A';
      final back = await svc.load('gn-02');
      expect(back?.ownerUid, 'A');
      expect(back?.plusFreeAtStart, isTrue);
      expect(SceneCheckpointService.belongsTo(cp(), 'B'), isTrue);
    });

    test('grava com a conta atual e some na saída', () async {
      final svc = SceneCheckpointService.instance;
      svc.currentUid = () => 'A';
      await svc.save(cp());
      expect((await svc.load('gn-02'))?.ownerUid, 'A');
      await svc.clearAll();
      expect(await svc.load('gn-02'), isNull);
      expect(svc.latest.value, isNull);
    });
  });
}
