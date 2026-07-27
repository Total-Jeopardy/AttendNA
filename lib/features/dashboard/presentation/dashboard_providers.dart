import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/features/dashboard/data/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(databaseHelper: ref.read(databaseHelperProvider));
});

final dashboardSummaryProvider =
    FutureProvider.autoDispose.family<DashboardSummary, String>((
      ref,
      examPeriodId,
    ) async {
      return ref.read(dashboardRepositoryProvider)
          .loadForPeriod(examPeriodId: examPeriodId);
    });
