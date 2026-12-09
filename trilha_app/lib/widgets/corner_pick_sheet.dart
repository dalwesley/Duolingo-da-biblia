import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/trail_repository.dart';
import '../models/caravan_pilgrim_profile.dart';
import '../models/corner_challenge.dart';
import '../models/trail.dart';
import '../services/app_update_service.dart';
import '../services/backend_service.dart';
import '../services/corner_service.dart';
import '../services/league_service.dart';
import '../services/moderation_service.dart';
import '../services/progress_service.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../utils/answer_phrase.dart';
import '../utils/appearance.dart';
import '../l10n/app_language.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'corner_burst.dart';
import 'app_segmented_tabs.dart';
import 'people_search_field.dart';
import 'ui_primitives.dart';
import 'user_avatar.dart';

/// Quantos perfis da caravana a lista lê de uma vez (uma leitura cada).
const _maxPeople = 40;

/// Na busca (aba Cenas): quantos perfis novos lê por vez para achar a cena.
const _maxSearchReads = 15;

/// Escolher quem desafiar — a caravana inteira, quem está na mesma cena
/// primeiro (com o botão), os outros com o motivo de não dar ainda.
/// Abas: Cenas (mesmo modo, cada um na sua cena, até domingo) e Fornalha
/// (a de amanhã, para qualquer pessoa).
/// Com [loadRoster], aparece "Buscar pelo nome": a lista inicial é só parte
/// da Caravana, a busca alcança todo mundo.
Future<void> showCornerPickSheet(
  BuildContext context, {
  required List<LeagueEntry> people,
  CornerKind initialKind = CornerKind.scenes,
  Future<List<LeagueEntry>> Function()? loadRoster,
}) {
  return showAppSheet<void>(
    context,
    builder: (ctx) => _CornerPickSheet(
      people: people,
      initialKind: initialKind,
      loadRoster: loadRoster,
    ),
  );
}

/// "Pedir revanche": a folha só com essa pessoa, no mesmo tipo.
Future<void> askCornerRevenge(BuildContext context, CornerChallenge lost) {
  final uid = context.read<BackendService>().uid ?? '';
  final peer = lost.peerId(uid);
  return showCornerPickSheet(
    context,
    initialKind: lost.kind,
    people: [
      LeagueEntry(
        uid: peer,
        name: lost.peerName(uid),
        steps: 0,
        photoUrl: lost.peerPhoto(uid),
      ),
    ],
  );
}

class _Candidate {
  final LeagueEntry entry;
  final CornerProposal? proposal;
  final String? reason;

  const _Candidate(this.entry, this.proposal, this.reason);
}

class _CornerPickSheet extends StatefulWidget {
  final List<LeagueEntry> people;
  final CornerKind initialKind;
  final Future<List<LeagueEntry>> Function()? loadRoster;

  const _CornerPickSheet({
    required this.people,
    required this.initialKind,
    this.loadRoster,
  });

  @override
  State<_CornerPickSheet> createState() => _CornerPickSheetState();
}

class _CornerPickSheetState extends State<_CornerPickSheet> {
  List<_Candidate>? _candidates;
  bool _sending = false;
  late CornerKind _kind = widget.initialKind;
  List<Trail>? _catalog;

  /// Aba Cenas: o resultado de cada perfil já lido (uid → candidato).
  final Map<String, _Candidate> _judged = {};

  /// Aba Fornalha: quem tem app que joga a Fornalha (uid → sim/não), lido
  /// do mesmo perfil. App antigo veria o duelo como Desafio de cenas sem cena.
  final Map<String, bool> _fornalhaOk = {};

  /// Perfis sendo lidos agora (busca), para não ler duas vezes.
  final Set<String> _judging = {};

  final _search = TextEditingController();
  bool _searching = false;

  /// Quem a Caravana inteira trouxe além da lista inicial.
  final List<LeagueEntry> _found = [];

  /// A Caravana inteira só desce quando alguém busca.
  bool _rosterAsked = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _query => foldKey(_search.text);

  /// Lista inicial + (buscando) o resto da Caravana, filtrado pelo nome.
  List<LeagueEntry> get _searchPool {
    final q = _query;
    final seen = <String>{};
    return [
      for (final p in [...widget.people, ..._found])
        if (p.uid != null &&
            p.uid!.isNotEmpty &&
            seen.add(p.uid!) &&
            foldKey(p.name).contains(q))
          p,
    ];
  }

