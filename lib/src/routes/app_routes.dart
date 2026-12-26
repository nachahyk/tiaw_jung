/// Route path constants for the Tiaw Jung mini-app, namespaced under
/// `/tiaw-jung` so they can't collide with another mini-app's routes.
class AppRoutes {
  const AppRoutes._();

  static const String splash = '/tiaw-jung';
  static const String trips = '/tiaw-jung/trips';
  static const String createTrip = '/tiaw-jung/trips/new';
  static const String joinTrip = '/tiaw-jung/trips/join';
  static const String profile = '/tiaw-jung/profile';

  static const String tripDetailPath = '/tiaw-jung/trips/:id';
  static String tripDetail(String id) => '/tiaw-jung/trips/$id';

  static const String stopNewPath = '/tiaw-jung/trips/:id/stops/new';

  /// Adding a stop; with [day] the form starts on that day.
  static String stopNew(String tripId, {DateTime? day}) =>
      '/tiaw-jung/trips/$tripId/stops/new${day == null ? '' : '?day=${day.year}-${day.month}-${day.day}'}';

  static const String provincePlannerPath = '/tiaw-jung/trips/:id/plan-map';

  /// The province planner; with [region] (a `ThaiRegion` name) it opens
  /// straight on that region's provinces.
  static String provincePlanner(String tripId, {String? region}) =>
      '/tiaw-jung/trips/$tripId/plan-map${region == null ? '' : '?region=$region'}';

  /// A province's place page within a trip — it can add itself to the trip.
  static const String tripPlacePath = '/tiaw-jung/trips/:id/places/:province';
  static String tripPlace(String tripId, String provinceNameEn) =>
      '/tiaw-jung/trips/$tripId/places/${Uri.encodeComponent(provinceNameEn)}';

  /// A province's place page on its own (from home's "Picked for you").
  static const String placePath = '/tiaw-jung/places/:province';
  static String place(String provinceNameEn) => '/tiaw-jung/places/${Uri.encodeComponent(provinceNameEn)}';

  static const String stopEditPath = '/tiaw-jung/trips/:id/stops/:stopId/edit';
  static String stopEdit(String tripId, String stopId) => '/tiaw-jung/trips/$tripId/stops/$stopId/edit';
}
