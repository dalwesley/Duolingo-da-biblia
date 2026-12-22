import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/difficulty.dart';
import '../models/exercise.dart';
import '../models/steps_rules.g.dart';
import 'corner_service.dart';
import 'progress_service.dart';
import 'session_composer.dart';

/// Trecho mostrado antes das perguntas.
class FornalhaPassage {
  const FornalhaPassage({required this.ref, required this.text});

  final String ref;
  final String text;
}

/// A Fornalha de um dia: o mesmo trecho e as mesmas 5 perguntas para todos
/// (gravado por `functions/fornalha.js`).
class FornalhaDay {
  const FornalhaDay({
    required this.day,
    required this.trail,
    required this.section,
    required this.passageRef,
    required this.passages,
    required this.questions,
    required this.players,
    this.sunday = false,
    this.rawQuestions = const {},
  });

  final String day;
  final String trail;
  final String section;
  final String passageRef;
  final List<FornalhaPassage> passages;
  final List<BankQuestion> questions;
  final int players;

  /// Domingo: 7 perguntas de Compreensão e Interpretação; o bônus é a
  /// temperatura que a pessoa trouxe da semana.
  final bool sunday;

  /// Visual da fornalha mais quente (fogo azul-branco).
  bool get hot => sunday;

  /// Cada pergunta como veio do doc, já sem o gabarito (id → campos). O
  /// gabarito chega por `fornalhaCheck` e se junta a ela ([FornalhaService.withKey]).
  final Map<String, Map<String, dynamic>> rawQuestions;

  /// Campos do gabarito (`KEY_FIELDS` em functions/fornalha.js). O doc
  /// público ainda os traz para o app 1.1.1; este app nunca os lê: confere
  /// cada resposta no servidor.
  static const keyFields = [
    'correctOptionId',
    'correctOrder',
    'correctAnswer',
    'feedbackCorrect',
    'feedbackWrong',
  ];

  /// Pergunta do doc sem o gabarito. Vazio de propósito: sem eles o
  /// [BankQuestion] inventaria "a" como certa e "Correto." como feedback.
  static Map<String, dynamic> withoutKey(Map<String, dynamic> q) => {
    for (final e in q.entries)
      if (!keyFields.contains(e.key)) e.key: e.value,
    'correctOptionId': '',
    'feedbackCorrect': '',
  };

  static FornalhaDay? fromDoc(String day, Map<String, dynamic>? d) {
    if (d == null) return null;
    final rawQs = d['questions'];
    if (rawQs is! List) return null;
    final questions = <BankQuestion>[];
    final raws = <String, Map<String, dynamic>>{};
    for (final q in rawQs) {
      if (q is! Map || q['id'] is! String) continue;
      final raw = withoutKey({
        ...Map<String, dynamic>.from(q),
        'trail': d['trail'],
        'section': d['section'],
      });
      try {
        questions.add(BankQuestion.fromJson(raw));
        raws[q['id'] as String] = raw;
      } catch (_) {
        // Pergunta que o app não entende: o dia segue com as outras.
      }
    }
    if (questions.isEmpty) return null;
    final passages = <FornalhaPassage>[
      for (final p in (d['passages'] as List? ?? const []))
        if (p is Map && p['ref'] is String)
          FornalhaPassage(
            ref: p['ref'] as String,
            text: (p['text'] as String?) ?? '',
          ),
    ];
    return FornalhaDay(
      day: day,
      trail: (d['trail'] as String?) ?? '',
      section: (d['section'] as String?) ?? '',
      passageRef: (d['passageRef'] as String?) ?? '',
      passages: passages,
      questions: questions,
      players: (d['players'] as num?)?.toInt() ?? 0,
      sunday: d['sunday'] == true || FornalhaService.debugForceHot,
      rawQuestions: raws,
    );
  }
}

/// Correção de uma resposta pelo servidor (`fornalhaCheck`).
class FornalhaCheck {
  const FornalhaCheck({
    required this.correct,
    required this.expected,
    required this.answer,
    this.key = const {},
  });

  final bool correct;

  /// Resposta certa no formato do app ("b", "true", "c,a,b").
  final String expected;

