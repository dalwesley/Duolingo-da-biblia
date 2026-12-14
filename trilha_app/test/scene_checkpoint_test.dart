import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/services/scene_checkpoint_service.dart';

void main() {
  SceneCheckpoint cp({
    Set<int> solved = const {},
    String slug = 'gn-01',
    int savedAtMs = 1,
    int index = 2,
  }) => SceneCheckpoint(
    missionSlug: slug,
    difficulty: 'semente',
    pickedIds: const ['a', 'b'],
    exerciseIds: const ['a', 'b', 'a'],
    index: index,
    results: const {0: false, 1: true},
    solved: solved,
    requeued: const {2},
    lamps: 4,
    late: 1,
    mistake: true,
    reviewInserted: false,
    savedAtMs: savedAtMs,
  );

  test('solved survives the round trip', () {
    final back = SceneCheckpoint.fromJson(cp(solved: {0}).toJson())!;
    expect(back.solved, {0});
    expect(back.results, {0: false, 1: true});
    expect(back.requeued, {2});
  });

  test('entry flags survive the round trip (Caminhada resumed from card)', () {
    final saved = SceneCheckpoint(
      missionSlug: 'gnc-06-faze-uma-arca',
      difficulty: 'semente',
      pickedIds: const ['a'],
      exerciseIds: const ['a', 'b'],
      index: 1,
      results: const {0: true},
      requeued: const {},
      lamps: 5,
      mistake: false,
      reviewInserted: false,
      savedAtMs: 1,
      skipTrailLock: true,
      plusGateDone: true,
      fromSeasonWalk: true,
    );
    final back = SceneCheckpoint.fromJson(saved.toJson())!;
    expect(back.skipTrailLock, isTrue);
    expect(back.plusGateDone, isTrue);
    expect(back.fromSeasonWalk, isTrue);
    final plain = SceneCheckpoint.fromJson(cp().toJson())!;
    expect(plain.skipTrailLock, isFalse);
    expect(plain.plusGateDone, isFalse);
    expect(plain.fromSeasonWalk, isFalse);
  });

  test('checkpoint saved before solved existed reads as empty', () {
    final json = cp().toJson()..remove('s');
    final back = SceneCheckpoint.fromJson(json)!;
    expect(back.solved, isEmpty);
    expect(back.lamps, 4);
  });

  test(
    'refreshLatest picks the newest live checkpoint and drops stale ones',
    () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      String enc(SceneCheckpoint c) => jsonEncode(c.toJson());
      SharedPreferences.setMockInitialValues({
        'scene_checkpoint_v1:old': enc(cp(slug: 'old', savedAtMs: 1)),
        'scene_checkpoint_v1:a': enc(cp(slug: 'a', savedAtMs: now - 5000)),
        'scene_checkpoint_v1:b': enc(cp(slug: 'b', savedAtMs: now - 1000)),
        'scene_checkpoint_v1:zero': enc(
          cp(slug: 'zero', savedAtMs: now, index: 0),
        ),
        'other': 'x',
      });
      final svc = SceneCheckpointService.instance;
      final best = await svc.refreshLatest();
      expect(best?.missionSlug, 'b');
      expect(svc.latest.value?.missionSlug, 'b');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('scene_checkpoint_v1:old'), isFalse);
      expect(prefs.containsKey('scene_checkpoint_v1:zero'), isFalse);

      await svc.clear('b');
      expect(svc.latest.value?.missionSlug, 'a');
      await svc.clear('a');
      expect(svc.latest.value, isNull);
    },
  );
}
