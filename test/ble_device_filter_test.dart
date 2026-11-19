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

  test('rozpoznaje protokół tylko dla nazw Lenze i ZYCL', () {
    expect(
      BleDeviceFilter.controllerTypeForName('ZYCL-PWD-6D19'),
      BleControllerType.zycl,
    );
    expect(
      BleDeviceFilter.controllerTypeForName('Lenze Ambient'),
      BleControllerType.lenze,
    );
    expect(
      BleDeviceFilter.controllerTypeForNames(
          ['Ambient controller', 'Lenze Ambient']),
      BleControllerType.lenze,
    );
    expect(
      BleDeviceFilter.controllerTypeForName('AmbientCar LED'),
      isNull,
    );
    expect(
      BleDeviceFilter.controllerTypeForName('Lenze ZYCL'),
      isNull,
    );
    expect(
      BleDeviceFilter.controllerTypeForNames(['Lenze Ambient', 'ZYCL-1234']),
      isNull,
    );
  });
}
