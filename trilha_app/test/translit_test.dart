import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/utils/translit.dart';

void main() {
  test('STEP syllables become one word with the stress marked', () {
    expect(readableTranslit('ye.Hi'), 'yehí');
    expect(readableTranslit("'E.lo.Him"), 'elohím');
    expect(readableTranslit('vai.Yo.mer'), 'vaiyómer');
  });

  test('lexicon form without stress just joins', () {
    expect(readableTranslit('ha.yah'), 'hayah');
    expect(readableTranslit('e.lo.him'), 'elohim');
  });

  test('maqaf hyphen and leading aleph go away', () {
    expect(readableTranslit('vay.hi-'), 'vayhi');
    expect(readableTranslit("'or"), 'or');
    expect(readableTranslit("ba.'a.Retz"), 'baʼarétz');
    expect(readableTranslit('Mo.Sheh'), 'moshéh');
  });

  test('Greek from TAGNT stays as is', () {
    expect(readableTranslit('Iēsou'), 'Iēsou');
    expect(readableTranslit('Biblos'), 'Biblos');
    expect(readableTranslit(''), '');
  });
}
