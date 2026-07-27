import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:invigil_app/core/components/app_snackbar.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/features/exam_periods/presentation/exam_periods_providers.dart';
import 'package:invigil_app/features/export/presentation/export_providers.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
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
          'Export attendance',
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
                  'Set an active exam period before exporting.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMd.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  period.name,
                  style: AppTypography.bodyLg.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                               Text(
                  'Generates a payment-style pivot tally: invigilators in '
                  'sections, session columns (date row + M/A/E row), 1 or blank '
                  'per cell, plus a Total column.',
                  style: AppTypography.bodyMd.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.space6),
                FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _export(context, period.id, period.name),
                  icon: _busy
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.textOnPrimary,
                          ),
                        )
                      : const Icon(Icons.ios_share),
                  label: Text(_busy ? 'Preparing…' : 'Share spreadsheet'),
                ),
              ],
            ),
          );
        },
        error: (e, _) => Center(child: Text(e.toString())),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Future<void> _export(
    BuildContext context,
    String periodId,
    String periodName,
  ) async {
    setState(() => _busy = true);
    try {
      await ref.read(exportRepositoryProvider).shareAttendanceSpreadsheet(
            examPeriodId: periodId,
            examPeriodName: periodName,
          );
      if (context.mounted) {
        showAppSnackBar(context, message: 'Spreadsheet ready to share.');
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          message: 'Export failed: $e',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }
}
