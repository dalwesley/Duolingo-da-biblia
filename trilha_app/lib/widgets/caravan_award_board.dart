import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../screens/month_close_screen.dart'
    show monthAwardAccent, monthAwardGlyph, monthAwardName;
import '../services/bible_service.dart';
import '../services/caravan_boards_service.dart';
import '../services/league_service.dart' show LeagueEntry;
import '../services/moderation_service.dart';
import '../services/month_close_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'caravan_pilgrim_sheet.dart';
import 'cinematic_icon.dart';
import 'profile_section.dart';
import 'ui_primitives.dart';
import 'user_avatar.dart';

/// Placar ao vivo de um prêmio do mês na Caravana (filtros Passos, Dias,
/// Leitura, Companhia, Desafio). Mesma conta do fechamento: quem está na
/// frente aqui é quem leva o prêmio no dia 2.
class CaravanAwardBoard extends StatefulWidget {
  final MonthAwardType type;
  final String month;
  final String uid;

  /// Abre o próprio perfil (sua linha).
  final VoidCallback? onOpenOwnProfile;

  /// Placar vazio de Companhia / Desafio: leva para a aba certa.
  final VoidCallback? onInviteCompanion;
  final VoidCallback? onChallenge;

  const CaravanAwardBoard({
    super.key,
    required this.type,
    required this.month,
    required this.uid,
    this.onOpenOwnProfile,
    this.onInviteCompanion,
    this.onChallenge,
  });

  @override
  State<CaravanAwardBoard> createState() => _CaravanAwardBoardState();
}

class _CaravanAwardBoardState extends State<CaravanAwardBoard> {
  static const _modes = ['semente', 'caminhada', 'profundezas'];

  /// Último placar de cada filtro/modo: trocar de chip não pisca.
  static final Map<String, CaravanBoard> _cache = {};

  CaravanBoard? _board;
  Object? _error;
  bool _loading = false;
  String? _mode;
  Map<String, String> _books = const {};

  String get _cacheKey =>
      '${widget.month}|${widget.type.name}|${_mode ?? ''}|${widget.uid}';

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(CaravanAwardBoard old) {
    super.didUpdateWidget(old);
    if (old.type != widget.type ||
        old.month != widget.month ||
        old.uid != widget.uid) {
      _start();
    }
  }

