import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/models/trail.dart';
import 'package:trilha_app/services/subscription_service.dart';
import 'package:trilha_app/widgets/new_trail_sheet.dart';
import 'package:trilha_app/widgets/path_card.dart';

import 'helpers/l10n.dart';

Trail _trail(String slug, {int scenes = 3}) => Trail.fromJson({
  'slug': slug,
  'title': 'Trilha $slug',
  'description': 'Sobre $slug.',
  'icon': '📜',
  'realm': 'vida-crista',
  'category': 'personagens',
  'modules': [
    {
      'title': 'm',
      'icon': '📜',
      'missions': [
        for (var i = 1; i <= scenes; i++)
          {
            'slug': '$slug-0$i',
            'title': '$slug $i',
            'type': 'lesson',
            'hookRef': 'Salmos 1:1',
          },
      ],
    },
  ],
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<Future<Trail?>> open(WidgetTester tester, List<Trail> trails) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    late Future<Trail?> result;
    await tester.pumpWidget(
      ChangeNotifierProvider<SubscriptionService>.value(
        value: SubscriptionService(),
        child: l10nApp(
          Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () =>
                    result = showNewTrailSheet(context, trails: trails),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('uma trilha: folha de prévia, sem cards', (tester) async {
    final result = await open(tester, [_trail('a', scenes: 8)]);

    expect(find.text('Trilha a'), findsOneWidget);
    expect(find.text('8 cenas'), findsOneWidget);
    expect(find.byType(PathCard), findsNothing);

    await tester.tap(find.text('Ver a trilha'));
    await tester.pumpAndSettle();
    expect((await result)?.slug, 'a');
  });

  testWidgets('várias: um card por trilha, tocar devolve a escolhida', (
    tester,
  ) async {
    final result = await open(tester, [
      _trail('a'),
      _trail('b', scenes: 5),
      _trail('c'),
    ]);

    expect(find.text('3 TRILHAS NOVAS'), findsOneWidget);
    expect(find.byType(PathCard), findsNWidgets(3));
    expect(find.text('5 cenas'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Trilha b'));
    await tester.pumpAndSettle();
    expect((await result)?.slug, 'b');
  });

  testWidgets('várias: "Agora não" fecha sem escolher', (tester) async {
    final result = await open(tester, [_trail('a'), _trail('b')]);

    final notNow = find.text('Agora não');
    await tester.ensureVisible(notNow);
    await tester.tap(notNow);
    await tester.pumpAndSettle();
    expect(await result, isNull);
  });
}
