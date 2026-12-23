import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/caravan_profile_prefs.dart';
import '../models/portrait_style.dart';
import 'month_close_service.dart';
import 'progress_service.dart';

/// Placar ao vivo de um prêmio do mês, com a mesma conta do fechamento
/// (functions/caravan_boards.js e month_close.js):
///
/// - [MonthAwardType.podium]: passos do modo principal
///   (`caravanScenes/{mês}/walkers`, de 2027-01; antes vale o placar do app).
/// - [MonthAwardType.constante]: dias com cena ou Fornalha (`walkers.days`).
/// - [MonthAwardType.guardiao]: capítulos lidos (`readers`).
/// - [MonthAwardType.companheiro]: dias juntos da dupla (`pairs`).
/// - [MonthAwardType.desafiante]: Desafios concluídos (`challengers`).
class CaravanBoardsService {
  CaravanBoardsService._();
  static final instance = CaravanBoardsService._();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  /// Primeiro mês com pódio do servidor (igual a `SERVER_PODIUM_FROM`).
  static const serverPodiumFrom = '2027-01';

  /// Linhas lidas por placar (o topo; a sua linha vem à parte).
  static const limit = 50;

  /// Modo principal de [uid] no mês (`walkers.mainMode`), ou null.
  Future<String?> mainModeOf(String month, String uid) async {
    try {
      final snap = await _db.doc('caravanScenes/$month/walkers/$uid').get();
      return snap.data()?['mainMode'] as String?;
    } catch (e) {
      debugPrint('Falha ao ler o modo do mês: $e');
      return null;
    }
  }

  /// Placar de [type] em [month]. [mode] só para o pódio. Devolve as linhas
  /// em ordem, com lugar (empate divide o lugar) e a sua, mesmo fora do topo.
  ///
  /// Pódio: dois em 1º, o próximo é 3º, igual ao `podiumOf` do fechamento
  /// (o prêmio é por lugar). Títulos (Dias, Leitura, Companhia, Desafio):
  /// só o 1º leva, então o lugar é denso (três em 1º, o próximo é 2º) e a
  /// prata e o bronze aparecem.
  Future<CaravanBoard> fetch(
    MonthAwardType type, {
    required String month,
    required String uid,
    String? mode,
  }) async {
    final raw = await _rows(type, month: month, uid: uid, mode: mode);
    final ids = {for (final r in raw) ...r.uids};
    final people = await _people(ids);
    final rows = <CaravanBoardRow>[];
    final dense = type != MonthAwardType.podium;
    int? lastValue;
    var place = 0;
    for (final (i, r) in raw.indexed) {
      if (r.value != lastValue) {
        place = dense ? place + 1 : i + 1;
        lastValue = r.value;
      }
      rows.add(
        CaravanBoardRow(
          place: place,
          value: r.value,
          book: r.book,
          people: [
            for (final id in r.uids)
              people[id] ?? CaravanBoardPerson(uid: id, name: ''),
          ],
          isMe: r.uids.contains(uid),
        ),
      );
    }
    return CaravanBoard(type: type, month: month, mode: mode, rows: rows);
  }

  Future<List<_Raw>> _rows(
    MonthAwardType type, {
    required String month,
    required String uid,
    String? mode,
  }) async {
    final base = 'caravanScenes/$month';
    try {
      switch (type) {
        case MonthAwardType.podium:
          final m = mode ?? 'semente';
          final field = 'modeSteps.$m';
          final snap = await _db
              .collection('$base/walkers')
              .orderBy(field, descending: true)
              .limit(limit * 2)
              .get();
          // Cada um disputa só o pódio do seu modo principal.
          return [
            for (final d in snap.docs)
              if ((d.data()['mainMode'] ?? 'semente') == m)
                _Raw(
                  [d.id],
                  (((d.data()['modeSteps'] as Map?)?[m]) as num?)?.toInt() ?? 0,
                ),
          ].where((r) => r.value > 0).take(limit).toList();
        case MonthAwardType.constante:
          return _top('$base/walkers', 'days');
        case MonthAwardType.guardiao:
          return _top('$base/readers', 'chapters', book: true);
        case MonthAwardType.desafiante:
          return _top('$base/challengers', 'done');
        case MonthAwardType.companheiro:
          final snap = await _db
              .collection('$base/pairs')
              .orderBy('days', descending: true)
              .limit(limit)
              .get();
          return [
            for (final d in snap.docs)
              _Raw([
                for (final m in (d.data()['members'] as List? ?? const []))
                  if (m is String) m,
              ], (d.data()['days'] as num?)?.toInt() ?? 0),
          ].where((r) => r.value > 0 && r.uids.length == 2).toList();
      }
    } catch (e) {
      debugPrint('Falha ao ler o placar ${type.name}: $e');
      rethrow;
    }
  }

