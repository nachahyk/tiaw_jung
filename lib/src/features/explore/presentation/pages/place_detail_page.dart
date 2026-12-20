import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:tiaw_jung/l10n/app_localizations.dart';
import 'package:tiaw_jung/src/core/widgets/illustrations.dart';
import 'package:tiaw_jung/src/features/explore/data/province_shapes.dart';
import 'package:tiaw_jung/src/features/explore/domain/province_guide.dart';
import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';
import 'package:tiaw_jung/src/features/explore/presentation/trip_planning.dart';
import 'package:tiaw_jung/src/features/itinerary/presentation/controllers/itinerary_cubit.dart';
import 'package:tiaw_jung/src/features/itinerary/presentation/controllers/itinerary_state.dart';
import 'package:tiaw_jung/src/features/trips/domain/entities/trip.dart';
import 'package:tiaw_jung/src/features/trips/presentation/controllers/trip_detail_cubit.dart';
import 'package:tiaw_jung/src/features/trips/presentation/controllers/trips_cubit.dart';
import 'package:tiaw_jung/src/routes/app_routes.dart';
import 'package:tiaw_jung/src/theme/app_colors.dart';

/// One province as a place to visit: a drawn header, what it's known for,
/// when to go, and things to do.
///
/// With a [tripId] (opened from a trip, inside its ShellRoute) the bottom
/// bar adds it to that trip — on the suggested next day or a picked one —
/// or removes it again. Without one (opened from home) it offers the
/// user's trips to add it to.
class PlaceDetailPage extends StatefulWidget {
  const PlaceDetailPage({super.key, required this.province, this.tripId, this.shapesLoader});

  final ThaiProvince province;
  final String? tripId;
  final Future<ProvinceShapes> Function(BuildContext context)? shapesLoader;

  @override
  State<PlaceDetailPage> createState() => _PlaceDetailPageState();
}

