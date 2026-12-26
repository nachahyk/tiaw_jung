import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:jung_studio_auth/jung_studio_auth.dart';

import 'package:tiaw_jung/l10n/app_localizations.dart';
import 'package:tiaw_jung/src/core/widgets/illustrations.dart';
import 'package:tiaw_jung/src/features/explore/domain/province_guide.dart';
import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';
import 'package:tiaw_jung/src/features/explore/presentation/trip_planning.dart';
import 'package:tiaw_jung/src/features/explore/presentation/widgets/place_card.dart';
import 'package:tiaw_jung/src/features/trips/domain/entities/trip.dart';
import 'package:tiaw_jung/src/features/trips/presentation/controllers/trips_cubit.dart';
import 'package:tiaw_jung/src/features/trips/presentation/controllers/trips_state.dart';
import 'package:tiaw_jung/src/routes/app_routes.dart';
import 'package:tiaw_jung/src/theme/app_colors.dart';

/// Tiaw Jung's home: a drawn Thai landscape, search, the next trip, regions
/// to explore, every trip the user belongs to, and places picked for them.
/// The dark bottom bar gets to the map, a new trip, joining one, and the
/// profile.
class TripsListPage extends StatefulWidget {
  const TripsListPage({super.key, this.today});

  /// "Next trip" is counted from this day. Tests pin it.
  final DateTime? today;

  /// The trip to put up front: the soonest one not yet over (an ongoing
  /// trip first), then undated ones; null when every trip is in the past.
  static Trip? nextTrip(List<Trip> trips, DateTime today) {
    final day = DateUtils.dateOnly(today);
    final open =
        trips.where((t) {
          final last = t.endDate ?? t.startDate;
          return last == null || !DateUtils.dateOnly(last).isBefore(day);
        }).toList()..sort((a, b) {
          final sa = a.startDate, sb = b.startDate;
          if (sa == null && sb == null) return 0;
          if (sa == null) return 1;
          if (sb == null) return -1;
          return sa.compareTo(sb);
        });
    return open.isEmpty ? null : open.first;
  }

  @override
  State<TripsListPage> createState() => _TripsListPageState();
}

