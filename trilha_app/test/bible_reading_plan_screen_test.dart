import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/data/chapter_art.dart';
import 'package:trilha_app/models/bible_reading_plan.dart';
import 'package:trilha_app/screens/bible_reading_plan_screen.dart';
import 'package:trilha_app/services/bible_service.dart';
import 'package:trilha_app/services/progress_service.dart';
import 'package:trilha_app/services/subscription_service.dart';
import 'package:trilha_app/utils/reading_rhythm.dart';

import 'helpers/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ChapterArt.debugSetCache(ChapterArt.empty);
  });

  Future<void> pumpPlan(WidgetTester tester, {required int cursor}) async {
    tester.view.physicalSize = const Size(320, 640) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final p = ProgressService();
    p.bibleReadingPlan = BibleReadingPlan(
      active: true,
      order: BibleReadingOrder.canonical,
      minutesPerDay: 15,
      cursor: cursor,
      lastCompletedDay: null,
      completedDays: cursor,
      startedAt: ReadingRhythm.ymd(DateTime.now()),
      guidedId: 'joao-21',
      motive: 'jesus',
    );
    await tester.runAsync(() => BibleService.instance.books());
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SubscriptionService>.value(
            value: SubscriptionService(),
          ),
          ChangeNotifierProvider<ProgressService>.value(value: p),
        ],
        child: l10nApp(const BibleReadingPlanScreen()),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('days read get a check on their tile', (tester) async {
    await pumpPlan(tester, cursor: 2);
    await tester.pump(const Duration(seconds: 2));
    // Dois dias lidos: dois checks nas miniaturas.
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('guided plan on a narrow phone: end button, no overflow', (
    tester,
  ) async {
    await pumpPlan(tester, cursor: 0);
    expect(find.text('João 1'), findsWidgets);
    // O livro do dia, como no seletor da Bíblia.
    expect(find.text('O Verbo se fez carne'), findsOneWidget);
    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Encerrar plano'),
      300,
      scrollable: list,
    );
    expect(tester.takeException(), isNull);
  });
}
