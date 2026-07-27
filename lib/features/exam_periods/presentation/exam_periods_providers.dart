import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/core/storage/app_boxes.dart';
import 'package:invigil_app/features/exam_periods/data/exam_period_model.dart';
import 'package:invigil_app/features/exam_periods/data/exam_period_repository.dart';
import 'package:invigil_app/features/exam_periods/domain/exam_period_state.dart';
import 'package:uuid/uuid.dart';

part 'exam_periods_notifier.dart';

final examPeriodRepositoryProvider = Provider<ExamPeriodRepository>((ref) {
  return ExamPeriodRepository(
    databaseHelper: ref.read(databaseHelperProvider),
    syncQueue: Hive.box(AppBoxes.syncQueue),
  );
});

final examPeriodsProvider =
    AsyncNotifierProvider<ExamPeriodsNotifier, ExamPeriodState>(
      ExamPeriodsNotifier.new,
    );

final activeExamPeriodProvider = FutureProvider<ExamPeriod?>((ref) async {
  return ref.read(examPeriodRepositoryProvider).getActive();
});