  /// A resposta que vale: a primeira dada a esta pergunta (outro aparelho
  /// ou antes de sair pode ter respondido outra coisa).
  final String answer;

  /// Gabarito da pergunta (`correctOptionId`, `feedbackCorrect`, …).
  final Map<String, dynamic> key;

  static FornalhaCheck? fromMap(Map<String, dynamic> d) {
    if (d['correct'] is! bool) return null;
    final key = d['key'];
    return FornalhaCheck(
      correct: d['correct'] as bool,
      expected: (d['expected'] as String?) ?? '',
      answer: (d['answer'] as String?) ?? '',
      key: key is Map ? Map<String, dynamic>.from(key) : const {},
    );
  }
}

/// Resultado de uma pessoa num dia. [grid]: "10110" (1 = acerto).
class FornalhaResult {
  const FornalhaResult({
    required this.score,
    required this.grid,
    required this.total,
    this.name = '',
    this.photoUrl,
    this.submitted = true,
    this.steps = 0,
    this.heat = 0,
    this.bonus = 0,
    this.hotSundays = 0,
    this.medal = false,
    this.refused = false,
  });

  final int score;
  final String grid;
  final int total;
  final String name;
  final String? photoUrl;

  /// `false`: corrigido no aparelho, entrega ao servidor ainda pendente.
  final bool submitted;

  /// O servidor recusou a entrega (dia já fechado, `day_closed`): o
  /// resultado fica só no aparelho como "não conferido" — não dá passos,
  /// não conta dia nem entra na semana. Vem com [submitted] true (não
  /// tenta entregar de novo).
  final bool refused;

  /// Passos do dia que o servidor deu (0 = ainda não sabemos: conta local).
  final int steps;

  /// Domingo: multiplicador da semana (0–7×) e os passos da pergunta de fogo.
  final int heat;
  final int bonus;

  /// Domingos seguidos chegando a 7× (medalha em [FornalhaWeek.medalSundays]).
  final int hotSundays;
  final bool medal;

  /// Passos do dia: os do servidor; sem eles (entrega pendente), a mesma
  /// conta no aparelho. Domingo: [heatBeforeSunday] = multiplicador que a
  /// pessoa trouxe de segunda a sábado.
  int daySteps({required bool sunday, int heatBeforeSunday = 0}) {
    if (steps > 0) return steps;
    if (!sunday) return FornalhaWeek.dayStepsOf(grid, sunday: false);
    final now = heat > 0
        ? heat
        : (heatBeforeSunday +
                  FornalhaWeek.dayDelta(FornalhaWeek.sundayPlainGrid(grid)))
              .clamp(0, FornalhaWeek.maxHeat);
    return FornalhaWeek.dayStepsOf(grid, sunday: true, heat: now);
  }

  /// 🔥 acerto, ⬛ erro (o compartilhamento não entrega a resposta).
  String get emojiGrid =>
      grid.split('').map((c) => c == '1' ? '🔥' : '⬛').join();

  static FornalhaResult? fromMap(Map<String, dynamic>? d) {
    if (d == null || d['grid'] is! String) return null;
    final grid = d['grid'] as String;
    return FornalhaResult(
      score: (d['score'] as num?)?.toInt() ?? '1'.allMatches(grid).length,
      grid: grid,
      total: (d['total'] as num?)?.toInt() ?? grid.length,
      name: (d['name'] as String?) ?? '',
      photoUrl: d['photoUrl'] as String?,
      submitted: d['submitted'] as bool? ?? true,
      steps: (d['steps'] as num?)?.toInt() ?? 0,
      heat: (d['heat'] as num?)?.toInt() ?? 0,
      bonus: (d['bonus'] as num?)?.toInt() ?? 0,
      hotSundays: (d['hotSundays'] as num?)?.toInt() ?? 0,
      medal: d['medal'] == true,
      refused: d['refused'] == true,
    );
  }
}

/// Lê a Fornalha do dia, guarda o resultado no aparelho e entrega ao
/// servidor (que corrige de novo e grava uma vez por dia).
class FornalhaService {
  FornalhaService._();
  static final FornalhaService instance = FornalhaService._();

  static const _prefsPrefix = 'fornalha.local.';

  /// Respostas já dadas no meio do jogo (sair e voltar não recomeça).
  static const _partialPrefix = 'fornalha.partial.';

