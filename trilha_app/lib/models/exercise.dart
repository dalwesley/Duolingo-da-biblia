import '../l10n/l10n_global.dart';
import '../l10n/question_overlay.dart';
import '../utils/vf_claim.dart';
import 'trail.dart';

/// Tipos / gestos do contrato de sessão ([docs/SESSAO_TREINO.md]).
enum ExerciseType {
  choice,
  trueFalse,
  findInText,
  tap,
  connect,
  textSupported,
  order,
  match,
  complete,
  insight,
  explain,
  classify,
  review,
  bestInterpretation;

  static ExerciseType fromId(String? raw) {
    switch ((raw ?? 'choice').trim().toLowerCase()) {
      case 'true_false':
      case 'truefalse':
      case 'tf':
        return ExerciseType.trueFalse;
      case 'find_in_text':
      case 'findintext':
        return ExerciseType.findInText;
      case 'tap':
      case 'touch':
        return ExerciseType.tap;
      case 'connect':
      // Tipos só das métricas (statType): ponte de palavras e ligar pares.
      case 'link':
        return ExerciseType.connect;
      case 'text_supported':
      case 'textsupported':
        return ExerciseType.textSupported;
      case 'order':
        return ExerciseType.order;
      case 'match':
      case 'pair':
      case 'pairs':
        return ExerciseType.match;
      case 'complete':
      case 'fill':
        return ExerciseType.complete;
      case 'insight':
        return ExerciseType.insight;
      case 'explain':
        return ExerciseType.explain;
      case 'classify':
        return ExerciseType.classify;
      case 'review':
        return ExerciseType.review;
      case 'best_interpretation':
      case 'bestinterpretation':
        return ExerciseType.bestInterpretation;
      case 'choice':
      default:
        return ExerciseType.choice;
    }
  }

  String get wireId => switch (this) {
    ExerciseType.trueFalse => 'true_false',
    ExerciseType.findInText => 'find_in_text',
    ExerciseType.textSupported => 'text_supported',
    ExerciseType.bestInterpretation => 'best_interpretation',
    _ => name,
  };

  String get labelPt => switch (this) {
    ExerciseType.trueFalse => L10n.current.exerciseTypeTrueFalse,
    ExerciseType.findInText => L10n.current.exerciseTypeFindInText,
    ExerciseType.tap => L10n.current.exerciseTypeTap,
    ExerciseType.connect => L10n.current.exerciseTypeConnect,
    ExerciseType.textSupported => L10n.current.exerciseTypeTextSupported,
    ExerciseType.choice => L10n.current.exerciseTypeChoice,
    ExerciseType.order => L10n.current.exerciseTypeOrder,
    ExerciseType.match => L10n.current.exerciseTypeMatch,
    ExerciseType.complete => L10n.current.exerciseTypeComplete,
    ExerciseType.insight => L10n.current.exerciseTypeInsight,
    ExerciseType.explain => L10n.current.exerciseTypeExplain,
    ExerciseType.classify => L10n.current.exerciseTypeClassify,
    ExerciseType.review => L10n.current.exerciseTypeReview,
    ExerciseType.bestInterpretation =>
      L10n.current.exerciseTypeBestInterpretation,
  };

  bool get isPlayable => switch (this) {
    ExerciseType.choice ||
    ExerciseType.trueFalse ||
    ExerciseType.findInText ||
    ExerciseType.tap ||
    ExerciseType.connect ||
    ExerciseType.textSupported ||
    ExerciseType.order ||
    ExerciseType.match ||
    ExerciseType.complete ||
    ExerciseType.insight => true,
    _ => false,
  };

  /// Não consome lâmpada / não conta como quiz.
  bool get isRevealOnly => this == ExerciseType.insight;
}

class ExercisePassage {
  final String ref;
  final String text;

  const ExercisePassage({required this.ref, required this.text});

