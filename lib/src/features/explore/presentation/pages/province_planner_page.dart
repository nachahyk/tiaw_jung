import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:tiaw_jung/l10n/app_localizations.dart';
import 'package:tiaw_jung/src/core/widgets/tj_page_header.dart';
import 'package:tiaw_jung/src/features/explore/data/province_shapes.dart';
import 'package:tiaw_jung/src/features/explore/domain/popular_places.dart';
import 'package:tiaw_jung/src/features/explore/domain/province_guide.dart';
import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';
import 'package:tiaw_jung/src/features/explore/presentation/trip_planning.dart';
import 'package:tiaw_jung/src/features/explore/presentation/widgets/place_card.dart';
import 'package:tiaw_jung/src/features/explore/presentation/widgets/thailand_map.dart';
import 'package:tiaw_jung/src/features/itinerary/presentation/controllers/itinerary_cubit.dart';
import 'package:tiaw_jung/src/features/itinerary/presentation/controllers/itinerary_state.dart';
import 'package:tiaw_jung/src/features/trips/presentation/controllers/trip_detail_cubit.dart';
import 'package:tiaw_jung/src/routes/app_routes.dart';
import 'package:tiaw_jung/src/theme/app_colors.dart';

/// Plan a trip from a map of Thailand in two steps.
///
/// Step 1: pick a region, on the map or from the six region buttons.
/// Step 2: the region's provinces as illustrated cards (or on the zoomed-in
/// map); the round button on each adds the province as a stop on the next
/// free day, or takes it out again. A card itself opens the place page.
///
/// Lives inside the trip-detail ShellRoute, so stops land in the very same
/// `ItineraryCubit` the journey page is showing.
class ProvincePlannerPage extends StatefulWidget {
  const ProvincePlannerPage({super.key, required this.tripId, this.initialRegion, this.shapesLoader});

  final String tripId;
  final ThaiRegion? initialRegion;

  /// Overrides where outlines come from — tests pass parsed fixtures.
  final Future<ProvinceShapes> Function(BuildContext context)? shapesLoader;

  @override
  State<ProvincePlannerPage> createState() => _ProvincePlannerPageState();
}

