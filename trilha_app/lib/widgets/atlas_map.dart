/// Mini mapa do Atlas: litoral, rios e lagos (Natural Earth, domínio
/// público) desenhados offline, com os lugares por cima.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../data/atlas.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';

class AtlasMapData {
  final List<Float32List> land;
  final List<Float32List> coast;
  final List<Float32List> rivers;
  final List<Float32List> lakes;

  AtlasMapData._(this.land, this.coast, this.rivers, this.lakes);

  static AtlasMapData parse(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    List<Float32List> read(String key) => [
      for (final line in (map[key] as List? ?? const []))
        Float32List.fromList([
          for (final v in (line as List)) (v as num).toDouble() / 100,
        ]),
    ];
    return AtlasMapData._(
      read('land'),
      read('coast'),
      read('rivers'),
      read('lakes'),
    );
  }

  static AtlasMapData? _data;
  static Future<AtlasMapData>? _loading;

  static Future<AtlasMapData> load() {
    final data = _data;
    if (data != null) return Future.value(data);
    return _loading ??= () async {
      final raw = await rootBundle.loadString(
        'assets/data/atlas_map.json',
        cache: false,
      );
      final parsed = await compute(parse, raw);
      _data = parsed;
      return parsed;
    }();
  }
}

/// Lugares em destaque (ouro, com nome) e, ao redor, os lugares mais citados
/// que cabem na vista, para dar referência.
class AtlasMiniMap extends StatelessWidget {
  final List<AtlasEntity> focus;
  final double height;

  /// Força o mapa escuro/claro (folha de papel do leitor); nulo = aparência.
  final bool? dark;

  const AtlasMiniMap({
    super.key,
    required this.focus,
    this.height = 190,
    this.dark,
  });

