import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/core/database/seed_data.dart';
import 'package:invigil_app/core/storage/app_boxes.dart';
import 'package:invigil_app/core/utils/name_utils.dart';
import 'package:invigil_app/features/venues/data/venue_model.dart';
import 'package:invigil_app/features/venues/data/venue_repository.dart';
import 'package:invigil_app/features/venues/domain/venue_state.dart';
import 'package:uuid/uuid.dart';

part 'venues_notifier.dart';

final venueRepositoryProvider = Provider<VenueRepository>((ref) {
  return VenueRepository(
    databaseHelper: ref.read(databaseHelperProvider),
    syncQueue: Hive.box(AppBoxes.syncQueue),
  );
});

final venuesProvider = AsyncNotifierProvider<VenuesNotifier, VenueState>(
  VenuesNotifier.new,
);
