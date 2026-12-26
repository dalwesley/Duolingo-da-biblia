import '../l10n/app_language.dart';
import '../l10n/content_overlay.dart';
import '../l10n/l10n_global.dart';
import '../models/season_walk.dart';
import '../utils/liturgical_calendar.dart';
import '../utils/season_walk_debug.dart';
import 'season_walk_routes.dart';

/// Playlists da Caminhada — só temporadas litúrgicas. Missões já no cânon.
class SeasonWalkCatalog {
  SeasonWalkCatalog._();

  /// Arte de fundo do card e do compartilhamento da estação.
  static String artAsset(SeasonWalkKind kind) => switch (kind) {
    SeasonWalkKind.advent => 'assets/art/journey_novoTestamento.jpg',
    SeasonWalkKind.lent => 'assets/art/journey_oracao.jpg',
  };

  /// Arte do card enquanto a próxima estação está longe: a estrada que sobe
  /// até a cidade. Não é a de nenhuma estação, para não sugerir qual vem.
  static const waitingArt = 'assets/art/journey_panorama.jpg';

  /// Nome da trilha no teaser de dia bloqueado (curiosidade, sem spoiler da cena).
  /// EN/ES vêm do overlay; PT cai no rótulo canônico do banco.
  static String trailTeaser(String slug) {
    final overlay = ContentOverlay.instance.trailField(slug, 'title');
    if (overlay != null && overlay.isNotEmpty) return overlay;
    return switch (slug) {
      'genesis-1-11' => 'Gênesis 1–11',
      'genesis-12-50' => 'Gênesis 12–50',
      'exodo' => 'Êxodo',
      'evangelhos' => 'Os Quatro Evangelhos',
      'sermao-do-monte' => 'Sermão do Monte',
      'oracao' => 'Oração',
      'salmos' => 'Salmos',
      'filipenses' => 'Filipenses',
      'miqueias' => 'Miqueias',
      _ => slug,
    };
  }

  static SeasonWalkDay _day(
    int i,
    String slug,
    String trail,
    String title,
    String insight,
  ) => SeasonWalkDay(
    index: i,
    missionSlug: slug,
    trailSlug: trail,
    title: title,
    insight: insight,
  );

  /// Mesmo roteiro todo ano; id e título levam o ano do início.
  static SeasonWalkCampaign advent(DateTime start) {
    final l = L10n.current;
    return SeasonWalkCampaign(
      id: 'advento-${start.year}',
      kind: SeasonWalkKind.advent,
      title: l.medalAdventVaultTitle('${start.year}'),
      subtitle: l.seasonWalkAdvento2026Subtitle,
      start: DateTime(start.year, start.month, start.day),
      // O banco pode trocar a cena de um dia (campaigns/{id}.route).
      days: SeasonWalkRoutes.instance.apply(
        'advento-${start.year}',
        _adventDays(l),
      ),
    );
  }

  static List<SeasonWalkCampaign> all([DateTime? now]) {
    final day = now == null
        ? SeasonWalkDebug.today()
        : DateTime(now.year, now.month, now.day);
    // O do ano que vem entra para a Home contar até ele depois do Natal.
    return [
      advent(LiturgicalCalendar.adventStart(day.year)),
      advent(LiturgicalCalendar.adventStart(day.year + 1)),
    ];
  }

  /// Campanha visível: janela ativa, senão a próxima.
  /// Sem [now], usa o relógio da Caminhada ([SeasonWalkDebug.today]).
  static SeasonWalkCampaign current([DateTime? now]) {
    final day = now == null
        ? SeasonWalkDebug.today()
        : DateTime(now.year, now.month, now.day);
    final campaigns = all(day);
    for (final c in campaigns) {
      if (c.contains(day)) return c;
    }
    SeasonWalkCampaign? next;
    for (final c in campaigns) {
      if (c.start.isAfter(day) &&
          (next == null || c.start.isBefore(next.start))) {
        next = c;
      }
    }
    return next ?? campaigns.last;
  }