  factory ExercisePassage.fromJson(Map<String, dynamic> json) {
    return ExercisePassage(
      ref: (json['ref'] as String?) ?? (json['reference'] as String?) ?? '',
      text: (json['text'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'ref': ref, 'text': text};
}

/// Ponte de palavras: três palavras marcadas em cada trecho; a pessoa liga a
/// de A que ecoa na de B. Resposta no formato "i:j" (índices em [a] e [b]).
/// No banco o gesto segue `connect` (o app antigo ignora `link` e mostra as
/// ideias de sempre).
class WordLink {
  final List<String> a;
  final List<String> b;
  final int answerA;
  final int answerB;

  /// Por que as duas palavras se ligam — aparece na tábua no acerto.
  final String? why;

  /// Interpretação: depois da ponte, pergunta o que ela mostra (as opções
  /// de sempre do exercício). Resposta vira "i:j/opção".
  final bool ask;

  const WordLink({
    required this.a,
    required this.b,
    required this.answerA,
    required this.answerB,
    this.why,
    this.ask = false,
  });

  String get answer => '$answerA:$answerB';

  List<QuestionOption> get optionsA => [
    for (var i = 0; i < a.length; i++) QuestionOption(id: 'a$i', text: a[i]),
  ];

  List<QuestionOption> get optionsB => [
    for (var i = 0; i < b.length; i++) QuestionOption(id: 'b$i', text: b[i]),
  ];

  /// "i:j" → as duas palavras, ou null se fora do intervalo.
  (String, String)? wordsOf(String raw) {
    final kv = raw.trim().split(':');
    if (kv.length != 2) return null;
    final i = int.tryParse(kv[0]);
    final j = int.tryParse(kv[1]);
    if (i == null || j == null) return null;
    if (i < 0 || i >= a.length || j < 0 || j >= b.length) return null;
    return (a[i], b[j]);
  }

  /// Só vale com 2–4 palavras por lado e a resposta dentro delas.
  static WordLink? fromJson(Object? raw) {
    if (raw is! Map) return null;
    List<String> words(Object? v) => v is List
        ? [
            for (final w in v)
              if (w != null && w.toString().trim().isNotEmpty)
                w.toString().trim(),
          ]
        : const [];
    final a = words(raw['a']);
    final b = words(raw['b']);
    final ans = raw['answer'];
    if (a.length < 2 || a.length > 4 || b.length < 2 || b.length > 4) {
      return null;
    }
    if (ans is! List || ans.length != 2) return null;
    final i = int.tryParse(ans[0].toString());
    final j = int.tryParse(ans[1].toString());
    if (i == null || j == null) return null;
    if (i < 0 || i >= a.length || j < 0 || j >= b.length) return null;
    final why = raw['why']?.toString().trim();
    return WordLink(
      a: a,
      b: b,
      answerA: i,
      answerB: j,
      why: why == null || why.isEmpty ? null : why,
      ask: raw['ask'] == true,
    );
  }

  /// Mesma ponte com outro porquê (overlay EN/ES).
  WordLink withWhy(String? text) => WordLink(
    a: a,
    b: b,
    answerA: answerA,
    answerB: answerB,
    why: (text ?? '').trim().isEmpty ? why : text!.trim(),
    ask: ask,
  );
}

/// Pares da Travessia (`pairs: [{left, right}]`): ids l0…/r0…, o certo é
/// lN→rN. Nulo com menos de dois pares válidos.
({
  List<QuestionOption> left,
  List<QuestionOption> right,
  Map<String, String> correct,
  Map<String, String> refs,
})?
parseLinkPairs(Object? raw) {
  if (raw is! List) return null;
  final left = <QuestionOption>[];
  final right = <QuestionOption>[];
  final correct = <String, String>{};
  final refs = <String, String>{};
  for (final p in raw.whereType<Map>()) {
    final l = (p['left'] ?? '').toString().trim();
    final r = (p['right'] ?? '').toString().trim();
    if (l.isEmpty || r.isEmpty) continue;
    final i = left.length;
    left.add(QuestionOption(id: 'l$i', text: l));
    right.add(QuestionOption(id: 'r$i', text: r));
    correct['l$i'] = 'r$i';
    final ref = (p['ref'] ?? '').toString().trim();
    if (ref.isNotEmpty) refs['l$i'] = ref;
  }
  if (left.length < 2) return null;
  return (left: left, right: right, correct: correct, refs: refs);
}

/// Exercício tipado — um micro-ato da sessão.
class Exercise {
  final String id;
  final ExerciseType type;
  final String skill;
  final String prompt;

  /// Instrução curta de tarefa (secundária). Se vazia, UI deriva do prompt.
  final String? cue;
  final String? reference;
  final String? passageText;
  final List<QuestionOption> options;
  final String correctAnswer;
  final String feedbackCorrect;
  final Map<String, String> feedbackWrong;
  final String? retryHint;
  final List<String> targets;
  final ExercisePassage? passageA;
  final ExercisePassage? passageB;
  final String? beat;

  /// Nota bíblica (contexto / curiosidade) — aparece no ato, sem spoiler.
  final String? note;
  final String? noteLabel;

  /// Instrução explícita do que fazer (acima do contexto/texto).
  final String? instruction;

  /// Ordem correta dos ids (gesto order).
  final List<String> correctOrder;

  /// Template com `___` (gesto complete).
  final String? template;

  /// Pares corretos leftId→rightId (gesto match), serializado "a:x,b:y".
  final Map<String, String> correctPairs;
  final List<QuestionOption> matchLeft;
  final List<QuestionOption> matchRight;

  /// Referência de cada par (leftId→ref), mostrada quando o par acende.
  final Map<String, String> matchRefs;

  /// Trecho literal do palco que prova a resposta — acende no feedback.
  final String? evidenceSpan;

  /// Ponte de palavras (conectar novo). Nulo = as ideias de sempre.
  final WordLink? link;

  const Exercise({
    required this.id,
    required this.type,
    required this.prompt,
    required this.correctAnswer,
    this.skill = 'observe',
    this.cue,
    this.reference,
    this.passageText,
    this.options = const [],
    this.feedbackCorrect = '',
    this.feedbackWrong = const {},
    this.retryHint,
    this.targets = const [],
    this.passageA,
    this.passageB,
    this.beat,
    this.note,
    this.noteLabel,
    this.instruction,
    this.correctOrder = const [],
    this.template,
    this.correctPairs = const {},
    this.matchLeft = const [],
    this.matchRight = const [],
    this.matchRefs = const {},
    this.evidenceSpan,
    this.link,
  });

  /// Conectar como ponte de palavras (tocar uma palavra em cada trecho).
  bool get isWordBridge {
    if (link == null) return false;
    return _wordBridgeMemo[this] ??= _checkWordBridge();
  }

  static final _wordBridgeMemo = Expando<bool>('wordBridge');

  /// Só vale se cada palavra marcada aparece no seu trecho (com limite de
  /// palavra). Senão, as ideias de sempre.
  bool _checkWordBridge() {
    final l = link;
    final pa = passageA;
    final pb = passageB;
    if (l == null || pa == null || pb == null) return false;
    bool all(String text, List<QuestionOption> words) =>
        buildTapSpans(
          text.trim(),
          words,
        ).where((s) => s.optionId != null).length ==
        words.length;
    return all(pa.text, l.optionsA) && all(pb.text, l.optionsB);
  }

  /// Ponte com passo 2: depois de ligar, escolher o que a ponte mostra.
  bool get bridgeAsks =>
      isWordBridge &&
      link!.ask &&
      options.length >= 2 &&
      options.any((o) => o.id == correctAnswer);

  /// Resposta da ponte: "i:j" e, no passo 2, "/opção".
  static ({String link, String? option}) splitBridgeAnswer(String raw) {
    final i = raw.indexOf('/');
    if (i < 0) return (link: raw.trim(), option: null);
    return (
      link: raw.substring(0, i).trim(),
      option: raw.substring(i + 1).trim(),
    );
  }

  /// Tipo nas métricas de acerto: a ponte e os pares contam à parte do
  /// conectar de sempre.
  String get statType => isWordBridge
      ? 'link'
      : type == ExerciseType.match && matchLeft.isNotEmpty
      ? 'pairs'
      : type.wireId;

  /// Há campo textual/herói além da pergunta (texto-tarefa).
  bool get hasFieldHero {
    switch (type) {
      case ExerciseType.trueFalse:
        return (passageText ?? '').trim().isNotEmpty;
      case ExerciseType.complete:
        return (template ?? '').trim().isNotEmpty;
      case ExerciseType.tap:
        if (passageA != null || passageB != null) return true;
        return (palcoTemplate ?? '').contains('___') ||
            (passageText ?? '').trim().isNotEmpty;
      case ExerciseType.findInText:
        return (passageText ?? '').trim().isNotEmpty ||
            passageA != null ||
            passageB != null;
      case ExerciseType.connect:
        return passageA != null || passageB != null;
      case ExerciseType.choice:
      case ExerciseType.textSupported:
      case ExerciseType.bestInterpretation:
        return (passageText ?? '').trim().isNotEmpty;
      case ExerciseType.order:
        return (passageText ?? '').trim().isNotEmpty;
      case ExerciseType.match:
      case ExerciseType.insight:
      case ExerciseType.explain:
      case ExerciseType.classify:
      case ExerciseType.review:
        return false;
    }
  }

  /// Versículo com lacuna no palco (Complete e Toque com palavra).
  String? get palcoTemplate {
    if (type == ExerciseType.complete) {
      final t = (template ?? '').trim();
      return t.isNotEmpty ? t : null;
    }
    if (type != ExerciseType.tap || passageA != null || passageB != null) {
      return null;
    }
    final stored = (template ?? '').trim();
    if (stored.contains('___')) return stored;
    return _tapTemplateFromPassage();
  }

  /// Toque no manuscrito só quando NÃO há lacuna — a lacuna + botões já é o gesto.
  bool get prefersVerseTap {
    if (type != ExerciseType.tap && type != ExerciseType.findInText) {
      return false;
    }
    if (passageA != null || passageB != null) return false;
    if ((palcoTemplate ?? '').contains('___')) return false;
    final text = (passageText ?? '').trim();
    if (text.isEmpty) return false;
    // Só quando a certa vira alvo no trecho; senão os chips voltam.
    return optionsEmbeddedIn(text).any((o) => o.id == resolvedCorrectAnswer);
  }

  bool get usesCompletePalco =>
      type == ExerciseType.complete ||
      (type == ExerciseType.tap && (palcoTemplate ?? '').contains('___'));

  /// Continuar verifica a escolha. Insight só revela.
  bool get needsConfirm => type.isPlayable && !type.isRevealOnly;

  /// Verbo some quando o palco já ensina a tarefa.
  bool get showActVerb => switch (type) {
    ExerciseType.trueFalse ||
    ExerciseType.tap ||
    ExerciseType.findInText ||
    ExerciseType.complete ||
    ExerciseType.order ||
    ExerciseType.choice ||
    ExerciseType.textSupported ||
    ExerciseType.bestInterpretation ||
    ExerciseType.connect => false,
    _ => true,
  };

  /// Verso estável no palco (V/F, Escolher, Ordenar). Toque/Completar/Conectar já são o palco.
  String? stageWitness({String? fallback}) {
    switch (type) {
      case ExerciseType.tap:
      case ExerciseType.findInText:
      case ExerciseType.complete:
      case ExerciseType.connect:
      case ExerciseType.insight:
      case ExerciseType.explain:
      case ExerciseType.classify:
      case ExerciseType.review:
      case ExerciseType.match:
        return null;
      case ExerciseType.trueFalse:
      case ExerciseType.choice:
      case ExerciseType.textSupported:
      case ExerciseType.bestInterpretation:
      case ExerciseType.order:
        final own = (passageText ?? '').trim();
        if (own.isNotEmpty) return own;
        final board = (fallback ?? '').trim();
        return board.isEmpty ? null : board;
    }
  }

  /// Cue exibido no topo (nunca o beat pedagógico, nunca o verbo repetido).
  /// Ponte com nota de contexto (Observação): o segundo trecho não é
  /// Escritura, é um rótulo ("Contexto") com texto nosso.
  bool get bridgesContext {
    final b = passageB;
    if (passageA == null || b == null) return false;
    return !RegExp(r'\d+\s*:\s*\d+|\s\d+$').hasMatch(b.ref.trim());
  }

  String get displayCue {
    if (bridgesContext && passageA!.ref.trim().isNotEmpty) {
      return L10n.current.exerciseBridgeContextCue(passageA!.ref.trim());
    }
    final candidates = <String>[
      if ((cue ?? '').trim().isNotEmpty) (cue ?? '').trim(),
      if (prompt.trim().isNotEmpty) prompt.trim(),
    ];
    for (final c in candidates) {
      if (_isGenericTaskCue(c)) continue;
      var text = type == ExerciseType.trueFalse ? vfClaim(c) : c;
      if (type == ExerciseType.tap || type == ExerciseType.complete) {
        text = _stripQuotedCloze(text);
      }
      return text;
    }
    return switch (type) {
      ExerciseType.order => L10n.current.exerciseCueOrder,
      ExerciseType.match => L10n.current.exerciseCueMatch,
      _ => '',
    };
  }

  bool _isGenericTaskCue(String text) {
    if (type != ExerciseType.complete) return false;
    final t = text.trim().toLowerCase().replaceAll(RegExp(r'[.!?…]+$'), '');
    return t == 'complete' ||
        t == 'complete a lacuna' ||
        t.startsWith('complete a lacuna');
  }

  String? get correctOptionText {
    final id = resolvedCorrectAnswer;
    for (final o in effectiveOptions) {
      if (o.id == id) {
        final t = o.text.trim();
        if (t.isNotEmpty) return t;
      }
    }
    return null;
  }

  /// Resposta certa em texto — aparece quando o erro revela a resposta.
  String? get revealText {
    String? textOf(String id, List<QuestionOption> pool) {
      for (final o in pool) {
        if (o.id == id && o.text.trim().isNotEmpty) return o.text.trim();
      }
      return null;
    }

    if (isWordBridge) {
      final w = link!.wordsOf(link!.answer);
      if (w == null) return null;
      final pair = '${w.$1} — ${w.$2}';
      if (!bridgeAsks) return pair;
      final o = textOf(correctAnswer, options);
      return o == null ? pair : '$pair\n$o';
    }
    if (type == ExerciseType.order) {
      final ids = correctOrder.isNotEmpty
          ? correctOrder
          : correctAnswer.split(',').map((s) => s.trim()).toList();
      final parts = [for (final id in ids) ?textOf(id, effectiveOptions)];
      return parts.isEmpty ? null : parts.join(' → ');
    }
    if (type == ExerciseType.match && correctPairs.isNotEmpty) {
      final left = matchLeft.isNotEmpty ? matchLeft : effectiveOptions;
      final parts = [
        for (final e in correctPairs.entries)
          if (textOf(e.key, left) != null &&
              textOf(e.value, matchRight) != null)
            '${textOf(e.key, left)} — ${textOf(e.value, matchRight)}',
      ];
      return parts.isEmpty ? null : parts.join('\n');
    }
    return correctOptionText;
  }

  /// Texto do que a pessoa marcou — vai para o livro de erros.
  String? labelForAnswer(String answer) {
    final raw = answer.trim();
    if (raw.isEmpty) return null;

    String? textOf(String id, List<QuestionOption> pool) {
      for (final o in pool) {
        if (o.id == id && o.text.trim().isNotEmpty) return o.text.trim();
      }
      return null;
    }

    if (isWordBridge) {
      final parts = splitBridgeAnswer(raw);
      final w = link!.wordsOf(parts.link);
      if (w != null) {
        final pair = '${w.$1} — ${w.$2}';
        final o = parts.option == null ? null : textOf(parts.option!, options);
        return o == null ? pair : '$pair\n$o';
      }
    }
    if (type == ExerciseType.order) {
      final ids = raw
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty);
      final parts = [for (final id in ids) textOf(id, effectiveOptions) ?? id];
      return parts.isEmpty ? null : parts.join(' → ');
    }
    if (type == ExerciseType.match) {
      final left = matchLeft.isNotEmpty ? matchLeft : effectiveOptions;
      final parts = <String>[];
      for (final piece in raw.split(',')) {
        final kv = piece.split(':');
        if (kv.length != 2) continue;
        final a = textOf(kv[0].trim(), left);
        final b = textOf(kv[1].trim(), matchRight);
        if (a != null && b != null) parts.add('$a — $b');
      }
      if (parts.isNotEmpty) return parts.join('\n');
    }
    final direct = textOf(raw, effectiveOptions);
    if (direct != null) return direct;
    final want = _norm(raw);
    for (final o in effectiveOptions) {
      if (_norm(o.text) == want && o.text.trim().isNotEmpty) {
        return o.text.trim();
      }
    }
    return raw;
  }

  /// Verso no palco do complete: trecho com a lacuna no lugar da resposta.
  String? clozeStageText({String? fallbackPassage}) {
    if (!usesCompletePalco) return null;
    final tpl = (palcoTemplate ?? '').trim();
    if (tpl.isEmpty) return null;
    final own = (passageText ?? '').trim();
    final passage = own.isNotEmpty ? own : (fallbackPassage ?? '').trim();
    return spliceClozeIntoPassage(tpl, passage, correctOptionText);
  }

  String get instructionVerb => switch (type) {
    ExerciseType.trueFalse => L10n.current.exerciseVerbJudge,
    ExerciseType.tap || ExerciseType.findInText =>
      (passageA != null && passageB != null)
          ? L10n.current.exerciseTypeConnect
          : L10n.current.exerciseTypeTap,
    ExerciseType.order => L10n.current.exerciseTypeOrder,
    ExerciseType.complete => L10n.current.exerciseTypeComplete,
    ExerciseType.connect ||
    ExerciseType.match => L10n.current.exerciseTypeConnect,
    ExerciseType.choice ||
    ExerciseType.textSupported ||
    ExerciseType.bestInterpretation => L10n.current.exerciseTypeChoice,
    _ => L10n.current.exerciseVerbAnswer,
  };

  /// Título do ato — o objeto da ação, não só o verbo.
  String get instructionTitle => switch (type) {
    ExerciseType.trueFalse => L10n.current.exerciseTitleTrueFalse,
    ExerciseType.tap || ExerciseType.findInText =>
      (passageA != null && passageB != null)
          ? L10n.current.exerciseTitleConnect
          : L10n.current.exerciseTitleTap,
    ExerciseType.order => L10n.current.exerciseTitleOrder,
    ExerciseType.complete => L10n.current.exerciseTitleComplete,
    ExerciseType.connect ||
    ExerciseType.match => L10n.current.exerciseTitleConnect,
    ExerciseType.choice ||
    ExerciseType.textSupported ||
    ExerciseType.bestInterpretation => L10n.current.exerciseTitleChoose,
    _ => L10n.current.exerciseVerbAnswer,
  };

  /// Rótulo pequeno acima do enunciado no topo.
  String get taskPromptLabel => switch (type) {
    ExerciseType.trueFalse => L10n.current.exerciseLabelClaim,
    ExerciseType.order => L10n.current.exerciseLabelSequence,
    ExerciseType.tap ||
    ExerciseType.findInText ||
    ExerciseType.complete => L10n.current.exerciseLabelWord,
    ExerciseType.connect => L10n.current.exerciseLabelBridge,
    ExerciseType.match => L10n.current.exerciseLabelPairs,
    _ => L10n.current.exerciseLabelQuestion,
  };

  /// Há enunciado para o topo — o palco fica só com o texto.
  bool get showsStagePrompt => displayCue.trim().isNotEmpty;

  /// Opções cujo texto aparece no trecho (toque no versículo).
  List<QuestionOption> optionsEmbeddedIn(String passage) {
    final ids = buildTapSpans(
      passage,
      effectiveOptions,
    ).map((s) => s.optionId).whereType<String>().toSet();
    return effectiveOptions.where((o) => ids.contains(o.id)).toList()
      ..sort((a, b) => b.text.length.compareTo(a.text.length));
  }

  /// Dica em texto (banco V3): aponta onde olhar sem dizer a resposta.
  /// Mora no verso do balão da pergunta; toque vira em vez de apagar opção.
  String? get textHint {
    final t = (retryHint ?? '').trim();
    return t.isEmpty ? null : t;
  }

  bool get supportsHint =>
      !type.isRevealOnly &&
      (textHint != null ||
          type == ExerciseType.choice ||
          type == ExerciseType.textSupported ||
          type == ExerciseType.connect ||
          type == ExerciseType.tap ||
          type == ExerciseType.findInText ||
          type == ExerciseType.complete);

  /// Conteúdo suficiente para entrar no player (prompt vazio ok se há campo).
  bool get hasPlayableContent {
    if (!type.isPlayable) return false;
    if (type == ExerciseType.insight) return true;
    if (type == ExerciseType.complete) {
      return (template ?? '').trim().isNotEmpty || prompt.trim().isNotEmpty;
    }
    if (type == ExerciseType.trueFalse) return prompt.trim().isNotEmpty;
    if (type == ExerciseType.order || type == ExerciseType.match) {
      return effectiveOptions.isNotEmpty;
    }
    return prompt.trim().isNotEmpty ||
        (cue ?? '').trim().isNotEmpty ||
        (passageText ?? '').trim().isNotEmpty ||
        passageA != null ||
        passageB != null;
  }

  factory Exercise.fromJson(Map<String, dynamic> json) {
    var type = ExerciseType.fromId(json['type'] as String?);
    final feedback = json['feedback'];
    String feedbackCorrect = (json['feedbackCorrect'] as String?) ?? '';
    Map<String, String> feedbackWrong = {};
    String? retryHint = json['retryHint'] as String?;

    if (feedback is Map) {
      feedbackCorrect = (feedback['correct'] as String?) ?? feedbackCorrect;
      final wrong = feedback['wrong'];
      if (wrong is Map) {
        feedbackWrong = wrong.map(
          (k, v) => MapEntry(k.toString(), v?.toString() ?? ''),
        );
      } else if (wrong is String) {
        feedbackWrong = {'default': wrong};
      }
      retryHint ??= feedback['retryHint'] as String?;
    } else if (json['feedbackWrong'] is Map) {
      feedbackWrong = (json['feedbackWrong'] as Map).map(
        (k, v) => MapEntry(k.toString(), v?.toString() ?? ''),
      );
    }

    List<QuestionOption> parseOptions(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map(
            (e) => QuestionOption(
              id: (e['id'] ?? '').toString(),
              text: (e['text'] ?? '').toString(),
            ),
          )
          .where((o) => o.id.isNotEmpty)
          .toList();
    }

    var options = parseOptions(json['options'] ?? json['items']);
    if (type == ExerciseType.trueFalse && options.isEmpty) {
      options = [
        QuestionOption(id: 'true', text: QuestionOverlay.instance.trueLabel),
        QuestionOption(id: 'false', text: QuestionOverlay.instance.falseLabel),
      ];
    }

    final correctRaw = json['correctAnswer'] ?? json['correctOptionId'];
    var correctAnswer = correctRaw?.toString() ?? '';
    if (type == ExerciseType.trueFalse) {
      final lower = correctAnswer.toLowerCase();
      if (lower == 'true' || lower == 'verdadeiro' || lower == 'v') {
        correctAnswer = 'true';
      } else if (lower == 'false' || lower == 'falso' || lower == 'f') {
        correctAnswer = 'false';
      }
    }

    final targets = <String>[];
    final rawTargets = json['targets'];
    if (rawTargets is List) {
      for (final t in rawTargets) {
        if (t != null && t.toString().trim().isNotEmpty) {
          targets.add(t.toString().trim());
        }
      }
    }

    final correctOrder = <String>[];
    final rawOrder = json['correctOrder'];
    if (rawOrder is List) {
      for (final o in rawOrder) {
        if (o != null) correctOrder.add(o.toString());
      }
    } else if (correctAnswer.contains(',') && type == ExerciseType.order) {
      correctOrder.addAll(
        correctAnswer
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty),
      );
    }

    final correctPairs = <String, String>{};
    final rawPairs = json['correctPairs'];
    if (rawPairs is Map) {
      rawPairs.forEach((k, v) {
        if (v != null) correctPairs[k.toString()] = v.toString();
      });
    }

    var matchLeft = parseOptions(json['matchLeft'] ?? json['left']);
    var matchRight = parseOptions(json['matchRight'] ?? json['right']);
    // Pares da Travessia: no banco o tipo segue `connect` (o app antigo
    // mostra as ideias); aqui viram o gesto de ligar pares.
    final pairSet = correctPairs.isEmpty && type == ExerciseType.connect
        ? parseLinkPairs(json['pairs'])
        : null;
    if (pairSet != null) {
      matchLeft = pairSet.left;
      matchRight = pairSet.right;
      correctPairs.addAll(pairSet.correct);
      type = ExerciseType.match;
    }

    Map<String, dynamic>? asMap(dynamic v) =>
        v is Map ? Map<String, dynamic>.from(v) : null;

    return Exercise(
      id: (json['id'] as String?) ?? '',
      type: type,
      skill: (json['skill'] as String?) ?? 'observe',
      prompt:
          (json['prompt'] as String?) ?? (json['question'] as String?) ?? '',
      cue: json['cue'] as String?,
      reference: json['reference'] as String? ?? json['verseRef'] as String?,
      passageText: json['passageText'] as String?,
      options: options,
      correctAnswer: correctAnswer,
      feedbackCorrect: feedbackCorrect,
      feedbackWrong: feedbackWrong,
      retryHint: retryHint,
      targets: targets,
      passageA: asMap(json['passageA']) != null
          ? ExercisePassage.fromJson(asMap(json['passageA'])!)
          : null,
      passageB: asMap(json['passageB']) != null
          ? ExercisePassage.fromJson(asMap(json['passageB'])!)
          : null,
      beat: json['beat'] as String? ?? json['function'] as String?,
      note: json['note'] as String? ?? json['contextNote'] as String?,
      noteLabel: json['noteLabel'] as String?,
      instruction: json['instruction'] as String? ?? json['howTo'] as String?,
      correctOrder: correctOrder,
      template: json['template'] as String?,
      correctPairs: correctPairs,
      matchLeft: matchLeft,
      matchRight: matchRight,
      matchRefs: pairSet?.refs ?? const {},
      evidenceSpan: json['evidenceSpan'] as String?,
      link: type == ExerciseType.connect
          ? WordLink.fromJson(json['link'])
          : null,
    );
  }

  List<QuestionOption> get effectiveOptions {
    if (options.isNotEmpty) return options;
    if ((type == ExerciseType.findInText || type == ExerciseType.tap) &&
        targets.isNotEmpty) {
      final distractors = _clauseCandidates(passageText ?? '')
          .where((c) => !targets.any((t) => _norm(t) == _norm(c)))
          .take(2)
          .toList();
      final all = <String>[targets.first, ...distractors];
      return [
        for (var i = 0; i < all.length; i++)
          QuestionOption(id: 't$i', text: all[i]),
      ];
    }
    return options;
  }

  String get resolvedCorrectAnswer {
    if (isWordBridge) {
      return bridgeAsks ? '${link!.answer}/$correctAnswer' : link!.answer;
    }
    if ((type == ExerciseType.findInText || type == ExerciseType.tap) &&
        options.isEmpty &&
        targets.isNotEmpty) {
      return 't0';
    }
    if (type == ExerciseType.order && correctOrder.isNotEmpty) {
      return correctOrder.join(',');
    }
    return correctAnswer;
  }

  bool checkAnswer(String answer) {
    if (type.isRevealOnly) return true;
    final raw = answer.trim();
    if (raw.isEmpty) return false;
    if (isWordBridge) return raw == resolvedCorrectAnswer;
    if (type == ExerciseType.order) {
      final got = raw
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty);
      final want = correctOrder.isNotEmpty
          ? correctOrder
          : correctAnswer.split(',').map((s) => s.trim()).toList();
      if (got.length != want.length) return false;
      final g = got.toList();
      for (var i = 0; i < want.length; i++) {
        if (g[i] != want[i]) return false;
      }
      return true;
    }
    if (type == ExerciseType.match && correctPairs.isNotEmpty) {
      // answer "a:x,b:y"
      final parts = raw.split(',');
      final got = <String, String>{};
      for (final p in parts) {
        final kv = p.split(':');
        if (kv.length == 2) got[kv[0].trim()] = kv[1].trim();
      }
      if (got.length != correctPairs.length) return false;
      for (final e in correctPairs.entries) {
        if (got[e.key] != e.value) return false;
      }
      return true;
    }
    final wantId = resolvedCorrectAnswer.trim();
    if (raw == wantId) return true;
    if (_norm(raw) == _norm(wantId)) return true;
    for (final o in effectiveOptions) {
      if (o.id == wantId && _norm(o.text) == _norm(raw)) return true;
    }
    return false;
  }

