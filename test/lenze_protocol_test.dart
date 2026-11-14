import 'package:ambient_light/protocol/lenze_protocol.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ramkowanie i suma kontrolna wszystkich bajtów payload', () {
    expect(LenzeProtocol.setPower(true), [0x7e, 4, 4, 4, 1, 0, 255, 12, 0xef]);
    expect(LenzeProtocol.setPower(false), [0x7e, 4, 4, 4, 0, 0, 255, 11, 0xef]);
    expect(LenzeProtocol.setColor(255, 0, 128),
        [0x7e, 7, 5, 3, 255, 0, 128, 142, 0xef]);
    expect(LenzeProtocol.setBrightness(100),
        [0x7e, 4, 1, 100, 0, 0, 0, 105, 0xef]);
    expect(LenzeProtocol.setDynamicMode(3, 100),
        [0x7e, 5, 3, 3, 100, 0, 111, 0xef]);
    expect(LenzeProtocol.setVehicleTriggers(15, 7),
        [0x7e, 8, 16, 15, 7, 0, 46, 0xef]);
    expect(LenzeProtocol.setWireDirection(true),
        [0x7e, 4, 17, 2, 0, 0, 0, 23, 0xef]);
    expect(LenzeProtocol.setGroupId(50000), [0x7e, 5, 18, 195, 80, 42, 0xef]);
    expect(LenzeProtocol.setLegacyCompatibility(true),
        [0x7e, 4, 19, 1, 0, 0, 24, 0xef]);
    expect(
        LenzeProtocol.factoryReset(), [0x7e, 4, 255, 85, 170, 0, 0, 2, 0xef]);
  });

  test('odrzuca wartości poza zakresem', () {
    expect(() => LenzeProtocol.setGroupId(50001), throwsRangeError);
    expect(() => LenzeProtocol.setGroupId(-1), throwsRangeError);
    expect(() => LenzeProtocol.setBrightness(101), throwsRangeError);
    expect(() => LenzeProtocol.setColor(0, -1, 0), throwsRangeError);
    expect(() => LenzeProtocol.setDynamicMode(256, 1), throwsRangeError);
    expect(() => LenzeProtocol.setVehicleTriggers(16, 0), throwsRangeError);
    expect(() => LenzeProtocol.buildPacket([256]), throwsRangeError);
  });
}
