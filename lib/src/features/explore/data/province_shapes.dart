import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/services.dart';

import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';

/// Outline of one province, already projected into flat "map units"
/// (longitude squashed by cos 13.5°, latitude flipped so north is up), so the
/// painter only has to scale and translate.
class ProvinceShape {
  ProvinceShape(this.rings) : path = _toPath(rings), bounds = _toPath(rings).getBounds(), center = _centroid(rings);

  final List<List<Offset>> rings;
  final Path path;
  final Rect bounds;

  /// Area-weighted centroid of the largest ring, in map units — where the
  /// label goes and what a stop added from the map is pinned to.
  final Offset center;

  static Path _toPath(List<List<Offset>> rings) {
    final path = Path();
    for (final ring in rings) {
      path.addPolygon(ring, true);
    }
    return path;
  }

  static Offset _centroid(List<List<Offset>> rings) {
    var best = rings.first;
    var bestArea = 0.0;
    for (final ring in rings) {
      final a = _signedArea(ring).abs();
      if (a > bestArea) {
        bestArea = a;
        best = ring;
      }
    }
    var cx = 0.0, cy = 0.0, a = 0.0;
    for (var i = 0; i < best.length; i++) {
      final p = best[i], q = best[(i + 1) % best.length];
      final cross = p.dx * q.dy - q.dx * p.dy;
      a += cross;
      cx += (p.dx + q.dx) * cross;
      cy += (p.dy + q.dy) * cross;
    }
    if (a == 0) return best.first;
    return Offset(cx / (3 * a), cy / (3 * a));
  }

  static double _signedArea(List<Offset> ring) {
    var a = 0.0;
    for (var i = 0; i < ring.length; i++) {
      final p = ring[i], q = ring[(i + 1) % ring.length];
      a += p.dx * q.dy - q.dx * p.dy;
    }
    return a / 2;
  }
}

/// Province outlines bundled in `assets/thailand_provinces.json`: Thailand's
/// 77 provinces, simplified from apisit/thailand.json (MIT License,
/// Copyright (c) 2012 Apisit Toompakdee), keyed by English province name.
class ProvinceShapes {
  ProvinceShapes._(this.byName);

  static const assetKey = 'packages/tiaw_jung/assets/thailand_provinces.json';
  static final _lonScale = math.cos(13.5 * math.pi / 180);

  final Map<String, ProvinceShape> byName;

  static Future<ProvinceShapes>? _cached;

  /// Loads (once per app run) and projects the outlines.
  static Future<ProvinceShapes> load(AssetBundle bundle) =>
      _cached ??= bundle.loadString(assetKey).then(parse).catchError((Object error) {
        _cached = null;
        throw error;
      });

  static ProvinceShapes parse(String json) {
    final raw = jsonDecode(json) as Map<String, dynamic>;
    return ProvinceShapes._({
      for (final entry in raw.entries)
        entry.key: ProvinceShape([
          for (final ring in entry.value as List)
            [for (final point in ring as List) project((point as List)[0] as num, point[1] as num)],
        ]),
    });
  }

  /// The province a point falls in, or null (abroad, at sea, or no fix).
  ThaiProvince? provinceAt(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) return null;
    final p = project(longitude, latitude);
    for (final province in thaiProvinces) {
      final shape = byName[province.nameEn];
      if (shape != null && shape.bounds.contains(p) && shape.path.contains(p)) return province;
    }
    return null;
  }

  /// (latitude, longitude) of a province's label point — where a stop added
  /// from the map is pinned.
  (double, double) centerOf(ThaiProvince province) {
    final (lat, lng) = unproject(byName[province.nameEn]!.center);
    return (double.parse(lat.toStringAsFixed(5)), double.parse(lng.toStringAsFixed(5)));
  }

  static Offset project(num lon, num lat) => Offset(lon * _lonScale, -lat.toDouble());

  /// Back from map units to (latitude, longitude).
  static (double, double) unproject(Offset p) => (-p.dy, p.dx / _lonScale);
}