  /// Id da opção quando a resposta veio como texto do chip.
  String canonicalizeAnswer(String answer) {
    final raw = answer.trim();
    if (raw.isEmpty) return raw;
    for (final o in effectiveOptions) {
      if (o.id == raw) return o.id;
    }
    final want = _norm(raw);
    for (final o in effectiveOptions) {
      if (_norm(o.text) == want) return o.id;
    }
    return raw;
  }

  String feedbackFor(String selectedId, {required bool correct}) {
    if (type.isRevealOnly) {
      return prompt.trim().isEmpty ? L10n.current.feedbackFollow : '';
    }
    if (isWordBridge && !correct) {
      // Erro na ponte: pelo passo 2 (opção) ou pela ligação ("link").
      final opt = splitBridgeAnswer(selectedId).option;
      final key = opt ?? 'link';
      final specific = feedbackWrong[key] ?? feedbackWrong['default'];
      if (specific != null && specific.trim().isNotEmpty) {
        return specific.trim();
      }
    }
    if (correct) {
      return feedbackCorrect.trim().isEmpty
          ? L10n.current.feedbackCheer1
          : feedbackCorrect.trim();
    }
    final specific = feedbackWrong[selectedId] ?? feedbackWrong['default'];
    if (specific != null && specific.trim().isNotEmpty) {
      return specific.trim();
    }
    if (retryHint != null && retryHint!.trim().isNotEmpty) {
      return retryHint!.trim();
    }
    return L10n.current.feedbackTryAgain;
  }

