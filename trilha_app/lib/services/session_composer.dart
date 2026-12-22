import 'dart:math';

import '../data/question_bank.dart';
import '../l10n/l10n_global.dart';
import '../l10n/question_overlay.dart';
import '../models/difficulty.dart';
import '../models/trail.dart';
import '../services/progress_service.dart';
import '../services/remote_config_service.dart';
import '../utils/answer_phrase.dart';
import '../utils/palco_verse.dart';
import '../utils/vf_claim.dart';

/// Entrada da sessão: verso âncora + 1 nota ([docs/SESSAO_TREINO.md] §3.0).
class SessionEntrance {
  final String? ref;
  final String? verse;
  final String? note;

  const SessionEntrance({this.ref, this.verse, this.note});
}

/// Resultado do composer — sempre uma sessão única ([docs/SESSAO_TREINO.md]).
class SessionPlan {
  final List<Exercise> acts;
  final String insight;
  final List<String> bankQuestionIds;
  final List<String?> revealTags;
  final DifficultyMeta? difficultyMeta;
  final bool fromAuthoredExercises;

  const SessionPlan({
    required this.acts,
    required this.insight,
    this.bankQuestionIds = const [],
    this.revealTags = const [],
    this.difficultyMeta,
    this.fromAuthoredExercises = false,
  });

  bool get isEmpty => acts.isEmpty;
}

/// Monta atos **só a partir do banco** (`content_bank_questions`).
/// Sem hardcode local e sem `mission.exercises` embutidos.
class SessionComposer {
  SessionComposer._();

  /// [newConnect] false: conectar sempre com as ideias (a Fornalha confere
  /// a resposta no servidor, que só conhece o id da opção).
  static Exercise fromBankQuestion(
    BankQuestion bq, {
    Random? rng,
    bool newConnect = true,
  }) {
    bq = bq.withOverlay();
    final type = bq.type;
    final cid = (bq.correctAnswer ?? '').trim().isNotEmpty
        ? bq.correctAnswer!.trim()
        : bq.correctOptionId;
    final quote = extractQuotedAnswer(bq.feedbackCorrect);
    final skipRepair =
        type == ExerciseType.trueFalse ||
        type == ExerciseType.order ||
        type == ExerciseType.connect ||
        type == ExerciseType.match ||
        type == ExerciseType.tap ||
        type == ExerciseType.findInText ||
        type == ExerciseType.complete ||
        ((type == ExerciseType.choice ||
                type == ExerciseType.textSupported ||
                type == ExerciseType.bestInterpretation) &&
            isNamingAsk(bq.question));
    final repaired = skipRepair
        ? (options: bq.options, template: bq.template)
        : repairActOptions(
            options: List<QuestionOption>.from(bq.options),
            // Mesmo id que a correção usa (`correctAnswer` antes do default).
            correctId: bq.options.any((o) => o.id == cid)
                ? cid
                : bq.correctOptionId,
            passage: (bq.passageText ?? bq.template ?? '').trim(),
            quote: quote,
            question: bq.question,
            template: bq.template,
          );
    final opts = List<QuestionOption>.from(repaired.options);
    // V/F fica fixo (Verdadeiro, Falso). Todo o resto embaralha: a posição
    // da resposta nunca pode ser pista.
    if (type != ExerciseType.trueFalse) {
      opts.shuffle(rng);
    }

    var prompt = (bq.prompt ?? '').trim().isNotEmpty
        ? bq.prompt!.trim()
        : bq.question;
    var answer = cid;
    if (type == ExerciseType.trueFalse) {
      answer = _normalizeVfAnswer(answer, fallback: bq.correctOptionId);
      prompt = vfClaim(prompt);
    }
    final cue = type == ExerciseType.trueFalse ? prompt : _actCue(bq, prompt);

    // Conectar novo: ponte de palavras nas cenas, ligar pares na Travessia.
    // Sem os campos (ou com a chave desligada), as ideias de sempre.
    final newBridge =
        newConnect &&
        type == ExerciseType.connect &&
        RemoteConfigService.instance.wordBridgeEnabled;
    final link = newBridge ? WordLink.fromJson(bq.link) : null;
    final pairSet = newBridge && link == null ? parseLinkPairs(bq.pairs) : null;

    return Exercise(
      id: bq.id,
      type: pairSet != null ? ExerciseType.match : type,
      skill: _skillFor(bq),
      prompt: type == ExerciseType.tap || type == ExerciseType.findInText
          ? cue
          : prompt,
      cue: cue,
      options: type == ExerciseType.trueFalse
          ? [
              QuestionOption(
                id: 'true',
                text: QuestionOverlay.instance.trueLabel,
              ),
              QuestionOption(
                id: 'false',
                text: QuestionOverlay.instance.falseLabel,
              ),
            ]
          : opts,
      correctAnswer: answer,
      feedbackCorrect: bq.feedbackCorrect,
      feedbackWrong: bq.feedbackWrong,
      reference: bq.verseRef,
      passageText: bq.passageText,
      template: repaired.template,
      passageA: bq.passageA,
      passageB: bq.passageB,
      correctOrder: bq.correctOrder,
      note: bq.note,
      noteLabel: bq.noteLabel,
      beat: bq.beat,
      evidenceSpan: bq.evidenceSpan,
      retryHint: bq.hint,
      link: link,
      matchLeft: pairSet?.left ?? const [],
      matchRight: pairSet?.right ?? const [],
      correctPairs: pairSet?.correct ?? const {},
      matchRefs: pairSet?.refs ?? const {},
    );
  }