  @override
  Widget build(BuildContext context) {
    final points = focus.where((e) => e.hasCoords).toList();
    if (points.isEmpty) return const SizedBox.shrink();
    final a = Appearance.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return FutureBuilder<(AtlasMapData, AtlasData)>(
      future: Future.wait([
        AtlasMapData.load(),
        AtlasRepository.instance.load(),
      ]).then((r) => (r[0] as AtlasMapData, r[1] as AtlasData)),
      builder: (context, snap) {
        final ready = snap.data;
        return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.scene),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: ready == null
                ? ColoredBox(color: _MapColors.of(dark ?? a.onDark).sea)
                : CustomPaint(
                    painter: _MapPainter(
                      map: ready.$1,
                      focus: points,
                      nearby: ready.$2.places
                          .where((e) => e.hasCoords)
                          .toList(),
                      lang: lang,
                      colors: _MapColors.of(dark ?? a.onDark),
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _MapColors {
  final Color sea;
  final Color land;
  final Color coast;
  final Color river;
  final Color label;
  final Color faint;
  final Color halo;
  final Color focus;

  const _MapColors({
    required this.sea,
    required this.land,
    required this.coast,
    required this.river,
    required this.label,
    required this.faint,
    required this.halo,
    required this.focus,
  });

  factory _MapColors.of(bool dark) => dark
      ? const _MapColors(
          sea: Color(0xFF1E3550),
          land: Color(0xFF1A2232),
          coast: Color(0xFF3C5372),
          river: Color(0xFF3E6E9E),
          label: Color(0xFFE6ECF5),
          faint: Color(0xFF8D9DB2),
          halo: Color(0xFF0E131E),
          focus: AppRoles.reward,
        )
      : const _MapColors(
          sea: Color(0xFFBFD6EC),
          land: Color(0xFFF1ECE1),
          coast: Color(0xFF8FA9C4),
          river: Color(0xFF6A9CCB),
          label: Color(0xFF1C2230),
          faint: Color(0xFF5B6B80),
          halo: Color(0xFFF6F2E8),
          focus: Color(0xFFB86E12),
        );
}

class _MapPainter extends CustomPainter {
  final AtlasMapData map;
  final List<AtlasEntity> focus;
  final List<AtlasEntity> nearby;
  final String lang;
  final _MapColors colors;

  _MapPainter({
    required this.map,
    required this.focus,
    required this.nearby,
    required this.lang,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Vista: os pontos em foco com folga; no mínimo 5° de largura.
    var minLon = focus.map((e) => e.lon!).reduce(math.min);
    var maxLon = focus.map((e) => e.lon!).reduce(math.max);
    var minLat = focus.map((e) => e.lat!).reduce(math.min);
    var maxLat = focus.map((e) => e.lat!).reduce(math.max);
    final midLat = (minLat + maxLat) / 2;
    final k = math.cos(midLat * math.pi / 180);
    final aspect = size.width / size.height;
    var spanX = math.max((maxLon - minLon) * k * 1.35, 5.0 * k);
    var spanY = math.max((maxLat - minLat) * 1.35, spanX / aspect);
    spanX = math.max(spanX, spanY * aspect);
    spanY = spanX / aspect;
    final cx = (minLon + maxLon) / 2 * k;
    final cy = (minLat + maxLat) / 2;
    final scale = size.width / spanX;
    Offset at(double lon, double lat) => Offset(
      (lon * k - cx) * scale + size.width / 2,
      (cy - lat) * scale + size.height / 2,
    );

    Path path(Float32List pts, {bool close = false}) {
      final p = Path()..moveTo(at(pts[0], pts[1]).dx, at(pts[0], pts[1]).dy);
      for (var i = 2; i < pts.length; i += 2) {
        final o = at(pts[i], pts[i + 1]);
        p.lineTo(o.dx, o.dy);
      }
      if (close) p.close();
      return p;
    }

    canvas.drawRect(Offset.zero & size, Paint()..color = colors.sea);
    final landPaint = Paint()..color = colors.land;
    for (final poly in map.land) {
      canvas.drawPath(path(poly, close: true), landPaint);
    }
    final lakePaint = Paint()..color = colors.sea;
    for (final poly in map.lakes) {
      canvas.drawPath(path(poly, close: true), lakePaint);
    }
    final riverPaint = Paint()
      ..color = colors.river
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final line in map.rivers) {
      canvas.drawPath(path(line), riverPaint);
    }
    final coastPaint = Paint()
      ..color = colors.coast
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final line in map.coast) {
      canvas.drawPath(path(line), coastPaint);
    }

    final taken = <Rect>[];
    final bounds = (Offset.zero & size).deflate(4);

    TextStyle styleFor(bool strong) => TextStyle(
      fontFamily: AppTypography.body().fontFamily,
      fontSize: strong ? 13 : 11,
      fontWeight: strong ? FontWeight.w800 : FontWeight.w700,
      color: strong ? colors.label : colors.faint,
    );

    // Onde o rótulo cai: à direita do ponto, ou à esquerda na borda.
    (TextPainter, Offset) place(String text, Offset o, bool strong) {
      final tp = TextPainter(
        text: TextSpan(text: text, style: styleFor(strong)),
        textDirection: TextDirection.ltr,
      )..layout();
      var pos = Offset(o.dx + 8, o.dy - tp.height / 2);
      if (pos.dx + tp.width > bounds.right) {
        pos = Offset(o.dx - 8 - tp.width, pos.dy);
      }
      return (tp, pos);
    }

    void paintLabel(String text, TextPainter tp, Offset pos, bool strong) {
      final halo = TextPainter(
        text: TextSpan(
          text: text,
          style: styleFor(strong).copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3
              ..color = colors.halo,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      halo.paint(canvas, pos);
      tp.paint(canvas, pos);
    }

    // Foco primeiro: reserva ponto e rótulo, os vizinhos desviam deles.
    final focusLabels = <(String, TextPainter, Offset)>[];
    for (final e in focus) {
      final o = at(e.lon!, e.lat!);
      final name = e.displayName(lang);
      final (tp, pos) = place(name, o, true);
      taken
        ..add(Rect.fromCircle(center: o, radius: 10))
        ..add((pos & tp.size).inflate(3));
      focusLabels.add((name, tp, pos));
    }

    // Referências ao redor: os mais citados que caem na vista.
    final focusIds = {for (final e in focus) e.id};
    var shown = 0;
    for (final e in nearby) {
      if (shown >= 7) break;
      if (focusIds.contains(e.id)) continue;
      final o = at(e.lon!, e.lat!);
      if (!bounds.contains(o)) continue;
      final dot = Rect.fromCircle(center: o, radius: 3);
      if (taken.any(dot.overlaps)) continue;
      final name = e.displayName(lang);
      final (tp, pos) = place(name, o, false);
      final rect = pos & tp.size;
      if (taken.any(rect.overlaps) || !bounds.contains(rect.bottomRight)) {
        continue;
      }
      taken
        ..add(dot)
        ..add(rect.inflate(2));
      canvas.drawCircle(o, 2.6, Paint()..color = colors.faint);
      paintLabel(name, tp, pos, false);
      shown++;
    }

    for (final e in focus) {
      final o = at(e.lon!, e.lat!);
      canvas.drawCircle(
        o,
        9,
        Paint()..color = colors.focus.withValues(alpha: 0.25),
      );
      canvas.drawCircle(o, 5, Paint()..color = colors.focus);
      canvas.drawCircle(
        o,
        5,
        Paint()
          ..color = colors.halo
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    for (final (name, tp, pos) in focusLabels) {
      paintLabel(name, tp, pos, true);
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) =>
      old.map != map || old.focus != focus || old.colors.sea != colors.sea;
}
