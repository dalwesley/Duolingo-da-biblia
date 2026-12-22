import '../l10n/content_overlay.dart';
import 'exercise.dart';
import 'trail_catalog.dart';

export 'exercise.dart';

class QuestionOption {
  final String id;
  final String text;

  const QuestionOption({required this.id, required this.text});

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    return QuestionOption(
      id: json['id'] as String,
      text: json['text'] as String,
    );
  }
}

class Question {
  final String question;
  final List<QuestionOption> options;
  final String correctOptionId;
  final String feedbackCorrect;
  final Map<String, String> feedbackWrong;
  final String? verseRef;

  const Question({
    required this.question,
    required this.options,
    required this.correctOptionId,
    required this.feedbackCorrect,
    required this.feedbackWrong,
    this.verseRef,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      question: json['question'] as String,
      options: (json['options'] as List)
          .map((e) => QuestionOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      correctOptionId: json['correctOptionId'] as String,
      feedbackCorrect: json['feedbackCorrect'] as String,
      feedbackWrong: (json['feedbackWrong'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, v as String),
      ),
      verseRef: json['verseRef'] as String?,
    );
  }
}

class Mission {
  final String slug;
  final String title;
  final String subtitle;
  final String intro;
  final String type;
  final List<Question> questions;

  /// Learning Engine v2 — preservado no modelo para admin/legado;
  /// o runtime monta a sessão só pelo banco (`SessionComposer`).
  final List<Exercise> exercises;
  final String? objective;
  final String? centralInsight;

  /// Entrada bíblica (≤ ~5 s): verso + nota de contexto/curiosidade + fio de conexão.
  final String? hookRef;
  final String? hookVerse;
  final String? hookNote;
  final String? hookThread;

  /// Pergunta aberta que esta missão responde — plantada ontem, aberta no Eco.
  /// Escrita à mão; sem este campo a celebração fica no gancho clássico.
  final String? echoQuestion;

  /// Banco de atos — se vazio, usa [slug] / a trilha da sessão.
  final String? bankSection;
  final String? bankTrailSlug;

  const Mission({
    required this.slug,
    required this.title,
    this.subtitle = '',
    required this.intro,
    required this.type,
    required this.questions,
    this.exercises = const [],
    this.objective,
    this.centralInsight,
    this.hookRef,
    this.hookVerse,
    this.hookNote,
    this.hookThread,
    this.echoQuestion,
    this.bankSection,
    this.bankTrailSlug,
  });

  String get resolvedBankSection =>
      (bankSection ?? '').trim().isNotEmpty ? bankSection!.trim() : slug;

  bool get isBoss => type == 'boss';

  /// Título localizado (overlay EN/ES) com fallback ao campo PT do currículo.
  String get localizedTitle =>
      ContentOverlay.instance.missionField(slug, 'title') ?? title;

  String get localizedIntro =>
      ContentOverlay.instance.missionField(slug, 'intro') ?? intro;

  String? get localizedObjective =>
      ContentOverlay.instance.missionField(slug, 'objective') ?? objective;

  String? get localizedCentralInsight =>
      ContentOverlay.instance.missionField(slug, 'centralInsight') ??
      centralInsight;

  String? get localizedHookNote =>
      ContentOverlay.instance.missionField(slug, 'hookNote') ?? hookNote;

  String? get localizedEchoQuestion =>
      ContentOverlay.instance.missionField(slug, 'echoQuestion') ??
      echoQuestion;