  static int _byName(_Candidate a, _Candidate b) =>
      a.entry.name.toLowerCase().compareTo(b.entry.name.toLowerCase());

  static int _readyFirst(_Candidate a, _Candidate b) {
    final ready = (b.proposal != null ? 1 : 0) - (a.proposal != null ? 1 : 0);
    return ready != 0 ? ready : _byName(a, b);
  }

  /// Fornalha: qualquer pessoa (a Fornalha é a mesma para todos) com app
  /// que já joga a Fornalha. Perfil ainda não lido aparece esmaecido.
  List<_Candidate> get _fornalhaCandidates {
    final people = _query.isEmpty
        ? [
            for (final p in widget.people.take(_maxPeople))
              if (p.uid != null && p.uid!.isNotEmpty) p,
          ]
        : _searchPool;
    return [
      for (final p in people)
        switch (_fornalhaOk[p.uid]) {
          true => _Candidate(p, null, null),
          false => _Candidate(p, null, CornerCopy.fornalhaNeedsUpdate),
          null => _Candidate(p, null, CornerCopy.searching),
        },
    ]..sort((a, b) {
      final ready = (b.reason == null ? 1 : 0) - (a.reason == null ? 1 : 0);
      return ready != 0 ? ready : _byName(a, b);
    });
  }

  /// Versão mínima do app que joga o duelo da Fornalha.
  static const _fornalhaMinVersion = '1.0.51';

  /// Cenas buscando: quem já tem perfil lido mostra a cena; os outros
  /// aparecem esmaecidos enquanto o perfil chega.
  List<_Candidate> get _sceneSearchCandidates {
    final out = [
      for (final p in _searchPool)
        _judged[p.uid!] ?? _Candidate(p, null, CornerCopy.searching),
    ]..sort(_readyFirst);
    return out;
  }

  Future<void> _load() async {
    final people = widget.people.take(_maxPeople).toList();
    List<Trail> catalog = const [];
    try {
      catalog = await TrailRepository().getTrails();
    } catch (e) {
      debugPrint('CornerPickSheet: catálogo falhou: $e');
    }
    if (!mounted) return;
    _catalog = catalog;
    final candidates = await Future.wait([
      for (final person in people) _judge(person),
    ]);
    candidates.sort(_readyFirst);
    if (!mounted) return;
    setState(() => _candidates = candidates);
    _judgeMatches();
  }

  Future<_Candidate> _judge(LeagueEntry person) async {
    final c = await _candidate(
      person,
      context.read<BackendService>(),
      context.read<ProgressService>(),
      _catalog ?? const [],
    );
    final uid = person.uid;
    if (uid != null && uid.isNotEmpty) _judged[uid] = c;
    return c;
  }

  /// Buscando na aba Cenas: lê o perfil de quem bate com o nome e ainda
  /// não foi lido (poucos por vez).
  void _judgeMatches() {
    if (_query.isEmpty || _catalog == null) return;
    final todo = [
      for (final p in _searchPool)
        if (!_judged.containsKey(p.uid) && !_judging.contains(p.uid)) p,
    ].take(_maxSearchReads).toList();
    if (todo.isEmpty) return;
    _judging.addAll(todo.map((p) => p.uid!));
    Future.wait(todo.map(_judge)).whenComplete(() {
      _judging.removeAll(todo.map((p) => p.uid!));
      if (!mounted) return;
      setState(() {});
      // Mais nomes batendo: o próximo lote.
      _judgeMatches();
    });
  }

  Future<void> _loadRoster() async {
    final load = widget.loadRoster;
    if (load == null || _rosterAsked) return;
    _rosterAsked = true;
    setState(() => _searching = true);
    var roster = const <LeagueEntry>[];
    try {
      roster = await load();
    } catch (e) {
      debugPrint('CornerPickSheet: Caravana não carregou: $e');
    }
    if (!mounted) return;
    // Vazio costuma ser falha de rede: a próxima busca tenta de novo.
    if (roster.isEmpty) _rosterAsked = false;
    setState(() {
      _searching = false;
      final known = {for (final p in widget.people) p.uid};
      for (final p in roster) {
        if (known.add(p.uid)) _found.add(p);
      }
    });
    _judgeMatches();
  }

