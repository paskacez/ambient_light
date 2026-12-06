import 'dart:convert';

enum ZyclColorZone { all, zone1, zone2 }

enum ZyclBrightnessChannel { dashboard, doors, feet }

enum ZyclBrightnessPartition { upperLower, frontRear }

enum ZyclControlMethod { carAndPhone, phoneOnly }

enum ZyclLightMode { off, on, followHeadlights }

enum ZyclDoorWarningColor { red, yellow, pink, blue }

class ZyclProtocol {
  static const serviceUuid = '0000ffe0-0000-1000-8000-00805f9b34fb';
  static const notifyUuid = '0000ffe1-0000-1000-8000-00805f9b34fb';
  static const writeUuid = '0000ffe2-0000-1000-8000-00805f9b34fb';

  static List<int> setColor(int red, int green, int blue,
      {ZyclColorZone zone = ZyclColorZone.all}) {
    String hex(int value, String name) {
      RangeError.checkValueInInterval(value, 0, 255, name);
      return value.toRadixString(16).padLeft(2, '0');
    }

    final prefix = switch (zone) {
      ZyclColorZone.all => '06',
      ZyclColorZone.zone1 => '10',
      ZyclColorZone.zone2 => '09',
    };
    return ascii.encode(
        '[$prefix${hex(red, 'red')}${hex(green, 'green')}${hex(blue, 'blue')}]');
  }

  static List<int> setPower(bool enabled) =>
      ascii.encode(enabled ? '[0701]' : '[0700]');

  static List<int> setLightMode(ZyclLightMode mode) => ascii.encode(
        switch (mode) {
          ZyclLightMode.off => '[0700]',
          ZyclLightMode.on => '[0701]',
          ZyclLightMode.followHeadlights => '[0702]',
        },
      );

  static List<int> setBrightnessPartition(ZyclBrightnessPartition partition) =>
      ascii.encode(switch (partition) {
        ZyclBrightnessPartition.upperLower => '[1400]',
        ZyclBrightnessPartition.frontRear => '[1401]',
      });

  static List<int> setNightDimming(bool enabled) =>
      ascii.encode(enabled ? '[1A01]' : '[1A00]');

  static List<int> setControlMethod(ZyclControlMethod method) =>
      ascii.encode(switch (method) {
        ZyclControlMethod.carAndPhone => '[5100]',
        ZyclControlMethod.phoneOnly => '[5101]',
      });

  static List<int> setBrightness(ZyclBrightnessChannel channel, int level) {
    RangeError.checkValueInInterval(level, 0, 9, 'level');
    final command = switch (channel) {
      ZyclBrightnessChannel.dashboard => '[02000$level]',
      ZyclBrightnessChannel.doors => '[01010$level]',
      ZyclBrightnessChannel.feet => '[01020$level]',
    };
    return ascii.encode(command);
  }

  static List<int> setSoundSensitivity(int level) {
    RangeError.checkValueInInterval(level, 0, 9, 'level');
    return ascii.encode('[03000$level]');
  }

  static List<int> setFullColorEffect(int effectId) =>
      _setIndexedCommand(0x04, effectId, 0x14);

  static List<int> setSymphonyEffect(int effectId) =>
      _setIndexedCommand(0x1e, effectId, 0x1b);

  static List<int> setEffectSwitch(int effectId) {
    RangeError.checkValueInInterval(effectId, 1, 6, 'effectId');
    return ascii.encode('[29${_hexByte(effectId)}]');
  }

  static List<int> setSpeed(int speed) {
    RangeError.checkValueInInterval(speed, 1, 5, 'speed');
    return ascii.encode('[0B${_hexByte(speed)}]');
  }

  static List<int> setDirection(bool reversed) =>
      ascii.encode(reversed ? '[0C01]' : '[0C00]');

  static List<int> setVehicleOption(int command, bool enabled) {
    if (![0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x44].contains(command)) {
      throw RangeError('Unsupported ZYCL option command: $command');
    }
    return ascii.encode('[${_hexByte(command)}${enabled ? '01' : '00'}]');
  }

  static List<int> setWelcomeColor(int colorId) {
    RangeError.checkValueInInterval(colorId, 0, 14, 'colorId');
    return ascii.encode('[38${_hexByte(colorId)}]');
  }

  static List<int> setWelcomeMode(int modeId) =>
      _setIndexedCommand(0x39, modeId, 5);

  static List<int> setDoorWarningColor(ZyclDoorWarningColor color) =>
      _setIndexedCommand(0x46, color.index, 3);

  static List<int> _setIndexedCommand(int command, int id, int maxId) {
    RangeError.checkValueInInterval(id, 0, maxId, 'id');
    return ascii.encode('[${_hexByte(command)}${_hexByte(id)}]');
  }

  static String _hexByte(int value) => value.toRadixString(16).padLeft(2, '0');
}
