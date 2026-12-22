import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/portrait_style.dart';
import 'league_service.dart';

/// Tipos de prêmio do fechamento do mês (functions/month_close.js).
enum MonthAwardType { podium, constante, guardiao, companheiro, desafiante }

MonthAwardType? _awardTypeOf(Object? raw) {
  for (final t in MonthAwardType.values) {
    if (t.name == raw) return t;
  }
  return null;
}

/// Uma pessoa premiada no fechamento (nome congelado no dia do fechamento;
/// conta apagada vira `uid` nulo).
class MonthWinner {
  final String? uid;
  final String? name;

  /// Rosto como estava no fechamento: foto do perfil e estilo de retrato.
  final String? photo;
  final PortraitStyle portrait;

  /// Pódio: lugar (1–3) e passos.
  final int place;
  final int steps;

  /// Guardião: livro mais lido (abreviação) e se a Bíblia está escondida
  /// no perfil (aí o app não mostra número nem livro).
  final String? book;
  final bool hidden;

  const MonthWinner({
    this.uid,
    this.name,
    this.photo,
    this.portrait = PortraitStyle.photo,
    this.place = 0,
    this.steps = 0,
    this.book,
    this.hidden = false,
  });

  factory MonthWinner.fromMap(Object? raw) {
    final m = raw is Map ? raw : const {};
    return MonthWinner(
      uid: m['uid'] as String?,
      name: (m['name'] as String?)?.trim(),
      photo: switch (m['photo']) {
        final String url when url.trim().isNotEmpty => url.trim(),
        _ => null,
      },
      portrait: PortraitStyleX.fromStorage(m['portrait'] as String?),
      place: (m['place'] as num?)?.toInt() ?? 0,
      steps: (m['steps'] as num?)?.toInt() ?? 0,
      book: m['book'] as String?,
      hidden: m['hidden'] == true,
    );
  }
}

/// Um título do mês: o número que deu o título e quem levou (empate: todos).
class MonthTitle {
  final MonthAwardType type;
  final int value;
  final List<MonthWinner> winners;

  /// Companheiro: duplas (cada uma com as duas pessoas).
  final List<List<MonthWinner>> pairs;

  const MonthTitle({
    required this.type,
    required this.value,
    this.winners = const [],
    this.pairs = const [],
  });

  bool has(String uid) =>
      winners.any((w) => w.uid == uid) ||
      pairs.any((p) => p.any((w) => w.uid == uid));

  static List<dynamic>? _pairList(Object? p) {
    if (p is List) return p;
    if (p is Map && p['members'] is List) return p['members'] as List;
    return null;
  }

  static MonthTitle? fromMap(MonthAwardType type, Object? raw) {
    if (raw is! Map) return null;
    final winners = [
      for (final w in (raw['winners'] as List?) ?? const [])
        MonthWinner.fromMap(w),
    ];
    final pairs = [
      for (final p in (raw['pairs'] as List?) ?? const [])
        // Cada dupla é {members: [...]} (o Firestore não grava lista dentro
        // de lista); lista solta fica aceita por segurança.
        if (_pairList(p) case final members?)
          [for (final w in members) MonthWinner.fromMap(w)],
    ];
    if (winners.isEmpty && pairs.isEmpty) return null;
    return MonthTitle(
      type: type,
      value: (raw['value'] as num?)?.toInt() ?? 0,
      winners: winners,
      pairs: pairs,
    );
  }
}

/// O caminho da Caravana no mês: cenas por dia, meta e o dia em que ela
/// foi batida. Fechamentos antigos (sem `journey`) vêm vazios.
class MonthJourney {
  final int scenes;

  /// Cenas de cada dia; índice 0 = dia 1.
  final List<int> daily;
  final int goal;

  /// Dia do mês em que a soma chegou à meta; `null` se não chegou.
  final int? goalDay;

  const MonthJourney({
    this.scenes = 0,
    this.daily = const [],
    this.goal = 0,
    this.goalDay,
  });

  static const empty = MonthJourney();

  bool get isEmpty => scenes == 0 && daily.isEmpty;
  bool get goalMet => goalDay != null;

  factory MonthJourney.fromMap(Object? raw) {
    if (raw is! Map) return empty;
    return MonthJourney(
      scenes: (raw['scenes'] as num?)?.toInt() ?? 0,
      daily: [
        for (final n in (raw['daily'] as List?) ?? const [])
          n is num ? n.toInt() : 0,
      ],
      goal: (raw['goal'] as num?)?.toInt() ?? 0,
      goalDay: (raw['goalDay'] as num?)?.toInt(),
    );
  }
}

/// Fechamento de um mês da Caravana (`caravanMonths/{YYYY-MM}`).
class MonthClose {
  final String month;
  final int walkers;

  /// Pódio por chave: `all` (até 12/2026) ou o modo (semente, caminhada,
  /// profundezas). Modo sem ninguém vem vazio.
  final Map<String, List<MonthWinner>> podium;
  final Map<MonthAwardType, MonthTitle> titles;
  final MonthJourney journey;

  const MonthClose({
    required this.month,
    required this.walkers,
    required this.podium,
    required this.titles,
    this.journey = MonthJourney.empty,
  });

