import '../data/entry_trails.dart';
import '../models/trail.dart';

/// Regras puras do Peregrino+: quando o recurso fica aberto.
class PlusAccess {
  PlusAccess._();

  /// Dias de graça após a data de fim gravada: cobre falha de rede/loja
  /// e problema de cobrança sem liberar para sempre.
  static const graceDays = 7;

  /// Pioneiro: vitalício de lançamento (compra única, 200 vagas).
  static const pioneerProductId = 'plus_pioneer_lifetime';

  /// Anual de lançamento antigo (só testadores). Ainda dá o selo.
  static const pioneerLegacyProductId = 'plus_founder_annual';

  /// Casal e Família: vagas extras de cada produto (o titular já é uma
  /// pessoa). Espelha `FAMILY_PRODUCTS` em functions/family.js.
  static const familySeats = {
    'plus_casal_annual': 1,
    'plus_familia3_annual': 2,
    'plus_familia4_annual': 3,
  };

  /// Vagas extras do produto, ou 0 se não é plano de família.
  static int familySeatsFor(String? id) =>
      id == null ? 0 : familySeats[baseProductId(id)] ?? 0;

  static bool isFamilyProduct(String? id) => familySeatsFor(id) > 0;

  /// Trilhas que alguém com o Peregrino+ liberou para este peregrino
  /// (passe de trilha). Espelho de `ProgressService.giftedTrails`, que
  /// grava aqui a cada mudança.
  static Set<String> giftedTrails = const {};

  /// A trilha faz parte do Peregrino+ (sem olhar os passes recebidos).
  /// A Bíblia capítulo a capítulo (Antigo e Novo Testamento, todos os
  /// livros) é grátis. Panorama, temas, Vida Cristã e Teologia são Peregrino+. As cenas do
  /// Sermão continuam grátis pela trilha de Mateus. As trilhas de entrada
  /// (motivo do onboarding e dores) são a porta do app: grátis inteiras.
  static bool trailInPlus(Trail trail) =>
      trail.journey.requiresPlus && !EntryTrails.slugs.contains(trail.slug);

  /// A trilha pede o Plus para este peregrino: é do Plus e ninguém a
  /// liberou para ele com um passe.
  static bool trailIsPlus(Trail trail) =>
      trailInPlus(trail) && !giftedTrails.contains(trail.slug);

  /// A cena pede Plus? Numa trilha Plus, todas pedem: não há cena de
  /// amostra (o teste grátis da loja faz esse papel).
  static bool missionNeedsPlus(Trail trail, String missionSlug) =>
      trailIsPlus(trail) && trail.missionSlugs.contains(missionSlug);

  /// [trail] está fechada esperando [blocker], que só termina com o Plus?
  /// Sem o Plus, "Termine [blocker] para abrir" não tem como acontecer.
  static bool waitsOnPlus(Trail trail, Trail? blocker) =>
      blocker != null && trailIsPlus(trail) && trailIsPlus(blocker);

  /// Peregrino+ de outra pessoa pelo doc público `users/{uid}`
  /// (`plusActive`, gravado só pelo servidor). A data de fim saiu do
  /// público (dez/2026, `plusState`); perfil antigo que ainda a tem: fim
  /// vencido além da graça não conta, mesmo com `plusActive` atrasado.
  static bool profileHasPlus(
    Map<String, dynamic>? data, {
    required DateTime now,
  }) {
    if (data == null || data['plusActive'] != true) return false;
    final raw = data['plusExpiresAt'];
    final expires = raw is String ? DateTime.tryParse(raw) : null;
    if (expires == null) return true;
    return now.isBefore(expires.add(const Duration(days: graceDays)));
  }

  static bool isPioneerProduct(String? id) {
    if (id == null) return false;
    final base = baseProductId(id);
    return base == pioneerProductId || base == pioneerLegacyProductId;
  }

  /// Id do produto sem o plano base do Android (`plus_annual:annual` →
  /// `plus_annual`). Comparar ids de loja sempre por aqui: o pacote da
  /// oferta traz o plano base e o entitlement às vezes não.
  static String baseProductId(String id) => id.split(':').first;

  /// Aberto para quem tem Plus (assinatura, promoção ou graça do cache).
  ///
  /// Sem loja **configurada** (build sem chaves, de propósito) nada fecha:
  /// não há o que comprar. Loja configurada com oferta vazia/falha de rede
  /// NÃO abre — era o vazamento fail-open: bastava a oferta não carregar
  /// para todo o Plus ficar grátis e sem nenhuma oferta na tela.
  static bool featuresOpen({
    required bool hasPlus,
    required bool storeConfigured,
  }) => hasPlus || !storeConfigured;

  /// O cache do último entitlement conhecido ainda vale?
  ///
  /// Vale até a data de fim; vitalício não vence. Depois do fim, só a
  /// janela de [graceDays] — tempo de a loja responder ou o pagamento
  /// se recuperar. Sem data gravada, não há graça.
  static bool cachedPlusActive({
    required bool cachedPlus,
    required DateTime? expiresAt,
    required DateTime now,
  }) {
    if (!cachedPlus) return false;
    if (expiresAt == null) return true;
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(expiresAt.year, expiresAt.month, expiresAt.day);
    return !today.isAfter(end.add(const Duration(days: graceDays)));
  }
}
