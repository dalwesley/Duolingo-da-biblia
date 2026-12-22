import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/curated_trails.dart';
import '../models/difficulty.dart';
import '../models/trail.dart';
import '../models/trail_catalog.dart';
import '../utils/boot_clock.dart';

/// Currículo via Firestore + cache em disco.
class ContentCatalogService {
  ContentCatalogService._();
  static final ContentCatalogService instance = ContentCatalogService._();

  static const _prefsVersionKey = 'content_catalog_version';

  /// Formato do cache em disco. Suba quando o cache passar a guardar campos
  /// novos: aparelho com formato antigo baixa o catálogo de novo, mesmo sem
  /// versão nova no servidor. 2 = cenas com frase "Hoje" e entrada.
  /// 3 = trilha com `announceAt` (folha "Trilha nova").
  static const _cacheFormat = 3;
  static const _prefsFormatKey = 'content_catalog_cache_format';
  static const _fileTrails = 'content_trails.json';
  static const _fileBank = 'content_bank.json';
  static const _fileStudies = 'content_studies.json';

  /// Até quantos estudos em cache voltam sozinhos quando o catálogo muda.
  static const _studiesRefetchCap = 300;
  static const _fileVerses = 'content_verses.json';
  static const _fileCards = 'content_cards.json';
  static const _fileShelves = 'content_shelves.json';

  // Legado SharedPreferences (migrado uma vez e apagado).
  static const _legacyTrailsKey = 'content_trails_json';
  static const _legacyBankKey = 'content_bank_json';
  static const _legacyStudiesKey = 'content_studies_json';
  static const _legacyVersesKey = 'content_verses_json';

  List<Trail>? _trails;
  List<DifficultyMeta>? _difficulties;
  List<BankQuestion>? _bankQuestions;
  Map<String, Map<String, dynamic>>? _studies;
  Map<String, String>? _verses;
  int? _version;
  Directory? _cacheDir;

  Future<void>? _diskJob;
  Future<void>? _trailsDiskJob;
  Future<void>? _refreshJob;
  Completer<void>? _trailsReady;
  bool _refreshInFlight = false;

  List<BankQuestion>? get bankQuestionsCache => _bankQuestions;

  /// Perguntas que vivem no app (ex.: a síntese de A Promessa). Entram no
  /// banco em memória por id, sem disco: um refresh pode tirá-las, então
  /// quem usa chama de novo antes de abrir a cena.
  void mergeLocalQuestions(List<BankQuestion> local) {
    if (local.isEmpty) return;
    final byId = <String, BankQuestion>{
      for (final q in _bankQuestions ?? const <BankQuestion>[]) q.id: q,
      for (final q in local) q.id: q,
    };
    _bankQuestions = byId.values.toList();
  }

  Map<String, Map<String, dynamic>>? get studiesCache => _studies;
  Map<String, String>? get versesCache => _verses;

  bool get _hasTrails => _trails != null && _trails!.isNotEmpty;

  /// Shell = trilhas + dificuldades. Banco de atos é sob demanda por trilha.
  /// Shell completo no disco. Inclui os estudos: se a busca deles falhou
  /// uma vez (timeout), a versão já ficava gravada e o app pulava a rede
  /// para sempre — sem contexto, fatos nem "Para aprofundar" nas cenas.
  // Estudos não entram: vêm por trilha ([ensureStudies]) e podem estar vazios.
  bool get _catalogShellReady =>
      _hasTrails && (_difficulties?.isNotEmpty ?? false);

  /// Sobe a cada lista de trilhas nova (disco ou rede): telas que guardam
  /// a lista (álbum de postais) pedem de novo.
  final trailsRevision = ValueNotifier<int>(0);

  void _signalTrails() {
    trailsRevision.value++;
    final gate = _trailsReady;
    if (gate != null && !gate.isCompleted) gate.complete();
  }

