import 'package:ambient_light/services/ble_device_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dopasowuje nazwy sterownika niezależnie od wielkości liter', () {
    expect(BleDeviceFilter.isTargetName('BJ_LED-01'), isTrue);
    expect(BleDeviceFilter.isTargetName('  Lenze Ambient  '), isTrue);
    expect(BleDeviceFilter.isTargetName('LED Controller'), isTrue);
    expect(BleDeviceFilter.isTargetName('ZYCL-FWD-33F0'), isTrue);
    expect(BleDeviceFilter.isTargetName('Samsung'), isFalse);
    expect(BleDeviceFilter.isTargetName(''), isFalse);
  });
}
