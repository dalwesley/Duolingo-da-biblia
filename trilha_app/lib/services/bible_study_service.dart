import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../l10n/l10n_global.dart';
import '../utils/lexicon_pt_overrides.dart';
import '../utils/morphology.dart';
import '../utils/translit.dart';

class StudyToken {
  final int pos;
  final String surface;
  final String translit;
  final String gloss;
  final String strong;
  final String morph;
  final String morphLabel;

  const StudyToken({
    required this.pos,
    required this.surface,
    required this.translit,
    required this.gloss,
    required this.strong,
    required this.morph,
    required this.morphLabel,
  });
}

class StrongEntry {
  final String id;
  final String lang;
  final String lemma;
  final String translit;
  final String morph;
  final String gloss;
  final String definition;

  const StrongEntry({
    required this.id,
    required this.lang,
    required this.lemma,
    required this.translit,
    required this.morph,
    required this.gloss,
    required this.definition,
  });

  bool get isHebrew => lang == 'H' || id.startsWith('H');
}

class CrossRef {
  final int bookIndex;
  final int chapter;
  final int verse;
  final int? verseEnd;
  final int votes;

  const CrossRef({
    required this.bookIndex,
    required this.chapter,
    required this.verse,
    this.verseEnd,
    required this.votes,
  });
}

class ConcordanceHit {
  final int bookIndex;
  final int chapter;
  final int verse;
  final String gloss;
  final String surface;

  const ConcordanceHit({
    required this.bookIndex,
    required this.chapter,
    required this.verse,
    required this.gloss,
    required this.surface,
  });
}

class BookOccurrence {
  final int bookIndex;
  final int count;

  const BookOccurrence({required this.bookIndex, required this.count});
}

/// Sentidos/glosses da TB para o mesmo Strong (contagem no cânon).
class GlossVariant {
  final String gloss;
  final int count;

  const GlossVariant({required this.gloss, required this.count});
}

/// Léxico + mapa de usos para uma entrada Strong.
class StrongStudy {
  final StrongEntry? entry;
  final int occurrences;
  final ConcordanceHit? first;
  final ConcordanceHit? last;
  final List<BookOccurrence> byBook;
  final List<ConcordanceHit> nearby;
  final List<ConcordanceHit> spread;
  final List<GlossVariant> glosses;

  const StrongStudy({
    required this.entry,
    required this.occurrences,
    required this.first,
    required this.last,
    required this.byBook,
    required this.nearby,
    required this.spread,
    this.glosses = const [],
  });
}

class VerseStudy {
  final List<StudyToken> tokens;
  final List<CrossRef> crossRefs;

  const VerseStudy({required this.tokens, required this.crossRefs});
}

void _inflateTo(TransferableTypedData compressed, String path) {
  final bytes = gzip.decode(compressed.materialize().asUint8List());
  final tmp = File('$path.tmp');
  tmp.writeAsBytesSync(bytes, flush: true);
  tmp.renameSync(path);
}

/// Estudo offline: Strong, morfologia, refs cruzadas e concordância.
class BibleStudyService {
  static BibleStudyService? _instance;
  static BibleStudyService get instance => _instance ??= BibleStudyService._();

  BibleStudyService._();

  static const assetPath = 'assets/data/bible_study.sqlite.gz';
  static String get attribution => L10n.current.verseStudyAttribution;

  Database? _db;
  Future<Database>? _opening;

  Future<Database> _database() async {
    if (_db != null) return _db!;
    final opening = _opening ??= _open();
    try {
      _db = await opening;
    } catch (_) {
      // Falha (disco cheio, gunzip interrompido) não fica em cache: a
      // próxima abertura tenta de novo em vez de falhar para sempre.
      if (identical(_opening, opening)) _opening = null;
      rethrow;
    }
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    // Trocar o nome quando o asset muda: o arquivo extraído não é
    // regravado se já existe. v3 = homônimo pelo uso no texto (antes
    // Jesus→Josué, olho→primavera, coração→Leb).
    final path = p.join(dir, 'bible_study_v3.sqlite');
    final file = File(path);
    for (final old in const ['bible_study.sqlite', 'bible_study_v2.sqlite']) {
      final stale = File(p.join(dir, old));
      try {
        if (await stale.exists()) await stale.delete();
      } catch (_) {}
    }
    if (!await file.exists() || await file.length() < 1000000) {
      final data = await rootBundle.load(assetPath);
      final compressed = TransferableTypedData.fromList([
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      ]);
      // gunzip de ~50 MB fora da UI; grava em .tmp e renomeia para não
      // deixar banco truncado se o app fechar no meio.
      await Isolate.run(() => _inflateTo(compressed, path));
    }
    return openDatabase(path, readOnly: true);
  }