  /// Laboratório: mostra o dia como domingo (só visual; as perguntas e a
  /// correção seguem o dia de verdade).
  static bool debugForceHot = false;

  /// Resultados já vistos nesta sessão (linha da Home lê sem esperar).
  final Map<String, FornalhaResult> _known = {};

  /// Dias passados sem resultado (não muda mais): não lê de novo.
  final Set<String> _missed = {};

  /// Conta dona dos caches acima: trocou de conta, eles zeram.
  String? _owner;

  /// Tudo do aparelho é por conta: outra conta no mesmo aparelho não vê
  /// (nem entrega) o resultado da anterior.
  void _scope(String? uid) {
    if (_owner == uid) return;
    _owner = uid;
    _known.clear();
    _missed.clear();
  }

  String _localKey(String day, String? uid) =>
      '$_prefsPrefix${uid ?? 'anon'}.$day';

  String _partialKey(String day, String? uid) =>
      '$_partialPrefix${uid ?? 'anon'}.$day';

  String _unrecordedKey(String day, String? uid) =>
      '$_unrecordedPrefix${uid ?? 'anon'}.$day';

  /// Entregue com resposta ainda sem conferir (sem internet): os passos do
  /// dia só entram no progresso quando o servidor corrigir.
  static const _unrecordedPrefix = 'fornalha.unrecorded.';

  /// Grade: resposta guardada sem conferir (sem internet na hora). O
  /// servidor corrige na entrega.
  static const pendingMark = '?';

  /// Resultado do dia já conhecido nesta sessão, sem ler disco nem rede.
  FornalhaResult? knownResult(String day, String? uid) {
    _scope(uid);
    return _known[day];
  }

  /// Dia da Fornalha: o de Brasília (UTC−3), igual ao servidor.
  static String dayKey([DateTime? now]) {
    final utc = (now ?? DateTime.now()).toUtc();
    return utc
        .subtract(const Duration(hours: 3))
        .toIso8601String()
        .substring(0, 10);
  }

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<FornalhaDay?> loadDay(String day) async {
    try {
      final snap = await _db.doc('fornalha/$day').get();
      return FornalhaDay.fromDoc(day, snap.data());
    } catch (e) {
      debugPrint('fornalha: dia $day não carregou: $e');
      return null;
    }
  }

  /// Algum resultado do servidor (entrega ou leitura) trouxe a medalha
  /// "Sem cheiro de fumaça". A Home passa para o progresso.
  bool medalSeen = false;

  /// Resultado do aparelho (pendente ou já entregue) ou, sem ele, o do
  /// servidor (outro aparelho). Com [throwOnError], falha de leitura sobe
  /// em vez de virar "não jogou" (a folha automática não abre por engano).
  Future<FornalhaResult?> myResult(
    String day,
    String? uid, {
    bool throwOnError = false,
  }) async {
    _scope(uid);
    final local = await _readLocal(day, uid);
    if (local != null) return _known[day] = local;
    if (uid == null) return null;
    try {
      final snap = await _db.doc('fornalha/$day/players/$uid').get();
      final r = FornalhaResult.fromMap(snap.data());
      if (r != null) {
        _known[day] = r;
        if (r.medal) medalSeen = true;
      }
      return r;
    } catch (_) {
      if (throwOnError) rethrow;
      return null;
    }
  }

  /// Só o resultado guardado neste aparelho (sem rede).
  Future<FornalhaResult?> localResult(String day, String? uid) {
    _scope(uid);
    return _readLocal(day, uid);
  }