  Future<void> _start() async {
    if (widget.type == MonthAwardType.podium && _mode == null) {
      _mode =
          await CaravanBoardsService.instance.mainModeOf(
            widget.month,
            widget.uid,
          ) ??
          _modes.first;
    }
    _board = _cache[_cacheKey];
    await _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final board = await CaravanBoardsService.instance.fetch(
        widget.type,
        month: widget.month,
        uid: widget.uid,
        mode: widget.type == MonthAwardType.podium ? _mode : null,
      );
      if (widget.type == MonthAwardType.guardiao) await _loadBooks(board);
      _cache[_cacheKey] = board;
      if (!mounted) return;
      setState(() {
        _board = board;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _loadBooks(CaravanBoard board) async {
    final wanted = {
      for (final r in board.rows)
        if (r.book != null) r.book!.toLowerCase(),
    };
    if (wanted.isEmpty) return;
    try {
      final books = await BibleService.instance.books();
      _books = {
        for (final b in books)
          if (wanted.contains(b.abbrev.toLowerCase()))
            b.abbrev.toLowerCase(): b.name,
      };
    } catch (_) {}
  }

  void _pickMode(String mode) {
    if (mode == _mode) return;
    setState(() {
      _mode = mode;
      _board = _cache[_cacheKey];
    });
    _load();
  }

  String _modeLabel(BuildContext context, String mode) => switch (mode) {
    'caminhada' => context.l10n.modeCaminhadaLabel,
    'profundezas' => context.l10n.modeProfundezasLabel,
    _ => context.l10n.modeSementeLabel,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = Appearance.of(context);
    final accent = monthAwardAccent(widget.type);
    final prize = widget.type == MonthAwardType.podium
        ? l10n.caravanBoardPrizePodium
        : l10n.caravanBoardPrizeTitle(monthAwardName(context, widget.type));

    final rows = _visibleRows(_board?.rows ?? const []);
    final children = <Widget>[
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CinematicIcon(
            glyph: monthAwardGlyph(widget.type),
            size: 18,
            accent: accent,
            framed: false,
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(
              prize,
              style: AppTypography.body(size: 13, color: a.textSecondary),
            ),
          ),
        ],
      ),
      if (widget.type == MonthAwardType.podium) ...[
        const SizedBox(height: AppSpace.md),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.sm,
          children: [
            for (final m in _modes)
              CaravanFilterPill(
                label: _modeLabel(context, m),
                selected: m == _mode,
                accent: accent,
                small: true,
                onTap: () => _pickMode(m),
              ),
          ],
        ),
      ],
      const SizedBox(height: AppSpace.md),
    ];

    if (_board == null && _loading) {
      children.add(
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpace.xxl),
          child: AppSpinner(),
        ),
      );
    } else if (_board == null && _error != null) {
      children.add(
        InlineNotice(
          message: l10n.caravanBoardError,
          busy: _loading,
          onRetry: _load,
        ),
      );
    } else if (rows.isEmpty) {
      children.addAll(_empty(context));
    } else {
      for (final (i, r) in rows.indexed) {
        children.add(
          _BoardRow(
            row: r,
            type: widget.type,
            accent: accent,
            bookName: r.book == null ? null : _books[r.book!.toLowerCase()],
            meUid: widget.uid,
            onOpenOwnProfile: widget.onOpenOwnProfile,
          ),
        );
        if (i < rows.length - 1) {
          children.add(const ListDivider(indent: 14, endIndent: 14));
        }
      }
      if (_board?.mine == null) {
        children.addAll([
          const SizedBox(height: AppSpace.md),
          Text(
            l10n.caravanBoardYouOut,
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 13, color: a.textFaint),
          ),
        ]);
      }
    }

    return ProfilePanel(
      accent: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  /// Sem quem eu bloqueei (a dupla some se um dos dois está bloqueado).
  List<CaravanBoardRow> _visibleRows(List<CaravanBoardRow> rows) {
    final moderation = ModerationService.instance;
    if (moderation.blocked.isEmpty) return rows;
    return [
      for (final r in rows)
        if (!r.people.any((p) => moderation.isBlocked(p.uid))) r,
    ];
  }

  List<Widget> _empty(BuildContext context) {
    final l10n = context.l10n;
    final a = Appearance.of(context);
    final (text, cta, onTap) = switch (widget.type) {
      MonthAwardType.companheiro => (
        l10n.caravanBoardEmptyCompanion,
        l10n.caravanBoardCompanionCta,
        widget.onInviteCompanion,
      ),
      MonthAwardType.desafiante => (
        l10n.caravanBoardEmptyChallenge,
        l10n.caravanBoardChallengeCta,
        widget.onChallenge,
      ),
      MonthAwardType.guardiao => (l10n.caravanBoardEmptyReading, null, null),
      _ => (l10n.caravanBoardEmpty, null, null),
    };
    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTypography.body(size: 14, color: a.textSecondary),
        ),
      ),
      if (cta != null && onTap != null)
        TextCta(label: cta, leading: CinematicGlyph.people, onTap: onTap),
    ];
  }
}

/// Uma linha do placar: lugar, rosto(s), nome(s) e o número do prêmio.
class _BoardRow extends StatelessWidget {
  final CaravanBoardRow row;
  final MonthAwardType type;
  final Color accent;
  final String? bookName;
  final String meUid;
  final VoidCallback? onOpenOwnProfile;

  const _BoardRow({
    required this.row,
    required this.type,
    required this.accent,
    required this.meUid,
    this.bookName,
    this.onOpenOwnProfile,
  });

  String _name(BuildContext context, CaravanBoardPerson p) =>
      p.name.isEmpty ? context.l10n.monthCloseUnnamed : p.name;

  String? _value(BuildContext context) {
    final l10n = context.l10n;
    return switch (type) {
      MonthAwardType.podium => l10n.monthCloseSteps(row.value),
      MonthAwardType.constante => l10n.monthCloseYouDaysShort(row.value),
      MonthAwardType.guardiao =>
        row.people.first.bibleHidden && !row.isMe
            ? null
            : l10n.caravanBoardChapters(row.value),
      MonthAwardType.companheiro => l10n.caravanBoardTogether(row.value),
      MonthAwardType.desafiante => l10n.caravanBoardChallenges(row.value),
    };
  }

