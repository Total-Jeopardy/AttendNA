import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/core/storage/app_boxes.dart';
import 'package:invigil_app/core/utils/name_utils.dart';
import 'package:invigil_app/features/invigilators/data/invigilator_model.dart';
import 'package:invigil_app/features/invigilators/data/invigilator_repository.dart';
import 'package:invigil_app/features/invigilators/domain/invigilator_state.dart';
import 'package:uuid/uuid.dart';

part 'invigilators_notifier.dart';

const seniorMemberGroup = 'senior_member';
const invigilationAssistantGroup = 'invigilation_assistant';
const supportStaffGroup = 'support_staff';

final invigilatorRepositoryProvider = Provider<InvigilatorRepository>((ref) {
  return InvigilatorRepository(
    databaseHelper: ref.read(databaseHelperProvider),
    syncQueue: Hive.box(AppBoxes.syncQueue),
  );
});

final invigilatorsProvider =
    AsyncNotifierProvider<InvigilatorsNotifier, InvigilatorState>(
      InvigilatorsNotifier.new,
    );

final invigilatorByIdProvider = FutureProvider.family<Invigilator?, String>((
  ref,
  id,
) async {
  return ref.read(invigilatorRepositoryProvider).getById(id);
});
