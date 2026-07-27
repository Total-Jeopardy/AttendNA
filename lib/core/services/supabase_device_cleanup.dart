import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Deletes only rows authored on this device.
/// Does not touch catalog tables (invigilators, venues, exam_periods).
/// Safe to call when Supabase is not configured — exits silently.
Future<void> deleteRemoteRowsForDevice(
  SupabaseClient? client,
  String deviceId,
) async {
  if (client == null) {
    debugPrint(
      'deleteRemoteRowsForDevice: Supabase client not available. '
      'Skipping remote delete.',
    );
    return;
  }

  // Delete in FK-safe order: audit_logs first, then attendance_records, then sessions.
  await client.from('audit_logs').delete().eq('edited_by_device', deviceId);
  await client
      .from('attendance_records')
      .delete()
      .eq('marked_by_device', deviceId);
  await client.from('sessions').delete().eq('recorded_by_device', deviceId);
}
