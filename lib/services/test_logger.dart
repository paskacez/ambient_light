// lib/services/test_logger.dart
// Zaawansowany logger dla testów automatycznych
// Zbiera wszystkie komendy BLE w formacie JSON dla łatwej analizy

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

enum BleCommandType {
  power,
  color,
  brightness,
  effect,
  speed,
  vehicleOption,
  welcomeMode,
  other
}

class BleLogEntry {
  final DateTime timestamp;
  final String command;
  final String hexCommand;
  final BleCommandType type;
  final Map<String, dynamic> parsedData;
  final String applicationId; // 'original' or 'new'
  final String platform; // 'android' or 'ios'

  BleLogEntry({
    required this.timestamp,
    required this.command,
    required this.hexCommand,
    required this.type,
    required this.parsedData,
    required this.applicationId,
    required this.platform,
  });

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'timestamp_ms': timestamp.millisecondsSinceEpoch,
        'command': command,
        'hex_command': hexCommand,
        'type': type.name,
        'parsed_data': parsedData,
        'application_id': applicationId,
        'platform': platform,
      };

  @override
  String toString() => jsonEncode(toJson());
}

class TestLogger {
  static final TestLogger _instance = TestLogger._internal();
  final List<BleLogEntry> _logs = [];
  late String _logFilePath;
  late String _applicationId;
  late String _platform;

  factory TestLogger() {
    return _instance;
  }

  TestLogger._internal();

  Future<void> initialize({
    required String applicationId, // 'original' or 'new'
    required String platform, // 'android' or 'ios'
    String? logDirectory,
  }) async {
    _applicationId = applicationId;
    _platform = platform;

    final dir = logDirectory ?? (await _getDefaultLogDirectory());
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    _logFilePath = '$dir/ble_log_${applicationId}_${platform}_$timestamp.jsonl';

    debugPrint('TestLogger initialized: $_logFilePath');
  }

  Future<String> _getDefaultLogDirectory() async {
    if (Platform.isAndroid || Platform.isIOS) {
      // Na urządzeniu: /sdcard/Documents lub ekwiwalent
      return '/sdcard/Documents';
    } else {
      // Na laptopie (dev mode)
      return './logs';
    }
  }

  void logBleCommand(
    String command,
    String hexCommand,
    BleCommandType type, {
    Map<String, dynamic>? parsedData,
  }) {
    final entry = BleLogEntry(
      timestamp: DateTime.now(),
      command: command,
      hexCommand: hexCommand,
      type: type,
      parsedData: parsedData ?? {},
      applicationId: _applicationId,
      platform: _platform,
    );

    _logs.add(entry);
    debugPrint('[BLE Log] ${entry.type.name}: $command');

    // Zapisz do pliku asynchronicznie
    _writeLogEntryToFile(entry);
  }

  void logPowerCommand(bool enabled) {
    logBleCommand(
      enabled ? '[0701]' : '[0700]',
      enabled ? '0701' : '0700',
      BleCommandType.power,
      parsedData: {'enabled': enabled},
    );
  }

  void logColorCommand(int red, int green, int blue, {String zone = 'all'}) {
    final hexColor = '${_toHex(red)}${_toHex(green)}${_toHex(blue)}';
    final zonePrefix = switch (zone) {
      'zone1' => '10',
      'zone2' => '09',
      _ => '06',
    };

    logBleCommand(
      '[$zonePrefix$hexColor]',
      zonePrefix + hexColor,
      BleCommandType.color,
      parsedData: {
        'red': red,
        'green': green,
        'blue': blue,
        'zone': zone,
      },
    );
  }

  void logBrightnessCommand(String channel, int level) {
    final channelCode = switch (channel) {
      'doors' => '0102',
      'feet' => '0200',
      _ => '0101',
    };

    logBleCommand(
      '[$channelCode$level]',
      channelCode + level.toString(),
      BleCommandType.brightness,
      parsedData: {
        'channel': channel,
        'level': level,
      },
    );
  }

  void logEffectCommand(String effectType, int effectId) {
    final commandPrefix = switch (effectType) {
      'full_color' => '04',
      'symphony' => '1e',
      'switch' => '29',
      _ => '04',
    };

    logBleCommand(
      '[$commandPrefix${_toHex(effectId)}]',
      commandPrefix + _toHex(effectId),
      BleCommandType.effect,
      parsedData: {
        'effect_type': effectType,
        'effect_id': effectId,
      },
    );
  }

  void logSpeedCommand(int speed) {
    logBleCommand(
      '[3E${_toHex(speed)}]',
      '3E${_toHex(speed)}',
      BleCommandType.speed,
      parsedData: {'speed': speed},
    );
  }

  void logVehicleOptionCommand(int command, bool enabled) {
    logBleCommand(
      '[${_toHex(command)}${enabled ? '01' : '00'}]',
      _toHex(command) + (enabled ? '01' : '00'),
      BleCommandType.vehicleOption,
      parsedData: {
        'command': command,
        'enabled': enabled,
      },
    );
  }

  Future<void> _writeLogEntryToFile(BleLogEntry entry) async {
    try {
      final file = File(_logFilePath);
      await file.create(recursive: true);
      await file.writeAsString('$entry\n', mode: FileMode.append);
    } catch (e) {
      debugPrint('Error writing log entry: $e');
    }
  }

  Future<void> flushLogs() async {
    try {
      final file = File(_logFilePath);
      await file.create(recursive: true);

      for (final entry in _logs) {
        await file.writeAsString('$entry\n', mode: FileMode.append);
      }

      debugPrint('Logs flushed to: $_logFilePath');
    } catch (e) {
      debugPrint('Error flushing logs: $e');
    }
  }

  List<BleLogEntry> getLogs() => List.unmodifiable(_logs);

  Map<String, int> getStatistics() {
    final stats = <String, int>{};
    for (final entry in _logs) {
      stats.update(
        entry.type.name,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    return stats;
  }

  String _toHex(int value) => value.toRadixString(16).padLeft(2, '0');

  Future<void> clearLogs() async {
    _logs.clear();
  }

  String get logFilePath => _logFilePath;
}