  factory Mission.fromJson(Map<String, dynamic> json) {
    final entrance = json['entrance'];
    Map<String, dynamic>? entranceMap;
    if (entrance is Map) {
      entranceMap = Map<String, dynamic>.from(entrance);
    }

    return Mission(
      slug: json['slug'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      intro: json['intro'] as String? ?? '',
      type: json['type'] as String? ?? 'lesson',
      questions: (json['questions'] as List? ?? [])
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList(),
      exercises: (json['exercises'] as List? ?? [])
          .whereType<Map>()
          .map((e) => Exercise.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      objective: json['objective'] as String?,
      centralInsight: json['centralInsight'] as String?,
      hookRef: json['hookRef'] as String? ?? entranceMap?['ref'] as String?,
      hookVerse:
          json['hookVerse'] as String? ?? entranceMap?['verse'] as String?,
      hookNote: json['hookNote'] as String? ?? entranceMap?['note'] as String?,
      hookThread:
          json['hookThread'] as String? ?? entranceMap?['thread'] as String?,
      echoQuestion: _optionalTrim(json['echoQuestion'] as String?),
      bankSection: json['bankSection'] as String?,
      bankTrailSlug: json['bankTrailSlug'] as String?,
    );
  }

  static String? _optionalTrim(String? raw) {
    final t = (raw ?? '').trim();
    return t.isEmpty ? null : t;
  }
}

class TrailModule {
  final String title;
  final String icon;

  /// Chave do banco de perguntas (ex.: `abraao`, `opressao`).
  final String? section;
  final List<Mission> missions;

  /// Índice do módulo na trilha — usado pelo overlay (`slug:index`).
  final int index;

  /// Slug da trilha pai — preenchido em [Trail.fromJson].
  final String trailSlug;

  const TrailModule({
    required this.title,
    required this.icon,
    this.section,
    required this.missions,
    this.index = 0,
    this.trailSlug = '',
  });

  String get localizedTitle =>
      ContentOverlay.instance.moduleTitle(trailSlug, index) ?? title;

  factory TrailModule.fromJson(
    Map<String, dynamic> json, {
    int index = 0,
    String trailSlug = '',
  }) {
    return TrailModule(
      title: json['title'] as String,
      icon: json['icon'] as String,
      section: json['section'] as String? ?? json['sectionId'] as String?,
      missions: (json['missions'] as List? ?? [])
          .map((e) => Mission.fromJson(e as Map<String, dynamic>))
          .toList(),
      index: index,
      trailSlug: trailSlug,
    );
  }
}

class Trail {
  final String slug;
  final String title;
  final String description;
  final String icon;
  final int order;
  final String? unlockAfter;
  final bool comingSoon;
  final String color;
  final String realmId;
  final String categoryId;

  /// Coleção à parte da área (`panorama`): a trilha mora nela, não em AT/NT.
  final String? collectionId;
  final List<TrailModule> modules;

  /// Quando a trilha foi ao ar como novidade (`announceAt` no Firestore,
  /// gravado pelo publish e pelo painel). O app abre a folha "Trilha nova"
  /// a partir disso, sem depender de versão. Sem data, não é anunciada.
  final DateTime? announceAt;

  const Trail({
    required this.slug,
    required this.title,
    required this.description,
    required this.icon,
    required this.order,
    this.unlockAfter,
    required this.comingSoon,
    required this.color,
    this.realmId = 'antigo-testamento',
    this.categoryId = 'pentateuco',
    this.collectionId,
    required this.modules,
    this.announceAt,
  });

  List<String> get missionSlugs =>
      modules.expand((m) => m.missions.map((mission) => mission.slug)).toList();

  String get localizedTitle =>
      ContentOverlay.instance.trailField(slug, 'title') ?? title;

  /// Título sem o "· capítulo a capítulo" das trilhas `<livro>-cap`. O sufixo
  /// mora no dado para separar "Gênesis" de "Gênesis 1–11" em listas mistas;
  /// onde só há livros (caminho do AT/NT, grupos da Bíblia), basta o nome.
  String get shortTitle {
    final t = localizedTitle;
    if (!slug.endsWith('-cap')) return t;
    final cut = t.indexOf(' · ');
    return cut > 0 ? t.substring(0, cut) : t;
  }

  /// Card da aba Trilhas onde esta trilha mora.
  TrailJourney get journey => TrailJourney.forTrail(
    realmId: realmId,
    categoryId: categoryId,
    collectionId: collectionId,
  );

  String get localizedDescription =>
      ContentOverlay.instance.trailField(slug, 'description') ?? description;

  factory Trail.fromJson(Map<String, dynamic> json) {
    final slug = json['slug'] as String;
    final mods = json['modules'] as List? ?? [];
    return Trail(
      slug: slug,
      title: json['title'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      order: json['order'] as int? ?? 0,
      unlockAfter: json['unlockAfter'] as String?,
      comingSoon: json['comingSoon'] as bool? ?? false,
      color: json['color'] as String? ?? '#1B3A5C',
      realmId: json['realm'] as String? ?? 'antigo-testamento',
      categoryId: json['category'] as String? ?? 'pentateuco',
      collectionId: (json['collection'] as String?)?.trim().isEmpty ?? true
          ? null
          : (json['collection'] as String).trim(),
      modules: [
        for (var i = 0; i < mods.length; i++)
          TrailModule.fromJson(
            Map<String, dynamic>.from(mods[i] as Map),
            index: i,
            trailSlug: slug,
          ),
      ],
      announceAt: parseAnnounceAt(json['announceAt']),
    );
  }

  /// `announceAt` vem como texto ISO (publish, painel, cache) ou ms.
  static DateTime? parseAnnounceAt(Object? raw) => switch (raw) {
    final String s when s.trim().isNotEmpty => DateTime.tryParse(s.trim()),
    final int ms when ms > 0 => DateTime.fromMillisecondsSinceEpoch(ms),
    _ => null,
  };
}
