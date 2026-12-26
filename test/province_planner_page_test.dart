import 'package:flutter/material.dart';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:tiaw_jung/src/features/explore/data/province_shapes.dart';
import 'package:tiaw_jung/src/features/explore/domain/popular_places.dart';
import 'package:tiaw_jung/src/features/explore/domain/province_guide.dart';
import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';
import 'package:tiaw_jung/src/features/explore/presentation/pages/province_planner_page.dart';
import 'package:tiaw_jung/src/features/explore/presentation/widgets/thailand_map.dart';

import 'support/fakes.dart';

void main() {
  test('the bundled outlines cover all 77 provinces', () {
    expect(thaiProvinces, hasLength(77));
    expect(thaiProvinces.map((p) => p.nameEn).toSet(), testShapes.byName.keys.toSet());
    for (final region in ThaiRegion.values) {
      expect(thaiProvinces.where((p) => p.region == region), isNotEmpty);
    }
  });

  test('each province centroid falls inside that province', () {
    for (final p in ['Bangkok', 'Chiang Mai', 'Phuket', 'Ubon Ratchathani', 'Kanchanaburi']) {
      final shape = testShapes.byName[p]!;
      expect(shape.path.contains(shape.center), isTrue, reason: p);
    }
  });

  test('every province guide names a real province', () {
    for (final name in provinceGuides.keys) {
      expect(PlaceInfo.byName(name), isNotNull, reason: name);
    }
    expect(PlaceInfo.picked, isNotEmpty);
  });

  test('every province has a popular place, and every pin has its drawing', () {
    expect(popularPlaces.keys.toSet(), thaiProvinces.map((p) => p.nameEn).toSet());
    for (final kind in SpotKind.values) {
      expect(File('assets/places/${kind.name}.svg').existsSync(), isTrue, reason: kind.name);
    }
  });

  test('each popular place sits in its own province (islands just offshore)', () {
    const offshore = {SpotKind.island, SpotKind.karst, SpotKind.cave};
    for (final place in popularPlaces.values) {
      final at = testShapes.provinceAt(place.latitude, place.longitude);
      if (at?.nameEn == place.province) continue;
      expect(at, isNull, reason: '${place.name.en} is in ${at?.nameEn}, not ${place.province}');
      expect(offshore, contains(place.kind), reason: '${place.name.en} is at sea');
      final point = ProvinceShapes.project(place.longitude, place.latitude);
      final nearest = testShapes.byName[place.province]!.rings
          .expand((ring) => ring)
          .map((v) => (v - point).distance)
          .reduce((a, b) => a < b ? a : b);
      expect(nearest, lessThan(0.15), reason: '${place.name.en} is too far out');
    }
  });

  testWidgets('tapping a popular-place pin picks its province', (tester) async {
    await pumpTripPage(
      tester,
      ProvincePlannerPage(tripId: 't1', initialRegion: ThaiRegion.south, shapesLoader: (_) async => testShapes),
    );
    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Railay Beach'), findsOneWidget);
    expect(find.bySemanticsLabel('Doi Suthep'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Railay Beach'));
    await tester.pumpAndSettle();
    expect(find.text('Must-see: Railay Beach'), findsOneWidget);
    expect(find.text('Railay Beach'), findsOneWidget); // the name tag over the pin
  });

  testWidgets('pick a region on the map, then add and remove a province', (tester) async {
    final itinerary = FakeItinerary();
    await pumpTripPage(
      tester,
      ProvincePlannerPage(tripId: 't1', shapesLoader: (_) async => testShapes),
      itinerary: itinerary,
    );

    // Step 1: tapping Phuket on the map picks the South.
    expect(find.text('Choose a region'), findsOneWidget);
    await tester.tapAt(_screenPoint(tester, 'Phuket'));
    await tester.pumpAndSettle();
    expect(find.text('Choose provinces in South'), findsOneWidget);
    await tester.tap(find.text('Choose provinces in South'));
    await tester.pumpAndSettle();

    // Step 2: South's provinces as cards; add Krabi with its round button.
    expect(find.text('Pick provinces · South'), findsOneWidget);
    expect(find.text('Krabi'), findsOneWidget);
    expect(find.text('Chiang Mai'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Add Krabi to the trip'));
    await tester.pumpAndSettle();

    final stop = itinerary.created.single;
    expect(stop.title, 'Krabi');
    expect(testShapes.provinceAt(stop.latitude, stop.longitude)?.nameEn, 'Krabi');
    expect(find.text('Added Krabi on Day 1'), findsOneWidget);
    expect(find.text('1 province added'), findsOneWidget);

    // Tapping again takes it out.
    await tester.tap(find.bySemanticsLabel('Remove Krabi from the trip'));
    await tester.pumpAndSettle();
    expect(itinerary.deleted, ['s1']);
    expect(find.text('No provinces added yet'), findsOneWidget);

    await tester.tap(find.text('All regions'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a region'), findsOneWidget);
  });

  testWidgets('opens straight on a region when given one', (tester) async {
    await pumpTripPage(
      tester,
      ProvincePlannerPage(tripId: 't1', initialRegion: ThaiRegion.north, shapesLoader: (_) async => testShapes),
    );
    expect(find.text('Pick provinces · North'), findsOneWidget);
    expect(find.text('Chiang Mai'), findsOneWidget);
  });
}

/// Where [province]'s label point lands on screen in the whole-country view:
/// laid out flat, then through the map's 3D tilt.
Offset _screenPoint(WidgetTester tester, String province) {
  final box = tester.getRect(find.byType(ThailandMap));
  Rect? bounds;
  for (final shape in testShapes.byName.values) {
    bounds = bounds == null ? shape.bounds : bounds.expandToInclude(shape.bounds);
  }
  final view = bounds!.inflate(bounds.longestSide * 0.03);
  final scale = (box.width / view.width) < (box.height / view.height)
      ? box.width / view.width
      : box.height / view.height;
  final flat = (testShapes.byName[province]!.center - view.center) * scale + box.size.center(Offset.zero);
  final tilt = tester.widget<Transform>(find.byKey(ThailandMap.tiltKey)).transform;
  return box.topLeft + MatrixUtils.transformPoint(tilt, flat);
}