  static String _normalizeVfAnswer(String raw, {required String fallback}) {
    final a = raw.trim().toLowerCase();
    if (a == 'true' || a == 'verdadeiro' || a == 'v') return 'true';
    if (a == 'false' || a == 'falso' || a == 'f') return 'false';
    final f = fallback.trim().toLowerCase();
    if (f == 'true' || f == 'verdadeiro' || f == 'v') return 'true';
    if (f == 'false' || f == 'falso' || f == 'f') return 'false';
    return 'false';
  }

  static bool _vfIsTrue(BankQuestion q) {
    final a = _normalizeVfAnswer(
      q.correctAnswer ?? '',
      fallback: q.correctOptionId,
    );
    return a == 'true';
  }

  /// Id base sem sufixo de síntese (`__vftrue`).
  static String _vfBaseId(String id) =>
      id.endsWith('__vftrue') ? id.substring(0, id.length - 8) : id;

  /// Chave de enunciado V/F — evita verdadeiro+falso do mesmo ato na sessão.
  static String _vfStemKey(BankQuestion q) {
    final stem = q.question.trim().toLowerCase();
    if (stem.isNotEmpty) return 'stem:$stem';
    return 'id:${_vfBaseId(q.id)}';
  }

  /// Se o pool só tem V/F falso no formato legado (`Pergunta: recorte`),
  /// monta um verdadeiro a partir do recorte citado no feedback.
  /// Sem citação da resposta certa, não inverte — isso marcaria falsa uma
  /// afirmação já completa (ex.: terra “ordenada e cheia” em Gn 1:1–2).
  static BankQuestion? _tryVfAsTrue(BankQuestion q) {
    final m = RegExp(r'[“"]([^”"]+)[”"]').firstMatch(q.feedbackCorrect);
    final quoted = (m?.group(1) ?? '').trim();
    if (quoted.isEmpty) return null;
    if (!vfIsAskStem(q.question) && !vfIsAskStem(q.prompt ?? '')) {
      return null;
    }
    final stem = q.question.replaceAll(RegExp(r'\?\s*$'), '').trim();
    final prompt = vfClaimFromParts(stem, quoted);
    return BankQuestion(
      id: '${_vfBaseId(q.id)}__vftrue',
      trailSlug: q.trailSlug,
      difficulty: q.difficulty,
      section: q.section,
      question: q.question,
      options: const [
        QuestionOption(id: 'true', text: 'Verdadeiro'),
        QuestionOption(id: 'false', text: 'Falso'),
      ],
      correctOptionId: 'true',
      feedbackCorrect: q.feedbackCorrect,
      feedbackWrong: q.feedbackWrong,
      verseRef: q.verseRef,
      reveal: q.reveal,
      type: ExerciseType.trueFalse,
      prompt: prompt,
      cue: prompt,
      correctAnswer: 'true',
      passageText: q.passageText,
      template: q.template,
      passageA: q.passageA,
      passageB: q.passageB,
      correctOrder: q.correctOrder,
      note: q.note,
      noteLabel: q.noteLabel,
      beat: q.beat,
      skill: q.skill,
    );
  }

  static String _skillFor(BankQuestion bq) {
    final tagged = (bq.skill ?? '').trim();
    if (tagged.isNotEmpty) return tagged;
    return switch (bq.type) {
      ExerciseType.trueFalse ||
      ExerciseType.tap ||
      ExerciseType.findInText => 'observe',
      ExerciseType.connect || ExerciseType.match => 'connect',
      ExerciseType.order || ExerciseType.complete => 'understand',
      _ => 'understand',
    };
  }