  /// O servidor aceitou a entrega de [day] (`fornalha/{day}/players/{uid}`
  /// existe)? É o que as regras olham para recusar o aceite de um Desafio
  /// Fornalha. null = não deu para saber (rede).
  Future<bool?> playedOnServer(String day, String? uid) async {
    if (uid == null) return null;
    try {
      final snap = await _db
          .doc('fornalha/$day/players/$uid')
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 8));
      return snap.exists;
    } catch (_) {
      return null;
    }
  }

  /// Graus da semana de [day]: de segunda até hoje (resultados do aparelho
  /// ou do servidor). Hoje ainda não jogado e dias que vêm ficam pendentes.
  Future<FornalhaWeek> weekOf(String day, String? uid) async {
    _scope(uid);
    final monday = FornalhaWeek.mondayOf(day);
    final results = <FornalhaResult?>[];
    for (var i = 0; i < 7; i++) {
      final d = FornalhaWeek.addDays(monday, i);
      if (d.compareTo(day) > 0) break;
      FornalhaResult? r;
      var readOk = true;
      if (!_missed.contains(d)) {
        try {
          r = await myResult(d, uid, throwOnError: true);
          // Entrega recusada (dia fechado): não jogou, para a semana.
          if (r != null && r.refused) r = null;
        } catch (_) {
          // Falha de leitura não é falta: tenta de novo na próxima vez.
          readOk = false;
        }
      }
      // Dia de antes de ontem sem resultado não muda mais (ontem ainda
      // pode chegar: entrega pendente até o fim do dia seguinte).
      if (readOk &&
          r == null &&
          d.compareTo(FornalhaWeek.addDays(day, -1)) < 0) {
        _missed.add(d);
      }
      results.add(r);
    }
    return FornalhaWeek.from(day, results);
  }

  /// Placar do dia de [uids] (companhia, grupo, desafio). Lotes de 10.
  Future<Map<String, FornalhaResult>> resultsOf(
    String day,
    Iterable<String> uids,
  ) async {
    final ids = uids.toSet().toList();
    final out = <String, FornalhaResult>{};
    for (var i = 0; i < ids.length; i += 10) {
      final chunk = ids.sublist(i, (i + 10).clamp(0, ids.length));
      try {
        final snap = await _db
            .collection('fornalha/$day/players')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();
        for (final d in snap.docs) {
          final r = FornalhaResult.fromMap(d.data());
          if (r != null) out[d.id] = r;
        }
      } catch (e) {
        debugPrint('fornalha: placar não carregou: $e');
      }
    }
    return out;
  }

  /// Confere uma resposta no servidor, que grava a primeira de cada
  /// pergunta. `null` = sem internet ou recusa: a resposta fica guardada e
  /// a entrega corrige.
  Future<FornalhaCheck?> check({
    required String day,
    required String questionId,
    required String answer,
  }) async {
    try {
      final res = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable(
            'fornalhaCheck',
            options: HttpsCallableOptions(timeout: const Duration(seconds: 8)),
          )
          .call<Map<String, dynamic>>({
            'day': day,
            'questionId': questionId,
            'answer': answer,
          });
      return FornalhaCheck.fromMap(Map<String, dynamic>.from(res.data));
    } on FirebaseFunctionsException catch (e) {
      debugPrint('fornalha: conferir recusado ${e.code} ${e.details}');
      return null;
    } catch (e) {
      debugPrint('fornalha: conferir pendente: $e');
      return null;
    }
  }

  /// Tipos cujas opções o [SessionComposer] "conserta" a partir da certa
  /// (texto da certa, distratores fracos, no máximo 3). Sem gabarito não dá:
  /// a Fornalha mostra as opções do banco como vieram.
  static const _repairedTypes = {
    ExerciseType.choice,
    ExerciseType.textSupported,
    ExerciseType.bestInterpretation,
  };

  /// Exercício da pergunta do dia, sem gabarito (nada acende como certo
  /// antes do servidor corrigir).
  static Exercise exerciseFor(FornalhaDay day, BankQuestion q, {Random? rng}) {
    final raw = day.rawQuestions[q.id];
    if (raw == null || !_repairedTypes.contains(q.type)) {
      return SessionComposer.fromBankQuestion(q, rng: rng, newConnect: false);
    }
    // Montado como Conectar (que não mexe nas opções) e devolvido ao tipo
    // de verdade: mesmo enunciado, embaralho e opções do banco.
    final plain = SessionComposer.fromBankQuestion(
      BankQuestion.fromJson({...raw, 'type': 'connect'}),
      rng: rng,
      newConnect: false,
    );
    final tagged = (q.skill ?? '').trim();
    return _copy(
      plain,
      type: q.type,
      skill: tagged.isNotEmpty ? tagged : 'understand',
    );
  }

  /// [shown] com o gabarito que o servidor mandou: o feedback mostra a
  /// resposta certa e o texto da pergunta (com a tradução EN/ES).
  static Exercise withKey(Exercise shown, FornalhaDay? day, FornalhaCheck c) {
    final raw =
        day?.rawQuestions[shown.id] ??
        <String, dynamic>{'id': shown.id, 'difficulty': 'semente'};
    final keyed = BankQuestion.fromJson({...raw, ...c.key}).withOverlay();
    final order = keyed.correctOrder.isNotEmpty
        ? keyed.correctOrder
        : shown.type == ExerciseType.order
        ? c.expected.split(',').map((s) => s.trim()).toList()
        : const <String>[];
    return _copy(
      shown,
      correctAnswer: c.expected,
      correctOrder: order,
      feedbackCorrect: c.key['feedbackCorrect'] is String
          ? keyed.feedbackCorrect
          : '',
      feedbackWrong: keyed.feedbackWrong,
    );
  }

  static Exercise _copy(
    Exercise e, {
    ExerciseType? type,
    String? skill,
    String? correctAnswer,
    List<String>? correctOrder,
    String? feedbackCorrect,
    Map<String, String>? feedbackWrong,
  }) => Exercise(
    id: e.id,
    type: type ?? e.type,
    prompt: e.prompt,
    correctAnswer: correctAnswer ?? e.correctAnswer,
    skill: skill ?? e.skill,
    cue: e.cue,
    reference: e.reference,
    passageText: e.passageText,
    options: e.options,
    feedbackCorrect: feedbackCorrect ?? e.feedbackCorrect,
    feedbackWrong: feedbackWrong ?? e.feedbackWrong,
    retryHint: e.retryHint,
    targets: e.targets,
    passageA: e.passageA,
    passageB: e.passageB,
    beat: e.beat,
    note: e.note,
    noteLabel: e.noteLabel,
    instruction: e.instruction,
    correctOrder: correctOrder ?? e.correctOrder,
    template: e.template,
    correctPairs: e.correctPairs,
    matchLeft: e.matchLeft,
    matchRight: e.matchRight,
    evidenceSpan: e.evidenceSpan,
  );

  /// Passos do dia ficaram para depois (resposta sem conferir na entrega).
  Future<void> markUnrecorded(String day, String? uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_unrecordedKey(day, uid), true);
    } catch (_) {}
  }

  /// `true` (uma vez) se os passos de [day] ficaram para depois.
  Future<bool> takeUnrecorded(String day, String? uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _unrecordedKey(day, uid);
      if (prefs.getBool(key) != true) return false;
      await prefs.remove(key);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Guarda o resultado no aparelho e tenta entregar. [grid]: o que o
  /// servidor já conferiu ([pendingMark] = sem conferir, conta como erro
  /// até a entrega corrigir).
  /// [answers]: id da pergunta → resposta no formato do app.
  Future<FornalhaResult> finish({
    required String day,
    required String? uid,
    required Map<String, String> answers,
    required String grid,
  }) async {
    _scope(uid);
    final local = FornalhaResult(
      score: '1'.allMatches(grid).length,
      grid: grid,
      total: grid.length,
      submitted: false,
    );
    await _writeLocal(day, uid, local, answers);
    await clearPartial(day, uid);
    return await _submit(day, uid, answers) ?? local;
  }

  /// Guarda cada resposta assim que é dada: sair no meio e voltar continua
  /// dali, com as respostas já dadas valendo (não dá para refazer).
  Future<void> savePartial(
    String day,
    String? uid,
    Map<String, String> answers,
    String grid,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _partialKey(day, uid),
        jsonEncode({'answers': answers, 'grid': grid}),
      );
    } catch (e) {
      debugPrint('fornalha: parcial não salvou: $e');
    }
  }

  /// Respostas já dadas hoje (jogo interrompido) ou null.
  Future<({Map<String, String> answers, String grid})?> readPartial(
    String day,
    String? uid,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_partialKey(day, uid));
      if (raw == null) return null;
      final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      final grid = map['grid'];
      if (grid is! String || grid.isEmpty) return null;
      return (
        answers: Map<String, String>.from((map['answers'] as Map?) ?? const {}),
        grid: grid,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> clearPartial(String day, String? uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_partialKey(day, uid));
    } catch (_) {}
  }

  /// Entrega pendente (sem internet na hora): tenta de novo.
  Future<FornalhaResult?> retryPending(String day, String? uid) async {
    _scope(uid);
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_localKey(day, uid));
    if (raw == null) return null;
    final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    if (map['submitted'] == true) return FornalhaResult.fromMap(map);
    final answers = Map<String, String>.from(
      (map['answers'] as Map?) ?? const {},
    );
    return _submit(day, uid, answers);
  }

  /// Entregas que ficaram no aparelho (hoje e ontem — o servidor ainda
  /// aceita ontem até meio-dia): a Home tenta ao abrir, sem esperar a tela
  /// da Fornalha. Devolve os dias que entraram agora e ainda não deram
  /// passos ([markUnrecorded], resposta sem conferir na hora) — a Home
  /// passa cada um por [recordArrival]. Recusa (dia fechado) não entra.
  /// Uma tentativa por vez.
  Future<FornalhaFlush> flushPending(String? uid) {
    if (uid == null) return Future.value(const FornalhaFlush());
    return _flushing ??= _flush(uid).whenComplete(() => _flushing = null);
  }

  Future<FornalhaFlush>? _flushing;

  Future<FornalhaFlush> _flush(String uid) async {
    _scope(uid);
    final today = dayKey();
    var sent = false;
    final toRecord = <String, FornalhaResult>{};
    for (final day in [FornalhaWeek.addDays(today, -1), today]) {
      final local = await _readLocal(day, uid);
      if (local == null) continue;
      if (local.submitted) {
        // Entregue, mas a tela fechou antes de dar os passos (marca ainda
        // de pé): paga agora. Recusa só tira a marca.
        if (await takeUnrecorded(day, uid) && !local.refused) {
          toRecord[day] = local;
        }
        continue;
      }
      final r = await retryPending(day, uid);
      if (r == null || !r.submitted) continue;
      if (r.refused) {
        // Não conta: só tira a marca de passos pendentes.
        await takeUnrecorded(day, uid);
        sent = true;
        continue;
      }
      sent = true;
      if (await takeUnrecorded(day, uid)) toRecord[day] = r;
    }
    return FornalhaFlush(sent: sent, toRecord: toRecord);
  }

  /// Entrega que subiu depois (sem internet na hora): passos do dia no
  /// progresso e placar no Desafio Fornalha daquele dia — o mesmo caminho
  /// da tela ao terminar. Passos uma vez por dia (o progresso guarda o
  /// último dia); a sequência só quando [day] é hoje (dia de ontem
  /// entregue hoje não marca hoje como caminhado, e a sequência é contada
  /// pelo relógio do aparelho: ontem não dá para marcar depois).
  Future<int> recordArrival({
    required String day,
    required String? uid,
    required FornalhaResult result,
    required ProgressService progress,
    required CornerService corners,
    int? heatBeforeSunday,
  }) async {
    if (result.refused) return 0;
    final sunday = FornalhaWeek.weekdayOf(day) == 6;
    var heat = heatBeforeSunday ?? 0;
    if (sunday && heatBeforeSunday == null && result.steps <= 0) {
      heat = (await weekOf(day, uid)).heatBeforeSunday;
    }
    final steps = result.daySteps(sunday: sunday, heatBeforeSunday: heat);
    final granted = await progress.recordFornalhaDay(
      day,
      steps,
      medal: result.medal,
      session: day == dayKey(),
    );
    // Desafio desse dia: grava os acertos (o servidor também preenche o
    // lado ao receber a entrega) e paga a aposta do que já fechou.
    await corners.reportFornalha(
      day: day,
      correct: result.score,
      total: result.total,
      daySteps: steps,
    );
    await corners.claimFornalhaResults(progress);
    return granted;
  }

  Future<FornalhaResult?> _submit(
    String day,
    String? uid,
    Map<String, String> answers,
  ) async {
    try {
      final res = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('fornalhaSubmit')
          .call<Map<String, dynamic>>({'day': day, 'answers': answers});
      final data = Map<String, dynamic>.from(res.data);
      // O servidor manda: a primeira entrega do dia vale.
      final server = FornalhaResult(
        score: (data['score'] as num?)?.toInt() ?? 0,
        grid: (data['grid'] as String?) ?? '',
        total: ((data['grid'] as String?) ?? '').length,
        steps: (data['steps'] as num?)?.toInt() ?? 0,
        heat: (data['heat'] as num?)?.toInt() ?? 0,
        bonus: (data['bonus'] as num?)?.toInt() ?? 0,
        hotSundays: (data['hotSundays'] as num?)?.toInt() ?? 0,
        medal: data['medal'] == true,
      );
      if (server.medal) medalSeen = true;
      if (server.grid.isNotEmpty) await _writeLocal(day, uid, server, answers);
      return server;
    } on FirebaseFunctionsException catch (e) {
      debugPrint('fornalha: entrega recusada ${e.code} ${e.details}');
      // Dia fechado: não adianta tentar de novo, e o resultado não conta
      // (não ganha passos, dia nem entra na semana).
      if (e.code == 'failed-precondition') return _markRefused(day, uid);
      return null;
    } catch (e) {
      debugPrint('fornalha: entrega pendente: $e');
      return null;
    }
  }

  Future<FornalhaResult?> _readLocal(String day, String? uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localKey(day, uid));
      if (raw == null) return null;
      return FornalhaResult.fromMap(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeLocal(
    String day,
    String? uid,
    FornalhaResult r,
    Map<String, String> answers,
  ) async {
    _known[day] = r;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _localKey(day, uid),
      jsonEncode({
        'score': r.score,
        'grid': r.grid,
        'total': r.total,
        'submitted': r.submitted,
        'steps': r.steps,
        // Domingo: multiplicador, fogo e medalha voltam ao reabrir.
        'heat': r.heat,
        'bonus': r.bonus,
        'hotSundays': r.hotSundays,
        'medal': r.medal,
        if (r.refused) 'refused': true,
        'answers': answers,
      }),
    );
  }

  /// Entrega recusada (dia fechado): fica no aparelho como "não
  /// conferido" e para de tentar.
  Future<FornalhaResult?> _markRefused(String day, String? uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _localKey(day, uid);
      final raw = prefs.getString(key);
      if (raw == null) return null;
      final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      map['submitted'] = true;
      map['refused'] = true;
      await prefs.setString(key, jsonEncode(map));
      final r = FornalhaResult.fromMap(map);
      if (r != null) _known[day] = r;
      return r;
    } catch (_) {
      return null;
    }
  }
}

