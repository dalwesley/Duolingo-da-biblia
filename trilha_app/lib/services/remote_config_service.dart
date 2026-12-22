import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

import 'plus_log.dart';

/// Calibração de gamificação via Firebase Remote Config.
///
/// Cada valor tem um default igual ao que hoje está fixo no código — nada
/// muda até alguém configurar o parâmetro correspondente no Firebase Console.
class RemoteConfigService extends ChangeNotifier {
  RemoteConfigService._();
  static final RemoteConfigService instance = RemoteConfigService._();

  static const _keyReferralBonus = 'referral_first_mission_bonus';
  static const _keyRoomChestBonus = 'room_chest_bonus_steps';
  static const _keyPlusLaunchFreeUntil = 'plus_launch_free_until';
  static const _keyPioneerUntil = 'pioneer_until';
  static const _keyPioneerReserved = 'pioneer_reserved';
  static const _keyGroupsEnabled = 'groups_enabled';
  static const _keyCompanionEnabled = 'companion_enabled';
  static const _keyChallengeEnabled = 'challenge_enabled';
  static const _keyFornalhaEnabled = 'fornalha_enabled';
  static const _keyWordBridge = 'word_bridge_enabled';
  static const _keyYearReviewFrom = 'year_review_from';

  static const _defaults = <String, Object>{
    // Rebalanço social de 2026-12-08: convocação 150, baú do grupo 35.
    _keyReferralBonus: 150,
    _keyRoomChestBonus: 35,
    _keyPlusLaunchFreeUntil: '',
    _keyPioneerUntil: '',
    _keyPioneerReserved: 0,
    // Os três estão abertos em produção: sem rede e sem cache no 1º uso,
    // o padrão não pode mostrar "em breve" para o que já existe.
    _keyGroupsEnabled: true,
    _keyCompanionEnabled: true,
    _keyChallengeEnabled: true,
    // Liga no painel do Remote Config quando a função estiver no ar.
    _keyFornalhaEnabled: false,
    // Conectar novo (ponte de palavras / ligar pares). Desligar volta às
    // ideias de sempre sem release.
    _keyWordBridge: true,
    _keyYearReviewFrom: '',
  };

  FirebaseRemoteConfig? _rc;
  StreamSubscription<RemoteConfigUpdate>? _updates;
  Future<void>? _initFuture;

  /// Idempotente: chamadas repetidas recebem a mesma carga.
  Future<void> init() => _initFuture ??= _init();

  /// Espera o 1º fetch (no máximo [timeout]). Quem decide abrir ou barrar
  /// uma feature logo no arranque — ex.: convite aberto pela câmera, com o
  /// app frio — chama isto antes de ler a flag; sem esperar, a leitura cai
  /// no default `false` e mostra "em breve" para uma feature já aberta.
  Future<void> ensureLoaded({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      await init().timeout(timeout);
    } catch (_) {
      // Timeout ou falha: segue com o que houver (cache ou defaults).
    }
  }

