import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/data/atlas.dart';
import 'package:trilha_app/services/bible_service.dart';

void main() {
  late AtlasData data;

  setUpAll(() {
    data = AtlasData.parse(File('assets/data/atlas.json').readAsStringSync());
  });

  test('loads people and places with Portuguese names', () {
    expect(data.people.length, greaterThan(700));
    expect(data.places.length, greaterThan(400));
    expect(data['H0085']?.name, 'Abraão');
    expect(data['H0085']?.altNames, contains('Abrão'));
    expect(data['H3876G']?.name, 'Ló');
    expect(data['H7927G']?.isPlace, isTrue);
    expect(data['H7927G']?.lat, isNotNull);
  });

  test('Genesis 12:1-9 names Abram, Lot, Haran, Shechem', () {
    final found = data.inPassage(
      const BibleRef(bookIndex: 0, chapter: 12, verseStart: 1, verseEnd: 9),
    );
    final names = found.map((e) => e.name).toSet();
    expect(names, containsAll(['Abraão', 'Ló', 'Harã', 'Siquém', 'Betel']));
    expect(data.eraOf(found), 'origins');
  });

  test('a single verse and a whole chapter both resolve', () {
    expect(data.inVerse(0, 12, 6).map((e) => e.name), contains('Siquém'));
    final chapter = data.inPassage(const BibleRef(bookIndex: 0, chapter: 12));
    expect(chapter.length, greaterThanOrEqualTo(5));
  });

  test('family links point to loaded people', () {
    final abraham = data['H0085']!;
    expect(data[abraham.fatherId]?.name, 'Terá');
    expect(abraham.childIds.map((id) => data[id]?.name), contains('Isaque'));
  });

  test('reference codes round-trip', () {
    final code = AtlasRepository.code(42, 3, 16);
    final r = AtlasRepository.decode(code);
    expect((r.bookIndex, r.chapter, r.verse), (42, 3, 16));
  });
}
