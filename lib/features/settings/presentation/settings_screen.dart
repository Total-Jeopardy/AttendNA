import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/core/database/seed_runner.dart';
import 'package:invigil_app/core/components/app_snackbar.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/core/router/app_routes.dart';
import 'package:invigil_app/core/services/device_identity_provider.dart';
import 'package:invigil_app/core/services/notification_provider.dart';
import 'package:invigil_app/core/services/supabase_device_cleanup.dart';
import 'package:invigil_app/core/services/supabase_service.dart';
import 'package:invigil_app/core/services/sync_provider.dart';
import 'package:invigil_app/core/storage/app_boxes.dart';
import 'package:invigil_app/features/exam_periods/presentation/exam_periods_providers.dart';
import 'package:invigil_app/features/invigilators/presentation/invigilators_providers.dart';
import 'package:invigil_app/features/settings/presentation/settings_providers.dart';
import 'package:invigil_app/features/sessions/presentation/sessions_list_providers.dart';
import 'package:invigil_app/features/venues/presentation/venues_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final themeMode = ref.watch(themeModeProvider);
    final reminder = ref.watch(reminderSettingsProvider);
    final syncAsync = ref.watch(syncStatusProvider);

    return Scaffold(
      backgroundColor: colors.surfaceBackground,
      appBar: AppBar(
        backgroundColor: colors.headerBackground,
        foregroundColor: colors.headerContent,
        title: Text(
          'Settings',
          style: AppTypography.bodyLg.copyWith(color: colors.headerContent),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.space4),
        children: [
          Text(
            'Appearance',
            style: AppTypography.bodyMd.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
            ],
            selected: {themeMode},
            onSelectionChanged: (s) {
              ref.read(themeModeProvider.notifier).setThemeMode(s.first);
            },
          ),
          const SizedBox(height: AppSpacing.space6),
          Text(
            'Notifications',
            style: AppTypography.bodyMd.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Daily reminder',
              style: TextStyle(color: colors.textPrimary),
            ),
            subtitle: Text(
              'Local notification at a fixed time each day',
              style: TextStyle(color: colors.textSecondary),
            ),
            value: reminder.enabled,
            onChanged: (v) =>
                ref.read(reminderSettingsProvider.notifier).setEnabled(v),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Reminder time',
              style: TextStyle(color: colors.textPrimary),
            ),
            subtitle: Text(
              reminder.timeOfDay.format(context),
              style: TextStyle(color: colors.textSecondary),
            ),
            trailing: const Icon(Icons.schedule),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: reminder.timeOfDay,
              );
              if (picked != null && context.mounted) {
                await ref
                    .read(reminderSettingsProvider.notifier)
                    .setTime(picked);
              }
            },
          ),
          const SizedBox(height: AppSpacing.space6),
          Text(
            'Sync',
            style: AppTypography.bodyMd.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Status', style: TextStyle(color: colors.textPrimary)),
            subtitle: Text(
              syncAsync.when(
                data: (s) => s.name,
                error: (e, _) => e.toString(),
                loading: () => '…',
              ),
              style: TextStyle(color: colors.textSecondary),
            ),
          ),
          FilledButton.tonalIcon(
            onPressed: () => ref.read(syncServiceProvider).drain(),
            icon: const Icon(Icons.cloud_upload_outlined),
            label: const Text('Force sync now'),
          ),
          const SizedBox(height: AppSpacing.space6),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Export & audit',
              style: TextStyle(color: colors.textPrimary),
            ),
            subtitle: Text(
              'Full-screen tools',
              style: TextStyle(color: colors.textSecondary),
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.ios_share_outlined,
              color: colors.accentIndicator,
            ),
            title: Text(
              'Export attendance',
              style: TextStyle(color: colors.textPrimary),
            ),
            onTap: () => context.push(AppRoutes.export),
          ),
          ListTile(
            leading: Icon(
              Icons.history_edu_outlined,
              color: colors.accentIndicator,
            ),
            title: Text(
              'Audit log',
              style: TextStyle(color: colors.textPrimary),
            ),
            onTap: () => context.push(AppRoutes.auditLog),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: AppSpacing.space8),
            Text(
              'Developer',
              style: AppTypography.bodyMd.copyWith(
                color: colors.accentIndicator,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              'Wipes this device\'s SQLite and Hive, deletes only this device\'s '
              'sessions, attendance, and audit rows in Supabase, then reseeds '
              'local catalog data.',
              style: AppTypography.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.accentIndicator,
                foregroundColor: colors.textOnPrimary,
              ),
              onPressed: () => confirmDeveloperReset(context, ref),
              child: const Text('Reset local app & cloud device rows'),
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> confirmDeveloperReset(BuildContext context, WidgetRef ref) async {
  final colors = Theme.of(context).extension<AppColorScheme>()!;
  final first = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Developer reset'),
      content: const Text(
        'This cannot be undone. Local data and your device\'s rows in '
        'Supabase will be removed. Other devices are unaffected.',
      ),
      actions: [
        TextButton(
          onPressed: () => ctx.pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => ctx.pop(true),
          child: const Text('Continue'),
        ),
      ],
    ),
  );
  if (first != true || !context.mounted) {
    return;
  }
  final second = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Are you sure?'),
      content: const Text('Proceed with full reset and reseed?'),
      actions: [
        TextButton(
          onPressed: () => ctx.pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.accentIndicator,
            foregroundColor: colors.textOnPrimary,
          ),
          onPressed: () => ctx.pop(true),
          child: const Text('Reset everything'),
        ),
      ],
    ),
  );
  if (second != true || !context.mounted) {
    return;
  }

  try {
    final deviceId = await ref.read(deviceIdProvider.future);
    await deleteRemoteRowsForDevice(SupabaseService.clientOrNull, deviceId);
    await DatabaseHelper.instance.resetAllData();
    await Hive.box(AppBoxes.settings).clear();
    await Hive.box(AppBoxes.syncQueue).clear();
    await Hive.box(AppBoxes.sessionDrafts).clear();
    await runSeedIfNeeded(DatabaseHelper.instance, Hive.box(AppBoxes.settings));

    ref.invalidate(examPeriodsProvider);
    ref.invalidate(activeExamPeriodProvider);
    ref.invalidate(invigilatorsProvider);
    ref.invalidate(venuesProvider);
    ref.invalidate(sessionsListProvider);
    ref.invalidate(themeModeProvider);
    ref.invalidate(reminderSettingsProvider);
    ref.invalidate(syncStatusProvider);

    ref.read(themeModeProvider.notifier).reloadFromStorage();
    ref.read(reminderSettingsProvider.notifier).reloadFromStorage();

    final r = ref.read(reminderSettingsProvider);
    final notif = ref.read(notificationServiceProvider);
    if (r.enabled) {
      await notif.scheduleDailyReminder(hour: r.hour, minute: r.minute);
    } else {
      await notif.cancelDailyReminder();
    }

    if (context.mounted) {
      Phoenix.rebirth(context);
    }
  } catch (e) {
    if (context.mounted) {
      showAppSnackBar(context, message: 'Reset failed: $e', isError: true);
    }
  }
}
