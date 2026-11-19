import 'package:flutter_blue_plus/flutter_blue_plus.dart';

enum BleControllerType { lenze, zycl }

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

  static BleControllerType? controllerTypeForName(String name) {
    final normalized = name.trim().toLowerCase();
    final isZycl = normalized.contains('zycl');
    final isLenze = normalized.contains('lenze');
    if (isZycl == isLenze) return null;
    return isZycl ? BleControllerType.zycl : BleControllerType.lenze;
  }

  static BleControllerType? controllerTypeForNames(Iterable<String> names) {
    final types = <BleControllerType>{};
    for (final name in names) {
      final type = controllerTypeForName(name);
      if (type != null) types.add(type);
    }
    return types.length == 1 ? types.first : null;
  }

  static bool isZyclName(String name) =>
      controllerTypeForName(name) == BleControllerType.zycl;

  static bool isTarget(ScanResult result) => isTargetName(displayName(result));
}
