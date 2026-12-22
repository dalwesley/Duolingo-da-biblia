import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/data/memory_ladder.dart';
import 'package:trilha_app/data/memory_verses.dart';
import 'package:trilha_app/screens/memory_screen.dart';
import 'package:trilha_app/services/progress_service.dart';
import 'package:trilha_app/widgets/cloze_pieces.dart';
import 'package:trilha_app/widgets/stage_plate.dart';

import 'helpers/l10n.dart';

/// Peça do banco com a palavra, ainda livre (a usada fica apagada no lugar).
Finder chip(String word) => find
    .byWidgetPredicate(
      (w) => w is ClozeWordTile && w.label == word && w.onTap != null,
    )
    .first;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> settle(WidgetTester tester, [int ms = 900]) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<ProgressService> pumpScreen(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final p = ProgressService();
    await tester.pumpWidget(
      ChangeNotifierProvider<ProgressService>.value(
        value: p,
        child: l10nApp(const MemoryScreen()),
      ),
    );
    await settle(tester);
    return p;
  }

  Future<void> climbChips(WidgetTester tester, String text, int rung) async {
    final tokens = MemoryLadder.tokenize(text);
    for (final i in MemoryLadder.hiddenAt(tokens, rung)) {
      await tester.tap(chip(tokens[i].core));
      // Troca de lote anima a altura do banco: espera assentar.
      await settle(tester, 400);
    }
    await settle(tester);
  }

  for (final size in const [Size(320, 568), Size(412, 915)]) {
    testWidgets('new verse climbs the ladder at $size', (tester) async {
      final p = await pumpScreen(tester, size);
      final first = MemoryVerseCatalog.curated.first;
      expect(find.text('Verso novo'), findsOneWidget);

      // Degrau 1: ler.
      expect(find.text('Leia com calma'), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      await settle(tester);

      // Degraus 2–4: fichas em ordem, sem erro.
      for (final rung in [2, 3, 4]) {
        await climbChips(tester, first.text, rung);
        expect(tester.takeException(), isNull);
      }

      // Degrau 5: recitar, revelar, "Já sei".
      expect(find.text('Recite de cabeça. Depois, revele.'), findsOneWidget);
      await tester.tap(find.text('Revelar'));
      await settle(tester, 1200);
      await tester.tap(find.text('Já sei'));
      await settle(tester);

      expect(p.memoryScore(first.id), 1);
      expect(p.memoryDueDay(first.id), MemoryLadder.today() + 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a wrong chip shakes and counts', (tester) async {
    final p = await pumpScreen(tester, const Size(360, 740));
    final first = MemoryVerseCatalog.curated.first;
    await tester.tap(find.text('Continuar'));
    await settle(tester);
    final tokens = MemoryLadder.tokenize(first.text);
    final hidden = MemoryLadder.hiddenAt(tokens, 2);
    // Toca a última palavra no lugar da primeira: erro.
    await tester.tap(chip(tokens[hidden.last].core));
    await settle(tester, 400);
    expect(tester.takeException(), isNull);
    expect(p.memoryScore(first.id), 0);
  });

  testWidgets('dragging a piece onto the stage places it', (tester) async {
    final p = await pumpScreen(tester, const Size(393, 851));
    final first = MemoryVerseCatalog.curated.first;
    await tester.tap(find.text('Continuar'));
    await settle(tester);
    final tokens = MemoryLadder.tokenize(first.text);
    final hidden = MemoryLadder.hiddenAt(tokens, 2);
    final from = tester.getCenter(chip(tokens[hidden.first].core));
    final to = tester.getCenter(find.byType(StagePlate));
    final gesture = await tester.startGesture(from);
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(Offset.lerp(from, to, i / 10)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await settle(tester, 400);
    // A peça foi posta: fica apagada no banco e o resto segue.
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is ClozeWordTile &&
            w.label == tokens[hidden.first].core &&
            w.onTap == null,
      ),
      findsOneWidget,
    );
    for (final i in hidden.skip(1)) {
      await tester.tap(chip(tokens[i].core));
      await settle(tester, 400);
    }
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(p.memoryScore(first.id), 0);
  });
}
