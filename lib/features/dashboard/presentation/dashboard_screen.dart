import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/core/router/app_routes.dart';
import 'package:invigil_app/features/dashboard/data/dashboard_repository.dart';
import 'package:invigil_app/features/dashboard/presentation/dashboard_providers.dart';
import 'package:invigil_app/features/exam_periods/presentation/exam_periods_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final active = ref.watch(activeExamPeriodProvider);

    return Scaffold(
      backgroundColor: colors.surfaceBackground,
      appBar: AppBar(
        backgroundColor: colors.headerBackground,
        foregroundColor: colors.headerContent,
        title: Text(
          'Dashboard',
          style: AppTypography.bodyLg.copyWith(color: colors.headerContent),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            tooltip: 'Exam periods',
            onPressed: () => context.push(AppRoutes.periods),
          ),
        ],
      ),
      body: active.when(
        data: (period) {
          if (period == null) {
            return _MessagePanel(
              colors: colors,
              title: 'No active exam period',
              detail: 'Set an active period under Exam Periods to see stats.',
              actionLabel: 'Open exam periods',
              onAction: () => context.push(AppRoutes.periods),
            );
          }
          final summaryAsync = ref.watch(
            dashboardSummaryProvider(period.id),
          );
          return summaryAsync.when(
            data: (s) => _DashboardBody(
              periodName: period.name,
              summary: s,
              colors: colors,
            ),
            error: (e, _) => _MessagePanel(
              colors: colors,
              title: 'Could not load dashboard',
              detail: e.toString(),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
          );
        },
        error: (e, _) => _MessagePanel(
          colors: colors,
          title: 'Error',
          detail: e.toString(),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.periodName,
    required this.summary,
    required this.colors,
  });

  final String periodName;
  final DashboardSummary summary;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.space4),
      children: [
        Text(
          periodName,
          style: AppTypography.bodyLg.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.space4),
        _StatCard(
          colors: colors,
          label: "Today's completed sessions",
          value: '${summary.sessionsToday}',
        ),
        const SizedBox(height: AppSpacing.space3),
        _StatCard(
          colors: colors,
          label: 'Saved sessions (period)',
          value: '${summary.savedSessionsInPeriod}',
        ),
        const SizedBox(height: AppSpacing.space3),
        _StatCard(
          colors: colors,
          label: 'Present marks by group',
          value:
              'Senior ${summary.seniorMemberMarks} · '
              'Assistants ${summary.invigilationAssistantMarks} · '
              'Support ${summary.supportStaffMarks}',
        ),
        const SizedBox(height: AppSpacing.space3),
        _StatCard(
          colors: colors,
          label: 'Most frequent invigilator (period)',
          value: summary.topInvigilatorName == null
              ? '—'
              : '${summary.topInvigilatorName} '
                    '(${summary.topInvigilatorSessionCount} marks)',
        ),
        const SizedBox(height: AppSpacing.space6),
        Text(
          'Reports',
          style: AppTypography.bodyMd.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        ListTile(
          tileColor: colors.surfaceCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            side: BorderSide(color: colors.borderSubtle),
          ),
          leading: Icon(Icons.ios_share_outlined, color: colors.accentIndicator),
          title: Text(
            'Export attendance',
            style: TextStyle(color: colors.textPrimary),
          ),
          subtitle: Text(
            'Spreadsheet for the active period',
            style: TextStyle(color: colors.textSecondary),
          ),
          onTap: () => context.push(AppRoutes.export),
        ),
        const SizedBox(height: AppSpacing.space3),
        ListTile(
          tileColor: colors.surfaceCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            side: BorderSide(color: colors.borderSubtle),
          ),
          leading: Icon(Icons.history_edu_outlined, color: colors.accentIndicator),
          title: Text(
            'Audit log',
            style: TextStyle(color: colors.textPrimary),
          ),
          subtitle: Text(
            'Corrections for the active period',
            style: TextStyle(color: colors.textSecondary),
          ),
          onTap: () => context.push(AppRoutes.auditLog),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.colors,
    required this.label,
    required this.value,
  });

  final AppColorScheme colors;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              value,
              style: AppTypography.bodyLg.copyWith(color: colors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessagePanel extends StatelessWidget {
  const _MessagePanel({
    required this.colors,
    required this.title,
    required this.detail,
    this.actionLabel,
    this.onAction,
  });

  final AppColorScheme colors;
  final String title;
  final String detail;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.bodyLg.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.space3),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(
                color: colors.textSecondary,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.space5),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
