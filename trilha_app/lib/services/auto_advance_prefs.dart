import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Acerto avança sozinho: se está ligado e quantos segundos a contagem dura.
/// Guardado no aparelho; o painel de acerto e as Configurações leem daqui.
class AutoAdvancePrefs extends ChangeNotifier {
  AutoAdvancePrefs._();
  static final instance = AutoAdvancePrefs._();

  static const _enabledKey = 'feedback_auto_advance';
  static const _secondsKey = 'feedback_auto_advance_seconds';

  /// Escolhas da contagem, em segundos.
  static const choices = [4, 7, 10, 15];
  static const defaultSeconds = 7;

  bool _enabled = true;
  int _seconds = defaultSeconds;
  bool _loaded = false;

  bool get enabled => _enabled;
  int get seconds => _seconds;
  bool get loaded => _loaded;
  Duration get duration => Duration(seconds: _seconds);

  Future<void> load() async {
    if (_loaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _enabled = prefs.getBool(_enabledKey) ?? true;
      final s = prefs.getInt(_secondsKey);
      if (s != null && choices.contains(s)) _seconds = s;
    } catch (_) {}
    _loaded = true;
    notifyListeners();
  }

  Future<void> setEnabled(bool on) async {
    if (_enabled == on) return;
    _enabled = on;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledKey, on);
    } catch (_) {}
  }

  Future<void> setSeconds(int seconds) async {
    if (_seconds == seconds || !choices.contains(seconds)) return;
    _seconds = seconds;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_secondsKey, seconds);
    } catch (_) {}
  }
}
