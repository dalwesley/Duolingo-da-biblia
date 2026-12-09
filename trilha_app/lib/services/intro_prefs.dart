import 'package:shared_preferences/shared_preferences.dart';

/// Telas de apresentação em tela cheia (Ato 1 da Fornalha e as quatro de
/// Juntos).
enum AppIntro { fornalha, companion, challenge, caravan, groups }

/// Quando cada apresentação aparece: uma vez por abertura do app até a
/// pessoa marcar "Não mostrar de novo". Em Ajustes ela liga ou desliga
/// todas de uma vez.
abstract final class IntroPrefs {
  /// As chaves antigas ficam (quem já viu antes desta versão conta como
  /// "não mostrar de novo").
  static String _key(AppIntro intro) => intro == AppIntro.fornalha
      ? 'fornalha_intro_seen'
      : 'juntos_intro_seen_${intro.name}';

  /// Já mostradas (ou conferidas) nesta abertura do app.
  static final _session = <AppIntro>{};

  /// Marca [intro] como conferida nesta sessão. `false` se já estava.
  static bool claimSession(AppIntro intro) => _session.add(intro);

  /// Devolve a vez nesta sessão (ex.: havia outra tela por cima).
  static void releaseSession(AppIntro intro) => _session.remove(intro);

  /// A pessoa pediu para não ver de novo? Sem preferências, conta como sim
  /// (melhor não mostrar do que mostrar a todo momento).
  static Future<bool> dismissed(AppIntro intro) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_key(intro)) ?? false;
    } catch (_) {
      return true;
    }
  }

  static Future<void> setDismissed(AppIntro intro, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key(intro), value);
    } catch (_) {}
  }

  /// Ajustes: ligado se alguma ainda aparece.
  static Future<bool> anyOn() async {
    for (final i in AppIntro.values) {
      if (!await dismissed(i)) return true;
    }
    return false;
  }

  /// Ajustes: liga ou desliga todas. Ligar devolve a vez nesta sessão, para
  /// aparecerem já na próxima visita.
  static Future<void> setAll({required bool show}) async {
    for (final i in AppIntro.values) {
      await setDismissed(i, !show);
    }
    if (show) _session.clear();
  }
}
