import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/features/export/data/export_repository.dart';

final exportRepositoryProvider = Provider<ExportRepository>((ref) {
  return ExportRepository(databaseHelper: ref.read(databaseHelperProvider));
});
