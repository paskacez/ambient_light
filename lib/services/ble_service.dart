import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import 'ble_device_filter.dart';
import 'last_controller_store.dart';
import '../protocol/lenze_protocol.dart';
import '../protocol/zycl_protocol.dart';

class BleService extends ChangeNotifier {
  BleService({
    @visibleForTesting LastControllerStore? lastControllerStore,
    @visibleForTesting Future<bool> Function()? bluetoothReady,
  })  : _lastControllerStore = lastControllerStore ?? LastControllerStore(),
        _bluetoothReady = bluetoothReady ?? _isBluetoothReady;

  final LastControllerStore _lastControllerStore;
  final Future<bool> Function() _bluetoothReady;
  BluetoothDevice? _device;
  BluetoothCharacteristic? _writeCharacteristic;
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<bool>? _scanningSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;
  Timer? _colorTimer;
  Timer? _brightnessTimer;
  Timer? _speedTimer;
  Timer? _soundSensitivityTimer;
  Future<void> _writeTail = Future.value();
  Future<bool>? _permissionRequest;
  bool _disposed = false;
  bool _connecting = false;
  bool _zyclController = false;
  int _pendingWrites = 0;
  int _connectionGeneration = 0;
  int _userActionGeneration = 0;

  List<ScanResult> devices = [];
  Color color = Colors.white;
  int brightness = 100;
  bool power = false;
  bool scanning = false;
  bool reversed = false;
  bool legacy = false;
  int flags1 = 0;
  int flags2 = 0;
  String status = 'Rozłączono';

  bool get connected => _writeCharacteristic != null;
  bool get busy => _connecting || _pendingWrites > 0;
  bool get supportsZyclZones => connected && _zyclController;
  bool get supportsLegacyControls => connected && !_zyclController;
  ZyclColorZone colorZone = ZyclColorZone.all;
  final List<int> zyclBrightness = [0, 0, 0];
  final Map<int, bool> zyclOptions = {};
  ZyclBrightnessPartition? selectedBrightnessPartition;
  bool? selectedNightDimming;
  ZyclControlMethod? selectedControlMethod;
  ZyclLightMode? selectedLightMode;
  int? selectedEffect;
  int? selectedFullColorEffect;
  int? selectedEffectSwitch;
  int? selectedWelcomeMode;
  int? selectedWelcomeColor;
  ZyclDoorWarningColor? selectedDoorWarningColor;
  int speed = 1;
  int soundSensitivity = 0;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _setStatus(String message) {
    status = message;
    _notify();
  }

  Future<bool> initialize() => _permissionRequest ??= _requestPermissions();

  static Future<bool> _isBluetoothReady() async {
    if (!await FlutterBluePlus.isSupported) return false;
    final state = await FlutterBluePlus.adapterState
        .firstWhere((state) => state != BluetoothAdapterState.unknown)
        .timeout(const Duration(seconds: 5));
    return state == BluetoothAdapterState.on;
  }

  Future<void> reconnectLastDevice() async {
    final generation = _userActionGeneration;
    try {
      if (!await initialize() || _disposed) return;
      final last = await _lastControllerStore.load();
      if (last == null || _disposed || generation != _userActionGeneration) {
        return;
      }
      if (!await _bluetoothReady()) {
        if (!_disposed && generation == _userActionGeneration) {
          _setStatus('Włącz Bluetooth, aby połączyć zapamiętany sterownik.');
        }
        return;
      }
      if (_disposed ||
          generation != _userActionGeneration ||
          connected ||
          scanning ||
          _connecting) {
        return;
      }
      await connect(BluetoothDevice.fromId(last.id), controllerType: last.type);
    } catch (error) {
      debugPrint('Błąd ponownego łączenia: $error');
      if (!_disposed && generation == _userActionGeneration) {
        _setStatus(
            'Nie udało się połączyć zapamiętanego sterownika. Wyszukaj go ponownie.');
      }
    }
  }