  Completer<void> _trailsGate() {
    if (_hasTrails) return Completer<void>()..complete();
    final existing = _trailsReady;
    if (existing != null && !existing.isCompleted) return existing;
    final gate = Completer<void>();
    _trailsReady = gate;
    return gate;
  }

  /// Cache em disco inteiro: trilhas, depois banco, estudos e versículos.
  Future<void> _loadDisk() =>
      _diskJob ??= _loadTrailsDisk().then((_) => _loadRestFromDisk());

  /// Só a parte que a Home precisa (trilhas e cards). O banco (MBs) vem
  /// atrás em [_loadDisk]; quem abre cena espera por ele.
  Future<void> _loadTrailsDisk() => _trailsDiskJob ??= _loadTrailsFromDisk();

  /// Aguarda Firebase.initializeApp (BackendService) — evita corrida no cold start.
  Future<bool> _waitForFirebase({
    Duration timeout = const Duration(seconds: 20),
  }) async {
    if (Firebase.apps.isNotEmpty) return true;
    final deadline = DateTime.now().add(timeout);
    while (Firebase.apps.isEmpty && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
    return Firebase.apps.isNotEmpty;
  }

  Future<void> _kickRefresh({bool force = false}) {
    // Reusa job em voo.
    if (_refreshInFlight && _refreshJob != null) {
      return _refreshJob!;
    }
    // Shell pronto e sem force → só confere versão em background.
    if (!force && _catalogShellReady) {
      return _refreshJob ??= _refreshFromFirestore(force: false);
    }
    // Force OU ainda sem trilhas → refetch do shell.
    if (force || !_hasTrails) {
      _refreshInFlight = true;
      final job = _refreshFromFirestore(force: force || !_hasTrails);
      _refreshJob = job;
      job.whenComplete(() {
        _refreshInFlight = false;
      });
      return job;
    }
    return _refreshJob ??= _refreshFromFirestore(force: false);
  }

  /// Shell (trilhas/dificuldades/estudos). Banco de atos = [ensureTrailBank].
  ///
  /// Se a versão do catálogo mudou, **limpa** banco antigo: misturar atos
  /// pré-seed com o currículo novo quebra a sessão (gestos/palco errados).
  Future<void> ensureLoaded({bool forceRefresh = false}) async {
    await _loadDisk();
    await _kickRefresh(force: forceRefresh);
    _trails ??= const [];
    _bankQuestions ??= const [];
    _difficulties ??= const [];
    _studies ??= const {};
    _verses ??= const {};
  }

  /// Garante perguntas e estudos da trilha em memória (pull sob demanda).
  /// Usado ao abrir uma lição, o mapa da trilha, a revisão etc.
  Future<bool> ensureTrailBank(String trailSlug) async {
    if (trailSlug.isEmpty) return false;
    await _loadDisk();
    final (ok, _) = await (
      _ensureTrailQuestions(trailSlug),
      _ensureTrailStudies(trailSlug),
    ).wait;
    return ok;
  }

  /// Estudos das cenas da trilha (inclui a cena emprestada de outra trilha).
  Future<void> _ensureTrailStudies(String trailSlug) async {
    final trail = _trails?.where((t) => t.slug == trailSlug).firstOrNull;
    if (trail == null) return;
    await ensureStudies([
      for (final mod in trail.modules)
        for (final m in mod.missions) ...{m.slug, m.resolvedBankSection},
    ]);
  }

  /// Busca no Firestore os estudos ([slugs]) que ainda não estão em memória.
  /// Antes vinham todos no refresh do catálogo; com a Bíblia inteira
  /// capítulo a capítulo passaram de 10 MB, então vêm por trilha.
  Future<void> ensureStudies(Iterable<String> slugs) async {
    await _loadDisk();
    final have = _studies ?? const <String, Map<String, dynamic>>{};
    final missing = {
      for (final s in slugs)
        if (s.isNotEmpty && !have.containsKey(s)) s,
    }.toList();
    if (missing.isEmpty) return;
    if (!await _waitForFirebase()) return;
    final fetched = <String, Map<String, dynamic>>{};
    try {
      final col = FirebaseFirestore.instance.collection(
        'content_mission_studies',
      );
      // `whereIn` aceita até 30 ids por consulta.
      for (var i = 0; i < missing.length; i += 30) {
        final chunk = missing.sublist(i, (i + 30).clamp(0, missing.length));
        final snap = await col
            .where(FieldPath.documentId, whereIn: chunk)
            .get(const GetOptions(source: Source.server))
            .timeout(const Duration(seconds: 25));
        for (final d in snap.docs) {
          fetched[d.id] = _jsonSafe(d.data()) as Map<String, dynamic>;
        }
      }
    } catch (e) {
      debugPrint('ContentCatalog ensureStudies failed: $e');
    }
    if (fetched.isEmpty) return;
    // Mapa novo (não muta): quem guarda índice sobre o cache percebe a troca.
    _studies = {...?_studies, ...fetched};
    debugPrint(
      'ContentCatalog: studies +${fetched.length} (total ${_studies!.length})',
    );
    unawaited(_persistStudies());
  }

  final _chapterIndex = <String, Map<String, dynamic>>{};

  /// Índice capítulo → cenas de um livro (`content_meta/chapters_<livro>`,
  /// feito por `admin/scripts/build_chapter_index.mjs`). Em memória até o
  /// app fechar; `null` se não houver ou sem rede.
  Future<Map<String, dynamic>?> chapterIndex(String bookKey) async {
    final hit = _chapterIndex[bookKey];
    if (hit != null) return hit;
    if (!await _waitForFirebase()) return null;
    try {
      final snap = await FirebaseFirestore.instance
          .collection('content_meta')
          .doc('chapters_$bookKey')
          .get()
          .timeout(const Duration(seconds: 12));
      final chapters = snap.data()?['chapters'];
      if (chapters is! Map) return null;
      return _chapterIndex[bookKey] = Map<String, dynamic>.from(chapters);
    } catch (e) {
      debugPrint('ContentCatalog chapterIndex($bookKey) failed: $e');
      return null;
    }
  }

  Future<void> _persistStudies() async {
    try {
      final s = _studies;
      if (s != null) await _writeCacheFile(_fileStudies, await _encodeJson(s));
    } catch (e) {
      debugPrint('ContentCatalog studies persist failed: $e');
    }
  }

  Future<bool> _ensureTrailQuestions(String trailSlug) async {
    if (_bankQuestions != null &&
        _bankQuestions!.any((q) => q.trailSlug == trailSlug)) {
      return true;
    }

    final ready = await _waitForFirebase();
    if (!ready) return false;

    try {
      final snap = await FirebaseFirestore.instance
          .collection('content_bank_questions')
          .where('trail', isEqualTo: trailSlug)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 40));
      if (snap.docs.isEmpty) {
        debugPrint('ContentCatalog: trail bank vazio ($trailSlug)');
        return false;
      }
      final collected = snap.docs
          .map((d) => BankQuestion.fromJson({...d.data(), 'id': d.id}))
          .toList();
      final byId = <String, BankQuestion>{
        for (final q in _bankQuestions ?? const <BankQuestion>[]) q.id: q,
        for (final q in collected) q.id: q,
      };
      _bankQuestions = byId.values.toList();
      debugPrint(
        'ContentCatalog: trail $trailSlug +${collected.length} '
        '(banco ${_bankQuestions!.length})',
      );
      // Só o banco mudou — não reescreve trilhas/estudos/versículos.
      unawaited(_persistPrefs(bankOnly: true));
      return true;
    } catch (e) {
      debugPrint('ContentCatalog ensureTrailBank($trailSlug) failed: $e');
      return false;
    }
  }

  /// Só as trilhas — suficiente para splash/home. Banco segue em background.
  Future<List<Trail>> getTrails({bool forceRefresh = false}) async {
    await _loadTrailsDisk();
    if (_hasTrails && !forceRefresh) {
      // A checagem de versão olha o banco (dificuldades): só depois do
      // disco inteiro, senão baixaria o catálogo de novo à toa.
      unawaited(_loadDisk().then((_) => _kickRefresh()));
      return List.unmodifiable(_trails!);
    }
    await _loadDisk();

    final refresh = _kickRefresh(force: forceRefresh);
    // Libera a Home assim que as trilhas chegarem (banco continua no mesmo job).
    await _trailsGate().future.timeout(
      const Duration(seconds: 20),
      onTimeout: () {},
    );
    if (!_hasTrails) {
      // Gate pode ter sido sinalizado vazio (cache miss) — espera o refresh acabar.
      await refresh.timeout(const Duration(seconds: 25), onTimeout: () {});
    }
    return List.unmodifiable(_trails ?? const []);
  }

  Future<List<DifficultyMeta>> getDifficulties() async {
    await ensureLoaded();
    final items = List<DifficultyMeta>.from(_difficulties ?? const []);
    // Observação → Compreensão → Interpretação (ordem do enum TrailDifficulty).
    items.sort((a, b) => a.difficulty.index.compareTo(b.difficulty.index));
    return List.unmodifiable(items);
  }

  Future<List<BankQuestion>> getBankQuestions() async {
    await ensureLoaded();
    return List.unmodifiable(_bankQuestions ?? const []);
  }

  Future<String?> verseText(String? ref) async {
    await ensureLoaded();
    if (ref == null || ref.trim().isEmpty) return null;
    final verses = _verses;
    if (verses == null || verses.isEmpty) return null;

    String norm(String s) => s
        .trim()
        .toLowerCase()
        .replaceAll('ê', 'e')
        .replaceAll('é', 'e')
        .replaceAll('á', 'a')
        .replaceAll('ã', 'a')
        .replaceAll('ô', 'o')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'\s+'), ' ');

    final compact = norm(ref);
    for (final e in verses.entries) {
      final ek = norm(e.key);
      if (compact.contains(ek) || ek.contains(compact)) return e.value;
    }
    return null;
  }

  Future<Directory> _dir() async {
    if (_cacheDir != null) return _cacheDir!;
    final root = await getApplicationSupportDirectory();
    final dir = Directory('${root.path}/content_catalog');
    if (!await dir.exists()) await dir.create(recursive: true);
    _cacheDir = dir;
    return dir;
  }

  Future<String?> _readCacheFile(String name) async {
    try {
      final file = File('${(await _dir()).path}/$name');
      if (!await file.exists()) return null;
      return file.readAsString();
    } catch (e) {
      debugPrint('ContentCatalog read $name failed: $e');
      return null;
    }
  }

  Future<void> _writeCacheFile(String name, String contents) async {
    try {
      final file = File('${(await _dir()).path}/$name');
      await file.writeAsString(contents, flush: true);
    } catch (e) {
      debugPrint('ContentCatalog write $name failed: $e');
    }
  }

  Future<void> _deleteCacheFile(String name) async {
    try {
      final file = File('${(await _dir()).path}/$name');
      if (await file.exists()) await file.delete();
    } catch (e) {
      debugPrint('ContentCatalog delete $name failed: $e');
    }
  }

  /// Descarta banco/estudos/versos locais — currículo novo não mistura com o velho.
  Future<void> _clearBankCaches() async {
    _bankQuestions = [];
    _studies = {};
    _verses = {};
    await Future.wait([
      _deleteCacheFile(_fileBank),
      _deleteCacheFile(_fileStudies),
      _deleteCacheFile(_fileVerses),
    ]);
  }

  // Cache do banco passa de MB: parse/serialização fora do isolate da UI.
  // Arquivo pequeno (cards, linhas) decodifica aqui: subir um isolate
  // custa mais que o parse.
  static Future<Object?> _decodeJson(String raw) => raw.length < 32 * 1024
      ? Future.value(jsonDecode(raw))
      : compute<String, Object?>(jsonDecode, raw);

  static Future<String> _encodeJson(Object? value) =>
      compute<Object?, String>(jsonEncode, value);

  Future<void> _loadTrailsFromDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _version = prefs.getInt(_prefsVersionKey);
      if (prefs.getInt(_prefsFormatKey) != _cacheFormat) _version = null;

      // Migração one-shot: prefs antigos → disco (evita SharedPreferences >1–2MB).
      await _migrateLegacyPrefs(prefs);

      // Linhas e cards do painel antes das trilhas: a trilha acha o card dela
      // ao abrir, e o card acha a linha.
      final shelvesRaw = await _readCacheFile(_fileShelves);
      if (shelvesRaw != null && shelvesRaw.isNotEmpty) {
        _setShelves(await _decodeJson(shelvesRaw) as List);
      }
      final cardsRaw = await _readCacheFile(_fileCards);
      if (cardsRaw != null && cardsRaw.isNotEmpty) {
        _setCards(await _decodeJson(cardsRaw) as List);
      }

      final trailsRaw = await _readCacheFile(_fileTrails);
      if (trailsRaw != null && trailsRaw.isNotEmpty) {
        // Decode + fromJson no isolate: são milhares de cenas, e montar os
        // objetos na UI thread segurava a Home em aparelho fraco.
        _trails = await compute(_decodeTrailsCache, trailsRaw);
        CuratedTrails.attach(_trails!);
      }
    } catch (e) {
      debugPrint('ContentCatalog trails cache load failed: $e');
    } finally {
      BootClock.mark('catálogo: trilhas do disco');
      _signalTrails();
    }
  }

  Future<void> _loadRestFromDisk() async {
    try {
      final bankRaw = await _readCacheFile(_fileBank);
      if (bankRaw != null && bankRaw.isNotEmpty) {
        // Decode + fromJson do banco inteiro no isolate (volta sem cópia).
        final bank = await compute(_decodeBankCache, bankRaw);
        _difficulties = bank.difficulties;
        if (bank.questions == null) {
          debugPrint('ContentCatalog: cache sem type — buscando Firestore');
        } else {
          _bankQuestions = bank.questions;
        }
      }
      final studiesRaw = await _readCacheFile(_fileStudies);
      if (studiesRaw != null && studiesRaw.isNotEmpty) {
        final map = await _decodeJson(studiesRaw) as Map<String, dynamic>;
        _studies = map.map(
          (k, v) => MapEntry(k, Map<String, dynamic>.from(v as Map)),
        );
      }
      final versesRaw = await _readCacheFile(_fileVerses);
      if (versesRaw != null && versesRaw.isNotEmpty) {
        final map = await _decodeJson(versesRaw) as Map<String, dynamic>;
        _verses = map.map((k, v) => MapEntry(k, v as String));
      }
    } catch (e) {
      debugPrint('ContentCatalog cache load failed: $e');
    } finally {
      BootClock.mark('catálogo: disco completo');
    }
  }

  Future<void> _migrateLegacyPrefs(SharedPreferences prefs) async {
    try {
      final trails = prefs.getString(_legacyTrailsKey);
      final bank = prefs.getString(_legacyBankKey);
      final studies = prefs.getString(_legacyStudiesKey);
      final verses = prefs.getString(_legacyVersesKey);
      if (trails == null && bank == null && studies == null && verses == null) {
        return;
      }
      if (trails != null) await _writeCacheFile(_fileTrails, trails);
      if (bank != null) await _writeCacheFile(_fileBank, bank);
      if (studies != null) await _writeCacheFile(_fileStudies, studies);
      if (verses != null) await _writeCacheFile(_fileVerses, verses);
      await prefs.remove(_legacyTrailsKey);
      await prefs.remove(_legacyBankKey);
      await prefs.remove(_legacyStudiesKey);
      await prefs.remove(_legacyVersesKey);
      debugPrint('ContentCatalog migrated prefs → disk cache');
    } catch (e) {
      debugPrint('ContentCatalog prefs migration failed: $e');
    }
  }

  Future<void> _refreshFromFirestore({bool force = false}) async {
    try {
      final ready = await _waitForFirebase();
      if (!ready) {
        debugPrint('ContentCatalog: Firebase ainda não pronto — abort refresh');
        return;
      }

      final db = FirebaseFirestore.instance;
      final meta = await db
          .collection('content_meta')
          .doc('catalog')
          .get()
          .timeout(const Duration(seconds: 6));
      final remoteVersion = (meta.data()?['version'] as num?)?.toInt();

      if (!force &&
          remoteVersion != null &&
          _version != null &&
          remoteVersion == _version &&
          _catalogShellReady) {
        debugPrint('ContentCatalog: cache v$remoteVersion — skip network');
        return;
      }

      var studiesToRefetch = const <String>[];
      final versionChanged =
          force ||
          remoteVersion == null ||
          _version == null ||
          remoteVersion != _version;
      if (versionChanged) {
        debugPrint(
          'ContentCatalog: catálogo novo '
          '(local=$_version remote=$remoteVersion) — '
          'limpa banco antigo; atos sob demanda por trilha',
        );
        // Estudos que a pessoa já usava voltam frescos depois das trilhas.
        // Cache antigo com tudo (antes de virem por trilha) não volta inteiro.
        final held = _studies?.keys.toList() ?? const <String>[];
        if (held.length <= _studiesRefetchCap) studiesToRefetch = held;
        await _clearBankCaches();
      }

      await _pullCards(db);

      final trailsSnap = await db
          .collection('content_trails')
          .get()
          .timeout(const Duration(seconds: 12));
      if (trailsSnap.docs.isNotEmpty) {
        final list = trailsSnap.docs.map((d) {
          final data = Map<String, dynamic>.from(d.data());
          data['slug'] ??= d.id;
          data['realm'] ??= data['realmId'];
          data['category'] ??= data['categoryId'];
          // Timestamp (escrito à mão no console) vira texto ISO.
          data['announceAt'] = _jsonSafe(data['announceAt']);
          return Trail.fromJson(data);
        }).toList()..sort((a, b) => a.order.compareTo(b.order));
        _trails = list;
        CuratedTrails.attach(list);
        debugPrint('ContentCatalog: trails ${list.length}');
      }
      _signalTrails();

      // Sem pull de 8k atos no boot — isso OOMava o Firestore no aparelho.
      await _pullDifficulties(db);
      if (studiesToRefetch.isNotEmpty) await ensureStudies(studiesToRefetch);
      await _pullVerses(db);

      if (remoteVersion != null) {
        _version = remoteVersion;
      } else if (meta.exists) {
        _version = DateTime.now().millisecondsSinceEpoch;
      }

      unawaited(_persistPrefs());
    } catch (e) {
      debugPrint('ContentCatalog Firestore refresh failed: $e');
    } finally {
      _signalTrails();
    }
  }

  /// Linhas e cards do Explorar criados no painel (`content_shelves`,
  /// `content_cards`). Falha mantém os do cache: sem eles, as trilhas desses
  /// cards caem no card da área.
  Future<void> _pullCards(FirebaseFirestore db) async {
    try {
      final shelves = await db
          .collection('content_shelves')
          .get()
          .timeout(const Duration(seconds: 8));
      _setShelves([
        for (final d in shelves.docs) {...d.data(), 'id': d.id},
      ]);
    } catch (e) {
      debugPrint('ContentCatalog shelves failed: $e');
    }
    try {
      final snap = await db
          .collection('content_cards')
          .get()
          .timeout(const Duration(seconds: 8));
      _setCards([
        for (final d in snap.docs) {...d.data(), 'id': d.id},
      ]);
      _cardsPulled = true;
      debugPrint('ContentCatalog: cards ${ExploreCards.cards.length}');
    } catch (e) {
      debugPrint('ContentCatalog cards failed: $e');
    }
  }

  /// Cards vieram do Firestore nesta sessão (só então regrava o cache).
  bool _cardsPulled = false;

  void _setShelves(List<dynamic> raw) {
    ExploreShelves.set([
      for (final e in raw)
        if (e is Map) ?ExploreShelf.fromJson(Map<String, dynamic>.from(e)),
    ]);
  }

  void _setCards(List<dynamic> raw) {
    ExploreCards.set([
      for (final e in raw)
        if (e is Map) ?ExploreCard.fromJson(Map<String, dynamic>.from(e)),
    ]);
  }

  Future<void> _pullDifficulties(FirebaseFirestore db) async {
    try {
      final diffSnap = await db
          .collection('content_difficulties')
          .get()
          .timeout(const Duration(seconds: 12));
      if (diffSnap.docs.isNotEmpty) {
        _difficulties = diffSnap.docs
            .map((d) => DifficultyMeta.fromJson({...d.data(), 'id': d.id}))
            .toList();
      }
    } catch (e) {
      debugPrint('ContentCatalog difficulties failed: $e');
    }
  }

  Future<void> _pullVerses(FirebaseFirestore db) async {
    try {
      final versesDoc = await db
          .collection('content_meta')
          .doc('verses')
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 20));
      final versesData = versesDoc.data()?['verses'];
      if (versesData is Map) {
        _verses = versesData.map(
          (k, v) => MapEntry(k.toString(), v.toString()),
        );
      }
    } catch (e) {
      debugPrint('ContentCatalog verses failed: $e');
    }
  }

  Future<void> _persistPrefs({bool bankOnly = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_version != null) await prefs.setInt(_prefsVersionKey, _version!);
      if (_trails != null && !bankOnly) {
        await prefs.setInt(_prefsFormatKey, _cacheFormat);
      }
      if (_trails != null && !bankOnly) {
        final encoded = await _encodeJson(
          _trails!
              .map(
                (t) => {
                  'slug': t.slug,
                  'title': t.title,
                  'description': t.description,
                  'icon': t.icon,
                  'order': t.order,
                  'unlockAfter': t.unlockAfter,
                  'comingSoon': t.comingSoon,
                  'color': t.color,
                  'realm': t.realmId,
                  'category': t.categoryId,
                  if (t.collectionId != null) 'collection': t.collectionId,
                  if (t.announceAt != null)
                    'announceAt': t.announceAt!.toUtc().toIso8601String(),
                  'modules': t.modules
                      .map(
                        (m) => {
                          'title': m.title,
                          'icon': m.icon,
                          'section': m.section,
                          'missions': m.missions
                              .map(
                                (ms) => {
                                  'slug': ms.slug,
                                  'title': ms.title,
                                  'subtitle': ms.subtitle,
                                  'intro': ms.intro,
                                  'type': ms.type,
                                  // Sem estes, o app aberto pelo cache
                                  // perdia a frase "Hoje" e o versículo de
                                  // entrada até o refresh chegar.
                                  'objective': ms.objective,
                                  'centralInsight': ms.centralInsight,
                                  'hookRef': ms.hookRef,
                                  'hookVerse': ms.hookVerse,
                                  'hookNote': ms.hookNote,
                                  'hookThread': ms.hookThread,
                                  'echoQuestion': ms.echoQuestion,
                                  'bankSection': ms.bankSection,
                                  'bankTrailSlug': ms.bankTrailSlug,
                                  'questions': ms.questions
                                      .map(
                                        (q) => {
                                          'question': q.question,
                                          'options': q.options
                                              .map(
                                                (o) => {
                                                  'id': o.id,
                                                  'text': o.text,
                                                },
                                              )
                                              .toList(),
                                          'correctOptionId': q.correctOptionId,
                                          'feedbackCorrect': q.feedbackCorrect,
                                          'feedbackWrong': q.feedbackWrong,
                                          'verseRef': q.verseRef,
                                        },
                                      )
                                      .toList(),
                                },
                              )
                              .toList(),
                        },
                      )
                      .toList(),
                },
              )
              .toList(),
        );
        await _writeCacheFile(_fileTrails, encoded);
        if (_cardsPulled) {
          await _writeCacheFile(
            _fileShelves,
            await _encodeJson([
              for (final s in ExploreShelves.shelves) s.extra!.toJson(),
            ]),
          );
          await _writeCacheFile(
            _fileCards,
            await _encodeJson([for (final c in ExploreCards.cards) c.toJson()]),
          );
        }
      }
      if (_bankQuestions != null) {
        // toJson de cada pergunta também vai para o isolate.
        await _writeCacheFile(
          _fileBank,
          await compute(_encodeBankCache, (
            difficulties: List<DifficultyMeta>.of(_difficulties ?? const []),
            questions: List<BankQuestion>.of(_bankQuestions!),
          )),
        );
      }
      if (bankOnly) return;
      if (_studies != null) {
        await _writeCacheFile(_fileStudies, await _encodeJson(_studies));
      }
      if (_verses != null) {
        await _writeCacheFile(_fileVerses, await _encodeJson(_verses));
      }
    } catch (e) {
      debugPrint('ContentCatalog cache persist failed: $e');
    }
  }
}