  /// Entrada da sessão: verso curto (≤ ~40 palavras). [docs/SESSAO_TREINO.md] §5.
  static String clipEntranceVerse(String text, {int maxWords = 40}) {
    final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty) return t;
    final words = t.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.length <= maxWords) return t;
    return '${words.take(maxWords).join(' ')}…';
  }

  /// Mesmo layout para toda missão: ref + verso + contexto/conexão.
  /// Missão → estudo → atos. Insight não entra aqui (é spoiler).
  static SessionEntrance resolveEntrance({
    required Mission mission,
    String? studyRef,
    String? studyVerse,
    String? studyContext,
    List<Exercise> acts = const [],
  }) {
    final hookRef = (mission.hookRef ?? '').trim();
    final hookVerse = (mission.hookVerse ?? '').trim();
    final hookNote = (mission.localizedHookNote ?? '').trim();
    final hookThread = (mission.hookThread ?? '').trim();
    final fromStudyRef = (studyRef ?? '').trim();
    final fromStudyVerse = (studyVerse ?? '').trim();
    final fromStudyNote = (studyContext ?? '').trim();

    String? actRef;
    String? actVerse;
    for (final ex in acts) {
      final t = (ex.passageText ?? '').trim();
      if (t.length < 20) continue;
      actVerse = t;
      final r = (ex.reference ?? '').trim();
      if (r.isNotEmpty) actRef = r;
      break;
    }

    final ref = _firstNonEmpty([hookRef, fromStudyRef, actRef]);
    var verse = _firstNonEmpty([hookVerse, fromStudyVerse, actVerse]);
    if (verse != null) {
      verse = clipEntranceVerse(verse);
    }

    final introNote = _noteFromIntro(mission.localizedIntro, verse: verse);
    final note = _clipEntranceNote(
      _firstNonEmpty([hookNote, hookThread, fromStudyNote, introNote]),
    );

    return SessionEntrance(
      ref: ref,
      verse: verse,
      note: note != null && note != verse ? note : null,
    );
  }

  static String? _firstNonEmpty(Iterable<String?> values) {
    for (final v in values) {
      final t = (v ?? '').trim();
      if (t.isNotEmpty) return t;
    }
    return null;
  }

  static final _ctaTail = RegExp(
    r'(?:\s*(?:vamos começar por aqui|vamos começar|você consegue!?)[^.!?]*[.!?]?\s*)+$',
    caseSensitive: false,
  );

  /// Intro narrativo vira nota de contexto — nunca o palco do verso.
  static String? _noteFromIntro(String intro, {String? verse}) {
    var t = intro.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty) return null;
    t = t.replaceAll(_ctaTail, '').trim();
    if (t.isEmpty) return null;
    final lower = t.toLowerCase();
    if (lower.startsWith('hora de provar') ||
        lower.contains('o que aprendeu sobre')) {
      return null;
    }
    final v = (verse ?? '').trim();
    if (v.isNotEmpty && (t == v || t.contains(v))) return null;
    return t;
  }

  static String? _clipEntranceNote(String? text) {
    final t = (text ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty) return null;
    final parts = t.split(RegExp(r'(?<=[.!?])\s+'));
    if (parts.length <= 2) return t;
    return parts.take(2).join(' ');
  }

  static const _feedbackStops = {
    'para',
    'porque',
    'por',
    'com',
    'uma',
    'uns',
    'pelo',
    'pela',
    'depois',
    'antes',
    'quando',
    'onde',
    'quem',
    'como',
    'isso',
    'este',
    'esta',
    'esse',
    'essa',
    'aquele',
    'aquela',
    'abre',
    'desce',
    'sobe',
    'vai',
    'disse',
    'deus',
    'senhor',
  };

  /// Trecho curto para o overlay de erro: janela em torno da palavra da pergunta,
  /// não o capítulo inteiro a partir do v. 1.
  static String clipFeedbackPassage(
    String text, {
    String hint = '',
    int maxWords = 42,
  }) {
    final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty) return t;
    final words = t.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.length <= maxWords) return t;

    final needles = hint
        .toLowerCase()
        .replaceAll(RegExp(r'[^\p{L}\s]', unicode: true), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 4 && !_feedbackStops.contains(w))
        .map(foldKey)
        .toList();
    final folded = [
      for (final w in words)
        foldKey(w.replaceAll(RegExp(r'[^\p{L}]', unicode: true), '')),
    ];

    var anchor = -1;
    for (final n in needles) {
      if (n.isEmpty) continue;
      for (var i = 0; i < folded.length; i++) {
        final w = folded[i];
        if (w.length >= 4 && (w.contains(n) || n.contains(w))) {
          if (i > anchor) anchor = i;
          break;
        }
      }
    }

    var start = 0;
    if (anchor >= 0) {
      start = (anchor - maxWords ~/ 5).clamp(0, words.length - maxWords);
    }
    final slice = words.sublist(start, start + maxWords).join(' ');
    final prefix = start > 0 ? '…' : '';
    return '$prefix$slice…';
  }

  static bool _genericCompleteCue(String text) {
    final t = text.trim().toLowerCase().replaceAll(RegExp(r'[.!?…]+$'), '');
    return t.isEmpty ||
        t == 'complete' ||
        t == 'complete a lacuna' ||
        t.startsWith('complete a lacuna');
  }

  /// Enunciado do ato: pergunta real, nunca “Complete a lacuna” repetindo o verbo.
  static String _actCue(BankQuestion bq, String prompt) {
    final type = bq.type;
    final raw = _tapCueWithoutSpoiler(bq, prompt);
    if (type == ExerciseType.complete) {
      final q = bq.question.trim();
      if (_genericCompleteCue(raw) && q.isNotEmpty && !_genericCompleteCue(q)) {
        return q;
      }
    }
    if (type == ExerciseType.order && raw.trim().isEmpty) {
      return L10n.current.exerciseCueOrder;
    }
    if (type == ExerciseType.match && raw.trim().isEmpty) {
      return L10n.current.exerciseCueMatch;
    }
    return raw;
  }

  /// Tap: enunciado não pode ser o próprio trecho-alvo (`Toque no texto: X`).
  /// O padrão PT detecta spoiler no banco (conteúdo ainda só em pt-BR).
  static String _tapCueWithoutSpoiler(BankQuestion bq, String prompt) {
    final rawCue = (bq.cue ?? '').trim().isNotEmpty ? bq.cue!.trim() : prompt;
    if (bq.type != ExerciseType.tap && bq.type != ExerciseType.findInText) {
      return rawCue;
    }
    final optionTexts = {
      for (final o in bq.options) o.text.trim().toLowerCase(),
    };
    bool spoils(String text) {
      final m = RegExp(
        r'^Toque no texto:\s*(.+)$',
        caseSensitive: false,
      ).firstMatch(text.trim());
      if (m == null) return false;
      return optionTexts.contains(m.group(1)!.trim().toLowerCase());
    }

    if (!spoils(rawCue) && !spoils(prompt)) return rawCue;
    final ask = bq.question.trim();
    if (ask.isNotEmpty) return ask;
    return L10n.current.exerciseCueTap;
  }

  static Exercise fromQuestion(Question q, {required String id, Random? rng}) {
    final opts = List<QuestionOption>.from(q.options)..shuffle(rng);
    return Exercise(
      id: id,
      type: ExerciseType.choice,
      skill: 'understand',
      prompt: q.question,
      cue: q.question,
      options: opts,
      correctAnswer: q.correctOptionId,
      feedbackCorrect: q.feedbackCorrect,
      feedbackWrong: q.feedbackWrong,
      reference: q.verseRef,
    );
  }

  /// Slot de gesto (aliases não contam como tipos distintos na sessão).
  static ExerciseType gestureSlot(ExerciseType t) => switch (t) {
    ExerciseType.findInText => ExerciseType.tap,
    ExerciseType.match => ExerciseType.connect,
    _ => t,
  };

  /// Gesto que a pessoa vê: o Toque que vira lacuna no palco é o mesmo
  /// gesto do Completar ("Palavra"). Conta como um só — uma lacuna por sessão.
  static ExerciseType exerciseSlot(Exercise e) =>
      e.usesCompletePalco ? ExerciseType.complete : gestureSlot(e.type);

  static ExerciseType bankSlot(BankQuestion q) {
    if (q.type == ExerciseType.tap &&
        q.passageA == null &&
        q.passageB == null &&
        ((q.template ?? '').contains('___') ||
            fromBankQuestion(q).usesCompletePalco)) {
      return ExerciseType.complete;
    }
    return gestureSlot(q.type);
  }

  /// Ponte (conectar / ligar pares / toque entre dois trechos) fora do ar
  /// até o gesto ser refeito. Desligar aqui some com ela de toda sessão.
  static const bridgeHidden = false;

  static bool isHiddenGesture(
    ExerciseType type, {
    Object? passageA,
    Object? passageB,
  }) {
    if (!bridgeHidden) return false;
    if (gestureSlot(type) == ExerciseType.connect) return true;
    final tapLike = type == ExerciseType.tap || type == ExerciseType.findInText;
    return tapLike && (passageA != null || passageB != null);
  }

  static bool _servable(BankQuestion q) =>
      !isHiddenGesture(q.type, passageA: q.passageA, passageB: q.passageB);

  /// Teto de Escolher na sessão mista ([docs/SESSAO_TREINO.md] §4).
  static int maxChoiceActs(int sessionMax) =>
      (sessionMax * 0.4).floor().clamp(1, sessionMax);

  /// Escolha factual nunca leva o começo do versículo como alternativa.
  static bool choiceServeable(BankQuestion q) {
    if (q.type != ExerciseType.choice &&
        q.type != ExerciseType.textSupported &&
        q.type != ExerciseType.bestInterpretation) {
      return true;
    }
    final passage = (q.passageText ?? '').trim();
    if (passage.isEmpty) return true;
    final ask = q.question.trim().isNotEmpty ? q.question : (q.prompt ?? '');
    if (!isNamingAsk(ask)) return true;
    return !q.options.any((o) => isVerseFragmentOption(o.text, passage));
  }

  /// Ordena atos: toque → V/F → ordenar → escolha → completar → conectar
  /// (toque com a resposta no trecho vira o Completar da cena).
  /// Permite 2º Escolher no meio (≤ 40%). V/F no máx. 2. Sem o mesmo gesto 4× seguidas.
  static List<Exercise> arrangeActs(List<Exercise> raw, {int max = 6}) {
    final playable = raw
        .where((e) => e.hasPlayableContent && e.type != ExerciseType.insight)
        .where(
          (e) => !isHiddenGesture(
            e.type,
            passageA: e.passageA,
            passageB: e.passageB,
          ),
        )
        .where((e) => (e.beat ?? '').toLowerCase() != 'revisão')
        .where((e) {
          final id = e.id.toLowerCase();
          return !id.contains('-review') && !id.endsWith('-review');
        })
        .toList();

    final bySlot = <ExerciseType, List<Exercise>>{};
    for (final e in playable) {
      bySlot.putIfAbsent(exerciseSlot(e), () => []).add(e);
    }

    // Toque primeiro — mão no texto (diversão); V/F em seguida.
    const preferred = <ExerciseType>[
      ExerciseType.tap,
      ExerciseType.trueFalse,
      ExerciseType.order,
      ExerciseType.choice,
      ExerciseType.complete,
      ExerciseType.connect,
    ];

    final ordered = <Exercise>[];

    int countSlot(ExerciseType slot) =>
        ordered.where((e) => exerciseSlot(e) == slot).length;

    bool canAdd(Exercise e) {
      if (ordered.length >= max) return false;
      final slot = exerciseSlot(e);
      if (slot == ExerciseType.complete &&
          countSlot(ExerciseType.complete) >= 1) {
        return false;
      }
      if (slot == ExerciseType.choice &&
          countSlot(ExerciseType.choice) >= maxChoiceActs(max)) {
        return false;
      }
      if (slot == ExerciseType.trueFalse &&
          countSlot(ExerciseType.trueFalse) >= 2) {
        return false;
      }
      if (ordered.length >= 3) {
        final last3 = ordered.sublist(ordered.length - 3);
        if (last3.every((x) => exerciseSlot(x) == slot)) return false;
      }
      return true;
    }

    void takeOne(ExerciseType t, {bool insertSecondChoice = false}) {
      final list = bySlot[t];
      if (list == null || list.isEmpty) return;
      final e = list.first;
      if (!canAdd(e)) return;
      list.removeAt(0);
      if (insertSecondChoice &&
          t == ExerciseType.choice &&
          countSlot(ExerciseType.choice) >= 1) {
        final first = ordered.indexWhere(
          (x) => exerciseSlot(x) == ExerciseType.choice,
        );
        final insertAt = first >= 0
            ? (first + 2).clamp(0, ordered.length)
            : ordered.length;
        ordered.insert(insertAt, e);
      } else {
        ordered.add(e);
      }
    }

    for (final t in preferred) {
      takeOne(t);
    }

    const fillOrder = <ExerciseType>[
      ExerciseType.choice,
      ExerciseType.order,
      ExerciseType.complete,
      ExerciseType.tap,
      ExerciseType.connect,
      ExerciseType.trueFalse,
    ];
    var added = true;
    while (ordered.length < max && added) {
      added = false;
      for (final t in fillOrder) {
        final before = ordered.length;
        takeOne(t, insertSecondChoice: t == ExerciseType.choice);
        if (ordered.length > before) {
          added = true;
          break;
        }
      }
    }
    if (ordered.length > max) return ordered.sublist(0, max);
    return ordered;
  }

  /// Roda do descanso: na cena comum (5 + Bônus) um gesto fica de fora e
  /// volta na cena seguinte, quando sai o próximo da roda.
  static const restRotation = <ExerciseType>[
    ExerciseType.trueFalse,
    ExerciseType.tap,
    ExerciseType.choice,
    ExerciseType.order,
    ExerciseType.complete,
    ExerciseType.connect,
  ];

  /// Tira do [pool] o gesto que descansa na cena [sceneIndex] da trilha.
  /// Cada modo começa num ponto da roda, para Observação e Compreensão da
  /// mesma cena não perderem o mesmo gesto. Refazendo a cena, descansa o
  /// primeiro gesto já visto — o que ficou de fora da 1ª vez entra.
  /// Com 5 gestos ou menos no banco, nada sai.
  static List<BankQuestion> withRestingGesture({
    required List<BankQuestion> pool,
    required int sceneIndex,
    required TrailDifficulty difficulty,
    Set<String> usedIds = const {},
  }) {
    final servable = pool.where(_servable).toList();
    final slotOf = {for (final q in servable) q.id: bankSlot(q)};
    final present = slotOf.values.toSet();
    if (present.length <= ProgressService.normalQuestionCount) return pool;

    final n = restRotation.length;
    final base = sceneIndex + difficulty.index * 2;
    final wheel = [
      for (var k = 0; k < n; k++) restRotation[(base + k) % n],
    ].where(present.contains).toList();

    bool seen(ExerciseType slot) => servable
        .where((q) => slotOf[q.id] == slot)
        .every((q) => usedIds.contains(q.id));

    final replay = servable.any((q) => usedIds.contains(q.id));
    final rest = replay
        ? wheel.firstWhere(seen, orElse: () => wheel.first)
        : wheel.first;
    return pool.where((q) => (slotOf[q.id] ?? bankSlot(q)) != rest).toList();
  }

  /// Primeiro 1 de cada gesto; depois preenche até [max] (2º Escolher ≤ 40%).
  /// V/F: alterna verdadeiro/falso (evita Firestore legado só-falso).
  /// Nunca repete o mesmo enunciado V/F (verdadeiro + falso do mesmo ato).
  static List<BankQuestion> pickDiverseBankQuestions({
    required List<BankQuestion> pool,
    required Set<String> usedIds,
    required int max,
    String missionSlug = '',
    Random? rng,
  }) {
    const types = <ExerciseType>[
      ExerciseType.tap,
      ExerciseType.trueFalse,
      ExerciseType.order,
      ExerciseType.choice,
      ExerciseType.complete,
      ExerciseType.connect,
    ];
    final random = rng ?? Random(missionSlug.hashCode);
    final slotOf = {for (final q in pool) q.id: bankSlot(q)};
    ExerciseType slotFor(BankQuestion q) => slotOf[q.id] ?? gestureSlot(q.type);
    final picked = <BankQuestion>[];
    final seenIds = <String>{};
    final seenVfStems = <String>{};

    bool vfAvailable(BankQuestion q) {
      if (seenIds.contains(q.id)) return false;
      if (seenIds.contains(_vfBaseId(q.id))) return false;
      if (seenIds.contains('${_vfBaseId(q.id)}__vftrue')) return false;
      if (seenVfStems.contains(_vfStemKey(q))) return false;
      return true;
    }

    void markPicked(BankQuestion q) {
      picked.add(q);
      seenIds.add(q.id);
      if (q.type == ExerciseType.trueFalse) {
        final base = _vfBaseId(q.id);
        seenIds.add(base);
        seenIds.add('${base}__vftrue');
        seenVfStems.add(_vfStemKey(q));
      }
    }

    BankQuestion? bestFor(ExerciseType type) {
      final matches = pool.where(_servable).where((q) {
        if (type == ExerciseType.trueFalse) {
          if (!vfAvailable(q)) return false;
        } else if (seenIds.contains(q.id)) {
          return false;
        }
        if (type == ExerciseType.trueFalse) return q.type == type;
        if (type == ExerciseType.choice) {
          return q.type == type && choiceServeable(q);
        }
        return slotFor(q) == type;
      }).toList();
      if (matches.isEmpty) return null;

      if (type == ExerciseType.trueFalse) {
        final unused = matches.where((q) => !usedIds.contains(q.id)).toList();
        final candidates = unused.isNotEmpty ? unused : matches;
        final trues = candidates.where(_vfIsTrue).toList();
        final falses = candidates.where((q) => !_vfIsTrue(q)).toList();
        final preferTrue =
            (missionSlug.hashCode ^ usedIds.length ^ picked.length).isEven;
        if (preferTrue) {
          if (trues.isNotEmpty) return trues[random.nextInt(trues.length)];
          if (falses.isNotEmpty &&
              picked.every((q) => q.type != ExerciseType.trueFalse)) {
            final source = falses.first;
            if (!vfAvailable(source)) return null;
            return _tryVfAsTrue(source) ?? source;
          }
        } else {
          if (falses.isNotEmpty) return falses[random.nextInt(falses.length)];
          if (trues.isNotEmpty) return trues[random.nextInt(trues.length)];
        }
        return candidates.first;
      }

      final unused = matches.where((q) => !usedIds.contains(q.id)).toList();
      final candidates = unused.isNotEmpty ? unused : matches;
      return candidates[random.nextInt(candidates.length)];
    }

    for (final t in types) {
      if (picked.length >= max) break;
      final q = bestFor(t);
      if (q == null) continue;
      if (q.type == ExerciseType.trueFalse) {
        if (seenVfStems.contains(_vfStemKey(q))) continue;
        if (seenIds.contains(_vfBaseId(q.id))) continue;
      } else if (seenIds.contains(q.id)) {
        continue;
      }
      markPicked(q);
    }

    const fillOrder = <ExerciseType>[
      ExerciseType.choice,
      ExerciseType.order,
      ExerciseType.complete,
      ExerciseType.tap,
      ExerciseType.connect,
      ExerciseType.trueFalse,
    ];
    var added = true;
    while (picked.length < max && added) {
      added = false;
      for (final t in fillOrder) {
        if (picked.length >= max) break;
        if (t == ExerciseType.choice) {
          final n = picked
              .where((q) => slotFor(q) == ExerciseType.choice)
              .length;
          if (n >= maxChoiceActs(max)) continue;
        }
        if (t == ExerciseType.complete &&
            picked.any((q) => slotFor(q) == ExerciseType.complete)) {
          continue;
        }
        if (t == ExerciseType.trueFalse) {
          final n = picked
              .where((q) => q.type == ExerciseType.trueFalse)
              .length;
          if (n >= 2) continue;
        }
        final q = bestFor(t);
        if (q == null) continue;
        if (q.type == ExerciseType.trueFalse) {
          if (seenVfStems.contains(_vfStemKey(q))) continue;
          if (seenIds.contains(_vfBaseId(q.id))) continue;
        } else if (seenIds.contains(q.id)) {
          continue;
        }
        markPicked(q);
        added = true;
        break;
      }
    }
    return picked;
  }

  /// Micro-review do banco — **outro gesto**, nunca repete tipo já usado na sessão.
  static Exercise? reviewFromBank({
    required String missionSlug,
    required TrailDifficulty difficulty,
    required String trailSlug,
    required Set<String> usedInSession,
    Set<ExerciseType> usedTypes = const {},
  }) {
    final blocked = {for (final t in usedTypes) gestureSlot(t)};
    final all = QuestionBank.instance.bankQuestionsCacheOrEmpty
        .where(
          (q) =>
              q.difficulty == difficulty &&
              q.trailSlug == trailSlug &&
              QuestionBank.matchesMissionSection(q, missionSlug) &&
              !usedInSession.contains(q.id) &&
              !blocked.contains(bankSlot(q)) &&
              _servable(q),
        )
        .toList();
    if (all.isEmpty) return null;

    BankQuestion? pick;
    for (final q in all) {
      final id = q.id.toLowerCase();
      if (id.contains('-review') || (q.reveal ?? '') == 'review') {
        pick = q;
        break;
      }
    }
    // Preferir gesto diferente dos básicos já vistos: order/complete/connect/choice/tap/VF.
    pick ??= all
        .where(
          (q) =>
              q.type == ExerciseType.order ||
              q.type == ExerciseType.complete ||
              q.type == ExerciseType.connect ||
              q.type == ExerciseType.tap ||
              q.type == ExerciseType.trueFalse ||
              q.type == ExerciseType.choice,
        )
        .firstOrNull;
    pick ??= all.firstOrNull;
    if (pick == null) return null;
    return PalcoVerse.apply(fromBankQuestion(pick));
  }

  static Future<SessionPlan> compose({
    required Mission mission,
    required String missionSlug,
    String? trailSlug,
    String? moduleTitle,
    required bool usesBank,
    required ProgressService progress,
    bool practiceMode = false,
    List<String>? questionIdsOverride,

    /// Posição da cena na trilha — escolhe o gesto que descansa.
    int? sceneIndex,
    Random? rng,
  }) async {
    DifficultyMeta? meta;
    TrailDifficulty difficulty = TrailDifficulty.semente;

    if (usesBank && trailSlug != null) {
      final diffId =
          progress.difficultyForScene(trailSlug, missionSlug) ??
          TrailDifficulty.semente.id;
      difficulty = TrailDifficulty.fromId(diffId) ?? TrailDifficulty.semente;
      meta = await QuestionBank.instance.metaFor(difficulty);
    }

    final insight = (mission.localizedCentralInsight ?? '').trim();

    // Prática / override: IDs do banco.
    if (questionIdsOverride != null && questionIdsOverride.isNotEmpty) {
      final acts = <Exercise>[];
      final tags = <String?>[];
      final usedIds = <String>[];
      for (final id in questionIdsOverride) {
        final bq = QuestionBank.instance.byId(id);
        if (bq != null) {
          acts.add(fromBankQuestion(bq, rng: rng));
          tags.add(bq.reveal == 'null' ? null : bq.reveal);
          usedIds.add(id);
        }
      }
      if (acts.isNotEmpty) {
        return _planWithPalco(
          SessionPlan(
            acts: arrangeActs(acts),
            insight: insight,
            bankQuestionIds: usedIds,
            revealTags: tags,
            difficultyMeta: meta,
          ),
        );
      }
    }

    // Fonte canônica: banco Firestore.
    if (usesBank && trailSlug != null) {
      final pool = await QuestionBank.instance.listForMission(
        difficulty: difficulty,
        moduleTitle: moduleTitle,
        section: mission.resolvedBankSection,
        trailSlug: mission.bankTrailSlug ?? trailSlug,
      );
      final max = ProgressService.questionCountForMission(
        isBoss: mission.isBoss,
      ).clamp(5, 12);
      final usedIds = progress.usedQuestionIds.toSet();
      final scenePool = !mission.isBoss && sceneIndex != null && sceneIndex >= 0
          ? withRestingGesture(
              pool: pool,
              sceneIndex: sceneIndex,
              difficulty: difficulty,
              usedIds: usedIds,
            )
          : pool;
      final picked = pickDiverseBankQuestions(
        pool: scenePool,
        usedIds: usedIds,
        max: max,
        missionSlug: missionSlug,
        rng: rng,
      );
      final converted = picked
          .map((q) => fromBankQuestion(q, rng: rng))
          .toList();
      final acts = arrangeActs(converted, max: max);
      if (acts.isNotEmpty) {
        return _planWithPalco(
          SessionPlan(
            acts: acts,
            insight: insight,
            bankQuestionIds: acts.map((e) => e.id).toList(),
            revealTags: acts.map((e) {
              final bq = QuestionBank.instance.byId(e.id);
              if (bq == null || bq.reveal == 'null') return null;
              return bq.reveal;
            }).toList(),
            difficultyMeta: meta,
          ),
        );
      }
    }

    // Fallback raro: questions embutidas na missão (legado) — ainda via adaptador.
    final embedded = <Exercise>[];
    for (var i = 0; i < mission.questions.length; i++) {
      embedded.add(
        fromQuestion(mission.questions[i], id: '${mission.slug}_q$i', rng: rng),
      );
    }
    return _planWithPalco(
      SessionPlan(
        acts: arrangeActs(embedded),
        insight: insight,
        difficultyMeta: meta,
        fromAuthoredExercises: false,
      ),
    );
  }

  static Future<SessionPlan> _planWithPalco(SessionPlan plan) async {
    if (plan.acts.isEmpty) return plan;
    return SessionPlan(
      acts: await PalcoVerse.hydrateAll(plan.acts),
      insight: plan.insight,
      bankQuestionIds: plan.bankQuestionIds,
      revealTags: plan.revealTags,
      difficultyMeta: plan.difficultyMeta,
      fromAuthoredExercises: plan.fromAuthoredExercises,
    );
  }
}
