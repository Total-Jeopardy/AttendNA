import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invigil_app/features/sessions/data/audit_log_repository.dart';
import 'package:invigil_app/features/sessions/presentation/sessions_repository_providers.dart';

final auditLogRowsForPeriodProvider =
    FutureProvider.autoDispose.family<List<AuditLogListRow>, String>((
      ref,
      examPeriodId,
    ) async {
      return ref
          .read(auditLogRepositoryProvider)
          .getAllForPeriod(examPeriodId);
    });
