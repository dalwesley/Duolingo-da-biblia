import 'dart:math' as math;

import '../models/steps_rules.g.dart';
import '../services/progress_service.dart';
import 'memory_verses.dart';

/// Uma palavra do versículo, com a pontuação que vem colada nela.
///
/// "caminho." vira lead '', core 'caminho', trail '.'. Um pedaço sem
/// letra nem número ("—") fica com [core] vazio e nunca vira lacuna.
class LadderToken {
  final String lead;
  final String core;
  final String trail;

  const LadderToken(this.lead, this.core, this.trail);

  bool get isWord => core.isNotEmpty;

  /// Peso para sumir: palavras pequenas ("a", "para", "meu") somem por
  /// último; entre as de peso, as mais longas primeiro.
  int get weight {
    if (!isWord) return -1;
    if (MemoryLadder.stopWords.contains(MemoryLadder.norm(core))) return 0;
    return core.runes.length;
  }

  @override
  String toString() => '$lead$core$trail';
}

/// Escada de memorização: o versículo vai perdendo palavras até sumir.
///
/// Degraus:
/// 1. ler o versículo inteiro;
/// 2. um terço das palavras vira lacuna;
/// 3. dois terços viram lacuna;
/// 4. todas viram lacuna, só a inicial fica à vista;
/// 5. nada à vista: recitar de cabeça, revelar e dizer se sabia.
///
/// Nos degraus 2–4 a pessoa preenche as lacunas tocando as palavras em
/// ordem; o erro é contado, então o resultado é conferido, não declarado.
class MemoryLadder {
  MemoryLadder._();

  static const firstRung = 1;
  static const lastChipRung = 4;
  static const recallRung = 5;

  /// Nível máximo de um versículo (o mesmo teto da nota antiga).
  static const maxLevel = 5;

  /// Até quantas fichas aparecem de uma vez (versículo longo vem em lotes).
  static const trayBatch = 6;

  /// Versículos por sessão.
  static const maxReviews = 5;
  static const maxNew = 3;
  static const maxDeck = maxReviews + maxNew;

  /// Palavras pequenas (pt, en, es) que só somem quando todas somem.
  static const stopWords = <String>{
    // pt
    'a', 'o', 'as', 'os', 'e', 'é', 'de', 'do', 'da', 'dos', 'das', 'em',
    'no', 'na', 'nos', 'nas', 'um', 'uma', 'uns', 'umas', 'para', 'pra',
    'por', 'pelo', 'pela', 'pelos', 'pelas', 'com', 'que', 'se', 'me',
    'te', 'lhe', 'vos', 'lhes', 'meu', 'minha', 'meus', 'minhas',
    'teu', 'tua', 'teus', 'tuas', 'seu', 'sua', 'seus', 'suas', 'ao',
    'aos', 'à', 'às', 'mas', 'ou', 'não', 'eu', 'tu', 'ele', 'ela', 'nós',
    'vós', 'eles', 'elas', 'num', 'numa', 'quem', 'qual', 'como',
    // en
    'the', 'an', 'and', 'of', 'to', 'in', 'on', 'for', 'with', 'is', 'are',
    'my', 'your', 'his', 'her', 'our', 'their', 'that', 'who', 'it', 'be',
    'i', 'you', 'he', 'she', 'we', 'they', 'not', 'but', 'or', 'by', 'at',
    // es
    'el', 'la', 'los', 'las', 'y', 'del', 'en', 'un', 'una', 'con',
    'mi', 'mis', 'tus', 'su', 'sus', 'es', 'lo', 'le', 'les', 'yo',
    'pero', 'ni',
  };

  static final _split = RegExp(r'\s+');
  static final _edges = RegExp(
    r'^([^\p{L}\p{N}]*)(.*?)([^\p{L}\p{N}]*)$',
    unicode: true,
    dotAll: true,
  );

  /// Comparação de ficha com lacuna: sem caixa, com acento (são palavras
  /// diferentes em português: "é" e "e").
  static String norm(String s) => s.trim().toLowerCase();

  static List<LadderToken> tokenize(String text) {
    final out = <LadderToken>[];
    for (final piece in text.trim().split(_split)) {
      if (piece.isEmpty) continue;
      final m = _edges.firstMatch(piece);
      if (m == null) {
        out.add(LadderToken(piece, '', ''));
        continue;
      }
      final core = m.group(2) ?? '';
      if (core.isEmpty) {
        out.add(LadderToken(piece, '', ''));
      } else {
        out.add(LadderToken(m.group(1) ?? '', core, m.group(3) ?? ''));
      }
    }
    return out;
  }

