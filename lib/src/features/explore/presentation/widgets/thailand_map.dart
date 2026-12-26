import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:tiaw_jung/src/features/explore/data/province_shapes.dart';
import 'package:tiaw_jung/src/features/explore/domain/popular_places.dart';
import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';
import 'package:tiaw_jung/src/theme/app_colors.dart';

/// Thailand as a little 3D diorama, province by province, colored by region.
///
/// The country is a thick slab (earth side walls, a soft shadow on the sea)
/// tilted back in perspective, scattered with tiny trees, palms and peaks by
/// region; the selected province lifts out of the slab. Pins, props and
/// names are drawn upright on top of the tilted surface, so they stand up
/// like models rather than lying flat. Taps go through the tilt to the
/// province underneath.
///
/// With no [region] the whole country shows and every province wears its
/// region's color, so a tap anywhere reads as "pick this region". Once a
/// [region] is set the camera glides in to it, the rest of the country fades
/// back to a grey ground, the region's provinces get name labels, and pinch
/// zoom is enabled for the small provinces around Bangkok.
///
/// Each province's [PopularPlace] wears a little illustrated pin: full size
/// for the active [region], small for the [highlight]ed one on the country
/// view. Pins keep their screen size while pinch-zooming, and tapping one
/// picks its province like a tap on the province itself.
class ThailandMap extends StatefulWidget {
  const ThailandMap({
    super.key,
    required this.shapes,
    required this.region,
    this.highlight,
    required this.selected,
    required this.inTrip,
    required this.onTapProvince,
    this.showSpots = true,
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

  /// Whether to draw the popular-place pins.
  final bool showSpots;

  /// Marks the tilted surface's [Transform], so tests can follow a map
  /// point through the perspective to the screen.
  static const tiltKey = ValueKey('tiaw-jung-map-tilt');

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
    _fromRegion = widget.region;
    _camera.value = 1;
  }

  @override
  void didUpdateWidget(ThailandMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.region != widget.region) {
      _from = _currentView;
      _fromRegion = oldWidget.region;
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

  /// The whole country leans back more (a diorama on a table); a region
  /// leans less, so its provinces stay big enough to tap.
  static const _countryTilt = 0.56;
  static const _regionTilt = 0.4;

  double get _currentTilt {
    final from = _fromRegion == null ? _countryTilt : _regionTilt;
    final to = widget.region == null ? _countryTilt : _regionTilt;
    return from + (to - from) * Curves.easeInOutCubic.transform(_camera.value);
  }

  ThaiRegion? _fromRegion;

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
    final textStyle = DefaultTextStyle.of(context).style;
    // Read the language here, in build: the label painter runs later, at
    // paint time, when looking anything up through a context is not allowed.
    final thai = Localizations.localeOf(context).languageCode == 'th';
    final spotRegion = widget.showSpots ? widget.region ?? widget.highlight : null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final map = AnimatedBuilder(
          animation: Listenable.merge([_camera, _zoom]),
          builder: (context, _) {
            final view = _currentView;
            final projection = _Projection(_Fit(view, size), view, size, tilt: _currentTilt);
            final zoom = _zoom.value.getMaxScaleOnAxis();
            final settled = _camera.value == 1;
            return Stack(
              children: [
                Transform(
                  key: ThailandMap.tiltKey,
                  transform: projection.matrix,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) => _handleTap(details.localPosition, size),
                    child: CustomPaint(
                      size: size,
                      painter: _SurfacePainter(
                        shapes: widget.shapes,
                        view: view,
                        region: widget.region,
                        highlight: widget.highlight,
                        selected: widget.selected,
                        colors: colors,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _UprightPainter(
                        shapes: widget.shapes,
                        projection: projection,
                        region: widget.region,
                        selected: widget.selected,
                        inTrip: widget.inTrip,
                        colors: colors,
                        spotRegion: spotRegion,
                        showLabels: widget.region != null && settled,
                        zoom: zoom,
                        textStyle: textStyle,
                        nameOf: (p) => thai ? p.nameTh : p.nameEn,
                      ),
                    ),
                  ),
                ),
                if (spotRegion != null)
                  Positioned.fill(
                    child: _SpotLayer(
                      toScreen: projection.toScreen,
                      region: spotRegion,
                      selected: widget.selected,
                      pinHeight: widget.region == null ? 22 : _pinHeight,
                      zoom: zoom,
                      onTap: widget.onTapProvince,
                    ),
                  ),
              ],
            );
          },
        );
        return ClipRect(
          child: InteractiveViewer(
            transformationController: _zoom,
            panEnabled: widget.region != null,
            scaleEnabled: widget.region != null,
            minScale: 1,
            maxScale: 6,
            child: SizedBox.fromSize(size: size, child: map),
          ),
        );
      },
    );
  }
}