  static String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  static List<String> _clauseCandidates(String passage) {
    if (passage.trim().isEmpty) return const [];
    return passage
        .split(RegExp(r'[;.…]+'))
        .map((s) => s.trim())
        .where((s) => s.length >= 12)
        .toList();
  }

  String? _tapTemplateFromPassage() {
    final passage = (passageText ?? '').trim();
    if (passage.isEmpty) return null;
    final correct = effectiveOptions
        .where((o) => o.id == resolvedCorrectAnswer)
        .map((o) => o.text.trim())
        .firstWhere((t) => t.isNotEmpty, orElse: () => '');
    if (correct.isEmpty) return null;
    final lower = passage.toLowerCase();
    final needle = correct.toLowerCase();
    var from = 0;
    while (true) {
      final i = lower.indexOf(needle, from);
      if (i < 0) return null;
      final end = i + needle.length;
      final bounded =
          !_isLetterAt(passage, i - 1) && !_isLetterAt(passage, end);
      if (bounded) {
        return '${passage.substring(0, i)}___${passage.substring(end)}';
      }
      from = i + 1;
    }
  }
}

/// Encaixa o template `___` no versículo completo, como no bônus.
String spliceClozeIntoPassage(String template, String passage, String? answer) {
  final tpl = template.trim();
  if (tpl.isEmpty) return passage.trim();
  final verse = passage.trim();
  if (verse.isEmpty) return tpl;
  if (verse.contains('___')) return verse;

  final blank = RegExp(r'_{3,}');
  final ans = (answer ?? '').trim();
  if (ans.isNotEmpty) {
    final filled = tpl.replaceAll(blank, ans);
    final lower = verse.toLowerCase();
    final needle = filled.toLowerCase();
    final i = lower.indexOf(needle);
    if (i >= 0) {
      return '${verse.substring(0, i)}$tpl${verse.substring(i + filled.length)}';
    }
  }
  return tpl;
}

