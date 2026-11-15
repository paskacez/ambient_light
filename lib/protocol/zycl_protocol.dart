import 'dart:convert';

enum ZyclColorZone { all, zone1, zone2 }

enum ZyclBrightnessChannel { dashboard, doors, feet }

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

  static List<int> setBrightness(ZyclBrightnessChannel channel, int level) {
    RangeError.checkValueInInterval(level, 0, 9, 'level');
    final command = switch (channel) {
      ZyclBrightnessChannel.dashboard => '[0101$level]',
      ZyclBrightnessChannel.doors => '[0102$level]',
      ZyclBrightnessChannel.feet => '[0200$level]',
    };
    return ascii.encode(command);
  }

  static List<int> setFullColorEffect(int effectId) =>
      _setIndexedCommand(0x04, effectId, 0x13);

  static List<int> setSymphonyEffect(int effectId) =>
      _setIndexedCommand(0x1e, effectId, 0x17);

  static List<int> setEffectSwitch(int effectId) {
    RangeError.checkValueInInterval(effectId, 1, 6, 'effectId');
    return ascii.encode('[29${_hexByte(effectId)}]');
  }

  static List<int> setSpeed(int speed) {
    RangeError.checkValueInInterval(speed, 0, 255, 'speed');
    return ascii.encode('[3E${_hexByte(speed)}]');
  }

  static List<int> setVehicleOption(int command, bool enabled) {
    if (![0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x44].contains(command)) {
      throw RangeError('Unsupported ZYCL option command: $command');
    }
    return ascii.encode('[${_hexByte(command)}${enabled ? '01' : '00'}]');
  }

  static List<int> setWelcomeMode(int modeId) {
    RangeError.checkValueInInterval(modeId, 1, 13, 'modeId');
    return ascii.encode('[38${_hexByte(modeId)}]');
  }

  static List<int> _setIndexedCommand(int command, int id, int maxId) {
    RangeError.checkValueInInterval(id, 0, maxId, 'id');
    return ascii.encode('[${_hexByte(command)}${_hexByte(id)}]');
  }

  static String _hexByte(int value) => value.toRadixString(16).padLeft(2, '0');
}
