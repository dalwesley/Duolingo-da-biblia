import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:trilha_app/l10n/app_language.dart';
import 'package:trilha_app/models/trail.dart';
import 'package:trilha_app/services/progress_service.dart';
import 'package:trilha_app/theme/app_theme.dart';
import 'package:trilha_app/widgets/hero_card_atmosphere.dart';
import 'package:trilha_app/widgets/hero_continue_card.dart';
import 'package:trilha_app/widgets/immersive_background.dart';
import 'package:trilha_app/widgets/ui_primitives.dart';

void main() {
  test('walked today stays alive even if ice was used', () {
    expect(
      resolveHeroCardMood(
        atRisk: false,
        yesterdayFrozen: true,
        walkedToday: true,
        returningAfterGap: false,
      ),
      HeroCardMood.alive,
    );
  });

  test('ice covering yesterday freezes the card until today is walked', () {
    expect(
      resolveHeroCardMood(
        atRisk: true,
        yesterdayFrozen: true,
        walkedToday: false,
        returningAfterGap: false,
      ),
      HeroCardMood.frozen,
    );
  });

  test('at-risk today without ice cover is dusty', () {
    expect(
      resolveHeroCardMood(
        atRisk: true,
        yesterdayFrozen: false,
        walkedToday: false,
        returningAfterGap: false,
      ),
      HeroCardMood.dusty,
    );
  });

  test('ice used earlier this week does not protect a new gap', () {
    expect(
      resolveHeroCardMood(
        atRisk: false,
        yesterdayFrozen: false,
        walkedToday: false,
        returningAfterGap: true,
      ),
      HeroCardMood.dusty,
    );
  });

  test('hero stage is a palco, not a tile', () {
    expect(AppMetrics.heroStageHeight(800), closeTo(464, 0.01));
    expect(AppMetrics.heroStageHeight(600), 400);
    expect(AppMetrics.heroStageHeight(1200), 580);
  });

  testWidgets('home CTA fills about half the phone', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const mission = Mission(
      slug: 'salmo-23',
      title: 'O Senhor é o meu pastor',
      subtitle: 'O pastor guia — inclusive no vale.',
      intro: '',
      type: 'lesson',
      questions: [],
      hookNote: 'O pastor guia — inclusive no vale.',
    );

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProgressService(),
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.dark,
          home: const Scaffold(
            body: HeroContinueCard(
              mission: mission,
              trailTitle: 'Ansiedade',
              trailSlug: 'ansiedade',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('O Senhor é o meu pastor'), findsOneWidget);
    // Sem ato informado, o nome da trilha segura a linha de cima.
    expect(find.text('ANSIEDADE'), findsOneWidget);
    // O card é sempre a próxima cena: sem "Hoje feito" nem botão secundário.
    expect(find.text('HOJE FEITO'), findsNothing);
    expect(find.text('Falta a cena de hoje'), findsOneWidget);
    // Passos fora do botão, sempre à vista no card.
    expect(find.textContaining('passos'), findsOneWidget);

    final card = tester.getSize(find.byType(HeroContinueCard));
    expect(card.height, AppMetrics.heroStageHeight(800));
    expect(card.height, greaterThanOrEqualTo(380));
  });

  testWidgets(
    'in the carousel: trail before the act, goal and steps by the CTA',
    (tester) async {
      // Tela pequena com letra grande: nada estoura nem some.
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final progress = ProgressService();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: progress,
          child: MaterialApp(
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.dark,
            home: const Scaffold(
              body: SingleChildScrollView(
                // Largura do card no carrossel: coluna menos o respiro.
                padding: EdgeInsets.symmetric(horizontal: 30),
                child: HeroContinueCard(
                  mission: Mission(
                    slug: 'gen-06-queda',
                    title: 'A serpente e o fruto proibido',
                    intro: '',
                    type: 'lesson',
                    questions: [],
                    hookRef: 'Gênesis 3.1-13',
                  ),
                  trailTitle: 'Gênesis 1–11',
                  actTitle: 'A queda',
                  sceneNumber: 1,
                  sceneCount: 2,
                  showTrail: true,
                  role: 'Principal',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      // Ato e posição nele numa linha só; o livro fica na referência.
      expect(find.text('GÊNESIS 1–11 · A QUEDA · CENA 1 DE 2'), findsOneWidget);
      expect(find.text('Falta a cena de hoje'), findsOneWidget);
      // Modo num selo sobre a pintura; embaixo só livro, versículos e tempo.
      expect(find.text('OBSERVAÇÃO'), findsOneWidget);
      expect(find.text('Gênesis 3.1-13 · ~3\u00A0min'), findsOneWidget);
      // Cada card do carrossel traz a própria borda.
      expect(find.byType(GlassCard), findsOneWidget);
      // O texto não sobe por cima do selo da pintura.
      expect(
        tester.getTopLeft(find.text('GÊNESIS 1–11 · A QUEDA · CENA 1 DE 2')).dy,
        greaterThan(tester.getBottomLeft(find.text('PRINCIPAL')).dy),
      );
    },
  );

  test('act name drops the chapter span; book trail stays out of the line', () {
    expect(
      HeroContinueCard.actName('Criação e queda · cap. 1–5'),
      'Criação e queda',
    );
    expect(HeroContinueCard.actName('Livro I · salmos 1–10'), 'Livro I');
    expect(
      HeroContinueCard.actName('Creation and fall · ch. 1–5'),
      'Creation and fall',
    );
    expect(HeroContinueCard.actName('A queda'), 'A queda');
    expect(HeroContinueCard.actName(null), '');
  });
}
