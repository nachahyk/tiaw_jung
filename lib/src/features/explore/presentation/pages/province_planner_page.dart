import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:tiaw_jung/l10n/app_localizations.dart';
import 'package:tiaw_jung/src/core/widgets/tj_page_header.dart';
import 'package:tiaw_jung/src/features/explore/data/province_shapes.dart';
import 'package:tiaw_jung/src/features/explore/domain/thai_provinces.dart';
import 'package:tiaw_jung/src/features/explore/presentation/widgets/thailand_map.dart';
import 'package:tiaw_jung/src/features/itinerary/domain/entities/itinerary_stop.dart';
import 'package:tiaw_jung/src/features/itinerary/presentation/controllers/itinerary_cubit.dart';
import 'package:tiaw_jung/src/features/itinerary/presentation/controllers/itinerary_state.dart';
import 'package:tiaw_jung/src/features/trips/presentation/controllers/trip_detail_cubit.dart';
import 'package:tiaw_jung/src/theme/app_colors.dart';

/// Plan a trip from a map of Thailand: pick a region first, then tap any
/// of its provinces (on the map or in the chip row) and add it to the trip
/// as an itinerary stop on a chosen day.
///
/// Lives inside the trip-detail ShellRoute, so the stop lands in the very
/// same `ItineraryCubit` the trip page is showing.
class ProvincePlannerPage extends StatefulWidget {
  const ProvincePlannerPage({super.key, required this.tripId, this.shapesLoader});

  final String tripId;

  /// Overrides where outlines come from — tests pass parsed fixtures.
  final Future<ProvinceShapes> Function(BuildContext context)? shapesLoader;

  @override
  State<ProvincePlannerPage> createState() => _ProvincePlannerPageState();
}

class _ProvincePlannerPageState extends State<ProvincePlannerPage> {
  Future<ProvinceShapes>? _shapes;
  ThaiRegion? _region;
  ThaiProvince? _selected;
  ThaiProvince? _adding;
  DateTime? _addingDay;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _shapes ??= widget.shapesLoader?.call(context) ?? ProvinceShapes.load(DefaultAssetBundle.of(context));
  }

  void _pickRegion(ThaiRegion? region) => setState(() {
    _region = region;
    _selected = null;
  });

  /// Step 1: a tap picks the province's region. Step 2: a tap picks the
  /// province — even one in a neighbouring region, which moves there too.
  void _onMapTap(ThaiProvince province) => setState(() {
    if (_region == null) {
      _region = province.region;
      _selected = null;
    } else {
      _region = province.region;
      _selected = province;
    }
  });

  Set<String> _inTrip(List<ItineraryStop> stops, ProvinceShapes shapes) {
    final names = <String>{};
    for (final stop in stops) {
      final lat = stop.latitude, lng = stop.longitude;
      if (lat == null || lng == null) continue;
      for (final province in thaiProvinces) {
        final shape = shapes.byName[province.nameEn];
        if (shape == null) continue;
        final p = ProvinceShapes.project(lng, lat);
        if (shape.bounds.contains(p) && shape.path.contains(p)) {
          names.add(province.nameEn);
          break;
        }
      }
    }
    return names;
  }

  /// Suggest the day after the last planned stop (within the trip's dates),
  /// else the trip's first day, else today.
  DateTime _suggestedDay() {
    final trip = context.read<TripDetailCubit>().state.trip;
    final stops = context.read<ItineraryCubit>().state.stops;
    DateTime day;
    if (stops.isNotEmpty) {
      final last = stops.map((s) => s.dayDate).reduce((a, b) => a.isAfter(b) ? a : b);
      day = DateUtils.dateOnly(last).add(const Duration(days: 1));
    } else {
      day = DateUtils.dateOnly(trip?.startDate ?? DateTime.now());
    }
    final end = trip?.endDate;
    if (end != null && day.isAfter(end)) day = DateUtils.dateOnly(end);
    return day;
  }

  Future<void> _addToTrip(ThaiProvince province, ProvinceShapes shapes) async {
    final l10n = AppLocalizations.of(context)!;
    final trip = context.read<TripDetailCubit>().state.trip;
    final initial = _suggestedDay();
    final now = DateTime.now();
    final first = trip?.startDate ?? now.subtract(const Duration(days: 365));
    final last = trip?.endDate ?? now.add(const Duration(days: 365 * 2));
    final day = await showDatePicker(
      context: context,
      helpText: l10n.provincePlannerPickDay(province.localName(context)),
      initialDate: initial.isBefore(first) ? first : (initial.isAfter(last) ? last : initial),
      firstDate: first.isAfter(last) ? last : first,
      lastDate: last,
    );
    if (day == null || !mounted) return;
    final (lat, lng) = ProvinceShapes.unproject(shapes.byName[province.nameEn]!.center);
    setState(() {
      _adding = province;
      _addingDay = day;
    });
    context.read<ItineraryCubit>().addStop(
      ItineraryStop(
        id: '',
        tripId: widget.tripId,
        dayDate: day,
        title: province.localName(context),
        address: '${province.localName(context)} · ${province.region.label(l10n)}',
        latitude: double.parse(lat.toStringAsFixed(5)),
        longitude: double.parse(lng.toStringAsFixed(5)),
        sortOrder: 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);

    return Scaffold(
      appBar: TjPageHeader(title: l10n.provincePlannerTitle),
      body: BlocListener<ItineraryCubit, ItineraryState>(
        listenWhen: (previous, current) => _adding != null && previous.actionStatus != current.actionStatus,
        listener: (context, state) {
          final province = _adding;
          if (province == null) return;
          if (state.actionStatus == ItineraryActionStatus.success) {
            final day = _addingDay!;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.provincePlannerAdded(province.localName(context), '${day.day}/${day.month}')),
              ),
            );
          } else if (state.actionStatus == ItineraryActionStatus.failure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.actionError ?? l10n.commonSomethingWentWrong)));
          } else {
            return;
          }
          setState(() => _adding = null);
          context.read<ItineraryCubit>().resetActionStatus();
        },
        child: FutureBuilder<ProvinceShapes>(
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
            final inTrip = _inTrip(stops, shapes);
            return SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _StepHeader(region: _region, onAllRegions: () => _pickRegion(null)),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.card,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: colors.border),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Semantics(
                            label: l10n.provincePlannerMapLabel,
                            child: ThailandMap(
                              shapes: shapes,
                              region: _region,
                              selected: _selected,
                              inTrip: inTrip,
                              onTapProvince: _onMapTap,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: _region == null
                        ? _RegionPicker(onPick: _pickRegion)
                        : _ProvincePicker(
                            region: _region!,
                            selected: _selected,
                            inTrip: inTrip,
                            isSaving: _adding != null,
                            onPick: (p) => setState(() => _selected = p),
                            onAdd: (p) => _addToTrip(p, shapes),
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.region, required this.onAllRegions});

  final ThaiRegion? region;
  final VoidCallback onAllRegions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final region = this.region;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 12),
      child: Row(
        children: [
          _StepDot(number: region == null ? 1 : 2, color: region?.color(colors) ?? colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              region == null ? l10n.provincePlannerStepRegion : l10n.provincePlannerStepProvince(region.label(l10n)),
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: colors.textPrimary),
            ),
          ),
          if (region != null)
            TextButton.icon(
              onPressed: onAllRegions,
              icon: const Icon(Icons.zoom_out_map, size: 18),
              label: Text(l10n.provincePlannerAllRegions),
            ),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.number, required this.color});

  final int number;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Text(
        '$number',
        style: TextStyle(fontWeight: FontWeight.w800, color: colors.textOnPrimary),
      ),
    );
  }
}

