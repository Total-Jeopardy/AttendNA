import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:invigil_app/core/router/app_routes.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/features/exam_periods/data/exam_period_model.dart';
import 'package:invigil_app/features/exam_periods/domain/exam_period_state.dart';
import 'package:invigil_app/features/exam_periods/presentation/exam_period_form_modal.dart';
import 'package:invigil_app/features/exam_periods/presentation/exam_periods_providers.dart';

class ExamPeriodsScreen extends ConsumerWidget {
  const ExamPeriodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final periodsState = ref.watch(examPeriodsProvider);

    return Scaffold(
      backgroundColor: colors.surfaceBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
        title: Text(
          'Exam Periods',
          style: AppTypography.bodyLg.copyWith(color: colors.headerContent),
        ),
        backgroundColor: colors.headerBackground,
        foregroundColor: colors.headerContent,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showExamPeriodFormModal(context, ref),
        backgroundColor: colors.brandSecondary,
        foregroundColor: colors.textOnPrimary,
        child: const Icon(Icons.add),
      ),
      body: periodsState.when(
        data: (state) => _ExamPeriodsContent(state: state),
        error: (error, stackTrace) => _ErrorState(message: error.toString()),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _ExamPeriodsContent extends ConsumerWidget {
  const _ExamPeriodsContent({required this.state});

  final ExamPeriodState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (state) {
      ExamPeriodInitial() ||
      ExamPeriodLoading() => const Center(child: CircularProgressIndicator()),
      ExamPeriodError(:final message) => _ErrorState(message: message),
      ExamPeriodLoaded(:final periods) =>
        periods.isEmpty
            ? const _EmptyState()
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.space4),
                itemCount: periods.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.space3),
                itemBuilder: (context, index) {
                  final period = periods[index];
                  return _ExamPeriodCard(
                    period: period,
                    onArchive: () => _confirmArchive(context, ref, period),
                    onSetActive: () =>
                        _showSetActiveSheet(context, ref, period),
                  );
                },
              ),
    };
  }

  Future<void> _confirmArchive(
    BuildContext context,
    WidgetRef ref,
    ExamPeriod period,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Archive Exam Period'),
        content: Text('Archive ${period.name}? This will not delete records.'),
        actions: [
          TextButton(
            onPressed: () => context.pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => context.pop(true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(examPeriodsProvider.notifier).archive(period.id);
    }
  }

  void _showSetActiveSheet(
    BuildContext context,
    WidgetRef ref,
    ExamPeriod period,
  ) {
    if (period.isActive) {
      return;
    }

    final colors = Theme.of(context).extension<AppColorScheme>()!;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: ListTile(
              leading: Icon(Icons.check_circle, color: colors.brandSecondary),
              title: Text('Set as Active', style: AppTypography.bodyMd),
              onTap: () async {
                context.pop();
                await ref
                    .read(examPeriodsProvider.notifier)
                    .setActive(period.id);
              },
            ),
          ),
        );
      },
    );
  }
}

class _ExamPeriodCard extends StatelessWidget {
  const _ExamPeriodCard({
    required this.period,
    required this.onArchive,
    required this.onSetActive,
  });

  final ExamPeriod period;
  final Future<void> Function() onArchive;
  final VoidCallback onSetActive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;

    return Dismissible(
      key: ValueKey(period.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        await onArchive();
        return false;
      },
      background: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.semanticError,
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: AppSpacing.space5),
            child: Icon(Icons.archive_outlined, color: colors.textOnPrimary),
          ),
        ),
      ),
      child: InkWell(
        onTap: period.isActive ? null : onSetActive,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceCard,
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border(
              left: BorderSide(
                color: period.isActive
                    ? colors.brandSecondary
                    : colors.borderSubtle,
                width: AppSpacing.space1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: colors.borderSubtle,
                blurRadius: AppSpacing.space2,
                offset: const Offset(0, AppSpacing.space1),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        period.name,
                        style: AppTypography.bodyLg.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _StatusBadge(isActive: period.isActive),
                  ],
                ),
                const SizedBox(height: AppSpacing.space2),
                Text(
                  '${_formatDate(period.startDate)} – ${_formatDate(period.endDate)}',
                  style: AppTypography.bodySm.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.space3),
                Row(
                  children: [
                    Icon(
                      Icons.event_note_outlined,
                      color: colors.brandTertiary,
                      size: AppSpacing.space4,
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    Text(
                      '0 sessions',
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isActive ? colors.brandSecondary : colors.surfaceInput,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: AppSpacing.space1,
        ),
        child: Text(
          isActive ? 'Active' : 'Archived',
          style: AppTypography.caption.copyWith(
            color: isActive ? colors.textOnPrimary : colors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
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
              Icons.calendar_month_outlined,
              color: colors.brandTertiary,
              size: AppSpacing.space8,
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(
              'No exam periods yet. Create one to get started.',
              textAlign: TextAlign.center,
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

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
}
