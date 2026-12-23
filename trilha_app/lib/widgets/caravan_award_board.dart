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
import '../utils/app_glyphs.dart';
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
      Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
        child: Row(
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
      ),
      if (widget.type == MonthAwardType.podium) ...[
        const SizedBox(height: AppSpace.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Wrap(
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
      final chase = _chase(context, rows);
      for (final (i, r) in rows.indexed) {
        final next = i + 1 < rows.length ? rows[i + 1] : null;
        children.add(
          _BoardRow(
            row: r,
            type: widget.type,
            accent: accent,
            bookName: r.book == null ? null : _books[r.book!.toLowerCase()],
            meUid: widget.uid,
            chase: r.isMe ? chase : null,
            onOpenOwnProfile: widget.onOpenOwnProfile,
          ),
        );
        // Sem linha colada na sua faixa nem entre as do pódio (já têm fundo).
        if (next != null && !r.isMe && !next.isMe && r.place > 3) {
          children.add(const ListDivider(indent: 14, endIndent: 14));
        }
      }
      if (_board?.mine == null) {
        final (cta, onTap) = switch (widget.type) {
          MonthAwardType.companheiro => (
            l10n.caravanBoardCompanionCta,
            widget.onInviteCompanion,
          ),
          MonthAwardType.desafiante => (
            l10n.caravanBoardChallengeCta,
            widget.onChallenge,
          ),
          _ => (null, null),
        };
        children.addAll([
          const SizedBox(height: AppSpace.md),
          Text(
            l10n.caravanBoardYouOut,
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 13, color: a.textFaint),
          ),
          if (cta != null && onTap != null)
            TextCta(label: cta, leading: CinematicGlyph.people, onTap: onTap),
        ]);
      }
    }

    return ProfilePanel(
      accent: accent,
      padding: const EdgeInsets.fromLTRB(6, 14, 6, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  /// Sua linha: quanto falta para passar quem está logo acima, ou que você
  /// vai na frente (ou empatado na frente). Igual ao placar de Passos.
  String? _chase(BuildContext context, List<CaravanBoardRow> rows) {
    final l10n = context.l10n;
    final mine = rows.where((r) => r.isMe).firstOrNull;
    if (mine == null) return null;
    if (mine.place == 1) {
      if (rows.length < 2) return null;
      final tied = rows.any((r) => !r.isMe && r.place == 1);
      return tied ? l10n.caravanBoardTiedLead : l10n.caravanBoardLeading;
    }
    final above = rows.where((r) => r.place < mine.place).lastOrNull;
    if (above == null) return null;
    // Leitura reservada: não dá a conta de quem escondeu a Bíblia.
    if (widget.type == MonthAwardType.guardiao &&
        above.people.any((p) => p.bibleHidden)) {
      return null;
    }
    final gap = (above.value - mine.value + 1).clamp(1, 1 << 30);
    final name = caravanBoardNames(context, above.people);
    return switch (widget.type) {
      MonthAwardType.podium => l10n.caravanBoardChaseSteps(gap, name),
      MonthAwardType.constante => l10n.caravanBoardChaseDays(gap, name),
      MonthAwardType.guardiao => l10n.caravanBoardChaseChapters(gap, name),
      MonthAwardType.companheiro => l10n.caravanBoardChaseTogether(gap, name),
      MonthAwardType.desafiante => l10n.caravanBoardChaseChallenges(gap, name),
    };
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

/// Primeiro nome de cada um ("Fabio e Miriã"): a linha da dupla cabe.
String caravanBoardNames(
  BuildContext context,
  List<CaravanBoardPerson> people,
) {
  String first(CaravanBoardPerson p) {
    final n = p.name.trim();
    if (n.isEmpty) return context.l10n.monthCloseUnnamed;
    return people.length > 1 ? n.split(RegExp(r'\s+')).first : n;
  }

  if (people.length >= 2) {
    return context.l10n.caravanBoardPairAnd(first(people[0]), first(people[1]));
  }
  return people.isEmpty ? '' : first(people.first);
}

/// Uma linha do placar, no mesmo desenho do placar de Passos: disco de
/// medalha no top 3, coroa em quem lidera, anel da medalha no rosto, o
/// número grande à direita com a unidade embaixo e, na sua linha, quanto
/// falta para passar quem está acima.
class _BoardRow extends StatelessWidget {
  final CaravanBoardRow row;
  final MonthAwardType type;
  final Color accent;
  final String? bookName;
  final String meUid;
  final String? chase;
  final VoidCallback? onOpenOwnProfile;

  const _BoardRow({
    required this.row,
    required this.type,
    required this.accent,
    required this.meUid,
    this.bookName,
    this.chase,
    this.onOpenOwnProfile,
  });

  String _name(BuildContext context, CaravanBoardPerson p) =>
      p.name.isEmpty ? context.l10n.monthCloseUnnamed : p.name;

  /// "20 dias" partido em número e unidade.
  (String, String)? _value(BuildContext context, bool hiddenBible) {
    if (hiddenBible) return null;
    final l10n = context.l10n;
    final text = switch (type) {
      MonthAwardType.podium => l10n.monthCloseSteps(row.value),
      MonthAwardType.constante => l10n.monthCloseYouDaysShort(row.value),
      MonthAwardType.guardiao => l10n.caravanBoardChapters(row.value),
      MonthAwardType.companheiro => l10n.caravanBoardTogether(row.value),
      MonthAwardType.desafiante => l10n.caravanBoardChallenges(row.value),
    };
    final cut = text.indexOf(' ');
    if (cut < 0) return (text, '');
    return (text.substring(0, cut), text.substring(cut + 1));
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
    final hiddenBible =
        type == MonthAwardType.guardiao &&
        row.people.first.bibleHidden &&
        !row.isMe;
    final value = _value(context, hiddenBible);
    final sub =
        chase ??
        (hiddenBible
            ? context.l10n.caravanBoardBibleHidden
            : type == MonthAwardType.guardiao
            ? bookName
            : null);
    // A dupla com você abre o perfil do outro.
    final tapTarget = row.people.length == 1
        ? row.people.first
        : row.people.where((p) => p.uid != meUid).firstOrNull;

    final content = Row(
      children: [
        CaravanRankMark(rank: row.place),
        const SizedBox(width: 10),
        _Faces(people: row.people, medal: medal, crown: row.place == 1),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                caravanBoardNames(context, row.people),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.title(size: 14, color: a.text),
              ),
              if (sub != null && sub.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: chase != null
                        ? AppTypography.body(
                            size: 12,
                            weight: FontWeight.w700,
                            color: AppRoles.success,
                          )
                        : AppTypography.body(size: 12, color: a.textFaint),
                  ),
                ),
            ],
          ),
        ),
        if (value != null) ...[
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value.$1,
                style: AppTypography.title(
                  size: 16,
                  weight: FontWeight.w900,
                  color: medal ?? a.text,
                ),
              ),
              if (value.$2.isNotEmpty)
                Text(
                  value.$2,
                  style: AppTypography.label(
                    size: 10,
                    letterSpacing: 0.2,
                    color: a.textFaint,
                  ),
                ),
            ],
          ),
        ] else if (hiddenBible)
          CinematicIcon(
            glyph: CinematicGlyph.lock,
            size: 16,
            accent: a.textFaint,
            framed: false,
          ),
      ],
    );

    final decoration = row.isMe
        ? BoxDecoration(
            color: a.selected.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: a.selected.withValues(alpha: 0.4)),
          )
        : BoxDecoration(
            color: medal?.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(AppRadii.md),
          );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: tapTarget == null ? null : () => _open(context, tapTarget),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
          padding: const EdgeInsets.fromLTRB(8, 9, 10, 9),
          decoration: decoration,
          child: content,
        ),
      ),
    );
  }
}

