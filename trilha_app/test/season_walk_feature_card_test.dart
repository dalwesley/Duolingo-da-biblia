import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:trilha_app/l10n/app_language.dart';
import 'package:trilha_app/services/progress_service.dart';
import 'package:trilha_app/utils/season_walk_debug.dart';
import 'package:trilha_app/widgets/season_countdown.dart';
import 'package:trilha_app/widgets/season_walk_feature_card.dart';

void main() {
  tearDown(() {
    SeasonWalkDebug.bind(null);
    SeasonWalkDebug.bindCrowd(null);
  });

  Future<void> pumpCard(WidgetTester tester, DateTime day) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SeasonWalkDebug.bind(day);
    SeasonWalkDebug.bindCrowd(0);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProgressService(),
        child: const MaterialApp(
          locale: Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: SeasonWalkFeatureCard(trails: []),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('season over: waits for the next one, no year or countdown', (
    tester,
  ) async {
    await pumpCard(tester, DateTime(2026, 12, 26));
    expect(find.text('Nova trilha especial a caminho'), findsOneWidget);
    expect(find.textContaining('Advento'), findsNothing);
    expect(find.byType(SeasonCountdown), findsNothing);
    // Sem toque: não abre a folha do Advento seguinte.
    await tester.tap(find.byType(SeasonWalkFeatureCard));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Advento'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('close to the opening: name and countdown are back', (
    tester,
  ) async {
    await pumpCard(tester, DateTime(2027, 11, 20));
    expect(find.text('Advento 2027'), findsOneWidget);
    expect(find.byType(SeasonCountdown), findsOneWidget);
    expect(find.text('Nova trilha especial a caminho'), findsNothing);
  });
}