  /// Tokens do capítulo inteiro, por versículo (leitor marca as palavras).
  Future<Map<int, List<StudyToken>>> chapterTokens(
    int bookIndex,
    int chapter,
  ) async {
    final db = await _database();
    final rows = await db.query(
      'tokens',
      where: 'book = ? AND chapter = ?',
      whereArgs: [bookIndex, chapter],
      orderBy: 'verse ASC, pos ASC',
    );
    final out = <int, List<StudyToken>>{};
    for (final r in rows) {
      out.putIfAbsent(r['verse'] as int, () => []).add(_tokenFrom(r));
    }
    return out;
  }

  /// Definições (já com as correções do app) para ligar palavras ao texto.
  Future<Map<String, String>> definitionsFor(Iterable<String> ids) async {
    final keys = {for (final id in ids) _normalizeStrong(id)}.toList();
    if (keys.isEmpty) return const {};
    final db = await _database();
    final out = <String, String>{};
    for (var i = 0; i < keys.length; i += 400) {
      final chunk = keys.sublist(i, (i + 400).clamp(0, keys.length));
      final rows = await db.query(
        'lexicon',
        columns: ['id', 'definition'],
        where: 'id IN (${List.filled(chunk.length, '?').join(',')})',
        whereArgs: chunk,
      );
      for (final r in rows) {
        final id = r['id'] as String;
        out[id] = overlayLexiconDefinition(
          id,
          (r['definition'] as String?) ?? '',
        );
      }
    }
    return out;
  }

  Future<VerseStudy> studyVerse(int bookIndex, int chapter, int verse) async {
    final db = await _database();
    final tokenRows = await db.query(
      'tokens',
      where: 'book = ? AND chapter = ? AND verse = ?',
      whereArgs: [bookIndex, chapter, verse],
      orderBy: 'pos ASC',
    );
    final tokens = [for (final r in tokenRows) _tokenFrom(r)];

    // Top por votos (relevância), depois ordem canônica na lista.
    final xrefRows = await db.query(
      'cross_refs',
      where: 'from_book = ? AND from_chapter = ? AND from_verse = ?',
      whereArgs: [bookIndex, chapter, verse],
      orderBy: 'votes DESC',
      limit: 12,
    );
    final crossRefs =
        [
          for (final r in xrefRows)
            CrossRef(
              bookIndex: r['to_book'] as int,
              chapter: r['to_chapter'] as int,
              verse: r['to_verse'] as int,
              verseEnd: r['to_verse_end'] as int?,
              votes: r['votes'] as int,
            ),
        ]..sort((a, b) {
          final book = a.bookIndex.compareTo(b.bookIndex);
          if (book != 0) return book;
          final ch = a.chapter.compareTo(b.chapter);
          if (ch != 0) return ch;
          return a.verse.compareTo(b.verse);
        });

    return VerseStudy(tokens: tokens, crossRefs: crossRefs);
  }

