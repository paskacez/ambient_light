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

  test('koduje zasilanie i jasność zgodnie z przechwyceniem', () {
    expect(ascii.decode(ZyclProtocol.setPower(true)), '[0701]');
    expect(ascii.decode(ZyclProtocol.setPower(false)), '[0700]');
    expect(
        ascii.decode(
            ZyclProtocol.setBrightness(ZyclBrightnessChannel.dashboard, 5)),
        '[020005]');
    expect(
        ascii
            .decode(ZyclProtocol.setBrightness(ZyclBrightnessChannel.doors, 9)),
        '[010109]');
    expect(
        ascii.decode(ZyclProtocol.setBrightness(ZyclBrightnessChannel.feet, 1)),
        '[010201]');
    expect(
        ascii.decode(
            ZyclProtocol.setBrightness(ZyclBrightnessChannel.dashboard, 0)),
        '[020000]');
    expect(
        ascii.decode(ZyclProtocol.setBrightness(ZyclBrightnessChannel.feet, 9)),
        '[010209]');
    expect(() => ZyclProtocol.setBrightness(ZyclBrightnessChannel.doors, -1),
        throwsRangeError);
    expect(() => ZyclProtocol.setBrightness(ZyclBrightnessChannel.feet, 10),
        throwsRangeError);
  });

  test('koduje ustawienia jasności i sterowania zgodnie z oryginałem', () {
    expect(
        ascii.decode(ZyclProtocol.setBrightnessPartition(
            ZyclBrightnessPartition.upperLower)),
        '[1400]');
    expect(
        ascii.decode(ZyclProtocol.setBrightnessPartition(
            ZyclBrightnessPartition.frontRear)),
        '[1401]');
    expect(ascii.decode(ZyclProtocol.setNightDimming(false)), '[1A00]');
    expect(ascii.decode(ZyclProtocol.setNightDimming(true)), '[1A01]');
    expect(
        ascii.decode(
            ZyclProtocol.setControlMethod(ZyclControlMethod.carAndPhone)),
        '[5100]');
    expect(
        ascii
            .decode(ZyclProtocol.setControlMethod(ZyclControlMethod.phoneOnly)),
        '[5101]');
    expect(
        ascii.decode(ZyclProtocol.setLightMode(ZyclLightMode.off)), '[0700]');
    expect(ascii.decode(ZyclProtocol.setLightMode(ZyclLightMode.on)), '[0701]');
    expect(
        ascii.decode(ZyclProtocol.setLightMode(ZyclLightMode.followHeadlights)),
        '[0702]');
  });

  test('koduje tryby, efekty, prędkość i ustawienia pojazdu', () {
    expect(ascii.decode(ZyclProtocol.setFullColorEffect(20)), '[0414]');
    expect(ascii.decode(ZyclProtocol.setSymphonyEffect(0)), '[1e00]');
    expect(ascii.decode(ZyclProtocol.setSymphonyEffect(27)), '[1e1b]');
    expect(ascii.decode(ZyclProtocol.setEffectSwitch(6)), '[2906]');
    expect(ascii.decode(ZyclProtocol.setSpeed(1)), '[0B01]');
    expect(ascii.decode(ZyclProtocol.setSpeed(3)), '[0B03]');
    expect(ascii.decode(ZyclProtocol.setSpeed(5)), '[0B05]');
    expect(ascii.decode(ZyclProtocol.setDirection(false)), '[0C00]');
    expect(ascii.decode(ZyclProtocol.setDirection(true)), '[0C01]');
    expect(ascii.decode(ZyclProtocol.setVehicleOption(0x31, true)), '[3101]');
    expect(ascii.decode(ZyclProtocol.setVehicleOption(0x44, false)), '[4400]');
    expect(ascii.decode(ZyclProtocol.setWelcomeColor(0)), '[3800]');
    expect(ascii.decode(ZyclProtocol.setWelcomeColor(14)), '[380e]');
    for (var id = 0; id <= 5; id++) {
      expect(ascii.decode(ZyclProtocol.setWelcomeMode(id)), '[390$id]');
    }
    expect(() => ZyclProtocol.setFullColorEffect(21), throwsRangeError);
    expect(() => ZyclProtocol.setSymphonyEffect(28), throwsRangeError);
    expect(() => ZyclProtocol.setSpeed(0), throwsRangeError);
    expect(() => ZyclProtocol.setSpeed(6), throwsRangeError);
    expect(() => ZyclProtocol.setEffectSwitch(7), throwsRangeError);
    expect(() => ZyclProtocol.setVehicleOption(0x99, true), throwsRangeError);
    expect(() => ZyclProtocol.setWelcomeColor(15), throwsRangeError);
    expect(() => ZyclProtocol.setWelcomeMode(-1), throwsRangeError);
    expect(() => ZyclProtocol.setWelcomeMode(6), throwsRangeError);
  });

  test('koduje poziomy czułości dźwięku zaobserwowane w oryginale', () {
    for (var level = 0; level <= 9; level++) {
      expect(ascii.decode(ZyclProtocol.setSoundSensitivity(level)),
          '[03000$level]');
    }
    expect(() => ZyclProtocol.setSoundSensitivity(-1), throwsRangeError);
    expect(() => ZyclProtocol.setSoundSensitivity(10), throwsRangeError);
  });

  test('koduje kolory ostrzeżenia drzwi zaobserwowane w oryginale', () {
    expect(
        ascii
            .decode(ZyclProtocol.setDoorWarningColor(ZyclDoorWarningColor.red)),
        '[4600]');
    expect(
        ascii.decode(
            ZyclProtocol.setDoorWarningColor(ZyclDoorWarningColor.yellow)),
        '[4601]');
    expect(
        ascii.decode(
            ZyclProtocol.setDoorWarningColor(ZyclDoorWarningColor.pink)),
        '[4602]');
    expect(
        ascii.decode(
            ZyclProtocol.setDoorWarningColor(ZyclDoorWarningColor.blue)),
        '[4603]');
  });
}
