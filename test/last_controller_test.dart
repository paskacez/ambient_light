import 'dart:async';

import 'package:ambient_light/services/ble_device_filter.dart';
import 'package:ambient_light/services/ble_service.dart';
import 'package:ambient_light/services/last_controller_store.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeReconnectService extends BleService {
  FakeReconnectService({
    required LastControllerStore store,
    required Future<bool> Function() bluetoothReady,
    this.permissionGranted = true,
  }) : super(lastControllerStore: store, bluetoothReady: bluetoothReady);

  final bool permissionGranted;
  BluetoothDevice? attemptedDevice;
  BleControllerType? attemptedType;

  @override
  Future<bool> initialize() async => permissionGranted;

  @override
  Future<void> connect(BluetoothDevice device,
      {BleControllerType? controllerType}) async {
    attemptedDevice = device;
    attemptedType = controllerType;
  }
}

class DelayedControllerStore extends LastControllerStore {
  final result = Completer<LastController?>();

  @override
  Future<LastController?> load() => result.future;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('zapamiętany sterownik zachowuje identyfikator i typ', () async {
    final store = LastControllerStore();
    expect(await store.load(), isNull);
    await store.save(const LastController(
        id: 'controller-id', type: BleControllerType.zycl));
    final loaded = await store.load();
    expect(loaded?.id, 'controller-id');
    expect(loaded?.type, BleControllerType.zycl);
  });

  test('ponowne połączenie używa zapamiętanego sterownika i typu', () async {
    final store = LastControllerStore();
    await store.save(const LastController(
        id: 'controller-id', type: BleControllerType.zycl));
    final ble =
        FakeReconnectService(store: store, bluetoothReady: () async => true);
    await ble.reconnectLastDevice();
    expect(ble.attemptedDevice?.remoteId.str, 'controller-id');
    expect(ble.attemptedType, BleControllerType.zycl);
    ble.dispose();
  });

  test('brak uprawnień lub wyłączony Bluetooth nie inicjuje połączenia',
      () async {
    final store = LastControllerStore();
    await store.save(const LastController(
        id: 'controller-id', type: BleControllerType.lenze));
    final denied = FakeReconnectService(
        store: store,
        bluetoothReady: () async => true,
        permissionGranted: false);
    await denied.reconnectLastDevice();
    expect(denied.attemptedDevice, isNull);
    denied.dispose();

    final off =
        FakeReconnectService(store: store, bluetoothReady: () async => false);
    await off.reconnectLastDevice();
    expect(off.attemptedDevice, isNull);
    expect(off.status, contains('Włącz Bluetooth'));
    off.dispose();
  });

  test('ręczne skanowanie ma pierwszeństwo przed oczekującym wznowieniem',
      () async {
    final store = DelayedControllerStore();
    final ble =
        FakeReconnectService(store: store, bluetoothReady: () async => true);
    final reconnecting = ble.reconnectLastDevice();
    await Future<void>.delayed(Duration.zero);
    ble.scanning = true;
    store.result.complete(const LastController(
        id: 'controller-id', type: BleControllerType.zycl));
    await reconnecting;
    expect(ble.attemptedDevice, isNull);
    ble.scanning = false;
    ble.dispose();
  });

  test('uszkodzony zapis jest zgłaszany zamiast zgadywania typu', () async {
    SharedPreferences.setMockInitialValues(
        {'last_ble_controller': '{"id":"controller-id","type":"unknown"}'});
    final ble = FakeReconnectService(
        store: LastControllerStore(), bluetoothReady: () async => true);
    await ble.reconnectLastDevice();
    expect(ble.attemptedDevice, isNull);
    expect(ble.status, contains('Wyszukaj go ponownie'));
    ble.dispose();
  });
}
