import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/core/router/app_routes.dart';
import 'package:invigil_app/features/exam_periods/presentation/exam_periods_providers.dart';
import 'package:invigil_app/features/sessions/data/session_model.dart';
import 'package:invigil_app/features/sessions/domain/session_state.dart';
import 'package:invigil_app/features/sessions/presentation/sessions_list_providers.dart';
import 'package:invigil_app/features/sessions/presentation/sessions_repository_providers.dart';
import 'package:invigil_app/features/venues/data/venue_model.dart';
import 'package:invigil_app/features/venues/presentation/venues_providers.dart';

class SessionsListScreen extends ConsumerStatefulWidget {
  const SessionsListScreen({super.key});

  @override
  ConsumerState<SessionsListScreen> createState() => _SessionsListScreenState();
}

class _SessionsListScreenState extends ConsumerState<SessionsListScreen> {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final activePeriod = ref.watch(activeExamPeriodProvider);
    final listState = ref.watch(sessionsListProvider);

    return Scaffold(
      backgroundColor: colors.surfaceBackground,
      appBar: AppBar(
        backgroundColor: colors.headerBackground,
        foregroundColor: colors.headerContent,
        title: Text(
          'Sessions',
          style: AppTypography.bodyLg.copyWith(color: colors.headerContent),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(context, ref),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go(AppRoutes.takeAttendance),
        backgroundColor: colors.brandSecondary,
        foregroundColor: colors.textOnPrimary,
        child: const Icon(Icons.add),
      ),
      body: activePeriod.when(
        data: (period) {
          if (period == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space5),
                child: Text(
                  'No active exam period.',
                  style: AppTypography.bodyMd.copyWith(color: colors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return listState.when(
            data: (s) => switch (s) {
              SessionListInitial() ||
              SessionListLoading() => const Center(child: CircularProgressIndicator()),
              SessionListError(:final message) => Center(
                child: Text(
                  message,
                  style: AppTypography.bodyMd.copyWith(color: colors.semanticError),
                ),
              ),
              SessionListLoaded(:final sessions) =>
                sessions.isEmpty
                    ? Center(
                        child: Text(
                          'No sessions recorded yet',
                          style: AppTypography.bodyMd.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      )
                    : _SessionsListBody(sessions: sessions),
            },
            error: (e, _) => Center(child: Text(e.toString())),
            loading: () => const Center(child: CircularProgressIndicator()),
          );
        },
        error: (e, _) => Center(child: Text(e.toString())),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Future<void> _showFilterSheet(BuildContext context, WidgetRef ref) async {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('All slots'),
              onTap: () {
                ref.read(sessionsListProvider.notifier).setSlotFilter(null);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('Morning'),
              onTap: () {
                ref.read(sessionsListProvider.notifier).setSlotFilter('morning');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('Afternoon'),
              onTap: () {
                ref
                    .read(sessionsListProvider.notifier)
                    .setSlotFilter('afternoon');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('Evening'),
              onTap: () {
                ref.read(sessionsListProvider.notifier).setSlotFilter('evening');
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionsListBody extends ConsumerWidget {
  const _SessionsListBody({required this.sessions});

  final List<Session> sessions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final byDate = <String, List<Session>>{};
    for (final s in sessions) {
      final key = _dateKey(s.date);
      byDate.putIfAbsent(key, () => []).add(s);
    }
    final keys = byDate.keys.toList()..sort((a, b) => b.compareTo(a));

    return FutureBuilder<Map<String, int>>(
      future: ref
          .read(sessionRepositoryProvider)
          .presentCountsForSessions(sessions.map((e) => e.id).toList()),
      builder: (context, snapshot) {
        final counts = snapshot.data ?? {};
        return CustomScrollView(
          slivers: [
            for (final dateKey in keys) ...[
              SliverPersistentHeader(
                pinned: true,
                delegate: _DateHeaderDelegate(title: _formatDateHeader(dateKey)),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final session = byDate[dateKey]![index];
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.space4,
                        AppSpacing.space1,
                        AppSpacing.space4,
                        AppSpacing.space1,
                      ),
                      child: _SessionCard(
                        session: session,
                        presentCount: counts[session.id] ?? 0,
                      ),
                    );
                  },
                  childCount: byDate[dateKey]!.length,
                ),
              ),
            ],
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.space8),
            ),
          ],
        );
      },
    );
  }

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _formatDateHeader(String ymd) {
    final parts = ymd.split('-');
    if (parts.length != 3) return ymd;
    final d = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }
}

class _DateHeaderDelegate extends SliverPersistentHeaderDelegate {
  _DateHeaderDelegate({required this.title});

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
            style: AppTypography.bodyMd.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _DateHeaderDelegate oldDelegate) {
    return oldDelegate.title != title;
  }
}

class _SessionCard extends ConsumerWidget {
  const _SessionCard({required this.session, required this.presentCount});

  final Session session;
  final int presentCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final repo = ref.watch(venueRepositoryProvider);

    return FutureBuilder<Venue?>(
      future: repo.getById(session.venueId),
      builder: (context, snap) {
        final venueName = snap.data?.name ?? 'Venue';
        return Material(
          color: colors.surfaceCard,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            onTap: () => context.push(AppRoutes.sessionDetailPath(session.id)),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SyncDot(session: session, colors: colors),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          venueName,
                          style: AppTypography.bodyLg.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        Row(
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.brandSecondary.withValues(alpha: AppOpacity.selectionFill),
                                borderRadius: BorderRadius.circular(AppRadii.pill),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.space2,
                                  vertical: AppSpacing.space1,
                                ),
                                child: Text(
                                  _slotShort(session.slot),
                                  style: AppTypography.caption.copyWith(
                                    color: colors.brandSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.space3),
                            Text(
                              '$presentCount present',
                              style: AppTypography.bodySm.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        Text(
                          session.recordedByDevice,
                          style: AppTypography.caption.copyWith(
                            color: colors.textSecondary,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _slotShort(String slot) => switch (slot) {
    'morning' => 'M',
    'afternoon' => 'A',
    'evening' => 'E',
    _ => '?',
  };
}

class _SyncDot extends StatelessWidget {
  const _SyncDot({required this.session, required this.colors});

  final Session session;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final Color c;
    if (session.syncedAt != null) {
      c = colors.syncSynced;
    } else if (session.savedAt != null) {
      c = colors.syncPending;
    } else {
      c = colors.textDisabled;
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.space1),
      child: Container(
        width: AppSpacing.space2,
        height: AppSpacing.space2,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      ),
    );
  }
}
