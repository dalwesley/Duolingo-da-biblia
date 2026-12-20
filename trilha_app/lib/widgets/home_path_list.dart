import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../models/study_room.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'cinematic_icon.dart';
import 'home_path_light.dart';
import 'immersive_background.dart';
import 'ui_primitives.dart';
import 'user_avatar.dart';

/// Uma coisa do dia além da cena: o toque abre direto.
class HomePathItem {
  /// Identidade na lista: o cartão guarda o próprio estado ao mudar de
  /// lugar (é o que deixa o clarão de "feito" acontecer nele).
  final String id;
  final CinematicGlyph glyph;

  /// "Advento", "Seu grupo" — rótulo acima de [title], na cor do item.
  final String? kind;
  final String title;
  final String caption;
  final Color color;

  /// Pintura do cartão.
  final String art;

  /// No lugar da pintura (ex.: os dois retratos do Desafio).
  final Widget? portrait;

  /// O que flutua na pintura quando este é o próximo do caminho.
  final PathGlow glow;

  /// Passos que ainda dá para ganhar, já escritos ("até +30 passos"). Nulo
  /// quando a linha não paga passos por si.
  final String? steps;

  /// Pede atenção agora: sobe na lista.
  final bool hot;

  /// Feita hoje: apaga e desce.
  final bool done;

  /// Caminho que volta todo dia: ganha uma lanterna no topo da lista e um card
  /// com pintura.
  final bool daily;
  final VoidCallback onTap;

  const HomePathItem({
    required this.id,
    required this.glyph,
    this.kind,
    required this.title,
    required this.caption,
    required this.color,
    required this.art,
    required this.onTap,
    this.portrait,
    this.glow = PathGlow.motes,
    this.steps,
    this.hot = false,
    this.done = false,
    this.daily = false,
  });

  String get heading => kind == null ? title : '$kind • $title';

  /// O mesmo item com outro toque (ex.: a folha fecha antes de abrir).
  HomePathItem withTap(VoidCallback tap) => HomePathItem(
    id: id,
    glyph: glyph,
    kind: kind,
    title: title,
    caption: caption,
    color: color,
    art: art,
    portrait: portrait,
    onTap: tap,
    glow: glow,
    steps: steps,
    hot: hot,
    done: done,
    daily: daily,
  );

  /// Caminhos do dia e o que pede atenção agora vêm primeiro; o resto é
  /// convite, depois deles.
  bool get onRail => daily || hot;
}

/// "Ainda pelo caminho": o que sobra para hoje depois da cena do herói.
/// Um card só segura o título e os itens; dentro dele, cada item é um card.
/// Os cards são numerados depois da cena do herói, que é o 1. Os convites
/// sem hora (revisar erros) vêm depois dos caminhos do dia, no mesmo card.
/// Mostra até [_HomePathListState._visible]; o resto abre em "Ver mais".
///
/// O movimento só corre com a lista na tela, e para com "reduzir movimento".
class HomePathList extends StatefulWidget {
  final List<HomePathItem> items;

  /// A cena do herói já foi feita hoje (a 1ª lanterna).
  final bool sceneDone;

  /// Logo abaixo do herói: a cena dele já é o "A seguir", então não há cartão
  /// grande.
  final bool underHero;

  /// Título do card. Nulo = "Ainda pelo caminho".
  final String? title;

  /// Lanternas da conta do dia (cena + caminhos diários). A lista do
  /// cuidado do dia ("Também para hoje") não tem.
  final bool lanterns;

  /// Número do primeiro card (o 1 é a cena do herói).
  final int firstNumber;

  /// Linhas finas, sem pintura e sem número: para o cuidado do dia
  /// (leitura, baú, revisar, memorizar), que não disputa com os modos de jogo.
  final bool compact;

  const HomePathList({
    super.key,
    required this.items,
    this.sceneDone = false,
    this.underHero = false,
    this.title,
    this.lanterns = true,
    this.firstNumber = 2,
    this.compact = false,
  });

  @override
  State<HomePathList> createState() => _HomePathListState();
}

