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

  test('koduje zasilanie i trzy poziomy jasności zgodnie z przechwyceniem', () {
    expect(ascii.decode(ZyclProtocol.setPower(true)), '[0701]');
    expect(ascii.decode(ZyclProtocol.setPower(false)), '[0700]');
    expect(
        ascii.decode(
            ZyclProtocol.setBrightness(ZyclBrightnessChannel.dashboard, 5)),
        '[01015]');
    expect(
        ascii
            .decode(ZyclProtocol.setBrightness(ZyclBrightnessChannel.doors, 9)),
        '[01029]');
    expect(
        ascii.decode(ZyclProtocol.setBrightness(ZyclBrightnessChannel.feet, 1)),
        '[02001]');
    expect(() => ZyclProtocol.setBrightness(ZyclBrightnessChannel.feet, 10),
        throwsRangeError);
  });

  test('koduje tryby, efekty, prędkość i ustawienia pojazdu', () {
    expect(ascii.decode(ZyclProtocol.setFullColorEffect(20)), '[0414]');
    expect(ascii.decode(ZyclProtocol.setSymphonyEffect(0)), '[1e00]');
    expect(ascii.decode(ZyclProtocol.setSymphonyEffect(27)), '[1e1b]');
    expect(ascii.decode(ZyclProtocol.setEffectSwitch(6)), '[2906]');
    expect(ascii.decode(ZyclProtocol.setSpeed(1)), '[3E01]');
    expect(ascii.decode(ZyclProtocol.setSpeed(100)), '[3E64]');
    expect(ascii.decode(ZyclProtocol.setVehicleOption(0x31, true)), '[3101]');
    expect(ascii.decode(ZyclProtocol.setVehicleOption(0x44, false)), '[4400]');
    expect(ascii.decode(ZyclProtocol.setWelcomeMode(0)), '[3800]');
    expect(ascii.decode(ZyclProtocol.setWelcomeMode(14)), '[380e]');
    expect(() => ZyclProtocol.setFullColorEffect(21), throwsRangeError);
    expect(() => ZyclProtocol.setSymphonyEffect(28), throwsRangeError);
    expect(() => ZyclProtocol.setSpeed(0), throwsRangeError);
    expect(() => ZyclProtocol.setSpeed(101), throwsRangeError);
    expect(() => ZyclProtocol.setEffectSwitch(7), throwsRangeError);
    expect(() => ZyclProtocol.setVehicleOption(0x99, true), throwsRangeError);
    expect(() => ZyclProtocol.setWelcomeMode(15), throwsRangeError);
  });
}
