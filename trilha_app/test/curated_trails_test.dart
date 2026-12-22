import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/data/curated_trails.dart';
import 'package:trilha_app/data/trail_art.dart';
import 'package:trilha_app/models/trail.dart';
import 'package:trilha_app/models/trail_catalog.dart';
import 'package:trilha_app/utils/plus_access.dart';
import 'package:trilha_app/utils/trail_progress.dart';

/// A Promessa como vem do Firestore (content_trails/a-promessa), resumida.
Trail _promiseFixture() {
  Map<String, dynamic> scene(String slug, String trail, String origin) => {
    'slug': slug,
    'title': slug,
    'type': 'lesson',
    'hookRef': 'Gênesis 12:1–3',
    'bankTrailSlug': trail,
    'bankSection': origin,
  };
  return Trail.fromJson({
    'slug': CuratedTrails.promiseSlug,
    'title': 'A Promessa',
    'description': '',
    'icon': '✨',
    'realm': 'antigo-testamento',
    'category': 'promessa-cumprimento',
    'modules': [
      {
        'title': 'A promessa feita',
        'icon': '⭐',
        'missions': [
          scene('promessa-01', 'genesis-12-50', 'gen12-01-chamado'),
          scene('promessa-02', 'genesis-12-50', 'gen12-04-alianca-estrelas'),
          scene('promessa-03', 'genesis-12-50', 'gen12-09-moria'),
        ],
      },
      {
        'title': 'A promessa cumprida',
        'icon': '✝️',
        'missions': [
          scene('promessa-12', 'galatas', 'gl-02-fe'),
          {
            'slug': CuratedTrails.synthesisSlug,
            'title': 'Travessia',
            'type': 'boss',
            'bankTrailSlug': CuratedTrails.promiseSlug,
            'bankSection': CuratedTrails.synthesisSlug,
          },
        ],
      },
    ],
  });
}

void main() {
  group('Culpa e perdão', _guiltTests);
  group('Trilhas dos Temas', _secondTrailTests);
  final promise = _promiseFixture();
  setUp(() => CuratedTrails.attach([promise]));

  test('origens vêm das cenas emprestadas do catálogo', () {
    expect(CuratedTrails.origins, {
      'promessa-01': 'gen12-01-chamado',
      'promessa-02': 'gen12-04-alianca-estrelas',
      'promessa-03': 'gen12-09-moria',
      'promessa-12': 'gl-02-fe',
    });
    // A travessia usa o banco da própria trilha: não é cena emprestada.
    expect(CuratedTrails.originOf(CuratedTrails.synthesisSlug), isNull);
    expect(CuratedTrails.promiseBlocks.map((b) => b.scenes.length), [3, 1]);
  });

  test('sem a trilha no catálogo, nada de origem nem mapa', () {
    CuratedTrails.attach(const []);
    expect(CuratedTrails.origins, isEmpty);
    expect(CuratedTrails.promiseBlocks, isEmpty);
  });

  test('fica no card Promessa e cumprimento, do Plus desde a 1ª cena', () {
    expect(promise.journey, TrailJourney.promessaCumprimento);
    expect(PlusAccess.trailIsPlus(promise), isTrue);
    expect(PlusAccess.missionNeedsPlus(promise, 'promessa-01'), isTrue);
    expect(PlusAccess.missionNeedsPlus(promise, 'promessa-02'), isTrue);
  });

  test('a cena curada e a de origem contam uma pela outra', () {
    expect(CuratedTrails.linkedScenes('promessa-03'), {'gen12-09-moria'});
    expect(CuratedTrails.linkedScenes('gen12-09-moria'), {'promessa-03'});
    expect(CuratedTrails.linkedScenes('gen12-02-egito-e-lot'), isEmpty);
  });

  test('a cena mostra a pintura da origem', () {
    expect(
      TrailArt.ofScene(CuratedTrails.promiseSlug, 'promessa-01'),
      'assets/art/scene_gen12-01-chamado.jpg',
    );
  });

  test('mapa: erros do bloco pela seção de origem, não de outra cena', () {
    const mistakes = [
      'genesis-12-50-sem-gen12-09-moria-03',
      'genesis-12-50-cam-gen12-02-egito-e-lot-01',
      'exodo-pro-exo-07-sinai-05',
    ];
    final first = CuratedTrails.promiseBlocks.first.scenes.map(
      (m) => m.resolvedBankSection,
    );
    expect(CuratedTrails.mistakesFor(mistakes, first), [
      'genesis-12-50-sem-gen12-09-moria-03',
    ]);
  });
}

