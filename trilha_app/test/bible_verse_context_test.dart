import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/widgets/bible_verse_context.dart';

void main() {
  test(
    'content words: nouns, verbs, adjectives; proper names left to Atlas',
    () {
      // Hebraico (OSHB): língua + partes por "/".
      expect(isContentMorph('Hc/Vqw3ms'), isTrue); // e disse
      expect(isContentMorph('HR/Ncfsc/Sp2ms'), isTrue); // da tua terra
      expect(isContentMorph('HNpt'), isTrue); // SENHOR
      expect(isContentMorph('HNpm'), isFalse); // Abrão
      expect(isContentMorph('HTd/Ngmsa'), isFalse); // o cananeu
      expect(isContentMorph('HR'), isFalse); // para
      expect(isContentMorph('HTr'), isFalse); // que
      expect(isContentMorph('AAamsa'), isTrue); // aramaico, adjetivo
      // Grego (Robinson).
      expect(isContentMorph('V-AAI-3S'), isTrue);
      expect(isContentMorph('N-NSM-T'), isTrue); // Deus
      expect(isContentMorph('N-ASF'), isTrue);
      expect(isContentMorph('A-ASF'), isTrue);
      expect(isContentMorph('N-NSM-P'), isFalse); // pessoa
      expect(isContentMorph('N-GSF-L'), isFalse); // lugar
      expect(isContentMorph('N-PRI'), isFalse); // nome indeclinável
      expect(isContentMorph('ADV'), isFalse);
      expect(isContentMorph('CONJ'), isFalse);
      expect(isContentMorph('T-NSM'), isFalse);
      expect(isContentMorph('P-GSM'), isFalse);
      expect(isContentMorph(''), isFalse);
    },
  );

  test('short sense: first numbered line, name meaning, gloss fallback', () {
    expect(
      shortSense('1) dizer, falar, proferir\n1a) (Qal) dizer'),
      'dizer, falar, proferir',
    );
    expect(
      shortSense(': país/campo\n1) terra, solo\n1a) terra'),
      'terra, solo',
    );
    expect(
      shortSense('Jeová = "o Ser existente"\n1) o nome próprio'),
      'o Ser existente',
    );
    expect(shortSense('', fallback: ['terra: país', 'terra']), 'terra, país');
  });
}
