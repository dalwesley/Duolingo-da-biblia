import '../l10n/l10n_global.dart';

/// Copy de sequência em risco — calmo, no mundo do caminho: o que está em
/// risco, quanto tempo falta, o que fazer. Sem poeira nem perseguição.
class DustCopy {
  DustCopy._();

  static int get _tick => DateTime.now().day * 17 + DateTime.now().hour * 3;

  // ── Tela: linha de risco e do herói ──────────────────────────────────────

  static String uiRiskLine({required bool hasFreeze}) {
    final l = L10n.current;
    if (hasFreeze) {
      return _pick([l.dustUiFreeze1, l.dustUiFreeze2, l.dustUiFreeze3]);
    }
    return _pick([l.dustUiNoFreeze1, l.dustUiNoFreeze2, l.dustUiNoFreeze3]);
  }

  /// Linha do hero card (com countdown). Uma frase: o que acaba, quando, o que fazer.
  static String heroRiskLine({
    required String countdown,
    required bool hasFreeze,
    int streak = 0,
  }) {
    final l = L10n.current;
    // ≤1 dia: "a sequência" sem número (o plural =0/=1 cobre).
    final n = streak < 0 ? 0 : streak;
    if (hasFreeze) {
      return l.dustHeroRiskFreeze(n, countdown);
    }
    return l.dustHeroRiskNoFreeze(n, countdown);
  }

  /// Buraco já aberto (ontem vazio). Gelo da semana não cobre de novo.
  static String heroGapLine({required bool hasFreeze}) {
    final l = L10n.current;
    if (hasFreeze) {
      return l.dustHeroGapFreeze;
    }
    return l.dustHeroGapNoFreeze;
  }

  static String _pick(List<String> options) {
    if (options.isEmpty) return '';
    return options[_tick.abs() % options.length];
  }
}