class _ProvincePlannerPageState extends State<ProvincePlannerPage> {
  Future<ProvinceShapes>? _shapes;
  late ThaiRegion _region = widget.initialRegion ?? ThaiRegion.north;
  late bool _browsing = widget.initialRegion != null;
  bool _mapView = false;
  ThaiProvince? _mapSelected;
  String? _busy;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _shapes ??= widget.shapesLoader?.call(context) ?? ProvinceShapes.load(DefaultAssetBundle.of(context));
  }

  Future<void> _toggle(ThaiProvince province, ProvinceShapes shapes) async {
    if (_busy != null) return;
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ItineraryCubit>();
    final trip = context.read<TripDetailCubit>().state.trip;
    final messenger = ScaffoldMessenger.of(context);
    final existing = TripPlanning.stopsIn(province, cubit.state.stops, shapes);
    setState(() => _busy = province.nameEn);
    if (existing.isEmpty) {
      final day = TripPlanning.suggestedDay(trip, cubit.state.stops);
      final stop = TripPlanning.stopFor(
        context: context,
        province: province,
        shapes: shapes,
        tripId: widget.tripId,
        day: day,
      );
      await cubit.addStop(stop);
      if (!mounted) return;
      if (cubit.state.actionStatus == ItineraryActionStatus.success) {
        final dayNumber = TripPlanning.dayNumber(trip, cubit.state.stops, day);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.provincePlannerAdded(province.localName(context), dayNumber))),
        );
      }
    } else {
      for (final stop in existing) {
        await cubit.deleteStop(stop.id);
      }
    }
    if (!mounted) return;
    if (cubit.state.actionStatus == ItineraryActionStatus.failure) {
      messenger.showSnackBar(SnackBar(content: Text(cubit.state.actionError ?? l10n.commonSomethingWentWrong)));
    }
    cubit.resetActionStatus();
    setState(() => _busy = null);
  }

  void _openPlace(ThaiProvince province) => context.push(AppRoutes.tripPlace(widget.tripId, province.nameEn));

  void _onMapTap(ThaiProvince province) => setState(() {
    _region = province.region;
    if (_browsing) _mapSelected = province;
  });

  void _done() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.tripDetail(widget.tripId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);

    return PopScope(
      // From the region step's "Choose provinces", system back returns to
      // the region step rather than leaving the planner.
      canPop: !_browsing || widget.initialRegion != null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _browsing = false);
      },
      child: Scaffold(
        appBar: TjPageHeader(title: l10n.provincePlannerTitle),
        body: FutureBuilder<ProvinceShapes>(
          future: _shapes,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text(l10n.commonSomethingWentWrong, style: TextStyle(color: colors.textMuted)),
              );
            }
            final shapes = snapshot.data;
            if (shapes == null) return const Center(child: CircularProgressIndicator());
            final stops = context.watch<ItineraryCubit>().state.stops;
            final inTrip = TripPlanning.provincesInTrip(stops, shapes);
            return SafeArea(
              child: _browsing
                  ? _ProvinceStep(
                      region: _region,
                      shapes: shapes,
                      inTrip: inTrip,
                      busy: _busy,
                      mapView: _mapView,
                      mapSelected: _mapSelected?.region == _region ? _mapSelected : null,
                      onMapView: (v) => setState(() => _mapView = v),
                      onMapTap: _onMapTap,
                      onBack: () => setState(() => _browsing = false),
                      onToggle: (p) => _toggle(p, shapes),
                      onOpen: _openPlace,
                      onDone: _done,
                    )
                  : _RegionStep(
                      region: _region,
                      shapes: shapes,
                      inTrip: inTrip,
                      onPick: (r) => setState(() => _region = r),
                      onMapTap: _onMapTap,
                      onNext: () => setState(() {
                        _browsing = true;
                        _mapSelected = null;
                      }),
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.step, required this.title, this.trailing});

  final int step;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.provincePlannerStepOf(step, 2).toUpperCase(),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: colors.textMuted,
                  ),
                ),
                Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22)),
              ],
            ),
          ),
          ?trailing,
          for (var i = 1; i <= 2; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(left: 5),
              width: i == step ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == step ? colors.primary : colors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

class _RegionStep extends StatelessWidget {
  const _RegionStep({
    required this.region,
    required this.shapes,
    required this.inTrip,
    required this.onPick,
    required this.onMapTap,
    required this.onNext,
  });

  final ThaiRegion region;
  final ProvinceShapes shapes;
  final Set<String> inTrip;
  final ValueChanged<ThaiRegion> onPick;
  final ValueChanged<ThaiProvince> onMapTap;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final hue = region.color(colors);
    final guide = RegionGuide.of(region);
    final count = thaiProvinces.where((p) => p.region == region).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepTitle(step: 1, title: l10n.provincePlannerStepRegion),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: ColoredBox(
                color: Color.alphaBlend(colors.primary.withValues(alpha: 0.12), colors.card),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Semantics(
                        label: l10n.provincePlannerMapLabel,
                        child: ThailandMap(
                          shapes: shapes,
                          region: null,
                          highlight: region,
                          selected: null,
                          inTrip: inTrip,
                          onTapProvince: onMapTap,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      width: 168,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colors.card,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: colors.textPrimary.withValues(alpha: 0.1),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(color: hue, shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    region.label(l10n),
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${l10n.provincePlannerProvinceCount(count)} · ${guide.blurb.of(context)}',
                              style: TextStyle(fontSize: 12, height: 1.35, color: colors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.55,
            children: [
              for (final r in ThaiRegion.values)
                _RegionButton(region: r, selected: r == region, onTap: () => onPick(r)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: FilledButton.icon(
            onPressed: onNext,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(l10n.provincePlannerChooseIn(region.label(l10n))),
          ),
        ),
      ],
    );
  }
}

class _RegionButton extends StatelessWidget {
  const _RegionButton({required this.region, required this.selected, required this.onTap});

  final ThaiRegion region;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final hue = region.color(colors);
    final ink = selected ? onHue(hue, colors) : colors.textPrimary;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? hue : colors.card,
        shape: StadiumBorder(side: BorderSide(color: selected ? hue : colors.border, width: 1.5)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(color: selected ? ink : hue, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  region.label(l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProvinceStep extends StatelessWidget {
  const _ProvinceStep({
    required this.region,
    required this.shapes,
    required this.inTrip,
    required this.busy,
    required this.mapView,
    required this.mapSelected,
    required this.onMapView,
    required this.onMapTap,
    required this.onBack,
    required this.onToggle,
    required this.onOpen,
    required this.onDone,
  });

  final ThaiRegion region;
  final ProvinceShapes shapes;
  final Set<String> inTrip;
  final String? busy;
  final bool mapView;
  final ThaiProvince? mapSelected;
  final ValueChanged<bool> onMapView;
  final ValueChanged<ThaiProvince> onMapTap;
  final VoidCallback onBack;
  final ValueChanged<ThaiProvince> onToggle;
  final ValueChanged<ThaiProvince> onOpen;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final hue = region.color(colors);
    // Places with a guide first (the well-known ones), then A–Z.
    final places =
        [
          for (final p in thaiProvinces)
            if (p.region == region) PlaceInfo(p),
        ]..sort((a, b) {
          final ga = a.guide == null ? 1 : 0, gb = b.guide == null ? 1 : 0;
          return ga != gb ? ga - gb : a.province.localName(context).compareTo(b.province.localName(context));
        });
    final addedHere = places.where((p) => inTrip.contains(p.province.nameEn)).toList();
    final days = addedHere.fold<int>(0, (sum, p) => sum + p.days);

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: Color.alphaBlend(hue.withValues(alpha: 0.16), colors.scaffold),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _StepTitle(
                    step: 2,
                    title: l10n.provincePlannerStepProvince(region.label(l10n)),
                    trailing: TextButton(onPressed: onBack, child: Text(l10n.provincePlannerAllRegions)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: false,
                          icon: const Icon(Icons.grid_view_rounded, size: 18),
                          label: Text(l10n.provincePlannerListView),
                        ),
                        ButtonSegment(
                          value: true,
                          icon: const Icon(Icons.map_outlined, size: 18),
                          label: Text(l10n.provincePlannerMapView),
                        ),
                      ],
                      selected: {mapView},
                      showSelectedIcon: false,
                      onSelectionChanged: (v) => onMapView(v.first),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: mapView
                  ? _MapBrowse(
                      region: region,
                      shapes: shapes,
                      inTrip: inTrip,
                      selected: mapSelected,
                      busy: busy,
                      onMapTap: onMapTap,
                      onToggle: onToggle,
                      onOpen: onOpen,
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 136,
                      ),
                      itemCount: places.length,
                      itemBuilder: (context, i) {
                        final place = places[i];
                        return PlaceCard(
                          place: place,
                          added: inTrip.contains(place.province.nameEn),
                          onTap: () => onOpen(place.province),
                          onToggle: busy == null ? () => onToggle(place.province) : () {},
                        );
                      },
                    ),
            ),
          ],
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 14,
          child: TripBar(
            title: l10n.provincePlannerAddedCount(addedHere.length),
            subtitle: l10n.provincePlannerAboutDays(days, region.label(l10n)),
            action: l10n.provincePlannerViewTrip,
            onAction: onDone,
          ),
        ),
      ],
    );
  }
}

class _MapBrowse extends StatelessWidget {
  const _MapBrowse({
    required this.region,
    required this.shapes,
    required this.inTrip,
    required this.selected,
    required this.busy,
    required this.onMapTap,
    required this.onToggle,
    required this.onOpen,
  });

  final ThaiRegion region;
  final ProvinceShapes shapes;
  final Set<String> inTrip;
  final ThaiProvince? selected;
  final String? busy;
  final ValueChanged<ThaiProvince> onMapTap;
  final ValueChanged<ThaiProvince> onToggle;
  final ValueChanged<ThaiProvince> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final selected = this.selected;
    final isIn = selected != null && inTrip.contains(selected.nameEn);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ColoredBox(
                // The sea the 3D map sits in, as on the region step.
                color: Color.alphaBlend(colors.primary.withValues(alpha: 0.12), colors.card),
                child: Semantics(
                  label: l10n.provincePlannerMapLabel,
                  child: ThailandMap(
                    shapes: shapes,
                    region: region,
                    selected: selected,
                    inTrip: inTrip,
                    onTapProvince: onMapTap,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (selected == null)
            Text(l10n.provincePlannerTapHint, style: TextStyle(fontSize: 12.5, color: colors.textMuted))
          else
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => onOpen(selected),
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selected.localName(context),
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: colors.textPrimary),
                        ),
                        if (PopularPlace.of(selected) case final spot?)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                SvgPicture.asset(spot.kind.asset, height: 18, width: 15),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    l10n.provincePlannerPopularSpot(spot.name.of(context)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 12.5, color: colors.textMuted),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Text(
                          isIn ? l10n.provincePlannerInTrip : l10n.placeSeeDetails,
                          style: TextStyle(fontSize: 12.5, color: colors.primary, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                isIn
                    ? OutlinedButton(
                        onPressed: busy == null ? () => onToggle(selected) : null,
                        child: Text(l10n.placeRemoveButton),
                      )
                    : FilledButton.icon(
                        onPressed: busy == null ? () => onToggle(selected) : null,
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l10n.provincePlannerAddButton),
                      ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Dark ink on light hues (mustard, sun), the theme's on-primary on the rest.
Color onHue(Color hue, AppColors colors) =>
    hue.computeLuminance() > 0.35 ? AppColors.light.textPrimary : colors.textOnPrimary;

/// The dark pill along the bottom: a count, a hint, and one sunny action.
class TripBar extends StatelessWidget {
  const TripBar({super.key, required this.title, required this.subtitle, required this.action, required this.onAction});

  final String title;
  final String subtitle;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 10, 10),
      decoration: BoxDecoration(color: colors.textPrimary, borderRadius: BorderRadius.circular(30)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: colors.scaffold),
                ),
                Text(subtitle, style: TextStyle(fontSize: 12.5, color: colors.scaffold.withValues(alpha: 0.78))),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: onAction,
            style: FilledButton.styleFrom(
              backgroundColor: colors.sun,
              foregroundColor: AppColors.light.textPrimary,
              elevation: 0,
            ),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: Text(action),
          ),
        ],
      ),
    );
  }
}