  /// Dias depois do fim em que a temporada ainda credita cena atrasada e
  /// sobe o peregrino — mesma graça das medalhas do Advento.
  static const graceDays = 7;

  /// Temporada que acabou há até [graceDays] dias ([current] já aponta a
  /// próxima). Null fora dessa janela.
  static SeasonWalkCampaign? justEnded([DateTime? now]) {
    final day = now == null
        ? SeasonWalkDebug.today()
        : DateTime(now.year, now.month, now.day);
    // Ano anterior também: um Advento que começa em dezembro pode acabar
    // depois do Natal e a graça cruzar o Ano-Novo.
    for (final year in [day.year - 1, day.year]) {
      final c = advent(LiturgicalCalendar.adventStart(year));
      final graceEnd = DateTime(c.end.year, c.end.month, c.end.day + graceDays);
      if (day.isAfter(c.end) && !day.isAfter(graceEnd)) return c;
    }
    return null;
  }

  /// Registro do dia da Caminhada que tem a cena [slug] ("advento-2026:d02"),
  /// na campanha atual ou na que acabou há pouco, só de dia já aberto. Feita
  /// por dentro da Caminhada, a cena vale como nova uma vez por dia da
  /// campanha, mesmo já feita na trilha (decisão 2026-12-18). Null = a
  /// cena não é de nenhum dia aberto.
  static String? dayKeyFor(String slug, [DateTime? now]) {
    final day = now == null
        ? SeasonWalkDebug.today()
        : DateTime(now.year, now.month, now.day);
    for (final c in [current(day), ?justEnded(day)]) {
      for (final d in c.days) {
        if (d.missionSlug != slug || d.dateOn(c.start).isAfter(day)) continue;
        return '${c.id}:d${d.index.toString().padLeft(2, '0')}';
      }
    }
    return null;
  }

  static SeasonWalkAccess access({
    required SeasonWalkCampaign campaign,
    required int index,
    required DateTime today,
    required bool plusOpen,
  }) {
    final item = campaign.dayAt(index);
    if (item == null) return SeasonWalkAccess.lockedFuture;
    final day = DateTime(today.year, today.month, today.day);
    final date = item.dateOn(campaign.start);
    if (date.isAfter(day)) return SeasonWalkAccess.lockedFuture;
    if (SeasonWalkAccess.needsPlusDay(index, campaignId: campaign.id) &&
        !plusOpen) {
      return SeasonWalkAccess.lockedPlus;
    }
    return SeasonWalkAccess.open;
  }

  static const _g = 'genesis-1-11';
  static const _g12 = 'genesis-12-50';
  static const _exo = 'exodo';
  static const _evg = 'evangelhos';
  static const _sm = 'sermao-do-monte';
  static const _or = 'oracao';
  static const _sl = 'salmos';
  static const _fp = 'filipenses';
  static const _mq = 'miqueias';

