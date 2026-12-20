import 'package:flutter/material.dart';

import 'package:tiaw_jung/src/features/explore/data/province_shapes.dart';
import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';
import 'package:tiaw_jung/src/theme/app_colors.dart';

/// Thailand drawn province by province, flat-colored by region.
///
/// With no [region] the whole country shows and every province wears its
/// region's color, so a tap anywhere reads as "pick this region". Once a
/// [region] is set the camera glides in to it, the rest of the country fades
/// back to a grey ground, the region's provinces get name labels, and pinch
/// zoom is enabled for the small provinces around Bangkok.
class ThailandMap extends StatefulWidget {
  const ThailandMap({
    super.key,
    required this.shapes,
    required this.region,
    this.highlight,
    required this.selected,
    required this.inTrip,
    required this.onTapProvince,
  });

  final ProvinceShapes shapes;
  final ThaiRegion? region;

  /// With no [region]: the region to pick out in full color while the rest
  /// of the country stays pale (the region step's current choice).
  final ThaiRegion? highlight;
  final ThaiProvince? selected;

  /// English names of provinces already on the trip — marked with a pin.
  final Set<String> inTrip;
  final ValueChanged<ThaiProvince> onTapProvince;

  @override
  State<ThailandMap> createState() => _ThailandMapState();
}

class _ThailandMapState extends State<ThailandMap> with SingleTickerProviderStateMixin {
  late final AnimationController _camera = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  final _zoom = TransformationController();
  late Rect _from;
  late Rect _to;

  @override
  void initState() {
    super.initState();
    _from = _to = _viewFor(widget.region);
    _camera.value = 1;
  }

  @override
  void didUpdateWidget(ThailandMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.region != widget.region) {
      _from = _currentView;
      _to = _viewFor(widget.region);
      _zoom.value = Matrix4.identity();
      if (MediaQuery.disableAnimationsOf(context)) {
        _camera.value = 1;
      } else {
        _camera.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _camera.dispose();
    _zoom.dispose();
    super.dispose();
  }

  Rect get _currentView => Rect.lerp(_from, _to, Curves.easeInOutCubic.transform(_camera.value))!;

  Rect _viewFor(ThaiRegion? region) {
    Rect? bounds;
    for (final province in thaiProvinces) {
      if (region != null && province.region != region) continue;
      final shape = widget.shapes.byName[province.nameEn];
      if (shape == null) continue;
      bounds = bounds == null ? shape.bounds : bounds.expandToInclude(shape.bounds);
    }
    bounds ??= Rect.zero;
    return bounds.inflate(bounds.longestSide * (region == null ? 0.03 : 0.08));
  }

  void _handleTap(Offset local, Size size) {
    final view = _currentView;
    final fit = _Fit(view, size);
    final point = fit.toMap(local);
    // Prefer the active region's provinces, so a tap right on a border
    // never jumps you out of the region you're browsing.
    ThaiProvince? hit;
    for (final province in thaiProvinces) {
      final shape = widget.shapes.byName[province.nameEn];
      if (shape == null || !shape.bounds.contains(point) || !shape.path.contains(point)) continue;
      hit = province;
      if (widget.region == null || province.region == widget.region) break;
    }
    if (hit != null) widget.onTapProvince(hit);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final map = AnimatedBuilder(
          animation: _camera,
          builder: (context, _) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => _handleTap(details.localPosition, size),
            child: CustomPaint(
              size: size,
              painter: _ThailandPainter(
                shapes: widget.shapes,
                view: _currentView,
                region: widget.region,
                highlight: widget.highlight,
                selected: widget.selected,
                inTrip: widget.inTrip,
                colors: colors,
                showLabels: widget.region != null && _camera.value == 1,
                textStyle: DefaultTextStyle.of(context).style,
                nameOf: (p) => p.localName(context),
              ),
            ),
          ),
        );
        return ClipRect(
          child: InteractiveViewer(
            transformationController: _zoom,
            panEnabled: widget.region != null,
            scaleEnabled: widget.region != null,
            minScale: 1,
            maxScale: 6,
            child: map,
          ),
        );
      },
    );
  }
}

/// Uniform scale-to-fit from map units into the widget's box, centered.
class _Fit {
  _Fit(Rect view, Size size)
    : scale = (size.width / view.width) < (size.height / view.height)
          ? size.width / view.width
          : size.height / view.height,
      origin = view.center {
    center = size.center(Offset.zero);
  }

  final double scale;
  final Offset origin;
  late final Offset center;

  Offset toScreen(Offset p) => (p - origin) * scale + center;
  Offset toMap(Offset s) => (s - center) / scale + origin;
}

class _ThailandPainter extends CustomPainter {
  _ThailandPainter({
    required this.shapes,
    required this.view,
    required this.region,
    required this.highlight,
    required this.selected,
    required this.inTrip,
    required this.colors,
    required this.showLabels,
    required this.textStyle,
    required this.nameOf,
  });