  /// Índices que viram lacuna no degrau [rung], em ordem de leitura.
  static List<int> hiddenAt(List<LadderToken> tokens, int rung) {
    final words = [
      for (var i = 0; i < tokens.length; i++)
        if (tokens[i].isWord) i,
    ];
    if (rung <= firstRung || words.isEmpty) return const [];
    if (rung >= lastChipRung) return words;
    final share = rung == 2 ? 1 / 3 : 2 / 3;
    final count = math.max(1, (words.length * share).ceil());
    final ranked = [...words]
      ..sort((a, b) {
        final byWeight = tokens[b].weight.compareTo(tokens[a].weight);
        return byWeight != 0 ? byWeight : a.compareTo(b);
      });
    return ranked.take(count).toList()..sort();
  }

  /// Onde a escada começa para um versículo deste nível.
  static int startRung(int level) {
    if (level <= 0) return firstRung;
    if (level <= 2) return 3;
    return lastChipRung;
  }

  /// Os degraus de uma passada. Só o versículo ainda não aprendido
  /// (nível 0) termina no degrau sem ajuda; a revisão termina nas iniciais.
  static List<int> rungsFor(int level) => [
    for (var r = startRung(level); r <= lastChipRung; r++) r,
    if (level <= 0) recallRung,
  ];

  /// Erros tolerados numa passada: 1, mais 1 a cada 15 lacunas.
  static int allowedErrors(int blanks) => 1 + blanks ~/ 15;

  /// Total de lacunas de uma passada (para [allowedErrors]).
  static int blanksFor(List<LadderToken> tokens, int level) => rungsFor(level)
      .where((r) => r <= lastChipRung)
      .fold(0, (n, r) => n + hiddenAt(tokens, r).length);

  static int nextLevel(int level, {required bool passed}) =>
      passed ? math.min(level + 1, maxLevel) : math.max(level - 1, 0);

  /// Dias até a próxima revisão. Errou: volta amanhã. Firme e firme de
  /// novo: dois meses.
  static int intervalDays(int level, int next, {required bool passed}) {
    if (!passed) return 1;
    if (level >= maxLevel && next >= maxLevel) return 60;
    return switch (next) {
      <= 1 => 1,
      2 => 3,
      3 => 7,
      4 => 14,
      _ => 30,
    };
  }

  /// Dia corrido (local) — chave das datas de revisão.
  static int dayNumber(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  static int today() => dayNumber(DateTime.now());
}

/// Quem entra no baralho do dia: revisões vencidas, depois versos novos.
class MemoryDeckPlan {
  final List<String> reviews;
  final List<String> fresh;

  const MemoryDeckPlan(this.reviews, this.fresh);

  bool get isEmpty => reviews.isEmpty && fresh.isEmpty;

  /// O máximo que o baralho paga se tudo firmar (sem o bônus de firme).
  int get maxSteps =>
      reviews.length * StepsRules.memoryPerReviewPass +
      fresh.length * StepsRules.memoryPerNewPass;

  /// Id do favorito na memória (o mesmo formato do baralho antigo).
  static String bookmarkId(String abbrev, int chapter, int verse) =>
      'bm:$abbrev:$chapter:$verse';

  /// Todos os versículos que podem entrar: catálogo, depois favoritos.
  static List<String> poolIds(ProgressService p) => [
    for (final v in MemoryVerseCatalog.curated) v.id,
    for (final b in p.parseBookmarks())
      bookmarkId(b.abbrev, b.chapter, b.verse),
  ];

  static MemoryDeckPlan build(ProgressService p, {int? today}) {
    final day = today ?? MemoryLadder.today();
    final seen = <String>{};
    final reviews = <String>[];
    final learning = <String>[];
    final unseen = <String>[];
    for (final id in poolIds(p)) {
      if (!seen.add(id)) continue;
      if (!p.memorySeen(id)) {
        unseen.add(id);
      } else if (p.isMemoryDue(id, today: day)) {
        (p.memoryScore(id) > 0 ? reviews : learning).add(id);
      }
    }
    reviews.sort(
      (a, b) => (p.memoryDueDay(a) ?? 0).compareTo(p.memoryDueDay(b) ?? 0),
    );
    return MemoryDeckPlan(
      reviews.take(MemoryLadder.maxReviews).toList(),
      [...learning, ...unseen].take(MemoryLadder.maxNew).toList(),
    );
  }

  /// Versículos já vistos que vencem hoje (o "N para revisar" da entrada).
  static int dueCount(ProgressService p, {int? today}) {
    final day = today ?? MemoryLadder.today();
    return poolIds(p)
        .toSet()
        .where((id) => p.memorySeen(id) && p.isMemoryDue(id, today: day))
        .length;
  }
}
