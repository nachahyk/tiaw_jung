import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';
import 'package:tiaw_jung/src/features/explore/presentation/pages/place_detail_page.dart';
import 'package:tiaw_jung/src/features/explore/presentation/trip_planning.dart';
import 'package:tiaw_jung/src/features/itinerary/domain/entities/itinerary_stop.dart';
import 'package:tiaw_jung/src/features/itinerary/presentation/pages/stop_form_page.dart';
import 'package:tiaw_jung/src/features/trips/domain/entities/trip.dart';
import 'package:tiaw_jung/src/features/trips/presentation/pages/trip_detail_page.dart';
import 'package:tiaw_jung/src/features/trips/presentation/pages/trips_list_page.dart';

import 'support/fakes.dart';

Trip _trip({String id = 't1', DateTime? start, DateTime? end}) => Trip(
  id: id,
  name: 'Trip $id',
  destination: null,
  startDate: start,
  endDate: end,
  joinCode: 'ABC123',
  isOrganizer: true,
);

void main() {
  final jan10 = DateTime(2027, 1, 10);
  final stops = [
    stopAt('a', DateTime(2027, 1, 12), 'Khon Kaen', 16.43, 102.83),
    stopAt('b', jan10, 'Chiang Mai', 18.79, 98.98),
    stopAt('c', DateTime(2027, 1, 11), 'Nan', 18.78, 100.78),
    stopAt('d', DateTime(2027, 1, 13), 'My guesthouse', 0, 0),
  ];

  group('TripPlanning', () {
    test('suggests the day after the last stop, within the trip', () {
      expect(TripPlanning.suggestedDay(_trip(start: jan10), const []), jan10);
      expect(TripPlanning.suggestedDay(_trip(start: jan10), stops), DateTime(2027, 1, 14));
      expect(TripPlanning.suggestedDay(_trip(start: jan10, end: DateTime(2027, 1, 12)), stops), DateTime(2027, 1, 12));
      expect(TripPlanning.suggestedDay(null, const [], today: DateTime(2027, 3, 1, 15)), DateTime(2027, 3, 1));
    });

    test('numbers days from the trip start, else the first stop', () {
      expect(TripPlanning.dayNumber(_trip(start: jan10), stops, DateTime(2027, 1, 12)), 3);
      expect(TripPlanning.dayNumber(null, stops, DateTime(2027, 1, 11)), 2);
    });
  });

  test('the plan lists every trip day, stops by time', () {
    final trip = _trip(start: jan10, end: DateTime(2027, 1, 14));
    final timed = ItineraryStop(
      id: 'x',
      tripId: 't1',
      dayDate: jan10,
      title: 'Breakfast',
      startTime: const TimeOfDay(hour: 8, minute: 0),
      sortOrder: 5,
    );
    final days = PlanDay.of(trip, [...stops, timed]);
    expect(days.map((d) => d.date.day), [10, 11, 12, 13, 14], reason: 'day 14 is empty but still shown');
    expect(days.first.stops.map((s) => s.title), ['Breakfast', 'Chiang Mai']);
    expect(days.last.stops, isEmpty);
    expect(PlanDay.of(null, stops).map((d) => d.date.day), [10, 11, 12, 13], reason: 'undated: only planned days');
  });

  test('the next trip is the soonest one not yet over', () {
    final today = DateTime(2027, 1, 10);
    final past = _trip(id: 'past', start: DateTime(2026, 12, 1), end: DateTime(2026, 12, 5));
    final now = _trip(id: 'now', start: DateTime(2027, 1, 8), end: DateTime(2027, 1, 12));
    final later = _trip(id: 'later', start: DateTime(2027, 2, 1));
    final undated = _trip(id: 'undated');
    expect(TripsListPage.nextTrip([later, undated, past, now], today)?.id, 'now');
    expect(TripsListPage.nextTrip([undated, later], today)?.id, 'later');
    expect(TripsListPage.nextTrip([past], today), isNull);
  });

  testWidgets('the trip shows its plan day by day', (tester) async {
    await pumpTripPage(
      tester,
      TripDetailPage(tripId: 't1', shapesLoader: (_) async => testShapes, today: DateTime(2027, 1, 11)),
      itinerary: FakeItinerary(stops),
      trip: _trip(start: jan10, end: DateTime(2027, 1, 14)),
    );
    expect(find.text('Day 1'), findsOneWidget);
    expect(find.text('Sun 10 Jan'), findsOneWidget);
    expect(find.text('Chiang Mai'), findsOneWidget);
    expect(find.text('Nan'), findsOneWidget);
    expect(find.bySemanticsLabel('Done'), findsOneWidget, reason: 'only day 1 is before "today"');
    expect(find.text('ABC123'), findsNothing, reason: 'the code sits inside the invite line');
    expect(find.textContaining('ABC123', findRichText: true), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Day 5'), 200);
    expect(find.text('Nothing planned yet'), findsOneWidget, reason: 'day 5 has no stops');
  });

  testWidgets('pulling down reloads the trip\'s stops', (tester) async {
    final itinerary = FakeItinerary(stops);
    await pumpTripPage(
      tester,
      TripDetailPage(tripId: 't1', shapesLoader: (_) async => testShapes, today: DateTime(2027, 1, 11)),
      itinerary: itinerary,
      trip: _trip(start: jan10, end: DateTime(2027, 1, 14)),
    );
    expect(find.text('Phuket'), findsNothing);
    // A friend adds a stop on day 1 from their phone.
    itinerary.stops.add(stopAt('d', jan10, 'Phuket', 7.88, 98.39));
    await tester.fling(find.text('Day 1'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Phuket'), findsOneWidget);
  });

  testWidgets('an empty journey can be pulled to refresh too', (tester) async {
    final itinerary = FakeItinerary();
    await pumpTripPage(
      tester,
      TripDetailPage(tripId: 't1', shapesLoader: (_) async => testShapes),
      itinerary: itinerary,
    );
    expect(find.text('Your journey starts here'), findsOneWidget);
    itinerary.stops.add(stopAt('a', jan10, 'Nan', 18.78, 100.78));
    await tester.fling(find.text('Your journey starts here'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Nan'), findsOneWidget);
  });

  testWidgets('an empty journey invites planning on the map', (tester) async {
    await pumpTripPage(tester, TripDetailPage(tripId: 't1', shapesLoader: (_) async => testShapes));
    expect(find.text('Your journey starts here'), findsOneWidget);
  });

  testWidgets('a place page adds itself to the trip, then removes itself', (tester) async {
    final itinerary = FakeItinerary([stops[1]]);
    await pumpTripPage(
      tester,
      PlaceDetailPage(
        province: thaiProvinces.firstWhere((p) => p.nameEn == 'Krabi'),
        tripId: 't1',
        shapesLoader: (_) async => testShapes,
      ),
      itinerary: itinerary,
      trip: _trip(start: jan10),
    );
    expect(find.text('Railay Beach'), findsOneWidget);
    await tester.tap(find.text('Add to Day 2'));
    await tester.pumpAndSettle();
    expect(itinerary.created.single.dayDate, DateTime(2027, 1, 11));
    expect(find.text('In your trip · Day 2'), findsOneWidget);

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Add to Day 2'), findsOneWidget);
  });

  testWidgets('a new stop starts on the trip\'s next open day', (tester) async {
    await pumpTripPage(
      tester,
      const StopFormPage(tripId: 't1'),
      itinerary: FakeItinerary(stops),
      trip: _trip(start: jan10, end: DateTime(2027, 1, 14)),
    );
    expect(find.text('Day 5 · Thu 14 Jan'), findsOneWidget);
  });

  testWidgets('adding from a day starts the form on that day', (tester) async {
    await pumpTripPage(
      tester,
      StopFormPage(tripId: 't1', initialDay: DateTime(2027, 1, 11)),
      itinerary: FakeItinerary(stops),
      trip: _trip(start: jan10, end: DateTime(2027, 1, 14)),
    );
    expect(find.text('Day 2 · Mon 11 Jan'), findsOneWidget);
  });
}
