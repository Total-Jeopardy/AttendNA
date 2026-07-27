import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:invigil_app/core/components/faculty_chip.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/core/router/app_routes.dart';
import 'package:invigil_app/features/invigilators/data/invigilator_model.dart';
import 'package:invigil_app/features/invigilators/domain/invigilator_state.dart';
import 'package:invigil_app/features/invigilators/presentation/invigilator_form_modal.dart';
import 'package:invigil_app/features/invigilators/presentation/invigilators_providers.dart';

class InvigilatorsScreen extends ConsumerStatefulWidget {
  const InvigilatorsScreen({super.key});

  @override
  ConsumerState<InvigilatorsScreen> createState() => _InvigilatorsScreenState();
}

class _InvigilatorsScreenState extends ConsumerState<InvigilatorsScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchOpen = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final invigilatorsState = ref.watch(invigilatorsProvider);

    return Scaffold(
      backgroundColor: colors.surfaceBackground,
      appBar: AppBar(
        backgroundColor: colors.headerBackground,
        foregroundColor: colors.headerContent,
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _isSearchOpen
              ? TextField(
                  key: const ValueKey('invigilator-search'),
                  controller: _searchController,
                  autofocus: true,
                  style: AppTypography.bodyMd.copyWith(
                    color: colors.headerContent,
                  ),
                  cursorColor: colors.headerContent,
                  decoration: InputDecoration(
                    hintText: 'Search people',
                    hintStyle: AppTypography.bodyMd.copyWith(
                      color: colors.headerContent.withValues(alpha: AppOpacity.headerMuted),
                    ),
                    border: InputBorder.none,
                  ),
                  onChanged: (value) {
                    unawaited(
                      ref.read(invigilatorsProvider.notifier).search(value),
                    );
                  },
                )
              : Text(
                  'Invigilators',
                  key: const ValueKey('invigilator-title'),
                  style: AppTypography.bodyLg.copyWith(
                    color: colors.headerContent,
                  ),
                ),
        ),
        actions: [
          IconButton(
            tooltip: _isSearchOpen ? 'Close search' : 'Search',
            icon: Icon(_isSearchOpen ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showInvigilatorFormModal(context, ref),
        backgroundColor: colors.brandSecondary,
        foregroundColor: colors.textOnPrimary,
        child: const Icon(Icons.add),
      ),
      body: invigilatorsState.when(
        data: (state) => _InvigilatorContent(state: state),
        error: (error, stackTrace) => _ErrorState(message: error.toString()),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  void _toggleSearch() {
    setState(() {
      _isSearchOpen = !_isSearchOpen;
      if (!_isSearchOpen) {
        _searchController.clear();
        unawaited(ref.read(invigilatorsProvider.notifier).search(''));
      }
    });
  }
}

class _InvigilatorContent extends ConsumerWidget {
  const _InvigilatorContent({required this.state});

  final InvigilatorState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (state) {
      InvigilatorInitial() ||
      InvigilatorLoading() => const Center(child: CircularProgressIndicator()),
      InvigilatorError(:final message) => _ErrorState(message: message),
      InvigilatorLoaded(
        :final seniors,
        :final assistants,
        :final supportStaff,
      ) =>
        seniors.isEmpty && assistants.isEmpty && supportStaff.isEmpty
            ? const _EmptyState()
            : CustomScrollView(
                slivers: [
                  _InvigilatorSection(
                    title: 'Senior Members',
                    invigilators: seniors,
                  ),
                  _InvigilatorSection(
                    title: 'Invigilation Assistants',
                    invigilators: assistants,
                  ),
                  _InvigilatorSection(
                    title: 'Invigilation Support Staff',
                    invigilators: supportStaff,
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.space7),
                  ),
                ],
              ),
    };
  }
}

class _InvigilatorSection extends StatelessWidget {
  const _InvigilatorSection({required this.title, required this.invigilators});

  final String title;
  final List<Invigilator> invigilators;

  @override
  Widget build(BuildContext context) {
    if (invigilators.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _SectionHeaderDelegate(
            title: '$title (${invigilators.length})',
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final invigilator = invigilators[index];
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.space4,
                index == 0 ? AppSpacing.space2 : AppSpacing.space1,
                AppSpacing.space4,
                AppSpacing.space1,
              ),
              child: _InvigilatorTile(invigilator: invigilator),
            );
          }, childCount: invigilators.length),
        ),
      ],
    );
  }
}

class _InvigilatorTile extends ConsumerWidget {
  const _InvigilatorTile({required this.invigilator});

  final Invigilator invigilator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;

    return Dismissible(
      key: ValueKey(invigilator.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        await _confirmSoftDelete(context, ref);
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
            child: Icon(Icons.delete_outline, color: colors.textOnPrimary),
          ),
        ),
      ),
      child: Material(
        color: colors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.md),
          onTap: () =>
              context.push(AppRoutes.invigilatorDetailPath(invigilator.id)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        invigilator.fullName,
                        style: AppTypography.bodyLg.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space1),
                      Text(
                        invigilator.designation,
                        style: AppTypography.bodySm.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (invigilator.faculty != null) ...[
                  const SizedBox(width: AppSpacing.space3),
                  FacultyChip(faculty: invigilator.faculty!),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSoftDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Soft Delete Invigilator'),
        content: Text(
          '${invigilator.fullName} will be hidden from active lists. Attendance history will be preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => context.pop(true),
            child: const Text('Soft Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(invigilatorsProvider.notifier).softDelete(invigilator.id);
    }
  }
}

class _SectionHeaderDelegate extends SliverPersistentHeaderDelegate {
  _SectionHeaderDelegate({required this.title});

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
  bool shouldRebuild(covariant _SectionHeaderDelegate oldDelegate) {
    return oldDelegate.title != title;
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.groups_outlined,
              color: colors.brandTertiary,
              size: AppSpacing.space8,
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(
              'No invigilators found.',
              style: AppTypography.bodyMd.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});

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
