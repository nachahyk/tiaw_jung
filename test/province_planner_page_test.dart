import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tiaw_jung/l10n/app_localizations.dart';
import 'package:tiaw_jung/src/features/explore/data/province_shapes.dart';
import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';
import 'package:tiaw_jung/src/features/explore/presentation/pages/province_planner_page.dart';
import 'package:tiaw_jung/src/features/explore/presentation/widgets/thailand_map.dart';
import 'package:tiaw_jung/src/features/itinerary/domain/entities/itinerary_stop.dart';
import 'package:tiaw_jung/src/features/itinerary/domain/repositories/itinerary_repository.dart';
import 'package:tiaw_jung/src/features/itinerary/presentation/controllers/itinerary_cubit.dart';
import 'package:tiaw_jung/src/features/trips/domain/repositories/trip_repository.dart';
import 'package:tiaw_jung/src/features/trips/presentation/controllers/trip_detail_cubit.dart';
import 'package:tiaw_jung/src/theme/app_colors.dart';

class _FakeItinerary implements ItineraryRepository {
  final created = <ItineraryStop>[];

  @override
  Future<List<ItineraryStop>> fetchStops(String tripId) async => [];

  @override
  Future<ItineraryStop> createStop(ItineraryStop stop) async {
    created.add(stop);
    return stop.copyWith();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTrips implements TripRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _shapes = ProvinceShapes.parse(File('assets/thailand_provinces.json').readAsStringSync());

void main() {
  test('the bundled outlines cover all 77 provinces', () {
    expect(thaiProvinces, hasLength(77));
    expect(thaiProvinces.map((p) => p.nameEn).toSet(), _shapes.byName.keys.toSet());
    for (final region in ThaiRegion.values) {
      expect(thaiProvinces.where((p) => p.region == region), isNotEmpty);
    }
  });

  test('each province centroid falls inside that province', () {
    for (final p in ['Bangkok', 'Chiang Mai', 'Phuket', 'Ubon Ratchathani', 'Kanchanaburi']) {
      final shape = _shapes.byName[p]!;
      expect(shape.path.contains(shape.center), isTrue, reason: p);
    }
  });

  testWidgets('pick a region, then a province, then add it to the trip', (tester) async {
    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final itinerary = _FakeItinerary();
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => TripDetailCubit(_FakeTrips())),
          BlocProvider(create: (_) => ItineraryCubit(itinerary)),
        ],
        child: MaterialApp(
          theme: ThemeData(extensions: const [AppColors.light]),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: ProvincePlannerPage(tripId: 't1', shapesLoader: (_) async => _shapes),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Step 1: six regions.
    expect(find.text('Choose a region'), findsOneWidget);
    for (final region in ['North', 'Northeast', 'Central', 'East', 'West', 'South']) {
      expect(find.text(region), findsOneWidget);
    }

    // Tapping Chiang Mai on the map picks the North.
    final map = tester.getRect(find.byType(ThailandMap));
    final view = _viewOf(null);
    await tester.tapAt(_toScreen(view, map, _shapes.byName['Chiang Mai']!.center));
    await tester.pumpAndSettle();
    expect(find.text('Choose a province · North'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Chiang Rai'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Phuket'), findsNothing);

    // Step 2: pick a province from the chip row and add it.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Chiang Rai'));
    await tester.pumpAndSettle();
    expect(find.text('เชียงราย'), findsOneWidget);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Which day for Chiang Rai?'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(itinerary.created, hasLength(1));
    final stop = itinerary.created.single;
    expect(stop.title, 'Chiang Rai');
    expect(stop.tripId, 't1');
    expect(
      _shapes.byName['Chiang Rai']!.path.contains(ProvinceShapes.project(stop.longitude!, stop.latitude!)),
      isTrue,
    );
    expect(find.textContaining('Added Chiang Rai on'), findsOneWidget);
    expect(find.textContaining('In your trip'), findsOneWidget);

    // Back to all regions.
    await tester.tap(find.text('All regions'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a region'), findsOneWidget);
  });
}

Rect _viewOf(ThaiRegion? region) {
  Rect? bounds;
  for (final p in thaiProvinces) {
    if (region != null && p.region != region) continue;
    final b = _shapes.byName[p.nameEn]!.bounds;
    bounds = bounds == null ? b : bounds.expandToInclude(b);
  }
  return bounds!.inflate(bounds.longestSide * (region == null ? 0.03 : 0.08));
}

Offset _toScreen(Rect view, Rect box, Offset p) {
  final scale = (box.width / view.width) < (box.height / view.height)
      ? box.width / view.width
      : box.height / view.height;
  return (p - view.center) * scale + box.center;
}
