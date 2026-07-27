import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invigil_app/core/services/notification_service.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService.instance;
});
