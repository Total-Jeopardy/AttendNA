import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/services/supabase_service.dart';
import 'package:invigil_app/core/services/sync_service.dart';
import 'package:invigil_app/core/storage/app_boxes.dart';

final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(
    syncQueue: Hive.box(AppBoxes.syncQueue),
    supabase: SupabaseService.clientOrNull,
  );
  ref.onDispose(service.dispose);
  return service;
});

final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  return ref.watch(syncServiceProvider).statusStream;
});