/// A pin's height on the zoomed-in region map, and how much the selected
/// province's pin grows.
const _pinHeight = 36.0;
const _pinGrow = 1.3;

/// The popular-place pins of one region, each standing with its tip on the
/// place. Southern pins draw over northern ones (they sit lower on screen),
/// and the selected province's pin draws last, larger, with its name.
class _SpotLayer extends StatelessWidget {
  const _SpotLayer({
    required this.toScreen,
    required this.region,
    required this.selected,
    required this.pinHeight,
    required this.zoom,
    required this.onTap,
  });

  final Offset Function(Offset mapPoint) toScreen;
  final ThaiRegion region;
  final ThaiProvince? selected;
  final double pinHeight;

  /// The pinch-zoom scale, undone on each pin so it keeps its size.
  final double zoom;
  final ValueChanged<ThaiProvince> onTap;

  @override
  Widget build(BuildContext context) {
    final spots =
        [
          for (final province in thaiProvinces)
            if (province.region == region)
              if (popularPlaces[province.nameEn] case final place?) (province, place),
        ]..sort((a, b) {
          if (a.$1 == selected) return 1;
          if (b.$1 == selected) return -1;
          return b.$2.latitude.compareTo(a.$2.latitude);
        });
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final (province, place) in spots)
          _positioned(
            toScreen(ProvinceShapes.project(place.longitude, place.latitude)),
            _SpotPin(place: place, height: pinHeight, selected: province == selected, onTap: () => onTap(province)),
          ),
      ],
    );
  }

  /// Stands [child] with its bottom-center on [tip].
  Widget _positioned(Offset tip, Widget child) => Positioned(
    left: tip.dx,
    top: tip.dy,
    child: FractionalTranslation(
      translation: const Offset(-0.5, -1),
      child: Transform.scale(scale: 1 / zoom, alignment: Alignment.bottomCenter, child: child),
    ),
  );
}

class _SpotPin extends StatelessWidget {
  const _SpotPin({required this.place, required this.height, required this.selected, required this.onTap});

  final PopularPlace place;
  final double height;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final h = selected ? height * _pinGrow : height;
    final name = place.name.of(context);
    return Semantics(
      button: true,
      label: name,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected)
              Container(
                constraints: const BoxConstraints(maxWidth: 150),
                margin: const EdgeInsets.only(bottom: 2),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.textPrimary,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: colors.textPrimary.withValues(alpha: 0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: colors.surface),
                ),
              ),
            SvgPicture.asset(place.kind.asset, height: h, width: h * 40 / 48),
          ],
        ),
      ),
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

/// The tilt: the flat map (as [_Fit] lays it out) leaned back in
/// perspective, then scaled and centred so the leaned shape fills the box.
class _Projection {
  _Projection(this.fit, Rect view, Size size, {required double tilt}) : matrix = _matrixFor(fit, view, size, tilt);

  /// How strong the perspective is (how much nearer things grow).
  static const _perspective = 0.0012;

