import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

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

/// A trip, day by day: every day of the trip (and any day with a stop
/// outside it) in order, each with its stops sorted by time and a button to
/// add one to that day. Empty days stay visible so gaps in the plan show.
/// A stop opens its edit form; the bottom bar adds a stop or plans on the
/// province map, and the row under the header copies the join code.
///
/// `TripDetailCubit` (the trip + its members) and `ItineraryCubit` are both
/// scoped to this one trip, provided fresh per navigation by
/// `TiawJungModule`'s route builder.
class TripDetailPage extends StatefulWidget {
  const TripDetailPage({super.key, required this.tripId, this.shapesLoader, this.today});

  final String tripId;
  final Future<ProvinceShapes> Function(BuildContext context)? shapesLoader;

  /// Days before this are ticked as done. Tests pin it.
  final DateTime? today;

  @override
  State<TripDetailPage> createState() => _TripDetailPageState();
}

/// One day of the plan: its date and its stops in visiting order.
class PlanDay {
  const PlanDay(this.date, this.stops);

  final DateTime date;
  final List<ItineraryStop> stops;

  /// Every trip day from [trip]'s start to end, plus any other day that has
  /// a stop, oldest first. Stops sort by start time (untimed ones after),
  /// then by their saved order.
  static List<PlanDay> of(Trip? trip, List<ItineraryStop> stops) {
    final byDay = <DateTime, List<ItineraryStop>>{};
    final start = trip?.startDate, end = trip?.endDate;
    if (start != null && end != null && !end.isBefore(start)) {
      for (var d = DateUtils.dateOnly(start); !d.isAfter(end); d = DateUtils.addDaysToDate(d, 1)) {
        byDay[d] = [];
      }
    }
    for (final stop in stops) {
      (byDay[DateUtils.dateOnly(stop.dayDate)] ??= []).add(stop);
    }
    int minutes(ItineraryStop s) => s.startTime == null ? 24 * 60 : s.startTime!.hour * 60 + s.startTime!.minute;
    return [
      for (final day in byDay.keys.toList()..sort())
        PlanDay(
          day,
          byDay[day]!..sort((a, b) {
            final byTime = minutes(a).compareTo(minutes(b));
            return byTime != 0 ? byTime : a.sortOrder.compareTo(b.sortOrder);
          }),
        ),
    ];
  }
}