/// Culpa e perdão: trilha costurada de -cap, sem pintura própria.
void _guiltTests() {
  final guilt = Trail.fromJson({
    'slug': 'culpa-e-perdao',
    'title': 'Culpa e perdão',
    'description': '',
    'icon': '🕊️',
    'realm': 'vida-crista',
    'category': 'paz-no-dia',
    'modules': [
      {
        'title': 'O peso',
        'icon': '🌑',
        'missions': [
          {
            'slug': 'perdao-03',
            'title': 'Enquanto calei',
            'type': 'lesson',
            'hookRef': 'Salmos 32:1–11',
            'bankTrailSlug': 'salmos-cap',
            'bankSection': 'slc-30-bem-aventurado-o-perdoado',
          },
        ],
      },
    ],
  });

  test('cena emprestada sem pintura usa a do livro de origem', () {
    CuratedTrails.attach([guilt]);
    expect(CuratedTrails.originTrailOf('perdao-03'), 'salmos-cap');
    expect(
      TrailArt.ofScene('culpa-e-perdao', 'perdao-03'),
      TrailArt.of('salmos-cap'),
    );
    expect(TrailArt.of('salmos-cap'), isNotNull);
  });

  test('fica em Paz no dia, grátis e depois de Ansiedade', () {
    expect(guilt.journey, TrailJourney.pazNoDia);
    expect(PlusAccess.trailInPlus(guilt), isFalse);
  });
}

/// Como ler a Bíblia: segunda trilha de Entender a Bíblia, aberta só depois
/// dela (Entender a Bíblia é de um motivo só e não entra na fila do card).
void _secondTrailTests() {
  Trail trail(
    String slug,
    List<String> scenes, {
    String? unlockAfter,
    String category = 'entender-a-biblia',
    String realm = 'vida-crista',
  }) => Trail.fromJson({
    'slug': slug,
    'title': slug,
    'description': '',
    'icon': '📜',
    'realm': realm,
    'category': category,
    'unlockAfter': ?unlockAfter,
    'modules': [
      {
        'title': 'm',
        'icon': '📜',
        'missions': [
          for (final s in scenes)
            {'slug': s, 'title': s, 'type': 'lesson', 'hookRef': 'Salmos 1:1'},
        ],
      },
    ],
  });
  final entry = trail('entender-a-biblia', [
    'entrada-biblia-01',
    'entrada-biblia-02',
  ]);
  final howTo = trail('como-ler-a-biblia', [
    'ler-01',
  ], unlockAfter: 'entender-a-biblia');

  test('Como ler a Bíblia fica trancada até terminar Entender a Bíblia', () {
    final all = [entry, howTo];
    expect(howTo.journey, TrailJourney.entenderABiblia);
    expect(PlusAccess.trailInPlus(howTo), isFalse);
    expect(
      TrailProgress.blockingTrail(howTo, all, ['entrada-biblia-01'])?.slug,
      'entender-a-biblia',
    );
    expect(
      TrailProgress.blockingTrail(howTo, all, [
        'entrada-biblia-01',
        'entrada-biblia-02',
      ]),
      isNull,
    );
  });

  test('Os nomes de Deus fica trancada até terminar Conhecer a Deus', () {
    final knowGod = trail('conhecer-a-deus', [
      'entrada-deus-01',
      'entrada-deus-02',
    ], category: 'conhecer-a-deus');
    final names = trail(
      'os-nomes-de-deus',
      ['nomes-01'],
      unlockAfter: 'conhecer-a-deus',
      category: 'conhecer-a-deus',
    );
    final all = [knowGod, names];
    expect(names.journey, TrailJourney.conhecerADeus);
    expect(PlusAccess.trailInPlus(names), isFalse);
    expect(
      TrailProgress.blockingTrail(names, all, ['entrada-deus-01'])?.slug,
      'conhecer-a-deus',
    );
    expect(
      TrailProgress.blockingTrail(names, all, [
        'entrada-deus-01',
        'entrada-deus-02',
      ]),
      isNull,
    );
  });

  test('Os sete sinais abre o cartão Parábolas e milagres, no Plus', () {
    final signs = trail(
      'os-sete-sinais',
      ['sinais-01', 'sinais-02'],
      category: 'parabolas-milagres',
      realm: 'novo-testamento',
    );
    expect(signs.journey, TrailJourney.parabolasMilagres);
    expect(PlusAccess.trailInPlus(signs), isTrue);
    expect(TrailProgress.blockingTrail(signs, [signs], const []), isNull);
  });

  test('Gente falha que Deus usou abre o cartão Personagens, no Plus', () {
    final people = trail(
      'gente-falha',
      ['gente-01', 'gente-02'],
      category: 'personagens',
      realm: 'antigo-testamento',
    );
    expect(people.journey, TrailJourney.personagens);
    expect(PlusAccess.trailInPlus(people), isTrue);
    expect(TrailProgress.blockingTrail(people, [people], const []), isNull);
  });

  test('Palavras da fé abre o cartão Temas bíblicos, no Plus', () {
    final words = trail(
      'palavras-da-fe',
      ['pf-01', 'pf-02'],
      category: 'temas-biblicos',
      realm: 'novo-testamento',
    );
    expect(words.journey, TrailJourney.temasBiblicos);
    expect(PlusAccess.trailInPlus(words), isTrue);
    expect(TrailProgress.blockingTrail(words, [words], const []), isNull);
  });
}
