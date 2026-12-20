import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:tiaw_jung/src/theme/app_colors.dart';

/// Hand-drawn-style scenery for Tiaw Jung's friendly, illustrated look.
///
/// Every color is derived from [AppColors] (shaded with [Color.lerp]), so
/// the drawings follow the light/dark theme like the rest of the app.
class _Ink {
  _Ink(this.c);

  final AppColors c;

  Color get hillBack => Color.lerp(c.olive, c.mustard, 0.45)!;
  Color get hill => c.olive;
  Color get hillFront => Color.lerp(c.olive, c.textPrimary, 0.25)!;
  Color get water => Color.lerp(c.primary, c.card, 0.45)!;
  Color get waterLine => Color.lerp(c.primary, c.card, 0.8)!;
  Color get cloud => Color.lerp(c.card, c.peach, 0.2)!;
  Color get wood => Color.lerp(c.clay, c.textPrimary, 0.3)!;
  Color get wall => Color.lerp(c.peach, c.card, 0.5)!;
}

/// The home screen's hero: sun, clouds, rolling hills, a golden chedi, a
/// red-roofed house, a palm and a longtail boat on the river.
class ThaiScenePainter extends CustomPainter {
  ThaiScenePainter(this.colors);

  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = _Ink(colors);
    final w = size.width, h = size.height;
    final p = Paint();
    canvas.drawRect(Offset.zero & size, p..color = colors.peach);
    canvas.drawCircle(Offset(w * 0.77, h * 0.30), h * 0.12, p..color = colors.sun);
    _cloud(canvas, Offset(w * 0.12, h * 0.22), w * 0.16, ink.cloud);
    _cloud(canvas, Offset(w * 0.56, h * 0.12), w * 0.13, ink.cloud);

    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.62)
        ..quadraticBezierTo(w * 0.15, h * 0.40, w * 0.31, h * 0.50)
        ..quadraticBezierTo(w * 0.45, h * 0.58, w * 0.6, h * 0.42)
        ..quadraticBezierTo(w * 0.8, h * 0.30, w, h * 0.50)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      p..color = ink.hillBack,
    );
    _chedi(
      canvas,
      Offset(w * 0.66, h * 0.62),
      h * 0.30,
      colors.mustard,
      Color.lerp(colors.mustard, colors.textPrimary, 0.2)!,
    );
    _house(canvas, Offset(w * 0.83, h * 0.66), h * 0.18, colors.terracotta, ink.wall, ink.wood);
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.72)
        ..quadraticBezierTo(w * 0.22, h * 0.56, w * 0.45, h * 0.66)
        ..quadraticBezierTo(w * 0.7, h * 0.74, w, h * 0.62)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      p..color = ink.hill,
    );
    _palm(canvas, Offset(w * 0.46, h * 0.80), h * 0.30, ink.wood, ink.hillFront);
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.82)
        ..quadraticBezierTo(w * 0.5, h * 0.74, w, h * 0.80)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      p..color = ink.water,
    );
    final wave = Paint()
      ..color = ink.waterLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (final o in [Offset(w * 0.08, h * 0.9), Offset(w * 0.62, h * 0.93), Offset(w * 0.36, h * 0.96)]) {
      canvas.drawPath(
        Path()
          ..moveTo(o.dx, o.dy)
          ..relativeQuadraticBezierTo(5, -4, 10, 0)
          ..relativeQuadraticBezierTo(5, 4, 10, 0),
        wave,
      );
    }
    _boat(canvas, Offset(w * 0.2, h * 0.86), w * 0.2, ink.wood, ink.wall, colors.terracotta);
  }

  @override
  bool shouldRepaint(ThaiScenePainter old) => old.colors != colors;
}

/// The small landmark drawn on place cards and journey stops.
enum LandmarkKind { chedi, whiteTemple, mountain, roof, city, river, lotus, beach, karst, ruins }

/// A little scene strip: sky [tint], a hill line and one [kind] landmark in
/// [color]. Sized by its parent.
class LandmarkArt extends StatelessWidget {
  const LandmarkArt({super.key, required this.kind, required this.color, required this.tint});