class _PlaceDetailPageState extends State<PlaceDetailPage> {
  Future<ProvinceShapes>? _shapes;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.tripId != null) {
      _shapes ??= widget.shapesLoader?.call(context) ?? ProvinceShapes.load(DefaultAssetBundle.of(context));
    }
  }

  Future<void> _add(ProvinceShapes shapes, {required bool pickDay}) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ItineraryCubit>();
    final trip = context.read<TripDetailCubit>().state.trip;
    final messenger = ScaffoldMessenger.of(context);
    var day = TripPlanning.suggestedDay(trip, cubit.state.stops);
    if (pickDay) {
      final now = DateTime.now();
      final first = trip?.startDate ?? now.subtract(const Duration(days: 365));
      final last = trip?.endDate ?? now.add(const Duration(days: 365 * 2));
      final picked = await showDatePicker(
        context: context,
        helpText: l10n.provincePlannerPickDay(widget.province.localName(context)),
        initialDate: day.isBefore(first) ? first : (day.isAfter(last) ? last : day),
        firstDate: first.isAfter(last) ? last : first,
        lastDate: last,
      );
      if (picked == null || !mounted) return;
      day = picked;
    }
    setState(() => _busy = true);
    await cubit.addStop(
      TripPlanning.stopFor(
        context: context,
        province: widget.province,
        shapes: shapes,
        tripId: widget.tripId!,
        day: day,
      ),
    );
    if (!mounted) return;
    if (cubit.state.actionStatus == ItineraryActionStatus.success) {
      final n = TripPlanning.dayNumber(trip, cubit.state.stops, day);
      messenger.showSnackBar(SnackBar(content: Text(l10n.provincePlannerAdded(widget.province.localName(context), n))));
    } else if (cubit.state.actionStatus == ItineraryActionStatus.failure) {
      messenger.showSnackBar(SnackBar(content: Text(cubit.state.actionError ?? l10n.commonSomethingWentWrong)));
    }
    cubit.resetActionStatus();
    setState(() => _busy = false);
  }

  Future<void> _remove(ProvinceShapes shapes) async {
    final cubit = context.read<ItineraryCubit>();
    setState(() => _busy = true);
    for (final stop in TripPlanning.stopsIn(widget.province, cubit.state.stops, shapes)) {
      await cubit.deleteStop(stop.id);
    }
    cubit.resetActionStatus();
    if (mounted) setState(() => _busy = false);
  }

  void _chooseTrip() {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final trips = context.read<TripsCubit>().state.trips;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.placeChooseTrip, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (trips.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(l10n.placeNoTrips, style: TextStyle(color: colors.textMuted)),
                ),
              for (final Trip trip in trips)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryTint,
                    child: Icon(Icons.card_travel_rounded, color: colors.primary, size: 20),
                  ),
                  title: Text(trip.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                  trailing: Icon(Icons.chevron_right_rounded, color: colors.inactive),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    context.pushReplacement(AppRoutes.tripPlace(trip.id, widget.province.nameEn));
                  },
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.createTrip);
                },
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.tripsCreateButton),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final place = PlaceInfo(widget.province);
    final guide = place.guide;
    final isThai = Localizations.localeOf(context).languageCode == 'th';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 300,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: LandmarkArt(kind: place.art, color: place.artColor(colors), tint: place.tint(colors)),
                  ),
                  Positioned(right: 40, top: 70, child: _Sun(color: colors.sun)),
                  // The sheet's rounded top, drawn here because earlier slivers paint over later ones.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 28,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.scaffold,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    top: MediaQuery.paddingOf(context).top + 12,
                    child: _RoundButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      onTap: () => context.canPop() ? context.pop() : context.go(AppRoutes.trips),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ColoredBox(
              color: colors.scaffold,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.province.localName(context),
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium?.copyWith(fontSize: 28, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                isThai ? widget.province.nameEn : widget.province.nameTh,
                                style: TextStyle(fontSize: 15, color: colors.textMuted, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.place_outlined, size: 16, color: colors.textMuted),
                                  const SizedBox(width: 4),
                                  Text(
                                    widget.province.region.label(l10n),
                                    style: TextStyle(fontSize: 13.5, color: colors.textMuted),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 58,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(color: place.tint(colors), borderRadius: BorderRadius.circular(16)),
                          child: Column(
                            children: [
                              Text(
                                '${place.days}',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, height: 1),
                              ),
                              Text(
                                l10n.placeDaysUnit(place.days),
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _SectionTitle(l10n.placeAbout),
                    Text(
                      place.about.of(context),
                      style: TextStyle(fontSize: 14.5, height: 1.5, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 16),
                    _SectionTitle(l10n.placeGoodToKnow),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 2.6,
                      padding: EdgeInsets.zero,
                      children: [
                        _Fact(
                          icon: Icons.wb_sunny_outlined,
                          tint: colors.mustardTint,
                          ink: colors.mustardInk,
                          label: l10n.placeBestTime,
                          value: place.bestTime.of(context),
                        ),
                        _Fact(
                          icon: Icons.calendar_today_outlined,
                          tint: colors.oliveTint,
                          ink: colors.oliveInk,
                          label: l10n.placeStay,
                          value: l10n.placeDays(place.days),
                        ),
                      ],
                    ),
                    if (guide != null) ...[
                      const SizedBox(height: 16),
                      _SectionTitle(l10n.placeThingsToDo),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final (i, thing) in guide.thingsToDo.indexed)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: [colors.mustardTint, colors.oliveTint, colors.primaryTint][i % 3],
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                thing.of(context),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: [colors.mustardInk, colors.oliveInk, colors.primaryDark][i % 3],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: widget.tripId == null
              ? FilledButton.icon(
                  onPressed: _chooseTrip,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.placeAddToATrip),
                )
              : FutureBuilder<ProvinceShapes>(
                  future: _shapes,
                  builder: (context, snapshot) {
                    final shapes = snapshot.data;
                    if (shapes == null) return const SizedBox(height: 52);
                    final state = context.watch<ItineraryCubit>().state;
                    final trip = context.watch<TripDetailCubit>().state.trip;
                    final inTrip = TripPlanning.stopsIn(widget.province, state.stops, shapes);
                    if (inTrip.isNotEmpty) {
                      final n = TripPlanning.dayNumber(trip, state.stops, inTrip.first.dayDate);
                      return Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 52,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: colors.primaryTint,
                                borderRadius: BorderRadius.circular(26),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_circle_rounded, color: colors.primary, size: 20),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      l10n.placeInTripOnDay(n),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontWeight: FontWeight.w800, color: colors.primaryDark),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: _busy ? null : () => _remove(shapes),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.terracotta,
                              side: BorderSide(color: colors.terracotta, width: 1.5),
                            ),
                            child: Text(l10n.placeRemoveButton),
                          ),
                        ],
                      );
                    }
                    final next = TripPlanning.suggestedDay(trip, state.stops);
                    return Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _busy ? null : () => _add(shapes, pickDay: false),
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l10n.placeAddToDay(TripPlanning.dayNumber(trip, state.stops, next))),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _RoundButton(
                          icon: Icons.calendar_month_outlined,
                          tooltip: l10n.placePickAnotherDay,
                          onTap: _busy ? null : () => _add(shapes, pickDay: true),
                          size: 52,
                        ),
                      ],
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _Sun extends StatelessWidget {
  const _Sun({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 56,
    height: 56,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, required this.onTap, this.size = 44});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.card,
        shape: CircleBorder(side: BorderSide(color: colors.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: colors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
  );
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.tint, required this.ink, required this.label, required this.value});

  final IconData icon;
  final Color tint;
  final Color ink;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 20, color: ink),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11.5, color: colors.textMuted)),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