  Future<StrongEntry?> strong(String id) async {
    final db = await _database();
    final key = _normalizeStrong(id);
    final rows = await db.query(
      'lexicon',
      where: 'id = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final r = rows.first;
    final gloss = (r['gloss'] as String?) ?? '';
    final definition = (r['definition'] as String?) ?? '';
    return StrongEntry(
      id: r['id'] as String,
      lang: (r['lang'] as String?) ?? key[0],
      lemma: (r['lemma'] as String?) ?? '',
      translit: readableTranslit((r['translit'] as String?) ?? ''),
      morph: (r['morph'] as String?) ?? '',
      gloss: overlayLexiconGloss(key, gloss),
      definition: overlayLexiconDefinition(key, definition),
    );
  }

  Future<List<ConcordanceHit>> concordanceInBook(
    String strongId,
    int? bookIndex, {
    int limit = 40,
  }) async {
    final db = await _database();
    final key = _normalizeStrong(strongId);
    final rows = bookIndex == null
        ? await db.rawQuery(
            '''
            SELECT book, chapter, verse, gloss, surface
            FROM tokens
            WHERE strong = ?
            GROUP BY book, chapter, verse
            ORDER BY book, chapter, verse
            LIMIT ?
            ''',
            [key, limit],
          )
        : await db.rawQuery(
            '''
            SELECT book, chapter, verse, gloss, surface
            FROM tokens
            WHERE strong = ? AND book = ?
            GROUP BY book, chapter, verse
            ORDER BY chapter, verse
            LIMIT ?
            ''',
            [key, bookIndex, limit],
          );
    return _hitsFrom(key, rows);
  }

  /// Ocorrências no livro em ordem canônica, centradas no versículo atual.
  Future<List<ConcordanceHit>> concordanceAround(
    String strongId, {
    required int bookIndex,
    required int chapter,
    required int verse,
    int limit = 40,
  }) async {
    final db = await _database();
    final key = _normalizeStrong(strongId);
    final beforeLimit = (limit ~/ 3).clamp(1, limit);
    final afterLimit = (limit - beforeLimit).clamp(1, limit);
    final before = await db.rawQuery(
      '''
      SELECT book, chapter, verse, gloss, surface
      FROM tokens
      WHERE strong = ? AND book = ?
        AND (chapter < ? OR (chapter = ? AND verse <= ?))
      GROUP BY book, chapter, verse
      ORDER BY chapter DESC, verse DESC
      LIMIT ?
      ''',
      [key, bookIndex, chapter, chapter, verse, beforeLimit],
    );
    final after = await db.rawQuery(
      '''
      SELECT book, chapter, verse, gloss, surface
      FROM tokens
      WHERE strong = ? AND book = ?
        AND (chapter > ? OR (chapter = ? AND verse > ?))
      GROUP BY book, chapter, verse
      ORDER BY chapter ASC, verse ASC
      LIMIT ?
      ''',
      [key, bookIndex, chapter, chapter, verse, afterLimit],
    );
    return [..._hitsFrom(key, before).reversed, ..._hitsFrom(key, after)];
  }

  Future<List<BookOccurrence>> occurrenceByBook(String strongId) async {
    final db = await _database();
    final key = _normalizeStrong(strongId);
    final rows = await db.rawQuery(
      '''
      SELECT book, COUNT(DISTINCT chapter || ':' || verse) AS c
      FROM tokens WHERE strong = ?
      GROUP BY book ORDER BY book
      ''',
      [key],
    );
    return [
      for (final r in rows)
        BookOccurrence(
          bookIndex: r['book'] as int,
          count: (r['c'] as int?) ?? 0,
        ),
    ];
  }

  Future<ConcordanceHit?> _edgeOccurrence(
    String key, {
    required bool last,
  }) async {
    final db = await _database();
    final dir = last ? 'DESC' : 'ASC';
    final rows = await db.rawQuery(
      '''
      SELECT book, chapter, verse, gloss, surface
      FROM tokens WHERE strong = ?
      GROUP BY book, chapter, verse
      ORDER BY book $dir, chapter $dir, verse $dir
      LIMIT 1
      ''',
      [key],
    );
    if (rows.isEmpty) return null;
    return _hitsFrom(key, rows).first;
  }

  Future<ConcordanceHit?> _firstInBook(String key, int bookIndex) async {
    final rows = await (await _database()).rawQuery(
      '''
      SELECT book, chapter, verse, gloss, surface
      FROM tokens WHERE strong = ? AND book = ?
      GROUP BY book, chapter, verse
      ORDER BY chapter, verse
      LIMIT 1
      ''',
      [key, bookIndex],
    );
    if (rows.isEmpty) return null;
    return _hitsFrom(key, rows).first;
  }

  /// Léxico + concordância em torno do versículo, não só o prefixo da Bíblia.
  Future<StrongStudy> studyStrong(
    String strongId, {
    required int bookIndex,
    required int chapter,
    required int verse,
  }) async {
    assert(chapter >= 1 && verse >= 1);
    final key = _normalizeStrong(strongId);
    final packed = await Future.wait([
      strong(key),
      occurrenceByBook(key),
      concordanceAround(
        key,
        bookIndex: bookIndex,
        chapter: chapter,
        verse: verse,
        limit: 48,
      ),
      _edgeOccurrence(key, last: false),
      _edgeOccurrence(key, last: true),
      _glossVariants(key),
    ]);
    final entry = packed[0] as StrongEntry?;
    final byBook = packed[1] as List<BookOccurrence>;
    final nearby = packed[2] as List<ConcordanceHit>;
    final first = packed[3] as ConcordanceHit?;
    final last = packed[4] as ConcordanceHit?;
    final glosses = packed[5] as List<GlossVariant>;
    final occ = byBook.fold<int>(0, (s, b) => s + b.count);

    // Outros livros em ordem canônica (não por frequência).
    final others = [
      for (final b in byBook)
        if (b.bookIndex != bookIndex) b,
    ];
    final spread = <ConcordanceHit>[];
    final samples = await Future.wait([
      for (final b in others.take(12)) _firstInBook(key, b.bookIndex),
    ]);
    for (final h in samples) {
      if (h != null) spread.add(h);
    }

    return StrongStudy(
      entry: entry,
      occurrences: occ,
      first: first,
      last: last,
      byBook: byBook,
      nearby: nearby,
      spread: spread,
      glosses: glosses,
    );
  }

  Future<List<GlossVariant>> _glossVariants(String key) async {
    final rows = await (await _database()).rawQuery(
      '''
      SELECT gloss, COUNT(DISTINCT book || ':' || chapter || ':' || verse) AS c
      FROM tokens
      WHERE strong = ? AND gloss IS NOT NULL AND TRIM(gloss) != ''
      GROUP BY gloss
      ORDER BY c DESC
      LIMIT 8
      ''',
      [key],
    );
    // O overlay pode levar glosses diferentes ao mesmo texto: soma.
    final merged = <String, GlossVariant>{};
    for (final r in rows) {
      final gloss = overlayLexiconGloss(key, (r['gloss'] as String?) ?? '');
      if (gloss.trim().isEmpty) continue;
      final count = (r['c'] as int?) ?? 0;
      final k = gloss.trim().toLowerCase();
      final prev = merged[k];
      merged[k] = GlossVariant(
        gloss: prev?.gloss ?? gloss,
        count: (prev?.count ?? 0) + count,
      );
    }
    return merged.values.toList()..sort((a, b) => b.count.compareTo(a.count));
  }

  static StudyToken _tokenFrom(Map<String, Object?> r) {
    final strong = (r['strong'] as String?) ?? '';
    final key = _normalizeStrong(strong);
    final morph = r['morph'] as String?;
    return StudyToken(
      pos: r['pos'] as int,
      surface: (r['surface'] as String?) ?? '',
      translit: readableTranslit((r['translit'] as String?) ?? ''),
      gloss: overlayLexiconGloss(key, (r['gloss'] as String?) ?? ''),
      strong: strong,
      morph: morph ?? '',
      morphLabel: expandMorphology(morph),
    );
  }

  static List<ConcordanceHit> _hitsFrom(
    String strongId,
    List<Map<String, Object?>> rows,
  ) {
    return [
      for (final r in rows)
        ConcordanceHit(
          bookIndex: r['book'] as int,
          chapter: r['chapter'] as int,
          verse: r['verse'] as int,
          gloss: overlayLexiconGloss(strongId, (r['gloss'] as String?) ?? ''),
          surface: (r['surface'] as String?) ?? '',
        ),
    ];
  }

  static String _normalizeStrong(String raw) {
    final s = raw.trim().toUpperCase();
    final m = RegExp(r'^([HG])0*(\d{1,5})([A-Z]?)$').firstMatch(s);
    if (m == null) return s;
    final letter = m.group(1)!;
    final num = int.parse(m.group(2)!);
    return '$letter${num.toString().padLeft(4, '0')}';
  }
}