  final LandmarkKind kind;
  final Color color;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LandmarkPainter(kind, color, tint, AppColors.of(context)),
      child: const SizedBox.expand(),
    );
  }
}

class _LandmarkPainter extends CustomPainter {
  _LandmarkPainter(this.kind, this.color, this.tint, this.colors);

  final LandmarkKind kind;
  final Color color;
  final Color tint;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = _Ink(colors);
    final w = size.width, h = size.height;
    final p = Paint();
    canvas.drawRect(Offset.zero & size, p..color = tint);
    final ground = Path()
      ..moveTo(0, h * 0.78)
      ..quadraticBezierTo(w * 0.25, h * 0.6, w * 0.5, h * 0.7)
      ..quadraticBezierTo(w * 0.75, h * 0.8, w, h * 0.68)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final isWater =
        kind == LandmarkKind.beach ||
        kind == LandmarkKind.karst ||
        kind == LandmarkKind.lotus ||
        kind == LandmarkKind.river;
    canvas.drawPath(ground, p..color = isWater ? ink.water : Color.lerp(ink.hillBack, tint, 0.25)!);
    final base = Offset(w * 0.5, h * 0.74);
    final s = h * 0.62;
    final shade = Color.lerp(color, colors.textPrimary, 0.22)!;
    switch (kind) {
      case LandmarkKind.chedi:
        _chedi(canvas, base, s, color, shade);
      case LandmarkKind.whiteTemple:
        _chedi(canvas, base, s, colors.card, Color.lerp(colors.card, colors.primary, 0.25)!);
      case LandmarkKind.mountain:
        canvas.drawPath(
          Path()
            ..moveTo(base.dx - s * 0.9, base.dy)
            ..lineTo(base.dx - s * 0.2, base.dy - s * 0.9)
            ..lineTo(base.dx + s * 0.2, base.dy - s * 0.45)
            ..lineTo(base.dx + s * 0.45, base.dy - s * 0.7)
            ..lineTo(base.dx + s * 0.95, base.dy)
            ..close(),
          p..color = color,
        );
        canvas.drawPath(
          Path()
            ..moveTo(base.dx - s * 0.2, base.dy - s * 0.9)
            ..lineTo(base.dx - s * 0.05, base.dy - s * 0.66)
            ..lineTo(base.dx - s * 0.35, base.dy - s * 0.66)
            ..close(),
          p..color = colors.card,
        );
      case LandmarkKind.roof:
        _house(canvas, base, s * 0.75, color, ink.wall, ink.wood);
      case LandmarkKind.city:
        for (final (dx, bw, bh, c) in [
          (-0.42, 0.24, 0.55, Color.lerp(color, colors.card, 0.3)!),
          (-0.14, 0.28, 0.85, color),
          (0.18, 0.24, 0.65, shade),
        ]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(base.dx + dx * s, base.dy - bh * s, bw * s, bh * s),
              const Radius.circular(2),
            ),
            p..color = c,
          );
        }
      case LandmarkKind.river:
        _boat(canvas, base.translate(-s * 0.55, -s * 0.05), s * 1.1, ink.wood, ink.wall, color);
      case LandmarkKind.lotus:
        for (final a in [-0.5, 0.0, 0.5]) {
          canvas.save();
          canvas.translate(base.dx, base.dy - s * 0.05);
          canvas.rotate(a);
          canvas.drawOval(
            Rect.fromCenter(center: Offset(0, -s * 0.32), width: s * 0.3, height: s * 0.64),
            p..color = a == 0 ? shade : color,
          );
          canvas.restore();
        }
      case LandmarkKind.beach:
        _palm(canvas, base.translate(0, -s * 0.02), s * 0.95, ink.wood, color);
      case LandmarkKind.karst:
        for (final (dx, kw, kh, c) in [(-0.5, 0.36, 0.75, shade), (-0.08, 0.42, 1.0, color), (0.36, 0.3, 0.6, shade)]) {
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTWH(base.dx + dx * s, base.dy - kh * s, kw * s, kh * s),
              topLeft: Radius.circular(kw * s / 2),
              topRight: Radius.circular(kw * s / 2),
            ),
            p..color = c,
          );
        }
      case LandmarkKind.ruins:
        for (final (dx, rw, rh) in [(-0.55, 0.22, 0.6), (-0.15, 0.3, 0.95), (0.3, 0.22, 0.7)]) {
          final r = Rect.fromLTWH(base.dx + dx * s, base.dy - rh * s, rw * s, rh * s);
          canvas.drawRRect(
            RRect.fromRectAndCorners(r, topLeft: Radius.circular(rw * s / 2), topRight: Radius.circular(rw * s / 2)),
            p..color = color,
          );
          canvas.drawRect(Rect.fromLTWH(r.left, r.top + r.height * 0.45, r.width, 2), p..color = shade);
        }
    }
  }

  @override
  bool shouldRepaint(_LandmarkPainter old) =>
      old.kind != kind || old.color != color || old.tint != tint || old.colors != colors;
}

