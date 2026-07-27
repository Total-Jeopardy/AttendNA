import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:invigil_app/core/services/device_identity_service.dart';

final deviceIdentityServiceProvider = Provider<DeviceIdentityService>((ref) {
  return DeviceIdentityService(const FlutterSecureStorage());
});

final deviceIdProvider = FutureProvider<String>((ref) async {
  return ref.read(deviceIdentityServiceProvider).getDeviceId();
});