class _RegionPicker extends StatelessWidget {
  const _RegionPicker({required this.onPick});

  final ValueChanged<ThaiRegion> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.provincePlannerRegionHint, style: TextStyle(fontSize: 12.5, color: colors.textMuted)),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 3.2,
            children: [
              for (final region in ThaiRegion.values)
                _RegionTile(
                  region: region,
                  count: thaiProvinces.where((p) => p.region == region).length,
                  onTap: () => onPick(region),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RegionTile extends StatelessWidget {
  const _RegionTile({required this.region, required this.count, required this.onTap});

  final ThaiRegion region;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final hue = region.color(colors);
    return Material(
      color: Color.alphaBlend(hue.withValues(alpha: 0.14), colors.card),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: hue.withValues(alpha: 0.45)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: hue, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      region.label(l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: colors.textPrimary),
                    ),
                    Text(
                      l10n.provincePlannerProvinceCount(count),
                      maxLines: 1,
                      style: TextStyle(fontSize: 11, color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 18, color: hue),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProvincePicker extends StatelessWidget {
  const _ProvincePicker({
    required this.region,
    required this.selected,
    required this.inTrip,
    required this.isSaving,
    required this.onPick,
    required this.onAdd,
  });

  final ThaiRegion region;
  final ThaiProvince? selected;
  final Set<String> inTrip;
  final bool isSaving;
  final ValueChanged<ThaiProvince> onPick;
  final ValueChanged<ThaiProvince> onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final hue = region.color(colors);
    final provinces = [
      for (final p in thaiProvinces)
        if (p.region == region) p,
    ]..sort((a, b) => a.localName(context).compareTo(b.localName(context)));
    final selected = this.selected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: provinces.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final p = provinces[i];
              final isOn = p == selected;
              return ChoiceChip(
                selected: isOn,
                onSelected: (_) => onPick(p),
                showCheckmark: false,
                avatar: inTrip.contains(p.nameEn)
                    ? Icon(Icons.place, size: 16, color: isOn ? colors.textOnPrimary : hue)
                    : null,
                label: Text(p.localName(context)),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: isOn ? colors.textOnPrimary : colors.textPrimary,
                ),
                selectedColor: hue,
                backgroundColor: colors.card,
                side: BorderSide(color: isOn ? hue : colors.border),
                shape: const StadiumBorder(),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: selected == null
              ? Text(l10n.provincePlannerTapHint, style: TextStyle(fontSize: 12.5, color: colors.textMuted))
              : _ProvinceCard(
                  province: selected,
                  inTrip: inTrip.contains(selected.nameEn),
                  isSaving: isSaving,
                  onAdd: () => onAdd(selected),
                ),
        ),
      ],
    );
  }
}

class _ProvinceCard extends StatelessWidget {
  const _ProvinceCard({required this.province, required this.inTrip, required this.isSaving, required this.onAdd});

  final ThaiProvince province;
  final bool inTrip;
  final bool isSaving;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    final hue = province.region.color(colors);
    final isThai = Localizations.localeOf(context).languageCode == 'th';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(color: colors.textPrimary.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Color.alphaBlend(hue.withValues(alpha: 0.18), colors.card),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.location_city, color: hue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  province.localName(context),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: colors.textPrimary),
                ),
                Text(
                  [isThai ? province.nameEn : province.nameTh, if (inTrip) l10n.provincePlannerInTrip].join(' · '),
                  style: TextStyle(fontSize: 12, color: colors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: isSaving ? null : onAdd,
            icon: isSaving
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.add, size: 18),
            label: Text(l10n.provincePlannerAddButton),
          ),
        ],
      ),
    );
  }
}
