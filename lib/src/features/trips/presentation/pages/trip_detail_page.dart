import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:tiaw_jung/l10n/app_localizations.dart';
import 'package:tiaw_jung/src/core/widgets/illustrations.dart';
import 'package:tiaw_jung/src/features/explore/data/province_shapes.dart';
import 'package:tiaw_jung/src/features/explore/domain/province_guide.dart';
import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';
import 'package:tiaw_jung/src/features/explore/presentation/trip_planning.dart';
import 'package:tiaw_jung/src/features/itinerary/domain/entities/itinerary_stop.dart';
import 'package:tiaw_jung/src/features/itinerary/presentation/controllers/itinerary_cubit.dart';
import 'package:tiaw_jung/src/features/itinerary/presentation/controllers/itinerary_state.dart';
import 'package:tiaw_jung/src/features/trips/domain/entities/trip.dart';
import 'package:tiaw_jung/src/features/trips/presentation/controllers/trip_detail_cubit.dart';
import 'package:tiaw_jung/src/features/trips/presentation/controllers/trip_detail_state.dart';
import 'package:tiaw_jung/src/routes/app_routes.dart';
import 'package:tiaw_jung/src/theme/app_colors.dart';

/// A trip as a journey: one tab per region the stops pass through, and the
/// stops laid along a winding road in day order. A stop opens its edit
/// form; the bottom bar adds a stop by hand or plans on the province map.
///
/// `TripDetailCubit` (the trip + its members) and `ItineraryCubit` are both
/// scoped to this one trip, provided fresh per navigation by
/// `TiawJungModule`'s route builder.
class TripDetailPage extends StatefulWidget {
  const TripDetailPage({super.key, required this.tripId, this.shapesLoader, this.today});

  final String tripId;
  final Future<ProvinceShapes> Function(BuildContext context)? shapesLoader;

  /// Stops on days before this are ticked as done. Tests pin it.
  final DateTime? today;

  @override
  State<TripDetailPage> createState() => _TripDetailPageState();
}

/// The journey's tabs: a region, or "other" for stops outside any province.
class JourneyLeg {
  const JourneyLeg(this.region, this.stops);

  final ThaiRegion? region;
  final List<ItineraryStop> stops;

  String get key => region?.name ?? 'other';

  /// Groups [stops] (in day order) by region, legs ordered by where the
  /// trip goes first. Without [shapes] yet, everything is one leg.
  static List<JourneyLeg> of(List<ItineraryStop> stops, ProvinceShapes? shapes) {
    final sorted = [...stops]
      ..sort((a, b) {
        final byDay = a.dayDate.compareTo(b.dayDate);
        return byDay != 0 ? byDay : a.sortOrder.compareTo(b.sortOrder);
      });
    final legs = <String, (ThaiRegion?, List<ItineraryStop>)>{};
    for (final stop in sorted) {
      final region = shapes?.provinceAt(stop.latitude, stop.longitude)?.region;
      final key = region?.name ?? 'other';
      (legs[key] ??= (region, <ItineraryStop>[])).$2.add(stop);
    }
    return [for (final leg in legs.values) JourneyLeg(leg.$1, leg.$2)];
  }
}

class _TripDetailPageState extends State<TripDetailPage> {
  Future<ProvinceShapes>? _shapes;
  String? _tab;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _shapes ??= widget.shapesLoader?.call(context) ?? ProvinceShapes.load(DefaultAssetBundle.of(context));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final tripState = context.watch<TripDetailCubit>().state;
    final itineraryState = context.watch<ItineraryCubit>().state;
    final trip = tripState.trip;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _JourneyHeader(
              trip: trip,
              state: tripState,
              onMembers: trip == null ? null : () => _showMembers(context, tripState),
            ),
            Expanded(
              child: itineraryState.status == ItineraryStatus.loading && itineraryState.stops.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : FutureBuilder<ProvinceShapes>(
                      future: _shapes,
                      builder: (context, snapshot) {
                        final legs = JourneyLeg.of(itineraryState.stops, snapshot.data);
                        if (legs.isEmpty) return _EmptyJourney(tripId: widget.tripId);
                        final current = legs.firstWhere((l) => l.key == _tab, orElse: () => legs.first);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _LegTabs(
                              legs: legs,
                              current: current,
                              onPick: (leg) => setState(() => _tab = leg.key),
                              onAdd: () => context.push(AppRoutes.provincePlanner(widget.tripId)),
                            ),
                            Expanded(
                              child: _JourneyRoad(
                                leg: current,
                                trip: trip,
                                allStops: itineraryState.stops,
                                shapes: snapshot.data,
                                tripId: widget.tripId,
                                today: widget.today ?? DateTime.now(),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.stopNew(widget.tripId)),
                  icon: const Icon(Icons.add_location_alt_outlined, size: 20),
                  label: Text(l10n.tripDetailAddStopButton, maxLines: 1, overflow: TextOverflow.ellipsis),
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 6,
                child: FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.provincePlanner(widget.tripId)),
                  icon: const Icon(Icons.map_outlined, size: 20),
                  label: Text(l10n.tripDetailPlanOnMapTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMembers(BuildContext context, TripDetailState state) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tripMembersTitle,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: colors.textPrimary),
                ),
                const SizedBox(height: 12),
                for (final member in state.members)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: colors.primaryTint,
                      child: Text(
                        (member.fullName ?? member.email ?? '?').substring(0, 1).toUpperCase(),
                        style: TextStyle(color: colors.primary, fontWeight: FontWeight.w700),
                      ),
                    ),
                    title: Text(member.fullName ?? member.email ?? ''),
                    trailing: member.role.name == 'organizer'
                        ? Icon(Icons.star, size: 16, color: colors.mustard)
                        : null,
                  ),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: () => _confirmLeave(sheetContext), child: Text(l10n.tripLeaveButton)),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmLeave(BuildContext sheetContext) async {
    final l10n = AppLocalizations.of(sheetContext)!;
    final confirmed = await showDialog<bool>(
      context: sheetContext,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.tripLeaveConfirmTitle),
        content: Text(l10n.tripLeaveConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.tripLeaveButton)),
        ],
      ),
    );
    if (confirmed != true || !sheetContext.mounted) return;
    final router = GoRouter.of(sheetContext);
    await sheetContext.read<TripDetailCubit>().leaveTrip();
    if (!sheetContext.mounted) return;
    Navigator.of(sheetContext).pop();
    // Back to the list this trip was opened from (slides out to the right);
    // straight to the list if it was opened directly, e.g. from a link.
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.trips);
    }
  }
}

