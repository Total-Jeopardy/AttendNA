import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/core/storage/app_boxes.dart';
import 'package:invigil_app/features/sessions/data/audit_log_repository.dart';
import 'package:invigil_app/features/sessions/data/session_repository.dart';

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepository(
    databaseHelper: ref.read(databaseHelperProvider),
    syncQueue: Hive.box(AppBoxes.syncQueue),
  );
});

final auditLogRepositoryProvider = Provider<AuditLogRepository>((ref) {
  return AuditLogRepository(
    databaseHelper: ref.read(databaseHelperProvider),
    syncQueue: Hive.box(AppBoxes.syncQueue),
  );
});