class _HomePathListState extends State<HomePathList>
    with TickerProviderStateMixin {
  static const _visible = 5;

  /// Volta do que é contínuo: a pintura e as partículas do cartão grande.
  static const _lifeLoop = Duration(seconds: 10);

  late final AnimationController _life = AnimationController(
    vsync: this,
    duration: _lifeLoop,
  );

  /// O caminho se acende uma vez, quando a lista entra na tela.
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  ScrollPosition? _scroll;
  bool _open = false;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AppMotion.reduced(context);
    final scroll = Scrollable.maybeOf(context)?.position;
    if (scroll != _scroll) {
      _scroll?.removeListener(_check);
      _scroll = scroll?..addListener(_check);
    }
    _checkNextFrame();
  }

  @override
  void didUpdateWidget(covariant HomePathList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkNextFrame();
  }

  @override
  void dispose() {
    _scroll?.removeListener(_check);
    _life.dispose();
    _enter.dispose();
    super.dispose();
  }

  void _checkNextFrame() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());

  void _check() {
    if (!mounted) return;
    if (_reduced) {
      _life.stop();
      _enter.value = 1;
      return;
    }
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final screen = MediaQuery.sizeOf(context).height;
    final top = box.localToGlobal(Offset.zero).dy;
    final seen = _scroll == null || (top < screen && top + box.size.height > 0);
    if (seen && !_life.isAnimating) _life.repeat();
    if (!seen && _life.isAnimating) _life.stop();
    // Entra com um palmo da lista à vista, não na primeira linha de pixel.
    if (_enter.isDismissed && (_scroll == null || top < screen * 0.86)) {
      _enter.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final all = widget.items;
    final folds = all.length > _visible;
    final items = folds && !_open ? all.take(_visible).toList() : all;
    final goals = [
      (id: 'scene', done: widget.sceneDone, color: AppRoles.reward),
      for (final i in all)
        if (i.daily) (id: i.id, done: i.done, color: i.color),
    ];
    // Acesas primeiro: a fileira enche da esquerda para a direita.
    final daily = widget.lanterns
        ? [...goals.where((g) => g.done), ...goals.where((g) => !g.done)]
        : const <({String id, bool done, Color color})>[];
    final lit = daily.where((d) => d.done).length;
    final allLit = lit == daily.length;
    // Caminhos do dia e o que pede atenção primeiro; os convites depois. Todos
    // no mesmo card, numerados em seguida.
    final stops = [
      ...items.where((i) => i.onRail),
      ...items.where((i) => !i.onRail),
    ];
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionLabel(widget.title ?? l10n.homeMoreToday, size: 11),
                  // As lanternas ao lado são o desenho desta conta.
                  if (daily.length > 1) ...[
                    const SizedBox(height: 2),
                    Text(
                      allLit
                          ? l10n.homePathAllDone
                          : l10n.homePathLanterns(lit, daily.length),
                      style: AppTypography.body(
                        size: 12,
                        weight: FontWeight.w600,
                        color: a.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (daily.length > 1) ...[
              const SizedBox(width: AppSpace.sm),
              PathLanterns(lanterns: daily),
            ],
          ],
        ),
        SizedBox(height: widget.compact ? AppSpace.xs : AppSpace.md),
        for (var i = 0; i < stops.length; i++)
          _PathStop(
            key: ValueKey(stops[i].id),
            index: i,
            number: i + widget.firstNumber,
            item: stops[i],
            next: i + 1 < stops.length ? stops[i + 1] : null,
            compact: widget.compact,
            lead:
                !widget.compact &&
                !widget.underHero &&
                i == 0 &&
                stops[i].onRail &&
                !stops[i].done,
            life: _life,
            enter: _enter,
          ),
        if (folds)
          _FoldRow(
            open: _open,
            hidden: all.length - _visible,
            onTap: () => setState(() => _open = !_open),
          ),
      ],
    );
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.md,
        AppSpace.lg,
        AppSpace.md,
        AppSpace.md,
      ),
      child: list,
    );
  }
}

/// Vão entre os cards.
const _cardGap = 10.0;

/// Retratos no lado direito do card, onde ficaria a pintura.
class _PortraitSide extends StatelessWidget {
  final Widget child;

  const _PortraitSide({required this.child});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: Padding(
      padding: const EdgeInsets.only(right: AppSpace.xl + AppSpace.sm),
      child: child,
    ),
  );
}

/// Uma parada: o cartão, o clarão de "feito" sobre o selo e o vão até a
/// próxima.
class _PathStop extends StatefulWidget {
  final int index;