/// The new-trip header drawing: a suitcase with travel stickers.
class SuitcasePainter extends CustomPainter {
  SuitcasePainter(this.colors);

  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.height / 92;
    canvas.save();
    canvas.translate((size.width - 120 * s) / 2, 0);
    canvas.scale(s);
    final p = Paint();
    canvas.drawOval(Rect.fromCenter(center: const Offset(60, 86), width: 88, height: 10), p..color = colors.border);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(44, 6, 32, 20), const Radius.circular(6)),
      Paint()
        ..color = colors.textPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(20, 20, 80, 62), const Radius.circular(12)),
      p..color = colors.primary,
    );
    canvas.drawRect(const Rect.fromLTWH(20, 40, 80, 6), p..color = colors.primaryDark);
    canvas.drawCircle(const Offset(40, 62), 9, p..color = colors.sun);
    canvas.save();
    canvas.translate(74, 62);
    canvas.rotate(-0.14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 24, height: 16), const Radius.circular(4)),
      p..color = colors.terracotta,
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(SuitcasePainter old) => old.colors != colors;
}

/// The winding road behind the trip journey: an S-curve through [points]
/// (stop centers, top to bottom), with a dashed center line.
class JourneyRoadPainter extends CustomPainter {
  JourneyRoadPainter({required this.points, required this.road, required this.line, required this.decor});

  final List<Offset> points;
  final Color road;
  final Color line;
  final Color decor;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    final dot = Paint()..color = decor;
    for (var i = 0; i < (size.height / 70).ceil(); i++) {
      final x = i.isEven ? 10.0 + rnd.nextDouble() * 18 : size.width - 12 - rnd.nextDouble() * 18;
      final y = 30 + i * 70 + rnd.nextDouble() * 20;
      canvas.drawCircle(Offset(x, y), 9 + rnd.nextDouble() * 5, dot);
      canvas.drawCircle(Offset(x + 10, y + 10), 6 + rnd.nextDouble() * 3, dot);
    }
    if (points.isEmpty) return;
    // The road enters from the top edge and leaves at the bottom, so even a
    // single stop sits on a visible road.
    final route = [Offset(size.width / 2, -20), ...points, Offset(size.width / 2, size.height + 20)];
    final path = Path()..moveTo(route.first.dx, route.first.dy);
    for (var i = 1; i < route.length; i++) {
      final a = route[i - 1], b = route[i];
      final midY = (a.dy + b.dy) / 2;
      path.cubicTo(a.dx, midY, b.dx, midY, b.dx, b.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = road
        ..style = PaintingStyle.stroke
        ..strokeWidth = 28
        ..strokeCap = StrokeCap.round,
    );
    final dash = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 20) {
        canvas.drawPath(metric.extractPath(d, d + 10), dash);
      }
    }
  }

  @override
  bool shouldRepaint(JourneyRoadPainter old) =>
      old.points.length != points.length ||
      old.road != road ||
      old.line != line ||
      old.decor != decor ||
      !_same(old.points, points);

  static bool _same(List<Offset> a, List<Offset> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

void _cloud(Canvas canvas, Offset at, double w, Color color) {
  final p = Paint()..color = color;
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(at.dx, at.dy, w, w * 0.22), Radius.circular(w * 0.11)), p);
  canvas.drawCircle(at.translate(w * 0.35, 0), w * 0.18, p);
  canvas.drawCircle(at.translate(w * 0.62, w * 0.02), w * 0.13, p);
}

