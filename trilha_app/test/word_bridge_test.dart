import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/l10n/app_language.dart';
import 'package:trilha_app/models/difficulty.dart';
import 'package:trilha_app/models/trail.dart';
import 'package:trilha_app/services/session_composer.dart';
import 'package:trilha_app/theme/app_theme.dart';
import 'package:trilha_app/widgets/exercise_panel.dart';

Map<String, dynamic> _bridgeJson({Object? link}) => {
  'id': 'wb',
  'type': 'connect',
  'prompt': 'Que palavra volta de um texto para o outro?',
  'passageA': {
    'ref': 'Gênesis 3:8',
    'text':
        'E ouviram a voz do Senhor Deus, que andava no jardim à viração da '
        'tarde; e Adão e sua mulher se esconderam da presença do Senhor Deus '
        'entre as árvores do jardim.',
  },
  'passageB': {
    'ref': 'Levítico 26:12',
    'text':
        'Andarei entre vocês, serei o vosso Deus, e vocês serão o meu povo.',
  },
  'options': [
    {'id': 'a', 'text': 'Deus anda com o povo'},
    {'id': 'b', 'text': 'Deus some'},
    {'id': 'c', 'text': 'O povo foge'},
  ],
  'correctAnswer': 'a',
  'link':
      link ??
      {
        'a': ['voz', 'andava', 'esconderam'],
        'b': ['Andarei', 'serei', 'povo'],
        'answer': [1, 0],
        'why': 'O Deus que andava no jardim promete andar no meio do povo.',
      },
};

final _pairsJson = <String, dynamic>{
  'id': 'pairs',
  'type': 'connect',
  'prompt': 'Ligue cada pessoa ao que o texto conta dela',
  'options': [
    {'id': 'a', 'text': 'Uma promessa que passa adiante'},
    {'id': 'b', 'text': 'Outra coisa'},
    {'id': 'c', 'text': 'Mais outra'},
  ],
  'correctAnswer': 'a',
  'pairs': [
    {'left': 'Abraão', 'right': 'sai da sua terra'},
    {'left': 'Jacó', 'right': 'recebe o nome Israel'},
    {'left': 'José', 'right': 'é vendido pelos irmãos'},
  ],
};

