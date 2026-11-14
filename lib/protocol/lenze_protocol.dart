class LenzeProtocol {
  static const serviceUuid = '0000ffe0-0000-1000-8000-00805f9b34fb';
  static const writeUuid = '0000ffe1-0000-1000-8000-00805f9b34fb';

  static int _inRange(String name, int value, int max) {
    RangeError.checkValueInInterval(value, 0, max, name);
    return value;
  }

  static List<int> buildPacket(List<int> payload) {
    for (final byte in payload) {
      _inRange('payload byte', byte, 255);
    }
    final checksum = payload.fold<int>(0, (sum, byte) => sum + byte) & 0xff;
    return [0x7e, ...payload, checksum, 0xef];
  }

  static List<int> setPower(bool enabled) =>
      buildPacket([0x04, 0x04, 0x04, enabled ? 1 : 0, 0x00, 0xff]);

  static List<int> setColor(int red, int green, int blue) => buildPacket([
        0x07,
        0x05,
        0x03,
        _inRange('red', red, 255),
        _inRange('green', green, 255),
        _inRange('blue', blue, 255),
      ]);

  static List<int> setBrightness(int brightness) => buildPacket(
      [0x04, 0x01, _inRange('brightness', brightness, 100), 0, 0, 0]);

  static List<int> setDynamicMode(int modeId, int speed) => buildPacket([
        0x05,
        0x03,
        _inRange('modeId', modeId, 255),
        _inRange('speed', speed, 100),
        0,
      ]);

  static List<int> setVehicleTriggers(int flags1, int flags2) => buildPacket([
        0x08,
        0x10,
        _inRange('flags1', flags1, 0x0f),
        _inRange('flags2', flags2, 0x07),
        0,
      ]);

  static List<int> setWireDirection(bool reversed) =>
      buildPacket([0x04, 0x11, reversed ? 0x02 : 0x01, 0, 0, 0]);

  static List<int> setGroupId(int id) {
    _inRange('id', id, 50000);
    return buildPacket([0x05, 0x12, id >> 8, id & 0xff]);
  }

  static List<int> setLegacyCompatibility(bool enabled) =>
      buildPacket([0x04, 0x13, enabled ? 1 : 0, 0, 0]);

  static List<int> factoryReset() =>
      buildPacket([0x04, 0xff, 0x55, 0xaa, 0, 0]);
}
