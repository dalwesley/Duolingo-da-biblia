import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/widgets/stage_lead_text.dart';

void main() {
  const mt6 =
      'Por isso, eu digo a vocês: não fiquem ansiosos pela vida, quanto ao que '
      'comerão ou beberão, nem pelo seu corpo, quanto ao que vestirão. Não é a '
      'vida mais do que o alimento, e o corpo é mais do que as vestes? Observem '
      'as aves do céu: não semeiam, não colhem, nem ajuntam em celeiros; '
      'contudo, o seu Pai celestial as sustenta. Não têm vocês muito mais valor '
      'do que elas? E qual de vocês, por mais que se preocupe, pode acrescentar '
      'um côvado à duração da sua vida? E quanto à roupa, por que vocês estão '
      'ansiosos?';

  test('texto curto fica inteiro', () {
    expect(
      StageLeadText.leadOf('No princípio, criou Deus os céus e a terra.'),
      isNull,
    );
  });

  test('texto longo abre em frases inteiras, perto do alvo', () {
    final lead = StageLeadText.leadOf(mt6)!;
    expect(lead.length, lessThan(340));
    expect(lead.length, greaterThan(110));
    expect(mt6.startsWith(lead.replaceAll(RegExp(r'\s?…$'), '')), isTrue);
    expect(lead, endsWith('…'));
    // Para no fim de uma frase, não no meio dela.
    expect(lead, endsWith('vestes? …'));
  });

  test('sem fim de frase corta na palavra', () {
    final words = List.filled(120, 'palavra').join(' ');
    final lead = StageLeadText.leadOf(words)!;
    expect(lead.length, lessThanOrEqualTo(242));
    expect(lead.endsWith('palavra…'), isTrue);
  });
}