  final _Fit fit;
  final Matrix4 matrix;

  /// [tilt] is how far the map leans back, in radians.
  static Matrix4 _matrixFor(_Fit fit, Rect view, Size size, double tilt) {
    final c = size.center(Offset.zero);
    final lean = Matrix4.translationValues(c.dx, c.dy, 0)
      ..multiply(Matrix4.identity()..setEntry(3, 2, _perspective))
      ..multiply(Matrix4.rotationX(-tilt))
      ..multiply(Matrix4.translationValues(-c.dx, -c.dy, 0));
    final corners = [
      for (final p in [view.topLeft, view.topRight, view.bottomLeft, view.bottomRight])
        MatrixUtils.transformPoint(lean, fit.toScreen(p)),
    ];
    var box = Rect.fromPoints(corners[0], corners[3]);
    for (final p in corners) {
      box = box.expandToInclude(Rect.fromCenter(center: p, width: 0, height: 0));
    }
    if (box.width <= 0 || box.height <= 0) return lean;
    final s =
        0.98 *
        ((size.width / box.width) < (size.height / box.height) ? size.width / box.width : size.height / box.height);
    return Matrix4.translationValues(c.dx, c.dy, 0)
      ..multiply(Matrix4.diagonal3Values(s, s, 1))
      ..multiply(Matrix4.translationValues(-box.center.dx, -box.center.dy, 0))
      ..multiply(lean);
  }

  /// A point on the flat map (map units) to where it shows on screen.
  Offset toScreen(Offset mapPoint) => MatrixUtils.transformPoint(matrix, fit.toScreen(mapPoint));

  /// How big a thing standing at [mapPoint] looks next to one standing in
  /// the middle of the view: below 1 toward the back, above 1 in front.
  double depthAt(Offset mapPoint) => _magnification(mapPoint) / _middle;

  late final double _middle = _magnification(fit.origin);

  double _magnification(Offset mapPoint) {
    final p = fit.toScreen(mapPoint);
    return (MatrixUtils.transformPoint(matrix, p + const Offset(10, 0)) - MatrixUtils.transformPoint(matrix, p))
            .distance /
        10;
  }
}

/// Everything that lies on the slab: its earth sides and shadow, the
/// provinces' colors, and the selected province raised out of it. Painted
/// flat; the [Transform] around it does the tilting.
class _SurfacePainter extends CustomPainter {
  _SurfacePainter({
    required this.shapes,
    required this.view,
    required this.region,
    required this.highlight,
    required this.selected,
    required this.colors,
  });

  final ProvinceShapes shapes;
  final Rect view;
  final ThaiRegion? region;
  final ThaiRegion? highlight;
  final ThaiProvince? selected;
  final AppColors colors;

  /// The slab's thickness and the selected province's lift, in pixels.
  static const _depth = 16.0;
  static const _lift = 9.0;

  static final _outlines = Expando<Path>();

  /// All provinces as one path, built once per set of shapes.
  Path get _country => _outlines[shapes] ??= () {
    final path = Path();
    for (final shape in shapes.byName.values) {
      path.addPath(shape.path, Offset.zero);
    }
    return path;
  }();

