---
name: ble-protocol
description: Change or investigate AmbientCar BLE discovery, connections, permissions or Lenze and ZYCL commands safely.
---

# BLE and controller protocol workflow

1. Read `README.md`, the relevant `lib/protocol` builder, `BleService` and
   related tests. Check whether a behavior is confirmed or experimental before
   modifying it; do not infer unobserved commands or device capabilities.
2. Keep Lenze packet construction in `LenzeProtocol` and ZYCL command
   construction in `ZyclProtocol`. Lenze uses FFE0/FFE1 and a payload checksum;
   ZYCL uses FFE0, FFE1 notifications and ASCII bracket commands written to
   FFE2. Do not mix the two protocols.
3. Preserve connection lifecycle, serialized writes, permission handling and
   visible error reporting. UI state is local and sending a command does not
   confirm that the controller executed it.
4. Add focused protocol or service tests for changed behavior, including
   boundaries and failure cases where applicable. Run the relevant tests,
   such as `flutter test test/lenze_protocol_test.dart test/zycl_protocol_test.dart`,
   and `flutter analyze` for Dart changes.
5. Update the documented limitations when behavior or evidence changes.
   Never enable unconfirmed factory-panel commands based on speculation.
   Physical tests must be performed while parked, and reset must not be tested
   without the owner's informed consent. Report hardware verification separately.
