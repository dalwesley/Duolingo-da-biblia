import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/data/chapter_art.dart';
import 'package:trilha_app/models/bible_reading_plan.dart';
import 'package:trilha_app/screens/reading_plans_screen.dart';
import 'package:trilha_app/widgets/bible_map.dart';
import 'package:trilha_app/services/bible_service.dart';
import 'package:trilha_app/services/progress_service.dart';
import 'package:trilha_app/services/subscription_service.dart';
import 'package:trilha_app/utils/reading_rhythm.dart';

import 'helpers/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // Sem o catálogo remoto no teste: miniaturas caem no número do dia.
    ChapterArt.debugSetCache(ChapterArt.empty);
  });

  Future<void> pump(
    WidgetTester tester,
    ProgressService progress, {
    Size size = const Size(390, 844),
    Widget child = const ReadingPlansPane(),
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // A Bíblia vem do asset: carrega fora do relógio falso do teste.
    await tester.runAsync(() => BibleService.instance.books());
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SubscriptionService>.value(
            value: SubscriptionService(),
          ),
          ChangeNotifierProvider<ProgressService>.value(value: progress),
        ],
        child: l10nApp(Scaffold(body: SingleChildScrollView(child: child))),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  ProgressService withReading() {
    final p = ProgressService();
    final today = DateTime.now();
    p.readBibleChapters = [
      for (var c = 1; c <= 25; c++) 'mt:$c',
      'jo:1',
      'jo:3',
      'sl:23',
    ];
    p.bibleChapterReadOn = {
      for (var i = 0; i < 6; i++)
        'mt:${i + 1}': ReadingRhythm.ymd(today.subtract(Duration(days: i * 2))),
    };
    return p;
  }

  testWidgets('without a plan it starts with the why', (tester) async {
    await pump(tester, withReading());
    expect(find.text('Por que você quer ler?'), findsOneWidget);
    expect(find.text('Conhecer Jesus'), findsWidgets);
    // Sem lista de planos na tela: o porquê abre só os planos dele.
    expect(find.text('Evangelhos em 30 dias'), findsNothing);
    await tester.tap(find.text('Paz na ansiedade'));
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.text('2 PLANOS PARA ISSO'), findsOneWidget);
    expect(find.text('Evangelhos em 30 dias'), findsNothing);
    expect(tester.takeException(), isNull);
    Navigator.of(tester.element(find.text('2 PLANOS PARA ISSO'))).pop();
    await tester.pumpAndSettle();

    // Ritmo e mapa só depois de escolher um plano.
    expect(find.text('Seu ritmo'), findsNothing);
    expect(find.text('Sua Bíblia'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('active plan shows today and invite, no why strip', (
    tester,
  ) async {
    final p = withReading();
    final today = DateTime.now();
    p.bibleReadingPlan = BibleReadingPlan(
      active: true,
      order: BibleReadingOrder.canonical,
      minutesPerDay: 15,
      cursor: 2,
      lastCompletedDay: null,
      completedDays: 2,
      startedAt: ReadingRhythm.ymd(today.subtract(const Duration(days: 3))),
      guidedId: 'paz-7',
      motive: 'paz',
      history: [
        ReadingRhythm.ymd(today.subtract(const Duration(days: 3))),
        ReadingRhythm.ymd(today.subtract(const Duration(days: 1))),
      ],
    );
    await pump(tester, p);
    // Leitura de hoje por fazer: o mesmo card da aba Bíblia, sem o link
    // da leitura livre.
    expect(find.text('Leitura do plano'), findsOneWidget);
    expect(find.text('PAZ NA ANSIEDADE'), findsOneWidget);
    expect(find.textContaining('Hoje: '), findsOneWidget);
    expect(find.textContaining('ou continuar'), findsNothing);
    expect(find.text('Ler agora'), findsNothing);
    expect(find.text('Abrir o plano'), findsOneWidget);
    expect(find.text('SEU PORQUÊ'), findsNothing);
    expect(tester.takeException(), isNull);

    // O mapa mora na aba Lidos, não no plano.
    expect(find.text('Sua Bíblia'), findsNothing);
    // Plano em andamento: sem troca de porquê aqui (encerra para trocar).
    expect(find.text('Ler por outro porquê'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('plan preview on a narrow phone: free days marked, no overflow', (
    tester,
  ) async {
    await pump(tester, ProgressService(), size: const Size(320, 640));
    Future<void> settle() async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump(const Duration(milliseconds: 150));
      }
    }

    await tester.ensureVisible(find.text('Paz na ansiedade').first);
    await tester.tap(find.text('Paz na ansiedade').first);
    await settle();
    await tester.tap(find.text('Paz na ansiedade').last);
    await settle();
    final tile = find.textContaining('dias grátis');
    expect(tile, findsWidgets);
    await tester.tap(tile.first);
    await settle();
    expect(find.text('Duração'), findsOneWidget);
    expect(find.text('Começar plano'), findsOneWidget);
    // O porquê vem do card tocado: a prévia não pede de novo.
    expect(find.text('SEU PORQUÊ'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('narrow phone without a plan does not overflow', (tester) async {
    await pump(tester, ProgressService(), size: const Size(320, 640));
    final list = find.byType(Scrollable).first;
    for (var i = 0; i < 8; i++) {
      await tester.drag(list, const Offset(0, -400));
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull, reason: 'scroll $i');
    }
  });

  testWidgets('narrow phone does not overflow', (tester) async {
    final p = withReading();
    p.bibleReadingPlan = BibleReadingPlan(
      active: true,
      order: BibleReadingOrder.canonical,
      minutesPerDay: 15,
      cursor: 0,
      lastCompletedDay: null,
      completedDays: 0,
      startedAt: ReadingRhythm.ymd(DateTime.now()),
      guidedId: 'biblia-365',
    );
    await pump(tester, p, size: const Size(320, 640));
    final list = find.byType(Scrollable).first;
    for (var i = 0; i < 14; i++) {
      await tester.drag(list, const Offset(0, -400));
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull, reason: 'scroll $i');
    }
  });

  group('Bible tab top card', () {
    BibleReadingPlan guided({String? doneOn}) => BibleReadingPlan(
      active: true,
      order: BibleReadingOrder.canonical,
      minutesPerDay: 15,
      cursor: doneOn == null ? 0 : 1,
      lastCompletedDay: doneOn,
      completedDays: doneOn == null ? 0 : 1,
      startedAt: ReadingRhythm.ymd(DateTime.now()),
      guidedId: 'nt-90',
    );

    Widget hero() => BiblePlanTodayHero(
      builder: (_, plan) => Text(
        plan == null
            ? 'FALLBACK'
            : 'PLAN ${plan.abbrev} ${plan.chapter} · ${plan.dayLabel} · '
                  '${plan.portionLabel} · ${plan.portionRead}/'
                  '${plan.portion.length}',
      ),
    );

    testWidgets('plan due today takes the slot, free reading one tap away', (
      tester,
    ) async {
      final p = withReading()..bibleReadingPlan = guided();
      await pump(tester, p, child: hero());
      expect(find.text('FALLBACK'), findsNothing);
      // nt-90, dia 1: Mateus 1–2; Mateus já lido até o 25.
      expect(
        find.textContaining('PLAN mt 1 · Dia 1 de 90 · Mateus 1–2'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('reading done today falls back to continue reading', (
      tester,
    ) async {
      final p = withReading()
        ..bibleReadingPlan = guided(doneOn: ReadingRhythm.ymd(DateTime.now()));
      await pump(tester, p, child: hero());
      expect(find.text('FALLBACK'), findsOneWidget);
    });

    testWidgets('no plan shows continue reading', (tester) async {
      await pump(tester, withReading(), child: hero());
      expect(find.text('FALLBACK'), findsOneWidget);
    });
  });

  testWidgets('Lidos pane shows count and next milestone', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final books = (await tester.runAsync(() => BibleService.instance.books()))!;
    await tester.pumpWidget(
      ChangeNotifierProvider<ProgressService>.value(
        value: withReading(),
        child: l10nApp(
          Scaffold(
            body: SingleChildScrollView(child: BibleMapPane(books: books)),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Sua Bíblia'), findsOneWidget);
    expect(find.text('Leia um capítulo e ele acende aqui.'), findsNothing);
    expect(find.textContaining('de 1189 capítulos lidos'), findsOneWidget);
    expect(
      find.textContaining('Faltam 3 capítulos para terminar'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
