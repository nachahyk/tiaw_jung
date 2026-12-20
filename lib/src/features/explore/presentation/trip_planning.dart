import 'package:flutter/material.dart';

import 'package:tiaw_jung/l10n/app_localizations.dart';
import 'package:tiaw_jung/src/features/explore/data/province_shapes.dart';
import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';
import 'package:tiaw_jung/src/features/itinerary/domain/entities/itinerary_stop.dart';
import 'package:tiaw_jung/src/features/trips/domain/entities/trip.dart';

/// Pure helpers shared by the province planner, the place page and the
/// journey: which day to suggest, how a province becomes a stop, and which
/// stops already sit in a province.
abstract final class TripPlanning {
  /// The day after the last planned stop (kept within the trip's dates),
  /// else the trip's first day, else [today].
  static DateTime suggestedDay(Trip? trip, List<ItineraryStop> stops, {DateTime? today}) {
    DateTime day;
    if (stops.isNotEmpty) {
      final last = stops.map((s) => s.dayDate).reduce((a, b) => a.isAfter(b) ? a : b);
      day = DateUtils.dateOnly(last).add(const Duration(days: 1));
    } else {
      day = DateUtils.dateOnly(trip?.startDate ?? today ?? DateTime.now());
    }
    final end = trip?.endDate;
    if (end != null && day.isAfter(end)) day = DateUtils.dateOnly(end);
    return day;
  }

  /// "Day N" of the trip: counted from its start date when it has one,
  /// otherwise from the earliest planned day.
  static int dayNumber(Trip? trip, List<ItineraryStop> stops, DateTime day) {
    DateTime? start = trip?.startDate;
    if (start == null && stops.isNotEmpty) {
      start = stops.map((s) => s.dayDate).reduce((a, b) => a.isBefore(b) ? a : b);
    }
    if (start == null) return 1;
    return DateUtils.dateOnly(day).difference(DateUtils.dateOnly(start)).inDays + 1;
  }

  static ItineraryStop stopFor({
    required BuildContext context,
    required ThaiProvince province,
    required ProvinceShapes shapes,
    required String tripId,
    required DateTime day,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final (lat, lng) = shapes.centerOf(province);
    return ItineraryStop(
      id: '',
      tripId: tripId,
      dayDate: day,
      title: province.localName(context),
      address: '${province.localName(context)} · ${province.region.label(l10n)}',
      latitude: lat,
      longitude: lng,
      sortOrder: 0,
    );
  }

  static List<ItineraryStop> stopsIn(ThaiProvince province, List<ItineraryStop> stops, ProvinceShapes shapes) => [
    for (final s in stops)
      if (shapes.provinceAt(s.latitude, s.longitude) == province) s,
  ];

  static Set<String> provincesInTrip(List<ItineraryStop> stops, ProvinceShapes shapes) => {
    for (final s in stops) ?shapes.provinceAt(s.latitude, s.longitude)?.nameEn,
  };

  static String shortDate(DateTime d) => '${d.day}/${d.month}';
}
