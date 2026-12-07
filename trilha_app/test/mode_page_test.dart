import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/services/progress_service.dart';
import 'package:trilha_app/widgets/mode_page.dart';

import 'helpers/l10n.dart';

/// Página "Modo de estudo": as três camadas montam sem erro de layout, a
/// oferta abre em Compreensão e tocar numa camada a abre.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  const trail = 'genesis-1-11';

  Future<ProgressService> open(
    WidgetTester tester, {
    bool placement = false,
  }) async {
    // Tela baixa (Redmi Note 8): tudo precisa caber ou rolar.
    tester.view.physicalSize = const Size(1080, 2130);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    final p = ProgressService();
    if (placement) {
      p.answerTotal = {'semente.tap': 40};
      p.answerCorrect = {'semente.tap': 38};
    }
    await tester.pumpWidget(
      ChangeNotifierProvider<ProgressService>.value(
        value: p,
        child: l10nApp(
          Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showModePage(
                  context,
                  trailSlug: trail,
                  trailTitle: 'Gênesis',
                  missionSlugs: const ['a', 'b', 'c'],
                  placement: placement,
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return p;
  }

  testWidgets('abre em Observação com os três modos à vista', (tester) async {
    await open(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('MODO DE ESTUDO'), findsOneWidget);
    expect(find.text('Observação'), findsOneWidget);
    // Só a camada aberta mostra o exemplo.
    expect(find.text('O que Deus disse no primeiro dia?'), findsOneWidget);
    expect(find.text('Começar em Observação'), findsOneWidget);
    // A fonte de teste é larga: as outras camadas ficam abaixo, rolando.
    for (final name in ['Compreensão', 'Interpretação']) {
      await tester.scrollUntilVisible(
        find.text(name),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(name), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('tocar numa camada bloqueada abre o exemplo e o cadeado', (
    tester,
  ) async {
    await open(tester);
    await tester.scrollUntilVisible(
      find.text('Interpretação'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Interpretação'));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(
      find.text(
        'O que a luz antes do sol revela sobre quem sustenta a criação?',
      ),
      findsOneWidget,
    );
    expect(find.text('Conclua Compreensão para liberar'), findsOneWidget);
  });

  testWidgets('oferta abre em Compreensão, com o Anan e o selo', (
    tester,
  ) async {
    final p = await open(tester, placement: true);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Você acertou 95%'), findsOneWidget);
    expect(find.text('Recomendado para você'), findsOneWidget);
    expect(find.text('Começar em Compreensão'), findsOneWidget);

    await tester.tap(find.text('Começar em Compreensão'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(p.storedDifficultyForTrail(trail), 'caminhada');
    expect(find.text('MODO DE ESTUDO'), findsNothing);
  });
}
