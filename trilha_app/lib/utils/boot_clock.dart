import 'package:flutter/foundation.dart';

/// Relógio do boot: marca quanto tempo depois do `main()` cada etapa
/// chegou (`[STWAY:Perf] home pronta +2310ms`). Só imprime fora do release.
class BootClock {
  BootClock._();

  static final Stopwatch _watch = Stopwatch();
  static final Set<String> _once = {};

  static void start() {
    if (!_watch.isRunning) _watch.start();
  }

  static int get elapsedMs => _watch.elapsedMilliseconds;

  /// Marca uma etapa. Com [once], só a primeira vez conta.
  static void mark(String label, {bool once = true}) {
    if (kReleaseMode || !_watch.isRunning) return;
    if (once && !_once.add(label)) return;
    debugPrint('[STWAY:Perf] $label +${_watch.elapsedMilliseconds}ms');
  }
}