/// A bell-shaped chedi standing on [base] (its bottom-center), [h] tall.
void _chedi(Canvas canvas, Offset base, double h, Color color, Color shade) {
  final p = Paint();
  final u = h / 40;
  canvas.drawRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(base.dx - 17 * u, base.dy - 6 * u, 34 * u, 6 * u), Radius.circular(u)),
    p..color = shade,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(base.dx - 13 * u, base.dy - 11 * u, 26 * u, 5 * u), Radius.circular(u)),
    p..color = color,
  );
  canvas.drawPath(
    Path()
      ..moveTo(base.dx - 10 * u, base.dy - 11 * u)
      ..cubicTo(base.dx - 10 * u, base.dy - 22 * u, base.dx - 5 * u, base.dy - 26 * u, base.dx, base.dy - 26 * u)
      ..cubicTo(
        base.dx + 5 * u,
        base.dy - 26 * u,
        base.dx + 10 * u,
        base.dy - 22 * u,
        base.dx + 10 * u,
        base.dy - 11 * u,
      )
      ..close(),
    p..color = color,
  );
  canvas.drawPath(
    Path()
      ..moveTo(base.dx, base.dy - 40 * u)
      ..lineTo(base.dx + 3 * u, base.dy - 25 * u)
      ..lineTo(base.dx - 3 * u, base.dy - 25 * u)
      ..close(),
    p..color = color,
  );
}

/// A Thai house with a steep [roof]-colored roof, standing on [base].
void _house(Canvas canvas, Offset base, double h, Color roof, Color wall, Color door) {
  final p = Paint();
  final u = h / 30;
  canvas.drawRect(Rect.fromLTWH(base.dx - 12 * u, base.dy - 14 * u, 24 * u, 14 * u), p..color = wall);
  canvas.drawPath(
    Path()
      ..moveTo(base.dx - 17 * u, base.dy - 13 * u)
      ..lineTo(base.dx, base.dy - 30 * u)
      ..lineTo(base.dx + 17 * u, base.dy - 13 * u)
      ..close(),
    p..color = roof,
  );
  canvas.drawRect(Rect.fromLTWH(base.dx - 3 * u, base.dy - 9 * u, 6 * u, 9 * u), p..color = door);
}

void _palm(Canvas canvas, Offset base, double h, Color trunk, Color leaves) {
  final top = base.translate(h * 0.08, -h);
  canvas.drawPath(
    Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(base.dx + h * 0.02, base.dy - h * 0.6, top.dx, top.dy),
    Paint()
      ..color = trunk
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2, h * 0.07)
      ..strokeCap = StrokeCap.round,
  );
  final p = Paint()..color = leaves;
  for (final a in [-2.6, -1.9, -1.2, -0.5, 0.2]) {
    canvas.save();
    canvas.translate(top.dx, top.dy);
    canvas.rotate(a);
    canvas.drawOval(Rect.fromLTWH(0, -h * 0.07, h * 0.42, h * 0.14), p);
    canvas.restore();
  }
}

/// A longtail boat whose hull starts at [at] (left, waterline), [w] long.
void _boat(Canvas canvas, Offset at, double w, Color hull, Color canopy, Color stripe) {
  final p = Paint();
  final u = w / 70;
  canvas.drawPath(
    Path()
      ..moveTo(at.dx, at.dy)
      ..lineTo(at.dx + 70 * u, at.dy)
      ..lineTo(at.dx + 62 * u, at.dy + 9 * u)
      ..lineTo(at.dx + 6 * u, at.dy + 9 * u)
      ..close(),
    p..color = hull,
  );
  canvas.drawRect(Rect.fromLTWH(at.dx + 14 * u, at.dy - 12 * u, 30 * u, 12 * u), p..color = canopy);
  canvas.drawRect(Rect.fromLTWH(at.dx + 14 * u, at.dy - 14 * u, 30 * u, 3 * u), p..color = stripe);
}