  Future<bool> _requestPermissions() async {
    try {
      if (!Platform.isAndroid && !Platform.isIOS) {
        _setStatus('Ta platforma nie obsługuje połączenia BLE.');
        return false;
      }
      final List<Permission> permissions;
      if (Platform.isAndroid) {
        final info = await DeviceInfoPlugin().androidInfo;
        permissions = info.version.sdkInt >= 31
            ? [Permission.bluetoothScan, Permission.bluetoothConnect]
            : [Permission.locationWhenInUse];
      } else {
        permissions = [Permission.bluetooth];
      }
      final results = await permissions.request();
      if (results.values.any((result) => !result.isGranted)) {
        _setStatus(
            'Brak wymaganych uprawnień Bluetooth lub lokalizacji. Sprawdź ustawienia aplikacji.');
        return false;
      }
      return true;
    } catch (error) {
      debugPrint('Błąd uprawnień: $error');
      _setStatus('Nie udało się uzyskać wymaganych uprawnień.');
      return false;
    }
  }

  Future<void> startScan() async {
    if (scanning || _connecting) return;
    _userActionGeneration++;
    scanning = true;
    _setStatus('Skanowanie...');
    // Permission denials can be corrected in system settings and retried.
    final granted = await initialize();
    if (!granted) {
      scanning = false;
      _notify();
      _permissionRequest = null;
      return;
    }
    if (_disposed) return;
    try {
      if (!await FlutterBluePlus.isSupported) {
        scanning = false;
        _setStatus('Urządzenie nie obsługuje Bluetooth LE.');
        return;
      }
      if (!await _bluetoothReady()) {
        scanning = false;
        _setStatus('Włącz Bluetooth, aby wyszukać sterownik.');
        return;
      }
      await _scanSubscription?.cancel();
      await _scanningSubscription?.cancel();
      if (_disposed) return;
      devices = [];
      _scanSubscription = FlutterBluePlus.onScanResults.listen((results) {
        devices = results.toList()
          ..sort((first, second) {
            final firstIsTarget = BleDeviceFilter.isTarget(first);
            final secondIsTarget = BleDeviceFilter.isTarget(second);
            if (firstIsTarget != secondIsTarget) {
              return firstIsTarget ? -1 : 1;
            }
            return second.rssi.compareTo(first.rssi);
          });
        _notify();
      }, onError: (Object error) {
        debugPrint('Błąd skanowania: $error');
        _setStatus('Wystąpił błąd skanowania.');
      });
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));
      if (_disposed) {
        await FlutterBluePlus.stopScan();
        return;
      }
      _scanningSubscription = FlutterBluePlus.isScanning.listen((active) {
        if (scanning && !active) {
          scanning = false;
          final hasTarget = devices.any(BleDeviceFilter.isTarget);
          _setStatus(connected
              ? 'Połączono ze sterownikiem'
              : hasTarget
                  ? 'Znaleziono sterownik. Wybierz go z listy.'
                  : devices.isEmpty
                      ? 'Nie znaleziono urządzeń Bluetooth.'
                      : 'Nie znaleziono znanej nazwy sterownika.');
        }
      });
    } catch (error) {
      scanning = false;
      debugPrint('Błąd skanowania: $error');
      _setStatus('Nie udało się rozpocząć skanowania.');
    }
  }

  Future<void> connect(BluetoothDevice device,
      {BleControllerType? controllerType}) async {
    if (_connecting) return;
    _userActionGeneration++;
    final type = controllerType ?? _controllerTypeFor(device);
    if (type == null) {
      _setStatus(
          'Nie rozpoznano protokołu. Wybierz Lenze lub ZYCL dla tego sterownika.');
      return;
    }
    _connecting = true;
    _notify();
    try {
      await FlutterBluePlus.stopScan();
      scanning = false;
      _colorTimer?.cancel();
      _brightnessTimer?.cancel();
      _speedTimer?.cancel();
      _soundSensitivityTimer?.cancel();
      _connectionGeneration++;
      _writeCharacteristic = null;
      _zyclController = false;
      await _connectionSubscription?.cancel();
      final previous = _device;
      _device = null;
      if (previous != null) await previous.disconnect();
      _setStatus('Łączenie ze sterownikiem...');
      await device.connect(timeout: const Duration(seconds: 15));
      if (_disposed) {
        await device.disconnect();
        return;
      }
      _device = device;
      _connectionSubscription = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected &&
            _device == device) {
          _connectionGeneration++;
          _writeCharacteristic = null;
          _zyclController = false;
          _device = null;
          _colorTimer?.cancel();
          _brightnessTimer?.cancel();
          _speedTimer?.cancel();
          _soundSensitivityTimer?.cancel();
          _setStatus('Rozłączono ze sterownikiem.');
        }
      });
      final services = await device.discoverServices();
      BluetoothCharacteristic? characteristic;
      BluetoothCharacteristic? notificationCharacteristic;
      final isZycl = type == BleControllerType.zycl;
      for (final service in services) {
        if (service.uuid == Guid(LenzeProtocol.serviceUuid)) {
          for (final candidate in service.characteristics) {
            if (isZycl &&
                candidate.uuid == Guid(ZyclProtocol.notifyUuid) &&
                candidate.properties.notify) {
              notificationCharacteristic = candidate;
            }
            if (candidate.uuid ==
                    Guid(isZycl
                        ? ZyclProtocol.writeUuid
                        : LenzeProtocol.writeUuid) &&
                candidate.properties.writeWithoutResponse) {
              characteristic = candidate;
            }
          }
        }
      }
      if (characteristic == null ||
          (isZycl && notificationCharacteristic == null)) {
        throw StateError(
            'Nie znaleziono wymaganych charakterystyk sterownika.');
      }
      if (isZycl) {
        await notificationCharacteristic!.setNotifyValue(true);
      }
      if (_device != device) throw StateError('Połączenie zostało przerwane.');
      _zyclController = isZycl;
      _writeCharacteristic = characteristic;
      // The protocol does not specify a readback command; these are local defaults.
      power = false;
      color = Colors.white;
      colorZone = ZyclColorZone.all;
      zyclBrightness
        ..clear()
        ..addAll([0, 0, 0]);
      zyclOptions.clear();
      selectedBrightnessPartition = null;
      selectedNightDimming = null;
      selectedControlMethod = null;
      selectedLightMode = null;
      selectedEffect = null;
      selectedFullColorEffect = null;
      selectedEffectSwitch = null;
      selectedWelcomeMode = null;
      selectedWelcomeColor = null;
      selectedDoorWarningColor = null;
      speed = 1;
      soundSensitivity = 0;
      brightness = 100;
      flags1 = 0;
      flags2 = 0;
      reversed = false;
      legacy = false;
      _setStatus('Połączono ze sterownikiem');
      try {
        await _lastControllerStore
            .save(LastController(id: device.remoteId.str, type: type));
      } catch (error) {
        debugPrint('Błąd zapisywania sterownika: $error');
        if (_device == device && !_disposed) {
          _setStatus(
              'Połączono, ale nie udało się zapamiętać sterownika do ponownego połączenia.');
        }
      }
    } catch (error) {
      _writeCharacteristic = null;
      _zyclController = false;
      _device = null;
      await _connectionSubscription?.cancel();
      try {
        await device.disconnect();
      } catch (disconnectError) {
        debugPrint('Błąd rozłączania: $disconnectError');
      }
      debugPrint('Błąd połączenia: $error');
      _setStatus(
          'Nie udało się połączyć lub sterownik nie obsługuje wymaganej usługi.');
    } finally {
      _connecting = false;
      _notify();
    }
  }

  BleControllerType? _controllerTypeFor(BluetoothDevice device) {
    final names = <String>[device.platformName];
    for (final result in devices) {
      if (result.device.remoteId != device.remoteId) continue;
      names.add(result.advertisementData.advName);
    }
    return BleDeviceFilter.controllerTypeForNames(names);
  }

  Future<bool> _send(List<int> packet, {VoidCallback? onSent}) {
    final characteristic = _writeCharacteristic;
    final generation = _connectionGeneration;
    if (characteristic == null) {
      _setStatus('Najpierw połącz sterownik.');
      return Future.value(false);
    }
    final result = Completer<bool>();
    _pendingWrites++;
    _notify();
    _writeTail = _writeTail.then((_) async {
      try {
        if (generation != _connectionGeneration ||
            characteristic != _writeCharacteristic) {
          throw StateError('Połączenie ze sterownikiem zostało zmienione.');
        }
        await characteristic.write(packet, withoutResponse: true);
        if (generation != _connectionGeneration) {
          throw StateError('Połączenie zostało przerwane podczas wysyłania.');
        }
        onSent?.call();
        _setStatus('Komenda wysłana (bez potwierdzenia sterownika).');
        result.complete(true);
      } catch (error) {
        debugPrint('Błąd wysyłania komendy: $error');
        _setStatus('Nie udało się wysłać komendy. Sprawdź połączenie.');
        result.complete(false);
      } finally {
        _pendingWrites--;
        _notify();
      }
    });
    return result.future;
  }

  Future<bool> _sendLegacy(List<int> packet, {VoidCallback? onSent}) {
    if (_zyclController) {
      _setStatus('Ta funkcja nie jest jeszcze dostępna dla sterownika ZYCL.');
      return Future.value(false);
    }
    return _send(packet, onSent: onSent);
  }

  Future<bool> setPower(bool value) => _zyclController
      ? _send(ZyclProtocol.setPower(value), onSent: () {
          power = value;
          selectedLightMode = value ? ZyclLightMode.on : ZyclLightMode.off;
        })
      : _sendLegacy(LenzeProtocol.setPower(value), onSent: () => power = value);

  Future<bool> setZyclLightMode(ZyclLightMode mode) {
    if (!_zyclController) return _unsupportedZycl();
    if (mode != ZyclLightMode.followHeadlights) {
      return setPower(mode == ZyclLightMode.on);
    }
    return _send(ZyclProtocol.setLightMode(mode),
        onSent: () => selectedLightMode = mode);
  }

  Future<bool> setZyclBrightnessPartition(ZyclBrightnessPartition partition) {
    if (!_zyclController) return _unsupportedZycl();
    return _send(ZyclProtocol.setBrightnessPartition(partition),
        onSent: () => selectedBrightnessPartition = partition);
  }

  Future<bool> setZyclNightDimming(bool enabled) {
    if (!_zyclController) return _unsupportedZycl();
    return _send(ZyclProtocol.setNightDimming(enabled),
        onSent: () => selectedNightDimming = enabled);
  }

  Future<bool> setZyclControlMethod(ZyclControlMethod method) {
    if (!_zyclController) return _unsupportedZycl();
    return _send(ZyclProtocol.setControlMethod(method),
        onSent: () => selectedControlMethod = method);
  }

  void selectColorZone(ZyclColorZone zone) {
    if (!supportsZyclZones) {
      _setStatus('Wybór stref jest dostępny tylko dla sterownika ZYCL.');
      return;
    }
    colorZone = zone;
    _notify();
  }

  void setColor(Color value) {
    final zone = colorZone;
    color = value;
    _notify();
    _colorTimer?.cancel();
    _colorTimer = Timer(const Duration(milliseconds: 100), () {
      final packet = _zyclController
          ? ZyclProtocol.setColor(value.red, value.green, value.blue,
              zone: zone)
          : LenzeProtocol.setColor(value.red, value.green, value.blue);
      unawaited(_send(packet));
    });
  }

  void setBrightness(int value) {
    if (_zyclController) {
      _setStatus('Jasność nie jest jeszcze dostępna dla sterownika ZYCL.');
      return;
    }
    brightness = value;
    _notify();
    _brightnessTimer?.cancel();
    _brightnessTimer = Timer(const Duration(milliseconds: 100), () {
      unawaited(_sendLegacy(LenzeProtocol.setBrightness(value)));
    });
  }

  Future<bool> setZyclBrightness(ZyclBrightnessChannel channel, int value) {
    if (!_zyclController) {
      _setStatus('Ta regulacja jest dostępna tylko dla sterownika ZYCL.');
      return Future.value(false);
    }
    final index = ZyclBrightnessChannel.values.indexOf(channel);
    zyclBrightness[index] = value;
    brightness = value * 100 ~/ 9;
    _notify();
    return _send(ZyclProtocol.setBrightness(channel, value));
  }

  Future<bool> setFullColorEffect(int id) {
    if (!_zyclController) return _unsupportedZycl();
    return _send(ZyclProtocol.setFullColorEffect(id),
        onSent: () => selectedFullColorEffect = id);
  }

  Future<bool> setSymphonyEffect(int id) {
    if (!_zyclController) return _unsupportedZycl();
    return _send(ZyclProtocol.setSymphonyEffect(id),
        onSent: () => selectedEffect = id);
  }

  Future<bool> setEffectSwitch(int id) {
    if (!_zyclController) return _unsupportedZycl();
    return _send(ZyclProtocol.setEffectSwitch(id),
        onSent: () => selectedEffectSwitch = id);
  }

  void setSpeed(int value) {
    if (!_zyclController) {
      _setStatus('Ta regulacja jest dostępna tylko dla sterownika ZYCL.');
      return;
    }
    RangeError.checkValueInInterval(value, 1, 5, 'value');
    speed = value;
    _notify();
    _speedTimer?.cancel();
    _speedTimer = Timer(const Duration(milliseconds: 100), () {
      unawaited(_send(ZyclProtocol.setSpeed(value)));
    });
  }

  void setSoundSensitivity(int value) {
    if (!_zyclController) {
      _setStatus('Ta regulacja jest dostępna tylko dla sterownika ZYCL.');
      return;
    }
    RangeError.checkValueInInterval(value, 0, 9, 'value');
    soundSensitivity = value;
    _notify();
    _soundSensitivityTimer?.cancel();
    _soundSensitivityTimer = Timer(const Duration(milliseconds: 100), () {
      unawaited(_send(ZyclProtocol.setSoundSensitivity(value)));
    });
  }

  Future<bool> setZyclOption(int command, bool enabled) {
    if (!_zyclController) return _unsupportedZycl();
    return _send(ZyclProtocol.setVehicleOption(command, enabled),
        onSent: () => zyclOptions[command] = enabled);
  }

  Future<bool> setWelcomeMode(int id) {
    if (!_zyclController) return _unsupportedZycl();
    return _send(ZyclProtocol.setWelcomeMode(id),
        onSent: () => selectedWelcomeMode = id);
  }

  Future<bool> setWelcomeColor(int id) {
    if (!_zyclController) return _unsupportedZycl();
    return _send(ZyclProtocol.setWelcomeColor(id),
        onSent: () => selectedWelcomeColor = id);
  }

  Future<bool> setDoorWarningColor(ZyclDoorWarningColor color) {
    if (!_zyclController) return _unsupportedZycl();
    return _send(ZyclProtocol.setDoorWarningColor(color),
        onSent: () => selectedDoorWarningColor = color);
  }

  void clearSelectedEffect({required bool fullColor}) {
    if (fullColor) {
      selectedFullColorEffect = null;
    } else {
      selectedEffect = null;
    }
    _setStatus(
        'Wybór odznaczono w aplikacji; sterownik może nadal wykonywać ostatnią komendę.');
  }

  void clearSelectedWelcomeMode() {
    selectedWelcomeMode = null;
    _setStatus(
        'Wybór odznaczono w aplikacji; sterownik może nadal wykonywać ostatnią komendę.');
  }

  void clearSelectedWelcomeColor() {
    selectedWelcomeColor = null;
    _setStatus(
        'Wybór odznaczono w aplikacji; sterownik może nadal wykonywać ostatnią komendę.');
  }

  Future<bool> _unsupportedZycl() {
    _setStatus('Ta funkcja jest dostępna tylko dla sterownika ZYCL.');
    return Future.value(false);
  }

  Future<bool> setTrigger(
      {required bool secondByte, required int bit, required bool value}) {
    final mask = 1 << bit;
    final oldFlags = secondByte ? flags2 : flags1;
    final updated = value ? oldFlags | mask : oldFlags & ~mask;
    final next1 = secondByte ? flags1 : updated;
    final next2 = secondByte ? updated : flags2;
    return _sendLegacy(LenzeProtocol.setVehicleTriggers(next1, next2),
        onSent: () {
      flags1 = next1;
      flags2 = next2;
    });
  }

  Future<bool> setDirection(bool value) => _zyclController
      ? _send(ZyclProtocol.setDirection(value), onSent: () => reversed = value)
      : _sendLegacy(LenzeProtocol.setWireDirection(value),
          onSent: () => reversed = value);

  Future<bool> setLegacy(bool value) =>
      _sendLegacy(LenzeProtocol.setLegacyCompatibility(value),
          onSent: () => legacy = value);

  int generateGroupId() => Random.secure().nextInt(50001);
  Future<bool> sendGroupId(int id) => _sendLegacy(LenzeProtocol.setGroupId(id));
  Future<bool> reset() => _sendLegacy(LenzeProtocol.factoryReset());

  @override
  void dispose() {
    _disposed = true;
    _connectionGeneration++;
    _writeCharacteristic = null;
    _colorTimer?.cancel();
    _brightnessTimer?.cancel();
    _speedTimer?.cancel();
    _soundSensitivityTimer?.cancel();
    void cleanUp(Future<void>? operation) {
      if (operation != null) {
        unawaited(operation.catchError((Object error) {
          debugPrint('Błąd zamykania połączenia BLE: $error');
        }));
      }
    }

    cleanUp(_scanSubscription?.cancel());
    cleanUp(_scanningSubscription?.cancel());
    cleanUp(_connectionSubscription?.cancel());
    if (scanning) cleanUp(FlutterBluePlus.stopScan());
    final device = _device;
    if (device != null) cleanUp(device.disconnect());
    super.dispose();
  }
}