  Color _topColor(ThaiProvince province) {
    final hue = province.region.color(colors);
    if (region == null) {
      final dim = highlight != null && province.region != highlight;
      return Color.alphaBlend(hue.withValues(alpha: dim ? 0.38 : 0.88), colors.surface);
    }
    if (province.region != region) return Color.alphaBlend(colors.inactive.withValues(alpha: 0.32), colors.surface);
    if (province == selected) return hue;
    return Color.alphaBlend(hue.withValues(alpha: 0.5), colors.surface);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final fit = _Fit(view, size);
    canvas.save();
    canvas.translate(fit.center.dx, fit.center.dy);
    canvas.scale(fit.scale);
    canvas.translate(-fit.origin.dx, -fit.origin.dy);
    final unit = 1 / fit.scale; // one screen pixel, in map units
    final country = _country;

    // A soft shadow on the sea, then the earth sides, darkest at the bottom.
    canvas.drawPath(
      country.shift(Offset(0, (_depth + 8) * unit)),
      Paint()
        ..color = colors.textPrimary.withValues(alpha: 0.22)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 7 * unit),
    );
    final earth = Color.lerp(colors.clay, colors.textPrimary, 0.25)!;
    final earthLight = Color.lerp(colors.clay, colors.peach, 0.35)!;
    const layers = 8;
    for (var i = layers; i >= 1; i--) {
      final t = i / layers;
      canvas.drawPath(country.shift(Offset(0, _depth * t * unit)), Paint()..color = Color.lerp(earthLight, earth, t)!);
    }
    // A thin grass lip along the top edge.
    canvas.drawPath(country.shift(Offset(0, 2 * unit)), Paint()..color = Color.lerp(colors.olive, earth, 0.35)!);

    final fill = Paint();
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..color = colors.surface.withValues(alpha: 0.85)
      ..strokeWidth = 1.1 * unit;
    for (final province in thaiProvinces) {
      if (province == selected) continue;
      final shape = shapes.byName[province.nameEn];
      if (shape == null) continue;
      canvas.drawPath(shape.path, fill..color = _topColor(province));
      canvas.drawPath(shape.path, border);
    }

    // The selected province rises out of the slab on its own little block.
    final picked = selected == null ? null : shapes.byName[selected!.nameEn];
    if (picked != null) {
      final up = Offset(0, -_lift * unit);
      canvas.drawPath(
        picked.path.shift(Offset(0, 4 * unit)),
        Paint()
          ..color = colors.textPrimary.withValues(alpha: 0.3)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * unit),
      );
      final hue = selected!.region.color(colors);
      final side = Color.lerp(hue, colors.textPrimary, 0.35)!;
      for (var i = 0; i <= 6; i++) {
        canvas.drawPath(picked.path.shift(up * (i / 6)), fill..color = side);
      }
      final top = picked.path.shift(up);
      canvas.drawPath(top, fill..color = _topColor(selected!));
      canvas.drawPath(
        top,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..color = colors.textPrimary
          ..strokeWidth = 1.8 * unit,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SurfacePainter old) =>
      old.view != view ||
      old.region != region ||
      old.highlight != highlight ||
      old.selected != selected ||
      old.colors != colors;
}

enum _PropKind { pine, tree, palm, peak, snowPeak }

final _provinceByName = {for (final p in thaiProvinces) p.nameEn: p};

/// The little models scattered over the slab, a few per province, placed
/// once (seeded by province name, so they never jump about).
class _Props {
  static final _cache = Expando<Map<String, List<(Offset, _PropKind)>>>();

  static Map<String, List<(Offset, _PropKind)>> of(ProvinceShapes shapes) => _cache[shapes] ??= {
    for (final province in thaiProvinces)
      if (shapes.byName[province.nameEn] case final shape?) province.nameEn: _scatter(province, shape),
  };

