import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/data/bible_canonical_groups.dart';
import 'package:trilha_app/data/scene_art.dart';
import 'package:trilha_app/models/journey_stop.dart';
import 'package:trilha_app/screens/journey_screen.dart';
import 'package:trilha_app/services/bible_service.dart';
import 'package:trilha_app/services/progress_service.dart';
import 'package:trilha_app/widgets/journey.dart';

import 'helpers/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('every place points to a real chapter and a bundled painting', () async {
    final books = await BibleService.instance.books();
    for (var n = 1; n <= JourneyStop.placeCount; n++) {
      final stop = JourneyStop.byNumber(n);
      final r = stop.reading;
      expect(
        BibleCanonicalGroups.abbrevs,
        contains(r.abbrev),
        reason: 'stop $n',
      );
      final book = books.firstWhere((b) => b.abbrev.toLowerCase() == r.abbrev);
      expect(r.chapter, inInclusiveRange(1, book.chapters.length));
      expect(File(journeyArt(stop)).existsSync(), isTrue, reason: 'stop $n');
      final scene = journeyScene(stop);
      if (scene != null) {
        expect(scenesWithArt, contains(scene), reason: 'stop $n');
        expect(
          File('assets/art/scene_$scene.jpg').existsSync(),
          isTrue,
          reason: 'stop $n',
        );
      }
    }
  });

  Future<void> pump(WidgetTester tester, ProgressService p, Size size) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => BibleService.instance.books());
    await tester.pumpWidget(
      ChangeNotifierProvider<ProgressService>.value(
        value: p,
        child: l10nApp(const JourneyScreen()),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('hero shows the current place and its chapter to read', (
    tester,
  ) async {
    final p = ProgressService()..steps = 195; // Ur, parada 2
    await pump(tester, p, const Size(390, 844));
    expect(find.text('Ur'), findsWidgets);
    expect(find.text('Ler Gênesis 11'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Avisos do ProgressService saem num Timer: roda fora do relógio falso.
    await tester.runAsync(() async {
      await p.recordBibleReading('gn', 11);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();
    expect(find.text('Você já leu Gênesis 11'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('scene painting only after the scene was played', () {
    final ur = JourneyStop.byNumber(2);
    final p = ProgressService();
    expect(journeyArtFor(ur, p), journeyArt(ur));
    p.missionCompletedOn = {'gen-11-abraao': '2026-12-22'};
    expect(journeyArtFor(ur, p), 'assets/art/scene_gen-11-abraao.jpg');
  });

  testWidgets('narrow phone does not overflow', (tester) async {
    final p = ProgressService()..steps = 5000;
    await pump(tester, p, const Size(320, 568));
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
