import 'package:flutter/material.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/core/database/seed_runner.dart';
import 'package:invigil_app/core/design_system/app_theme.dart';
import 'package:invigil_app/core/design_system/theme_mode_provider.dart';
import 'package:invigil_app/core/router/app_router.dart';
import 'package:invigil_app/core/services/device_identity_provider.dart';
import 'package:invigil_app/core/services/notification_service.dart';
import 'package:invigil_app/core/services/supabase_service.dart';
import 'package:invigil_app/core/services/sync_provider.dart';
import 'package:invigil_app/core/storage/app_boxes.dart';
import 'package:invigil_app/core/storage/settings_keys.dart';

/// The device identity resolved once at startup before any screen renders.
/// Cached here so repositories never need to await it during a user action.
String? startupDeviceId;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1 — Hive must open before seed runner and before SyncService construction.
  await Hive.initFlutter();
  await Future.wait([
    Hive.openBox(AppBoxes.settings),
    Hive.openBox(AppBoxes.syncQueue),
    Hive.openBox(AppBoxes.sessionDrafts),
  ]);

  // 2 — Seed invigilators and venues on first launch only.
  await runSeedIfNeeded(DatabaseHelper.instance, Hive.box(AppBoxes.settings));

  // 3 — Supabase must initialise before any provider that touches the client.
  await SupabaseService.initialize();

  // 4 — Create the root ProviderContainer manually so we can eagerly resolve
  // device identity before runApp. This container is intentionally never
  // disposed: its lifetime equals the app process lifetime, and Flutter's
  // engine teardown handles cleanup when the process exits. There is no
  // ancestor widget lifecycle to hook into for disposal.
  final container = ProviderContainer();
  startupDeviceId = await container.read(deviceIdProvider.future);

  // 5 — Prime the sync service so it begins listening for connectivity
  // immediately. Any queued offline records will drain on first connection.
  container.read(syncServiceProvider);

  await NotificationService.instance.initialize();
  final settingsAfterInit = Hive.box(AppBoxes.settings);
  final reminderOn =
      (settingsAfterInit.get(SettingsKeys.dailyReminderEnabled) as bool?) ??
      false;
  if (reminderOn) {
    final h =
        (settingsAfterInit.get(SettingsKeys.dailyReminderHour) as int?) ?? 8;
    final m =
        (settingsAfterInit.get(SettingsKeys.dailyReminderMinute) as int?) ?? 0;
    await NotificationService.instance.scheduleDailyReminder(
      hour: h,
      minute: m,
    );
  }

  runApp(
    Phoenix(
      child: UncontrolledProviderScope(
        container: container,
        child: const MainApp(),
      ),
    ),
  );
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'InvigilApp',
      routerConfig: ref.watch(routerProvider),
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      debugShowCheckedModeBanner: false,
    );
  }
}
