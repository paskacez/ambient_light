/// Test Logger für AmbientCar BLE Protokol
/// Zbiera i rejestruje wszystkie operacje BLE dla celów testowania
library;

import 'dart:async';
import 'dart:io';
import 'package:intl/intl.dart';

class TestLogger {
  static final TestLogger _instance = TestLogger._internal();
  static final String _logDir = 'test_logs';
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');
  static final DateFormat _fileFormat = DateFormat('yyyyMMdd_HHmmss');

  late File _commandLogFile;
  late File _eventLogFile;
  late File _errorLogFile;
  late IOSink _commandSink;
  late IOSink _eventSink;
  late IOSink _errorSink;

  TestLogger._internal();

  static TestLogger get instance => _instance;

  Future<void> initialize() async {
    final logsDir = Directory(_logDir);
    if (!logsDir.existsSync()) {
      logsDir.createSync(recursive: true);
    }

    final timestamp = _fileFormat.format(DateTime.now());

    _commandLogFile = File('$_logDir/ble_commands_$timestamp.log');
    _eventLogFile = File('$_logDir/events_$timestamp.log');
    _errorLogFile = File('$_logDir/errors_$timestamp.log');

    _commandSink = _commandLogFile.openWrite(mode: FileMode.append);
    _eventSink = _eventLogFile.openWrite(mode: FileMode.append);
    _errorSink = _errorLogFile.openWrite(mode: FileMode.append);

    _writeEvent(_eventSink, 'Logger initialized');
  }

  void logZyclCommand(String command, List<int> data) {
    final hex = data.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');
    final ascii = String.fromCharCodes(data);
    _writeEvent(
      _commandSink,
      '[ZYCL_COMMAND] $command\n  HEX: $hex\n  ASCII: $ascii',
    );
  }

  void logFfeCommand(String command, List<int> data) {
    final hex = data.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');
    _writeEvent(
      _commandSink,
      '[FFE0_COMMAND] $command\n  HEX: $hex',
    );
  }

  void logBleEvent(String event, String details) {
    _writeEvent(_eventSink, '[BLE_EVENT] $event\n  Details: $details');
  }

  void logScanStart() {
    _writeEvent(_eventSink, '[SCAN_START] Bluetooth scan initiated');
  }

  void logScanStop(int devicesFound) {
    _writeEvent(_eventSink, '[SCAN_STOP] Found $devicesFound devices');
  }

  void logDeviceFound(String name, String id, int rssi) {
    _writeEvent(
      _eventSink,
      '[DEVICE_FOUND] Name: $name, ID: $id, RSSI: $rssi dBm',
    );
  }

  void logConnectionStart(String deviceName, String deviceId) {
    _writeEvent(
      _eventSink,
      '[CONNECTION_START] Device: $deviceName ($deviceId)',
    );
  }

  void logConnectionSuccess(
    String deviceName,
    String deviceId,
    String controllerType,
  ) {
    _writeEvent(
      _eventSink,
      '[CONNECTION_SUCCESS] Device: $deviceName ($deviceId), Type: $controllerType',
    );
  }

  void logConnectionFailure(String deviceName, String reason) {
    _writeEvent(_eventSink,
        '[CONNECTION_FAILURE] Device: $deviceName\n  Reason: $reason');
  }

  void logDisconnection(String deviceName) {
    _writeEvent(_eventSink, '[DISCONNECTION] Device: $deviceName');
  }

  void logUIAction(String action, String details) {
    _writeEvent(_eventSink, '[UI_ACTION] $action\n  Details: $details');
  }

  void logError(String error, String context, {StackTrace? stackTrace}) {
    final message = '[ERROR] $error\n  Context: $context';
    _writeEvent(_errorSink, message);
    if (stackTrace != null) {
      _errorSink.writeln('  StackTrace: $stackTrace');
    }
  }

  void logColorChange(int red, int green, int blue, String zone) {
    logUIAction('Color Changed', 'RGB($red, $green, $blue), Zone: $zone');
  }

  void logBrightnessChange(String channel, int level) {
    logUIAction('Brightness Changed', 'Channel: $channel, Level: $level');
  }

  void logEffectChange(String effectType, String effectName, int effectId) {
    logUIAction(
      'Effect Changed',
      'Type: $effectType, Name: $effectName, ID: $effectId',
    );
  }

  void logSpeedChange(int speed) {
    logUIAction('Speed Changed', 'Speed: $speed');
  }

  void logVehicleOptionChange(int command, bool enabled, String description) {
    logUIAction(
      'Vehicle Option Changed',
      'Command: 0x${command.toRadixString(16).padLeft(2, '0').toUpperCase()}, Enabled: $enabled, Description: $description',
    );
  }

  void logWelcomeModeChange(int modeId, String modeName) {
    logUIAction('Welcome Mode Changed', 'ID: $modeId, Name: $modeName');
  }

  void logPermissionRequest(String permission, bool granted) {
    _writeEvent(
      _eventSink,
      '[PERMISSION] Permission: $permission, Granted: $granted',
    );
  }

  Future<void> close() async {
    await _commandSink.close();
    await _eventSink.close();
    await _errorSink.close();
  }

  void _writeEvent(IOSink sink, String message) {
    final timestamp = _dateFormat.format(DateTime.now());
    sink.writeln('[$timestamp] $message');
    sink.writeln('---');
  }

  Future<String> getLogsAsString() async {
    final buffer = StringBuffer();

    if (await _commandLogFile.exists()) {
      buffer.writeln('=== BLE COMMANDS ===');
      buffer.write(await _commandLogFile.readAsString());
      buffer.writeln('\n');
    }

    if (await _eventLogFile.exists()) {
      buffer.writeln('=== EVENTS ===');
      buffer.write(await _eventLogFile.readAsString());
      buffer.writeln('\n');
    }

    if (await _errorLogFile.exists()) {
      buffer.writeln('=== ERRORS ===');
      buffer.write(await _errorLogFile.readAsString());
    }

    return buffer.toString();
  }

  Future<List<File>> getAllLogFiles() async {
    final logsDir = Directory(_logDir);
    if (!logsDir.existsSync()) {
      return [];
    }
    return logsDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.log'))
        .toList();
  }
}