  static List<(Offset, _PropKind)> _scatter(ThaiProvince province, ProvinceShape shape) {
    final random = math.Random(province.nameEn.codeUnits.fold<int>(7, (h, c) => h * 31 + c) & 0x7fffffff);
    final b = shape.bounds;
    final count = (b.width * b.height / 0.18).round().clamp(1, 6);
    final kinds = switch (province.region) {
      ThaiRegion.north => const [_PropKind.pine, _PropKind.pine, _PropKind.snowPeak, _PropKind.peak, _PropKind.tree],
      ThaiRegion.northeast => const [_PropKind.tree, _PropKind.tree, _PropKind.palm],
      ThaiRegion.central => const [_PropKind.tree, _PropKind.tree, _PropKind.palm],
      ThaiRegion.east => const [_PropKind.tree, _PropKind.palm, _PropKind.peak],
      ThaiRegion.west => const [_PropKind.peak, _PropKind.tree, _PropKind.pine],
      ThaiRegion.south => const [_PropKind.palm, _PropKind.palm, _PropKind.peak, _PropKind.tree],
    };
    final out = <(Offset, _PropKind)>[];
    for (var tries = 0; out.length < count && tries < 60; tries++) {
      final p = Offset(b.left + random.nextDouble() * b.width, b.top + random.nextDouble() * b.height);
      if (!shape.path.contains(p)) continue;
      // Keep a little room between neighbours.
      if (out.any((o) => (o.$1 - p).distance < b.shortestSide * 0.22)) continue;
      out.add((p, kinds[random.nextInt(kinds.length)]));
    }
    return out;
  }
}

/// What stands on the slab: props, trip markers and province names, all
/// upright at their projected spots, nearest (lowest on screen) drawn last.
class _UprightPainter extends CustomPainter {
  _UprightPainter({
    required this.shapes,
    required this.projection,
    required this.region,
    required this.selected,
    required this.inTrip,
    required this.colors,
    required this.spotRegion,
    required this.showLabels,
    required this.zoom,
    required this.textStyle,
    required this.nameOf,
  });

  final ProvinceShapes shapes;
  final _Projection projection;
  final ThaiRegion? region;
  final ThaiProvince? selected;
  final Set<String> inTrip;
  final AppColors colors;

  /// The region whose popular-place pins are up (props keep clear of them).
  final ThaiRegion? spotRegion;
  final bool showLabels;

  /// The pinch-zoom scale; props and names undo it to keep their size.
  final double zoom;
  final TextStyle textStyle;
  final String Function(ThaiProvince) nameOf;

  @override
  void paint(Canvas canvas, Size size) {
    final pinTips = <Offset>[
      if (spotRegion != null)
        for (final province in thaiProvinces)
          if (province.region == spotRegion)
            if (popularPlaces[province.nameEn] case final spot?)
              projection.toScreen(ProvinceShapes.project(spot.longitude, spot.latitude)),
    ];
    final props = <(Offset, double, _PropKind)>[];
    final base = (region == null ? 9.0 : 15.0) / zoom;
    _Props.of(shapes).forEach((name, list) {
      final province = _provinceByName[name]!;
      if (region != null && province.region != region) return;
      for (final (point, kind) in list) {
        final at = projection.toScreen(point);
        if (pinTips.any((t) => (t - at).distance < 16 / zoom)) continue;
        props.add((at, base * projection.depthAt(point), kind));
      }
    });
    props.sort((a, b) => a.$1.dy.compareTo(b.$1.dy));
    for (final (at, h, kind) in props) {
      _paintProp(canvas, at, h, kind);
    }
    _paintTripMarkers(canvas);
    if (showLabels) _paintLabels(canvas, pinTips);
  }

