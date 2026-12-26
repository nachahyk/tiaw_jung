import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:tiaw_jung/l10n/app_localizations.dart';
import 'package:tiaw_jung/src/core/widgets/illustrations.dart';
import 'package:tiaw_jung/src/core/widgets/tj_page_header.dart';
import 'package:tiaw_jung/src/routes/app_routes.dart';
import 'package:tiaw_jung/src/features/trips/presentation/controllers/trips_cubit.dart';
import 'package:tiaw_jung/src/features/trips/presentation/controllers/trips_state.dart';
import 'package:tiaw_jung/src/theme/app_colors.dart';

/// New trip: name, destination, dates. On success it opens the new trip
/// and goes straight on to picking regions on the province map.
class CreateTripPage extends StatefulWidget {
  const CreateTripPage({super.key});

  @override
  State<CreateTripPage> createState() => _CreateTripPageState();
}

class _CreateTripPageState extends State<CreateTripPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _destinationController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  String? _dateError;

  @override
  void dispose() {
    _nameController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final first = isStart
        ? now.subtract(const Duration(days: 365))
        : (_startDate ?? now.subtract(const Duration(days: 365)));
    var initial = (isStart ? _startDate : _endDate) ?? (isStart ? now : (_startDate ?? now));
    if (initial.isBefore(first)) initial = first;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (picked == null) return;
    setState(() {
      _dateError = null;
      if (isStart) {
        _startDate = picked;
        final end = _endDate;
        if (end != null && end.isBefore(picked)) _endDate = null;
      } else {
        _endDate = picked;
      }
    });
  }

  void _submit() {
    final l10n = AppLocalizations.of(context)!;
    final start = _startDate, end = _endDate;
    final datesOk = start == null || end == null || !end.isBefore(start);
    setState(() => _dateError = datesOk ? null : l10n.createTripEndBeforeStart);
    if (!_formKey.currentState!.validate() || !datesOk) return;
    context.read<TripsCubit>().createTrip(
      name: _nameController.text.trim(),
      destination: _destinationController.text.trim().isEmpty ? null : _destinationController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
    );
  }

  String _fmt(DateTime d) => MaterialLocalizations.of(context).formatMediumDate(d);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);

    return Scaffold(
      appBar: TjPageHeader(title: l10n.createTripTitle),
      body: BlocListener<TripsCubit, TripsState>(
        listenWhen: (previous, current) => previous.actionStatus != current.actionStatus,
        listener: (context, state) {
          if (state.actionStatus == TripsActionStatus.success && state.createdTrip != null) {
            final tripId = state.createdTrip!.id;
            context.read<TripsCubit>().resetActionStatus();
            final router = GoRouter.of(context);
            router.pushReplacement(AppRoutes.tripDetail(tripId));
            router.push(AppRoutes.provincePlanner(tripId));
          } else if (state.actionStatus == TripsActionStatus.failure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.actionError ?? l10n.commonSomethingWentWrong)));
            context.read<TripsCubit>().resetActionStatus();
          }
        },
        child: BlocBuilder<TripsCubit, TripsState>(
          builder: (context, state) {
            final isSaving = state.actionStatus == TripsActionStatus.saving;
            return SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    SizedBox(height: 96, child: CustomPaint(painter: SuitcasePainter(colors))),
                    const SizedBox(height: 14),
                    _Field(
                      label: l10n.createTripNameLabel,
                      child: TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        decoration: _bare(l10n.createTripNameHint, colors),
                        validator: (value) =>
                            (value == null || value.trim().isEmpty) ? l10n.createTripNameRequired : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Field(
                      label: l10n.createTripDestinationLabel,
                      child: TextFormField(
                        controller: _destinationController,
                        textCapitalization: TextCapitalization.words,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        decoration: _bare(l10n.createTripDestinationHint, colors),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _DateTile(
                            label: l10n.createTripStartDateLabel,
                            value: _startDate == null ? null : _fmt(_startDate!),
                            onTap: () => _pickDate(isStart: true),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _DateTile(
                            label: l10n.createTripEndDateLabel,
                            value: _endDate == null ? null : _fmt(_endDate!),
                            onTap: () => _pickDate(isStart: false),
                          ),
                        ),
                      ],
                    ),
                    if (_dateError != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                        child: Text(_dateError!, style: TextStyle(fontSize: 12.5, color: colors.terracotta)),
                      ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(color: colors.oliveTint, shape: BoxShape.circle),
                            child: Icon(Icons.group_add_outlined, color: colors.oliveInk, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.createTripWhoGoing,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                                ),
                                Text(
                                  l10n.createTripWhoGoingBody,
                                  style: TextStyle(fontSize: 12.5, color: colors.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: isSaving ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.terracotta,
                        minimumSize: const Size.fromHeight(56),
                        shadowColor: colors.terracotta.withValues(alpha: 0.45),
                      ),
                      iconAlignment: IconAlignment.end,
                      icon: isSaving
                          ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.arrow_forward_rounded),
                      label: Text(l10n.createTripSubmitButton),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// A field with no box of its own (the [_Field] around it is the box).
  /// The example text is faint and lighter, so it never reads as typed in.
  InputDecoration _bare(String hint, AppColors colors) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: colors.textFaint),
    isDense: true,
    filled: false,
    contentPadding: const EdgeInsets.only(top: 4, bottom: 2),
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
  );
}

/// A white rounded box with a small label over its field, as in the design.
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: colors.textMuted),
          ),
          child,
        ],
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({required this.label, required this.value, required this.onTap});

  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.of(context);
    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: colors.textMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value ?? l10n.createTripPickDate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: value == null ? colors.textFaint : colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.calendar_month_outlined, size: 20, color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
