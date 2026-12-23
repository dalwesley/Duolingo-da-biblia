import 'dart:convert';
import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/season_walk_catalog.dart';
import '../firebase_options.dart';
import '../l10n/l10n_global.dart';
import '../models/caravan_profile_extras.dart';
import '../models/pilgrim_medal_catalog.dart';
import '../models/recognition.dart';
import '../models/room_week.dart';
import '../models/room_plan.dart';
import '../models/study_room.dart';
import '../models/trail_gift.dart';
import '../models/companion_invite.dart';
import '../models/walk_companion.dart';
import '../models/portrait_style.dart';
import '../utils/boot_clock.dart';
import '../utils/quiet_error.dart';
import '../utils/plus_access.dart';
import '../utils/test_device.dart';
import 'analytics_service.dart';
import 'league_service.dart';
import 'progress_service.dart';

/// Jogador real vindo da nuvem (ranking da Caravana).
class CloudPlayer {
  final String uid;
  final String name;
  final int steps;
  final String? lastWalkDate;
  final String? lastSeenDate;
  final String? photoUrl;
  final PortraitStyle portraitStyle;

  /// Passos de cenas novas nesta semana (0 se o doc é de outra semana).
  final int weekSteps;

  /// Passos no começo de hoje (`null` = sem passo hoje).
  final int? dayStartSteps;

  /// Peregrino+ ativo (`users/{uid}.plusActive`, do webhook).
  final bool plus;

  const CloudPlayer({
    required this.uid,
    required this.name,
    required this.steps,
    this.lastWalkDate,
    this.lastSeenDate,
    this.photoUrl,
    this.portraitStyle = PortraitStyle.photo,
    this.weekSteps = 0,
    this.dayStartSteps,
    this.plus = false,
  });

  CloudPlayer withPlus(bool value) => CloudPlayer(
    uid: uid,
    name: name,
    steps: steps,
    lastWalkDate: lastWalkDate,
    lastSeenDate: lastSeenDate,
    photoUrl: photoUrl,
    portraitStyle: portraitStyle,
    weekSteps: weekSteps,
    dayStartSteps: dayStartSteps,
    plus: value,
  );
}

/// O trecho da Caravana do mês que o cartão precisa (ver
/// [BackendService.fetchCaravanWindow]). Listas sem o próprio usuário.
class CaravanWindow {
  /// Quantos do topo vêm numa leitura (os primeiros do cartão).
  static const topFetch = LeagueService.windowSide;

  /// Vizinhos buscados de cada lado (o cartão mostra todos).
  static const neighborFetch = LeagueService.windowSide;

  /// Quem passou por aqui hoje (para os rostos do cartão).
  static const onlineFetch = 12;

  /// Topo, do 1º para baixo.
  final List<CloudPlayer> top;

  /// Logo acima de mim, do mais perto para o mais longe.
  final List<CloudPlayer> above;

  /// Logo abaixo (ou empatado), do mais perto para o mais longe.
  final List<CloudPlayer> below;

  /// Quantos têm mais passos que eu.
  final int ahead;

  /// Quantos estão na Caravana do mês (com o próprio usuário).
  final int total;
  final List<CloudPlayer> online;

  const CaravanWindow({
    required this.top,
    required this.above,
    required this.below,
    required this.ahead,
    required this.total,
    required this.online,
  });
}

/// Pulso da Caminhada coletiva da temporada (`seasonWalks/{id}/walkers`).
class SeasonWalkPulse {
  final int walkers;
  final int walkedToday;

  /// Soma dos dias caminhados por todo mundo.
  final int daysTogether;

  const SeasonWalkPulse({
    required this.walkers,
    required this.walkedToday,
    required this.daysTogether,
  });
}

/// Peregrino que entrou na Caminhada (`seasonWalks/{id}/walkers/{uid}`).
class SeasonWalker {
  final String uid;
  final String name;
  final PortraitStyle portraitStyle;

  /// Doc de origem — passe em `after` para buscar a página seguinte.
  final Object? cursor;

  const SeasonWalker({
    required this.uid,
    required this.name,
    required this.portraitStyle,
    this.cursor,
  });
}

/// Resultado de uma tentativa de login (Google ou Apple).
class AuthSignInResult {
  final bool ok;
  final String? error;
  final String? displayName;
  final String? email;

  const AuthSignInResult({
    required this.ok,
    this.error,
    this.displayName,
    this.email,
  });
}

/// @nodoc Compat — mesmo tipo que [AuthSignInResult].
typedef GoogleSignInResult = AuthSignInResult;

/// Resultado tipado de leitura de `users/{uid}` — não confunde erro com ausência.
class UserBackupResult {
  final Map<String, dynamic>? data;
  final String? error;
  final bool missing;

  const UserBackupResult._({this.data, this.error, this.missing = false});

  const UserBackupResult.found(Map<String, dynamic> data) : this._(data: data);

  const UserBackupResult.missing() : this._(missing: true);

  const UserBackupResult.error(String message) : this._(error: message);

  bool get hasDocument => data != null;
  bool get isError => error != null;
}

/// Backend Firebase. Quando configurado, ativa:
///   - login obrigatório (Google; Apple no iOS)
///   - backup do progresso em `users/{uid}`
///   - liga real em `leagues/{semana}/players/{uid}`
///   - salas privadas em `rooms/{code}`
class BackendService extends ChangeNotifier {
  static const _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  bool _firebaseReady = false;
  bool _available = false;
  bool _initializing = true;
  bool _googleBusy = false;
  bool _googleInitialized = false;
  String? _uid;
  String? lastError;
  DateTime? lastCloudSaveAt;
  Timer? _debounce;
  StreamSubscription<User?>? _authSub;

  /// Foto vinda do Google Sign-In. O Firebase Auth muitas vezes fica sem
  /// `photoURL` quando o login usa só o idToken.
  String? _googlePhotoUrl;
  Future<void>? _silentPhotoRestore;
  Future<void>? _photoPrompt;

  static const _photoCachePrefix = 'account_photo_url_';

  /// Serializa writes; gerações descartam saves obsoletos.
  Future<void> _saveChain = Future<void>.value();
  int _saveGeneration = 0;

  /// Exclusão da conta em andamento: nenhum save sai (o login de
  /// confirmação deixa o app `inactive`, e o flush da casca recriaria
  /// `users/{uid}` depois do delete).
  bool _deleting = false;

  /// Conta que sumiu da nuvem (excluída noutro aparelho): não grava mais.
  String? _goneUid;

  /// A conta da sessão sumiu (excluída noutro aparelho) e o app está
  /// voltando ao login por [onAccountGone]. A splash não segue o caminho
  /// dela por cima. Desliga no próximo login.
  bool accountGone = false;

  /// Quem monta o app liga isto: zera o que a conta excluída deixou na
  /// memória (grupo, dupla, Desafio) e volta ao login, como o sair da conta.
  Future<void> Function()? onAccountGone;

  /// Grupo aberto agora no RoomService (ele se registra aqui). O save só
  /// grava o membro no grupo que ainda estiver aberto na hora.
  String? Function()? liveRoomCode;

  /// Conta cujo `users/{uid}` este aparelho já viu na nuvem (ver
  /// [_hydrateProgress]: doc sumido depois disso = conta excluída).
  static const _keyCloudDocSeen = 'cloud_doc_seen_uid';

  /// Conta em que um visitante entrou e cujo 1º hydrate ainda não deu
  /// certo: a marca de "zerar" da nuvem é adotada mesmo numa nova tentativa
  /// (o 1º hydrate já trocou o dono do espelho e não dá mais para saber
  /// pelo dono que era visitante). Sai quando o hydrate dá certo.
  static const _keyGuestAdoptUid = 'guest_adopt_uid';

  bool get isActive => _available && _uid != null;
  bool get isFirebaseReady => _firebaseReady;
  bool get isInitializing => _initializing;
  bool get isAuthBusy => _googleBusy;
  bool get isGoogleBusy => _googleBusy;
  String? get uid => _uid;

  User? get currentUser =>
      _firebaseReady ? FirebaseAuth.instance.currentUser : null;

  /// Guarda o token FCM em `users/{uid}/private/data` (só o dono lê). O envio do aceno é a
  /// Cloud Function `onCompanionNudge` em `functions/`.
  Future<void> saveFcmToken(String token) async {
    if (!isActive) return;
    try {
      await _db.doc(_privatePath).set({
        'fcmToken': token,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Falha ao salvar token FCM: $e');
    }
  }

  bool get isGoogleSignedIn {
    final user = currentUser;
    if (user == null) return false;
    return user.providerData.any((p) => p.providerId == 'google.com');
  }

  bool get isAppleSignedIn {
    final user = currentUser;
    if (user == null) return false;
    return user.providerData.any((p) => p.providerId == 'apple.com');
  }

  bool get isSignedIn => isGoogleSignedIn || isAppleSignedIn;

  bool get isAnonymous => currentUser?.isAnonymous ?? false;

  String? get userEmail => currentUser?.email;
  String? get userDisplayName => currentUser?.displayName;

  /// Foto da conta: a do Google Sign-In, senão a do Firebase (perfil ou provedor).
  String? get userPhotoUrl {
    final google = _googlePhotoUrl?.trim();
    if (google != null && google.isNotEmpty) return google;
    return _photoUrlOf(currentUser);
  }

  static String? _photoUrlOf(User? user) {
    if (user == null) return null;
    final direct = user.photoURL?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    for (final info in user.providerData) {
      final url = info.photoURL?.trim();
      if (url != null && url.isNotEmpty) return url;
    }
    return null;
  }

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  GoogleSignIn get _google => GoogleSignIn.instance;

  Future<void> init() async {
    _initializing = true;
    lastError = null;
    notifyListeners();
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      _firebaseReady = true;
      BootClock.mark('backend: firebase');
      await AnalyticsService.instance.init();
      await AnalyticsService.instance.setUserId(
        FirebaseAuth.instance.currentUser?.uid,
      );
      BootClock.mark('backend: analytics');
      // Google Sign-In só na hora do botão — não bloqueia cold start autenticado.

      final auth = FirebaseAuth.instance;
      User? user = auth.currentUser;
      // App exige Google — descarta sessão anônima residual.
      if (user != null && user.isAnonymous) {
        await auth.signOut();
        user = null;
      }
      _applyUser(user);
      await _authSub?.cancel();
      _authSub = auth.authStateChanges().listen((u) {
        final wasActive = isActive;
        if (u != null && u.isAnonymous) {
          _applyUser(null);
        } else {
          _applyUser(u);
        }
        if (wasActive != isActive) notifyListeners();
      });
    } catch (e) {
      _firebaseReady = false;
      _available = false;
      _uid = null;
      lastError = e.toString();
      debugPrint('Backend indisponível (modo offline): $e');
    }
    _initializing = false;
    BootClock.mark('backend: pronto');
    notifyListeners();
    unawaited(ensureAccountPhoto());
  }

  /// Tenta reconectar (útil depois de ativar Auth/Firestore no Console).
  Future<void> retry() => init();

  void _applyUser(User? user) {
    // Outra conta (ou nenhuma): a memória não é mais a nuvem desta.
    if (user?.uid != _uid) _hydratedUid = null;
    _uid = user?.uid;
    _available = _uid != null;
    if (_available) {
      lastError = null;
      accountGone = false;
    }
  }

  Future<void> _ensureGoogleSignInInitialized() async {
    if (_googleInitialized) return;
    _authLog(
      'initialize GoogleSignIn serverClientId=${DefaultFirebaseOptions.googleWebClientId}',
    );
    await _google.initialize(
      serverClientId: DefaultFirebaseOptions.googleWebClientId,
    );
    _googleInitialized = true;
    _authLog('GoogleSignIn initialized ok');
  }

  /// Completa a foto da conta quando o Firebase Auth não a trouxe no idToken.
  ///
  /// [allowPrompt] pede a foto ao Google. Só a folha de retrato usa isso:
  /// no arranque a busca fica no cache e no perfil já salvo.
  Future<void> ensureAccountPhoto({bool allowPrompt = false}) {
    if (!isGoogleSignedIn) return Future<void>.value();
    final existing = userPhotoUrl?.trim();
    if (existing != null && existing.isNotEmpty) return Future<void>.value();
    final restore = _silentPhotoRestore ??= _restoreAccountPhoto();
    if (!allowPrompt) return restore;
    return restore.then((_) => _promptForAccountPhoto());
  }

  Future<void> _restoreAccountPhoto() async {
    try {
      final uid = _uid;
      if (uid != null) {
        final cached = await _cachedAccountPhoto(uid);
        if (cached != null) {
          _googlePhotoUrl = cached;
          notifyListeners();
          return;
        }
      }
      final user = currentUser;
      if (user == null) return;
      try {
        await user.reload();
      } catch (e) {
        _authLog('photo reload skipped: $e');
      }
      final refreshed = _photoUrlOf(FirebaseAuth.instance.currentUser);
      if (refreshed == null || refreshed.isEmpty) return;
      await _adoptAccountPhoto(user, refreshed);
    } catch (e) {
      _authLog('photo restore skipped: $e');
    }
  }

  Future<void> _promptForAccountPhoto() {
    final existing = userPhotoUrl?.trim();
    if (existing != null && existing.isNotEmpty) return Future<void>.value();
    return _photoPrompt ??= _fetchGoogleAccountPhoto();
  }

  Future<void> _fetchGoogleAccountPhoto() async {
    try {
      await _ensureGoogleSignInInitialized();
      final pending = _google.attemptLightweightAuthentication();
      if (pending == null) return;
      final account = await pending;
      await _adoptAccountPhoto(currentUser, account?.photoUrl);
    } catch (e) {
      _authLog('photo refresh skipped: $e');
    }
  }

  Future<void> _adoptAccountPhoto(User? user, String? raw) async {
    final photo = raw?.trim();
    if (photo == null || photo.isEmpty) return;
    _googlePhotoUrl = photo;
    notifyListeners();
    final uid = user?.uid ?? _uid;
    if (uid != null) unawaited(_cacheAccountPhoto(uid, photo));
    if (user == null || user.photoURL?.trim() == photo) return;
    try {
      await user.updatePhotoURL(photo);
      await user.reload();
      _authLog('photo synced');
    } catch (e) {
      _authLog('photo sync failed: $e');
    }
    notifyListeners();
  }

  Future<String?> _cachedAccountPhoto(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_photoCachePrefix$uid')?.trim();
    if (raw == null || raw.isEmpty) return null;
    return raw;
  }

  Future<void> _cacheAccountPhoto(String uid, String photo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_photoCachePrefix$uid', photo);
  }

  /// Logs de auth — só em debug (evitar ruído em release).
  static void _authLog(String message) {
    assert(() {
      debugPrint('[STWAY:Auth] $message');
      return true;
    }());
  }

  /// Login nativo com Google + Firebase (idToken).
  /// O SHA real da Play (`45:E8:CB:89…`) precisa estar no Firebase.
  Future<GoogleSignInResult> signInWithGoogle() async {
    _authLog(
      'signIn start firebaseReady=$_firebaseReady '
      'googleInit=$_googleInitialized '
      'currentUid=${Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser?.uid} '
      'project=${DefaultFirebaseOptions.android.projectId}',
    );
    if (!_firebaseReady) {
      await init();
      if (!_firebaseReady) {
        final err = lastError ?? L10n.current.authFirebaseNotReady;
        _authLog('abort: Firebase not ready → $err');
        return GoogleSignInResult(ok: false, error: err);
      }
    }

    if (_googleBusy) {
      _authLog('signIn ignored: already busy');
      return GoogleSignInResult(
        ok: false,
        error: L10n.current.authLoginInProgress,
      );
    }

    if (isGoogleSignedIn) {
      final user = currentUser;
      _authLog('already signed in uid=${user?.uid} — skip authenticate');
      return AuthSignInResult(
        ok: true,
        displayName: user?.displayName,
        email: user?.email,
      );
    }

    _googleBusy = true;
    lastError = null;
    notifyListeners();

    try {
      await _ensureGoogleSignInInitialized();
      // Limpa sessão Google residual (cache de falhas SHA antigas).
      try {
        await _google.signOut();
      } catch (_) {}

      _authLog('calling authenticate()…');
      final googleUser = await _google.authenticate();
      final idToken = googleUser.authentication.idToken;
      _authLog(
        'authenticate ok email=${googleUser.email} '
        'displayName=${googleUser.displayName} '
        'idTokenLen=${idToken?.length ?? 0}',
      );
      if (idToken == null || idToken.isEmpty) {
        final err = L10n.current.authMissingIdToken;
        lastError = err;
        _authLog('fail: empty idToken');
        return GoogleSignInResult(ok: false, error: err);
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final auth = FirebaseAuth.instance;
      final current = auth.currentUser;
      UserCredential cred;

      if (current != null && current.isAnonymous) {
        _authLog('linking credential to anonymous uid=${current.uid}');
        try {
          cred = await _firebaseAuthWithRetry(
            () => current.linkWithCredential(credential),
            label: 'linkWithCredential',
          );
        } on FirebaseAuthException catch (e) {
          if (e.code == 'credential-already-in-use' ||
              e.code == 'email-already-in-use') {
            _authLog('link failed ${e.code} — signInWithCredential instead');
            await _google.signOut();
            cred = await _firebaseAuthWithRetry(
              () => auth.signInWithCredential(credential),
              label: 'signInWithCredential',
            );
          } else {
            rethrow;
          }
        }
      } else {
        _authLog('signInWithCredential…');
        cred = await _firebaseAuthWithRetry(
          () => auth.signInWithCredential(credential),
          label: 'signInWithCredential',
        );
      }

      _applyUser(cred.user);
      await _adoptAccountPhoto(cred.user, googleUser.photoUrl);
      notifyListeners();
      _authLog(
        'success uid=${cred.user?.uid} email=${cred.user?.email} '
        'photo=${googleUser.photoUrl != null} '
        'providers=${cred.user?.providerData.map((p) => p.providerId).toList()}',
      );
      return AuthSignInResult(
        ok: true,
        displayName: cred.user?.displayName ?? googleUser.displayName,
        email: cred.user?.email ?? googleUser.email,
      );
    } on GoogleSignInException catch (e) {
      _authLog(
        'GoogleSignInException code=${e.code.name} '
        'description=${e.description} details=${e.details}',
      );
      if (e.code == GoogleSignInExceptionCode.canceled) {
        lastError = 'Login cancelado. [${e.code.name}] ${e.description ?? ''}'
            .trim();
        return AuthSignInResult(ok: false, error: lastError);
      }
      lastError =
          'Google Sign-In [${e.code.name}]: ${e.description ?? e.code.name}'
          '${e.details != null ? ' (${e.details})' : ''}';
      return AuthSignInResult(ok: false, error: lastError);
    } on FirebaseAuthException catch (e) {
      lastError = _authErrorMessage(e);
      _authLog(
        'FirebaseAuthException code=${e.code} message=${e.message} '
        'plugin=${e.plugin} details=${e.toString()}',
      );
      return AuthSignInResult(ok: false, error: lastError);
    } catch (e, st) {
      lastError = e.toString();
      _authLog('unexpected error: $e\n$st');
      return AuthSignInResult(ok: false, error: lastError);
    } finally {
      _googleBusy = false;
      notifyListeners();
    }
  }

  /// Login com Apple (iOS/macOS) via Firebase Auth provider nativo.
  /// Requer: Sign in with Apple no App ID + provider Apple no Firebase Console.
  Future<AuthSignInResult> signInWithApple() async {
    _authLog(
      'signInWithApple start firebaseReady=$_firebaseReady '
      'currentUid=${Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser?.uid}',
    );
    if (!_firebaseReady) {
      await init();
      if (!_firebaseReady) {
        final err = lastError ?? L10n.current.authFirebaseNotReady;
        _authLog('abort Apple: Firebase not ready → $err');
        return AuthSignInResult(ok: false, error: err);
      }
    }

    if (_googleBusy) {
      _authLog('Apple signIn ignored: already busy');
      return const AuthSignInResult(ok: false, error: 'Login em andamento.');
    }

    if (isAppleSignedIn) {
      final user = currentUser;
      _authLog('already signed in with Apple uid=${user?.uid} — skip');
      return AuthSignInResult(
        ok: true,
        displayName: user?.displayName,
        email: user?.email,
      );
    }

    _googleBusy = true;
    lastError = null;
    notifyListeners();

    try {
      final appleProvider = AppleAuthProvider();
      appleProvider.addScope('email');
      appleProvider.addScope('name');

      final auth = FirebaseAuth.instance;
      final current = auth.currentUser;
      late UserCredential cred;

      if (current != null && current.isAnonymous) {
        _authLog('linking Apple to anonymous uid=${current.uid}');
        try {
          cred = await _firebaseAuthWithRetry(
            () => current.linkWithProvider(appleProvider),
            label: 'linkWithProvider(apple)',
          );
        } on FirebaseAuthException catch (e) {
          if (e.code == 'credential-already-in-use' ||
              e.code == 'email-already-in-use' ||
              e.code == 'provider-already-linked') {
            _authLog('Apple link failed ${e.code} — signInWithProvider');
            cred = await _firebaseAuthWithRetry(
              () => auth.signInWithProvider(appleProvider),
              label: 'signInWithProvider(apple)',
            );
          } else {
            rethrow;
          }
        }
      } else {
        cred = await _firebaseAuthWithRetry(
          () => auth.signInWithProvider(appleProvider),
          label: 'signInWithProvider(apple)',
        );
      }

      _applyUser(cred.user);
      notifyListeners();
      _authLog(
        'Apple success uid=${cred.user?.uid} email=${cred.user?.email} '
        'providers=${cred.user?.providerData.map((p) => p.providerId).toList()}',
      );
      return AuthSignInResult(
        ok: true,
        displayName: cred.user?.displayName,
        email: cred.user?.email,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'canceled' || e.code == 'web-context-canceled') {
        lastError = 'Login com Apple cancelado.';
        _authLog('Apple canceled: ${e.code}');
        return AuthSignInResult(ok: false, error: lastError);
      }
      lastError = _authErrorMessage(e);
      _authLog(
        'Apple FirebaseAuthException code=${e.code} message=${e.message}',
      );
      return AuthSignInResult(ok: false, error: lastError);
    } catch (e, st) {
      lastError = e.toString();
      _authLog('Apple unexpected error: $e\n$st');
      return AuthSignInResult(ok: false, error: lastError);
    } finally {
      _googleBusy = false;
      notifyListeners();
    }
  }

  /// Firebase Auth às vezes falha com reset de conexão (rede transitória).
  static bool _isTransientAuthNetworkError(FirebaseAuthException e) {
    final msg = (e.message ?? '').toLowerCase();
    if (e.code == 'network-request-failed') return true;
    if (e.code != 'unknown' && e.code != 'internal-error') return false;
    return msg.contains('connection reset') ||
        msg.contains('connection refused') ||
        msg.contains('broken pipe') ||
        msg.contains('timed out') ||
        msg.contains('timeout') ||
        msg.contains('i/o error') ||
        msg.contains('failed to connect') ||
        msg.contains('software caused connection abort');
  }

  Future<UserCredential> _firebaseAuthWithRetry(
    Future<UserCredential> Function() action, {
    required String label,
    int maxAttempts = 3,
  }) async {
    FirebaseAuthException? last;
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        _authLog('$label attempt $attempt/$maxAttempts');
        return await action();
      } on FirebaseAuthException catch (e) {
        last = e;
        final retry = _isTransientAuthNetworkError(e) && attempt < maxAttempts;
        _authLog(
          '$label failed attempt=$attempt code=${e.code} '
          'message=${e.message} retry=$retry',
        );
        if (!retry) rethrow;
        final delayMs = 400 * (1 << (attempt - 1)); // 400, 800
        await Future<void>.delayed(Duration(milliseconds: delayMs));
      }
    }
    throw last!;
  }