/// O que [FornalhaService.flushPending] fez: alguma entrega subiu ([sent])
/// e os dias que ainda precisam dar passos ([toRecord]).
class FornalhaFlush {
  const FornalhaFlush({this.sent = false, this.toRecord = const {}});

  final bool sent;
  final Map<String, FornalhaResult> toRecord;
}

/// Semana da Fornalha (segunda a domingo, Brasília). Mesma conta do
/// servidor (functions/fornalha.js heatOf): o multiplicador começa em 0× na
/// segunda; 2 de 3 acende o dia (+1×), 0 de 3 apaga (−1×, nunca abaixo de
/// 0×), 1 de 3 não muda. Domingo vale dobro: 6 perguntas (4 acendem) e a
/// pergunta de fogo, que vale 20 × o multiplicador (errou: metade).
class FornalhaWeek {
  const FornalhaWeek({
    required this.day,
    required this.days,
    this.played = const [],
    this.grids = const [],
  });

  static const maxHeat = 7;
  static const medalSundays = 7;

  /// Passos por acerto: segunda a sábado e domingo (dobro).
  static const stepsPerCorrect = StepsRules.fornalhaStepsPerCorrect;
  static const sundayStepsPerCorrect = StepsRules.fornalhaSundayStepsPerCorrect;