  void _paintProp(Canvas canvas, Offset at, double h, _PropKind kind) {
    final p = Paint();
    canvas.drawOval(
      Rect.fromCenter(center: at, width: h * 0.9, height: h * 0.28),
      p..color = colors.textPrimary.withValues(alpha: 0.18),
    );
    final leaf = Color.lerp(colors.olive, colors.teal, 0.25)!;
    final leafDark = Color.lerp(leaf, colors.textPrimary, 0.35)!;
    final leafLight = Color.lerp(leaf, colors.sun, 0.3)!;
    final trunk = Color.lerp(colors.clay, colors.textPrimary, 0.3)!;
    switch (kind) {
      case _PropKind.pine:
        canvas.drawRect(Rect.fromLTWH(at.dx - h * 0.06, at.dy - h * 0.25, h * 0.12, h * 0.25), p..color = trunk);
        for (final (top, w) in [(0.0, 0.62), (0.28, 0.48)]) {
          final y0 = at.dy - h * 0.2 - h * top;
          final apex = Offset(at.dx, y0 - h * 0.55);
          canvas.drawPath(
            Path()
              ..moveTo(apex.dx, apex.dy)
              ..lineTo(at.dx - h * w / 2, y0)
              ..lineTo(at.dx, y0)
              ..close(),
            p..color = leafLight,
          );
          canvas.drawPath(
            Path()
              ..moveTo(apex.dx, apex.dy)
              ..lineTo(at.dx, y0)
              ..lineTo(at.dx + h * w / 2, y0)
              ..close(),
            p..color = leafDark,
          );
        }
      case _PropKind.tree:
        canvas.drawRect(Rect.fromLTWH(at.dx - h * 0.07, at.dy - h * 0.4, h * 0.14, h * 0.4), p..color = trunk);
        final c = Offset(at.dx, at.dy - h * 0.62);
        canvas.drawCircle(c, h * 0.34, p..color = leafDark);
        canvas.drawCircle(c - Offset(h * 0.07, h * 0.06), h * 0.27, p..color = leaf);
        canvas.drawCircle(c - Offset(h * 0.13, h * 0.13), h * 0.1, p..color = leafLight);
      case _PropKind.palm:
        canvas.drawPath(
          Path()
            ..moveTo(at.dx - h * 0.05, at.dy)
            ..quadraticBezierTo(at.dx - h * 0.02, at.dy - h * 0.5, at.dx + h * 0.12, at.dy - h * 0.85)
            ..lineTo(at.dx + h * 0.2, at.dy - h * 0.83)
            ..quadraticBezierTo(at.dx + h * 0.06, at.dy - h * 0.5, at.dx + h * 0.06, at.dy)
            ..close(),
          p..color = trunk,
        );
        final crown = Offset(at.dx + h * 0.16, at.dy - h * 0.86);
        for (final (dx, dy, color) in [
          (-0.42, 0.14, leafDark),
          (0.4, 0.16, leafDark),
          (-0.3, -0.12, leaf),
          (0.32, -0.08, leaf),
          (0.0, -0.22, leafLight),
        ]) {
          final tip = crown + Offset(h * dx, h * dy);
          canvas.drawPath(
            Path()
              ..moveTo(crown.dx, crown.dy)
              ..quadraticBezierTo((crown.dx + tip.dx) / 2, crown.dy - h * 0.16, tip.dx, tip.dy)
              ..quadraticBezierTo((crown.dx + tip.dx) / 2, crown.dy - h * 0.02, crown.dx, crown.dy),
            p..color = color,
          );
        }
      case _PropKind.peak:
      case _PropKind.snowPeak:
        final w = h * 1.2;
        final apex = Offset(at.dx + w * 0.05, at.dy - h * 0.95);
        final rock = kind == _PropKind.snowPeak ? Color.lerp(colors.olive, colors.textMuted, 0.5)! : colors.olive;
        canvas.drawPath(
          Path()
            ..moveTo(apex.dx, apex.dy)
            ..lineTo(at.dx - w / 2, at.dy)
            ..lineTo(at.dx + w * 0.08, at.dy)
            ..close(),
          p..color = Color.lerp(rock, colors.sun, 0.2)!,
        );
        canvas.drawPath(
          Path()
            ..moveTo(apex.dx, apex.dy)
            ..lineTo(at.dx + w * 0.08, at.dy)
            ..lineTo(at.dx + w / 2, at.dy)
            ..close(),
          p..color = Color.lerp(rock, colors.textPrimary, 0.35)!,
        );
        if (kind == _PropKind.snowPeak) {
          canvas.drawPath(
            Path()
              ..moveTo(apex.dx, apex.dy)
              ..lineTo(apex.dx - w * 0.17, apex.dy + h * 0.3)
              ..lineTo(apex.dx - w * 0.04, apex.dy + h * 0.24)
              ..lineTo(apex.dx + w * 0.05, apex.dy + h * 0.32)
              ..lineTo(apex.dx + w * 0.16, apex.dy + h * 0.28)
              ..close(),
            p..color = AppColors.light.card,
          );
        }
    }
  }