class _TripsListPageState extends State<TripsListPage> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    context.read<TripsCubit>().loadTrips();
  }

  DateTime get _today => widget.today ?? DateTime.now();

  /// Region circles and the map buttons plan into a trip: the only one
  /// straight away, else the one picked from a sheet (the next trip first).
  /// With no trip yet they point the user at creating one.
  Future<void> _planIn(ThaiRegion? region) async {
    final trips = context.read<TripsCubit>().state.trips;
    final next = TripsListPage.nextTrip(trips, _today);
    final trip = trips.length <= 1
        ? (trips.isEmpty ? null : trips.first)
        : await _pickTrip([?next, ...trips.where((t) => t != next)]);
    if (!mounted) return;
    if (trip == null && trips.isNotEmpty) return; // sheet dismissed
    if (trip == null) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.homeCreateTripFirst),
            action: SnackBarAction(label: l10n.tripsCreateButton, onPressed: () => context.push(AppRoutes.createTrip)),
          ),
        );
      return;
    }
    context.push(AppRoutes.provincePlanner(trip.id, region: region?.name));
  }

  Future<Trip?> _pickTrip(List<Trip> trips) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    return showModalBottomSheet<Trip>(
      context: context,
      backgroundColor: colors.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.homePickTripTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)),
              const SizedBox(height: 12),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final trip in trips) _TripCard(trip: trip, onTap: () => Navigator.of(sheetContext).pop(trip)),
                  ],
                ),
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
    final auth = context.watch<AuthCubit>().state;
    final firstName = auth is AuthAuthenticated ? auth.user.fullName?.trim().split(' ').first : null;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => context.read<TripsCubit>().loadTrips(),
        child: BlocBuilder<TripsCubit, TripsState>(
          builder: (context, state) {
            final next = TripsListPage.nextTrip(state.trips, _today);
            final q = _query.trim().toLowerCase();
            final shown = q.isEmpty
                ? state.trips
                : state.trips
                      .where(
                        (t) => t.name.toLowerCase().contains(q) || (t.destination?.toLowerCase().contains(q) ?? false),
                      )
                      .toList();
            final places = q.isEmpty
                ? PlaceInfo.picked
                : [
                    for (final p in thaiProvinces)
                      if (p.nameEn.toLowerCase().contains(q) || p.nameTh.contains(q)) PlaceInfo(p),
                  ];
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 120),
              children: [
                _Hero(firstName: firstName),
                Transform.translate(
                  offset: const Offset(0, -26),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setState(() => _query = v),
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: l10n.homeSearchHint,
                              prefixIcon: const Icon(Icons.search_rounded),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(999),
                                borderSide: BorderSide(color: colors.card),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (next != null && q.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    child: _NextTripCard(trip: next, today: _today),
                  ),
                if (q.isEmpty) ...[
                  _SectionHeader(
                    title: l10n.homeExploreByRegion,
                    action: l10n.homeSeeMap,
                    onAction: () => _planIn(null),
                  ),
                  SizedBox(
                    height: 96,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: ThaiRegion.values.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, i) =>
                          _RegionCircle(region: ThaiRegion.values[i], onTap: () => _planIn(ThaiRegion.values[i])),
                    ),
                  ),
                ],
                _SectionHeader(
                  title: l10n.tripsTitle,
                  action: l10n.tripsJoinButton,
                  onAction: () => context.push(AppRoutes.joinTrip),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _TripsSection(state: state, trips: shown, searching: q.isNotEmpty),
                ),
                if (places.isNotEmpty) ...[
                  _SectionHeader(title: q.isEmpty ? l10n.homePickedForYou : l10n.homePlacesMatching),
                  SizedBox(
                    height: 150,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: places.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => SizedBox(
                        width: 160,
                        child: PlaceCard(
                          place: places[i],
                          artHeight: 80,
                          onTap: () => context.push(AppRoutes.place(places[i].province.nameEn)),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
      extendBody: true,
      bottomNavigationBar: _BottomBar(
        onMap: () => _planIn(null),
        onCreate: () => context.push(AppRoutes.createTrip),
        onJoin: () => context.push(AppRoutes.joinTrip),
        onProfile: () => context.push(AppRoutes.profile),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.firstName});

  final String? firstName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final ink = colors.textPrimary;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      child: SizedBox(
        height: 250 + top,
        child: Stack(
          children: [
            Positioned.fill(
              top: top + 30,
              child: CustomPaint(painter: ThaiScenePainter(colors)),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: top + 31,
              child: ColoredBox(color: colors.peach),
            ),
            Positioned(
              left: 16,
              right: 16,
              top: top + 12,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CircleIcon(
                    icon: Icons.arrow_back_rounded,
                    tooltip: l10n.navBackToSwitcher,
                    onTap: () => context.go('/'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          firstName == null || firstName!.isEmpty
                              ? l10n.homeGreeting
                              : l10n.homeGreetingName(firstName!),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: ink.withValues(alpha: 0.75),
                          ),
                        ),
                        Text(
                          l10n.homeTitle,
                          style: Theme.of(
                            context,
                          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, color: ink, height: 1.1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.card,
        shape: const CircleBorder(),
        elevation: 2,
        shadowColor: colors.textPrimary.withValues(alpha: 0.3),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 44, height: 44, child: Icon(icon, color: colors.textPrimary)),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
      child: Row(
        children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20))),
          if (action != null)
            TextButton(
              onPressed: onAction,
              child: Text(action!, style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
        ],
      ),
    );
  }
}

class _NextTripCard extends StatelessWidget {
  const _NextTripCard({required this.trip, required this.today});

  final Trip trip;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final start = trip.startDate, end = trip.endDate;
    final daysAway = start == null ? null : DateUtils.dateOnly(start).difference(DateUtils.dateOnly(today)).inDays;
    final eyebrow = daysAway == null
        ? l10n.homeNextTrip
        : daysAway > 0
        ? l10n.homeNextTripIn(daysAway)
        : l10n.homeTripNow;
    final details = [
      if (start != null)
        end == null
            ? TripPlanning.shortDate(start)
            : '${TripPlanning.shortDate(start)} – ${TripPlanning.shortDate(end)}',
      ?trip.destination,
    ].join(' · ');
    return Material(
      color: colors.primary,
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.tripDetail(trip.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: LandmarkArt(kind: LandmarkKind.chedi, color: colors.card, tint: colors.sun),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: colors.textOnPrimary.withValues(alpha: 0.8),
                      ),
                    ),
                    Text(
                      trip.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: colors.textOnPrimary, fontSize: 20),
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details,
                        style: TextStyle(fontSize: 13, color: colors.textOnPrimary.withValues(alpha: 0.85)),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.textOnPrimary),
            ],
          ),
        ),
      ),
    );
  }
}