class _TripDetailPageState extends State<TripDetailPage> {
  Future<ProvinceShapes>? _shapes;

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
            if (trip != null) _InviteRow(code: trip.joinCode),
            Expanded(
              // Pull to refresh: the trip (members, dates) and its stops.
              child: RefreshIndicator(
                onRefresh: () => Future.wait([
                  context.read<TripDetailCubit>().loadTrip(widget.tripId),
                  context.read<ItineraryCubit>().loadStops(widget.tripId),
                ]),
                child: itineraryState.status == ItineraryStatus.loading && itineraryState.stops.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [SizedBox(height: 200, child: Center(child: CircularProgressIndicator()))],
                      )
                    : itineraryState.stops.isEmpty
                    ? _EmptyJourney(tripId: widget.tripId)
                    : FutureBuilder<ProvinceShapes>(
                        future: _shapes,
                        builder: (context, snapshot) => _DayList(
                          days: PlanDay.of(trip, itineraryState.stops),
                          trip: trip,
                          allStops: itineraryState.stops,
                          shapes: snapshot.data,
                          tripId: widget.tripId,
                          today: widget.today ?? DateTime.now(),
                        ),
                      ),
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

/// The join code, always one tap from the clipboard — inviting friends is
/// how a shared trip starts.
class _InviteRow extends StatelessWidget {
  const _InviteRow({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Material(
        color: colors.primaryTint,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            await Clipboard.setData(ClipboardData(text: code));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.tripDetailCodeCopied(code))));
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            child: Row(
              children: [
                Icon(Icons.group_add_outlined, size: 20, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${l10n.tripDetailInviteHint}  '),
                        TextSpan(
                          text: code,
                          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: colors.textPrimary),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: colors.textMuted),
                  ),
                ),
                Icon(Icons.copy_rounded, size: 16, color: colors.primary),
                const SizedBox(width: 4),
                Text(
                  l10n.tripDetailCopyCode,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: colors.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayList extends StatelessWidget {
  const _DayList({
    required this.days,
    required this.trip,
    required this.allStops,
    required this.shapes,
    required this.tripId,
    required this.today,
  });

  final List<PlanDay> days;
  final Trip? trip;
  final List<ItineraryStop> allStops;
  final ProvinceShapes? shapes;
  final String tripId;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: days.length,
      itemBuilder: (context, i) {
        final day = days[i];
        return _DaySection(
          day: day,
          dayNumber: TripPlanning.dayNumber(trip, allStops, day.date),
          shapes: shapes,
          past: day.date.isBefore(DateUtils.dateOnly(today)),
          isToday: DateUtils.isSameDay(day.date, today),
          onAdd: () => context.push(AppRoutes.stopNew(tripId, day: day.date)),
          onOpen: (stop) => context.push(AppRoutes.stopEdit(tripId, stop.id)),
        );
      },
    );
  }
}

class _DaySection extends StatelessWidget {
  const _DaySection({
    required this.day,
    required this.dayNumber,
    required this.shapes,
    required this.past,
    required this.isToday,
    required this.onAdd,
    required this.onOpen,
  });

  final PlanDay day;
  final int dayNumber;
  final ProvinceShapes? shapes;
  final bool past;
  final bool isToday;
  final VoidCallback onAdd;
  final ValueChanged<ItineraryStop> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat('EEE d MMM', locale).format(day.date);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isToday ? colors.sun : (past ? colors.border : colors.textPrimary),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.tripDetailDayNumber(dayNumber),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: isToday || past ? AppColors.light.textPrimary : colors.scaffold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  date,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: colors.textPrimary),
                ),
              ),
              if (past) ...[
                Semantics(
                  container: true,
                  label: l10n.journeyDone,
                  child: Icon(Icons.check_circle_rounded, size: 18, color: colors.primary),
                ),
                const SizedBox(width: 4),
              ],
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.tripDetailAddShort, semanticsLabel: l10n.tripDetailAddToDay(dayNumber)),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (day.stops.isEmpty)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onAdd,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border, width: 1.5),
                  ),
                  child: Text(l10n.tripDetailEmptyDay, style: TextStyle(fontSize: 13, color: colors.textMuted)),
                ),
              ),
            )
          else
            for (final stop in day.stops)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _StopRow(
                  stop: stop,
                  province: shapes?.provinceAt(stop.latitude, stop.longitude),
                  past: past,
                  onTap: () => onOpen(stop),
                ),
              ),
        ],
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({required this.stop, required this.province, required this.past, required this.onTap});

  final ItineraryStop stop;
  final ThaiProvince? province;
  final bool past;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final place = province == null ? null : PlaceInfo(province!);
    final time = stop.startTime;
    final where = province == null
        ? stop.address
        : (province!.localName(context) == stop.title
              ? province!.region.label(l10n)
              : '${province!.localName(context)} · ${province!.region.label(l10n)}');
    final detail = [?where, ?stop.note].join(' · ');
    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Opacity(
                    opacity: past ? 0.55 : 1,
                    child: LandmarkArt(
                      kind: place?.art ?? LandmarkKind.roof,
                      color: place?.artColor(colors) ?? colors.primary,
                      tint: place?.tint(colors) ?? colors.primaryTint,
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
                      stop.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: colors.textPrimary),
                    ),
                    if (detail.isNotEmpty)
                      Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, color: colors.textMuted),
                      ),
                  ],
                ),
              ),
              if (time != null) ...[
                const SizedBox(width: 8),
                Text(
                  time.format(context),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: colors.primary),
                ),
              ],
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, color: colors.inactive),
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
      physics: const AlwaysScrollableScrollPhysics(),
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