  void _paintTripMarkers(Canvas canvas) {
    for (final province in thaiProvinces) {
      if (!inTrip.contains(province.nameEn)) continue;
      final shape = shapes.byName[province.nameEn];
      if (shape == null) continue;
      final p = projection.toScreen(shape.center);
      final r = 1 / zoom;
      // A little flag on a pole: this province is on the trip.
      canvas.drawLine(
        p,
        p - Offset(0, 16 * r),
        Paint()
          ..color = colors.textPrimary
          ..strokeWidth = 1.6 * r,
      );
      canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy - 16 * r)
          ..lineTo(p.dx + 10 * r, p.dy - 12.5 * r)
          ..lineTo(p.dx, p.dy - 9 * r)
          ..close(),
        Paint()..color = colors.terracotta,
      );
      canvas.drawCircle(p, 2.2 * r, Paint()..color = colors.textPrimary);
    }
  }

  /// Greedy label placement: the selected province first, then larger
  /// provinces, skipping any label that would overlap one already placed.
  /// Pins win: a label that would sit under any pin is left out.
  void _paintLabels(Canvas canvas, List<Offset> pinTips) {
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
    final spotTips = <ThaiProvince, Offset>{};
    if (spotRegion != null) {
      for (final province in inRegion) {
        final spot = popularPlaces[province.nameEn];
        if (spot == null) continue;
        final point = ProvinceShapes.project(spot.longitude, spot.latitude);
        final tip = projection.toScreen(point);
        final isSelected = province == selected;
        final h = (isSelected ? _pinHeight * _pinGrow : _pinHeight) / zoom;
        placed.add(Rect.fromLTWH(tip.dx - h * 20 / 48, tip.dy - h, h * 40 / 48, h));
        if (isSelected) placed.add(Rect.fromLTWH(tip.dx - 75 / zoom, tip.dy - h - 26 / zoom, 150 / zoom, 26 / zoom));
        // A spot on land carries its province's name just under it; one
        // offshore leaves the name at the province's middle.
        if (shapes.byName[province.nameEn]!.path.contains(point)) spotTips[province] = tip;
      }
    }
    for (final province in inRegion) {
      final isSelected = province == selected;
      final painter = TextPainter(
        text: TextSpan(
          text: nameOf(province),
          style: textStyle.copyWith(
            fontSize: (isSelected ? 13 : 10.5) / zoom,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
            color: colors.textPrimary,
            shadows: [
              for (final o in const [Offset(1, 0), Offset(-1, 0), Offset(0, 1), Offset(0, -1)])
                Shadow(color: colors.surface, offset: o / zoom, blurRadius: 1.5 / zoom),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      final tip = spotTips[province];
      final anchor = tip ?? projection.toScreen(shapes.byName[province.nameEn]!.center);
      final pinned = inTrip.contains(province.nameEn);
      final topLeft = tip != null
          ? tip - Offset(painter.width / 2, -3 / zoom)
          : anchor - Offset(painter.width / 2, pinned ? -4 / zoom : painter.height / 2);
      final rect = (topLeft & painter.size).inflate(2 / zoom);
      if (!isSelected && placed.any(rect.overlaps)) continue;
      placed.add(rect);
      painter.paint(canvas, topLeft);
    }
  }

  @override
  bool shouldRepaint(_UprightPainter old) =>
      old.projection.matrix != projection.matrix ||
      old.region != region ||
      old.selected != selected ||
      old.inTrip != inTrip ||
      old.colors != colors ||
      old.spotRegion != spotRegion ||
      old.showLabels != showLabels ||
      old.zoom != zoom;
}
