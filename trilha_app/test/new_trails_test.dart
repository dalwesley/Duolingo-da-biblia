import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/models/trail.dart';
import 'package:trilha_app/utils/new_trails.dart';

Trail _trail(
  String slug, {
  Object? announceAt,
  bool comingSoon = false,
  List<String>? scenes,
}) => Trail.fromJson({
  'slug': slug,
  'title': slug,
  'description': '',
  'icon': '📜',
  'realm': 'vida-crista',
  'category': 'personagens',
  'comingSoon': comingSoon,
  'announceAt': ?announceAt,
  'modules': [
    {
      'title': 'm',
      'icon': '📜',
      'missions': [
        for (final s in scenes ?? ['$slug-01', '$slug-02'])
          {'slug': s, 'title': s, 'type': 'lesson', 'hookRef': 'Salmos 1:1'},
      ],
    },
  ],
});

void main() {
  final now = DateTime.utc(2026, 12, 22, 12);
  final longAgo = DateTime.utc(2025, 1, 1);

  List<String> pending(
    List<Trail> trails, {
    DateTime? since,
    Set<String> seen = const {},
    List<String> completed = const [],
  }) => [
    for (final t in NewTrails.pending(
      trails: trails,
      now: now,
      since: since ?? longAgo,
      seen: seen,
      completed: completed,
    ))
      t.slug,
  ];

  group('Trail.announceAt', () {
    test('lê texto ISO, ms e ignora vazio', () {
      expect(
        _trail('a', announceAt: '2026-12-21T15:00:00.000Z').announceAt,
        DateTime.utc(2026, 12, 21, 15),
      );
      expect(
        _trail('b', announceAt: 1766329200000).announceAt,
        DateTime.fromMillisecondsSinceEpoch(1766329200000),
      );
      expect(_trail('c', announceAt: '').announceAt, isNull);
      expect(_trail('d').announceAt, isNull);
    });
  });

  group('NewTrails.pending', () {
    test('mais recente primeiro; sem data não entra', () {
      final trails = [
        _trail('velha-sem-data'),
        _trail('ontem', announceAt: '2026-12-21T10:00:00Z'),
        _trail('hoje', announceAt: '2026-12-22T09:00:00Z'),
      ];
      expect(pending(trails), ['hoje', 'ontem']);
    });

    test('fora da janela de 30 dias, agendada ou em breve não entra', () {
      final trails = [
        _trail('antiga', announceAt: '2026-11-01T10:00:00Z'),
        _trail('futura', announceAt: '2026-12-30T10:00:00Z'),
        _trail(
          'rascunho',
          announceAt: '2026-12-21T10:00:00Z',
          comingSoon: true,
        ),
        _trail('vazia', announceAt: '2026-12-21T10:00:00Z', scenes: const []),
        _trail('ok', announceAt: '2026-12-10T10:00:00Z'),
      ];
      expect(pending(trails), ['ok']);
    });

    test('quem chegou depois da trilha não recebe aviso', () {
      final trails = [_trail('t', announceAt: '2026-12-20T10:00:00Z')];
      expect(pending(trails, since: DateTime.utc(2026, 12, 21)), isEmpty);
      expect(pending(trails, since: DateTime.utc(2026, 12, 19)), ['t']);
    });

    test('já avisada ou já começada não entra', () {
      final trails = [
        _trail('vista', announceAt: '2026-12-21T10:00:00Z'),
        _trail('comecada', announceAt: '2026-12-21T10:00:00Z'),
        _trail('nova', announceAt: '2026-12-21T10:00:00Z'),
      ];
      expect(pending(trails, seen: {'vista'}, completed: ['comecada-02']), [
        'nova',
      ]);
    });
  });

  group('NewTrails.since', () {
    test('ms da primeira abertura, senão o dia, senão agora', () {
      expect(
        NewTrails.since(
          firstOpenAtMs: 1000,
          firstOpenDate: '2026-01-01',
          now: now,
        ),
        DateTime.fromMillisecondsSinceEpoch(1000),
      );
      expect(
        NewTrails.since(firstOpenDate: '2026-01-01', now: now),
        DateTime(2026, 1, 1),
      );
      expect(NewTrails.since(now: now), now);
    });
  });
}
