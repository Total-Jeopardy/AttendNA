import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/services/notification_provider.dart';
import 'package:invigil_app/core/storage/app_boxes.dart';
import 'package:invigil_app/core/storage/settings_keys.dart';

class ReminderSettings {
  const ReminderSettings({
    required this.enabled,
    required this.hour,
    required this.minute,
  });

  final bool enabled;
  final int hour;
  final int minute;

  TimeOfDay get timeOfDay => TimeOfDay(hour: hour, minute: minute);
}

final reminderSettingsProvider =
    NotifierProvider<ReminderSettingsNotifier, ReminderSettings>(
      ReminderSettingsNotifier.new,
    );

class ReminderSettingsNotifier extends Notifier<ReminderSettings> {
  @override
  ReminderSettings build() => _read();

  ReminderSettings _read() {
    final box = Hive.box(AppBoxes.settings);
    final enabled =
        (box.get(SettingsKeys.dailyReminderEnabled) as bool?) ?? false;
    final hour = (box.get(SettingsKeys.dailyReminderHour) as int?) ?? 8;
    final minute = (box.get(SettingsKeys.dailyReminderMinute) as int?) ?? 0;
    return ReminderSettings(
      enabled: enabled,
      hour: hour,
      minute: minute,
    );
  }

  Future<void> setEnabled(bool enabled) async {
    final box = Hive.box(AppBoxes.settings);
    await box.put(SettingsKeys.dailyReminderEnabled, enabled);
    final next = ReminderSettings(
      enabled: enabled,
      hour: state.hour,
      minute: state.minute,
    );
    state = next;
    final notifications = ref.read(notificationServiceProvider);
    if (enabled) {
      await notifications.scheduleDailyReminder(
        hour: next.hour,
        minute: next.minute,
      );
    } else {
      await notifications.cancelDailyReminder();
    }
  }

  Future<void> setTime(TimeOfDay time) async {
    final box = Hive.box(AppBoxes.settings);
    await box.put(SettingsKeys.dailyReminderHour, time.hour);
    await box.put(SettingsKeys.dailyReminderMinute, time.minute);
    state = ReminderSettings(
      enabled: state.enabled,
      hour: time.hour,
      minute: time.minute,
    );
    if (state.enabled) {
      await ref.read(notificationServiceProvider).scheduleDailyReminder(
            hour: time.hour,
            minute: time.minute,
          );
    }
  }

  void reloadFromStorage() {
    state = _read();
  }
}