  factory MonthClose.fromMap(String month, Map<String, dynamic> data) {
    final podium = <String, List<MonthWinner>>{};
    final rawPodium = data['podium'];
    if (rawPodium is Map) {
      for (final e in rawPodium.entries) {
        podium[e.key.toString()] = [
          for (final w in (e.value as List?) ?? const [])
            MonthWinner.fromMap(w),
        ];
      }
    }
    final titles = <MonthAwardType, MonthTitle>{};
    final rawTitles = data['titles'];
    if (rawTitles is Map) {
      for (final e in rawTitles.entries) {
        final type = _awardTypeOf(e.key);
        if (type == null) continue;
        final t = MonthTitle.fromMap(type, e.value);
        if (t != null) titles[type] = t;
      }
    }
    return MonthClose(
      month: month,
      walkers: (data['walkers'] as num?)?.toInt() ?? 0,
      podium: podium,
      titles: titles,
      journey: MonthJourney.fromMap(data['journey']),
    );
  }

  /// Os pódios que têm alguém, na ordem dos modos.
  List<MapEntry<String, List<MonthWinner>>> get podiums => [
    for (final key in const ['all', 'semente', 'caminhada', 'profundezas'])
      if ((podium[key] ?? const []).isNotEmpty) MapEntry(key, podium[key]!),
  ];

  bool get isEmpty => podiums.isEmpty && titles.isEmpty;

  /// Lugar de [uid] em algum pódio (0 = fora).
  int placeOf(String uid) {
    for (final list in podium.values) {
      for (final w in list) {
        if (w.uid == uid) return w.place;
      }
    }
    return 0;
  }

  /// Títulos que [uid] levou.
  List<MonthTitle> titlesOf(String uid) => [
    for (final t in titles.values)
      if (t.has(uid)) t,
  ];
}

/// Um prêmio guardado no perfil (`caravanTitles/{uid}.titles[]`).
class MonthAward {
  final String month;
  final MonthAwardType type;
  final int value;
  final int place;
  final String? mode;
  final String? book;
  final bool hidden;

  const MonthAward({
    required this.month,
    required this.type,
    required this.value,
    this.place = 0,
    this.mode,
    this.book,
    this.hidden = false,
  });

  static MonthAward? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final type = _awardTypeOf(raw['t']);
    final month = raw['m'];
    if (type == null || month is! String) return null;
    return MonthAward(
      month: month,
      type: type,
      value: (raw['v'] as num?)?.toInt() ?? 0,
      place: (raw['place'] as num?)?.toInt() ?? 0,
      mode: raw['mode'] as String?,
      book: raw['book'] as String?,
      hidden: raw['hidden'] == true,
    );
  }
}

/// Lê o fechamento do mês e os títulos do perfil. O servidor grava uma vez
/// (dia 2, 00:05 de Brasília); aqui só leitura, com cache da sessão.
class MonthCloseService {
  MonthCloseService._();
  static final instance = MonthCloseService._();

  /// O resumo do mês aparece até este dia do mês seguinte.
  static const showUntilDay = 15;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  final _closes = <String, MonthClose?>{};
  final _titles = <String, List<MonthAward>>{};

  /// Mês cujo resumo cabe mostrar hoje (o anterior, até o dia
  /// [showUntilDay]); null fora da janela.
  static String? monthToShow([DateTime? now]) {
    final d = now ?? DateTime.now();
    if (d.day < 2 || d.day > showUntilDay) return null;
    return LeagueService.previousMonthKey(LeagueService.monthKey(d));
  }

  /// Fechamento de [month]; null se ainda não fechou (ou sem rede).
  Future<MonthClose?> fetch(String month) async {
    if (_closes.containsKey(month) && _closes[month] != null) {
      return _closes[month];
    }
    try {
      final snap = await _db.doc('caravanMonths/$month').get();
      final data = snap.data();
      final close = data == null ? null : MonthClose.fromMap(month, data);
      _closes[month] = close;
      return close;
    } catch (e) {
      debugPrint('Fechamento da Caravana ($month) falhou: $e');
      return null;
    }
  }

  /// Cenas e dias de [uid] na Caravana de [month] (contados pelo
  /// servidor); null sem rede ou sem a pessoa no mês.
  Future<({int scenes, int days})?> myMonth(String month, String uid) async {
    if (uid.isEmpty) return null;
    try {
      final snap = await _db.doc('caravanScenes/$month/walkers/$uid').get();
      final data = snap.data();
      if (data == null) return null;
      return (
        scenes: (data['scenes'] as num?)?.toInt() ?? 0,
        days: (data['days'] as num?)?.toInt() ?? 0,
      );
    } catch (e) {
      debugPrint('Meu mês na Caravana ($month) falhou: $e');
      return null;
    }
  }

  /// Títulos de [uid], do mais novo ao mais velho.
  Future<List<MonthAward>> titlesOf(String uid, {bool refresh = false}) async {
    if (!refresh && _titles.containsKey(uid)) return _titles[uid]!;
    try {
      final snap = await _db.doc('caravanTitles/$uid').get();
      final list = [
        for (final raw in (snap.data()?['titles'] as List?) ?? const [])
          ?MonthAward.fromMap(raw),
      ]..sort((a, b) => b.month.compareTo(a.month));
      _titles[uid] = list;
      return list;
    } catch (e) {
      debugPrint('Títulos da Caravana ($uid) falharam: $e');
      return const [];
    }
  }

  /// Visto por conta: outra conta no mesmo aparelho ainda vê o resumo dela.
  static String openedKey(String month, String uid) =>
      'monthCloseOpened_${month}_$uid';

  Future<bool> wasOpened(String month, String uid) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(openedKey(month, uid)) ?? false;
  }

  Future<void> markOpened(String month, String uid) async {
    if (uid.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(openedKey(month, uid), true);
  }
}