  /// Encerra a sessão (volta à tela de login).
  Future<bool> signOutGoogle() async {
    if (!_firebaseReady) return false;
    _googleBusy = true;
    notifyListeners();
    try {
      if (_googleInitialized) {
        await _google.signOut();
      }
      await FirebaseAuth.instance.signOut();
      _applyUser(null);
      return true;
    } catch (e) {
      lastError = e.toString();
      return false;
    } finally {
      _googleBusy = false;
      notifyListeners();
    }
  }

  /// Exclui a conta (App Store 5.1.1(v)) e remove o usuário do Auth. A Cloud
  /// Function `onAuthUserDelete` apaga o rastro no Firestore.
  ///
  /// Login de novo só quando precisa: com Apple, sempre (o código do login
  /// revoga o token, exigência da Apple); com Google, só se o Firebase
  /// recusar por sessão antiga (`requires-recent-login`).
  /// `ok: false` sem `error` = a pessoa cancelou o login.
  Future<AuthSignInResult> deleteAccount() async {
    final user = currentUser;
    if (!_firebaseReady || user == null) {
      return AuthSignInResult(
        ok: false,
        error: L10n.current.deleteAccountFailed,
      );
    }
    if (_googleBusy) {
      return AuthSignInResult(
        ok: false,
        error: L10n.current.authLoginInProgress,
      );
    }

    _googleBusy = true;
    lastError = null;
    notifyListeners();

    try {
      final useApple =
          isAppleSignedIn &&
          (!isGoogleSignedIn || defaultTargetPlatform == TargetPlatform.iOS);
      final uid = user.uid;

      // Save pendente recriaria users/{uid} depois do delete. O flag
      // segura também o flush do `inactive` durante o login de confirmação.
      _deleting = true;
      _debounce?.cancel();
      _saveGeneration++;

      if (useApple) {
        final cred = await user.reauthenticateWithProvider(AppleAuthProvider());
        final code = cred.additionalUserInfo?.authorizationCode;
        if (code != null && code.isNotEmpty) {
          try {
            await FirebaseAuth.instance.revokeTokenWithAuthorizationCode(code);
          } catch (e) {
            _authLog('deleteAccount: revoke Apple falhou: $e');
          }
        }
        await user.delete();
      } else {
        try {
          await user.delete();
        } on FirebaseAuthException catch (e) {
          if (e.code != 'requires-recent-login') rethrow;
          _authLog('deleteAccount: sessão antiga — pede o Google de novo');
          if (!await _reauthenticateWithGoogle(user)) {
            lastError = L10n.current.authMissingIdToken;
            return AuthSignInResult(ok: false, error: lastError);
          }
          await user.delete();
        }
      }

      if (_googleInitialized) {
        try {
          await _google.signOut();
        } catch (_) {}
      }
      await FirebaseAuth.instance.signOut();
      _applyUser(null);
      unawaited(AnalyticsService.instance.setUserId(null));
      _authLog('deleteAccount ok uid=$uid');
      return const AuthSignInResult(ok: true);
    } on GoogleSignInException catch (e) {
      _authLog('deleteAccount Google ${e.code.name}');
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const AuthSignInResult(ok: false);
      }
      lastError = L10n.current.deleteAccountFailed;
      return AuthSignInResult(ok: false, error: lastError);
    } on FirebaseAuthException catch (e) {
      _authLog('deleteAccount FirebaseAuthException ${e.code}: ${e.message}');
      if (e.code == 'canceled' || e.code == 'web-context-canceled') {
        return const AuthSignInResult(ok: false);
      }
      lastError = e.code == 'user-mismatch'
          ? L10n.current.deleteAccountWrongUser
          : _authErrorMessage(e);
      return AuthSignInResult(ok: false, error: lastError);
    } catch (e, st) {
      _authLog('deleteAccount unexpected: $e\n$st');
      lastError = L10n.current.deleteAccountFailed;
      return AuthSignInResult(ok: false, error: lastError);
    } finally {
      // Deu certo: a sessão já é nula (isActive falso). Falhou ou
      // cancelou: a conta segue e volta a gravar.
      _deleting = false;
      _googleBusy = false;
      notifyListeners();
    }
  }

  /// Confirma a identidade com o Google. `false` = sem idToken.
  Future<bool> _reauthenticateWithGoogle(User user) async {
    await _ensureGoogleSignInInitialized();
    final googleUser = await _google.authenticate();
    final idToken = googleUser.authentication.idToken;
    if (idToken == null || idToken.isEmpty) return false;
    await user.reauthenticateWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
    return true;
  }

  static String _authErrorMessage(FirebaseAuthException e) {
    final msg = (e.message ?? '').toLowerCase();
    final looksLikeNetwork =
        e.code == 'network-request-failed' ||
        msg.contains('connection reset') ||
        msg.contains('i/o error') ||
        msg.contains('timed out') ||
        msg.contains('timeout') ||
        msg.contains('failed to connect');

    return switch (e.code) {
      'operation-not-allowed' ||
      'admin-restricted-operation' => L10n.current.authEnableProviders,
      'network-request-failed' => L10n.current.authNoInternet,
      'too-many-requests' => L10n.current.authTooManyRequests,
      'user-disabled' => L10n.current.authAccountDisabled,
      'account-exists-with-different-credential' =>
        L10n.current.authAccountExists,
      'invalid-credential' => L10n.current.authInvalidCredential,
      _ when looksLikeNetwork => L10n.current.authNetworkReset,
      _ => L10n.current.authGenericError(e.code, e.message ?? e.code),
    };
  }

  String _todayKey() => DateTime.now().toIso8601String().substring(0, 10);

  static String? _readPhotoUrl(Map<String, dynamic> data) {
    final raw = (data['photoUrl'] as String?)?.trim();
    return (raw != null && raw.isNotEmpty) ? raw : null;
  }

  static PortraitStyle? _readPortraitStyle(Map<String, dynamic> data) {
    final top = PortraitStyleX.tryParse(data['portraitStyle'] as String?);
    if (top != null) return top;
    final settings = data['settings'];
    if (settings is Map) {
      return PortraitStyleX.tryParse(settings['portraitStyle'] as String?);
    }
    return null;
  }

  static String? _readActivityDate(Map<String, dynamic> data, String key) {
    final raw = (data[key] as String?)?.trim();
    if (raw != null && raw.isNotEmpty) return raw;
    if (key == 'lastWalkDate') {
      final legacy = (data['lastPlayedDate'] as String?)?.trim();
      if (legacy != null && legacy.isNotEmpty) return legacy;
      final roomWalk = (data['lastWalk'] as String?)?.trim();
      if (roomWalk != null && roomWalk.isNotEmpty) return roomWalk;
    }
    return null;
  }

  // Selo de apoiador (`users/{uid}.supporter`): quem grava é só o webhook
  // do RevenueCat (functions/revenuecat.js). As rules barram o cliente —
  // não há escrita deste campo no app.

  /// Doc só do dono (regra: lê e grava só o próprio uid). Tudo que é
  /// pessoal mora aqui; `users/{uid}` fica com o que perfil e rankings usam.
  String get _privatePath => 'users/$_uid/private/data';

  /// Campos que nunca ficam em `users/{uid}` (lido por qualquer peregrino).
  static const privateKeys = {
    'email',
    'sceneExits',
    'fcmToken',
    'fcmTokenUpdatedAt',
    'authProvider',
    'missionReflections',
    'mistakeQuestionIds',
    'mistakeAnswers',
    'usedQuestionIds',
    'answerCorrect',
    'answerTotal',
    'trailAnswerCorrect',
    'trailAnswerTotal',
    'domainAnswerCorrect',
    'domainAnswerTotal',
    'weekAnswerCorrect',
    'weekAnswerTotal',
    'bibleChapterReadOn',
    'missionCompletedOn',
    'sceneHours',
    'postcardsOn',
    'postcardRefs',
    'giftedTrails',
    'borrowedMissions',
    'trailClaimed',
    'weeklyReviewsDone',
    'memoryScores',
    'bibleBookmarks',
    'bibleNotes',
    'sharedVerses',
    'lifeChallengesDone',
    'settings',
    'bibleReadingPlan',
    'companionCodes',
    'activeRoomCode',
    // Junto com o código, no mesmo doc: código e marca gravam juntos (um
    // save que falha num doc não deixa a marca nova com o código velho).
    // Doc antigo com a marca no público: a leitura junta os dois docs
    // (privado por cima) e ela ainda vale até o próximo save.
    'activeRoomCodeAt',
    'claimedReferralRewards',
    'firstOpenAtMs',
    // Só o próprio aparelho usa; no público pesavam (lista por cena).
    // A regra ainda não recusa estes no público: a 1.0.49 os grava lá.
    'rankedScenes',
    'sceneLastDoneOn',
    'listEdits',
    // Registro das cenas novas (passos recontados no servidor).
    'sceneLog',
    'lastFornalhaDay',
    'fornalhaPaidDays',
    'yearReviewOpenedOn',
  };

  /// Separa o payload: privado vai para [_privatePath]; o público ganha
  /// só os resumos que outros veem (contagem de reflexões, retrato).
  static ({Map<String, dynamic> public, Map<String, dynamic> private})
  splitPayload(Map<String, dynamic> full) {
    final public = <String, dynamic>{};
    final private = <String, dynamic>{};
    for (final e in full.entries) {
      (privateKeys.contains(e.key) ? private : public)[e.key] = e.value;
    }
    // Marca do "Apagar progresso" nos dois: o gatilho do servidor
    // (onProgressScenes) roda no privado e zera o registro da Caravana.
    if (full['progressEpoch'] != null) {
      private['progressEpoch'] = full['progressEpoch'];
    }
    final reflections = full['missionReflections'];
    if (reflections is Map) public['reflectionCount'] = reflections.length;
    final settings = full['settings'];
    if (settings is Map && settings['portraitStyle'] != null) {
      public['portraitStyle'] = settings['portraitStyle'];
    }
    // Capa do perfil: os outros veem a pintura escolhida ('' = automática).
    if (settings is Map && settings.containsKey('coverScene')) {
      public['coverScene'] = settings['coverScene'] ?? '';
    }
    // Meu estudo / Na Palavra: só o resumo, e só com o olho aberto.
    for (final e in CaravanProfileExtras.publicSummary(full).entries) {
      if (e.value != null) public[e.key] = e.value;
    }
    return (public: public, private: private);
  }

  /// Grava o progresso: primeiro o privado; só depois de ele dar certo o
  /// público apaga as cópias antigas desses campos. Dado pessoal nunca vai
  /// para o público (qualquer peregrino lê esse doc; a regra recusa): se o
  /// privado falhar, ele espera o próximo save.
  /// Avisa uma vez por sessão quando o doc chega perto do limite do
  /// Firestore (1 MiB): depois disso todo save falharia calado.
  static bool _sizeWarned = false;

  static void _warnIfLarge(
    Map<String, dynamic> pub,
    Map<String, dynamic> priv,
  ) {
    if (_sizeWarned) return;
    int bytes(Map<String, dynamic> m) =>
        utf8.encode(jsonEncode(m, toEncodable: (_) => null)).length;
    try {
      final p = bytes(pub);
      final q = bytes(priv);
      if (p < 300 * 1024 && q < 600 * 1024) return;
      _sizeWarned = true;
      quietError(
        StateError(
          'doc do usuário grande: público ${p ~/ 1024} KB, '
          'privado ${q ~/ 1024} KB',
        ),
        StackTrace.current,
        'sync:doc-size',
      );
    } catch (_) {
      // Medir é só aviso.
    }
  }

  Future<void> _writeUserDocs(Map<String, dynamic> full) async {
    final split = splitPayload(full);
    _warnIfLarge(split.public, split.private);
    // giftedTrails não sobe no private: a regra trava o campo (legado) e
    // o mapa vivo mora em users/{uid}/giftedTrails/{slug} no resgate.
    final private = Map<String, dynamic>.from(split.private)
      ..remove('giftedTrails');
    var privateOk = false;
    try {
      // mergeFields: cada campo do payload troca inteiro (um item apagado
      // dentro de um mapa some na nuvem também); os outros campos do doc
      // (token de push, listas de espera) ficam.
      await _db
          .doc(_privatePath)
          .set(private, SetOptions(mergeFields: private.keys.toList()))
          .timeout(const Duration(seconds: 12));
      privateOk = true;
    } catch (e) {
      _authLog('save private FAILED uid=$_uid: $e');
    }
    // Dado pessoal nunca cai no público (qualquer peregrino lê esse doc;
    // a regra recusa). Sem o privado, ele espera o próximo save.
    // Sem o privado, as cópias antigas ficam onde estão (nada se perde) e
    // o pessoal espera o próximo save.
    // Resumo de seção escondida sai do público (o olho fechou).
    final hiddenSummary = {
      for (final k in [
        ...CaravanProfileExtras.studyKeys,
        CaravanProfileExtras.wordKey,
      ])
        if (!split.public.containsKey(k)) k: FieldValue.delete(),
    };
    final public = privateOk
        ? {
            ...split.public,
            ...hiddenSummary,
            for (final k in privateKeys) k: FieldValue.delete(),
          }
        : {...split.public, ...hiddenSummary};
    await _db
        .doc('users/$_uid')
        .set(public, SetOptions(mergeFields: public.keys.toList()))
        .timeout(const Duration(seconds: 12));
  }

  /// "Quero ser avisado" do que ainda não abriu (`groups`, `companion`,
  /// `challenge`, `explore`): guarda `{feature}WaitlistAt` no doc privado,
  /// para avisar quem pediu quando abrir. [picks] (só `explore`) guarda as
  /// ferramentas marcadas em `{feature}Picks`.
  Future<bool> joinWaitlist(
    String feature, {
    List<String> picks = const [],
  }) async {
    if (!isActive) return false;
    try {
      await _db.doc(_privatePath).set({
        '${feature}WaitlistAt': FieldValue.serverTimestamp(),
        if (picks.isNotEmpty) '${feature}Picks': FieldValue.arrayUnion(picks),
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('Falha ao entrar na lista de espera ($feature): $e');
      return false;
    }
  }

  /// Valor estável no doc público (`android` / `ios` / …) — igual ao
  /// `platform` dos relatos do app, para o painel de Suporte.
  static String cloudPlatform() {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 'ios',
      TargetPlatform.android => 'android',
      TargetPlatform.macOS => 'macos',
      TargetPlatform.windows => 'windows',
      TargetPlatform.linux => 'linux',
      TargetPlatform.fuchsia => 'fuchsia',
    };
  }

  /// Versão do app no doc público — painel de Suporte (igual aos relatos).
  Future<Map<String, dynamic>> _payload(
    ProgressService p, {
    LeagueService? league,
  }) async {
    final user = currentUser;
    final info = await PackageInfo.fromPlatform();
    return {
      ...p.toCloudMap(),
      if (league != null) ...league.toCloudMap(),
      'lastSeenDate': _todayKey(),
      'platform': cloudPlatform(),
      'appVersion': info.version,
      'buildNumber': info.buildNumber,
      'email': user?.email,
      if (userPhotoUrl != null) 'photoUrl': userPhotoUrl,
      'authProvider': isAppleSignedIn
          ? 'apple'
          : isGoogleSignedIn
          ? 'google'
          : 'unknown',
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Backup imediato + publicação nos rankings semanal, mensal e geral
  /// (e na sala ativa, se houver).
  Future<bool> saveNow(
    ProgressService progress,
    String week, {
    String? roomCode,
    LeagueService? league,
  }) async {
    if (!isActive) {
      _authLog('saveNow skipped — backend inactive');
      return false;
    }
    if (!progress.canPersistCloud) {
      _authLog('saveNow skipped — cloud not hydrated yet');
      return false;
    }
    if (_deleting || (_goneUid != null && _goneUid == _uid)) {
      _authLog('saveNow skipped — account being deleted / gone');
      return false;
    }

    final generation = ++_saveGeneration;
    final completer = Completer<bool>();
    _saveChain = _saveChain
        .then((_) async {
          if (generation != _saveGeneration) {
            _authLog('saveNow skipped — superseded gen=$generation');
            completer.complete(false);
            return;
          }
          final ok = await _saveNowBody(
            progress,
            week,
            roomCode: roomCode,
            league: league,
            generation: generation,
          );
          completer.complete(ok);
        })
        .catchError((Object e, StackTrace st) {
          _authLog('saveNow chain error: $e\n$st');
          if (!completer.isCompleted) completer.complete(false);
        });
    return completer.future;
  }

  Future<bool> _saveNowBody(
    ProgressService progress,
    String week, {
    String? roomCode,
    LeagueService? league,
    required int generation,
  }) async {
    if (!isActive || !progress.canPersistCloud || _deleting) return false;
    if (generation != _saveGeneration) return false;

    // Evita gravar placeholder se a conta Google tem nome.
    if (ProgressService.isPlaceholderUserName(progress.userName)) {
      await progress.ensureUserNameFromAuth(userDisplayName);
    }

    // Espelho local ANTES da nuvem — sobrevive a kill/hot restart.
    progress.bindCacheUid(_uid);
    await progress.persistLocalCache();

    if (generation != _saveGeneration || _deleting) return false;

    try {
      // 1) Progresso do usuário — nunca depende do ranking.
      // Timeout evita travar a cadeia _saveChain (e a aba Caravana) se a
      // rede/Firestore não responde.
      await _writeUserDocs(await _payload(progress, league: league));
      unawaited(_markCloudDocSeen());
      if (generation != _saveGeneration) return false;
      lastCloudSaveAt = DateTime.now();
      // Não notifyListeners aqui — evita refresh em cascata (companions).
      _authLog(
        'saveNow user ok uid=$_uid week=$week '
        'steps=${progress.steps} streak=${progress.streak} '
        'missions=${progress.completedMissions.length} '
        'weeklySteps=${progress.weeklySteps} '
        'weeklyWeek=${progress.weeklyWeek} '
        'playDates=${progress.playDates.length} '
        'lastPlayed=${progress.lastPlayedDate}',
      );
    } on TimeoutException catch (e) {
      _authLog('saveNow USER TIMEOUT uid=$_uid: $e');
      debugPrint('Timeout ao salvar progresso na nuvem: $e');
      return false;
    } catch (e) {
      _authLog('saveNow USER FAILED uid=$_uid: $e');
      debugPrint('Falha ao salvar progresso na nuvem: $e');
      return false;
    }

    // 2) Rankings — best-effort. Um doc recusado não pode derrubar os outros.
    // Robô de teste automático não entra em placar nenhum.
    if (await TestDevice.isTestLab()) return true;
    final rankingWeek = _rankingWeekKey(progress, week);
    final rankingMonth = progress.monthlyMonth ?? LeagueService.monthKey();
    final today = _todayKey();
    final tier = (league?.tierIndex ?? 0).clamp(0, 4);
    final portraitStyle = progress.settings.portraitStyle;
    await _putRankingDoc(
      'monthlyLeagues/$rankingMonth/players/$_uid',
      _rankingPayload(
        name: progress.publicUserName,
        score: progress.monthlySteps,
        lastWalkDate: progress.lastWalkedDate,
        lastSeenDate: today,
        portraitStyle: portraitStyle,
        // Semana e começo do dia: a Caravana mostra quem subiu hoje e
        // quem mais somou na semana sem um segundo ranking.
        extra: {
          'tier': tier,
          'week': rankingWeek,
          'weekXp': progress.weeklySteps,
          if (progress.monthDayKey != null) ...{
            'dayKey': progress.monthDayKey,
            'dayStartXp': progress.monthDayStartSteps,
          },
        },
      ),
    );
    await _putRankingDoc(
      'overallPlayers/$_uid',
      _rankingPayload(
        name: progress.publicUserName,
        score: progress.steps,
        lastWalkDate: progress.lastWalkedDate,
        lastSeenDate: today,
        portraitStyle: portraitStyle,
      ),
    );
    // Caminhada coletiva: um doc por peregrino que entrou, para a Caravana
    // contar quem está junto e quem caminhou hoje.
    // A que acabou há pouco ainda sobe dia atrasado (a Home já conta até a
    // próxima).
    for (final walk in [
      SeasonWalkCatalog.current(),
      ?SeasonWalkCatalog.justEnded(),
    ]) {
      if (!progress.hasJoinedWalk(walk.id)) continue;
      final dates = [...progress.walkDatesFor(walk.id)]..sort();
      await _putRankingDoc('seasonWalks/${walk.id}/walkers/$_uid', {
        'uid': _uid,
        'name': progress.publicUserName,
        'portraitStyle': portraitStyle.storageKey,
        'days': dates.length,
        'lastDay': dates.isEmpty ? null : dates.last,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    // Só o grupo que o RoomService tem aberto agora. O código do progresso
    // (ou o que quem agendou viu) pode ser velho (saída noutro aparelho,
    // conta anterior) e recriaria o membro num grupo de que a pessoa saiu.
    final live = liveRoomCode;
    final effectiveRoom = live == null || roomCode == live() ? roomCode : null;
    if (effectiveRoom != null && effectiveRoom.isNotEmpty) {
      await _putRankingDoc('rooms/$effectiveRoom/members/$_uid', {
        ..._rankingPayload(
          name: progress.publicUserName,
          score: progress.weeklySteps,
          lastWalkDate: progress.lastWalkedDate,
          lastSeenDate: today,
          portraitStyle: portraitStyle,
          extra: {
            'lastWalk': progress.lastPlayedDate,
            'week': _rankingWeekKey(progress, LeagueService.weekKey()),
            'weekDays': roomWeekDays(progress.playDates),
          },
        ),
      }, merge: true);
    }
    return true;
  }

  static final _ymd = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// A regra exige que o path da semana == users/{uid}.weeklyWeek.
  String _rankingWeekKey(ProgressService progress, String fallback) {
    final w = progress.weeklyWeek;
    if (w != null && _ymd.hasMatch(w)) return w;
    return fallback;
  }

  Map<String, dynamic> _rankingPayload({
    required String name,
    required int score,
    required String? lastWalkDate,
    required String lastSeenDate,
    PortraitStyle portraitStyle = PortraitStyle.photo,
    Map<String, dynamic> extra = const {},
  }) {
    final photo = userPhotoUrl?.trim();
    return {
      'name': name,
      'xp': score,
      'steps': score,
      'lastWalkDate': lastWalkDate,
      'lastSeenDate': lastSeenDate,
      if (photo != null && photo.isNotEmpty) 'photoUrl': photo,
      'portraitStyle': portraitStyle.storageKey,
      'updatedAt': FieldValue.serverTimestamp(),
      ...extra,
    };
  }

  Future<void> _putRankingDoc(
    String path,
    Map<String, dynamic> data, {
    bool merge = false,
  }) async {
    try {
      await _db
          .doc(path)
          .set(data, merge ? SetOptions(merge: true) : SetOptions(merge: false))
          .timeout(const Duration(seconds: 12));
    } on TimeoutException catch (e) {
      _authLog('saveNow ranking TIMEOUT $path: $e');
      debugPrint('Timeout ao salvar ranking $path: $e');
    } catch (e) {
      _authLog('saveNow ranking FAILED $path: $e');
      debugPrint('Falha ao salvar ranking $path: $e');
    }
  }

  /// Resultado de [hydrateProgress].
  /// - [fromCloud]: doc `users/{uid}` aplicado
  /// - [fromLegacy]: migração local
  /// - [empty]: sem nuvem nem legado (usuário novo)
  /// - [failed]: erro — NÃO deve sobrescrever a nuvem com defaults
  static const hydrateFromCloud = 'cloud';
  static const hydrateFromLegacy = 'legacy';
  static const hydrateEmpty = 'empty';
  static const hydrateFailed = 'failed';

  /// Conta cuja nuvem já foi aplicada nesta sessão. Um pull de volta ao
  /// app que falha não pode calar todo save seguinte: a guarda de não
  /// sobrescrever a nuvem só vale antes do primeiro hydrate.
  String? _hydratedUid;

  /// Falha no hydrate: só volta a gravar se esta mesma conta já hidratou.
  void _restoreCloudReadyAfterFailure(ProgressService progress) {
    if (_hydratedUid != null && _hydratedUid == _uid) {
      progress.markCloudHydrated();
      _authLog('hydrate FAILED but session already hydrated — saves on');
    } else {
      progress.markCloudNotReady();
    }
  }

  /// Re-lê a nuvem (ex.: app voltou ao foreground / abriu a jornada) e, se
  /// mesclou com sucesso, agenda um save para os aparelhos convergirem.
  Future<String> pullLatestProgress(
    ProgressService progress, {
    LeagueService? league,
    String? roomCode,
  }) async {
    final result = await hydrateProgress(progress, league: league);
    if (result == hydrateFromCloud || result == hydrateFromLegacy) {
      scheduleSave(
        progress,
        LeagueService.weekKey(),
        roomCode: roomCode,
        league: league,
      );
    }
    return result;
  }

  /// Carrega o progresso do Firebase (fonte da verdade) para a memória da sessão.
  /// Se a nuvem estiver vazia, tenta migrar dados legados do aparelho uma vez.
  /// Retorna um dos códigos [hydrateFromCloud]/[hydrateFailed].
  Future<String> hydrateProgress(
    ProgressService progress, {
    LeagueService? league,
  }) async {
    final result = await _hydrateProgress(progress, league: league);
    if (result != hydrateFailed) await _clearGuestAdopt();
    if (result != hydrateFailed) {
      // Conta nova saía com firstOpenDate nulo na nuvem (a coorte do
      // aparelho se perdia no login). Usa o dia em que a conta nasceu.
      final created = currentUser?.metadata.creationTime;
      if (progress.ensureFirstOpenDate(created) && progress.canPersistCloud) {
        scheduleSave(progress, LeagueService.weekKey(), league: league);
      }
    }
    return result;
  }

  Future<String> _hydrateProgress(
    ProgressService progress, {
    LeagueService? league,
  }) async {
    if (!isActive) {
      progress.markCloudNotReady();
      return hydrateFailed;
    }
    // Quem era dono da memória antes deste hydrate (visitante adotado?).
    final previousOwner = progress.cacheUid;
    // Visitante entrando: marca guardada até um hydrate dar certo. Com o
    // 1º falhando, o dono já é esta conta e a nova tentativa (ou o próximo
    // arranque) ainda precisa saber que a memória era do visitante.
    final wasGuest = await _guestAdoptPending(previousOwner);
    progress.bindCacheUid(_uid);
    progress.markCloudNotReady();
    try {
      BootClock.mark('hydrate: começa');
      // Passes junto com o backup: em série eram mais uma ida à rede
      // segurando a splash. Não lança (falha vira lista vazia).
      final giftedRead = fetchGiftedTrails();
      final backup = await fetchBackupResult();
      BootClock.mark('hydrate: backup da nuvem');
      if (backup.isError) {
        _authLog('hydrate FAILED (fetch error): ${backup.error}');
        // Tenta espelho local da MESMA conta — não marca ready para nuvem.
        final local = await progress.readLocalCache(forUid: _uid);
        if (local != null) {
          await progress.applyFromCloud(local);
          await progress.ensureUserNameFromAuth(userDisplayName);
          _authLog(
            'hydrate FAILED but restored local cache '
            'missions=${progress.completedMissions.length}',
          );
        }
        // Sem markCloudHydrated (primeiro hydrate) — impede wipe na nuvem.
        _restoreCloudReadyAfterFailure(progress);
        return hydrateFailed;
      }

      if (backup.hasDocument) {
        final data = backup.data!;
        _authLog(
          'hydrate cloud keys=${data.keys.length} '
          'steps=${data['steps'] ?? data['xp']} '
          'streak=${data['streak']} '
          'missions=${(data['completedMissions'] as List?)?.length ?? 0} '
          'weeklySteps=${data['weeklySteps'] ?? data['weeklyXp']} '
          'weeklyWeek=${data['weeklyWeek']} '
          'lastPlayed=${data['lastPlayedDate']} '
          'userName=${data['userName']}',
        );
        // Visitante entrando numa conta com nuvem: a marca de "zerar" dele
        // não decide contra a da conta.
        if (wasGuest) progress.adoptCloudEpoch(data);
        await progress.applyFromCloud(data);
        BootClock.mark('hydrate: aplicou nuvem');
        // Se a nuvem veio vazia/atrasada, recupera espelho local mais rico (mesmo uid).
        final local = await progress.readLocalCache(forUid: _uid);
        if (local != null && _localCacheRicher(local, progress)) {
          _authLog(
            'hydrate: merging richer local cache '
            '(local missions=${(local['completedMissions'] as List?)?.length ?? 0} '
            'steps=${local['steps'] ?? local['xp']})',
          );
          await progress.applyFromCloud(local);
        } else if (local != null) {
          // Favorito ou erro mexido sem rede que não subiu antes de fechar.
          progress.mergeItemListsFromCache(local);
        }
        // Entitlements de passe (subcoleção): o private legado pode ter
        // a cópia antiga; a subcoleção é a fonte que o cliente não forja.
        BootClock.mark('hydrate: cache local');
        final gifted = await giftedRead;
        BootClock.mark('hydrate: passes');
        if (gifted.isNotEmpty) {
          progress.giftedTrails = {...gifted, ...progress.giftedTrails};
        }
        if (league != null) await league.applyFromCloud(data);
        BootClock.mark('hydrate: liga');
        await progress.clearLegacyLocalPrefs();
        await progress.persistLocalCache();
        BootClock.mark('hydrate: gravou local');
        final restored = await progress.ensureUserNameFromAuth(userDisplayName);
        progress.markCloudHydrated();
        _hydratedUid = _uid;
        unawaited(_markCloudDocSeen());
        _authLog(
          'hydrate ok steps=${progress.steps} streak=${progress.streak} '
          'missions=${progress.completedMissions.length} '
          'weeklySteps=${progress.weeklySteps} week=${progress.weeklyWeek} '
          'playDates=${progress.playDates.length} '
          'userName=${progress.userName}'
          '${restored ? ' (restored from Google)' : ''}',
        );
        return hydrateFromCloud;
      }

      // A nuvem desta conta já existiu (vista neste aparelho) e sumiu: a
      // conta foi excluída noutro aparelho. Tratar como conta nova
      // recriaria `users/{uid}` com o espelho local.
      // Só com a resposta do servidor: leitura do cache (offline) dizendo
      // "não existe" apagaria o espelho de uma conta viva.
      // Excluindo a conta neste aparelho: a tela de configurações já leva
      // ao login (sem isso, duas idas e dois resets).
      if (_deleting) {
        progress.markCloudNotReady();
        return hydrateFailed;
      }
      if (await _cloudDocSeenBefore() && await _cloudDocGoneOnServer()) {
        _authLog('hydrate: cloud doc gone for uid=$_uid — account deleted');
        await _dropDeletedAccount(progress);
        return hydrateFailed;
      }
      _authLog('hydrate: no cloud doc — trying local cache / legacy');
      final local = await progress.readLocalCache(forUid: _uid);
      if (local != null) {
        await progress.applyFromCloud(local);
        await progress.ensureUserNameFromAuth(userDisplayName);
        progress.markCloudHydrated();
        _hydratedUid = _uid;
        _authLog(
          'hydrate local-cache ok steps=${progress.steps} '
          'missions=${progress.completedMissions.length}',
        );
        return hydrateFromLegacy;
      }
      // Conta nova depois da 1ª cena sem login: o que o visitante andou
      // vira desta conta. Antes do legado — o legado só lê as prefs antigas
      // e apagaria a cena da memória.
      final guest = await progress.readLocalCache(
        forUid: ProgressService.guestCacheUid,
      );
      if (guest != null) {
        await progress.applyFromCloud(guest);
        await progress.ensureUserNameFromAuth(userDisplayName);
        progress.markCloudHydrated();
        _hydratedUid = _uid;
        _authLog(
          'hydrate guest ok steps=${progress.steps} '
          'missions=${progress.completedMissions.length}',
        );
        return hydrateFromLegacy;
      }
      final legacy = await progress.readLegacyLocalSnapshot();
      if (legacy != null) {
        await progress.applyFromCloud(legacy);
        await progress.ensureUserNameFromAuth(userDisplayName);
        progress.markCloudHydrated();
        _hydratedUid = _uid;
        _authLog(
          'hydrate legacy ok steps=${progress.steps} '
          'missions=${progress.completedMissions.length} '
          'userName=${progress.userName}',
        );
        return hydrateFromLegacy;
      }
      // Conta nova sem nada: a memória pode ser de outra conta (trocou sem
      // passar pelo sair). Zera antes de liberar o save, senão o andar da
      // conta anterior nasce nesta.
      if (previousOwner != null && previousOwner != _uid && !wasGuest) {
        _authLog('hydrate empty: memory of another account — reset');
        await progress.resetMemoryToDefaults();
        progress.bindCacheUid(_uid);
      }
      await progress.ensureUserNameFromAuth(userDisplayName);
      progress.markCloudHydrated(); // usuário novo — defaults ok para gravar
      _hydratedUid = _uid;
      return hydrateEmpty;
    } catch (e, st) {
      _authLog('hydrate FAILED: $e\n$st');
      debugPrint('Falha ao hidratar progresso: $e');
      try {
        final local = await progress.readLocalCache(forUid: _uid);
        if (local != null) {
          await progress.applyFromCloud(local);
          _authLog(
            'hydrate FAILED but restored local cache '
            'missions=${progress.completedMissions.length}',
          );
        }
      } catch (e2, st2) {
        quietError(e2, st2, 'sync:hydrate-restore-local');
      }
      _restoreCloudReadyAfterFailure(progress);
      return hydrateFailed;
    }
  }

  /// true = a memória deste hydrate era do visitante: agora (dono
  /// [ProgressService.guestCacheUid]) ou num hydrate anterior desta conta
  /// que falhou (marca no aparelho).
  Future<bool> _guestAdoptPending(String? previousOwner) async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (previousOwner == ProgressService.guestCacheUid) {
        await prefs.setString(_keyGuestAdoptUid, uid);
        return true;
      }
      return prefs.getString(_keyGuestAdoptUid) == uid;
    } catch (_) {
      return previousOwner == ProgressService.guestCacheUid;
    }
  }

  Future<void> _clearGuestAdopt() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyGuestAdoptUid);
    } catch (_) {}
  }

  Future<void> _markCloudDocSeen() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_keyCloudDocSeen) == uid) return;
      await prefs.setString(_keyCloudDocSeen, uid);
    } catch (_) {
      // Só marca; o pior caso é tratar como conta nova (como antes).
    }
  }

  Future<bool> _cloudDocSeenBefore() async {
    final uid = _uid;
    if (uid == null) return false;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCloudDocSeen) == uid;
  }

  /// `users/{uid}` confirmado ausente no servidor (não no cache). Erro de
  /// rede: false (não dá para saber; segue como antes).
  Future<bool> _cloudDocGoneOnServer() async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      final snap = await _db
          .doc('users/$uid')
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 10));
      return !snap.exists && !snap.metadata.isFromCache;
    } catch (_) {
      return false;
    }
  }

  /// Conta excluída noutro aparelho: para de gravar, apaga o espelho dela
  /// e sai da sessão (o token do Auth ainda vale até 1 h depois do delete).
  Future<void> _dropDeletedAccount(ProgressService progress) async {
    final uid = _uid;
    _goneUid = uid;
    _hydratedUid = null;
    _debounce?.cancel();
    _saveGeneration++;
    progress.markCloudNotReady();
    accountGone = true;
    try {
      await progress.clearLocalCache();
      // O andar da conta excluída sai da memória: o visitante (ou a
      // próxima conta) não o herda.
      await progress.resetMemoryToDefaults();
      progress.bindCacheUid(null);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyCloudDocSeen);
      await prefs.remove(_keyGuestAdoptUid);
    } catch (e, st) {
      quietError(e, st, 'sync:account-gone');
    }
    try {
      if (_googleInitialized) await _google.signOut();
    } catch (_) {}
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      _authLog('account gone: signOut falhou: $e');
    }
    _applyUser(null);
    unawaited(AnalyticsService.instance.setUserId(null));
    notifyListeners();
    // Grupo, dupla, Desafio e a tela: o mesmo caminho do sair da conta.
    final leave = onAccountGone;
    if (leave != null) {
      unawaited(
        leave().catchError(
          (Object e, StackTrace st) => quietError(e, st, 'sync:account-gone'),
        ),
      );
    }
  }

  /// Meu doc de membro em `rooms/{code}` existe no servidor? null = não
  /// deu para saber (rede): quem chama não tira ninguém do grupo assim.
  Future<bool?> roomMemberExists(String code) async {
    if (!isActive) return null;
    final normalized = code.trim().toUpperCase();
    try {
      final doc = await _db
          .doc('rooms/$normalized/members/$_uid')
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 10));
      return doc.exists;
    } catch (e) {
      debugPrint('Falha ao conferir membro do grupo: $e');
      return null;
    }
  }

  /// Cache local tem mais progresso que o estado atual (nuvem vazia/atrasada).
  bool _localCacheRicher(Map<String, dynamic> local, ProgressService progress) {
    final localSteps =
        (local['steps'] as num?)?.toInt() ??
        (local['xp'] as num?)?.toInt() ??
        0;
    final localMissions = (local['completedMissions'] as List?)?.length ?? 0;
    final localPlays = (local['playDates'] as List?)?.length ?? 0;
    if (localMissions > progress.completedMissions.length) return true;
    if (localSteps > progress.steps) return true;
    if (localPlays > progress.playDates.length) return true;
    final localLast = (local['lastPlayedDate'] as String?)?.trim();
    if ((localLast != null && localLast.isNotEmpty) &&
        (progress.lastPlayedDate == null || progress.lastPlayedDate!.isEmpty)) {
      return true;
    }
    return false;
  }

  /// Agenda um backup (chamado a cada mudança de progresso; agrupa rajadas).
  void scheduleSave(
    ProgressService progress,
    String week, {
    String? roomCode,
    LeagueService? league,
  }) {
    if (!isActive) return;
    if (!progress.canPersistCloud) return;
    if (_deleting) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 2), () {
      saveNow(progress, week, roomCode: roomCode, league: league);
    });
  }

  String _generateRoomCode() {
    final rng = Random.secure();
    return List.generate(
      6,
      (_) => _codeAlphabet[rng.nextInt(_codeAlphabet.length)],
    ).join();
  }

  /// A regra de `rooms/{code}/members` só aceita `xp`/`steps` iguais ao
  /// `weeklySteps` já gravado em `users/{uid}`. Sem este passo, criar ou
  /// entrar no grupo toma PERMISSION_DENIED.
  Future<void> _alignUserWeeklySteps(int weeklySteps) async {
    await _db.doc('users/$_uid').set({
      'weeklySteps': weeklySteps,
      'weeklyXp': weeklySteps,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Map<String, dynamic> _roomMemberPayload(
    String userName,
    int weeklySteps,
    String? lastWalkDate,
    List<String> playDates,
  ) {
    final today = _todayKey();
    return {
      ..._rankingPayload(
        name: userName,
        score: weeklySteps,
        lastWalkDate: lastWalkDate,
        lastSeenDate: today,
        extra: {
          'lastWalk': lastWalkDate,
          'week': LeagueService.weekKey(),
          'weekDays': roomWeekDays(playDates),
        },
      ),
      'joinedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Cria uma sala e já entra como dono/membro.
  Future<StudyRoom?> createRoom({
    required String name,
    required String userName,
    required int weeklySteps,
    String? lastWalkDate,
    List<String> playDates = const [],
    RoomKind kind = RoomKind.celula,
    int? weeklyGoalSteps,
    bool pilot = false,
  }) async {
    if (!isActive) return null;
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    try {
      for (var attempt = 0; attempt < 8; attempt++) {
        final code = _generateRoomCode();
        final ref = _db.doc('rooms/$code');
        try {
          await _db.runTransaction((tx) async {
            final existing = await tx.get(ref);
            if (existing.exists) throw StateError('taken');
            tx.set(ref, {
              'name': trimmed,
              'ownerId': _uid,
              'ownerName': userName,
              'kind': kind.storageKey,
              'createdAt': FieldValue.serverTimestamp(),
              if (weeklyGoalSteps != null && weeklyGoalSteps > 0)
                'weeklyGoalSteps': weeklyGoalSteps,
              // Regra: só nasce piloto se users/{uid}.groupsPilot.
              if (pilot) 'pilot': true,
            });
          });
        } on StateError {
          continue;
        }

        try {
          await _alignUserWeeklySteps(weeklySteps);
          await ref
              .collection('members')
              .doc(_uid)
              .set(
                _roomMemberPayload(
                  userName,
                  weeklySteps,
                  lastWalkDate,
                  playDates,
                ),
              );
        } catch (e) {
          try {
            await ref.delete();
          } catch (deleteError) {
            debugPrint('Falha ao apagar sala órfã $code: $deleteError');
          }
          rethrow;
        }
        return StudyRoom(
          code: code,
          name: trimmed,
          ownerId: _uid!,
          ownerName: userName,
          createdAt: DateTime.now(),
          kind: kind,
          weeklyGoalSteps: (weeklyGoalSteps != null && weeklyGoalSteps > 0)
              ? weeklyGoalSteps
              : null,
        );
      }
      return null;
    } catch (e) {
      debugPrint('Falha ao criar sala: $e');
      return null;
    }
  }

  /// Dono define (ou limpa, com `null`) a meta semanal de passos da sala.
  Future<bool> setRoomWeeklyGoal(String code, int? goal) async {
    if (!isActive) return false;
    final normalized = code.trim().toUpperCase();
    try {
      await _db.doc('rooms/$normalized').set({
        'weeklyGoalSteps': (goal != null && goal > 0)
            ? goal
            : FieldValue.delete(),
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('Falha ao definir meta da sala: $e');
      return false;
    }
  }

  /// Entra numa sala pelo código de convite.
  ///
  /// Lança [RoomFullException] quando o grupo já tem [kRoomMemberLimit]
  /// pessoas (quem já é membro sempre volta).
  Future<StudyRoom?> joinRoom({
    required String code,
    required String userName,
    required int weeklySteps,
    String? lastWalkDate,
    List<String> playDates = const [],
  }) async {
    if (!isActive) return null;
    final normalized = code.trim().toUpperCase();
    if (normalized.length < 4) return null;
    try {
      final ref = _db.doc('rooms/$normalized');
      final doc = await ref.get();
      if (!doc.exists || doc.data() == null) return null;
      if (doc.data()!.containsKey('closedAt')) {
        throw const RoomClosedException();
      }

      final mine = await ref.collection('members').doc(_uid).get();
      if (!mine.exists) {
        final count = await ref.collection('members').count().get();
        if ((count.count ?? 0) >= kRoomMemberLimit) {
          throw const RoomFullException();
        }
      }

      await _alignUserWeeklySteps(weeklySteps);
      await ref
          .collection('members')
          .doc(_uid)
          .set(
            _roomMemberPayload(userName, weeklySteps, lastWalkDate, playDates),
            SetOptions(merge: true),
          );

      return StudyRoom.fromMap(normalized, doc.data()!);
    } on RoomFullException {
      rethrow;
    } on RoomClosedException {
      rethrow;
    } catch (e) {
      debugPrint('Falha ao entrar na sala: $e');
      return null;
    }
  }

  /// Pede ao servidor a recontagem de `memberCount` (o trigger de entrada
  /// às vezes perde o evento e as rules recusam propósito/estudo/leitura).
  /// Devolve a contagem nova, ou null se falhou.
  Future<int?> syncRoomMemberCount(String code) async {
    if (!isActive) return null;
    try {
      final res = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('syncRoomMemberCount')
          .call<Map<String, dynamic>>({'code': code.trim().toUpperCase()})
          .timeout(const Duration(seconds: 10));
      return (res.data['count'] as num?)?.toInt();
    } catch (e) {
      debugPrint('Falha ao recontar o grupo: $e');
      return null;
    }
  }

  /// Dono altera campos do grupo (nome, tipo, estudo, liderança).
  /// `null` num valor apaga o campo.
  Future<bool> updateRoom(String code, Map<String, Object?> fields) async {
    if (!isActive || fields.isEmpty) return false;
    final normalized = code.trim().toUpperCase();
    try {
      // update, não set+merge: o merge funde mapas aninhados e deixava
      // chaves do propósito anterior (ex.: `plan.gen.sw` do Advento num
      // propósito de Gênesis). update troca cada campo inteiro.
      await _db.doc('rooms/$normalized').update({
        for (final e in fields.entries) e.key: e.value ?? FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Falha ao atualizar sala: $e');
      return false;
    }
  }

  /// Dono encerra o grupo: só marca `closedAt` — membros, propósito e
  /// respostas ficam no banco, e o líder pode reabrir.
  Future<bool> closeRoom(String code, {required String byName}) async {
    if (!isActive) return false;
    final normalized = code.trim().toUpperCase();
    try {
      await _db.doc('rooms/$normalized').update({
        'closedAt': FieldValue.serverTimestamp(),
        'closedBy': _uid,
        'closedByName': byName,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Falha ao encerrar sala: $e');
      return false;
    }
  }

  /// Dono reabre um grupo encerrado.
  Future<bool> reopenRoom(String code) async {
    if (!isActive) return false;
    final normalized = code.trim().toUpperCase();
    try {
      await _db.doc('rooms/$normalized').update({
        'closedAt': FieldValue.delete(),
        'closedBy': FieldValue.delete(),
        'closedByName': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Falha ao reabrir sala: $e');
      return false;
    }
  }

  /// Marca no próprio membro que o estudo da semana foi feito.
  Future<bool> markRoomStudyDone(String code, String doneKey) async {
    if (!isActive) return false;
    final normalized = code.trim().toUpperCase();
    try {
      final ref = _db.doc('rooms/$normalized/members/$_uid');
      final doc = await ref.get();
      final data = doc.data();
      if (!doc.exists || data == null) return false;
      // A regra do membro exige o placar no mesmo write.
      final xp = data['xp'] ?? data['steps'] ?? 0;
      await ref.set({
        'xp': xp,
        'steps': xp,
        'studyDone': doneKey,
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('Falha ao marcar estudo da sala: $e');
      return false;
    }
  }

  /// Grava no próprio membro quantos capítulos da leitura da semana leu.
  Future<bool> markRoomReading(String code, String week, int done) =>
      _mergeOwnRoomMember(code, {'readingWeek': week, 'readingDone': done});

  /// Crescimento do acerto na semana (só a variação, em pontos).
  Future<bool> markRoomGrowth(String code, String week, int pts) =>
      _mergeOwnRoomMember(code, {'growthWeek': week, 'growthPts': pts});

  /// Selo "Fiel na semana": o próprio membro guarda a semana (idempotente).
  Future<bool> claimRoomSeal(String code, String week) =>
      _mergeOwnRoomMember(code, {
        'sealWeeks': FieldValue.arrayUnion([week]),
      });

  Future<bool> _mergeOwnRoomMember(
    String code,
    Map<String, Object> fields,
  ) async {
    if (!isActive) return false;
    final normalized = code.trim().toUpperCase();
    try {
      final ref = _db.doc('rooms/$normalized/members/$_uid');
      final doc = await ref.get();
      final data = doc.data();
      if (!doc.exists || data == null) return false;
      // A regra do membro exige o placar no mesmo write.
      final xp = data['xp'] ?? data['steps'] ?? 0;
      await ref.set({
        'xp': xp,
        'steps': xp,
        ...fields,
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('Falha ao gravar membro da sala: $e');
      return false;
    }
  }

  /// Progresso no propósito do grupo: o campo `plan` do próprio membro é
  /// trocado inteiro (dias de outro propósito não sobram).
  Future<bool> setRoomPlanProgress(String code, PlanProgress progress) async {
    if (!isActive) return false;
    final normalized = code.trim().toUpperCase();
    try {
      final ref = _db.doc('rooms/$normalized/members/$_uid');
      final doc = await ref.get();
      final data = doc.data();
      if (!doc.exists || data == null) return false;
      // A regra do membro exige o placar no mesmo write.
      final xp = data['xp'] ?? data['steps'] ?? 0;
      await ref.set({
        'xp': xp,
        'steps': xp,
        'plan': progress.toMap(),
      }, SetOptions(mergeFields: ['xp', 'steps', 'plan']));
      return true;
    } catch (e) {
      debugPrint('Falha ao gravar propósito do membro: $e');
      return false;
    }
  }

  /// Resposta à pergunta do dia do propósito (uma por pessoa por dia).
  Future<bool> saveRoomPlanAnswer({
    required String code,
    required String planId,
    required int day,
    required String name,
    required String text,
  }) async {
    if (!isActive) return false;
    final normalized = code.trim().toUpperCase();
    final photo = userPhotoUrl?.trim();
    try {
      await _db
          .doc(
            'rooms/$normalized/answers/${PlanAnswer.dayKey(planId, day)}'
            '/by/$_uid',
          )
          .set({
            'uid': _uid,
            'name': name.trim().isEmpty
                ? L10n.current.cornerSomeone
                : name.trim(),
            'text': text.trim(),
            'planId': planId,
            'day': day,
            'at': FieldValue.serverTimestamp(),
            if (photo != null && photo.isNotEmpty) 'photoUrl': photo,
          });
      return true;
    } catch (e) {
      debugPrint('Falha ao gravar resposta do propósito: $e');
      return false;
    }
  }

  Future<List<PlanAnswer>> fetchRoomPlanAnswers(
    String code,
    String planId,
    int day,
  ) async {
    if (!isActive) return const [];
    final normalized = code.trim().toUpperCase();
    try {
      final snap = await _db
          .collection(
            'rooms/$normalized/answers/${PlanAnswer.dayKey(planId, day)}/by',
          )
          .limit(60)
          .get();
      final list = <PlanAnswer>[];
      for (final d in snap.docs) {
        final text = (d.data()['text'] as String?)?.trim() ?? '';
        if (text.isEmpty) continue;
        DateTime? at;
        try {
          at = (d.data()['at'] as Timestamp?)?.toDate();
        } catch (_) {}
        list.add(
          PlanAnswer(
            uid: d.id,
            name: ProgressService.displayName(d.data()['name'] as String?),
            text: text,
            photoUrl: _readPhotoUrl(d.data()),
            at: at,
          ),
        );
      }
      list.sort(
        (a, b) => (a.at ?? DateTime(2100)).compareTo(b.at ?? DateTime(2100)),
      );
      return list;
    } catch (e) {
      debugPrint('Falha ao ler respostas do propósito: $e');
      return const [];
    }
  }

  /// Respostas de uma pessoa a alguns dias do propósito (folha da pessoa).
  /// Dia → texto; dias sem resposta não entram.
  Future<Map<int, String>> fetchMemberPlanAnswers(
    String code,
    String planId,
    String uid,
    Iterable<int> days,
  ) async {
    if (!isActive || uid.isEmpty) return const {};
    final normalized = code.trim().toUpperCase();
    final out = <int, String>{};
    await Future.wait([
      for (final n in days)
        _db
            .doc(
              'rooms/$normalized/answers/${PlanAnswer.dayKey(planId, n)}/by/$uid',
            )
            .get()
            .then((d) {
              final text = (d.data()?['text'] as String?)?.trim() ?? '';
              if (text.isNotEmpty) out[n] = text;
            })
            .catchError((Object e) {
              debugPrint('Falha ao ler resposta do dia $n: $e');
            }),
    ]);
    return out;
  }

  /// Apaga uma resposta (a própria, ou qualquer uma se for o líder).
  Future<bool> deleteRoomPlanAnswer({
    required String code,
    required String planId,
    required int day,
    required String uid,
  }) async {
    if (!isActive) return false;
    final normalized = code.trim().toUpperCase();
    try {
      await _db
          .doc(
            'rooms/$normalized/answers/${PlanAnswer.dayKey(planId, day)}'
            '/by/$uid',
          )
          .delete();
      return true;
    } catch (e) {
      debugPrint('Falha ao apagar resposta do propósito: $e');
      return false;
    }
  }

  /// Líder fecha a semana: um doc por semana em `rooms/{code}/closings`.
  Future<bool> saveRoomClosing(String code, RoomClosing closing) async {
    if (!isActive) return false;
    final normalized = code.trim().toUpperCase();
    try {
      await _db.doc('rooms/$normalized/closings/${closing.week}').set({
        ...closing.toMap(),
        'closedBy': _uid,
        'closedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Falha ao fechar a semana do grupo: $e');
      return false;
    }
  }

  /// Último fechamento do grupo (ou null).
  Future<RoomClosing?> fetchLatestRoomClosing(String code) async {
    if (!isActive) return null;
    final normalized = code.trim().toUpperCase();
    try {
      final snap = await _db
          .collection('rooms/$normalized/closings')
          .orderBy('week', descending: true)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return null;
      return RoomClosing.fromMap(snap.docs.first.data());
    } catch (e) {
      debugPrint('Falha ao ler fechamento do grupo: $e');
      return null;
    }
  }

  /// Líder do piloto de grupos (`users/{uid}.groupsPilot`, gravado pelo
  /// painel): cria grupo mesmo com `groups_enabled` desligado.
  Future<bool> fetchGroupsPilot() async {
    if (!isActive) return false;
    try {
      final doc = await _db.doc('users/$_uid').get();
      return doc.data()?['groupsPilot'] == true;
    } catch (e) {
      debugPrint('Falha ao ler piloto de grupos: $e');
      return false;
    }
  }

  /// Chama alguém do grupo para estudar. Um chamado por pessoa por dia
  /// (o doc é por destinatário). Push sai pela function `onRoomNudge`.
  Future<bool> sendRoomNudge({
    required String code,
    required String toUid,
    required String fromName,
    required String roomName,
    String? kind,
  }) async {
    if (!isActive || toUid == _uid) return false;
    final normalized = code.trim().toUpperCase();
    final today = _todayKey();
    try {
      final ref = _db.doc('rooms/$normalized/nudges/$toUid');
      final prev = await ref.get();
      if (prev.exists && prev.data()?['day'] == today) return true;
      await ref.set({
        'fromId': _uid,
        'fromName': fromName.trim().isEmpty
            ? L10n.current.cornerSomeone
            : fromName.trim(),
        'roomName': roomName,
        // Recado pronto (RoomWaveKind); a function escolhe o texto.
        'kind': ?kind,
        'day': today,
        'at': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Falha ao chamar membro da sala: $e');
      return false;
    }
  }

  /// Convite dentro do app. O doc é um por pessoa por grupo.
  /// Push sai pela function `onRoomInvite`.
  Future<bool> sendRoomInvite({
    required String code,
    required String roomName,
    required RoomKind kind,
    required String fromName,
    required String toUid,
    required String toName,
    String? toPhotoUrl,
    bool pilot = false,
  }) async {
    if (!isActive || toUid.isEmpty || toUid == _uid) return false;
    final normalized = code.trim().toUpperCase();
    final id = RoomInvite.docId(normalized, toUid);
    final photo = userPhotoUrl?.trim();
    try {
      await _db.doc('roomInvites/$id').set({
        'roomCode': normalized,
        'roomName': roomName,
        'kind': kind.storageKey,
        'fromUid': _uid,
        'fromName': fromName.trim().isEmpty
            ? L10n.current.cornerSomeone
            : fromName.trim(),
        'toUid': toUid,
        'toName': toName.trim().isEmpty
            ? L10n.current.cornerSomeone
            : toName.trim(),
        'participantIds': [_uid, toUid],
        'status': RoomInviteStatus.pending.name,
        'createdAt': FieldValue.serverTimestamp(),
        if (photo != null && photo.isNotEmpty) 'fromPhotoUrl': photo,
        if (toPhotoUrl != null && toPhotoUrl.trim().isNotEmpty)
          'toPhotoUrl': toPhotoUrl.trim(),
        // Grupo do piloto: o convite aparece mesmo com os grupos fechados.
        if (pilot) 'pilot': true,
      });
      return true;
    } catch (e) {
      debugPrint('Falha ao convidar para a sala: $e');
      return false;
    }
  }

  Future<bool> setRoomInviteStatus(String id, RoomInviteStatus status) async {
    if (!isActive || id.isEmpty) return false;
    try {
      await _db.doc('roomInvites/$id').update({'status': status.name});
      return true;
    } catch (e) {
      debugPrint('Falha ao atualizar convite da sala: $e');
      return false;
    }
  }

  /// Dias (YYYY-MM-DD) em que cada membro já foi chamado hoje.
  Future<Set<String>> fetchRoomNudgedToday(String code) async {
    if (!isActive) return const {};
    final normalized = code.trim().toUpperCase();
    try {
      final snap = await _db
          .collection('rooms/$normalized/nudges')
          .where('day', isEqualTo: _todayKey())
          .get();
      return {for (final d in snap.docs) d.id};
    } catch (e) {
      debugPrint('Falha ao ler chamados da sala: $e');
      return const {};
    }
  }

  /// `null` só quando a sala não existe mais. Falha de rede lança.
  Future<StudyRoom?> fetchRoom(String code) async {
    if (!isActive) return null;
    final normalized = code.trim().toUpperCase();
    try {
      final doc = await _db.doc('rooms/$normalized').get();
      if (!doc.exists || doc.data() == null) return null;
      return StudyRoom.fromMap(normalized, doc.data()!);
    } catch (e) {
      debugPrint('Falha ao buscar sala: $e');
      rethrow;
    }
  }

  Future<List<RoomMember>> fetchRoomMembers(String code) async {
    if (!isActive) return const [];
    final normalized = code.trim().toUpperCase();
    try {
      final snap = await _db
          .collection('rooms/$normalized/members')
          .orderBy('xp', descending: true)
          .limit(50)
          .get();
      final week = LeagueService.weekKey();
      final members = [
        for (final d in snap.docs)
          RoomMember(
            uid: d.id,
            name: ProgressService.displayName(d.data()['name'] as String?),
            steps: _roomWeekSteps(d.data(), week),
            isUser: d.id == _uid,
            lastWalk:
                (d.data()['lastWalkDate'] as String?) ??
                d.data()['lastWalk'] as String?,
            photoUrl: _readPhotoUrl(d.data()),
            portraitStyle: _readPortraitStyle(d.data()) ?? PortraitStyle.photo,
            studyDone: d.data()['studyDone'] as String?,
            weekDays: _readWeekDays(d.data(), week),
            readingDone: (d.data()['readingDone'] as num?)?.toInt() ?? 0,
            readingWeek: d.data()['readingWeek'] as String?,
            sealWeeks: [
              for (final w in (d.data()['sealWeeks'] as List?) ?? const [])
                if (w is String) w,
            ],
            growthPts: (d.data()['growthPts'] as num?)?.toInt(),
            growthWeek: d.data()['growthWeek'] as String?,
            plan: PlanProgress.fromMap(d.data()['plan']),
          ),
      ];
      members.sort((a, b) => b.steps.compareTo(a.steps));
      return members;
    } catch (e) {
      debugPrint('Falha ao buscar membros da sala: $e');
      return const [];
    }
  }

  /// Dias (1 = seg … 7 = dom) em que o membro estudou nesta semana.
  /// Doc antigo, sem o campo: conta ao menos o dia da última caminhada.
  List<int> _readWeekDays(Map<String, dynamic> data, String week) {
    if (data['week'] != null && data['week'] != week) return const [];
    final raw = data['weekDays'];
    if (raw is List) {
      return [
        for (final v in raw)
          if (v is num && v >= 1 && v <= 7) v.toInt(),
      ];
    }
    final last =
        (data['lastWalkDate'] as String?) ?? (data['lastWalk'] as String?);
    if (last == null || last.length < 10) return const [];
    final d = DateTime.tryParse(last.substring(0, 10));
    if (d == null || last.substring(0, 10).compareTo(week) < 0) {
      return const [];
    }
    return [d.weekday];
  }

  /// Passos da semana corrente. Quem não abriu o app na semana nova ainda
  /// tem o placar da anterior gravado — conta como zero.
  int _roomWeekSteps(Map<String, dynamic> data, String week) {
    final xp = (data['xp'] as num?)?.toInt() ?? 0;
    final memberWeek = data['week'] as String?;
    if (memberWeek != null) return memberWeek == week ? xp : 0;
    final last =
        (data['lastWalkDate'] as String?) ?? (data['lastWalk'] as String?);
    if (last == null || last.length < 10) return 0;
    return last.substring(0, 10).compareTo(week) >= 0 ? xp : 0;
  }

  Future<bool> leaveRoom(String code) async {
    if (!isActive) return false;
    final normalized = code.trim().toUpperCase();
    try {
      await _db.doc('rooms/$normalized/members/$_uid').delete();
      return true;
    } catch (e) {
      debugPrint('Falha ao sair da sala: $e');
      return false;
    }
  }

  /// Distingue documento ausente de falha de rede/permissão.
  Future<UserBackupResult> fetchBackupResult() async {
    if (!isActive) {
      return const UserBackupResult.error('backend inactive');
    }
    // Público e privado ao mesmo tempo: em série eram duas idas à rede
    // antes da Home. O erro do privado fica guardado até ser lido.
    final privateRead =
        Future.sync(
          () =>
              _db.doc(_privatePath).get().timeout(const Duration(seconds: 10)),
        ).then<(Map<String, dynamic>?, Object?, StackTrace?)>(
          (snap) => (snap.data(), null, null),
          onError: (Object e, StackTrace st) => (null, e, st),
        );
    final public = await fetchPilgrimProfile(_uid!);
    if (public.isError) return public;
    final (private, privateError, privateStack) = await privateRead;
    if (privateError != null) {
      // Sem o privado não dá para seguir só com o público: erros, favoritos,
      // anotações e o histórico por cena moram só lá, e o próximo save os
      // gravaria vazios. Trata como falha de leitura (fica o espelho local).
      _authLog('fetch private FAILED uid=$_uid: $privateError');
      quietError(
        privateError,
        privateStack ?? StackTrace.current,
        'sync:fetch-private',
      );
      return UserBackupResult.error('private: $privateError');
    }
    if (private == null || private.isEmpty) return public;
    return UserBackupResult.found({...?public.data, ...private});
  }

  // ---- Passe de trilha (Peregrino+) -------------------------------------
  // Regras em firestore.rules (trailGifts, giftMonths): só quem tem o Plus
  // no doc público cria; um passe por mês (UTC); um resgate por passe.

  /// O passe deste mês de quem está logado (dado ou ainda guardado).
  Future<TrailGift?> fetchMonthTrailGift() async {
    if (!isActive) return null;
    try {
      final month = TrailGift.monthKey(DateTime.now());
      final mark = await _db.doc('users/$_uid/giftMonths/$month').get();
      final code = mark.data()?['code'];
      if (code is! String) return null;
      final gift = await _db.doc('trailGifts/$code').get();
      if (!gift.exists) {
        // Marco sem passe: quem recebeu excluiu a conta (a função antiga
        // apagava o passe). Já foi usado — não oferece um envio que a
        // regra nega (o marco do mês não se recria).
        return TrailGift(
          code: code,
          trailSlug: '',
          fromUid: _uid!,
          fromName: '',
          toName: '',
        );
      }
      return TrailGift.fromMap(code, gift.data());
    } catch (e) {
      debugPrint('trailGift fetch: $e');
      return null;
    }
  }

  /// Cria o passe do mês para [trailSlug]. Se o do mês ainda não foi
  /// resgatado, troca a trilha dele. Devolve o passe do mês (resgatado ou
  /// não) ou null na falha (rede, regra: sem Plus no doc público).
  Future<TrailGift?> sendTrailGift({
    required String trailSlug,
    required String fromName,
  }) async {
    if (!isActive) return null;
    final current = await fetchMonthTrailGift();
    try {
      if (current != null) {
        // Pedir o passe aberto com um já guardado para uma trilha: a regra
        // não deixa voltar a aberto, então devolve o que já existe.
        if (current.redeemed ||
            current.trailSlug == trailSlug ||
            trailSlug.isEmpty) {
          return current;
        }
        await _db.doc('trailGifts/${current.code}').update({
          'trailSlug': trailSlug,
        });
        return current.withTrail(trailSlug);
      }
      final month = TrailGift.monthKey(DateTime.now());
      final code = TrailGift.newCode();
      final name = fromName.trim();
      final gift = TrailGift(
        code: code,
        trailSlug: trailSlug,
        fromUid: _uid!,
        fromName: name.length > 40 ? name.substring(0, 40) : name,
      );
      final batch = _db.batch();
      batch.set(_db.doc('trailGifts/$code'), {
        'fromUid': gift.fromUid,
        'fromName': gift.fromName,
        'trailSlug': trailSlug,
        'month': month,
        'createdAt': FieldValue.serverTimestamp(),
      });
      batch.set(_db.doc('users/$_uid/giftMonths/$month'), {
        'code': code,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
      return gift;
    } catch (e) {
      debugPrint('trailGift send: $e');
      return null;
    }
  }

  /// Resgata o passe [code] para quem está logado. A checagem de Plus e de
  /// trilha já aberta fica com quem chama (o passe não deve ser gasto).
  ///
  /// Passe aberto (`trailSlug` vazio, o do convite de companhia): quem
  /// recebe escolhe a trilha em [chosenTrail].
  Future<({TrailGiftRedeem outcome, TrailGift? gift})> redeemTrailGift(
    String code, {
    required String toName,
    String? chosenTrail,
  }) async {
    if (!isActive) return (outcome: TrailGiftRedeem.needsAccount, gift: null);
    final uid = _uid!;
    final ref = _db.doc('trailGifts/$code');
    try {
      final result = await _db.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final gift = TrailGift.fromMap(code, snap.data());
        if (gift == null) return (outcome: TrailGiftRedeem.invalid, gift: null);
        if (gift.fromUid == uid) {
          return (outcome: TrailGiftRedeem.own, gift: gift);
        }
        final toUid = snap.data()?['toUid'];
        if (toUid is String) {
          return (
            outcome: toUid == uid
                ? TrailGiftRedeem.done
                : TrailGiftRedeem.taken,
            gift: gift,
          );
        }
        final open = gift.trailSlug.isEmpty;
        if (open && (chosenTrail == null || chosenTrail.isEmpty)) {
          return (outcome: TrailGiftRedeem.invalid, gift: gift);
        }
        final name = toName.trim();
        final slug = open ? chosenTrail! : gift.trailSlug;
        tx.update(ref, {
          'toUid': uid,
          'toName': name.length > 40 ? name.substring(0, 40) : name,
          'redeemedAt': FieldValue.serverTimestamp(),
          if (open) 'trailSlug': chosenTrail,
        });
        // Entitlement da trilha: só nasce com o resgate (rules). O private
        // legado não aceita mais escrita de giftedTrails pelo cliente.
        tx.set(_db.doc('users/$uid/giftedTrails/$slug'), {
          'fromName': gift.fromName.length > 40
              ? gift.fromName.substring(0, 40)
              : gift.fromName,
          'code': code,
          'redeemedAt': FieldValue.serverTimestamp(),
        });
        return (
          outcome: TrailGiftRedeem.done,
          gift: open ? gift.withTrail(chosenTrail!) : gift,
        );
      });
      // Já era deste uid (reabriu o link): garante o doc do entitlement.
      if (result.outcome == TrailGiftRedeem.done && result.gift != null) {
        await _ensureGiftedTrailDoc(
          uid: uid,
          slug: result.gift!.trailSlug,
          fromName: result.gift!.fromName,
          code: code,
        );
      }
      return result;
    } catch (e) {
      debugPrint('trailGift redeem: $e');
      return (outcome: TrailGiftRedeem.failed, gift: null);
    }
  }

  /// Cria `users/{uid}/giftedTrails/{slug}` se ainda não existir (re-link).
  Future<void> _ensureGiftedTrailDoc({
    required String uid,
    required String slug,
    required String fromName,
    required String code,
  }) async {
    if (slug.isEmpty) return;
    try {
      final ref = _db.doc('users/$uid/giftedTrails/$slug');
      final snap = await ref.get();
      if (snap.exists) return;
      await ref.set({
        'fromName': fromName.length > 40 ? fromName.substring(0, 40) : fromName,
        'code': code,
        'redeemedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('trailGift ensure gifted: $e');
    }
  }

  /// Passes resgatados (mapa slug → quem liberou). Fonte do entitlement.
  Future<Map<String, String>> fetchGiftedTrails() async {
    if (!isActive) return const {};
    try {
      final snap = await _db.collection('users/$_uid/giftedTrails').get();
      return {
        for (final doc in snap.docs)
          doc.id: (doc.data()['fromName'] as String?) ?? '',
      };
    } catch (e) {
      debugPrint('trailGift gifted list: $e');
      return const {};
    }
  }

  /// Põe o passe do mês, aberto, no convite de companhia [companionCode].
  /// Só quando o mês ainda não tem passe ou o dele já é aberto e ninguém
  /// recebeu: um passe já guardado para uma trilha (talvez já enviado)
  /// não é mexido. Devolve o código do passe ou null.
  Future<String?> attachOpenTrailGift(
    String companionCode, {
    required String fromName,
  }) async {
    if (!isActive) return null;
    final current = await fetchMonthTrailGift();
    if (current != null && (current.redeemed || current.trailSlug.isNotEmpty)) {
      return null;
    }
    final gift =
        current ?? await sendTrailGift(trailSlug: '', fromName: fromName);
    if (gift == null) return null;
    try {
      await _db.doc('companies/$companionCode').update({'giftCode': gift.code});
      return gift.code;
    } catch (e) {
      debugPrint('trailGift attach: $e');
      return null;
    }
  }

  /// Passe que veio no convite de companhia [companionCode], se veio.
  Future<String?> companionGiftCode(String companionCode) async {
    if (!isActive) return null;
    try {
      final snap = await _db.doc('companies/$companionCode').get();
      final code = snap.data()?['giftCode'];
      return code is String && code.isNotEmpty ? code : null;
    } catch (e) {
      debugPrint('trailGift companion: $e');
      return null;
    }
  }

  /// Só lê o passe (para conferir a trilha antes de gastar o resgate).
  Future<TrailGift?> fetchTrailGift(String code) async {
    if (!isActive) return null;
    try {
      final snap = await _db.doc('trailGifts/$code').get();
      return TrailGift.fromMap(code, snap.data());
    } catch (e) {
      debugPrint('trailGift get: $e');
      return null;
    }
  }

  /// Outro peregrino tem o Peregrino+? Lê o doc público (webhook). Falha
  /// de rede conta como não: a cena cai no paywall, não abre de graça.
  Future<bool> pilgrimHasPlus(String uid) async {
    final result = await fetchPilgrimProfile(uid);
    return PlusAccess.profileHasPlus(result.data, now: DateTime.now());
  }

  /// Perfil público de outro peregrino (`users/{uid}`) — ranking + jornada.
  Future<UserBackupResult> fetchPilgrimProfile(String uid) async {
    if (!isActive) {
      return const UserBackupResult.error('backend inactive');
    }
    try {
      final doc = await _db
          .doc('users/$uid')
          .get()
          .timeout(const Duration(seconds: 10));
      if (!doc.exists || doc.data() == null) {
        return const UserBackupResult.missing();
      }
      return UserBackupResult.found(doc.data()!);
    } on TimeoutException catch (e) {
      debugPrint('Timeout ao ler perfil $uid: $e');
      return const UserBackupResult.error('timeout');
    } catch (e) {
      debugPrint('Falha ao ler perfil $uid: $e');
      return UserBackupResult.error(e.toString());
    }
  }

  List<CloudPlayer> _mapCloudPlayers(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs, {
    bool keepSelf = false,
  }) {
    final week = LeagueService.weekKey();
    final today = _todayKey();
    return [
      for (final d in docs)
        if (keepSelf || d.id != _uid)
          CloudPlayer(
            uid: d.id,
            name: ProgressService.displayName(d.data()['name'] as String?),
            steps: (d.data()['xp'] as num?)?.toInt() ?? 0,
            lastWalkDate: _readActivityDate(d.data(), 'lastWalkDate'),
            lastSeenDate: _readActivityDate(d.data(), 'lastSeenDate'),
            photoUrl: _readPhotoUrl(d.data()),
            portraitStyle: _readPortraitStyle(d.data()) ?? PortraitStyle.photo,
            weekSteps: d.data()['week'] == week
                ? (d.data()['weekXp'] as num?)?.toInt() ?? 0
                : 0,
            dayStartSteps: d.data()['dayKey'] == today
                ? (d.data()['dayStartXp'] as num?)?.toInt()
                : null,
          ),
    ];
  }

  /// Fecha a semana da caravana (se preciso) e sincroniza nível/resultado.
  Future<void> settleAndSyncLeague(
    ProgressService progress,
    LeagueService league, {
    String? roomCode,
  }) async {
    await league.settleWeekIfNeeded(
      lastWeekScenes: progress.lastWeekScenes,
      lastWeekKey: progress.lastWeekKey,
    );
    if (isActive) {
      await saveNow(
        progress,
        LeagueService.weekKey(),
        roomCode: roomCode,
        league: league,
      );
    }
  }

  /// Quantos entraram na Caminhada, quantos caminharam hoje e quantos dias
  /// foram caminhados juntos. `null` sem rede.
  Future<SeasonWalkPulse?> fetchSeasonWalkPulse(String campaignId) async {
    if (!isActive) return null;
    try {
      final walkers = _db.collection('seasonWalks/$campaignId/walkers');
      final all = await walkers
          .aggregate(count(), sum('days'))
          .get()
          .timeout(const Duration(seconds: 10));
      final today = await walkers
          .where('lastDay', isEqualTo: _todayKey())
          .count()
          .get()
          .timeout(const Duration(seconds: 10));
      return SeasonWalkPulse(
        walkers: all.count ?? 0,
        walkedToday: today.count ?? 0,
        daysTogether: (all.getSum('days') ?? 0).round(),
      );
    } catch (e) {
      debugPrint('Pulso da Caminhada falhou: $e');
      return null;
    }
  }

  /// Quem entrou na Caminhada, mais recentes primeiro. Vazio sem rede.
  Future<List<SeasonWalker>> fetchSeasonWalkers(
    String campaignId, {
    int limit = 60,
    Object? after,
  }) async {
    if (!isActive) return const [];
    try {
      var query = _db
          .collection('seasonWalks/$campaignId/walkers')
          .orderBy('updatedAt', descending: true);
      if (after is DocumentSnapshot) query = query.startAfterDocument(after);
      final snap = await query
          .limit(limit)
          .get()
          .timeout(const Duration(seconds: 10));
      return [
        for (final d in snap.docs)
          SeasonWalker(
            uid: d.id,
            name: (d.data()['name'] as String?)?.trim() ?? '',
            portraitStyle: PortraitStyleX.fromStorage(
              d.data()['portraitStyle'] as String?,
            ),
            cursor: d,
          ),
      ];
    } catch (e) {
      debugPrint('Peregrinos da Caminhada falharam: $e');
      return const [];
    }
  }

  /// Ranking geral do mês (`monthlyLeagues/{mês}`) — zera todo dia 1, então
  /// quem chegou agora também disputa. Exclui o próprio usuário.
  Future<List<CloudPlayer>> fetchMonthlyPlayers({int limit = 50}) async {
    if (!isActive) return const [];
    final month = LeagueService.monthKey();
    try {
      final snap = await _db
          .collection('monthlyLeagues/$month/players')
          .orderBy('xp', descending: true)
          .limit(limit + 1)
          .get();
      return _mapCloudPlayers(snap.docs).take(limit).toList();
    } catch (e) {
      debugPrint('Falha ao buscar ranking do mês: $e');
      return const [];
    }
  }

  /// Quem tem Peregrino+ entre [uids] (`users/{uid}.plusActive`, que só o
  /// servidor grava). Lê só quem aparece na tela, um perfil por vez (de 30
  /// em 30, juntos): listar a coleção `users` vai sair das regras.
  Future<Set<String>> _plusAmong(Iterable<String> uids) async {
    final ids = uids.where((u) => u.isNotEmpty).toSet().toList();
    final out = <String>{};
    for (var i = 0; i < ids.length; i += 30) {
      final chunk = ids.sublist(i, min(i + 30, ids.length));
      final snaps = await Future.wait(
        chunk.map((id) => _db.doc('users/$id').get()),
      );
      for (final d in snaps) {
        if (d.data()?['plusActive'] == true) out.add(d.id);
      }
    }
    return out;
  }

  List<CloudPlayer> _markPlus(List<CloudPlayer> players, Set<String> plus) => [
    for (final p in players) plus.contains(p.uid) ? p.withPlus(true) : p,
  ];

  /// Peregrino+ do próprio usuário (para a linha "você").
  bool myPlus = false;

  /// O trecho da Caravana que o cartão mostra, sem baixar todo mundo: o
  /// topo, quem está logo acima e logo abaixo de [mySteps], quantos estão
  /// à frente e quem passou por aqui hoje. Exclui o próprio usuário.
  Future<CaravanWindow?> fetchCaravanWindow({required int mySteps}) async {
    if (!isActive) return null;
    final month = LeagueService.monthKey();
    final players = _db.collection('monthlyLeagues/$month/players');
    try {
      final results = await Future.wait([
        players
            .orderBy('xp', descending: true)
            .limit(CaravanWindow.topFetch + 1)
            .get(),
        players.where('xp', isGreaterThan: mySteps).count().get(),
        players.count().get(),
        players
            .where('lastSeenDate', isEqualTo: _todayKey())
            .limit(CaravanWindow.onlineFetch)
            .get(),
      ]);
      final top = _mapCloudPlayers(
        (results[0] as QuerySnapshot<Map<String, dynamic>>).docs,
      ).take(CaravanWindow.topFetch).toList();
      final ahead = (results[1] as AggregateQuerySnapshot).count ?? 0;
      final total = (results[2] as AggregateQuerySnapshot).count ?? 0;
      final online = _mapCloudPlayers(
        (results[3] as QuerySnapshot<Map<String, dynamic>>).docs,
      );

      // Logo abaixo de mim (empate em passos fica abaixo, como na conta
      // de [ahead]) e quem está logo acima (para "N passos até X").
      final near = await Future.wait([
        players
            .where('xp', isGreaterThan: mySteps)
            .orderBy('xp')
            .limit(1)
            .get(),
        players
            .where('xp', isLessThanOrEqualTo: mySteps)
            .orderBy('xp', descending: true)
            .limit(CaravanWindow.neighborFetch + 1)
            .get(),
      ]);
      final above = _mapCloudPlayers(near[0].docs);
      final below = _mapCloudPlayers(
        near[1].docs,
      ).take(CaravanWindow.neighborFetch).toList();
      // O selo + só de quem aparece no cartão (e de mim).
      final plus = await _plusAmong([
        ...top.take(CaravanWindow.topFetch).map((p) => p.uid),
        ...above.map((p) => p.uid),
        ...below.map((p) => p.uid),
        ?_uid,
      ]).catchError((_) => <String>{});
      myPlus = plus.contains(_uid);
      return CaravanWindow(
        top: _markPlus(top, plus),
        above: _markPlus(above, plus),
        below: _markPlus(below, plus),
        ahead: ahead,
        total: total,
        online: online,
      );
    } catch (e) {
      debugPrint('Trecho da Caravana falhou: $e');
      return null;
    }
  }

  /// Posição na Caravana do mês para cada total de passos em [steps]
  /// (quantos têm mais + 1, a mesma conta da linha "você"). Uma contagem
  /// por valor distinto; quem falhar fica de fora do mapa.
  Future<Map<int, int>> fetchCaravanRanks(Iterable<int> steps) async {
    if (!isActive) return const {};
    final month = LeagueService.monthKey();
    final players = _db.collection('monthlyLeagues/$month/players');
    final out = <int, int>{};
    await Future.wait([
      for (final s in steps.toSet())
        players
            .where('xp', isGreaterThan: s)
            .count()
            .get()
            .then((r) => out[s] = (r.count ?? 0) + 1)
            .catchError((Object e) {
              debugPrint('Posição na Caravana falhou: $e');
              return 0;
            }),
    ]);
    return out;
  }

  /// Todos da Caravana do mês atual e do anterior, para filtrar por nome
  /// no aparelho (o Firestore não busca ignorando acentos). Exclui o
  /// próprio usuário. Mês atual primeiro quando a pessoa está nos dois.
  Future<List<CloudPlayer>> fetchCaravanRoster({int limit = 500}) async {
    if (!isActive) return const [];
    final month = LeagueService.monthKey();
    try {
      final snaps = await Future.wait([
        for (final m in [month, LeagueService.previousMonthKey(month)])
          _db
              .collection('monthlyLeagues/$m/players')
              .orderBy('xp', descending: true)
              .limit(limit)
              .get(),
      ]).timeout(const Duration(seconds: 10));
      final seen = <String>{};
      return [
        for (final snap in snaps)
          for (final p in _mapCloudPlayers(snap.docs))
            if (seen.add(p.uid)) p,
      ];
    } catch (e) {
      debugPrint('Lista da Caravana falhou: $e');
      return const [];
    }
  }

  /// Uma página da Caravana inteira, do primeiro para baixo. [after] é o
  /// cursor da página anterior. Inclui o próprio usuário (a tela marca).
  Future<({List<CloudPlayer> players, Object? cursor})> fetchCaravanPage({
    Object? after,
    int limit = 20,
  }) async {
    if (!isActive) return (players: const <CloudPlayer>[], cursor: null);
    final month = LeagueService.monthKey();
    Query<Map<String, dynamic>> query = _db
        .collection('monthlyLeagues/$month/players')
        .orderBy('xp', descending: true);
    if (after is DocumentSnapshot) query = query.startAfterDocument(after);
    final snap = await query
        .limit(limit)
        .get()
        .timeout(const Duration(seconds: 10));
    final players = _mapCloudPlayers(snap.docs, keepSelf: true);
    final plus = await _plusAmong(
      players.map((p) => p.uid),
    ).catchError((_) => <String>{});
    return (
      players: _markPlus(players, plus),
      cursor: snap.docs.length < limit ? null : snap.docs.last,
    );
  }

  /// Meta coletiva do mês: cenas que a caravana somou e a meta
  /// ([LeagueService.monthSceneGoal], a partir do mês passado).
  /// [month] ("YYYY-MM") padrão = o mês corrente.
  Future<({int scenes, int goal})?> fetchCaravanGoal({String? month}) async {
    if (!isActive) return null;
    month ??= LeagueService.monthKey();
    final prevKey = LeagueService.previousMonthKey(month);
    try {
      final results = await Future.wait([
        // Cenas contadas pelo servidor a partir do progresso de cada um
        // (functions/caravan.js) — exatas, para toda versão do app.
        _db
            .collection('caravanScenes/$month/walkers')
            .aggregate(sum('scenes'))
            .get(),
        _db
            .collection('monthlyLeagues/$prevKey/players')
            .where('xp', isGreaterThan: 0)
            .count()
            .get(),
        _db
            .collection('caravanScenes/$prevKey/walkers')
            .aggregate(sum('scenes'))
            .get(),
      ]);
      final walkers = results[1].count ?? 0;
      final lastScenes = (results[2].getSum('scenes') ?? 0).round();
      return (
        scenes: (results[0].getSum('scenes') ?? 0).round(),
        goal: LeagueService.monthSceneGoal(
          month: month,
          lastMonthWalkers: walkers,
          lastMonthScenes: lastScenes,
        ),
      );
    } catch (e) {
      debugPrint('Meta da Caravana falhou: $e');
      return null;
    }
  }

  /// Posição na Caravana do mês [month] ("YYYY-MM"): quantos somaram mais
  /// passos que eu e quantos caminharam. `null` sem rede ou sem eu no mês.
  Future<({int ahead, int total})?> fetchMonthStanding(String month) async {
    if (!isActive) return null;
    try {
      final players = _db.collection('monthlyLeagues/$month/players');
      final mine = await players.doc(_uid).get();
      final xp = (mine.data()?['xp'] as num?)?.toInt() ?? 0;
      if (!mine.exists || xp <= 0) return null;
      final ahead = await players.where('xp', isGreaterThan: xp).count().get();
      final total = await players.where('xp', isGreaterThan: 0).count().get();
      return (ahead: ahead.count ?? 0, total: total.count ?? 0);
    } catch (e) {
      debugPrint('Posição na Caravana ($month) falhou: $e');
      return null;
    }
  }

  // ---- Companhia (pares de caminhada) ------------------------------------

  String _yesterdayKey() {
    final d = DateTime.now().subtract(const Duration(days: 1));
    return d.toIso8601String().substring(0, 10);
  }

  WalkCompanion _companionFromDoc(String code, Map<String, dynamic> data) {
    final today = _todayKey();
    final hostId = data['hostId'] as String? ?? '';
    final guestId = data['guestId'] as String?;
    final hostName = ProgressService.displayName(data['hostName'] as String?);
    final rawGuest = (data['guestName'] as String?)?.trim();
    final guestName = rawGuest == null || rawGuest.isEmpty
        ? null
        : ProgressService.displayName(rawGuest);
    final isHost = hostId == _uid;
    final awaiting = guestId == null || guestId.isEmpty;
    final otherName = awaiting
        ? 'Aguardando'
        : (isHost ? (guestName ?? 'Companheiro') : hostName);
    final hostWalk = data['hostLastWalk'] as String?;
    final guestWalk = data['guestLastWalk'] as String?;
    final hostSeen = data['hostLastSeen'] as String?;
    final guestSeen = data['guestLastSeen'] as String?;
    final hostWeekly = (data['hostWeeklySteps'] as num?)?.toInt() ?? 0;
    final guestWeekly = (data['guestWeeklySteps'] as num?)?.toInt() ?? 0;
    final iWalked = isHost ? hostWalk == today : guestWalk == today;
    final theyWalked = awaiting
        ? false
        : (isHost ? guestWalk == today : hostWalk == today);
    final guestFirstMissionDone = data['guestFirstMissionDone'] == true;
    final nudgeFromId = (data['nudgeFromId'] as String?)?.trim() ?? '';
    final nudgeFromName = (data['nudgeFromName'] as String?)?.trim();
    final nudgeMessage = (data['nudgeMessage'] as String?)?.trim();
    final nudgeDay = data['nudgeDay'] as String?;
    final incomingNudge =
        nudgeFromId.isNotEmpty &&
        nudgeFromId != _uid &&
        !iWalked &&
        nudgeDay == today;
    final iNudgedToday = nudgeFromId == _uid && nudgeDay == today;

    return WalkCompanion(
      code: code,
      displayName: otherName,
      sharedDays: (data['sharedDays'] as num?)?.toInt() ?? 0,
      lastSharedDate: data['lastSharedDate'] as String?,
      cordRepairMonth: data['cordRepairMonth'] as String?,
      cordRepairedDay: data['cordRepairedDay'] as String?,
      iWalkedToday: iWalked,
      theyWalkedToday: theyWalked,
      awaitingPartner: awaiting,
      isHost: isHost,
      guestFirstMissionDone: guestFirstMissionDone,
      theyLastWalkDate: awaiting ? null : (isHost ? guestWalk : hostWalk),
      theyLastSeenDate: awaiting ? null : (isHost ? guestSeen : hostSeen),
      myWeeklySteps: isHost ? hostWeekly : guestWeekly,
      theirWeeklySteps: awaiting ? 0 : (isHost ? guestWeekly : hostWeekly),
      incomingNudgeFromName: incomingNudge ? nudgeFromName : null,
      incomingNudgeMessage: incomingNudge ? nudgeMessage : null,
      incomingNudgeDay: incomingNudge ? nudgeDay : null,
      iNudgedToday: iNudgedToday,
      partnerUid: awaiting ? null : (isHost ? guestId : hostId),
      myWalkDates: _weekDateList(
        isHost ? data['hostWalkDates'] : data['guestWalkDates'],
      ),
      theirWalkDates: awaiting
          ? const []
          : _weekDateList(
              isHost ? data['guestWalkDates'] : data['hostWalkDates'],
            ),
      giftCode: data['giftCode'] is String ? data['giftCode'] as String : null,
    );
  }

  List<String> _weekDateList(Object? raw) {
    if (raw is! List) return const [];
    final out = <String>[];
    for (final item in raw) {
      if (item is! String || item.length < 10) continue;
      final key = item.substring(0, 10);
      if (!out.contains(key)) out.add(key);
    }
    out.sort();
    return out;
  }

  /// Mantém só seg–dom da semana civil de [now].
  List<String> _datesInCurrentWeek(Iterable<String> dates, [DateTime? now]) {
    final clock = now ?? DateTime.now();
    final monday = DateTime(
      clock.year,
      clock.month,
      clock.day,
    ).subtract(Duration(days: clock.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    String key(DateTime d) => d.toIso8601String().substring(0, 10);
    final start = key(monday);
    final end = key(sunday);
    final out = <String>{};
    for (final raw in dates) {
      if (raw.length < 10) continue;
      final k = raw.substring(0, 10);
      if (k.compareTo(start) >= 0 && k.compareTo(end) <= 0) out.add(k);
    }
    return out.toList()..sort();
  }

  Future<WalkCompanion?> createCompanionInvite({
    required String userName,
  }) async {
    if (!isActive) return null;
    try {
      for (var attempt = 0; attempt < 8; attempt++) {
        final code = _generateRoomCode();
        final ref = _db.doc('companies/$code');
        try {
          await _db.runTransaction((tx) async {
            final existing = await tx.get(ref);
            if (existing.exists) throw StateError('taken');
            tx.set(ref, {
              'hostId': _uid,
              'hostName': userName,
              'guestId': null,
              'guestName': null,
              'sharedDays': 0,
              'lastSharedDate': null,
              'hostLastWalk': null,
              'guestLastWalk': null,
              'hostLastSeen': null,
              'guestLastSeen': null,
              'hostWeeklySteps': 0,
              'guestWeeklySteps': 0,
              'guestFirstMissionDone': false,
              'createdAt': FieldValue.serverTimestamp(),
            });
          });
        } on StateError {
          continue;
        }
        return _companionFromDoc(code, {
          'hostId': _uid,
          'hostName': userName,
          'sharedDays': 0,
        });
      }
      return null;
    } catch (e) {
      debugPrint('Falha ao criar companhia: $e');
      return null;
    }
  }

  Future<WalkCompanion?> joinCompanion({
    required String code,
    required String userName,
    bool hadMissionsAtJoin = false,
  }) async {
    if (!isActive) return null;
    final normalized = code.trim().toUpperCase();
    if (normalized.length < 4) return null;
    try {
      final ref = _db.doc('companies/$normalized');
      await _db.runTransaction((tx) async {
        final doc = await tx.get(ref);
        if (!doc.exists || doc.data() == null) {
          throw StateError('missing');
        }
        final data = doc.data()!;
        if (data['endedAt'] != null) throw StateError('missing');
        final hostId = data['hostId'] as String? ?? '';
        if (hostId == _uid) return;
        final guestId = data['guestId'] as String?;
        if (guestId != null && guestId.isNotEmpty && guestId != _uid) {
          throw StateError('full');
        }
        if (guestId == _uid) return;
        tx.set(ref, {
          'guestId': _uid,
          'guestName': userName,
          'guestJoinedAt': FieldValue.serverTimestamp(),
          'guestHadMissionsAtJoin': hadMissionsAtJoin,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });
      final refreshed = await ref.get();
      if (!refreshed.exists || refreshed.data() == null) return null;
      return _companionFromDoc(normalized, refreshed.data()!);
    } on StateError catch (e) {
      if (e.message == 'missing' || e.message == 'full') return null;
      debugPrint('Falha ao entrar na companhia: $e');
      return null;
    } catch (e) {
      debugPrint('Falha ao entrar na companhia: $e');
      return null;
    }
  }

  /// `null` só quando a companhia não existe mais ou não é do usuário.
  /// Falha de rede lança — quem chama não pode confundir com "acabou".
  Future<WalkCompanion?> fetchCompanion(String code) async {
    if (!isActive) return null;
    final normalized = code.trim().toUpperCase();
    try {
      final doc = await _db.doc('companies/$normalized').get();
      if (!doc.exists || doc.data() == null) return null;
      final data = doc.data()!;
      // Um dos dois saiu: a dupla acabou para ambos.
      if (data['endedAt'] != null) return null;
      final hostId = data['hostId'] as String? ?? '';
      final guestId = data['guestId'] as String?;
      if (hostId != _uid && guestId != _uid) return null;
      return _companionFromDoc(normalized, data);
    } on FirebaseException catch (e) {
      // As regras negam leitura a quem não é host nem guest: saiu da dupla.
      if (e.code == 'permission-denied') return null;
      debugPrint('Falha ao buscar companhia: $e');
      rethrow;
    }
  }

  /// Marca presença (visto hoje) + passos semanais; se [walkedToday], também
  /// publica o passo e recalcula dias juntos.
  Future<void> syncCompanionPresence({
    required List<String> codes,
    required String userName,
    required int weeklySteps,
    required bool walkedToday,
    bool completedFirstMission = false,
    List<String> walkDates = const [],
  }) async {
    if (!isActive || codes.isEmpty) return;
    final today = _todayKey();
    final yesterday = _yesterdayKey();
    final now = DateTime.now();
    final beforeYesterday = DateTime(
      now.year,
      now.month,
      now.day - 2,
    ).toIso8601String().substring(0, 10);
    final month = CompanionCord.monthKey(now);
    for (final raw in codes) {
      final code = raw.trim().toUpperCase();
      try {
        final ref = _db.doc('companies/$code');
        await _db.runTransaction((tx) async {
          final doc = await tx.get(ref);
          if (!doc.exists || doc.data() == null) return;
          if (doc.data()!['endedAt'] != null) return;
          final data = Map<String, dynamic>.from(doc.data()!);
          final hostId = data['hostId'] as String? ?? '';
          final guestId = data['guestId'] as String?;
          final isHost = hostId == _uid;
          if (!isHost && guestId != _uid) return;

          final updates = <String, dynamic>{
            if (isHost) 'hostLastSeen': today else 'guestLastSeen': today,
            if (isHost)
              'hostWeeklySteps': weeklySteps
            else
              'guestWeeklySteps': weeklySteps,
            if (isHost) 'hostName': userName else 'guestName': userName,
            'updatedAt': FieldValue.serverTimestamp(),
          };
          if (!isHost &&
              completedFirstMission &&
              data['guestHadMissionsAtJoin'] != true &&
              data['guestFirstMissionDone'] != true) {
            updates['guestFirstMissionDone'] = true;
          }

          final dateKey = isHost ? 'hostWalkDates' : 'guestWalkDates';
          final previousDates = _weekDateList(data[dateKey]);
          final weekDates = _datesInCurrentWeek([
            ...previousDates,
            ...walkDates,
            if (walkedToday) today,
          ]);
          updates[dateKey] = weekDates;

          if (walkedToday) {
            updates[isHost ? 'hostLastWalk' : 'guestLastWalk'] = today;
            final hostWalk = isHost ? today : data['hostLastWalk'] as String?;
            final guestWalk = isHost ? data['guestLastWalk'] as String? : today;
            final bothToday = hostWalk == today && guestWalk == today;
            if (bothToday && guestId != null && guestId.isNotEmpty) {
              final lastShared = data['lastSharedDate'] as String?;
              if (lastShared != today) {
                var days = (data['sharedDays'] as num?)?.toInt() ?? 0;
                if (lastShared == yesterday) {
                  days += 1;
                } else if (lastShared == beforeYesterday &&
                    days > 0 &&
                    data['cordRepairMonth'] != month) {
                  // Reatar: arrebentou ontem e os dois vieram hoje. Uma vez
                  // por mês; o dia que faltou não conta como junto.
                  days += 1;
                  updates['cordRepairMonth'] = month;
                  updates['cordRepairedDay'] = yesterday;
                } else {
                  days = 1;
                }
                updates['sharedDays'] = days;
                updates['lastSharedDate'] = today;
              }
            }
          }
          tx.set(ref, updates, SetOptions(merge: true));
        });
      } catch (e) {
        debugPrint('Falha ao sincronizar companhia $code: $e');
      }
    }
  }

  /// Aceno 1:1 — o parceiro vê ao abrir a companhia.
  /// Chama alguém da Caravana para o convite aberto [code]. Um doc por
  /// código: chamar outra pessoa troca o destinatário (uma vaga só).
  /// Push sai pela function `onCompanionInvite`.
  Future<bool> sendCompanionInvite({
    required String code,
    required String fromName,
    required String toUid,
    required String toName,
  }) async {
    if (!isActive || toUid.isEmpty || toUid == _uid) return false;
    final normalized = code.trim().toUpperCase();
    final photo = userPhotoUrl?.trim();
    try {
      await _db.doc('companionInvites/$normalized').set({
        'code': normalized,
        'fromUid': _uid,
        'fromName': fromName.trim().isEmpty
            ? L10n.current.cornerSomeone
            : fromName.trim(),
        'toUid': toUid,
        'toName': toName.trim().isEmpty
            ? L10n.current.cornerSomeone
            : toName.trim(),
        'participantIds': [_uid, toUid],
        'status': CompanionInviteStatus.pending.name,
        'createdAt': FieldValue.serverTimestamp(),
        if (photo != null && photo.isNotEmpty) 'fromPhotoUrl': photo,
      });
      return true;
    } catch (e) {
      debugPrint('Falha ao chamar para a companhia: $e');
      return false;
    }
  }

  Future<bool> setCompanionInviteStatus(
    String code,
    CompanionInviteStatus status,
  ) async {
    if (!isActive || code.isEmpty) return false;
    try {
      await _db.doc('companionInvites/${code.trim().toUpperCase()}').update({
        'status': status.name,
      });
      return true;
    } catch (e) {
      debugPrint('Falha ao atualizar convite da companhia: $e');
      return false;
    }
  }

  /// Convites de companhia em que o peregrino é uma das pontas.
  Stream<List<CompanionInvite>> watchCompanionInvites() {
    final uid = _uid;
    if (!isActive || uid == null) return const Stream.empty();
    return _db
        .collection('companionInvites')
        .where('participantIds', arrayContains: uid)
        .snapshots()
        .map(
          (snap) => [
            for (final doc in snap.docs)
              ?CompanionInvite.fromDoc(doc.id, doc.data()),
          ],
        );
  }

  Future<bool> sendCompanionNudge({
    required String code,
    required String fromName,
    required String message,
  }) async {
    if (!isActive) return false;
    final normalized = code.trim().toUpperCase();
    final text = message.trim();
    if (normalized.length < 4 || text.isEmpty) return false;
    final today = _todayKey();
    try {
      final ref = _db.doc('companies/$normalized');
      await _db.runTransaction((tx) async {
        final doc = await tx.get(ref);
        if (!doc.exists || doc.data() == null) {
          throw StateError('missing');
        }
        final data = doc.data()!;
        if (data['endedAt'] != null) throw StateError('missing');
        final hostId = data['hostId'] as String? ?? '';
        final guestId = data['guestId'] as String?;
        if (hostId != _uid && guestId != _uid) {
          throw StateError('forbidden');
        }
        if (guestId == null || guestId.isEmpty) {
          throw StateError('awaiting');
        }
        final previousFrom = data['nudgeFromId'] as String?;
        final previousDay = data['nudgeDay'] as String?;
        if (previousFrom == _uid && previousDay == today) {
          throw StateError('already');
        }
        tx.set(ref, {
          'nudgeFromId': _uid,
          'nudgeFromName': fromName.trim().isEmpty
              ? 'Companheiro'
              : fromName.trim(),
          'nudgeMessage': text,
          'nudgeDay': today,
          'nudgeAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });
      return true;
    } on StateError catch (e) {
      if (e.message == 'already') return true;
      debugPrint('Falha ao acenar na companhia: $e');
      return false;
    } catch (e) {
      debugPrint('Falha ao acenar na companhia: $e');
      return false;
    }
  }

  /// Sair encerra a dupla para os dois: o doc ganha `endedAt` e o parceiro
  /// deixa de vê-la no próximo refresh. Host sozinho (convite aberto) apaga.
  /// `false` só quando a nuvem não confirmou — quem chama mantém a dupla.
  Future<bool> leaveCompanion(String code) async {
    if (!isActive) return true;
    final normalized = code.trim().toUpperCase();
    try {
      final ref = _db.doc('companies/$normalized');
      final DocumentSnapshot<Map<String, dynamic>> doc;
      try {
        doc = await ref.get();
      } on FirebaseException catch (e) {
        // Sem leitura = já não é desta pessoa.
        if (e.code == 'permission-denied') return true;
        rethrow;
      }
      if (!doc.exists || doc.data() == null) return true;
      final data = doc.data()!;
      if (data['endedAt'] != null) return true;
      final hostId = data['hostId'] as String? ?? '';
      final guestId = data['guestId'] as String?;
      final hasGuest = guestId != null && guestId.isNotEmpty;
      if (hostId != _uid && guestId != _uid) return true;
      if (hostId == _uid && !hasGuest) {
        await ref.delete();
        return true;
      }
      await ref.update({
        'endedAt': FieldValue.serverTimestamp(),
        'endedBy': _uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Falha ao sair da companhia: $e');
      return false;
    }
  }

  /// Quem me reconheceu e ainda não foi recebido.
  Stream<List<Recognition>> watchIncomingRecognitions() {
    if (!isActive) return const Stream.empty();
    return _db
        .collection('users/$_uid/recognitions')
        .where('seen', isEqualTo: false)
        .limit(24)
        .snapshots()
        .map((snap) {
          final list = <Recognition>[];
          for (final doc in snap.docs) {
            final parsed = _recognitionFromDoc(doc.id, doc.data());
            if (parsed == null || parsed.toUid != _uid) continue;
            list.add(parsed);
          }
          list.sort((a, b) {
            final ad = a.createdAt;
            final bd = b.createdAt;
            if (ad == null && bd == null) return 0;
            if (ad == null) return 1;
            if (bd == null) return -1;
            return bd.compareTo(ad);
          });
          return list;
        });
  }

  /// Histórico recente — visto e ainda não visto.
  Future<List<Recognition>> fetchRecentRecognitions({int limit = 40}) async {
    if (!isActive) return const [];
    try {
      final snap = await _db
          .collection('users/$_uid/recognitions')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();
      final list = <Recognition>[];
      for (final doc in snap.docs) {
        final parsed = _recognitionFromDoc(doc.id, doc.data());
        if (parsed == null || parsed.toUid != _uid) continue;
        list.add(parsed);
      }
      return list;
    } catch (e) {
      debugPrint('Falha ao buscar histórico de reconhecimentos: $e');
      // Sem índice / createdAt: cai no que ainda não foi recebido.
      try {
        final snap = await _db
            .collection('users/$_uid/recognitions')
            .limit(limit)
            .get();
        final list = <Recognition>[];
        for (final doc in snap.docs) {
          final parsed = _recognitionFromDoc(doc.id, doc.data());
          if (parsed == null || parsed.toUid != _uid) continue;
          list.add(parsed);
        }
        list.sort((a, b) {
          final ad = a.createdAt;
          final bd = b.createdAt;
          if (ad == null && bd == null) return 0;
          if (ad == null) return 1;
          if (bd == null) return -1;
          return bd.compareTo(ad);
        });
        return list;
      } catch (e2) {
        debugPrint('Falha no fallback de reconhecimentos: $e2');
        return const [];
      }
    }
  }

  Recognition? _recognitionFromDoc(String id, Map<String, dynamic> data) {
    final kind = RecognitionKind.parse(data['kind'] as String?);
    final fromUid = (data['fromUid'] as String?)?.trim() ?? '';
    final toUid = (data['toUid'] as String?)?.trim() ?? '';
    final rawSubject = (data['subjectKey'] as String?)?.trim() ?? '';
    // Medalha de degrau aposentado (ex.: faísca de 3 dias, v3.2) conta no
    // degrau que a substituiu.
    final subjectKey = kind == RecognitionKind.medal
        ? PilgrimMedalCatalog.retiredToCurrent[rawSubject] ?? rawSubject
        : rawSubject;
    if (kind == null || fromUid.isEmpty || toUid.isEmpty) return null;
    if (!Recognition.validSubject(kind, subjectKey)) return null;
    DateTime? createdAt;
    final raw = data['createdAt'];
    if (raw is Timestamp) createdAt = raw.toDate();
    return Recognition(
      id: id,
      fromUid: fromUid,
      fromName: recognitionFromName((data['fromName'] as String?) ?? ''),
      toUid: toUid,
      kind: kind,
      subjectKey: subjectKey,
      createdAt: createdAt,
    );
  }

  /// Um toque. O doc id impede reconhecer de novo a mesma cena ou medalha.
  Future<RecognitionGiveStatus> giveRecognition({
    required String toUid,
    required String fromName,
    required RecognitionKind kind,
    required String subjectKey,
  }) async {
    if (!isActive || _uid == null || _uid == toUid) {
      return RecognitionGiveStatus.failed;
    }
    if (!Recognition.validSubject(kind, subjectKey)) {
      return RecognitionGiveStatus.failed;
    }
    final id = Recognition.docId(
      fromUid: _uid!,
      toUid: toUid,
      kind: kind,
      subjectKey: subjectKey,
    );
    final ref = _db.doc('users/$toUid/recognitions/$id');
    try {
      await ref.set({
        'fromUid': _uid,
        'fromName': recognitionFromName(fromName),
        'toUid': toUid,
        'kind': kind.name,
        'subjectKey': subjectKey,
        'seen': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return RecognitionGiveStatus.given;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        try {
          final snap = await ref.get();
          if (snap.exists && snap.data()?['fromUid'] == _uid) {
            return RecognitionGiveStatus.already;
          }
        } catch (readError) {
          debugPrint('Falha ao confirmar reconhecimento: $readError');
        }
      }
      debugPrint('Falha ao reconhecer: $e');
      return RecognitionGiveStatus.failed;
    } catch (e) {
      debugPrint('Falha ao reconhecer: $e');
      return RecognitionGiveStatus.failed;
    }
  }

  /// Quem enviou pode retirar o reconhecimento.
  Future<bool> revokeRecognition({
    required String toUid,
    required RecognitionKind kind,
    required String subjectKey,
  }) async {
    if (!isActive || _uid == null || _uid == toUid) return false;
    if (!Recognition.validSubject(kind, subjectKey)) return false;
    final id = Recognition.docId(
      fromUid: _uid!,
      toUid: toUid,
      kind: kind,
      subjectKey: subjectKey,
    );
    final ref = _db.doc('users/$toUid/recognitions/$id');
    try {
      await ref.delete();
      return true;
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') return true;
      debugPrint('Falha ao retirar reconhecimento: $e');
      return false;
    } catch (e) {
      debugPrint('Falha ao retirar reconhecimento: $e');
      return false;
    }
  }

  Future<bool> acknowledgeRecognitions(List<String> ids) async {
    if (!isActive || ids.isEmpty) return false;
    try {
      final batch = _db.batch();
      for (final id in ids) {
        if (id.trim().isEmpty) continue;
        batch.update(_db.doc('users/$_uid/recognitions/$id'), {'seen': true});
      }
      await batch.commit();
      return true;
    } catch (e) {
      debugPrint('Falha ao receber reconhecimentos: $e');
      return false;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    unawaited(_authSub?.cancel());
    super.dispose();
  }
}

/// Grupo cheio ([kRoomMemberLimit] pessoas).
class RoomFullException implements Exception {
  const RoomFullException();
}

/// Grupo encerrado pelo líder: não aceita gente nova até reabrir.
class RoomClosedException implements Exception {
  const RoomClosedException();
}

/// Dias da semana corrente (1 = seg … 7 = dom) presentes em [playDates].
List<int> roomWeekDays(List<String> playDates, [DateTime? now]) {
  final week = LeagueService.weekKey(now);
  final days = <int>{};
  for (final raw in playDates) {
    if (raw.length < 10) continue;
    final key = raw.substring(0, 10);
    if (key.compareTo(week) < 0) continue;
    final d = DateTime.tryParse(key);
    if (d != null) days.add(d.weekday);
  }
  return days.toList()..sort();
}