  final ProvinceShapes shapes;
  final Rect view;
  final ThaiRegion? region;
  final ThaiRegion? highlight;
  final ThaiProvince? selected;
  final Set<String> inTrip;
  final AppColors colors;
  final bool showLabels;
  final TextStyle textStyle;
  final String Function(ThaiProvince) nameOf;

  @override
  void paint(Canvas canvas, Size size) {
    final fit = _Fit(view, size);
    canvas.save();
    canvas.translate(fit.center.dx, fit.center.dy);
    canvas.scale(fit.scale);
    canvas.translate(-fit.origin.dx, -fit.origin.dy);

    final fill = Paint()..style = PaintingStyle.fill;
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..color = colors.surface
      ..strokeWidth = 1.1 / fit.scale;

    // Soft offset shadow under the whole country, mid-century print style.
    final shadow = Paint()..color = colors.border;
    canvas.save();
    canvas.translate(0.05, 0.07);
    for (final shape in shapes.byName.values) {
      canvas.drawPath(shape.path, shadow);
    }
    canvas.restore();

    for (final province in thaiProvinces) {
      final shape = shapes.byName[province.nameEn];
      if (shape == null) continue;
      final hue = province.region.color(colors);
      final Color color;
      if (region == null) {
        final dim = highlight != null && province.region != highlight;
        color = Color.alphaBlend(hue.withValues(alpha: dim ? 0.3 : 0.85), colors.surface);
      } else if (province.region != region) {
        color = Color.alphaBlend(colors.inactive.withValues(alpha: 0.28), colors.surface);
      } else if (province == selected) {
        color = hue;
      } else {
        color = Color.alphaBlend(hue.withValues(alpha: 0.42), colors.surface);
      }
      canvas.drawPath(shape.path, fill..color = color);
      canvas.drawPath(shape.path, border);
    }

    final selectedShape = selected == null ? null : shapes.byName[selected!.nameEn];
    if (selectedShape != null) {
      canvas.drawPath(
        selectedShape.path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..color = colors.textPrimary
          ..strokeWidth = 2.2 / fit.scale,
      );
    }
    canvas.restore();

    _paintPins(canvas, fit);
    if (showLabels) _paintLabels(canvas, fit);
  }

  void _paintPins(Canvas canvas, _Fit fit) {
    final ring = Paint()..color = colors.surface;
    final dot = Paint()..color = colors.textPrimary;
    for (final province in thaiProvinces) {
      if (!inTrip.contains(province.nameEn)) continue;
      final shape = shapes.byName[province.nameEn];
      if (shape == null) continue;
      final p = fit.toScreen(shape.center);
      canvas.drawCircle(p, 5.5, ring);
      canvas.drawCircle(p, 3.5, dot..color = province.region.color(colors));
    }
  }

  /// Greedy label placement: the selected province first, then larger
  /// provinces, skipping any label that would overlap one already placed.
  void _paintLabels(Canvas canvas, _Fit fit) {
    final inRegion =
        [
          for (final p in thaiProvinces)
            if (p.region == region && shapes.byName[p.nameEn] != null) p,
        ]..sort((a, b) {
          if (a == selected) return -1;
          if (b == selected) return 1;
          final sa = shapes.byName[a.nameEn]!.bounds.size;
          final sb = shapes.byName[b.nameEn]!.bounds.size;
          return (sb.width * sb.height).compareTo(sa.width * sa.height);
        });
    final placed = <Rect>[];
    for (final province in inRegion) {
      final isSelected = province == selected;
      final painter = TextPainter(
        text: TextSpan(
          text: nameOf(province),
          style: textStyle.copyWith(
            fontSize: isSelected ? 13 : 10.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
            color: colors.textPrimary,
            shadows: [
              for (final o in const [Offset(1, 0), Offset(-1, 0), Offset(0, 1), Offset(0, -1)])
                Shadow(color: colors.surface, offset: o, blurRadius: 1.5),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      final anchor = fit.toScreen(shapes.byName[province.nameEn]!.center);
      final pinned = inTrip.contains(province.nameEn);
      final topLeft = anchor - Offset(painter.width / 2, pinned ? -7 : painter.height / 2);
      final rect = (topLeft & painter.size).inflate(2);
      if (!isSelected && placed.any(rect.overlaps)) continue;
      placed.add(rect);
      painter.paint(canvas, topLeft);
    }
  }

  @override
  bool shouldRepaint(_ThailandPainter old) =>
      old.view != view ||
      old.region != region ||
      old.highlight != highlight ||
      old.selected != selected ||
      old.inTrip != inTrip ||
      old.colors != colors ||
      old.showLabels != showLabels;
}
