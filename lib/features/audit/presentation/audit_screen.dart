import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/features/audit/presentation/audit_providers.dart';
import 'package:invigil_app/features/exam_periods/presentation/exam_periods_providers.dart';

class AuditScreen extends ConsumerWidget {
  const AuditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final active = ref.watch(activeExamPeriodProvider);

    return Scaffold(
      backgroundColor: colors.surfaceBackground,
      appBar: AppBar(
        backgroundColor: colors.headerBackground,
        foregroundColor: colors.headerContent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Audit log',
          style: AppTypography.bodyLg.copyWith(color: colors.headerContent),
        ),
      ),
      body: active.when(
        data: (period) {
          if (period == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space6),
                child: Text(
                  'Set an active exam period to load audit entries.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMd.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            );
          }
          final rowsAsync = ref.watch(auditLogRowsForPeriodProvider(period.id));
          return rowsAsync.when(
            data: (rows) {
              if (rows.isEmpty) {
                return Center(
                  child: Text(
                    'No corrections recorded for this period.',
                    style: AppTypography.bodyMd.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.space4),
                itemCount: rows.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.space3),
                itemBuilder: (context, index) {
                  final row = rows[index];
                  final d = row.sessionDate;
                  final dateStr =
                      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
                      '${d.day.toString().padLeft(2, '0')}';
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
                            row.log.action,
                            style: AppTypography.bodyLg.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space2),
                          Text(
                            row.invigilatorName,
                            style: AppTypography.bodyMd.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            '$dateStr · ${row.sessionSlot} · ${row.venueName}',
                            style: AppTypography.caption.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space2),
                          Text(
                            row.log.reason,
                            style: AppTypography.bodyMd.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space2),
                          Text(
                            'Edited ${row.log.editedAt.toLocal()}',
                            style: AppTypography.caption.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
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
}