/// Um rosto, ou os dois da dupla sobrepostos. Anel na cor da medalha,
/// coroa em quem lidera, selo do Peregrino+.
class _Faces extends StatelessWidget {
  final List<CaravanBoardPerson> people;
  final Color? medal;
  final bool crown;

  const _Faces({required this.people, this.medal, this.crown = false});

  static const _r = 17.0;

  @override
  Widget build(BuildContext context) {
    Widget face(CaravanBoardPerson p, {bool withCrown = false}) =>
        CaravanMarkedAvatar(
          crown: withCrown,
          plus: p.plus,
          child: UserAvatar(
            photoUrl: p.photoUrl,
            name: p.name,
            radius: _r,
            seed: p.uid,
            style: p.portraitStyle,
            borderColor: medal,
          ),
        );
    if (people.length < 2) {
      return people.isEmpty
          ? const SizedBox(width: _r * 2)
          : face(people.first, withCrown: crown);
    }
    return SizedBox(
      width: _r * 2 + _r * 1.1,
      height: _r * 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          face(people[0]),
          Positioned(
            left: _r * 1.1,
            child: face(people[1], withCrown: crown),
          ),
        ],
      ),
    );
  }
}

/// Pílula de filtro da Caravana (modos do pódio dentro do placar).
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
                    letterSpacing: 0.2,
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

/// Avatar da Caravana com as marcas: coroa em cima para quem lidera o mês
/// (a coroa é de liderança) e o selo + do Peregrino+ no canto, pequeno —
/// mostra quem apoia sem pesar mais que a posição.
class CaravanMarkedAvatar extends StatelessWidget {
  final Widget child;
  final bool crown;
  final bool plus;

  const CaravanMarkedAvatar({
    super.key,
    required this.child,
    this.crown = false,
    this.plus = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!crown && !plus) return child;
    final a = Appearance.of(context);
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        child,
        if (crown)
          Positioned(
            top: -13,
            child: Transform.rotate(
              angle: -0.18,
              child: CinematicIcon(
                glyph: CinematicGlyph.crown,
                size: 18,
                accent: AppColors.medalGold,
                framed: false,
              ),
            ),
          ),
        if (plus)
          Positioned(
            right: -3,
            bottom: -3,
            child: Semantics(
              label: context.l10n.pilgrimBadge,
              child: Container(
                width: 17,
                height: 17,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppRoles.reward,
                  border: Border.all(color: a.cardFill, width: 1.5),
                ),
                child: const Center(
                  child: CinematicIcon(
                    glyph: AppGlyphs.plus,
                    size: 11,
                    accent: AppColors.inkOnAccent,
                    framed: false,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Lugar no placar: disco de medalha no top 3, número apagado depois.
class CaravanRankMark extends StatelessWidget {
  final int rank;

  const CaravanRankMark({super.key, required this.rank});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final medal = switch (rank) {
      1 => AppColors.medalGold,
      2 => AppColors.medalSilver,
      3 => AppColors.medalBronze,
      _ => null,
    };

    if (medal == null) {
      return SizedBox(
        width: 28,
        height: 28,
        child: Center(
          child: Text(
            '$rank',
            textAlign: TextAlign.center,
            style: AppTypography.title(
              size: rank >= 10 ? 12 : 14,
              color: a.textFaint,
            ),
          ),
        ),
      );
    }

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: medal,
        boxShadow: [
          BoxShadow(
            color: medal.withValues(alpha: 0.38),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '$rank',
          style: AppTypography.title(
            size: 14,
            weight: FontWeight.w900,
            color: AppColors.medalInk,
          ),
        ),
      ),
    );
  }
}
