import 'package:flutter_test/flutter_test.dart';

import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';
import 'package:tiaw_jung/src/features/explore/presentation/pages/place_detail_page.dart';
import 'package:tiaw_jung/src/features/explore/presentation/trip_planning.dart';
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

  test('journey legs follow the regions in travel order', () {
    final legs = JourneyLeg.of(stops, testShapes);
    expect(legs.map((l) => l.region), [ThaiRegion.north, ThaiRegion.northeast, null]);
    expect(legs.first.stops.map((s) => s.title), ['Chiang Mai', 'Nan']);
    expect(JourneyLeg.of(stops, null), hasLength(1), reason: 'one leg until outlines load');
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

  testWidgets('the journey shows one tab per region and its stops', (tester) async {
    await pumpTripPage(
      tester,
      TripDetailPage(tripId: 't1', shapesLoader: (_) async => testShapes, today: DateTime(2027, 1, 11)),
      itinerary: FakeItinerary(stops),
      trip: _trip(start: jan10),
    );
    expect(find.text('North'), findsOneWidget);
    expect(find.text('Northeast'), findsOneWidget);
    expect(find.text('Chiang Mai'), findsOneWidget);
    expect(find.text('Day 1 · 10/1'), findsOneWidget);
    expect(find.bySemanticsLabel('Done'), findsOneWidget, reason: 'only day 1 is before "today"');
    expect(find.text('Khon Kaen'), findsNothing);

    await tester.tap(find.text('Northeast'));
    await tester.pumpAndSettle();
    expect(find.text('Khon Kaen'), findsOneWidget);
    expect(find.text('Day 3 · 12/1'), findsOneWidget);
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
}
