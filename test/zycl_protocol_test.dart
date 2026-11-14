import 'dart:convert';

import 'package:ambient_light/protocol/zycl_protocol.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('kolory kodowane są jako tekst ASCII zaobserwowany w ruchu BLE', () {
    expect(ascii.decode(ZyclProtocol.setColor(255, 0, 0)), '[06ff0000]');
    expect(ascii.decode(ZyclProtocol.setColor(6, 1, 251)), '[060601fb]');
    expect(ascii.decode(ZyclProtocol.setColor(0, 0, 255)), '[060000ff]');
    expect(
        ascii.decode(
            ZyclProtocol.setColor(255, 0, 0, zone: ZyclColorZone.zone1)),
        '[10ff0000]');
    expect(
        ascii.decode(
            ZyclProtocol.setColor(6, 1, 251, zone: ZyclColorZone.zone2)),
        '[090601fb]');
  });

  test('odrzuca składowe koloru poza zakresem', () {
    expect(() => ZyclProtocol.setColor(-1, 0, 0), throwsRangeError);
    expect(() => ZyclProtocol.setColor(0, 256, 0), throwsRangeError);
    expect(() => ZyclProtocol.setColor(0, 0, 256), throwsRangeError);
  });
}