  void _open(BuildContext context, CaravanBoardPerson p) {
    if (p.uid == meUid) {
      onOpenOwnProfile?.call();
      return;
    }
    showCaravanPilgrimSheet(
      context,
      entry: LeagueEntry(
        uid: p.uid,
        name: _name(context, p),
        steps: 0,
        photoUrl: p.photoUrl,
        portraitStyle: p.portraitStyle,
        plus: p.plus,
      ),
      rank: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final medal = switch (row.place) {
      1 => AppColors.medalGold,
      2 => AppColors.medalSilver,
      3 => AppColors.medalBronze,
      _ => null,
    };
    final value = _value(context);
    final hiddenBible =
        type == MonthAwardType.guardiao &&
        row.people.first.bibleHidden &&
        !row.isMe;
    final sub = type == MonthAwardType.guardiao && !hiddenBible
        ? bookName
        : hiddenBible
        ? context.l10n.caravanBoardBibleHidden
        : null;
    final names = row.people.map((p) => _name(context, p)).join(' · ');
    // A dupla com você abre o perfil do outro.
    final tapTarget = row.people.length == 1
        ? row.people.first
        : row.people.where((p) => p.uid != meUid).firstOrNull;

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '${row.place}',
              textAlign: TextAlign.center,
              style: AppTypography.title(size: 16, color: medal ?? a.textFaint),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          _Faces(people: row.people),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  names,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(
                    size: 15,
                    weight: row.isMe ? FontWeight.w900 : FontWeight.w700,
                    color: a.text,
                  ),
                ),
                if (sub != null)
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(size: 12, color: a.textFaint),
                  ),
              ],
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: AppSpace.sm),
            Text(
              value,
              style: AppTypography.label(
                size: 14,
                weight: FontWeight.w800,
                color: medal ?? a.text,
              ),
            ),
          ],
        ],
      ),
    );

    return Material(
      color: row.isMe ? accent.withValues(alpha: 0.10) : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.scene),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.scene),
        onTap: tapTarget == null ? null : () => _open(context, tapTarget),
        child: content,
      ),
    );
  }
}

/// Um rosto, ou os dois da dupla sobrepostos.
class _Faces extends StatelessWidget {
  final List<CaravanBoardPerson> people;
  const _Faces({required this.people});

  static const _r = 18.0;

  @override
  Widget build(BuildContext context) {
    Widget face(CaravanBoardPerson p) => UserAvatar(
      photoUrl: p.photoUrl,
      name: p.name,
      radius: _r,
      seed: p.uid,
      style: p.portraitStyle,
    );
    if (people.length < 2) {
      return people.isEmpty
          ? const SizedBox(width: _r * 2)
          : face(people.first);
    }
    return SizedBox(
      width: _r * 2 + _r * 1.1,
      height: _r * 2,
      child: Stack(
        children: [
          face(people[0]),
          Positioned(left: _r * 1.1, child: face(people[1])),
        ],
      ),
    );
  }
}

/// Pílula de filtro da Caravana (cabe 5 lado a lado rolando, o que o
/// controle segmentado de 2 a 4 opções não faz).
class CaravanFilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;
  final CinematicGlyph? glyph;
  final bool small;

  const CaravanFilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
    this.glyph,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final tone = selected ? accent : a.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.scene),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            constraints: BoxConstraints(minHeight: small ? 34 : 40),
            padding: EdgeInsets.symmetric(horizontal: small ? 12 : 14),
            decoration: BoxDecoration(
              color: selected ? accent.withValues(alpha: 0.14) : a.cardFillSoft,
              borderRadius: BorderRadius.circular(AppRadii.scene),
              border: Border.all(
                color: selected ? accent : a.cardBorder.withValues(alpha: 0.55),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (glyph != null) ...[
                  CinematicIcon(
                    glyph: glyph!,
                    size: 15,
                    accent: tone,
                    framed: false,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: AppTypography.label(
                    size: small ? 12 : 13,
                    weight: selected ? FontWeight.w900 : FontWeight.w700,
                    color: selected ? a.text : tone,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