  void _onSearch(String value) {
    if (value.trim().isNotEmpty) _loadRoster();
    setState(() {});
    _judgeMatches();
  }

  Future<_Candidate> _candidate(
    LeagueEntry person,
    BackendService backend,
    ProgressService progress,
    List<Trail> catalog,
  ) async {
    final uid = person.uid;
    if (uid == null || uid.isEmpty) {
      return _Candidate(person, null, CornerCopy.noCorner);
    }
    final myPlus = context.read<SubscriptionService>().plusFeaturesOpen;
    try {
      final result = await backend.fetchPilgrimProfile(uid);
      if (!result.hasDocument) {
        _fornalhaOk[uid] = false;
        return _Candidate(person, null, CornerCopy.noCorner);
      }
      final version = result.data!['appVersion'];
      _fornalhaOk[uid] =
          version is String &&
          AppUpdateService.compareVersions(version, _fornalhaMinVersion) >= 0;
      if (catalog.isEmpty) {
        return _Candidate(person, null, CornerCopy.noCorner);
      }
      final profile = CaravanPilgrimProfile.fromCloudMap(
        uid: uid,
        data: result.data!,
        fallbackName: person.name,
        fallbackPhotoUrl: person.photoUrl,
      );
      final proposal = CornerMatch.propose(
        catalog: catalog,
        myCompleted: progress.completedMissions,
        myClearedModes: progress.clearedTrailModes,
        myTrailModes: progress.trailDifficulties,
        theirCompleted: profile.completedMissions,
        theirClearedModes: profile.clearedTrailModes,
        theirTrailModes: profile.trailModes,
        myPlus: myPlus,
        theirPlus: profile.pilgrim,
      );
      if (proposal != null) return _Candidate(person, proposal, null);
      final reason = CornerMatch.blockReason(
        catalog: catalog,
        myCompleted: progress.completedMissions,
        myClearedModes: progress.clearedTrailModes,
        myTrailModes: progress.trailDifficulties,
        theirCompleted: profile.completedMissions,
        theirClearedModes: profile.clearedTrailModes,
        theirTrailModes: profile.trailModes,
        myPlus: myPlus,
        theirPlus: profile.pilgrim,
      );
      return _Candidate(person, null, reason ?? CornerCopy.noCorner);
    } catch (e) {
      debugPrint('CornerPickSheet: perfil falhou ($uid): $e');
      return _Candidate(person, null, CornerCopy.noCorner);
    }
  }

