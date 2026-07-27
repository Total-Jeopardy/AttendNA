import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:invigil_app/core/database/seed_data.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/core/router/app_routes.dart';
import 'package:invigil_app/features/exam_periods/presentation/exam_periods_providers.dart';
import 'package:invigil_app/features/invigilators/data/invigilator_model.dart';
import 'package:invigil_app/features/sessions/presentation/take_attendance_providers.dart';
import 'package:invigil_app/features/venues/data/venue_model.dart';
import 'package:invigil_app/features/venues/presentation/venues_providers.dart';

class TakeAttendanceScreen extends ConsumerStatefulWidget {
  const TakeAttendanceScreen({super.key});

  @override
  ConsumerState<TakeAttendanceScreen> createState() =>
      _TakeAttendanceScreenState();
}

class _TakeAttendanceScreenState extends ConsumerState<TakeAttendanceScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final activePeriod = ref.watch(activeExamPeriodProvider);
    final stateAsync = ref.watch(takeAttendanceProvider);

    ref.listen<AsyncValue<TakeAttendanceState>>(takeAttendanceProvider, (
      prev,
      next,
    ) {
      final wasSaved = prev?.value?.isSaved == true;
      final s = next.value;
      if (!wasSaved &&
          s != null &&
          s.isSaved &&
          s.savedSessionId != null &&
          context.mounted) {
        context.push(AppRoutes.sessionDetailPath(s.savedSessionId!));
      }
    });

    return Scaffold(
      backgroundColor: colors.surfaceBackground,
      appBar: AppBar(
        title: Text(
          'Take Attendance',
          style: AppTypography.bodyLg.copyWith(color: colors.headerContent),
        ),
        backgroundColor: colors.headerBackground,
        foregroundColor: colors.headerContent,
      ),
      body: activePeriod.when(
        data: (period) {
          if (period == null) {
            return _NoActivePeriodBanner(colors: colors);
          }
          return stateAsync.when(
            data: (s) => _Body(
              examPeriodId: period.id,
              state: s,
              searchController: _searchController,
            ),
            error: (e, _) => Center(
              child: Text(
                e.toString(),
                style: AppTypography.bodyMd.copyWith(color: colors.semanticError),
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
          );
        },
        error: (e, _) => Center(child: Text(e.toString())),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _NoActivePeriodBanner extends StatelessWidget {
  const _NoActivePeriodBanner({required this.colors});

  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.semanticWarning.withValues(alpha: AppOpacity.warningContainer),
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: colors.semanticWarning),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Column(
                children: [
                  Text(
                    'No active exam period. Please create one first.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMd.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  FilledButton(
                    onPressed: () => context.go(AppRoutes.periods),
                    child: const Text('Go to Periods'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({
    required this.examPeriodId,
    required this.state,
    required this.searchController,
  });

  final String examPeriodId;
  final TakeAttendanceState state;
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final venueSelected = state.venueId != null;

    return Column(
      children: [
        _SessionHeader(
          state: state,
          onDateTap: () => _pickDate(context, ref),
          onSlot: (s) => ref.read(takeAttendanceProvider.notifier).setSlot(s),
          onVenueTap: () => _pickVenue(context, ref),
        ),
        if (venueSelected) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space4,
              AppSpacing.space2,
              AppSpacing.space4,
              AppSpacing.space2,
            ),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: 'Search invigilators',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (q) =>
                  ref.read(takeAttendanceProvider.notifier).search(q),
            ),
          ),
          Expanded(
            child: AnimatedOpacity(
              opacity: 1,
              duration: const Duration(milliseconds: 280),
              child: _InvigilatorList(state: state, ref: ref),
            ),
          ),
        ] else
          const Expanded(child: SizedBox.shrink()),
        if (venueSelected)
          _SaveFooter(
            state: state,
            examPeriodId: examPeriodId,
            colors: colors,
          ),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context, WidgetRef ref) async {
    final s = ref.read(takeAttendanceProvider).value;
    if (s == null) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: s.date,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      ref.read(takeAttendanceProvider.notifier).setDate(picked);
    }
  }

  Future<void> _pickVenue(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(venueRepositoryProvider);
    final grouped = await repo.getGrouped();
    if (!context.mounted) return;
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final selected = await showModalBottomSheet<Venue>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.92,
        builder: (ctx, scroll) => _VenuePickerSheet(
          venues: grouped,
          scrollController: scroll,
        ),
      ),
    );
    if (selected != null) {
      ref
          .read(takeAttendanceProvider.notifier)
          .selectVenue(selected.id, selected.name);
    }
  }
}

enum _CampusFilter { all, main, abeka }

class _VenuePickerSheet extends StatefulWidget {
  const _VenuePickerSheet({
    required this.venues,
    required this.scrollController,
  });

  final List<Venue> venues;
  final ScrollController scrollController;

  @override
  State<_VenuePickerSheet> createState() => _VenuePickerSheetState();
}

class _VenuePickerSheetState extends State<_VenuePickerSheet> {
  final TextEditingController _search = TextEditingController();
  _CampusFilter _campusFilter = _CampusFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Venue> get _afterCampus {
    switch (_campusFilter) {
      case _CampusFilter.all:
        return widget.venues;
      case _CampusFilter.main:
        return widget.venues.where((v) => v.campus == mainCampus).toList();
      case _CampusFilter.abeka:
        return widget.venues.where((v) => v.campus == abekaCampus).toList();
    }
  }

  List<Venue> get _filtered {
    final q = _search.text.trim().toLowerCase();
    var list = _afterCampus;
    if (q.isEmpty) return list;
    return list.where((v) {
      if (v.name.toLowerCase().contains(q)) return true;
      if (v.block?.toLowerCase().contains(q) == true) return true;
      return v.campus.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final filtered = _filtered;
    final main = filtered.where((v) => v.campus == mainCampus).toList();
    final abeka = filtered.where((v) => v.campus == abekaCampus).toList();

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.all(AppSpacing.space4),
      children: [
        Text(
          'Select venue',
          style: AppTypography.h3.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.space3),
        TextField(
          controller: _search,
          decoration: const InputDecoration(
            hintText: 'Search by name, block, or campus',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.space3),
        SegmentedButton<_CampusFilter>(
          segments: const [
            ButtonSegment(value: _CampusFilter.all, label: Text('All')),
            ButtonSegment(value: _CampusFilter.main, label: Text('Main')),
            ButtonSegment(value: _CampusFilter.abeka, label: Text('Abeka')),
          ],
          selected: {_campusFilter},
          onSelectionChanged: (s) => setState(() => _campusFilter = s.first),
        ),
        const SizedBox(height: AppSpacing.space4),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.space6),
            child: Text(
              'No venues match your filters.',
              style: AppTypography.bodyMd.copyWith(color: colors.textSecondary),
            ),
          ),
        if (main.isNotEmpty) ...[
          Text(
            mainCampus,
            style: AppTypography.bodyMd.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          ...main.map(
            (v) => ListTile(
              title: Text(v.name, style: AppTypography.bodyLg),
              subtitle: v.block != null
                  ? Text(v.block!, style: AppTypography.caption)
                  : null,
              onTap: () => Navigator.of(context).pop(v),
            ),
          ),
        ],
        if (abeka.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space3),
          Text(
            abekaCampus,
            style: AppTypography.bodyMd.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          ...abeka.map(
            (v) => ListTile(
              title: Text(v.name, style: AppTypography.bodyLg),
              subtitle: v.block != null
                  ? Text(v.block!, style: AppTypography.caption)
                  : null,
              onTap: () => Navigator.of(context).pop(v),
            ),
          ),
        ],
      ],
    );
  }
}

class _SessionHeader extends StatelessWidget {
  const _SessionHeader({
    required this.state,
    required this.onDateTap,
    required this.onSlot,
    required this.onVenueTap,
  });

  final TakeAttendanceState state;
  final VoidCallback onDateTap;
  final ValueChanged<String> onSlot;
  final VoidCallback onVenueTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;

    return Material(
      color: colors.surfaceCard,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Date', style: AppTypography.caption.copyWith(color: colors.textSecondary)),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: InkWell(
                    onTap: onDateTap,
                    child: Text(
                      _formatDate(state.date),
                      style: AppTypography.bodyLg.copyWith(
                        color: colors.brandPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space3),
            Text(
              'Slot',
              style: AppTypography.caption.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.space2),
            Row(
              children: [
                _SlotChip(
                  label: 'M',
                  selected: state.slot == 'morning',
                  isPredicted: state.predictedSlot == 'morning',
                  onTap: () => onSlot('morning'),
                ),
                const SizedBox(width: AppSpacing.space2),
                _SlotChip(
                  label: 'A',
                  selected: state.slot == 'afternoon',
                  isPredicted: state.predictedSlot == 'afternoon',
                  onTap: () => onSlot('afternoon'),
                ),
                const SizedBox(width: AppSpacing.space2),
                _SlotChip(
                  label: 'E',
                  selected: state.slot == 'evening',
                  isPredicted: state.predictedSlot == 'evening',
                  onTap: () => onSlot('evening'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Venue',
                  style: AppTypography.caption.copyWith(color: colors.textSecondary),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Material(
                    color: colors.surfaceInput,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    elevation: 1,
                    shadowColor: colors.borderSubtle.withValues(alpha: 0.35),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      onTap: onVenueTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space3,
                          vertical: AppSpacing.space2,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                state.venueName ?? 'Select venue',
                                style: AppTypography.bodyLg.copyWith(
                                  color: state.venueName != null
                                      ? colors.textPrimary
                                      : colors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: colors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (state.error != null) ...[
              const SizedBox(height: AppSpacing.space3),
              Text(
                state.error!,
                style: AppTypography.bodySm.copyWith(color: colors.semanticError),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day.toString().padLeft(2, '0')} ${m[d.month - 1]} ${d.year}';
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.label,
    required this.selected,
    required this.isPredicted,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isPredicted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: selected
              ? colors.brandSecondary.withValues(alpha: AppOpacity.selectionFill)
              : colors.surfaceInput,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadii.md),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(
                  color: selected ? colors.brandSecondary : colors.borderSubtle,
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space4,
                vertical: AppSpacing.space2,
              ),
              child: Text(
                label,
                style: AppTypography.bodyMd.copyWith(
                  color: selected ? colors.brandPrimary : colors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space1),
        if (isPredicted)
          Container(
            width: AppSpacing.space2,
            height: AppSpacing.space2,
            decoration: BoxDecoration(
              color: colors.brandSecondary,
              shape: BoxShape.circle,
            ),
          )
        else
          const SizedBox(height: AppSpacing.space2),
      ],
    );
  }
}

List<Invigilator> _markedInTierOrder(TakeAttendanceState state) {
  final out = <Invigilator>[];
  for (final i in state.tier1) {
    if (state.markedIds.contains(i.id)) out.add(i);
  }
  for (final i in state.tier2) {
    if (state.markedIds.contains(i.id)) out.add(i);
  }
  for (final i in state.tier3) {
    if (state.markedIds.contains(i.id)) out.add(i);
  }
  return out;
}

int _invTier(Invigilator inv, TakeAttendanceState state) {
  if (state.tier1.any((e) => e.id == inv.id)) return 1;
  if (state.tier2.any((e) => e.id == inv.id)) return 2;
  return 3;
}

class _InvigilatorList extends StatelessWidget {
  const _InvigilatorList({required this.state, required this.ref});

  final TakeAttendanceState state;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final marked = _markedInTierOrder(state);
    final t1u =
        state.tier1.where((i) => !state.markedIds.contains(i.id)).toList();
    final t2u =
        state.tier2.where((i) => !state.markedIds.contains(i.id)).toList();
    final t3u =
        state.tier3.where((i) => !state.markedIds.contains(i.id)).toList();
    final showMarkAll = t1u.length >= 3;

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.space6),
      children: [
        if (marked.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
            child: Text(
              'Marked',
              style: AppTypography.bodyMd.copyWith(
                color: colors.semanticSuccess,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ...marked.map(
            (i) => _InvTile(
              inv: i,
              tier: _invTier(i, state),
              state: state,
              ref: ref,
            ),
          ),
        ],
        if (t1u.isNotEmpty) ...[
          if (marked.isNotEmpty) const SizedBox(height: AppSpacing.space3),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
            child: Text(
              'Frequent here',
              style: AppTypography.bodyMd.copyWith(
                color: colors.brandSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (showMarkAll)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space4,
                AppSpacing.space2,
                AppSpacing.space4,
                AppSpacing.space2,
              ),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: colors.brandSecondary,
                  foregroundColor: colors.textOnPrimary,
                ),
                onPressed: () =>
                    ref.read(takeAttendanceProvider.notifier).markAllTier1(),
                child: const Text('Mark All Suggested'),
              ),
            ),
          ...t1u.map(
            (i) => _InvTile(inv: i, tier: 1, state: state, ref: ref),
          ),
        ],
        if (t2u.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space3),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
            child: Text(
              'Sometimes here',
              style: AppTypography.bodyMd.copyWith(
                color: colors.semanticWarning,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ...t2u.map(
            (i) => _InvTile(inv: i, tier: 2, state: state, ref: ref),
          ),
        ],
        if (t3u.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space3),
          ...t3u.map(
            (i) => _InvTile(inv: i, tier: 3, state: state, ref: ref),
          ),
        ],
      ],
    );
  }
}

class _InvTile extends StatelessWidget {
  const _InvTile({
    required this.inv,
    required this.tier,
    required this.state,
    required this.ref,
  });

  final Invigilator inv;
  final int tier;
  final TakeAttendanceState state;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final marked = state.markedIds.contains(inv.id);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space1,
        AppSpacing.space4,
        AppSpacing.space1,
      ),
           child: Material(
        color: marked ? colors.presentTile : colors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        elevation: 1,
        shadowColor: colors.borderSubtle.withValues(alpha: 0.4),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          onTap: () =>
              ref.read(takeAttendanceProvider.notifier).toggleMark(inv.id),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Row(
              children: [
                if (marked)
                  Icon(Icons.check_circle, color: colors.semanticSuccess),
                if (marked) const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        inv.fullName,
                        style: AppTypography.bodyLg.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        inv.designation,
                        style: AppTypography.bodySm.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (tier == 1 || tier == 2)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: tier == 1
                          ? colors.brandSecondary
                              .withValues(alpha: AppOpacity.selectionFill)
                          : colors.semanticWarning
                              .withValues(alpha: AppOpacity.selectionFill),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space2,
                        vertical: AppSpacing.space1,
                      ),
                      child: Text(
                        tier == 1 ? 'Frequent' : 'Sometimes',
                        style: AppTypography.caption.copyWith(
                          color: tier == 1
                              ? colors.brandSecondary
                              : colors.semanticWarning,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SaveFooter extends ConsumerWidget {
  const _SaveFooter({
    required this.state,
    required this.examPeriodId,
    required this.colors,
  });

  final TakeAttendanceState state;
  final String examPeriodId;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canSave = state.venueId != null &&
        state.markedIds.isNotEmpty &&
        !state.isSaving;
    final slotLabel = _slotLabel(state.slot);

    return SafeArea(
      top: false,
      child: Material(
        elevation: 8,
        color: colors.surfaceCard,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${state.markedIds.length} marked present',
                style: AppTypography.bodySm.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.space3),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.brandSecondary,
                    foregroundColor: colors.textOnPrimary,
                  ),
                  onPressed: canSave
                      ? () => _confirmSave(
                          context,
                          ref,
                          examPeriodId,
                          state.venueName!,
                          slotLabel,
                          state,
                        )
                      : null,
                  child: state.isSaving
                      ? const SizedBox(
                          height: AppSpacing.space5,
                          width: AppSpacing.space5,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Session'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSave(
    BuildContext context,
    WidgetRef ref,
    String examPeriodId,
    String venueName,
    String slotLabel,
    TakeAttendanceState state,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save session'),
        content: Text(
          'Save session for $venueName, $slotLabel, ${_fmt(state.date)}? '
          '${state.markedIds.length} invigilators marked present.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await ref.read(takeAttendanceProvider.notifier).saveSession(examPeriodId);
    }
  }

  String _slotLabel(String slot) => switch (slot) {
    'morning' => 'Morning',
    'afternoon' => 'Afternoon',
    'evening' => 'Evening',
    _ => slot,
  };

  String _fmt(DateTime d) {
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day.toString().padLeft(2, '0')} ${m[d.month - 1]} ${d.year}';
  }
}