class _JourneyHeader extends StatelessWidget {
  const _JourneyHeader({required this.trip, required this.state, required this.onMembers});

  final Trip? trip;
  final TripDetailState state;
  final VoidCallback? onMembers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final trip = this.trip;
    final start = trip?.startDate, end = trip?.endDate;
    final parts = [
      if (start != null)
        end == null
            ? TripPlanning.shortDate(start)
            : '${TripPlanning.shortDate(start)} – ${TripPlanning.shortDate(end)}',
      if (state.members.isNotEmpty) l10n.tripDetailTravellers(state.members.length),
      if (trip != null) l10n.tripDetailJoinCode(trip.joinCode),
    ];
    final members = state.members;
    final avatarColors = [colors.sun, colors.water, colors.oliveTint];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Material(
            color: colors.card,
            shape: CircleBorder(side: BorderSide(color: colors.border)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => context.canPop() ? context.pop() : context.go(AppRoutes.trips),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: colors.textPrimary,
                  semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip?.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 23, fontWeight: FontWeight.w700),
                ),
                Text(
                  parts.join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: colors.textMuted),
                ),
              ],
            ),
          ),
          if (onMembers != null)
            Semantics(
              button: true,
              label: l10n.tripMembersTitle,
              excludeSemantics: true,
              child: InkWell(
                onTap: onMembers,
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  height: 44,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (i, m) in members.take(2).indexed)
                        Transform.translate(
                          offset: Offset(-10.0 * i, 0),
                          child: _Avatar(
                            label: (m.fullName ?? m.email ?? '?').substring(0, 1).toUpperCase(),
                            color: avatarColors[i % avatarColors.length],
                            ink: AppColors.light.textPrimary,
                          ),
                        ),
                      if (members.length > 2)
                        Transform.translate(
                          offset: const Offset(-20, 0),
                          child: _Avatar(
                            label: '+${members.length - 2}',
                            color: colors.textPrimary,
                            ink: colors.scaffold,
                          ),
                        ),
                      if (members.isEmpty) Icon(Icons.group_outlined, color: colors.textPrimary),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

extension on AppColors {
  Color get water => Color.lerp(primary, card, 0.45)!;
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.label, required this.color, required this.ink});

  final String label;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: colors.scaffold, width: 2),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: ink),
      ),
    );
  }
}

class _LegTabs extends StatelessWidget {
  const _LegTabs({required this.legs, required this.current, required this.onPick, required this.onAdd});

