import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Deep links: `stway://companhia/CODIGO` · `stway://sala/CODIGO` · `stway://juntos`
/// · `stway://redeem_web_purchase?…` (Peregrino+ comprado no site)
/// · `stway://passe/CODIGO` (passe de trilha do Peregrino+)
/// · `stway://familia/CODIGO` (convite do Casal/Família do Peregrino+)
/// · `stway://i/CODIGO` (link pessoal de convite: stway.com.br/i/CODIGO)
/// Link https do grupo (câmera / WhatsApp): [roomHttpsUrl]
class InviteDeepLinkService extends ChangeNotifier {
  InviteDeepLinkService._();
  static final InviteDeepLinkService instance = InviteDeepLinkService._();

  static const scheme = 'stway';
  static const companionHost = 'companhia';
  static const juntosHost = 'juntos';
  static const roomHost = 'sala';

  /// Link de resgate que o RevenueCat manda depois da compra no site.
  static const webPurchaseHost = 'redeem_web_purchase';

  /// Passe de trilha: alguém com o Peregrino+ liberou uma trilha.
  static const trailGiftHost = 'passe';

  /// Convite para o Casal ou a Família de alguém (functions/family.js).
  static const familyHost = 'familia';

  /// Link pessoal de convite (functions/invite_link.js): 7 letras.
  static const inviteLinkHost = 'i';
  static const inviteLinkBase = 'https://stway.com.br/i';
  static String inviteLinkUrl(String code) =>
      '$inviteLinkBase/${code.trim().toUpperCase()}';

  /// `stway://fornalha` — abre a Fornalha do dia.
  static const fornalhaHost = 'fornalha';

  /// Página do link compartilhado da Fornalha (abre o app ou a loja).
  /// Hosting: `site/abrir/fornalha/` → stway-app.web.app.
  static const fornalhaHttpsUrl = 'https://stway-app.web.app/abrir/fornalha';

  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _sub;

  String? _pendingCompanionCode;
  String? _pendingRoomCode;
  String? _pendingWebPurchaseLink;
  String? _pendingTrailGiftCode;
  String? _pendingFamilyCode;
  String? _pendingPlusCode;
  String? _pendingInviteLinkCode;
  bool _wantJuntosTab = false;
  bool _wantCompanhiaTab = false;
  bool _wantGruposTab = false;
  bool _wantFornalha = false;

  String? get pendingCompanionCode => _pendingCompanionCode;
  String? get pendingRoomCode => _pendingRoomCode;
  String? get pendingTrailGiftCode => _pendingTrailGiftCode;
  String? get pendingFamilyCode => _pendingFamilyCode;

  /// Link pessoal de convite à espera do login. Fica no disco: quem chega
  /// pelo link pode levar dias para criar a conta.
  String? get pendingInviteLinkCode => _pendingInviteLinkCode;
  static const _prefsInviteLink = 'invite_link.pending';

