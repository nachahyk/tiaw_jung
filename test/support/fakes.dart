import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tiaw_jung/l10n/app_localizations.dart';
import 'package:tiaw_jung/src/features/explore/data/province_shapes.dart';
import 'package:tiaw_jung/src/features/itinerary/domain/entities/itinerary_stop.dart';
import 'package:tiaw_jung/src/features/itinerary/domain/repositories/itinerary_repository.dart';
import 'package:tiaw_jung/src/features/itinerary/presentation/controllers/itinerary_cubit.dart';
import 'package:tiaw_jung/src/features/trips/domain/entities/trip.dart';
import 'package:tiaw_jung/src/features/trips/domain/entities/trip_member.dart';
import 'package:tiaw_jung/src/features/trips/domain/repositories/trip_repository.dart';
import 'package:tiaw_jung/src/features/trips/presentation/controllers/trip_detail_cubit.dart';
import 'package:tiaw_jung/src/theme/app_colors.dart';

final testShapes = ProvinceShapes.parse(File('assets/thailand_provinces.json').readAsStringSync());

/// An in-memory itinerary: stops get ids s1, s2, …
class FakeItinerary implements ItineraryRepository {
  FakeItinerary([List<ItineraryStop>? initial]) : stops = [...?initial];

  final List<ItineraryStop> stops;
  final created = <ItineraryStop>[];
  final deleted = <String>[];
  var _next = 0;

  @override
  Future<List<ItineraryStop>> fetchStops(String tripId) async => [...stops];

  @override
  Future<ItineraryStop> createStop(ItineraryStop stop) async {
    created.add(stop);
    final saved = ItineraryStop(
      id: 's${++_next}',
      tripId: stop.tripId,
      dayDate: stop.dayDate,
      title: stop.title,
      address: stop.address,
      latitude: stop.latitude,
      longitude: stop.longitude,
      startTime: stop.startTime,
      note: stop.note,
      sortOrder: stop.sortOrder,
    );
    stops.add(saved);
    return saved;
  }

  @override
  Future<void> deleteStop(String stopId) async {
    deleted.add(stopId);
    stops.removeWhere((s) => s.id == stopId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeTrips implements TripRepository {
  FakeTrips([this.trip]);

  final Trip? trip;

  @override
  Future<Trip> fetchTrip(String tripId) async => trip!;

  @override
  Future<List<TripMember>> fetchMembers(String tripId) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ItineraryStop stopAt(String id, DateTime day, String title, double lat, double lng) =>
    ItineraryStop(id: id, tripId: 't1', dayDate: day, title: title, latitude: lat, longitude: lng, sortOrder: 0);

/// A phone-sized, English, light-themed app around [home], with one trip's
/// cubits provided the way the trip ShellRoute provides them.
Future<(ItineraryCubit, TripDetailCubit)> pumpTripPage(
  WidgetTester tester,
  Widget home, {
  FakeItinerary? itinerary,
  Trip? trip,
}) async {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final itineraryCubit = ItineraryCubit(itinerary ?? FakeItinerary());
  final tripCubit = TripDetailCubit(FakeTrips(trip));
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: tripCubit),
        BlocProvider.value(value: itineraryCubit),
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
        home: home,
      ),
    ),
  );
  if (trip != null) await tripCubit.loadTrip(trip.id);
  await itineraryCubit.loadStops('t1');
  await tester.pumpAndSettle();
  return (itineraryCubit, tripCubit);
}
