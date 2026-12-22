import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/curated_trails.dart';
import '../data/season_walk_catalog.dart';
import '../data/trail_repository.dart';
import '../services/fornalha_service.dart';
import '../services/league_service.dart';
import '../services/plus_log.dart';
import '../services/progress_service.dart';
import '../services/remote_config_service.dart';
import '../utils/store_rating_pace.dart';
import '../utils/juntos_invite_pace.dart';
import '../models/advent_prize.dart';
import '../models/room_week.dart';
import '../services/advent_prize_service.dart';
import '../services/family_service.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/layout_utils.dart';
import '../utils/liturgical_calendar.dart';
import '../utils/home_support.dart';
import '../utils/plus_offers.dart';
import '../utils/season_walk_debug.dart';
import '../widgets/fornalha_intro.dart';
import '../widgets/juntos_intro.dart';
import '../services/intro_prefs.dart';
import '../widgets/fornalha_sheet.dart';
import '../widgets/store_rating_sheet.dart';
import '../widgets/juntos_invite_sheet.dart';
import '../widgets/whats_new_sheet.dart';
import '../widgets/new_trail_sheet.dart';
import '../utils/new_trails.dart';
import '../models/trail.dart';
import 'trail_map_screen.dart';
import '../widgets/family_plan.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/daily_chest_sheet.dart';
import '../widgets/immersive_background.dart';
import '../widgets/plus_offer_sheet.dart';
import '../widgets/relic_panel.dart';
import '../widgets/top_bar.dart';
import '../widgets/ui_primitives.dart';
import '../widgets/year_review_home_card.dart';
import 'cord_lab_screen.dart';
import 'gesture_lab_screen.dart';
import 'lesson_screen.dart';
import 'paywall_screen.dart';
import 'room_reveal_screen.dart';
import 'support_screen.dart';
import 'weekly_review_screen.dart';
import 'year_review_screen.dart';
import '../data/year_review.dart';
import '../services/backend_service.dart';
import '../services/month_close_service.dart';
import 'month_close_screen.dart';

/// Laboratório do Peregrino+ — só em build de desenvolvimento ([kDebugMode]).
///
/// Simula assinatura, apoio, promoção e loja, e cria dados de teste para a
/// revisão da semana e Minha caminhada. Textos fixos em português de
/// propósito: a tela não vai para a loja.
class PlusLabScreen extends StatefulWidget {
  const PlusLabScreen({super.key});

  @override
  State<PlusLabScreen> createState() => _PlusLabScreenState();
}

class _PlusLabScreenState extends State<PlusLabScreen> {
  bool _busy = false;

  /// Liga: "Abrir cena com estudo" pula gestos e cai na placa Hoje.
  bool _startAtInsight = true;

  /// Liga: mostra o slide do postal no carrossel (só preview de UI).
  bool _previewPostal = true;

  String _ymd(DateTime? d) =>
      d == null ? '—' : d.toIso8601String().substring(0, 10);

