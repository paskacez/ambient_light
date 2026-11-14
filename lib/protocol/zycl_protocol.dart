import 'dart:convert';

enum ZyclColorZone { all, zone1, zone2 }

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
}
