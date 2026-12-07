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
        return ExerciseType.connect;
      case 'text_supported':
      case 'textsupported':
        return ExerciseType.textSupported;
      case 'order':
        return ExerciseType.order;
      case 'match':
      case 'pair':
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

  /// Trecho literal do palco que prova a resposta — acende no feedback.
  final String? evidenceSpan;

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
    this.evidenceSpan,
  });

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
    final type = ExerciseType.fromId(json['type'] as String?);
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
      matchLeft: parseOptions(json['matchLeft'] ?? json['left']),
      matchRight: parseOptions(json['matchRight'] ?? json['right']),
      evidenceSpan: json['evidenceSpan'] as String?,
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