  /// Pergunta de fogo: passos por 1× do multiplicador.
  static const fireStepsPerX = StepsRules.fornalhaFireStepsPerX;

  /// Perguntas do dia: segunda a sábado e domingo (com a de fogo). Mesmos
  /// números de `WEEKDAY_QUESTIONS`/`SUNDAY_QUESTIONS` em functions/fornalha.js.
  static const weekdayQuestions = 3;
  static const sundayQuestions = 7;

  /// Domingo: perguntas comuns antes da de fogo; acertos que acendem.
  static const sundayPlain = 6;
  static const sundayMin = 4;

  final String day;

  /// Segunda a domingo: aceso, apagado (jogou mal ou faltou) ou `null`
  /// (hoje ainda não jogado, ou dia que vem).
  final List<bool?> days;

  /// Segunda a domingo: entrou na fornalha nesse dia (acendendo ou não).
  /// Separa "jogou e apagou" de "faltou" na tira da semana.
  final List<bool> played;

  /// Segunda até hoje: a grade de cada dia (null = não jogou).
  final List<String?> grids;

  /// Multiplicador da semana até agora (com o domingo, se já jogado).
  int get heat => heatOf(grids);

  /// Multiplicador que a pessoa leva para o domingo (segunda a sábado).
  int get heatBeforeSunday => heatOf(grids.take(6).toList());

