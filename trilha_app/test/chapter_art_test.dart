import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/data/chapter_art.dart';
import 'package:trilha_app/models/trail.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('chapters get scene art first, then the book painting', () async {
    final raw = jsonDecode(File('assets/data/trails.json').readAsStringSync());
    final trails = [
      for (final t in raw as List) Trail.fromJson(t as Map<String, dynamic>),
    ];
    final art = await ChapterArt.fromTrails(trails);

    // Gênesis 1 tem cena pintada (gen-01-criador).
    final gn1 = art.of(0, 1);
    expect(gn1, isNotNull);
    expect(gn1!.scene, isNotNull);
    expect(gn1.path, startsWith('assets/art/scene_'));

    var withScene = 0;
    var withBook = 0;
    var none = 0;
    const counts = {0: 50, 39: 28, 42: 21, 18: 150, 19: 31, 44: 16, 65: 22};
    for (final e in counts.entries) {
      for (var c = 1; c <= e.value; c++) {
        final hit = art.of(e.key, c);
        if (hit == null) {
          none++;
        } else if (hit.scene != null) {
          withScene++;
          expect(File(hit.path).existsSync(), isTrue, reason: hit.path);
        } else {
          withBook++;
          expect(File(hit.path).existsSync(), isTrue, reason: hit.path);
        }
      }
    }
    // ignore: avoid_print
    print('scene=$withScene book=$withBook none=$none');
    expect(none, 0);
  });
}