  Future<void> _loadPendingInviteLink() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _pendingInviteLinkCode ??= prefs.getString(_prefsInviteLink);
    } catch (_) {}
  }

  /// Guarda o código do link (deep link ou Install Referrer).
  void holdInviteLinkCode(String code) {
    _pendingInviteLinkCode = code;
    unawaited(
      SharedPreferences.getInstance().then(
        (p) => p.setString(_prefsInviteLink, code),
      ),
    );
    notifyListeners();
  }

  /// O resgate de [code] terminou (atribuído ou recusado de vez): esquece
  /// o código. Se outro link chegou no meio do resgate, ele fica.
  void clearInviteLinkCode([String? code]) {
    if (code != null && _pendingInviteLinkCode != code) return;
    _pendingInviteLinkCode = null;
    unawaited(
      SharedPreferences.getInstance().then((p) => p.remove(_prefsInviteLink)),
    );
  }

  /// Código do link pessoal: `stway://i/CODIGO`, `https://stway.com.br/i/CODIGO`
  /// ou `https://…/abrir/i?c=CODIGO`. Só o alfabeto do link (sem 0/O/1/I).
  static String? extractInviteLinkCode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final uri = Uri.tryParse(raw.trim());
    if (uri == null) return null;
    final segs = _segments(uri);
    String? candidate;
    if (uri.scheme == scheme) {
      if (uri.host.toLowerCase() == inviteLinkHost) {
        candidate = segs.isNotEmpty ? segs.first : _query(uri, 'c');
      }
    } else if (uri.scheme == 'https' || uri.scheme == 'http') {
      final i = segs.indexWhere((s) => s.toLowerCase() == inviteLinkHost);
      if (i >= 0) {
        candidate =
            _query(uri, 'c') ?? (i + 1 < segs.length ? segs[i + 1] : null);
      }
    }
    return cleanInviteLinkCode(candidate);
  }

  static String? cleanInviteLinkCode(String? raw) {
    final code = raw?.trim().toUpperCase() ?? '';
    return RegExp(r'^[A-HJ-NP-Z2-9]{7}$').hasMatch(code) ? code : null;
  }

  /// Código de Peregrino+ digitado sem conta. Fica no disco até o login.
  String? get pendingPlusCode => _pendingPlusCode;
  static const _prefsPlusCode = 'plus_code.pending';

  Future<void> _loadPendingPlusCode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _pendingPlusCode ??= prefs.getString(_prefsPlusCode);
    } catch (_) {}
  }

  void holdPlusCode(String code) {
    _pendingPlusCode = code;
    unawaited(
      SharedPreferences.getInstance().then(
        (p) => p.setString(_prefsPlusCode, code),
      ),
    );
  }

  String? takePendingPlusCode() {
    final code = _pendingPlusCode;
    if (code == null) return null;
    _pendingPlusCode = null;
    unawaited(
      SharedPreferences.getInstance().then((p) => p.remove(_prefsPlusCode)),
    );
    return code;
  }

  /// Código de Peregrino+ (`PLUS-7K4M9Q`) sozinho ou dentro de uma mensagem.
  /// Sozinho, o traço é opcional; na mensagem ele é exigido, para "plus
  /// alguma coisa" não virar código.
  static String? findPlusCode(String? raw) {
    final text = raw?.trim().toUpperCase() ?? '';
    final match =
        RegExp(r'^PLUS[-\s]?([A-HJ-NP-Z2-9]{6})$').firstMatch(text) ??
        RegExp(
          r'(?<![A-Z0-9])PLUS-([A-HJ-NP-Z2-9]{6})(?![A-Z0-9])',
        ).firstMatch(text);
    return match == null ? null : 'PLUS-${match.group(1)}';
  }

  /// Convite de família aberto sem conta: espera o login.
  void holdFamilyCode(String code) {
    _pendingFamilyCode = code;
  }

  /// Guarda um passe digitado ou colado sem conta: o shell resgata depois
  /// do login, como faria com o link.
  void holdTrailGiftCode(String code) {
    _pendingTrailGiftCode = code;
  }

  /// Link do app (só abre com o Stway instalado).
  static String companionUri(String code) =>
      '$scheme://$companionHost/${code.trim().toUpperCase()}';

  /// Link tocável no WhatsApp / QR — convite da Companhia. A página
  /// (`site/abrir/c/`) abre [companionUri] ou leva à Play Store com
  /// `referrer=stway_c=CODIGO`: no Android o convite chega sozinho depois de
  /// instalar (InstallReferrerService).
  static const companionLinkBase = 'https://stway.com.br/c';
  static String companionHttpsUrl(String code) =>
      '$companionLinkBase/${code.trim().toUpperCase()}';

  /// Convite da Companhia que veio da loja (Install Referrer). Fica no disco
  /// até a pessoa entrar e a aba Juntos consumir: criar a conta pode levar
  /// mais de uma abertura.
  static const _prefsCompanion = 'companion_invite.pending';

  /// O app foi instalado por um convite da Companhia (Android).
  void holdCompanionFromInstall(String code) {
    final normalized = cleanCompanionCode(code);
    if (normalized == null) return;
    unawaited(
      SharedPreferences.getInstance().then(
        (p) => p.setString(_prefsCompanion, normalized),
      ),
    );
    offerCompanionCode(normalized);
  }

  Future<void> _loadPendingCompanion() async {
    if (_pendingCompanionCode != null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_prefsCompanion);
      if (code != null) offerCompanionCode(code);
    } catch (_) {}
  }

  /// Código de companhia limpo (4–8 letras e números) ou null.
  static String? cleanCompanionCode(String? raw) {
    final code = raw?.trim().toUpperCase() ?? '';
    return RegExp(r'^[A-Z0-9]{4,8}$').hasMatch(code) ? code : null;
  }

  /// Abre o app na aba Juntos → Companhia (animar / voltar à caminhada).
  static String juntosUri() => '$scheme://$juntosHost';

  /// Link https clicável no WhatsApp — redireciona para [juntosUri].
  /// Hosting: `admin/public/abrir/juntos/` → Firebase Hosting.
  static const juntosHttpsUrl = 'https://trilha-biblia.web.app/abrir/juntos/';

  /// Página que a câmera abre e redireciona para [roomUri].
  /// Hosting: `site/abrir/sala/` → stway-app.web.app.
  static const roomHttpsBase = 'https://stway-app.web.app/abrir/sala';

  static String roomUri(String code) =>
      '$scheme://$roomHost/${code.trim().toUpperCase()}';

  static String roomHttpsUrl(String code) =>
      '$roomHttpsBase?c=${Uri.encodeQueryComponent(code.trim().toUpperCase())}';

  /// Página do passe (WhatsApp): abre [trailGiftUri] ou leva à loja.
  /// Hosting: `site/abrir/passe/` → stway-app.web.app.
  static const trailGiftHttpsBase = 'https://stway-app.web.app/abrir/passe';

  static String trailGiftUri(String code) =>
      '$scheme://$trailGiftHost/${code.trim().toUpperCase()}';

  static String trailGiftHttpsUrl(String code) =>
      '$trailGiftHttpsBase?c=${Uri.encodeQueryComponent(code.trim().toUpperCase())}';

  /// Página do convite de família (WhatsApp): abre [familyUri] ou leva à loja.
  /// Hosting: `site/abrir/familia/` → stway-app.web.app.
  static const familyHttpsBase = 'https://stway-app.web.app/abrir/familia';

  static String familyUri(String code) =>
      '$scheme://$familyHost/${code.trim().toUpperCase()}';

  static String familyHttpsUrl(String code) =>
      '$familyHttpsBase?c=${Uri.encodeQueryComponent(code.trim().toUpperCase())}';

  /// Código em `stway://familia/CODIGO` ou `https://…/abrir/familia?c=`.
  static String? extractFamilyCode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final uri = Uri.tryParse(raw.trim());
    if (uri == null) return null;
    final segs = _segments(uri);
    final query = _query(uri, 'c') ?? _query(uri, 'code');
    String? clean(String? v) {
      final s = (v ?? '').trim().toUpperCase();
      return RegExp(r'^[A-Z0-9]{6}$').hasMatch(s) ? s : null;
    }

    if (uri.scheme == scheme) {
      if (uri.host.toLowerCase() == familyHost) {
        return clean(segs.isNotEmpty ? segs.first : query);
      }
      if (segs.length >= 2 && segs.first.toLowerCase() == familyHost) {
        return clean(segs[1]);
      }
      return null;
    }
    if (uri.scheme == 'https' || uri.scheme == 'http') {
      final i = segs.indexWhere((s) => s.toLowerCase() == familyHost);
      if (i < 0) return null;
      if (query != null && query.isNotEmpty) return clean(query);
      if (i + 1 < segs.length) return clean(segs[i + 1]);
    }
    return null;
  }

  /// Código do passe num texto colado: o link dentro da mensagem do
  /// WhatsApp, ou só as 8 letras. Palavra solta não vira código.
  static String? findTrailGiftCode(String? raw) {
    if (raw == null) return null;
    for (final token in raw.split(RegExp(r'\s+'))) {
      final code = extractTrailGiftCode(token);
      if (code != null) return code;
    }
    final plain = raw.trim().toUpperCase();
    // Só o alfabeto do passe (sem 0/O/1/I): "OBRIGADO" não é código.
    return RegExp(r'^[A-HJ-NP-Z2-9]{8}$').hasMatch(plain) ? plain : null;
  }

  /// Código do passe em `stway://passe/CODIGO` ou `https://…/abrir/passe?c=`.
  static String? extractTrailGiftCode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final uri = Uri.tryParse(raw.trim());
    if (uri == null) return null;
    final segs = _segments(uri);
    final query = _query(uri, 'c') ?? _query(uri, 'code');
    if (uri.scheme == scheme) {
      if (uri.host.toLowerCase() == trailGiftHost) {
        return segs.isNotEmpty
            ? _normalizeCode(segs.first)
            : _normalizeCode(query);
      }
      if (segs.length >= 2 && segs.first.toLowerCase() == trailGiftHost) {
        return _normalizeCode(segs[1]);
      }
      return null;
    }
    if (uri.scheme == 'https' || uri.scheme == 'http') {
      final i = segs.indexWhere((s) => s.toLowerCase() == trailGiftHost);
      if (i < 0) return null;
      if (query != null && query.isNotEmpty) return _normalizeCode(query);
      if (i + 1 < segs.length) return _normalizeCode(segs[i + 1]);
    }
    return null;
  }

  /// Bloco padrão pro fim das mensagens de Animar.
  static String openAppFooter() {
    return '''
Abre o Stway:
$juntosHttpsUrl
'''
        .trim();
  }

  /// Extrai código de URI ou texto solto.
  static String? extractCompanionCode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final text = raw.trim();
    final uri = Uri.tryParse(text);
    // https://stway.com.br/c/CODIGO (link do convite colado).
    if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
      final segs = _segments(uri);
      final i = segs.indexWhere((s) => s.toLowerCase() == 'c');
      if (i >= 0 && i + 1 < segs.length) return _normalizeCode(segs[i + 1]);
    }
    if (uri != null && uri.scheme == scheme) {
      final host = uri.host.toLowerCase();
      if (host == companionHost || host == 'c' || host == 'companion') {
        final fromPath = _segments(uri);
        if (fromPath.isNotEmpty) {
          return _normalizeCode(fromPath.first);
        }
        final q = _query(uri, 'code') ?? _query(uri, 'c');
        return _normalizeCode(q);
      }
      // stway:///companhia/CODE (path-only)
      final segs = _segments(uri);
      if (segs.length >= 2 &&
          (segs.first.toLowerCase() == companionHost ||
              segs.first.toLowerCase() == 'c')) {
        return _normalizeCode(segs[1]);
      }
    }
    return _normalizeCode(text);
  }

  /// Código de grupo em `stway://sala/CODIGO` ou `https://…/abrir/sala?c=CODIGO`.
  static String? extractRoomCode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final uri = Uri.tryParse(raw.trim());
    if (uri == null) return null;

    if (uri.scheme == scheme) {
      final host = uri.host.toLowerCase();
      if (host == roomHost || host == 'grupo' || host == 'room') {
        return _firstPathCode(uri) ??
            _normalizeCode(_query(uri, 'c') ?? _query(uri, 'code'));
      }
      final segs = _segments(uri);
      if (segs.length >= 2 &&
          (segs.first.toLowerCase() == roomHost ||
              segs.first.toLowerCase() == 'grupo')) {
        return _normalizeCode(segs[1]);
      }
      return null;
    }

    if (uri.scheme == 'https' || uri.scheme == 'http') {
      final segs = _segments(uri);
      final salaIndex = segs.indexWhere((s) => s.toLowerCase() == roomHost);
      if (salaIndex < 0) return null;
      final query = _query(uri, 'c') ?? _query(uri, 'code');
      if (query != null && query.isNotEmpty) return _normalizeCode(query);
      if (salaIndex + 1 < segs.length) {
        return _normalizeCode(segs[salaIndex + 1]);
      }
    }
    return null;
  }

  static String? _firstPathCode(Uri uri) {
    final segs = _segments(uri);
    if (segs.isEmpty) return null;
    return _normalizeCode(segs.first);
  }

  /// `%FF` passa no `Uri.tryParse` mas não decodifica: `pathSegments` e
  /// `queryParameters` jogam FormatException. Link torto = sem código.
  static List<String> _segments(Uri uri) {
    try {
      return uri.pathSegments.where((s) => s.isNotEmpty).toList();
    } on FormatException {
      return const [];
    } on ArgumentError {
      return const [];
    }
  }

  static String? _query(Uri uri, String key) {
    try {
      return uri.queryParameters[key];
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }

  static String? _normalizeCode(String? raw) {
    if (raw == null) return null;
    final match = RegExp(
      r'[A-Z0-9]{4,8}',
      caseSensitive: false,
    ).firstMatch(raw.toUpperCase());
    return match?.group(0);
  }

  Future<void> init() async {
    await _loadPendingInviteLink();
    await _loadPendingPlusCode();
    await _loadPendingCompanion();
    try {
      final initial = await _appLinks.getInitialLink();
      if (initial != null) _ingestUri(initial);
    } catch (e) {
      debugPrint('InviteDeepLink initial: $e');
    }
    _sub = _appLinks.uriLinkStream.listen(
      _ingestUri,
      onError: (e) => debugPrint('InviteDeepLink stream: $e'),
    );
  }

  /// Link de fora pode vir torto: nunca derruba o app (era fatal no
  /// Crashlytics — erro no listener do stream não tem quem pegue).
  void _ingestUri(Uri uri) {
    try {
      _ingestUriNow(uri);
    } catch (e) {
      debugPrint('InviteDeepLink ingest: $e');
    }
  }

  void _ingestUriNow(Uri uri) {
    if (uri.scheme == scheme && uri.host.toLowerCase() == webPurchaseHost) {
      _pendingWebPurchaseLink = uri.toString();
      notifyListeners();
      return;
    }
    // Link pessoal antes dos outros: 7 letras passariam por código de
    // companhia.
    final inviteCode = extractInviteLinkCode(uri.toString());
    if (inviteCode != null) {
      holdInviteLinkCode(inviteCode);
      return;
    }
    // Família antes de tudo: o código de 6 letras também passaria por
    // código de companhia.
    final familyCode = extractFamilyCode(uri.toString());
    if (familyCode != null) {
      _pendingFamilyCode = familyCode;
      notifyListeners();
      return;
    }
    // Antes do convite de companhia: sem isto `stway://passe/X` virava
    // código de companhia ("STWAY").
    final giftCode = extractTrailGiftCode(uri.toString());
    if (giftCode != null) {
      _pendingTrailGiftCode = giftCode;
      notifyListeners();
      return;
    }
    final roomCode = extractRoomCode(uri.toString());
    if (roomCode != null) {
      offerRoomCode(roomCode);
      return;
    }
    if (uri.scheme != scheme) return;
    final host = uri.host.toLowerCase();
    // stway://juntos  ou  stway:///juntos
    final pathSegs = _segments(uri);
    final pathFirst = pathSegs.isEmpty ? null : pathSegs.first.toLowerCase();
    if (host == juntosHost || pathFirst == juntosHost) {
      _wantJuntosTab = true;
      _wantCompanhiaTab = true;
      notifyListeners();
      return;
    }
    // Widget da home: só abre o app (não é convite).
    if (host == 'hoje' || host == 'home' || pathFirst == 'hoje') {
      return;
    }
    // Link da Fornalha compartilhado (site/abrir/fornalha). Antes do convite
    // de companhia: "FORNALHA" passaria por código.
    if (host == fornalhaHost || pathFirst == fornalhaHost) {
      _wantFornalha = true;
      notifyListeners();
      return;
    }
    final code = extractCompanionCode(uri.toString());
    if (code == null) return;
    offerCompanionCode(code);
  }

  void offerRoomCode(String code) {
    final normalized = _normalizeCode(code);
    if (normalized == null) return;
    _pendingRoomCode = normalized;
    _wantJuntosTab = true;
    _wantGruposTab = true;
    _wantCompanhiaTab = false;
    notifyListeners();
  }

  void offerCompanionCode(String code) {
    final normalized = _normalizeCode(code);
    if (normalized == null) return;
    _pendingCompanionCode = normalized;
    _wantJuntosTab = true;
    _wantCompanhiaTab = true;
    notifyListeners();
  }

  /// MainShell consome o pedido de abrir a Fornalha.
  bool takeWantFornalha() {
    if (!_wantFornalha) return false;
    _wantFornalha = false;
    return true;
  }

  /// MainShell consome o pedido de abrir a aba Juntos.
  bool takeWantJuntosTab() {
    if (!_wantJuntosTab) return false;
    _wantJuntosTab = false;
    return true;
  }

  /// LeagueScreen consome o pedido de ir em Grupos.
  bool takeWantGruposTab() {
    if (!_wantGruposTab) return false;
    _wantGruposTab = false;
    return true;
  }

  /// LeagueScreen consome o pedido de ir em Companhia.
  bool takeWantCompanhiaTab() {
    if (!_wantCompanhiaTab) return false;
    _wantCompanhiaTab = false;
    return true;
  }

  /// LeagueScreen consome o código de grupo pendente (uma vez).
  String? takePendingRoomCode() {
    final code = _pendingRoomCode;
    _pendingRoomCode = null;
    return code;
  }

  /// MainShell consome o link de resgate da compra no site (uma vez).
  /// Há resgate de compra do site esperando (sem consumir).
  bool get hasPendingWebPurchaseLink => _pendingWebPurchaseLink != null;

  String? takePendingWebPurchaseLink() {
    final link = _pendingWebPurchaseLink;
    _pendingWebPurchaseLink = null;
    return link;
  }

  /// MainShell consome o convite de família pendente (uma vez).
  String? takePendingFamilyCode() {
    final code = _pendingFamilyCode;
    _pendingFamilyCode = null;
    return code;
  }

  /// MainShell consome o passe de trilha pendente (uma vez).
  String? takePendingTrailGiftCode() {
    final code = _pendingTrailGiftCode;
    _pendingTrailGiftCode = null;
    return code;
  }

  /// LeagueScreen consome o código pendente (uma vez).
  String? takePendingCompanionCode() {
    final code = _pendingCompanionCode;
    _pendingCompanionCode = null;
    if (code != null) {
      unawaited(
        SharedPreferences.getInstance().then((p) => p.remove(_prefsCompanion)),
      );
    }
    return code;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
