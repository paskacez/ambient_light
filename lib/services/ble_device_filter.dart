import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleDeviceFilter {
  static const _targetNames = ['led', 'lenze', 'ambient', 'bj_led', 'zycl'];

  static String displayName(ScanResult result) {
    final advertisedName = result.advertisementData.advName.trim();
    if (advertisedName.isNotEmpty) return advertisedName;

    final platformName = result.device.platformName.trim();
    if (platformName.isNotEmpty) return platformName;

    return 'Urządzenie ${result.device.remoteId}';
  }

  static bool isTargetName(String name) {
    final normalized = name.trim().toLowerCase();
    return normalized.isNotEmpty && _targetNames.any(normalized.contains);
  }

  static bool isZyclName(String name) => name.toLowerCase().contains('zycl');

  static bool isTarget(ScanResult result) => isTargetName(displayName(result));
}