void main() {
  group('Ponte de palavras (modelo)', () {
    test('link válido vira ponte de palavras', () {
      final ex = Exercise.fromJson(_bridgeJson());
      expect(ex.type, ExerciseType.connect);
      expect(ex.isWordBridge, isTrue);
      expect(ex.resolvedCorrectAnswer, '1:0');
      expect(ex.checkAnswer('1:0'), isTrue);
      expect(ex.checkAnswer('0:0'), isFalse);
      expect(ex.checkAnswer('a'), isFalse);
      expect(ex.revealText, 'andava — Andarei');
      expect(ex.labelForAnswer('0:2'), 'voz — povo');
    });

    test('link quebrado cai nas ideias de sempre', () {
      for (final bad in [
        {
          'a': ['voz'],
          'b': ['Andarei', 'povo'],
          'answer': [0, 0],
        },
        {
          'a': ['voz', 'andava'],
          'b': ['Andarei', 'povo'],
          'answer': [2, 0],
        },
        {
          'a': ['voz', 'andava'],
          'b': ['Andarei', 'povo'],
        },
        'texto',
      ]) {
        final ex = Exercise.fromJson(_bridgeJson(link: bad));
        expect(ex.isWordBridge, isFalse, reason: '$bad');
        expect(ex.checkAnswer('a'), isTrue);
      }
    });

    test('pares do banco (connect) viram Ligar pares', () {
      final ex = Exercise.fromJson(_pairsJson);
      expect(ex.type, ExerciseType.match);
      expect(ex.matchLeft.map((o) => o.text), ['Abraão', 'Jacó', 'José']);
      expect(ex.correctPairs, {'l0': 'r0', 'l1': 'r1', 'l2': 'r2'});
      expect(ex.checkAnswer('l0:r0,l1:r1,l2:r2'), isTrue);
      expect(ex.checkAnswer('l0:r1,l1:r0,l2:r2'), isFalse);
    });

    test('um par só não basta: segue connect', () {
      final ex = Exercise.fromJson({
        ..._pairsJson,
        'pairs': [
          {'left': 'Abraão', 'right': 'sai da sua terra'},
        ],
      });
      expect(ex.type, ExerciseType.connect);
      expect(ex.correctPairs, isEmpty);
    });
  });

  const sizes = <(String, Size, double)>[
    ('pequeno', Size(320, 568), 1.0),
    ('redmi', Size(393, 780), 1.0),
    ('texto grande', Size(393, 780), 1.4),
  ];

  Future<void> pump(
    WidgetTester tester,
    Size size,
    double scale,
    Exercise ex, {
    String? selected,
    bool? correct,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            body: ExercisePanel(
              exercise: ex,
              selected: selected,
              isCorrect: correct,
              showFeedback: correct != null,
              onSelect: (_) {},
              index: 1,
              total: 6,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
  }

  for (final (label, size, scale) in sizes) {
    for (final (state, selected, correct) in const [
      ('aberto', null, null),
      ('certo', '1:0', true),
      ('errado', '0:2', false),
    ]) {
      testWidgets('ponte $state ($label)', (tester) async {
        await pump(
          tester,
          size,
          scale,
          Exercise.fromJson(_bridgeJson()),
          selected: selected,
          correct: correct,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('pares aberto ($label)', (tester) async {
      await pump(tester, size, scale, Exercise.fromJson(_pairsJson));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('ponte: tocar uma palavra em cada texto envia "i:j"', (
    tester,
  ) async {
    String? sent;
    tester.view.physicalSize = const Size(393, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: Scaffold(
          body: ExercisePanel(
            exercise: Exercise.fromJson(_bridgeJson()),
            selected: null,
            isCorrect: null,
            showFeedback: false,
            onSelect: (a) => sent = a,
            index: 1,
            total: 6,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('andava'));
    await tester.pump();
    await tester.tap(find.text('Andarei'));
    await tester.pump();
    await tester.tap(find.text('Verificar'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(sent, '1:0');
  });

  testWidgets('pares: arrastar o selo até o pergaminho carimba', (
    tester,
  ) async {
    final ex = Exercise.fromJson(_pairsJson);
    String? sent;
    tester.view.physicalSize = const Size(393, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: Scaffold(
          body: ExercisePanel(
            exercise: ex,
            selected: null,
            isCorrect: null,
            showFeedback: false,
            onSelect: (a) => sent = a,
            index: 1,
            total: 6,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    Future<void> drag(String from, String to) async {
      final g = await tester.startGesture(tester.getCenter(find.text(from)));
      await tester.pump(const Duration(milliseconds: 50));
      final target = tester.getCenter(find.text(to));
      await g.moveTo(Offset.lerp(tester.getCenter(find.text(from)), target, 0.5)!);
      await tester.pump(const Duration(milliseconds: 50));
      await g.moveTo(target);
      await tester.pump(const Duration(milliseconds: 50));
      await g.up();
      for (var k = 0; k < 4; k++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
    }

    await drag('Abraão', 'sai da sua terra');
    await drag('Jacó', 'recebe o nome Israel');
    await drag('José', 'é vendido pelos irmãos');
    await tester.tap(find.text('Verificar'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(sent, isNotNull);
    expect(ex.checkAnswer(sent!), isTrue);
  });

  testWidgets('pares: no erro, o par certo fica e o errado volta', (
    tester,
  ) async {
    final ex = Exercise.fromJson(_pairsJson);
    String? sent;
    String? selected;
    bool? correct;
    late StateSetter setOuter;
    tester.view.physicalSize = const Size(393, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: StatefulBuilder(
          builder: (context, setState) {
            setOuter = setState;
            return Scaffold(
              body: ExercisePanel(
                exercise: ex,
                selected: selected,
                isCorrect: correct,
                showFeedback: correct != null,
                onSelect: (a) => sent = a,
                index: 1,
                total: 6,
              ),
            );
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    Future<void> link(String l, String r) async {
      await tester.tap(find.text(l));
      await tester.pump();
      await tester.tap(find.text(r));
      await tester.pump();
    }

    // Desfazer: tocar no par o tira.
    await link('Abraão', 'recebe o nome Israel');
    await tester.tap(find.text('Abraão'));
    await tester.pump();
    await link('Abraão', 'sai da sua terra');
    await link('Jacó', 'é vendido pelos irmãos');
    await link('José', 'recebe o nome Israel');
    await tester.tap(find.text('Verificar'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(sent, isNotNull);
    expect(ex.checkAnswer(sent!), isFalse);
    expect(sent!.split(','), contains('l0:r0'));

    setOuter(() {
      selected = sent;
      correct = false;
    });
    await tester.pump(const Duration(milliseconds: 300));
    setOuter(() {
      selected = null;
      correct = null;
    });
    for (var k = 0; k < 8; k++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    // Abraão ficou travado; Jacó e José voltaram e o Verificar espera.
    sent = null;
    await tester.tap(find.text('Abraão'));
    await tester.pump();
    await link('Jacó', 'recebe o nome Israel');
    await link('José', 'é vendido pelos irmãos');
    await tester.tap(find.text('Verificar'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(sent, isNotNull);
    expect(ex.checkAnswer(sent!), isTrue);
  });

  group('Passo 2 (Interpretação)', () {
    Map<String, dynamic> askJson() => _bridgeJson(
      link: {
        'a': ['voz', 'andava', 'esconderam'],
        'b': ['Andarei', 'serei', 'povo'],
        'answer': [1, 0],
        'why': 'O Deus que andava no jardim promete andar no meio do povo.',
        'ask': true,
      },
    );

    test('resposta junta a ponte e a opção', () {
      final ex = Exercise.fromJson(askJson());
      expect(ex.bridgeAsks, isTrue);
      expect(ex.resolvedCorrectAnswer, '1:0/a');
      expect(ex.checkAnswer('1:0/a'), isTrue);
      expect(ex.checkAnswer('1:0/b'), isFalse);
      expect(ex.checkAnswer('1:0'), isFalse);
      expect(ex.revealText, 'andava — Andarei\nDeus anda com o povo');
      expect(ex.labelForAnswer('1:0/b'), 'andava — Andarei\nDeus some');
      expect(ex.statType, 'link');
    });

    testWidgets('ponte certa abre a pergunta; a opção completa o envio', (
      tester,
    ) async {
      String? sent;
      tester.view.physicalSize = const Size(393, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: Scaffold(
            body: ExercisePanel(
              exercise: Exercise.fromJson(askJson()),
              selected: null,
              isCorrect: null,
              showFeedback: false,
              onSelect: (a) => sent = a,
              index: 1,
              total: 6,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Deus some'), findsNothing);
      await tester.tap(find.text('andava'));
      await tester.pump();
      await tester.tap(find.text('Andarei'));
      await tester.pump();
      await tester.tap(find.text('Verificar'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(sent, isNull);
      expect(find.text('O que essa ponte mostra?'), findsOneWidget);
      await tester.tap(find.text('Deus anda com o povo'));
      await tester.pump();
      await tester.tap(find.text('Verificar'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(sent, '1:0/a');
    });

    testWidgets('ponte errada já é o erro, sem passo 2', (tester) async {
      String? sent;
      tester.view.physicalSize = const Size(393, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: Scaffold(
            body: ExercisePanel(
              exercise: Exercise.fromJson(askJson()),
              selected: null,
              isCorrect: null,
              showFeedback: false,
              onSelect: (a) => sent = a,
              index: 1,
              total: 6,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('voz'));
      await tester.pump();
      await tester.tap(find.text('povo'));
      await tester.pump();
      await tester.tap(find.text('Verificar'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(sent, '0:2');
    });

    testWidgets('errou só o passo 2: a ponte fica e volta a escolha', (
      tester,
    ) async {
      final ex = Exercise.fromJson(askJson());
      String? sent;
      String? selected;
      bool? correct;
      late StateSetter setOuter;
      tester.view.physicalSize = const Size(393, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: StatefulBuilder(
            builder: (context, setState) {
              setOuter = setState;
              return Scaffold(
                body: ExercisePanel(
                  exercise: ex,
                  selected: selected,
                  isCorrect: correct,
                  showFeedback: correct != null,
                  onSelect: (a) => sent = a,
                  index: 1,
                  total: 6,
                ),
              );
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      setOuter(() {
        selected = '1:0/b';
        correct = false;
      });
      await tester.pump(const Duration(milliseconds: 300));
      setOuter(() {
        selected = null;
        correct = null;
      });
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('O que essa ponte mostra?'), findsOneWidget);
      await tester.tap(find.text('Deus anda com o povo'));
      await tester.pump();
      await tester.tap(find.text('Verificar'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(sent, '1:0/a');
    });

    for (final (label, size, scale) in sizes) {
      testWidgets('passo 2 aberto e errado ($label)', (tester) async {
        await pump(
          tester,
          size,
          scale,
          Exercise.fromJson(askJson()),
          selected: '1:0/b',
          correct: false,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Banco (SessionComposer)', () {
    BankQuestion bank(Map<String, dynamic> extra) => BankQuestion.fromJson({
      'id': 'gn-x-pro-connect',
      'trail': 'genesis-1-11',
      'difficulty': 'profundezas',
      'section': 'x',
      'type': 'connect',
      'question': 'O que liga os dois?',
      'options': [
        {'id': 'a', 'text': 'Deus anda com o povo'},
        {'id': 'b', 'text': 'Deus some'},
        {'id': 'c', 'text': 'O povo foge'},
      ],
      'correctOptionId': 'a',
      'feedbackCorrect': 'Isso.',
      'feedbackWrong': {'b': 'Não.', 'c': 'Não.'},
      'passageA': _bridgeJson()['passageA'],
      'passageB': _bridgeJson()['passageB'],
      ...extra,
    });

    test('link do banco chega ao exercício (e volta no cache)', () {
      final bq = bank({'link': _bridgeJson()['link']});
      final again = BankQuestion.fromJson(bq.toJson());
      final ex = SessionComposer.fromBankQuestion(again);
      expect(ex.isWordBridge, isTrue);
      expect(ex.checkAnswer('1:0'), isTrue);
    });

    test('pares do banco viram Ligar pares', () {
      final bq = bank({'pairs': _pairsJson['pairs']});
      final ex = SessionComposer.fromBankQuestion(
        BankQuestion.fromJson(bq.toJson()),
      );
      expect(ex.type, ExerciseType.match);
      expect(ex.statType, 'pairs');
      expect(ex.checkAnswer('l0:r0,l1:r1,l2:r2'), isTrue);
    });

    test('Fornalha fica com as ideias de sempre', () {
      final ex = SessionComposer.fromBankQuestion(
        bank({'link': _bridgeJson()['link'], 'pairs': _pairsJson['pairs']}),
        newConnect: false,
      );
      expect(ex.type, ExerciseType.connect);
      expect(ex.isWordBridge, isFalse);
      expect(ex.checkAnswer('a'), isTrue);
    });

    test('sem os campos novos, nada muda', () {
      final ex = SessionComposer.fromBankQuestion(bank({}));
      expect(ex.type, ExerciseType.connect);
      expect(ex.isWordBridge, isFalse);
      expect(ex.statType, 'connect');
    });
  });
}