  bool get isSunday => weekdayOf(day) == 6;

  /// [results]: de segunda até hoje (null = não jogou).
  static FornalhaWeek from(String day, List<FornalhaResult?> results) {
    final today = weekdayOf(day);
    return FornalhaWeek(
      day: day,
      days: [
        for (var i = 0; i < 7; i++)
          i > today || i >= results.length
              ? null
              : results[i] == null
              ? (i == today ? null : false)
              : i == 6
              ? dayLit(sundayPlainGrid(results[i]!.grid))
              : dayLit(results[i]!.grid),
      ],
      played: [
        for (var i = 0; i < 7; i++) i < results.length && results[i] != null,
      ],
      grids: [for (final r in results.take(7)) r?.grid],
    );
  }

  /// O dia acendeu? Dois terços certos (2 de 3; domingo, 4 de 6).
  static bool dayLit(String grid) {
    if (grid.isEmpty) return false;
    final right = '1'.allMatches(grid).length;
    return right * 3 >= grid.length * 2;
  }

  /// O dia apagou? Jogou e não acertou nenhuma.
  static bool dayOut(String grid) => grid.isNotEmpty && !grid.contains('1');

  /// +1 acendeu, −1 apagou, 0 o resto.
  static int dayDelta(String? grid) {
    if (grid == null) return 0;
    if (dayLit(grid)) return 1;
    if (dayOut(grid)) return -1;
    return 0;
  }