  DateTime _inDays(int n) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + n);
  }

  /// Fechamento de mentira (sem [myUid]: não reivindica selo).
  void _openFakeReveal({required bool plan}) {
    RoomRevealScreen.open(
      context,
      roomName: 'Célula Esperança',
      isLeader: true,
      closing: RoomClosing(
        week: 'lab-${plan ? 'plan' : 'week'}',
        groupPct: 78,
        members: 8,
        faithful: const ['a', 'b', 'c'],
        constant: const ['d'],
        grown: const ['e'],
        names: const {
          'a': 'Ana',
          'b': 'Lucas',
          'c': 'Davi',
          'd': 'Marta',
          'e': 'Pedro',
        },
        studyTitle: plan ? null : 'Êxodo · O sangue na porta',
        readingLabel: plan ? null : 'Êxodo 12–14',
        planTitle: plan ? 'Êxodo em 7 dias' : null,
        planDays: plan ? 7 : null,
      ),
    );
  }

  void _toast(String message) {
    if (!mounted) return;
    showAppToastFor(context, message: message);
  }

  Future<void> _seedWeek() async {
    setState(() => _busy = true);
    final progress = context.read<ProgressService>();
    final trails = await TrailRepository().getTrails();
    final slugs = <String>[];
    for (final trail in trails) {
      if (trail.comingSoon) continue;
      for (final mod in trail.modules) {
        for (final m in mod.missions) {
          if (slugs.length < 3) slugs.add(m.slug);
        }
      }
      if (slugs.length >= 3) break;
    }
    await progress.debugSeedReviewWeek(slugs);
    if (!mounted) return;
    setState(() => _busy = false);
    _toast('Semana criada: ${slugs.join(', ')}');
  }

  /// Qual opção de promoção está valendo agora (para marcar o botão).
  String _promoChoice(SubscriptionService sub) {
    if (!sub.debugPromoOverride) return 'rc';
    final until = sub.launchPromoDate;
    if (until == null) return 'none';
    return switch (until.difference(_inDays(0)).inDays) {
      20 => '20',
      5 => '5',
      -1 => 'ended',
      _ => 'other',
    };
  }

  void _setPromo(
    SubscriptionService sub, {
    bool override = true,
    DateTime? until,
  }) {
    sub.debugSetPromo(override: override, until: until);
    final date = _ymd(sub.launchPromoDate);
    final store = sub.isConfigured;
    _toast(switch ((override, sub.launchPromoActive, until)) {
      (false, _, _) =>
        'Remote Config: ${sub.launchPromoDate == null ? 'sem promoção' : 'até $date'}',
      (_, true, _) => 'Promoção até $date: todos têm o Peregrino+',
      (_, false, _) when !store =>
        'Sem promoção e sem loja: nada trava. Ligue a loja falsa',
      (_, false, null) => 'Sem promoção: sem assinatura, o Plus trava',
      _ => 'Promoção encerrada ($date): sem assinatura, o Plus trava',
    });
  }

  /// Roda a mesma regra da oferta automática da Home e mostra o resultado.
  Future<void> _runRule() async {
    final sub = context.read<SubscriptionService>();
    final progress = context.read<ProgressService>();
    final state = await loadPlusOfferState();
    final week = LeagueService.weekKey();
    final storeReady = sub.isConfigured && sub.availablePackages.isNotEmpty;
    final promo = sub.launchPromoDate;
    final scenes = progress.completedMissions.length;
    final kind = PlusOffers.pick(
      today: DateTime.now(),
      paid: sub.isPeregrinoPlus,
      storeReady: storeReady,
      scenesDone: scenes,
      accountAgeDays: progress.accountAgeDays,
      promoUntil: promo,
      shown: state.shown,
      lastOfferWeek: state.lastWeek,
      thisWeek: week,
    );
    if (!mounted) return;
    if (kind != null) {
      await showPlusOfferSheet(
        context,
        kind: kind,
        week: week,
        promoUntil: promo,
      );
      return;
    }
    final promoActive = promo != null && !_inDays(0).isAfter(promo);
    _toast(
      sub.isPeregrinoPlus
          ? 'Nenhuma: assinante não recebe oferta'
          : !storeReady
          ? 'Nenhuma: sem loja. Ligue a loja falsa'
          : state.lastWeek == week
          ? 'Nenhuma: já houve oferta nesta semana. Zere as ofertas'
          : promoActive
          ? 'Nenhuma: na promoção só avisa nos últimos 7 dias'
          : scenes < PlusOffers.scenesForOffer
          ? 'Nenhuma: só $scenes cenas concluídas (precisa de 7)'
          : progress.accountAgeDays < PlusOffers.minAccountAgeDays
          ? 'Nenhuma: conta nova demais para a oferta das 7 cenas'
          : 'Nenhuma: todas já foram vistas. Zere as ofertas',
    );
  }

  Future<void> _clear() async {
    final progress = context.read<ProgressService>();
    await progress.debugClearLab();
    await progress.debugSetSeasonToday(null);
    _toast('Dados do laboratório limpos');
  }

  Future<void> _setSeasonClock(DateTime? day, String label) async {
    await context.read<ProgressService>().debugSetSeasonToday(day);
    _toast(day == null ? 'Relógio real' : 'Caminhada em $label — volte à Home');
  }

  /// Pré-Advento (card na home), dia 1, meio da campanha, relógio real.
  List<(String id, String label, DateTime? day)> _seasonChoices() {
    final year = DateTime.now().year;
    final start = LiturgicalCalendar.adventStart(year);
    // Se o Advento deste ano já passou, usa o do ano que vem.
    final advent = start.isBefore(DateTime.now())
        ? LiturgicalCalendar.adventStart(year + 1)
        : start;
    return [
      (
        'card',
        'Card na home (7 dias antes)',
        advent.subtract(const Duration(days: 7)),
      ),
      ('day1', 'Dia 1 da caminhada', advent),
      (
        'day10',
        'Dia 10 (calendário aberto)',
        advent.add(const Duration(days: 9)),
      ),
      ('real', 'Relógio real', null),
    ];
  }

  String _seasonChoiceId(ProgressService progress) {
    if (!progress.debugSeasonTodayActive) return 'real';
    final today = progress.seasonToday;
    for (final (id, _, day) in _seasonChoices()) {
      if (day != null &&
          day.year == today.year &&
          day.month == today.month &&
          day.day == today.day) {
        return id;
      }
    }
    return 'other';
  }

  Future<void> _offer(PlusOfferKind kind) async {
    final sub = context.read<SubscriptionService>();
    await showPlusOfferSheet(
      context,
      kind: kind,
      week: LeagueService.weekKey(),
      promoUntil: sub.launchPromoDate ?? _inDays(5),
    );
  }

  /// Titular simulado: plano no FamilyService e o produto na assinatura.
  void _familyOwner(String productId, {int members = 0, bool active = true}) {
    final family = FamilyService.instance;
    final names = ['Ana', 'Lucas', 'Davi'];
    family.debugSet(
      owned: FamilyService.debugPlan(
        ownerUid: family.uid ?? 'lab-me',
        ownerName: context.read<ProgressService>().publicUserName,
        productId: productId,
        active: active,
        members: [
          for (var i = 0; i < members; i++)
            FamilyMember(
              uid: 'lab-${names[i].toLowerCase()}',
              name: names[i],
              joinedAt: DateTime.now().subtract(Duration(days: 30 - i)),
            ),
        ],
      ),
    );
    context.read<SubscriptionService>().debugSetPlusProduct(productId);
    _toast('Veja o card Minha família no Perfil');
  }

  /// Membro simulado da família da Marta (Plus promocional).
  void _familyMember() {
    final family = FamilyService.instance;
    family.debugSet(
      joined: FamilyService.debugPlan(
        ownerUid: 'lab-marta',
        ownerName: 'Marta',
        productId: 'plus_familia4_annual',
        inviteCode: FamilyService.debugInviteCode,
        members: [
          FamilyMember(uid: family.uid ?? 'lab-me', name: ''),
          const FamilyMember(uid: 'lab-pedro', name: 'Pedro'),
        ],
      ),
    );
    context.read<SubscriptionService>().debugSetPlusProduct(
      'rc_promo_plus_lab',
    );
    _toast('Veja o card Minha família no Perfil');
  }

  /// Sem família (simulado): para testar o convite do zero.
  void _familyNone() {
    FamilyService.instance.debugSet();
    final sub = context.read<SubscriptionService>();
    if (sub.plusIsFamily || (sub.plusProductId ?? '').startsWith('rc_promo')) {
      sub.debugSetPlus(false);
    }
  }

  void _familyReal() {
    _familyNone();
    FamilyService.instance.debugClear();
    _toast('Família real de volta');
  }

  Future<void> _familyJoinByLink() async {
    final family = FamilyService.instance;
    if (!family.debugActive) _familyNone();
    await joinFamilyByCode(context, FamilyService.debugInviteCode);
    if (!mounted || family.joined == null) return;
    context.read<SubscriptionService>().debugSetPlusProduct(
      'rc_promo_plus_lab',
    );
  }

  String _familyState(FamilyService family) {
    final plan = family.plan;
    final tag = family.debugActive ? ' (simulado)' : '';
    if (plan == null) return 'Família: nenhuma$tag';
    final role = family.isOwner ? 'titular' : 'membro de ${plan.ownerName}';
    return 'Família: $role · ${plan.productId} · '
        '${plan.people} pessoa(s), ${plan.freeSeats} vaga(s)'
        '${plan.active ? '' : ' · pausado'}$tag';
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  /// Abre a folha de trilhas novas com [count] trilhas reais do catálogo.
  Future<void> _previewNewTrails(int count) async {
    final all = await TrailRepository().getTrails();
    final open = all
        .where((t) => !t.comingSoon && t.missionSlugs.isNotEmpty)
        .toList();
    final announced = open.where((t) => t.announceAt != null).toList()
      ..sort((a, b) => b.announceAt!.compareTo(a.announceAt!));
    final picked = <Trail>[
      ...announced,
      ...open.where((t) => t.announceAt == null),
    ].take(count).toList();
    if (!mounted || picked.isEmpty) return;
    final trail = await showNewTrailSheet(context, trails: picked);
    if (trail == null || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TrailMapScreen(slug: trail.slug)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    final a = Appearance.of(context);
    final sub = context.watch<SubscriptionService>();
    final progress = context.watch<ProgressService>();
    final week = progress.weeklyReviewWeekKey();

    Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RelicChapter(title: title, divided: false),
            const SizedBox(height: AppSpace.sm),
            ...children,
          ],
        ),
      ),
    );

    Widget line(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: AppTypography.body(size: 12, color: a.textSecondary),
      ),
    );

    Widget toggle(String label, bool value, ValueChanged<bool> onChanged) =>
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(
            label,
            style: AppTypography.body(size: 14, color: a.text),
          ),
          value: value,
          onChanged: onChanged,
        );

    Widget button(String label, VoidCallback? onTap) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GhostCta(label: label, expanded: true, onTap: onTap),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ImmersiveBackground(
        frameChild: false,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.screen,
                ),
                child: TopBar(
                  title: 'Laboratório Peregrino+',
                  subtitle: 'Só em desenvolvimento',
                  onBack: () => Navigator.pop(context),
                  leadingGlyph: CinematicGlyph.tune,
                ),
              ),
              Expanded(
                child: ContentFrame(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.screen,
                      AppSpace.md,
                      AppSpace.screen,
                      AppSpace.xl,
                    ),
                    children: [
                      section('Estado agora', [
                        line(
                          'Loja configurada: ${sub.isConfigured}'
                          '${sub.debugFakeStore ? ' (falsa)' : ''}',
                        ),
                        line(
                          'Assinante: ${sub.isPeregrinoPlus} · '
                          'Apoiador: ${sub.isSupporter}',
                        ),
                        line(
                          'Acesso Plus (hasPlus): ${sub.hasPlus} · '
                          'Selo: ${sub.hasBadge}',
                        ),
                        line(
                          'Promoção: ${_ymd(sub.launchPromoDate)} · '
                          'ativa: ${sub.launchPromoActive}'
                          '${sub.debugPromoOverride ? ' (simulada)' : ''}',
                        ),
                        line(
                          'Caminhada (relógio): ${_ymd(progress.seasonToday)}'
                          '${progress.debugSeasonTodayActive ? ' (simulado)' : ''}',
                        ),
                        line(
                          'Semana da revisão: $week · '
                          'cenas: ${progress.missionsCompletedInWeek(week).length} · '
                          'feita: ${progress.isWeeklyReviewDone(week)}',
                        ),
                      ]),
                      section('Caminhada sazonal', [
                        line(
                          'Simula a data da Caminhada do Advento neste '
                          'aparelho (fica salva). “Card na home” mostra o '
                          'card destaque abaixo da missão. Volte à Home '
                          'depois de escolher.',
                        ),
                        for (final (id, label, day) in _seasonChoices())
                          button(
                            _seasonChoiceId(progress) == id
                                ? '● $label'
                                : label,
                            () => _setSeasonClock(day, _ymd(day)),
                          ),
                        line(
                          'Peregrinos na folha da Estação: '
                          '${SeasonWalkDebug.crowd ?? 'reais'}',
                        ),
                        for (final n in [null, 0, 8, 30, 300])
                          button(
                            n == null
                                ? 'Peregrinos reais'
                                : 'Fingir $n peregrinos',
                            () {
                              setState(() => SeasonWalkDebug.bindCrowd(n));
                              _toast('Abra o card da Estação na Home');
                            },
                          ),
                        if (SeasonWalkDebug.active)
                          line(
                            'Campanha: ${SeasonWalkCatalog.current(progress.seasonToday).title}',
                          ),
                      ]),
                      section('Registro do Plus', [
                        line(
                          'Loja, ofertas, assinatura, compras, config e '
                          'travas, mais recente no topo. No console: '
                          'adb logcat | grep Plus',
                        ),
                        ListenableBuilder(
                          listenable: PlusLog.instance,
                          builder: (context, _) {
                            final entries = PlusLog.instance.entries;
                            if (entries.isEmpty) return line('(vazio)');
                            return Container(
                              constraints: const BoxConstraints(maxHeight: 320),
                              padding: const EdgeInsets.all(AppSpace.sm),
                              decoration: BoxDecoration(
                                color: a.insetFill,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.sm,
                                ),
                              ),
                              child: ListView.builder(
                                shrinkWrap: true,
                                itemCount: entries.length,
                                itemBuilder: (_, i) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: SelectableText(
                                    entries[i].toString(),
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 11,
                                      height: 1.3,
                                      color: a.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: AppSpace.sm),
                        button('Registrar o estado agora', () {
                          PlusLog.log('laboratório', sub.debugSnapshot);
                        }),
                        button('Copiar registro', () async {
                          await Clipboard.setData(
                            ClipboardData(text: PlusLog.instance.dump()),
                          );
                          _toast('Registro copiado');
                        }),
                        button('Limpar registro', PlusLog.instance.clear),
                      ]),
                      section('Gestos', [
                        line(
                          'Cada gesto sozinho, em cada modo: os de hoje com '
                          'perguntas reais do banco, e a Ponte de palavras e '
                          'o Ligar pares (Travessia) com exemplos.',
                        ),
                        button(
                          'Abrir laboratório de gestos',
                          () => _open(const GestureLabScreen()),
                        ),
                      ]),
                      section('Cordão da Companhia', [
                        line(
                          'Todos os estados e tamanhos do cordão (fio de '
                          'Deus, fibras por semana, ouro, brilho; esperando, desfiando, '
                          'reatar, arrebentado) e os avisos de passos.',
                        ),
                        button(
                          'Ver prévia do cordão',
                          () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CordLabScreen(),
                            ),
                          ),
                        ),
                      ]),
                      section('Assinatura e apoio', [
                        toggle(
                          'Assinante (simulado)',
                          sub.isPeregrinoPlus,
                          sub.debugSetPlus,
                        ),
                        toggle(
                          'Assinante Pioneiro (simulado, selo próprio)',
                          sub.hasPioneerBadge,
                          (v) => sub.debugSetPlus(v, pioneer: true),
                        ),
                        toggle(
                          'Apoiador (simulado)',
                          sub.isSupporter,
                          sub.debugSetSupporter,
                        ),
                        toggle(
                          'Loja falsa (planos e apoios de mentira)',
                          sub.debugFakeStore,
                          sub.debugSetFakeStore,
                        ),
                        toggle(
                          'Pioneiro esgotado (${sub.pioneerTaken}/${sub.pioneerCap})',
                          sub.pioneerSoldOut,
                          (v) =>
                              sub.debugSetPioneerCount(v ? sub.pioneerCap : 0),
                        ),
                        toggle(
                          'Grupos abertos (simulado)',
                          context.watch<RemoteConfigService>().groupsEnabled,
                          RemoteConfigService.instance.debugSetGroupsEnabled,
                        ),
                        toggle(
                          'Companhia aberta (simulado)',
                          context.watch<RemoteConfigService>().companionEnabled,
                          RemoteConfigService.instance.debugSetCompanionEnabled,
                        ),
                        toggle(
                          'Desafio aberto (simulado)',
                          context.watch<RemoteConfigService>().challengeEnabled,
                          RemoteConfigService.instance.debugSetChallengeEnabled,
                        ),
                        toggle(
                          'Fornalha aberta (simulado)',
                          context.watch<RemoteConfigService>().fornalhaEnabled,
                          RemoteConfigService.instance.debugSetFornalhaEnabled,
                        ),
                      ]),
                      section('Casal e Família', [
                        line(
                          'Simula o plano neste aparelho, sem servidor: o '
                          'card Minha família no Perfil, o nome do plano em '
                          'Ajustes e no paywall, convidar, tirar pessoa, '
                          'novo link e sair. "Entrar por convite" roda o '
                          'fluxo do link (prévia, confirmação, toast) com '
                          'a família da Marta. Não fica salvo ao fechar o '
                          'app. Para comprar Casal/Família no paywall, '
                          'ligue a loja falsa.',
                        ),
                        ListenableBuilder(
                          listenable: FamilyService.instance,
                          builder: (context, _) =>
                              line(_familyState(FamilyService.instance)),
                        ),
                        button(
                          'Titular do Casal (vaga livre)',
                          () => _familyOwner('plus_casal_annual'),
                        ),
                        button(
                          'Titular da Família de 4 (2 pessoas, 1 vaga)',
                          () =>
                              _familyOwner('plus_familia4_annual', members: 2),
                        ),
                        button(
                          'Titular da Família de 3 (cheia)',
                          () =>
                              _familyOwner('plus_familia3_annual', members: 2),
                        ),
                        button(
                          'Titular com plano pausado',
                          () => _familyOwner(
                            'plus_familia4_annual',
                            members: 1,
                            active: false,
                          ),
                        ),
                        button('Membro da família da Marta', _familyMember),
                        button('Sem família (simulado)', () {
                          _familyNone();
                          _toast('Sem família');
                        }),
                        button(
                          'Entrar por convite (link de teste)',
                          _familyJoinByLink,
                        ),
                        button('Voltar à família real', _familyReal),
                      ]),
                      section('Promoção de lançamento', [
                        line(
                          'Muda a data da promoção neste aparelho (fica '
                          'salva ao fechar o app). Veja o efeito no '
                          'Perfil, na revisão da semana, no paywall e em '
                          'Ajustes. Sem loja, nada trava: ligue a loja '
                          'falsa para ver o Plus bloqueado.',
                        ),
                        for (final (id, label, days) in [
                          ('20', 'Termina em 20 dias', 20),
                          ('5', 'Termina em 5 dias', 5),
                          ('ended', 'Acabou ontem', -1),
                        ])
                          button(
                            _promoChoice(sub) == id ? '● $label' : label,
                            () => _setPromo(sub, until: _inDays(days)),
                          ),
                        button(
                          _promoChoice(sub) == 'none'
                              ? '● Sem promoção'
                              : 'Sem promoção',
                          () => _setPromo(sub),
                        ),
                        button(
                          _promoChoice(sub) == 'rc'
                              ? '● Usar o Remote Config'
                              : 'Usar o Remote Config',
                          () => _setPromo(sub, override: false),
                        ),
                      ]),
                      section('Novidades da versão', [
                        line(
                          'Abre a folha de novidades desta versão. Zerar '
                          'faz ela aparecer de novo na próxima abertura '
                          '(se houver cena feita).',
                        ),
                        button(
                          'Abrir novidades',
                          () => WhatsNew.preview(context),
                        ),
                        button('Zerar novidades vistas', () async {
                          await WhatsNew.reset();
                          _toast('Novidades zeradas');
                        }),
                      ]),
                      section('Trilhas novas', [
                        line(
                          'Folha da Home quando chegam trilhas pelo '
                          'catálogo (announceAt). Uma trilha: prévia com a '
                          'pintura. Várias: cards do Explorar. Usa as '
                          'anunciadas mais recentes; sem nenhuma, as '
                          'primeiras do catálogo.',
                        ),
                        button('Ver com 1 trilha', () => _previewNewTrails(1)),
                        button('Ver com 3 trilhas', () => _previewNewTrails(3)),
                        button('Ver com 5 trilhas', () => _previewNewTrails(5)),
                        button('Zerar trilhas avisadas', () async {
                          await NewTrails.resetSeen();
                          _toast('Avisos zerados: volte à Home');
                        }),
                      ]),
                      section('Convite da aba Juntos', [
                        line(
                          'Folha que abre na aba Juntos até 2× por semana '
                          '(2 dias entre uma e outra). Advento até a foto '
                          'do 1º dia; depois, indicação (abre o convite '
                          'da Companhia ou do grupo). Para quando a '
                          'pessoa compartilha o convite da folha (Advento: '
                          'também com dupla/grupo formado), ou após 3 '
                          '"Agora não". Aqui os botões só fecham.',
                        ),
                        button(
                          'Abrir convite do Advento',
                          () => showJuntosInviteSheet(
                            context,
                            kind: JuntosInviteKind.advent,
                            advent:
                                AdventPrizeService.instance.upcomingRoster() ??
                                AdventPrizeConfig.defaults.values.first,
                          ),
                        ),
                        button(
                          'Abrir convite de indicação',
                          () => showJuntosInviteSheet(
                            context,
                            kind: JuntosInviteKind.referral,
                          ),
                        ),
                        button('Zerar convite da Juntos', () async {
                          await JuntosInvitePace.reset();
                          _toast('Convite da Juntos zerado');
                        }),
                      ]),
                      section('Avaliar na loja', [
                        button(
                          'Abrir convite para avaliar',
                          () => showStoreRatingSheet(context),
                        ),
                        button('Zerar convite de avaliação', () async {
                          await StoreRatingPace.reset();
                          _toast('Convite de avaliação zerado');
                        }),
                      ]),
                      section('Ritmo do dia', [
                        line(
                          'Ritmo aprendido (mediana de cenas por dia de jogo, '
                          '2–3): ${context.read<ProgressService>().rhythm}. '
                          'Ao chegar nele, a festa troca o principal por '
                          '"Outros caminhos" (folha com os modos de jogo).',
                        ),
                      ]),
                      section('Fechamento do mês', [
                        line(
                          'Exemplo com você no pódio e em dois títulos. '
                          'O de verdade sai do servidor no dia 2 às 00:05.',
                        ),
                        button(
                          'Abrir fechamento de exemplo',
                          () => openMonthClose(
                            context,
                            _sampleMonthClose(
                              context.read<BackendService>().uid ?? '',
                              photo: context
                                  .read<BackendService>()
                                  .userPhotoUrl,
                            ),
                            preview: true,
                            mine: (scenes: 23, days: 12),
                            nextGoal: 380,
                          ),
                        ),
                        button(
                          'Abrir fechamento por modo (janeiro em diante)',
                          () => openMonthClose(
                            context,
                            _sampleMonthClose(
                              context.read<BackendService>().uid ?? '',
                              photo: context
                                  .read<BackendService>()
                                  .userPhotoUrl,
                              byMode: true,
                            ),
                            preview: true,
                            mine: (scenes: 23, days: 12),
                            nextGoal: 380,
                          ),
                        ),
                        button(
                          'Abrir folha do fechamento (exemplo)',
                          () => showMonthCloseSheet(
                            context,
                            _sampleMonthClose(
                              context.read<BackendService>().uid ?? '',
                              photo: context
                                  .read<BackendService>()
                                  .userPhotoUrl,
                            ),
                          ),
                        ),
                      ]),
                      section('Postais', [
                        line(
                          'Abre a retrospectiva do ano corrente agora, '
                          'mesmo antes de year_review_from e com menos '
                          'de 3 postais.',
                        ),
                        toggle(
                          'Mostrar o card da retrospectiva na Home',
                          YearReviewHomeCard.forceShow.value,
                          (v) => setState(
                            () => YearReviewHomeCard.forceShow.value = v,
                          ),
                        ),
                        button(
                          'Abrir retrospectiva do ano',
                          () => openYearReview(context, force: true),
                        ),
                        button(
                          'Retrospectiva de exemplo (ano cheio)',
                          () async {
                            // Os postais são os seus; o resto é um ano cheio.
                            final real = await YearReview.build(
                              context.read<ProgressService>(),
                              DateTime.now().year,
                              loadBible: false,
                            );
                            if (!context.mounted) return;
                            await Navigator.of(
                              context,
                              rootNavigator: true,
                            ).push(
                              MaterialPageRoute<void>(
                                fullscreenDialog: true,
                                builder: (_) => YearReviewScreen(
                                  review: YearReview.sample(
                                    postcards: real.postcards,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ]),
                      section('Grupo', [
                        line(
                          'Abre a revelação da semana de um grupo de '
                          'mentira, como líder: confira o botão "Mandar o '
                          'resumo no grupo" e o texto do WhatsApp. Não '
                          'grava selo nem fechamento.',
                        ),
                        button(
                          'Revelação da semana (semanal)',
                          () => _openFakeReveal(plan: false),
                        ),
                        button(
                          'Revelação do propósito',
                          () => _openFakeReveal(plan: true),
                        ),
                      ]),
                      section('A Promessa', [
                        line(
                          'Marca as 12 cenas como feitas para abrir a '
                          'Travessia final. Erre de propósito na síntese '
                          'para ver o Mapa da Promessa com revisão. '
                          '"Desfazer" desmarca as 13 cenas.',
                        ),
                        button('Ir para a Travessia', () async {
                          await context.read<ProgressService>().debugMarkScenes(
                            CuratedTrails.origins.keys.toList(),
                          );
                          _toast(
                            '12 cenas feitas: abra Temas › Promessa e cumprimento',
                          );
                        }),
                        button('Desfazer A Promessa', () async {
                          await context
                              .read<ProgressService>()
                              .debugMarkScenes([
                                ...CuratedTrails.origins.keys,
                                CuratedTrails.synthesisSlug,
                              ], undo: true);
                          _toast('A Promessa voltou ao começo');
                        }),
                      ]),
                      section('Para aprofundar', [
                        line(
                          'Abre "O Cordeiro no trono" (Apocalipse) em modo '
                          'prática, sem trava de trilha e sem mexer no '
                          'progresso. Com o switch ligado, pula intro e '
                          'gestos e cai direto na placa Hoje (Anan + '
                          'compartilhar).',
                        ),
                        toggle(
                          'Ir direto à placa Hoje (sem gestos)',
                          _startAtInsight,
                          (v) => setState(() => _startAtInsight = v),
                        ),
                        toggle(
                          'Preview do postal no carrossel',
                          _previewPostal,
                          (v) => setState(() => _previewPostal = v),
                        ),
                        button('Abrir cena com estudo', () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => LessonScreen(
                                missionSlug: 'apo-02-cordeiro',
                                practiceMode: true,
                                skipTrailLock: true,
                                startAtInsight: _startAtInsight,
                                previewPostal: _previewPostal,
                              ),
                            ),
                          );
                        }),
                      ]),
                      section('Dados de teste', [
                        line(
                          'Põe 3 cenas na semana da revisão (seg, qua, '
                          'sex) e soma respostas por modo e gesto. Não '
                          'conclui cenas nem dá passos. "Limpar" tira '
                          'todas as cenas da semana da revisão e zera o '
                          'acerto por modo e gesto. Os dois liberam a '
                          'revisão de hoje, se já foi feita.',
                        ),
                        button(
                          _busy ? 'Criando…' : 'Criar semana de revisão',
                          _busy ? null : _seedWeek,
                        ),
                        button('Limpar dados do laboratório', _clear),
                      ]),
                      section('Ofertas', [
                        line(
                          'A oferta automática da Home roda 1× por '
                          'abertura do app. Zere e reabra o app para '
                          'testar a regra.',
                        ),
                        button('Testar a regra agora', _runRule),
                        button('Zerar ofertas vistas', () async {
                          await resetPlusOfferState();
                          _toast('Ofertas zeradas');
                        }),
                        button('Zerar faixa de apoio (Home)', () async {
                          await HomeSupport.resetState();
                          _toast('Faixa de apoio zerada');
                        }),
                        button(
                          'Mostrar: 7 cenas',
                          () => _offer(PlusOfferKind.sevenScenes),
                        ),
                        button(
                          'Mostrar: promoção acabando',
                          () => _offer(PlusOfferKind.promoEndingSoon),
                        ),
                        button(
                          'Mostrar: promoção encerrada',
                          () => _offer(PlusOfferKind.promoEnded),
                        ),
                      ]),
                      section('Baú do dia', [
                        line(
                          'Rearmar marca a missão de hoje (sem passos), '
                          'esquece a abertura de hoje e deixa a folha '
                          'automática aparecer de novo. Volte para a Hoje '
                          'para vê-la chegar sozinha.',
                        ),
                        button('Rearmar o baú de hoje', () async {
                          await context
                              .read<ProgressService>()
                              .debugRearmDailyChest();
                          await resetDailyChestOffer();
                          _toast('Baú rearmado');
                        }),
                        button(
                          'Mostrar a folha do baú',
                          () => showDailyChestSheet(context),
                        ),
                        toggle(
                          'Fornalha: simular domingo (só visual)',
                          FornalhaService.debugForceHot,
                          (v) =>
                              setState(() => FornalhaService.debugForceHot = v),
                        ),
                        button('Rearmar a folha da Fornalha', () async {
                          await resetFornalhaOffer();
                          _toast('Fornalha volta a abrir sozinha hoje');
                        }),
                        button(
                          'Mostrar a folha da Fornalha',
                          () => showFornalhaSheet(context),
                        ),
                        button(
                          'Mostrar o Ato 1 da Fornalha (primeira vez)',
                          () => showFornalhaIntro(context),
                        ),
                        for (final k in JuntosIntroKind.values)
                          button(
                            'Juntos: apresentação de ${k.name}',
                            () => showJuntosIntro(context, k),
                          ),
                        button('Rearmar todas as apresentações', () async {
                          await IntroPrefs.setAll(show: true);
                          _toast('Apresentações voltam na próxima visita');
                        }),
                      ]),
                      section('Abrir telas', [
                        button(
                          'Paywall',
                          () => _open(const PaywallScreen(source: 'lab')),
                        ),
                        button(
                          'Revisão da semana',
                          () => _open(const WeeklyReviewScreen()),
                        ),
                        button('Apoiar o Stway', () => openSupport(context)),
                      ]),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fechamento de exemplo para o Laboratório: você no pódio, Constante e
/// Companheiro; os outros nomes são inventados. [byMode] monta o pódio de
/// janeiro em diante: um por modo, com empate no 3º lugar de Compreensão.
MonthClose _sampleMonthClose(String me, {bool byMode = false, String? photo}) {
  final now = DateTime.now();
  final month = LeagueService.previousMonthKey(LeagueService.monthKey(now));
  return MonthClose.fromMap(month, {
    'walkers': 17,
    'journey': {
      'scenes': 346,
      'goal': 290,
      'goalDay': 11,
      'daily': [61, 44, 7, 15, 13, 23, 53, 36, 10, 9, 20, 9, 3, 14, 13, 11, 5],
    },
    'podium': byMode
        ? {
            'semente': [
              {'uid': 'x5', 'name': 'Lúcia', 'steps': 2140, 'place': 1},
              {'uid': 'x6', 'name': 'Paulo', 'steps': 1310, 'place': 2},
            ],
            'caminhada': [
              {
                'uid': me,
                'name': 'Você',
                'photo': photo,
                'steps': 6020,
                'place': 1,
              },
              {'uid': 'x2', 'name': 'André', 'steps': 4744, 'place': 2},
              {'uid': 'x7', 'name': 'Sara', 'steps': 3100, 'place': 3},
              {'uid': 'x8', 'name': 'Tiago', 'steps': 3100, 'place': 3},
            ],
            'profundezas': [
              {
                'uid': 'x1',
                'name': 'Renata',
                'portrait': 'avatar',
                'steps': 12874,
                'place': 1,
              },
            ],
          }
        : {
            'all': [
              {
                'uid': 'x1',
                'name': 'Renata',
                'portrait': 'avatar',
                'steps': 12874,
                'place': 1,
              },
              {
                'uid': me,
                'name': 'Você',
                'photo': photo,
                'steps': 8283,
                'place': 2,
              },
              {
                'uid': 'x2',
                'name': 'André',
                'portrait': 'avatar',
                'steps': 4744,
                'place': 3,
              },
            ],
          },
    'titles': {
      'constante': {
        'value': 15,
        'winners': [
          {'uid': me, 'name': 'Você', 'photo': photo},
          {'uid': 'x2', 'name': 'André'},
        ],
      },
      'guardiao': {
        'value': 72,
        'winners': [
          {'uid': 'x3', 'name': 'Débora', 'portrait': 'avatar', 'book': 'gn'},
        ],
      },
      'companheiro': {
        'value': 10,
        'pairs': [
          [
            {'uid': me, 'name': 'Você', 'photo': photo},
            {'uid': 'x4', 'name': 'Fábio', 'portrait': 'avatar'},
          ],
        ],
      },
      'desafiante': {
        'value': 3,
        'winners': [
          {'uid': 'x4', 'name': 'Fábio', 'portrait': 'avatar'},
        ],
      },
    },
  });
}