String _stripQuotedCloze(String text) {
  var t = text.trim();
  final before = t;
  t = t.replaceAll(
    RegExp(
      r'\s+em\s+[“"\u201c][^”"\u201d]*___[^”"\u201d]*[”"\u201d]\s*[?.!]?$',
      caseSensitive: false,
    ),
    '',
  );
  t = t.replaceAll(
    RegExp(
      r'\s*:\s*[“"\u201c][^”"\u201d]*___[^”"\u201d]*[”"\u201d]\s*[?.!]?$',
      caseSensitive: false,
    ),
    '',
  );
  if (t == before) return text.trim();
  t = t.replaceAll(RegExp(r'[?.!…]+$'), '').trim();
  return t.isEmpty ? text.trim() : t;
}

/// Trecho do versículo: texto corrido ou alvo tocável (`optionId`).
class TapSpan {
  final String text;
  final String? optionId;
  const TapSpan(this.text, [this.optionId]);
}

final _letter = RegExp(r'\p{L}', unicode: true);

bool _isLetterAt(String text, int i) {
  if (i < 0 || i >= text.length) return false;
  return _letter.hasMatch(text[i]);
}

/// Casa opções no trecho por frase inteira, sem cortar no meio da palavra.
/// Só a primeira ocorrência de cada opção vira alvo — palavra repetida
/// ("sobre … sobre") não acende duas marcas com um toque.
List<TapSpan> buildTapSpans(String passage, List<QuestionOption> options) {
  if (passage.isEmpty) return const [];
  final sorted = List<QuestionOption>.from(
    options.where((o) => o.text.trim().isNotEmpty),
  )..sort((a, b) => b.text.length.compareTo(a.text.length));

  final lower = passage.toLowerCase();
  final hits = <({int start, int end, String id})>[];
  for (final o in sorted) {
    final needle = o.text.trim().toLowerCase();
    if (needle.isEmpty) continue;
    var from = 0;
    while (true) {
      final i = lower.indexOf(needle, from);
      if (i < 0) break;
      final end = i + needle.length;
      final bounded =
          !_isLetterAt(passage, i - 1) && !_isLetterAt(passage, end);
      final overlaps = hits.any((h) => i < h.end && end > h.start);
      if (bounded && !overlaps) {
        hits.add((start: i, end: end, id: o.id));
        break;
      }
      from = i + 1;
    }
  }
  hits.sort((a, b) => a.start.compareTo(b.start));

  final spans = <TapSpan>[];
  var cursor = 0;
  for (final h in hits) {
    if (h.start > cursor) {
      spans.add(TapSpan(passage.substring(cursor, h.start)));
    }
    spans.add(TapSpan(passage.substring(h.start, h.end), h.id));
    cursor = h.end;
  }
  if (cursor < passage.length) {
    spans.add(TapSpan(passage.substring(cursor)));
  }
  return spans;
}