  /// Domingo: a pergunta de fogo (a 7ª) não conta para acender.
  static String sundayPlainGrid(String grid) =>
      grid.length > sundayPlain ? grid.substring(0, sundayPlain) : grid;

  /// Multiplicador a partir das grades de segunda em diante (o 7º item é o
  /// domingo; dele só as perguntas comuns contam).
  static int heatOf(List<String?> grids) {
    var heat = 0;
    for (var i = 0; i < grids.length && i < 7; i++) {
      final g = grids[i];
      final delta = dayDelta(g == null || i < 6 ? g : sundayPlainGrid(g));
      heat = (heat + delta).clamp(0, maxHeat);
    }
    return heat;
  }

  /// Pergunta de fogo: 20 × multiplicador (mín. 20); errou, metade.
  static int fireSteps(int heat, {required bool right}) {
    final full = fireStepsPerX * (heat < 1 ? 1 : heat);
    return right ? full : full ~/ 2;
  }

  /// Passos do dia pela grade. Domingo: [heat] = o multiplicador já com o
  /// próprio domingo (o que a pergunta de fogo multiplica).
  static int dayStepsOf(String grid, {required bool sunday, int heat = 0}) {
    if (!sunday) return '1'.allMatches(grid).length * stepsPerCorrect;
    final plain = '1'.allMatches(sundayPlainGrid(grid)).length;
    final fire = grid.length > sundayPlain
        ? fireSteps(heat, right: grid[sundayPlain] == '1')
        : 0;
    return plain * sundayStepsPerCorrect + fire;
  }

  /// 0 = segunda … 6 = domingo.
  static int weekdayOf(String day) =>
      DateTime.parse('${day}T12:00:00Z').weekday - 1;

  static String mondayOf(String day) => addDays(day, -weekdayOf(day));

  static String addDays(String day, int delta) => DateTime.parse(
    '${day}T12:00:00Z',
  ).add(Duration(days: delta)).toIso8601String().substring(0, 10);
}