class _RegionCircle extends StatelessWidget {
  const _RegionCircle({required this.region, required this.onTap});

  final ThaiRegion region;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final hue = region.color(colors);
    return Semantics(
      button: true,
      label: l10n.homeExploreRegion(region.label(l10n)),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: 70,
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.card, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: colors.textPrimary.withValues(alpha: 0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: LandmarkArt(
                    kind: RegionGuide.of(region).art,
                    color: hue,
                    tint: Color.alphaBlend(hue.withValues(alpha: 0.2), colors.card),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                region.label(l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: colors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripsSection extends StatelessWidget {
  const _TripsSection({required this.state, required this.trips, required this.searching});

  final TripsState state;
  final List<Trip> trips;
  final bool searching;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    if (state.status == TripsStatus.loading && state.trips.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.status == TripsStatus.error && state.trips.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(state.error ?? l10n.tripsLoadError, style: TextStyle(color: colors.textMuted)),
        ),
      );
    }
    if (trips.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(22)),
        child: Column(
          children: [
            SizedBox(height: 70, width: 100, child: CustomPaint(painter: SuitcasePainter(colors))),
            const SizedBox(height: 10),
            Text(
              searching ? l10n.homeNoTripsMatch : l10n.tripsEmptyTitle,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: colors.textPrimary),
            ),
            if (!searching) ...[
              const SizedBox(height: 4),
              Text(
                l10n.tripsEmptyBody,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: colors.textMuted),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => context.push(AppRoutes.createTrip),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.tripsCreateButton),
              ),
            ],
          ],
        ),
      );
    }
    return Column(children: [for (final trip in trips) _TripCard(trip: trip)]);
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip, this.onTap});

  final Trip trip;

  /// Defaults to opening the trip.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final start = trip.startDate, end = trip.endDate;
    final dates = start == null
        ? null
        : end == null
        ? TripPlanning.shortDate(start)
        : '${TripPlanning.shortDate(start)} – ${TripPlanning.shortDate(end)}';
    final hues = [colors.terracotta, colors.olive, colors.mustard, colors.primary, colors.teal, colors.clay];
    final hue = hues[trip.name.hashCode.abs() % hues.length];
    final kinds = [LandmarkKind.chedi, LandmarkKind.mountain, LandmarkKind.beach, LandmarkKind.roof];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: colors.card,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap ?? () => context.push(AppRoutes.tripDetail(trip.id)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: LandmarkArt(
                      kind: kinds[trip.id.hashCode.abs() % kinds.length],
                      color: hue,
                      tint: Color.alphaBlend(hue.withValues(alpha: 0.18), colors.card),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.name,
                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: colors.textPrimary),
                      ),
                      if (trip.destination != null || dates != null)
                        Text(
                          [?trip.destination, ?dates].join(' · '),
                          style: TextStyle(fontSize: 12.5, color: colors.textMuted),
                        ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: colors.inactive),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.onMap, required this.onCreate, required this.onJoin, required this.onProfile});

  final VoidCallback onMap;
  final VoidCallback onCreate;
  final VoidCallback onJoin;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final ink = colors.scaffold;
    Widget item(IconData icon, String label, VoidCallback? onTap, {bool active = false}) => Tooltip(
      message: label,
      child: Material(
        color: active ? colors.sun : Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(icon, color: active ? AppColors.light.textPrimary : ink, semanticLabel: label),
          ),
        ),
      ),
    );
    return SafeArea(
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          height: 80,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 66,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: colors.textPrimary,
                  borderRadius: BorderRadius.circular(33),
                  boxShadow: [
                    BoxShadow(
                      color: colors.textPrimary.withValues(alpha: 0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    item(Icons.home_rounded, l10n.homeNavHome, null, active: true),
                    item(Icons.map_outlined, l10n.homeOpenMap, onMap),
                    const SizedBox(width: 56),
                    item(Icons.group_add_outlined, l10n.tripsJoinButton, onJoin),
                    item(Icons.person_outline_rounded, l10n.profileTitle, onProfile),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: Tooltip(
                  message: l10n.tripsCreateButton,
                  child: Material(
                    color: colors.terracotta,
                    shape: CircleBorder(side: BorderSide(color: colors.scaffold, width: 5)),
                    elevation: 3,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onCreate,
                      child: SizedBox(
                        width: 62,
                        height: 62,
                        child: Icon(
                          Icons.add_rounded,
                          size: 30,
                          color: colors.textOnPrimary,
                          semanticLabel: l10n.tripsCreateButton,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
