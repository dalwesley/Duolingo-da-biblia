import 'package:flutter/foundation.dart';

import '../models/trail.dart';
import '../services/bible_service.dart';
import 'scene_art.dart';
import 'trail_art.dart';
import 'trail_repository.dart';

/// Pintura de um capítulo. [scene] preenchido = pintura de uma cena (é
/// postal: fica velada até a pessoa fazer a cena); null = pintura do livro,
/// sempre à mostra.
typedef ChapterArtHit = ({String path, String? scene});

/// Pintura para cada capítulo da Bíblia, a partir do que o app já tem.
///
/// Não há arte por capítulo: há arte por cena (a cena abre num versículo,
/// `hookRef`) e por livro (a trilha `<livro>-cap`). O capítulo usa a
/// pintura da primeira cena que abre nele; sem cena pintada, a do livro.
class ChapterArt {
  /// (livro canônico, capítulo) → slug da cena pintada que abre ali.
  final Map<(int, int), String> _scenes;

  /// Livro canônico → pintura do livro.
  final Map<int, String> _books;

  ChapterArt._(this._scenes, this._books);

  static final empty = ChapterArt._(const {}, const {});

  static Future<ChapterArt>? _cache;

  /// Índice montado uma vez por sessão (o catálogo de trilhas já fica em
  /// memória no repositório). Catálogo ainda vazio (Firebase não pronto)
  /// não fica guardado: a próxima chamada tenta de novo.
  static Future<ChapterArt> load() => _cache ??= () async {
    try {
      final art = await fromTrails(await TrailRepository().getTrails());
      if (art._scenes.isEmpty && art._books.isEmpty) _cache = null;
      return art;
    } catch (_) {
      _cache = null;
      return empty;
    }
  }();

  /// Testes: fixa o índice sem tocar no catálogo remoto.
  @visibleForTesting
  static void debugSetCache(ChapterArt? art) =>
      _cache = art == null ? null : Future.value(art);

  static Future<ChapterArt> fromTrails(List<Trail> trails) async {
    final bible = BibleService.instance;
    final scenes = <(int, int), String>{};
    final books = <int, String>{};
    // O conteúdo cita livros em português: resolve sempre no texto PT.
    Future<BibleRef?> at(String? ref) async {
      final r = (ref ?? '').trim();
      if (r.isEmpty || !BibleService.looksLikeReference(r)) return null;
      try {
        return await bible.resolve(r, translationId: 'jfaal');
      } catch (_) {
        return null;
      }
    }

    for (final Trail t in trails) {
      final isChapterTrail = t.slug.endsWith('-cap');
      for (final mod in t.modules) {
        for (final m in mod.missions) {
          final ref = await at(m.hookRef);
          if (ref == null) continue;
          if (isChapterTrail && !books.containsKey(ref.bookIndex)) {
            final art = TrailArt.of(t.slug);
            if (art != null) books[ref.bookIndex] = art;
          }
          if (scenesWithArt.contains(m.slug)) {
            scenes.putIfAbsent((ref.bookIndex, ref.chapter), () => m.slug);
          }
        }
      }
    }
    return ChapterArt._(scenes, books);
  }

  /// Pintura do capítulo, ou null se nem o livro tem.
  ChapterArtHit? of(int book, int chapter) {
    final scene = _scenes[(book, chapter)];
    if (scene != null) {
      return (path: 'assets/art/scene_$scene.jpg', scene: scene);
    }
    final art = _books[book];
    return art == null ? null : (path: art, scene: null);
  }

  /// Só a pintura do livro (nunca velada), para quando a da cena ainda está
  /// coberta e a imagem é grande demais para o véu.
  ChapterArtHit? bookOf(int book) {
    final art = _books[book];
    return art == null ? null : (path: art, scene: null);
  }

  /// Pintura de um dia de leitura: a primeira cena pintada entre os
  /// capítulos do dia; sem nenhuma, a do livro do primeiro capítulo.
  ChapterArtHit? ofDay(List<({int book, int chapter})> chapters) {
    for (final c in chapters) {
      final scene = _scenes[(c.book, c.chapter)];
      if (scene != null) {
        return (path: 'assets/art/scene_$scene.jpg', scene: scene);
      }
    }
    for (final c in chapters) {
      final art = _books[c.book];
      if (art != null) return (path: art, scene: null);
    }
    return null;
  }
}
