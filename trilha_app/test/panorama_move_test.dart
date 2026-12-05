import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/data/entry_trails.dart';
import 'package:trilha_app/models/trail.dart';
import 'package:trilha_app/utils/panorama_move.dart';
import 'package:trilha_app/utils/plus_access.dart';

Trail trail(
  String slug, {
  String? collection,
  String realm = 'antigo-testamento',
  String category = 'pentateuco',
  int order = 1,
  required List<(String, String)> scenes,
}) => Trail.fromJson({
  'slug': slug,
  'title': slug,
  'description': '',
  'icon': '',
  'order': order,
  'comingSoon': false,
  'color': '#000000',
  'realm': realm,
  'category': category,
  'collection': ?collection,
  'modules': [
    {
      'title': 'm',
      'icon': 'zap',
      'missions': [
        for (final (s, ref) in scenes)
          {
            'slug': s,
            'title': s,
            'type': 'lesson',
            'questions': const [],
            'hookRef': ref,
          },
      ],
    },
  ],
});

void main() {
  final panorama = trail(
    'genesis-1-11',
    collection: 'panorama',
    scenes: [
      ('gen-01', 'Gênesis 1:1–2'),
      ('gen-02', 'Gênesis 3:6'),
      ('gen-03', 'Gênesis 9:13'),
    ],
  );
  final genesisCap = trail(
    'genesis-cap',
    order: 1,
    scenes: [('gnc-01', 'Gênesis 1:26–31'), ('gnc-02', 'Gênesis 9:1–17')],
  );
  final exodoCap = trail(
    'exodo-cap',
    order: 2,
    scenes: [('exc-01', 'Êxodo 3:1–6')],
  );
  final exodoPanorama = trail(
    'exodo',
    collection: 'panorama',
    order: 3,
    scenes: [('ex-01', 'Êxodo 3:5'), ('ex-02', 'Êxodo 14:21')],
  );
  final all = [panorama, genesisCap, exodoCap, exodoPanorama];

  test('Panorama pede o Plus; o cap não', () {
    expect(PlusAccess.trailInPlus(panorama), isTrue);
    expect(PlusAccess.trailInPlus(genesisCap), isFalse);
  });

  test('livro da referência sem acento, com número', () {
    expect(PanoramaMove.bookOf('1 Coríntios 13:2'), '1 corintios');
    expect(PanoramaMove.bookOf('Oséias 2:1'), PanoramaMove.bookOf('Oseias 6'));
    expect(PanoramaMove.bookOf('Gênesis 2–3'), 'genesis');
    expect(PanoramaMove.bookOf(null), isNull);
  });

  test('no meio do Panorama sem Plus: aviso com o cap do livro', () {
    final moves = PanoramaMove.pending(
      trails: all,
      completed: const ['gen-01'],
      clearedTrailModes: const {},
      noticed: const {},
    );
    expect(moves.single.from.slug, 'genesis-1-11');
    expect(moves.single.to.slug, 'genesis-cap');
  });

  test('não começada, terminada ou já avisada: sem aviso', () {
    List<PanoramaMove> run(List<String> done, Set<String> noticed) =>
        PanoramaMove.pending(
          trails: all,
          completed: done,
          clearedTrailModes: const {},
          noticed: noticed,
        );
    expect(run(const [], const {}), isEmpty);
    expect(run(const ['gen-01', 'gen-02', 'gen-03'], const {}), isEmpty);
    expect(run(const ['gen-01'], const {'genesis-1-11'}), isEmpty);
  });

  test('cap do livro trancado: segue pelo que o trava', () {
    final moves = PanoramaMove.pending(
      trails: all,
      completed: const ['ex-01'],
      clearedTrailModes: const {},
      noticed: const {},
    );
    expect(moves.single.from.slug, 'exodo');
    expect(moves.single.to.slug, 'genesis-cap');
  });

  test('cena por empréstimo não conta como começar o Panorama', () {
    final moves = PanoramaMove.pending(
      trails: all,
      completed: const ['gen-01'],
      clearedTrailModes: const {},
      noticed: const {},
      borrowed: const ['gen-01'],
    );
    expect(moves, isEmpty);
  });

  test('com trilha grátis na vaga, o aviso manda para ela', () {
    final moves = PanoramaMove.pending(
      trails: all,
      completed: const ['gen-01'],
      clearedTrailModes: const {},
      noticed: const {},
      principal: exodoCap,
    );
    expect(moves.single.to.slug, 'exodo-cap');
  });

  test('trilhas de entrada seguem de graça pelo cap', () {
    expect(EntryTrails.freeContinuesTo.values, everyElement(endsWith('-cap')));
    expect(
      EntryTrails.freeContinuesTo.keys.toSet(),
      EntryTrails.continuesTo.keys.toSet(),
    );
  });
}