  final List<JourneyLeg> legs;
  final JourneyLeg current;
  final ValueChanged<JourneyLeg> onPick;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            Expanded(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: legs.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, i) {
                  final leg = legs[i];
                  final on = leg.key == current.key;
                  final days = leg.stops.map((s) => DateUtils.dateOnly(s.dayDate)).toSet().length;
                  return Semantics(
                    selected: on,
                    button: true,
                    child: Material(
                      color: on ? _ground(leg, colors) : colors.card,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                      child: InkWell(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                        onTap: () => onPick(leg),
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 108),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                leg.region?.label(l10n) ?? l10n.journeyOtherStops,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: on ? colors.textPrimary : colors.textMuted,
                                ),
                              ),
                              Text(
                                l10n.journeyLegSummary(leg.stops.length, days),
                                style: TextStyle(fontSize: 11.5, color: colors.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 6),
            Tooltip(
              message: l10n.journeyAddRegion,
              child: Material(
                color: colors.card,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                child: InkWell(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                  onTap: onAdd,
                  child: SizedBox(width: 52, height: 56, child: Icon(Icons.add_rounded, color: colors.textPrimary)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _ground(JourneyLeg leg, AppColors colors) =>
    Color.alphaBlend((leg.region?.color(colors) ?? colors.inactive).withValues(alpha: 0.2), colors.scaffold);

class _JourneyRoad extends StatelessWidget {
  const _JourneyRoad({
    required this.leg,
    required this.trip,
    required this.allStops,
    required this.shapes,
    required this.tripId,
    required this.today,
  });

  final JourneyLeg leg;
  final Trip? trip;
  final List<ItineraryStop> allStops;
  final ProvinceShapes? shapes;
  final String tripId;
  final DateTime today;

  static const _rowHeight = 150.0;
  static const _cardHeight = 118.0;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final ground = _ground(leg, colors);
    final hue = leg.region?.color(colors) ?? colors.inactive;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        child: ColoredBox(
          color: ground,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final cardWidth = (width * 0.5).clamp(140.0, 220.0);
              final left = 14.0, right = width - cardWidth - 14;
              final positions = [
                for (var i = 0; i < leg.stops.length; i++) Offset(i.isEven ? left : right, 22 + i * _rowHeight),
              ];
              final centers = [for (final p in positions) p + Offset(cardWidth / 2, _cardHeight / 2)];
              final height = math.max(constraints.maxHeight, 22 + leg.stops.length * _rowHeight + 40);
              return SingleChildScrollView(
                child: SizedBox(
                  height: height,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: JourneyRoadPainter(
                            points: centers,
                            road: Color.alphaBlend(colors.card.withValues(alpha: 0.7), ground),
                            line: colors.card,
                            decor: Color.alphaBlend(hue.withValues(alpha: 0.35), ground),
                          ),
                        ),
                      ),
                      for (final (i, stop) in leg.stops.indexed)
                        Positioned(
                          left: positions[i].dx,
                          top: positions[i].dy,
                          width: cardWidth,
                          height: _cardHeight,
                          child: _StopCard(
                            stop: stop,
                            dayNumber: TripPlanning.dayNumber(trip, allStops, stop.dayDate),
                            province: shapes?.provinceAt(stop.latitude, stop.longitude),
                            done: DateUtils.dateOnly(stop.dayDate).isBefore(DateUtils.dateOnly(today)),
                            onTap: () => context.push(AppRoutes.stopEdit(tripId, stop.id)),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({
    required this.stop,
    required this.dayNumber,
    required this.province,
    required this.done,
    required this.onTap,
  });

  final ItineraryStop stop;
  final int dayNumber;
  final ThaiProvince? province;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final place = province == null ? null : PlaceInfo(province!);
    final isThai = Localizations.localeOf(context).languageCode == 'th';
    final time = stop.startTime;
    final detail = [
      if (time != null) time.format(context),
      if (stop.note != null)
        stop.note!
      else if (province != null)
        isThai ? province!.nameEn : province!.nameTh
      else if (stop.address != null)
        stop.address!,
    ].join(' · ');
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: done ? colors.primary : colors.card, width: 3),
        boxShadow: [
          BoxShadow(color: colors.textPrimary.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 8)),
        ],
      ),
      child: Material(
        color: colors.card,
        borderRadius: BorderRadius.circular(17),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 50,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: LandmarkArt(
                        kind: place?.art ?? LandmarkKind.roof,
                        color: place?.artColor(colors) ?? colors.primary,
                        tint: place?.tint(colors) ?? colors.primaryTint,
                      ),
                    ),
                    Positioned(
                      left: 8,
                      top: 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: colors.textPrimary, borderRadius: BorderRadius.circular(10)),
                        child: Text(
                          l10n.journeyDayBadge(dayNumber, TripPlanning.shortDate(stop.dayDate)),
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: colors.scaffold),
                        ),
                      ),
                    ),
                    if (done)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
                          child: Semantics(
                            container: true,
                            label: l10n.journeyDone,
                            child: Icon(Icons.check_rounded, size: 16, color: colors.textOnPrimary),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 7, 10, 0),
                child: Text(
                  stop.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: colors.textPrimary),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 1, 10, 0),
                child: Text(
                  detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.textMuted, height: 1.25),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyJourney extends StatelessWidget {
  const _EmptyJourney({required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(height: 180, child: CustomPaint(painter: ThaiScenePainter(colors))),
        ),
        const SizedBox(height: 20),
        Text(l10n.journeyEmptyTitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          l10n.journeyEmptyBody,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: colors.textMuted, height: 1.4),
        ),
        const SizedBox(height: 18),
        Center(
          child: FilledButton.icon(
            onPressed: () => context.push(AppRoutes.provincePlanner(tripId)),
            icon: const Icon(Icons.map_outlined),
            label: Text(l10n.tripDetailPlanOnMapTitle),
          ),
        ),
      ],
    );
  }
}
