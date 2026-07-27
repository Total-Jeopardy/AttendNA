import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

class DeviceIdentityService {
  DeviceIdentityService(this._secureStorage);

  static const String _storageKey = 'device_identity';

  final FlutterSecureStorage _secureStorage;
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  final Uuid _uuid = const Uuid();

  Future<String> getDeviceId() async {
    final storedDeviceId = await _secureStorage.read(key: _storageKey);
    if (storedDeviceId != null && storedDeviceId.trim().isNotEmpty) {
      return storedDeviceId;
    }

    final platformSeed = await _platformSeed();
    final deviceId = platformSeed?.trim().isNotEmpty == true
        ? platformSeed!.trim()
        : _uuid.v4();

    await _secureStorage.write(key: _storageKey, value: deviceId);
    return deviceId;
  }

  Future<String?> _platformSeed() async {
    if (Platform.isIOS) {
      final iosInfo = await _deviceInfo.iosInfo;
      return iosInfo.identifierForVendor;
    }

    // device_info_plus no longer exposes Android's androidId. Per InvigilApp's
    // V1 decision, Android uses the generated fallback UUID persisted forever.
    return null;
  }
}