  Future<void> _init() async {
    try {
      final rc = FirebaseRemoteConfig.instance;
      await rc.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 8),
          minimumFetchInterval: const Duration(hours: 6),
        ),
      );
      await rc.setDefaults(_defaults);
      _rc = rc;
      // Ouve antes de buscar: se o 1º fetch falhar (sem rede), a
      // atualização em tempo real ainda chega quando a conexão voltar.
      await _updates?.cancel();
      _updates = rc.onConfigUpdated.listen((_) async {
        await rc.activate();
        _logPlusKeys('atualizado');
        notifyListeners();
      }, onError: (Object e) => debugPrint('Remote Config (tempo real): $e'));
      await rc.fetchAndActivate();
      _logPlusKeys('carregado');
      notifyListeners();
    } catch (e) {
      debugPrint('RemoteConfigService.init falhou: $e');
      PlusLog.log('config', 'Remote Config falhou, valendo os padrões: $e');
      // Próximo init() tenta de novo (antes ficava preso nesta falha).
      _initFuture = null;
    }
  }

  void _logPlusKeys(String when) => PlusLog.log(
    'config',
    'Remote Config $when: '
        '$_keyPlusLaunchFreeUntil="${_string(_keyPlusLaunchFreeUntil)}" '
        '$_keyPioneerUntil="${_string(_keyPioneerUntil)}" '
        '$_keyPioneerReserved=${_int(_keyPioneerReserved)} '
        '$_keyGroupsEnabled=${_bool(_keyGroupsEnabled)} '
        '$_keyCompanionEnabled=${_bool(_keyCompanionEnabled)} '
        '$_keyChallengeEnabled=${_bool(_keyChallengeEnabled)} '
        '$_keyFornalhaEnabled=${_bool(_keyFornalhaEnabled)}',
  );

  int _int(String key) => _rc?.getInt(key) ?? (_defaults[key] as int);

  bool _bool(String key) => _rc?.getBool(key) ?? (_defaults[key] as bool);

  String _string(String key) =>
      _rc?.getString(key) ?? (_defaults[key] as String);

  /// Bônus ao host quando o convidado completa a 1ª missão (referral).
  int get referralFirstMissionBonus => _int(_keyReferralBonus);

  /// Recompensa do baú de grupo na sala de estudo.
  int get roomChestBonusSteps => _int(_keyRoomChestBonus);

  /// Grupos (criar, entrar, convites). Desligado: a aba mostra "em breve"
  /// até existirem os planos Líder/Igreja. [debugGroupsEnabled] força no
  /// laboratório.
  bool get groupsEnabled =>
      (kDebugMode && debugGroupsEnabled) || _bool(_keyGroupsEnabled);

  bool debugGroupsEnabled = false;

  void debugSetGroupsEnabled(bool value) {
    if (!kDebugMode) return;
    debugGroupsEnabled = value;
    notifyListeners();
  }

  /// Companhia (par 1:1, aceno, convite por código). Desligada: a aba
  /// Companhia mostra "em breve" e nada chama para a companhia.
  /// [debugCompanionEnabled] força no laboratório.
  bool get companionEnabled =>
      (kDebugMode && debugCompanionEnabled) || _bool(_keyCompanionEnabled);

  bool debugCompanionEnabled = false;

  void debugSetCompanionEnabled(bool value) {
    if (!kDebugMode) return;
    debugCompanionEnabled = value;
    notifyListeners();
  }

  /// Desafio (mesma cena até domingo). Desligado: o painel Desafio mostra
  /// "em breve" e some da Home, do perfil da Caravana e do Perfil.
  /// [debugChallengeEnabled] força no laboratório.
  bool get challengeEnabled =>
      (kDebugMode && debugChallengeEnabled) || _bool(_keyChallengeEnabled);

  bool debugChallengeEnabled = false;

  void debugSetChallengeEnabled(bool value) {
    if (!kDebugMode) return;
    debugChallengeEnabled = value;
    notifyListeners();
  }

  /// Conectar novo: ponte de palavras nas cenas, ligar pares na Travessia,
  /// quando a pergunta tem `link`/`pairs`.
  bool get wordBridgeEnabled => _bool(_keyWordBridge);

  /// Fornalha (3 perguntas por dia, 7 no domingo; iguais para todos). Desligada: o card
  /// some da Home. [debugFornalhaEnabled] força no laboratório.
  bool get fornalhaEnabled =>
      (kDebugMode && debugFornalhaEnabled) || _bool(_keyFornalhaEnabled);

  bool debugFornalhaEnabled = false;

  void debugSetFornalhaEnabled(bool value) {
    if (!kDebugMode) return;
    debugFornalhaEnabled = value;
    notifyListeners();
  }

  /// Último dia (YYYY-MM-DD, inclusive) do Peregrino+ grátis no lançamento.
  /// Vazio ou inválido: sem promoção.
  DateTime? get plusLaunchFreeUntil => _date(_keyPlusLaunchFreeUntil);

  /// Último dia (YYYY-MM-DD, inclusive) de venda do Pioneiro. Vazio ou
  /// inválido: sem prazo, vale só o teto de vagas.
  DateTime? get pioneerUntil => _date(_keyPioneerUntil);

  /// Vagas do Pioneiro reservadas fora da loja (convites, parceiros):
  /// saem das que restam e contam para esgotar. 0 ou negativo: nenhuma.
  int get pioneerReserved {
    final n = _int(_keyPioneerReserved);
    return n < 0 ? 0 : n;
  }

  /// Primeiro dia (YYYY-MM-DD) em que a retrospectiva do ano abre. Vazio ou
  /// inválido: o padrão, 28/12 (três dias depois do Natal). `off` fecha.
  DateTime? get yearReviewFrom => _date(_keyYearReviewFrom);

  bool get yearReviewOpen => yearReviewOpenAt(DateTime.now());

  /// Mesma janela num dia dado (a Home usa o relógio do Laboratório).
  /// Com [openedOn] (1ª abertura da pessoa), fecha [yearReviewDaysAfterOpen]
  /// dias depois dela.
  bool yearReviewOpenAt(DateTime day, {DateTime? openedOn}) =>
      yearReviewOpenOn(day, _string(_keyYearReviewFrom), openedOn: openedOn);

  /// Dias que a retrospectiva fica aberta depois que a pessoa a abriu.
  static const yearReviewDaysAfterOpen = 15;

  /// Ano que a retrospectiva mostra em [now]: em janeiro, ainda o ano que
  /// acabou.
  static int reviewYearFor(DateTime now) =>
      now.month == 1 ? now.year - 1 : now.year;

  /// Janela: de [rawFrom] (só vale se for do próprio ano da retrospectiva;
  /// senão 28/12) até 31/01 do ano seguinte. Assim abre sozinha todo fim de
  /// ano, sem mexer no painel. Depois que a pessoa abre ([openedOn]), fecha
  /// [yearReviewDaysAfterOpen] dias depois desse dia (nunca depois de 31/01).
  static bool yearReviewOpenOn(
    DateTime now,
    String rawFrom, {
    DateTime? openedOn,
  }) {
    final raw = rawFrom.trim();
    if (raw.toLowerCase() == 'off') return false;
    final today = DateTime(now.year, now.month, now.day);
    final year = reviewYearFor(today);
    final parsed = DateTime.tryParse(raw);
    final from = parsed != null && parsed.year == year
        ? DateTime(parsed.year, parsed.month, parsed.day)
        : DateTime(year, 12, 28);
    // 31/01 continua sendo o teto: aberta no fim de janeiro, fecha antes.
    final lastDay = DateTime(year + 1, 1, 31);
    final afterOpen = openedOn == null
        ? null
        : DateTime(
            openedOn.year,
            openedOn.month,
            openedOn.day + yearReviewDaysAfterOpen,
          );
    final end = afterOpen != null && afterOpen.isBefore(lastDay)
        ? afterOpen
        : lastDay;
    return !today.isBefore(from) && !today.isAfter(end);
  }

  DateTime? _date(String key) {
    final raw = _string(key).trim();
    if (raw.isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }
}
