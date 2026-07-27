import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invigil_app/core/database/seed_data.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/features/venues/data/venue_model.dart';
import 'package:invigil_app/features/venues/domain/venue_state.dart';
import 'package:invigil_app/features/venues/presentation/venue_form_modal.dart';
import 'package:invigil_app/features/venues/presentation/venues_providers.dart';

class VenuesScreen extends ConsumerWidget {
  const VenuesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final state = ref.watch(venuesProvider);

    return Scaffold(
      backgroundColor: colors.surfaceBackground,
      appBar: AppBar(
        title: Text(
          'Venues',
          style: AppTypography.bodyLg.copyWith(color: colors.headerContent),
        ),
        backgroundColor: colors.headerBackground,
        foregroundColor: colors.headerContent,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showVenueFormModal(context, ref),
        backgroundColor: colors.brandSecondary,
        foregroundColor: colors.textOnPrimary,
        child: const Icon(Icons.add),
      ),
      body: state.when(
        data: (s) => switch (s) {
          VenueInitial() ||
          VenueLoading() => const Center(child: CircularProgressIndicator()),
          VenueError(:final message) => _ErrorMessage(message: message),
          VenueLoaded(:final mainCampusVenues, :final abekaCampusVenues) =>
            _VenuesBody(
              mainCampusVenues: mainCampusVenues,
              abekaCampusVenues: abekaCampusVenues,
            ),
        },
        error: (e, _) => _ErrorMessage(message: e.toString()),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _VenuesBody extends ConsumerWidget {
  const _VenuesBody({
    required this.mainCampusVenues,
    required this.abekaCampusVenues,
  });

  final List<Venue> mainCampusVenues;
  final List<Venue> abekaCampusVenues;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (mainCampusVenues.isEmpty && abekaCampusVenues.isEmpty) {
      return const _EmptyVenues();
    }

    final mainSubs = _mainSubsections(mainCampusVenues);
    final abekaSubs = _abekaSubsections(abekaCampusVenues);

    return CustomScrollView(
      slivers: [
        if (mainCampusVenues.isNotEmpty) ...[
          _CampusHeaderSliver(title: mainCampus),
          for (final sub in mainSubs) ...[
            _SubsectionHeaderSliver(title: sub.title),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.space4,
                    index == 0 ? AppSpacing.space2 : AppSpacing.space1,
                    AppSpacing.space4,
                    AppSpacing.space1,
                  ),
                  child: _VenueTile(
                    venue: sub.venues[index],
                    onArchive: () => _confirmArchive(context, ref, sub.venues[index]),
                  ),
                ),
                childCount: sub.venues.length,
              ),
            ),
          ],
        ],
        if (abekaCampusVenues.isNotEmpty) ...[
          _CampusHeaderSliver(title: abekaCampus),
          for (final sub in abekaSubs) ...[
            _SubsectionHeaderSliver(title: sub.title),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.space4,
                    index == 0 ? AppSpacing.space2 : AppSpacing.space1,
                    AppSpacing.space4,
                    AppSpacing.space1,
                  ),
                  child: _VenueTile(
                    venue: sub.venues[index],
                    onArchive: () => _confirmArchive(context, ref, sub.venues[index]),
                  ),
                ),
                childCount: sub.venues.length,
              ),
            ),
          ],
        ],
        const SliverToBoxAdapter(
          child: SizedBox(height: AppSpacing.space7),
        ),
      ],
    );
  }

  List<({String title, List<Venue> venues})> _mainSubsections(List<Venue> main) {
    final out = <({String title, List<Venue> venues})>[];
    final nullBlock = main.where((v) => v.block == null).toList();
    if (nullBlock.isNotEmpty) {
      out.add((title: 'Eva Von Hirsch', venues: nullBlock));
    }
    final byBlock = <String, List<Venue>>{};
    for (final v in main.where((v) => v.block != null)) {
      byBlock.putIfAbsent(v.block!, () => []).add(v);
    }
    final keys = byBlock.keys.toList()..sort();
    for (final key in keys) {
      out.add((title: key, venues: byBlock[key]!));
    }
    return out;
  }

  List<({String title, List<Venue> venues})> _abekaSubsections(List<Venue> abeka) {
    final out = <({String title, List<Venue> venues})>[];
    final byBlock = <String?, List<Venue>>{};
    for (final v in abeka) {
      byBlock.putIfAbsent(v.block, () => []).add(v);
    }
    final keys = byBlock.keys.toList()
      ..sort((a, b) {
        if (a == null && b == null) return 0;
        if (a == null) return -1;
        if (b == null) return 1;
        return a.compareTo(b);
      });
    for (final key in keys) {
      out.add((title: key ?? 'General', venues: byBlock[key]!));
    }
    return out;
  }

  Future<void> _confirmArchive(
    BuildContext context,
    WidgetRef ref,
    Venue venue,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Archive venue'),
        content: Text(
          'Archive ${venue.name}? It will be removed from the Take Attendance dropdown.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(venuesProvider.notifier).archive(venue.id);
    }
  }
}

class _CampusHeaderSliver extends StatelessWidget {
  const _CampusHeaderSliver({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _CampusHeaderDelegate(title: title),
    );
  }
}

class _CampusHeaderDelegate extends SliverPersistentHeaderDelegate {
  _CampusHeaderDelegate({required this.title});

  final String title;

  @override
  double get minExtent => AppSpacing.space7;

  @override
  double get maxExtent => AppSpacing.space7;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceBackground,
        border: Border(bottom: BorderSide(color: colors.borderSubtle)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            title,
            style: AppTypography.bodyLg.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _CampusHeaderDelegate oldDelegate) {
    return oldDelegate.title != title;
  }
}

class _SubsectionHeaderSliver extends StatelessWidget {
  const _SubsectionHeaderSliver({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space4,
          AppSpacing.space4,
          AppSpacing.space2,
        ),
        child: Text(
          title,
          style: AppTypography.bodyMd.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _VenueTile extends StatelessWidget {
  const _VenueTile({required this.venue, required this.onArchive});

  final Venue venue;
  final Future<void> Function() onArchive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;

    return Dismissible(
      key: ValueKey(venue.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await onArchive();
        return false;
      },
      background: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.semanticError,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: AppSpacing.space5),
            child: Icon(Icons.archive_outlined, color: colors.textOnPrimary),
          ),
        ),
      ),
      child: Material(
        color: colors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      venue.name,
                      style: AppTypography.bodyLg.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    Text(
                      venue.campus,
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (venue.block != null) ...[
                const SizedBox(width: AppSpacing.space3),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.brandTertiary,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space2,
                      vertical: AppSpacing.space1,
                    ),
                    child: Text(
                      venue.block!,
                      style: AppTypography.caption.copyWith(
                        color: colors.textOnPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyVenues extends StatelessWidget {
  const _EmptyVenues();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    return Center(
      child: Text(
        'No venues found',
        style: AppTypography.bodyMd.copyWith(color: colors.textSecondary),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMd.copyWith(color: colors.semanticError),
        ),
      ),
    );
  }
}
