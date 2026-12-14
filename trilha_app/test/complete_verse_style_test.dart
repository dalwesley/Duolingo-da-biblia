import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/l10n/app_language.dart';
import 'package:trilha_app/models/trail.dart';
import 'package:trilha_app/theme/app_theme.dart';
import 'package:trilha_app/widgets/exercise_panel.dart';

void main() {
  const verse =
      'No princípio, Deus criou os céus e a terra. A terra, porém, estava sem forma e vazia; havia trevas sobre a face do abismo, e o Espírito de Deus pairava sobre as águas.';

  const exercise = Exercise(
    id: 'genesis-1-11-sem-gen-01-criador-02',
    type: ExerciseType.tap,
    prompt: 'Complete Gênesis 1:1–2',
    correctAnswer: 'a',
    reference: 'Gênesis 1:1-2',
    passageText: verse,
    template:
        'No princípio, Deus criou os céus e a terra. A terra, porém, estava sem forma e vazia; havia ___ sobre a face do abismo, e o Espírito de Deus pairava sobre as águas.',
    options: [
      QuestionOption(id: 'a', text: 'trevas'),
      QuestionOption(id: 'b', text: 'águas'),
      QuestionOption(id: 'c', text: 'Espírito'),
    ],
  );

  testWidgets('filled cloze word is a chip in the verse at the same size', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 800,
            child: ExercisePanel(
              exercise: exercise,
              selected: 'a',
              isCorrect: null,
              showFeedback: false,
              onSelect: (_) {},
              index: 4,
              total: 6,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final rich = tester.widget<RichText>(
      find.byWidgetPredicate((widget) {
        if (widget is! RichText) return false;
        final plain = widget.text.toPlainText();
        return plain.contains('havia') && plain.contains('sobre a face');
      }),
    );
    // Text.rich embrulha o nosso span no estilo padrão: o do verso é o filho.
    final root = rich.text as TextSpan;
    final runStyle = (root.children!.first as TextSpan).style;
    var sawWidgetSpan = false;
    rich.text.visitChildren((span) {
      if (span is WidgetSpan) sawWidgetSpan = true;
      return true;
    });

    // A mesma palavra também está no banco; aqui só a de dentro do verso.
    final filled = tester.widget<Text>(
      find.descendant(of: find.byWidget(rich), matching: find.text('trevas')),
    );
    final filledStyle = filled.style;

    expect(runStyle, isNotNull);
    expect(filledStyle, isNotNull);
    // A palavra posta é uma pílula dentro do versículo (mesma peça da
    // palavra tocada), no mesmo corpo e família do texto.
    expect(sawWidgetSpan, isTrue);
    expect(filledStyle!.fontSize, 24);
    expect(filledStyle.fontSize, runStyle!.fontSize);
    // Mesma família (o nome leva o peso: a peça vem em negrito).
    expect(
      filledStyle.fontFamily!.split('_').first,
      runStyle.fontFamily!.split('_').first,
    );
    // Escolhida em ouro.
    expect(filledStyle.color, AppRoles.action);
    expect(
      filledStyle.decoration ?? TextDecoration.none,
      TextDecoration.none,
    );
  });
}