  /// Lugar no dia (a cena do herói é o 1).
  final int number;
  final HomePathItem item;
  final HomePathItem? next;

  /// O próximo do caminho: cartão grande e vivo.
  final bool lead;

  /// Linha fina sem pintura ([_SlimRow]).
  final bool compact;

  final Animation<double> life;
  final Animation<double> enter;

  const _PathStop({
    super.key,
    required this.index,
    required this.number,
    required this.item,
    required this.next,
    required this.lead,
    this.compact = false,
    required this.life,
    required this.enter,
  });

  @override
  State<_PathStop> createState() => _PathStopState();
}

class _PathStopState extends State<_PathStop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  bool _pressed = false;

  @override
  void didUpdateWidget(covariant _PathStop oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Acabou de ser feito: o clarão espera a Home voltar à frente (o ticker
    // fica mudo sob outra tela).
    if (!oldWidget.item.done &&
        widget.item.done &&
        !AppMotion.reduced(context)) {
      _burst.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  void _press(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final item = widget.item;
    final last = widget.next == null;
    final gap = last || widget.compact ? 0.0 : _cardGap;
    final tone = item.done ? a.textFaint : a.ink(item.color);
    final start = math.min(0.12 * widget.index, 0.5);
    final curve = widget.enter.drive(
      CurveTween(curve: Interval(start, start + 0.5, curve: AppMotion.enter)),
    );
    final card = AnimatedSize(
      duration: AppMotion.of(context, AppMotion.gentle),
      curve: AppMotion.enter,
      alignment: Alignment.topCenter,
      child: widget.lead
          ? _LeadCard(item: item, tone: tone, life: widget.life)
          : widget.compact
          ? _SlimRow(item: item, divider: widget.index > 0)
          : _RowCard(item: item, number: widget.number),
    );
    return Semantics(
      button: true,
      label: [
        item.heading,
        if (!item.done) ?item.steps,
        item.caption,
      ].join(', '),
      excludeSemantics: true,
      child: FadeTransition(
        opacity: curve,
        alwaysIncludeSemantics: true,
        child: SlideTransition(
          position: curve.drive(
            Tween(begin: const Offset(0.06, 0), end: Offset.zero),
          ),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => _press(true),
            onTapCancel: () => _press(false),
            onTapUp: (_) => _press(false),
            onTap: () {
              ActHaptics.tap();
              item.onTap();
            },
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsets.only(bottom: gap),
                  child: AnimatedScale(
                    scale: _pressed ? 0.985 : 1,
                    duration: AppMotion.quick,
                    curve: AppMotion.enter,
                    child: card,
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: PathBurstPainter(
                          burst: _burst,
                          x: widget.compact
                              ? _SlimRow.icon / 2
                              : _RowCard.pad + _RowCard.icon / 2,
                          ringRadius: widget.lead
                              ? AppMetrics.leadingIcon / 2
                              : widget.compact
                              ? _SlimRow.icon / 2
                              : _RowCard.icon / 2,
                          // No cartão grande o selo fica no topo.
                          ringTop: widget.lead ? _LeadCard.pad : null,
                          gap: gap,
                          reward: AppRoles.reward,
                        ),
                      ),
                    ),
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

/// Chão do cartão: o texto fica nele; a pintura abre à direita.
Color _groundOf(AppearanceStyle a) =>
    a.onDark ? const Color(0xFF0C1422) : const Color(0xFFEAF1F8);

/// No papel claro o ouro puro some: desce até ter contraste.
Color _goldOf(AppearanceStyle a) => a.onDark
    ? AppRoles.reward
    : Color.lerp(AppRoles.reward, Colors.black, 0.45)!;

/// O próximo do caminho: pintura inteira, viva, com o botão na cor do item.
class _LeadCard extends StatelessWidget {
  final HomePathItem item;
  final Color tone;
  final Animation<double> life;

  const _LeadCard({required this.item, required this.tone, required this.life});

  static const pad = 14.0;
  static const _minHeight = 148.0;

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    final ground = _groundOf(a);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final width = MediaQuery.sizeOf(context).width;
    return Container(
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
        boxShadow: [
          BoxShadow(
            color: tone.withValues(alpha: a.onDark ? 0.3 : 0.22),
            blurRadius: 24,
            spreadRadius: -4,
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
        border: Border.all(color: tone.withValues(alpha: 0.7), width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (item.portrait case final portrait?)
                    _PortraitSide(child: portrait)
                  else
                    AnimatedBuilder(
                      animation: life,
                      builder: (context, child) {
                        final w = math.sin(life.value * 2 * math.pi);
                        return Transform.translate(
                          offset: Offset(w * 5, 0),
                          child: Transform.scale(
                            scale: 1.1 + 0.025 * w,
                            child: child,
                          ),
                        );
                      },
                      child: Image.asset(
                        item.art,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0.2, -0.2),
                        // A 1ª tela pode medir zero antes de o sistema
                        // responder.
                        cacheWidth: math.max(1, (width * dpr).round()),
                        excludeFromSemantics: true,
                      ),
                    ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          ground.withValues(alpha: 0.96),
                          ground.withValues(alpha: a.onDark ? 0.72 : 0.84),
                          ground.withValues(alpha: a.onDark ? 0.05 : 0.2),
                        ],
                        stops: const [0.1, 0.5, 1],
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          ground.withValues(alpha: 0),
                          ground.withValues(alpha: 0.78),
                        ],
                        stops: const [0.4, 1],
                      ),
                    ),
                  ),
                  CustomPaint(
                    painter: PathGlowPainter(
                      life: life,
                      glow: item.glow,
                      tone: item.color,
                      onDark: a.onDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                _RowCard.pad + (_RowCard.icon - AppMetrics.leadingIcon) / 2,
                pad,
                pad,
                pad,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ToneRing(glyph: item.glyph, tone: tone, ground: ground),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 2),
                        SectionLabel(
                          item.kind == null
                              ? l10n.homePathNext
                              : '${l10n.homePathNext} • ${item.kind}',
                          size: 10,
                          maxLines: 1,
                          color: tone,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.display(
                            size: 24,
                            height: 1.08,
                            weight: FontWeight.w900,
                            color: a.text,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.caption,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body(
                            size: 12.5,
                            weight: FontWeight.w600,
                            color: a.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: AppSpace.md,
                          runSpacing: AppSpace.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _OpenPill(tone: tone),
                            if (item.steps case final steps?)
                              Text(
                                steps,
                                style: AppTypography.body(
                                  size: 13,
                                  weight: FontWeight.w800,
                                  color: _goldOf(a),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Parada comum: card no chão do tema ([AppearanceStyle.artGround]), pintura
/// à direita sob um véu da mesma cor que vem da esquerda. Ícone num círculo na
/// cor do item, "2. Advento", o que é o item, os passos em ouro e a seta. O
/// número segue a ordem do dia: o 1 é a cena do herói. Feita, a pintura apaga
/// e o ícone vira check.
class _RowCard extends StatelessWidget {
  final HomePathItem item;

  /// Lugar no dia (a cena do herói é o 1).
  final int number;

  const _RowCard({required this.item, required this.number});

  /// Círculo do ícone e o respiro do card. O clarão de "feito" abre do centro
  /// do círculo.
  static const icon = 36.0;
  static const pad = 10.0;

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final ground = a.artGround;
    final done = item.done;
    final tone = done ? a.textFaint : a.ink(item.color);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final kind = item.kind;
    final headline = '$number. ${kind ?? item.title}';
    final detail = kind == null ? item.caption : item.title;
    // Embaixo, os passos em ouro; sem passos (ou feito), a legenda.
    final steps = done ? null : item.steps;
    final foot = kind == null ? null : steps ?? item.caption;
    final quiet = done ? a.textFaint : a.textSecondary;
    return Container(
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
        border: Border.all(color: a.cardBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: done ? 0.35 : 1,
                child: item.portrait != null
                    ? _PortraitSide(child: item.portrait!)
                    : Image.asset(
                        item.art,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0.72, -0.1),
                        cacheWidth: math.max(
                          1,
                          (MediaQuery.sizeOf(context).width * dpr).round(),
                        ),
                        excludeFromSemantics: true,
                      ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      ground.withValues(alpha: 0.95),
                      ground.withValues(alpha: 0.9),
                      ground.withValues(alpha: 0.4),
                      ground.withValues(alpha: 0),
                    ],
                    stops: const [0.0, 0.42, 0.68, 1.0],
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 68),
              child: Padding(
                padding: const EdgeInsets.all(pad),
                child: Row(
                  children: [
                    Container(
                      width: icon,
                      height: icon,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color.alphaBlend(
                          tone.withValues(alpha: 0.14),
                          ground,
                        ),
                        border: Border.all(
                          color: tone.withValues(alpha: 0.55),
                          width: 1.2,
                        ),
                      ),
                      child: CinematicIcon(
                        glyph: done ? CinematicGlyph.check : item.glyph,
                        size: 17,
                        accent: tone,
                        framed: false,
                        rawInk: true,
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            headline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.title(
                              size: 16,
                              height: 1.15,
                              color: done ? a.textSecondary : a.text,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body(
                              size: 12.5,
                              weight: FontWeight.w600,
                              height: 1.2,
                              color: quiet,
                            ),
                          ),
                          if (foot case final foot? when foot.isNotEmpty) ...[
                            const SizedBox(height: 1),
                            Text(
                              foot,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body(
                                size: 12.5,
                                weight: steps != null
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                height: 1.2,
                                color: steps != null ? _goldOf(a) : quiet,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    ListChevron(color: done ? a.textFaint : a.textSecondary),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Linha do cuidado do dia: sem pintura e sem card próprio. Ícone pequeno na
/// cor do item, o título, a legenda numa linha, os passos em ouro e a seta. Um
/// fio separa as linhas. Feita, apaga e o ícone vira check.
class _SlimRow extends StatelessWidget {
  final HomePathItem item;

  /// Fio em cima (todas menos a primeira).
  final bool divider;

  const _SlimRow({required this.item, required this.divider});

  static const icon = 30.0;

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final done = item.done;
    final tone = done ? a.textFaint : a.ink(item.color);
    final steps = done ? null : item.steps;
    final title = item.kind ?? item.title;
    final detail = item.kind == null ? item.caption : item.title;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? Border(top: BorderSide(color: a.cardBorder))
            : null,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
          child: Row(
            children: [
              Container(
                width: icon,
                height: icon,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tone.withValues(alpha: 0.12),
                ),
                child: CinematicIcon(
                  glyph: done ? CinematicGlyph.check : item.glyph,
                  size: 15,
                  accent: tone,
                  framed: false,
                  rawInk: true,
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title(
                        size: 15,
                        height: 1.15,
                        color: done ? a.textSecondary : a.text,
                      ),
                    ),
                    if (detail.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 12,
                          weight: FontWeight.w600,
                          height: 1.2,
                          color: done ? a.textFaint : a.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (steps != null) ...[
                const SizedBox(width: AppSpace.sm),
                Text(
                  steps,
                  style: AppTypography.body(
                    size: 12,
                    weight: FontWeight.w800,
                    color: _goldOf(a),
                  ),
                ),
              ],
              const SizedBox(width: AppSpace.xs),
              ListChevron(color: done ? a.textFaint : a.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Selo da parada: contorno na cor do item sobre um sopro dela.
class _ToneRing extends StatelessWidget {
  final CinematicGlyph glyph;
  final Color tone;
  final Color ground;

  const _ToneRing({
    required this.glyph,
    required this.tone,
    required this.ground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppMetrics.leadingIcon,
      height: AppMetrics.leadingIcon,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.alphaBlend(tone.withValues(alpha: 0.16), ground),
        border: Border.all(color: tone.withValues(alpha: 0.8), width: 1.5),
      ),
      child: CinematicIcon(glyph: glyph, size: 18, accent: tone, framed: false),
    );
  }
}

/// "Abrir →" na cor do item. Só rótulo: o cartão inteiro é o toque, e o
/// ouro continua sendo só do herói.
class _OpenPill extends StatelessWidget {
  final Color tone;

  const _OpenPill({required this.tone});

  @override
  Widget build(BuildContext context) {
    final ink = ThemeData.estimateBrightnessForColor(tone) == Brightness.light
        ? AppColors.inkOnAccent
        : AppColors.textOnDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: tone,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.chestOpenShort,
            style: AppTypography.body(
              size: 13,
              weight: FontWeight.w800,
              height: 1,
              color: ink,
            ),
          ),
          const SizedBox(width: 6),
          CinematicIcon(
            glyph: CinematicGlyph.forward,
            size: 13,
            accent: ink,
            framed: false,
            rawInk: true,
          ),
        ],
      ),
    );
  }
}

/// Rodapé da lista: abre e fecha os cartões além dos primeiros.
class _FoldRow extends StatelessWidget {
  final bool open;
  final int hidden;
  final VoidCallback onTap;

  const _FoldRow({
    required this.open,
    required this.hidden,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    return Semantics(
      button: true,
      expanded: open,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          ActHaptics.tap();
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                open ? l10n.homeMoreSeeLess : l10n.homeMoreSeeMore(hidden),
                style: AppTypography.body(
                  size: 12,
                  weight: FontWeight.w700,
                  color: a.textSecondary,
                ),
              ),
              const SizedBox(width: AppSpace.xs),
              RotatedBox(
                quarterTurns: open ? 3 : 1,
                child: ListChevron(color: a.textSecondary, size: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Grupo": quantos do grupo já caminharam hoje. Quem caminhou fica aceso;
/// quem ainda não, apagado.
class HomeGroupPulse extends StatelessWidget {
  final String groupName;
  final List<RoomMember> members;

  /// Eu já caminhei hoje? Vem do aparelho: a minha linha no grupo só sobe
  /// na próxima sincronização.
  final bool iWalkedToday;
  final VoidCallback onTap;

  const HomeGroupPulse({
    super.key,
    required this.groupName,
    required this.members,
    required this.iWalkedToday,
    required this.onTap,
  });

  static const _faces = 4;

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final l10n = context.l10n;
    bool walked(RoomMember m) => m.walkedToday() || (m.isUser && iWalkedToday);
    // Quem já caminhou aparece primeiro.
    final ordered = [
      for (final m in members)
        if (walked(m)) (member: m, lit: true),
      for (final m in members)
        if (!walked(m)) (member: m, lit: false),
    ];
    final done = members.where(walked).length;
    final line = l10n.homeGroupWalkedToday(done, members.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CinematicIcon(
              glyph: CinematicGlyph.people,
              size: 14,
              accent: a.sectionLabel,
              framed: false,
            ),
            const SizedBox(width: 6),
            SectionLabel(l10n.roomFallbackName, size: 11),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        Semantics(
          button: true,
          label: '$groupName, $line',
          excludeSemantics: true,
          child: GlassCard(
            onTap: () {
              ActHaptics.tap();
              onTap();
            },
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.title(size: 14, color: a.text),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        groupName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 12,
                          weight: FontWeight.w600,
                          color: a.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                _FaceStack(faces: ordered.take(_faces).toList()),
                const SizedBox(width: AppSpace.sm),
                _GroupRing(value: members.isEmpty ? 0 : done / members.length),
                const SizedBox(width: AppSpace.xs),
                ListChevron(color: a.textFaint),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FaceStack extends StatelessWidget {
  final List<({RoomMember member, bool lit})> faces;

  const _FaceStack({required this.faces});

  static const _size = 32.0;
  static const _step = 21.0;

  @override
  Widget build(BuildContext context) {
    if (faces.isEmpty) return const SizedBox.shrink();
    final a = Appearance.of(context);
    final cedar = a.ink(AppColors.cedar);
    return SizedBox(
      width: (faces.length - 1) * _step + _size,
      height: _size,
      child: Stack(
        children: [
          // De trás para a frente: o primeiro rosto fica por cima.
          for (var i = faces.length - 1; i >= 0; i--)
            Positioned(
              left: i * _step,
              child: Container(
                width: _size,
                height: _size,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: faces[i].lit ? cedar : _groundOf(a),
                ),
                child: Opacity(
                  opacity: faces[i].lit ? 1 : 0.4,
                  child: UserAvatar(
                    name: faces[i].member.name,
                    photoUrl: faces[i].member.photoUrl,
                    seed: faces[i].member.uid,
                    style: faces[i].member.portraitStyle,
                    radius: _size / 2 - 2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Quanto do grupo já caminhou hoje.
class _GroupRing extends StatelessWidget {
  final double value;

  const _GroupRing({required this.value});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return SizedBox(
      width: 26,
      height: 26,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
        duration: AppMotion.of(context, AppMotion.scene),
        curve: AppMotion.enter,
        builder: (context, v, _) => CircularProgressIndicator(
          value: v,
          strokeWidth: 3,
          strokeCap: StrokeCap.round,
          backgroundColor: a.progressTrack,
          color: AppRoles.reward,
        ),
      ),
    );
  }
}