  Future<List<_Raw>> _top(
    String path,
    String field, {
    bool book = false,
  }) async {
    final snap = await _db
        .collection(path)
        .orderBy(field, descending: true)
        .limit(limit)
        .get();
    return [
      for (final d in snap.docs)
        if (((d.data()[field] as num?)?.toInt() ?? 0) > 0)
          _Raw(
            [d.id],
            (d.data()[field] as num).toInt(),
            book: book ? d.data()['book'] as String? : null,
          ),
    ];
  }

  /// Nome, rosto e se a Bíblia está escondida no perfil (`users/{uid}`),
  /// de 30 em 30, um perfil por vez.
  Future<Map<String, CaravanBoardPerson>> _people(Set<String> uids) async {
    final ids = uids.where((u) => u.isNotEmpty).toList();
    final out = <String, CaravanBoardPerson>{};
    for (var i = 0; i < ids.length; i += 30) {
      final chunk = ids.sublist(i, i + 30 > ids.length ? ids.length : i + 30);
      try {
        // Um perfil por vez: listar a coleção `users` vai sair das regras.
        final snaps = await Future.wait(
          chunk.map((id) => _db.doc('users/$id').get()),
        );
        for (final d in snaps) {
          final data = d.data();
          if (data != null) {
            out[d.id] = CaravanBoardPerson.fromUserDoc(d.id, data);
          }
        }
      } catch (e) {
        debugPrint('Falha ao ler perfis do placar: $e');
      }
    }
    return out;
  }
}

class _Raw {
  final List<String> uids;
  final int value;
  final String? book;
  const _Raw(this.uids, this.value, {this.book});
}

/// Um peregrino numa linha do placar.
class CaravanBoardPerson {
  final String uid;
  final String name;
  final String? photoUrl;
  final PortraitStyle portraitStyle;

  /// Bíblia escondida no perfil: o placar Leitura mostra sem número.
  final bool bibleHidden;
  final bool plus;

  const CaravanBoardPerson({
    required this.uid,
    required this.name,
    this.photoUrl,
    this.portraitStyle = PortraitStyle.photo,
    this.bibleHidden = false,
    this.plus = false,
  });

  factory CaravanBoardPerson.fromUserDoc(String uid, Map<String, dynamic> d) {
    final photo = (d['photoUrl'] as String?)?.trim();
    final settings = d['settings'];
    final style =
        PortraitStyleX.tryParse(d['portraitStyle'] as String?) ??
        (settings is Map
            ? PortraitStyleX.tryParse(settings['portraitStyle'] as String?)
            : null) ??
        PortraitStyle.photo;
    final prefs = CaravanProfilePrefs.fromMap(d['caravanProfilePrefs']);
    // O perfil público grava o nome em `userName` (`name` é legado).
    // O provisório ("Aprendiz") fica vazio e vira "Peregrino" na tela.
    var name = '';
    for (final key in const ['userName', 'name']) {
      final v = (d[key] as String?)?.trim() ?? '';
      if (!ProgressService.isPlaceholderUserName(v)) {
        name = v;
        break;
      }
    }
    return CaravanBoardPerson(
      uid: uid,
      name: name,
      photoUrl: photo == null || photo.isEmpty ? null : photo,
      portraitStyle: style,
      bibleHidden: !prefs.isVisible(CaravanProfileSection.bible),
      plus: d['plusActive'] == true,
    );
  }
}

/// Uma linha: uma pessoa, ou a dupla no placar Companhia.
class CaravanBoardRow {
  final int place;
  final int value;

  /// Livro mais lido (placar Leitura), abreviação.
  final String? book;
  final List<CaravanBoardPerson> people;
  final bool isMe;

  const CaravanBoardRow({
    required this.place,
    required this.value,
    required this.people,
    this.book,
    this.isMe = false,
  });
}

class CaravanBoard {
  final MonthAwardType type;
  final String month;
  final String? mode;
  final List<CaravanBoardRow> rows;

  const CaravanBoard({
    required this.type,
    required this.month,
    required this.rows,
    this.mode,
  });

  CaravanBoardRow? get mine => rows.where((r) => r.isMe).firstOrNull;
}
