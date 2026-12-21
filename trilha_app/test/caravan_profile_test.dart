import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/models/caravan_profile_prefs.dart';
import 'package:trilha_app/models/caravan_pilgrim_profile.dart';
import 'package:trilha_app/models/trail.dart';
import 'package:trilha_app/widgets/pilgrim_profile_sections.dart';

void main() {
  group('CaravanProfilePrefs', () {
    test('defaults: classic sections visible, former private ones hidden', () {
      const prefs = CaravanProfilePrefs();
      for (final s in CaravanProfileSection.values) {
        expect(prefs.isVisible(s), !s.optIn, reason: s.name);
      }
      expect(CaravanProfileSection.study.optIn, isTrue);
      expect(CaravanProfileSection.word.optIn, isTrue);
    });

    test('copyWithSection toggles one field', () {
      const prefs = CaravanProfilePrefs();
      final next = prefs.copyWithSection(CaravanProfileSection.bible, false);
      expect(next.isVisible(CaravanProfileSection.bible), isFalse);
      expect(next.isVisible(CaravanProfileSection.trails), isTrue);
    });

    test('shouldShow hides from others when off', () {
      final prefs = const CaravanProfilePrefs().copyWithSection(
        CaravanProfileSection.bible,
        false,
      );
      expect(
        prefs.shouldShow(CaravanProfileSection.bible, isOwner: false),
        isFalse,
      );
      expect(
        prefs.shouldShow(CaravanProfileSection.bible, isOwner: true),
        isTrue,
      );
    });

    test('cover numbers are always shown, even if hidden before', () {
      final prefs = CaravanProfilePrefs.fromMap({
        'ranking': false,
        'daysAsLeader': false,
        'accuracy': false,
      });
      for (final s in [
        CaravanProfileSection.ranking,
        CaravanProfileSection.daysAsLeader,
        CaravanProfileSection.accuracy,
      ]) {
        expect(prefs.shouldShow(s, isOwner: false), isTrue, reason: s.name);
      }
    });
  });

  group('CaravanPilgrimProfile accuracy', () {
    test('accuracyPercent from lifetime stats', () {
      const profile = CaravanPilgrimProfile(
        name: 'João',
        steps: 10,
        lifetimeQuestionsCorrect: 8,
        lifetimeQuestionsAnswered: 10,
      );
      expect(profile.accuracyPercent, 80);
    });

    test('featuredTrail prefers last scene, then open path', () {
      const genesis = CaravanTrailSnapshot(
        slug: 'genesis-1-11',
        title: 'Gênesis 1-11',
        missionsDone: 8,
        missionsTotal: 8,
      );
      const anxiety = CaravanTrailSnapshot(
        slug: 'ansiedade',
        title: 'Ansiedade',
        missionsDone: 2,
        missionsTotal: 5,
      );
      const sermon = CaravanTrailSnapshot(
        slug: 'sermao',
        title: 'Sermão do Monte',
        missionsDone: 1,
        missionsTotal: 8,
      );
      const profile = CaravanPilgrimProfile(
        name: 'João',
        steps: 10,
        lastTrailTitle: 'Gênesis 1-11',
        trails: [anxiety, genesis, sermon],
      );
      expect(profile.featuredTrail?.slug, 'genesis-1-11');
      expect(profile.otherOpenTrailCount, 2);
      expect(profile.restOpenTrails.map((t) => t.slug), [
        'ansiedade',
        'sermao',
      ]);

      const openOnly = CaravanPilgrimProfile(
        name: 'João',
        steps: 10,
        trails: [anxiety, sermon],
      );
      expect(openOnly.featuredTrail?.slug, 'ansiedade');
      expect(openOnly.restOpenTrails.map((t) => t.slug), ['sermao']);
    });
  });

  group('pilgrim profile copy', () {
    test('formatCount uses thousands separator', () {
      expect(pilgrimFormatCount(1923), '1.923');
      expect(pilgrimFormatCount(12), '12');
      expect(pilgrimFormatCount(1000000), '1.000.000');
    });

    test('short stop label drops articles', () {
      expect(pilgrimShortStopLabel('A Criação'), 'Criação');
      expect(pilgrimShortStopLabel('O Jardim'), 'Jardim');
      expect(pilgrimShortStopLabel('Depois do Éden'), 'Éden');
    });
  });

  group('CaravanPilgrimProfile.fromCloudMap', () {
    test('Desbravador: lido da marca do servidor', () {
      expect(
        CaravanPilgrimProfile.fromCloudMap(
          uid: 'u1',
          data: {'userName': 'Ana', 'desbravador': true},
        ).desbravador,
        isTrue,
      );
      expect(
        CaravanPilgrimProfile.fromCloudMap(
          uid: 'u1',
          data: {'userName': 'Ana'},
        ).desbravador,
        isFalse,
      );
    });

    test('selo de Pioneiro: só com Plus ativo no plano de lançamento', () {
      CaravanPilgrimProfile read(Map<String, dynamic> data) =>
          CaravanPilgrimProfile.fromCloudMap(
            uid: 'u1',
            data: {'userName': 'Ana', ...data},
          );

      final pioneer = read({
        'plusActive': true,
        'plusProductId': 'plus_founder_annual',
      });
      expect(pioneer.pioneer, isTrue);
      expect(pioneer.pilgrim, isTrue);

      expect(
        read({
          'plusActive': true,
          'plusProductId': 'plus_founder_annual:annual',
        }).pioneer,
        isTrue,
      );
      expect(
        read({'plusActive': true, 'plusProductId': 'plus_annual'}).pioneer,
        isFalse,
      );
      // Servidor novo: só o selo no público (plano fica em plusState).
      expect(read({'plusActive': true, 'plusPioneer': true}).pioneer, isTrue);
      expect(read({'plusActive': true, 'plusPioneer': false}).pioneer, isFalse);
      expect(read({'plusActive': true}).pilgrim, isTrue);
      expect(
        read({
          'plusActive': false,
          'plusProductId': 'plus_founder_annual',
        }).pioneer,
        isFalse,
      );
    });

    test('reads ranking fields from typical cloud payload', () {
      final profile = CaravanPilgrimProfile.fromCloudMap(
        uid: 'u1',
        data: {
          'userName': 'Maria',
          'steps': 42,
          'streak': 3,
          'lastWalkDate': '2026-09-01',
          'lastSeenDate': '2026-09-02',
          'completedMissions': ['gen-01'],
          'photoUrl': 'https://example.com/maria.jpg',
        },
      );
      expect(profile.name, 'Maria');
      expect(profile.steps, 42);
      // Última caminhada há meses: a sequência gravada não vale mais.
      expect(profile.streak, 0);
      expect(profile.lastWalkDate, '2026-09-01');
      expect(profile.missionsCompleted, 1);
      expect(profile.photoUrl, 'https://example.com/maria.jpg');
    });

    test('streak counts only when the last walk was up to 2 days ago', () {
      String ago(int d) => DateTime.now()
          .subtract(Duration(days: d))
          .toIso8601String()
          .substring(0, 10);
      int streakWith(String last) => CaravanPilgrimProfile.fromCloudMap(
        uid: 'u1',
        data: {'userName': 'Maria', 'streak': 3, 'lastWalkDate': last},
      ).streak;
      expect(streakWith(ago(0)), 3);
      expect(streakWith(ago(2)), 3);
      expect(streakWith(ago(3)), 0);
    });

    test('tolerates Timestamp-like dates and string numbers', () {
      final profile = CaravanPilgrimProfile.fromCloudMap(
        uid: 'u2',
        fallbackName: 'Card',
        data: {
          'steps': '17',
          'xp': 9,
          'lastWalkDate': _FakeTimestamp(DateTime(2026, 8, 20, 21, 4)),
          'lastSeenDate': DateTime(2026, 8, 21, 8),
          'firstOpenDate': '2026-01-03T12:00:00.000',
          'lifetimeQuestionsCorrect': '4',
        },
      );
      expect(profile.name, 'Card');
      expect(profile.steps, 17);
      expect(profile.lastWalkDate, '2026-08-20');
      expect(profile.lastSeenDate, '2026-08-21');
      expect(profile.firstOpenDate, '2026-01-03');
      expect(profile.lifetimeQuestionsCorrect, 4);
    });

    test('ignores unexpected types instead of throwing', () {
      final profile = CaravanPilgrimProfile.fromCloudMap(
        uid: 'u3',
        fallbackName: 'Ana',
        data: {
          'userName': 123,
          'steps': true,
          'lastWalkDate': {'seconds': 1},
          'completedMissions': 'gen-01',
        },
      );
      expect(profile.name, 'Ana');
      expect(profile.steps, 0);
      expect(profile.lastWalkDate, isNull);
      expect(profile.completedMissions, isEmpty);
    });
  });

  group('CaravanPilgrimProfile.enriched', () {
    test('fills module stops and last mission insight from catalog', () async {
      const profile = CaravanPilgrimProfile(
        name: 'João',
        steps: 10,
        completedMissions: ['gen-01', 'gen-02'],
        lastMissionSlug: 'gen-02',
      );
      final catalog = [
        Trail(
          slug: 'genesis-1-11',
          title: 'Gênesis 1–11',
          description: 'Do princípio aos primeiros povos',
          icon: '📖',
          order: 1,
          comingSoon: false,
          color: '#2F5D4A',
          modules: [
            TrailModule(
              title: 'A Criação',
              icon: '☀️',
              missions: [
                _mission(
                  'gen-01',
                  'No princípio',
                  insight: 'Deus fala e há luz',
                ),
              ],
            ),
            TrailModule(
              title: 'O Jardim',
              icon: '🌳',
              missions: [
                _mission(
                  'gen-02',
                  'A queda',
                  insight: 'Deus ainda pergunta onde estás',
                  hookRef: 'Gênesis 3:9',
                ),
                _mission('gen-02b', 'Caim'),
              ],
            ),
            TrailModule(
              title: 'Depois do Éden',
              icon: '🌊',
              missions: [_mission('gen-03', 'O dilúvio')],
            ),
          ],
        ),
      ];

      final out = await profile.enriched(
        catalog: catalog,
        bibleBooks: const [],
      );
      expect(out.trails, hasLength(1));
      expect(out.trails.first.description, 'Do princípio aos primeiros povos');
      expect(out.trails.first.modules, hasLength(3));
      expect(out.trails.first.modules[0].isComplete, isTrue);
      expect(out.trails.first.modules[1].isCurrent, isTrue);
      expect(out.trails.first.modules[2].hasStarted, isFalse);
      expect(out.lastMissionTitle, 'A queda');
      expect(out.lastTrailTitle, 'Gênesis 1–11');
      expect(out.lastMissionInsight, 'Deus ainda pergunta onde estás');
      expect(out.lastMissionRef, 'Gênesis 3:9');
    });

    test(
      'infers last scene from completed missions when slug is missing',
      () async {
        const profile = CaravanPilgrimProfile(
          name: 'Josias',
          steps: 10,
          completedMissions: ['gen-01', 'gen-02'],
        );
        final catalog = [
          Trail(
            slug: 'genesis-1-11',
            title: 'Gênesis 1–11',
            description: 'Do princípio aos primeiros povos',
            icon: '📖',
            order: 1,
            comingSoon: false,
            color: '#2F5D4A',
            modules: [
              TrailModule(
                title: 'A Criação',
                icon: '☀️',
                missions: [_mission('gen-01', 'No princípio')],
              ),
              TrailModule(
                title: 'O Jardim',
                icon: '🌳',
                missions: [
                  _mission('gen-02', 'A queda', hookRef: 'Gênesis 3:9'),
                  _mission('gen-02b', 'Caim'),
                ],
              ),
            ],
          ),
        ];

        final out = await profile.enriched(
          catalog: catalog,
          bibleBooks: const [],
        );
        expect(out.lastMissionTitle, 'A queda');
        expect(out.lastTrailTitle, 'Gênesis 1–11');
        expect(out.lastMissionRef, 'Gênesis 3:9');
      },
    );
  });
}

Mission _mission(
  String slug,
  String title, {
  String? insight,
  String? hookRef,
}) => Mission(
  slug: slug,
  title: title,
  intro: '',
  type: 'lesson',
  questions: const [],
  centralInsight: insight,
  hookRef: hookRef,
);

class _FakeTimestamp {
  final DateTime value;
  _FakeTimestamp(this.value);
  DateTime toDate() => value;
}