  static List<SeasonWalkDay> _adventDays(AppLocalizations l) => [
    _day(
      1,
      'evg-01-encarnacao',
      _evg,
      l.seasonWalkAdvento2026Day01Title,
      l.seasonWalkAdvento2026Day01Insight,
    ),
    _day(
      2,
      'gen-01-criador',
      _g,
      l.seasonWalkAdvento2026Day02Title,
      l.seasonWalkAdvento2026Day02Insight,
    ),
    _day(
      3,
      'gen-03-imagem',
      _g,
      l.seasonWalkAdvento2026Day03Title,
      l.seasonWalkAdvento2026Day03Insight,
    ),
    _day(
      4,
      'gen12-01-chamado',
      _g12,
      l.seasonWalkAdvento2026Day04Title,
      l.seasonWalkAdvento2026Day04Insight,
    ),
    _day(
      5,
      'gen12-04-alianca-estrelas',
      _g12,
      l.seasonWalkAdvento2026Day05Title,
      l.seasonWalkAdvento2026Day05Insight,
    ),
    _day(
      6,
      'gen12-09-moria',
      _g12,
      l.seasonWalkAdvento2026Day06Title,
      l.seasonWalkAdvento2026Day06Insight,
    ),
    _day(
      7,
      'exo-02-moises',
      _exo,
      l.seasonWalkAdvento2026Day07Title,
      l.seasonWalkAdvento2026Day07Insight,
    ),
    _day(
      8,
      'exo-04-pascoa',
      _exo,
      l.seasonWalkAdvento2026Day08Title,
      l.seasonWalkAdvento2026Day08Insight,
    ),
    _day(
      9,
      'sm-01-rei-no-monte',
      _sm,
      l.seasonWalkAdvento2026Day09Title,
      l.seasonWalkAdvento2026Day09Insight,
    ),
    _day(
      10,
      'sm-02-pobres-de-espirito',
      _sm,
      l.seasonWalkAdvento2026Day10Title,
      l.seasonWalkAdvento2026Day10Insight,
    ),
    _day(
      11,
      'sm-03-os-que-choram',
      _sm,
      l.seasonWalkAdvento2026Day11Title,
      l.seasonWalkAdvento2026Day11Insight,
    ),
    _day(
      12,
      'sm-08-pacificadores',
      _sm,
      l.seasonWalkAdvento2026Day12Title,
      l.seasonWalkAdvento2026Day12Insight,
    ),
    _day(
      13,
      'evg-02-batismo',
      _evg,
      l.seasonWalkAdvento2026Day13Title,
      l.seasonWalkAdvento2026Day13Insight,
    ),
    _day(
      14,
      'evg-04-sermao',
      _evg,
      l.seasonWalkAdvento2026Day14Title,
      l.seasonWalkAdvento2026Day14Insight,
    ),
    _day(
      15,
      'or-01-pai-nosso',
      _or,
      l.seasonWalkAdvento2026Day15Title,
      l.seasonWalkAdvento2026Day15Insight,
    ),
    _day(
      16,
      'salmos-louvor-02-o-senhor-e-o-meu-pas',
      _sl,
      l.seasonWalkAdvento2026Day16Title,
      l.seasonWalkAdvento2026Day16Insight,
    ),
    _day(
      17,
      'fp-02-humildade',
      _fp,
      l.seasonWalkAdvento2026Day17Title,
      l.seasonWalkAdvento2026Day17Insight,
    ),
    _day(
      18,
      'evg-05-parabolas',
      _evg,
      l.seasonWalkAdvento2026Day18Title,
      l.seasonWalkAdvento2026Day18Insight,
    ),
    _day(
      19,
      'evg-06-milagres',
      _evg,
      l.seasonWalkAdvento2026Day19Title,
      l.seasonWalkAdvento2026Day19Insight,
    ),
    _day(
      20,
      'sm-21-tesouros-e-ansiedade',
      _sm,
      l.seasonWalkAdvento2026Day20Title,
      l.seasonWalkAdvento2026Day20Insight,
    ),
    _day(
      21,
      'evg-07-ceia',
      _evg,
      l.seasonWalkAdvento2026Day21Title,
      l.seasonWalkAdvento2026Day21Insight,
    ),
    _day(
      22,
      'evg-08-cruz',
      _evg,
      l.seasonWalkAdvento2026Day22Title,
      l.seasonWalkAdvento2026Day22Insight,
    ),
    _day(
      23,
      'evg-09-ressurreicao',
      _evg,
      l.seasonWalkAdvento2026Day23Title,
      l.seasonWalkAdvento2026Day23Insight,
    ),
    _day(
      24,
      'gen-04-descanso',
      _g,
      l.seasonWalkAdvento2026Day24Title,
      l.seasonWalkAdvento2026Day24Insight,
    ),
    _day(
      25,
      'fp-01-alegria',
      _fp,
      l.seasonWalkAdvento2026Day25Title,
      l.seasonWalkAdvento2026Day25Insight,
    ),
    // Véspera de Natal: Belém, de onde sai o Rei (Mq 5:2). Até a 1.0.49
    // era Fome de justiça; o servidor do prêmio conta o número do dia.
    _day(
      26,
      'mq-04-belem',
      _mq,
      l.seasonWalkAdvento2026Day26Title,
      l.seasonWalkAdvento2026Day26Insight,
    ),
  ];
}