List<Trail> _decodeTrailsCache(String raw) {
  final list = jsonDecode(raw) as List;
  return list
      .map((e) => Trail.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList()
    ..sort((a, b) => a.order.compareTo(b.order));
}

({List<DifficultyMeta> difficulties, List<BankQuestion>? questions})
_decodeBankCache(String raw) {
  final data = jsonDecode(raw) as Map<String, dynamic>;
  final difficulties = (data['difficulties'] as List? ?? [])
      .map((e) => DifficultyMeta.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();
  final rawQs = data['questions'] as List? ?? [];
  final hasTypes = rawQs.any(
    (e) => e is Map && (e['type'] as String?)?.trim().isNotEmpty == true,
  );
  if (!hasTypes && rawQs.isNotEmpty) {
    return (difficulties: difficulties, questions: null);
  }
  return (
    difficulties: difficulties,
    questions: rawQs
        .whereType<Map>()
        .map((e) => BankQuestion.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
}

String _encodeBankCache(
  ({List<DifficultyMeta> difficulties, List<BankQuestion> questions}) bank,
) {
  return jsonEncode({
    'difficulties': bank.difficulties
        .map(
          (d) => {
            'id': d.difficulty.id,
            'label': d.label,
            'subtitle': d.subtitle,
            'description': d.description,
            'xpMultiplier': d.stepsMultiplier,
            'accent': d.accent,
            'icon': d.icon,
          },
        )
        .toList(),
    'questions': bank.questions.map((q) => q.toJson()).toList(),
  });
}

/// Documento do Firestore → valor que o [jsonEncode] aceita.
/// Datas (`updatedAt` do publish V3) viram texto ISO; sem isso o cache dos
/// estudos falhava e o app baixava o catálogo inteiro a cada abertura.
Object? _jsonSafe(Object? value) => switch (value) {
  Timestamp() => value.toDate().toUtc().toIso8601String(),
  DateTime() => value.toUtc().toIso8601String(),
  GeoPoint() => {'lat': value.latitude, 'lng': value.longitude},
  DocumentReference() => value.path,
  Map() => value.map((k, v) => MapEntry(k.toString(), _jsonSafe(v))),
  Iterable() => value.map(_jsonSafe).toList(),
  _ => value,
};