  Future<void> _challenge(_Candidate c) async {
    final proposal = c.proposal;
    final uid = c.entry.uid;
    final fornalha = _kind == CornerKind.fornalha;
    if (fornalha ? c.reason != null : proposal == null) return;
    if (uid == null || _sending) return;
    setState(() => _sending = true);
    final corners = context.read<CornerService>();
    final progress = context.read<ProgressService>();
    final navigator = Navigator.of(context);
    final host = navigator.overlay?.context;
    final revenge = corners.isRevengeOn(uid);
    navigator.pop();
    if (host == null || !host.mounted) return;
    final title = fornalha
        ? CornerCopy.fornalhaTomorrow
        : proposal!.missionTitle;
    await showCornerBurst(
      host,
      peerName: c.entry.name,
      peerPhoto: c.entry.photoUrl,
      caption: CornerCopy.burstSent,
      kicker: revenge ? CornerCopy.revengeTitle(title) : title,
    );
    final created = fornalha
        ? await corners.proposeFornalha(
            opponentId: uid,
            opponentName: c.entry.name,
            myName: progress.publicUserName,
            opponentPhotoUrl: c.entry.photoUrl,
          )
        : await corners.propose(
            opponentId: uid,
            opponentName: c.entry.name,
            myName: progress.publicUserName,
            proposal: proposal!,
            opponentPhotoUrl: c.entry.photoUrl,
          );
    if (created == null && host.mounted) {
      await showAppToastFor(
        host,
        message: corners.lastError ?? CornerCopy.sendFailed,
        glyph: CinematicGlyph.wrong,
        tone: AppToastTone.warn,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final moderation = context.watch<ModerationService>();
    final corners = context.watch<CornerService>();
    // Com o teclado aberto sobra menos tela: a lista encolhe junto.
    final media = MediaQuery.of(context);
    final room =
        media.size.height -
        media.viewInsets.bottom -
        media.padding.top -
        media.padding.bottom -
        110;
    final maxH = math.max(200.0, math.min(media.size.height * 0.72, room));
    final fornalha = _kind == CornerKind.fornalha;
    final query = _query;
    final source = fornalha
        ? _fornalhaCandidates
        : _candidates == null
        ? null
        : query.isEmpty
        ? _candidates
        : _sceneSearchCandidates;
    final candidates = [
      for (final c in source ?? const <_Candidate>[])
        if (!moderation.isBlocked(c.entry.uid)) c,
    ];
    final busy = corners.isBusy(kind: _kind);

    return AppSheetPanel(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxH),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Carregando, o Anan do spinner basta — sem o segundo no cabeçalho.
            AppSheetHeader(
              title: CornerCopy.pickTitle,
              subtitle: fornalha
                  ? CornerCopy.fornalhaInvite
                  : CornerCopy.pickSubtitle,
              cloud: source != null,
            ),
            const SizedBox(height: AppSpace.md),
            AppSegmentedTabs(
              index: fornalha ? 1 : 0,
              onChanged: (i) => setState(
                () => _kind = i == 1 ? CornerKind.fornalha : CornerKind.scenes,
              ),
              items: [
                (
                  label: CornerCopy.kindScenes,
                  glyph: CinematicGlyph.path,
                  mark: null,
                  alert: false,
                ),
                (
                  label: CornerCopy.kindFornalha,
                  glyph: CinematicGlyph.flame,
                  mark: null,
                  alert: false,
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            if (widget.loadRoster != null) ...[
              PeopleSearchField(
                controller: _search,
                searching: _searching,
                onChanged: _onSearch,
              ),
              const SizedBox(height: AppSpace.sm),
            ],
            if (busy) ...[
              Text(
                fornalha ? CornerCopy.fornalhaBusy : CornerCopy.busyWeek,
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  size: 12,
                  color: Appearance.of(context).textSecondary,
                ),
              ),
              const SizedBox(height: AppSpace.sm),
            ],
            if (source == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpace.xl),
                child: AppSpinner(),
              )
            else if (candidates.isEmpty && query.isNotEmpty)
              _searching
                  ? const SizedBox(height: 48)
                  : EmptyState(title: context.l10n.groupCallSearchEmpty)
            else if (candidates.isEmpty)
              EmptyState(title: CornerCopy.pickEmpty)
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final c in candidates)
                      _PickRow(
                        candidate: c,
                        fornalha: fornalha,
                        revenge: corners.isRevengeOn(c.entry.uid ?? ''),
                        enabled: !_sending && !busy,
                        onChallenge: () => _challenge(c),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PickRow extends StatelessWidget {
  final _Candidate candidate;
  final bool fornalha;
  final bool revenge;
  final bool enabled;
  final VoidCallback onChallenge;

  const _PickRow({
    required this.candidate,
    required this.fornalha,
    required this.revenge,
    required this.enabled,
    required this.onChallenge,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final person = candidate.entry;
    final proposal = candidate.proposal;
    final ready = fornalha ? candidate.reason == null : proposal != null;
    final base = fornalha
        ? candidate.reason ?? CornerCopy.fornalhaTomorrow
        : proposal != null
        ? CornerCopy.inviteTitle(proposal.missionTitle)
        : candidate.reason ?? CornerCopy.noCorner;
    final sub = ready && revenge ? CornerCopy.revengeTitle(base) : base;

    return Opacity(
      opacity: ready ? 1 : 0.6,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            UserAvatar(
              name: person.name,
              photoUrl: person.photoUrl,
              seed: person.uid ?? person.name,
              radius: AppMetrics.avatarMd,
              style: person.portraitStyle,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    person.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.title(size: 14, color: a.text),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(size: 12, color: a.textSecondary),
                  ),
                ],
              ),
            ),
            if (ready)
              TextCta(
                label: CornerCopy.pickCta,
                color: AppRoles.action,
                onTap: enabled ? onChallenge : null,
              ),
          ],
        ),
      ),
    );
  }
}
