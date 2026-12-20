import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/l10n/app_language.dart';
import 'package:trilha_app/models/study_room.dart';
import 'package:trilha_app/theme/app_theme.dart';
import 'package:trilha_app/widgets/cinematic_icon.dart';
import 'package:trilha_app/widgets/home_path_list.dart';
import 'package:trilha_app/widgets/immersive_background.dart';

const _art = 'assets/art/journey_oracao.jpg';

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('pt'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: AppTheme.dark,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

HomePathItem _item(
  String title, {
  VoidCallback? onTap,
  bool done = false,
  bool daily = true,
  String? kind,
}) => HomePathItem(
  id: title,
  glyph: CinematicGlyph.flame,
  kind: kind,
  title: title,
  caption: 'legenda',
  steps: 'até +30 passos',
  color: AppColors.ember,
  art: _art,
  done: done,
  daily: daily,
  onTap: onTap ?? () {},
);

void main() {
  testWidgets('the first one leads, the rest follow', (tester) async {
    final opened = <String>[];
    await tester.pumpWidget(
      _app(
        HomePathList(
          items: [
            _item('Fornalha', onTap: () => opened.add('a')),
            _item('Leitura', onTap: () => opened.add('b')),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Fornalha'), findsOneWidget);
    expect(find.text('Abrir'), findsOneWidget);
    await tester.tap(find.text('Fornalha'));
    // Os de baixo levam o número do dia (a cena do herói é o 1).
    await tester.tap(find.text('3. Leitura'));
    expect(opened, ['a', 'b']);
  });

  testWidgets('folds past five and opens the rest', (tester) async {
    await tester.pumpWidget(
      _app(HomePathList(items: [for (var i = 0; i < 7; i++) _item('i$i')])),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('7. i5'), findsNothing);
    await tester.ensureVisible(find.text('Ver mais · 2'));
    await tester.pump();
    await tester.tap(find.text('Ver mais · 2'));
    await tester.pump();
    expect(find.text('7. i5'), findsOneWidget);
    expect(find.text('8. i6'), findsOneWidget);
  });

  testWidgets('a done item promises no steps and does not lead', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(HomePathList(items: [_item('Fornalha', done: true)])),
    );
    expect(find.textContaining('passos', findRichText: true), findsNothing);
    expect(find.text('Abrir'), findsNothing);
    expect(find.text('2. Fornalha'), findsOneWidget);
  });

  testWidgets('lanterns count the scene and the daily paths', (tester) async {
    Widget list({required bool done}) => _app(
      HomePathList(
        sceneDone: true,
        items: [
          _item('Fornalha', daily: true, done: done),
          _item('Baú', daily: false),
        ],
      ),
    );
    await tester.pumpWidget(list(done: false));
    expect(find.text('1 de 2 caminhos feitos hoje'), findsOneWidget);
    expect(find.text('Tudo feito por hoje'), findsNothing);
    // Feito agora: a última lanterna acende e o clarão corre sem erro.
    await tester.pumpWidget(list(done: true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tudo feito por hoje'), findsOneWidget);
  });

  testWidgets('under the hero nothing leads and long text is not cut', (
    tester,
  ) async {
    // Largura do Redmi Note 8, o aparelho onde os títulos cortavam.
    tester.view.physicalSize = const Size(393, 851);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final opened = <String>[];
    await tester.pumpWidget(
      _app(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: HomePathList(
            underHero: true,
            items: [
              _item('Você aguenta o calor?', kind: 'Fornalha'),
              _item(
                'Revisar erros',
                daily: false,
                onTap: () => opened.add('extra'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Abrir'), findsNothing);
    // Numerado na ordem do dia: a cena do herói é o 1.
    expect(find.text('2. Fornalha'), findsOneWidget);
    final title = tester.renderObject<RenderParagraph>(
      find.text('Você aguenta o calor?'),
    );
    expect(title.didExceedMaxLines, isFalse);
    // O convite vem depois das metas do dia e não promete passos.
    expect(
      tester.getTopLeft(find.text('3. Revisar erros')).dy,
      greaterThan(tester.getBottomLeft(find.text('Você aguenta o calor?')).dy),
    );
    expect(find.textContaining('passos', findRichText: true), findsOneWidget);
    await tester.tap(find.text('3. Revisar erros'));
    expect(opened, ['extra']);
  });

  testWidgets('each item is a card of its own', (tester) async {
    await tester.pumpWidget(
      _app(
        HomePathList(
          underHero: true,
          items: [
            _item('Fornalha'),
            _item('Leitura'),
            _item('Revisar erros', daily: false),
            _item('Advento', daily: false),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    Rect cardOf(String title) => tester.getRect(
      find
          .ancestor(
            of: find.text(title),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.decoration is BoxDecoration &&
                  (w.decoration as BoxDecoration).border != null,
            ),
          )
          .first,
    );
    final cards = [
      for (final t in [
        '2. Fornalha',
        '3. Leitura',
        '4. Revisar erros',
        '5. Advento',
      ])
        cardOf(t),
    ];
    for (var i = 1; i < cards.length; i++) {
      expect(cards[i].top - cards[i - 1].bottom, closeTo(10, 0.01));
    }
    // Um card só segura o título e todos os itens.
    // O de fora vem primeiro na árvore; os de dentro são do Explorar.
    final outer = tester.getRect(find.byType(GlassCard).first);
    expect(
      outer.contains(tester.getCenter(find.text('AINDA PELO CAMINHO'))),
      isTrue,
    );
    for (final c in cards) {
      expect(outer.top < c.top && outer.bottom > c.bottom, isTrue);
    }
  });

  testWidgets('reduced motion shows everything and stands still', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      _app(HomePathList(items: [_item('a'), _item('b')])),
    );
    // Só assenta se nada ficar rodando.
    await tester.pumpAndSettle();
    expect(find.text('3. b').hitTestable(), findsOneWidget);
  });

  testWidgets('group counts me from the device before the sync', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        HomeGroupPulse(
          groupName: 'Célula',
          members: const [
            RoomMember(uid: 'a', name: 'Ana', steps: 0),
            RoomMember(uid: 'b', name: 'Beto', steps: 0, isUser: true),
            RoomMember(uid: 'c', name: 'Carla', steps: 0),
          ],
          iWalkedToday: true,
          onTap: () {},
        ),
      ),
    );
    expect(find.text('1 de 3 já caminharam hoje'), findsOneWidget);
  });
}
