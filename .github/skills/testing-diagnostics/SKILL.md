---
name: testing-diagnostics
description: Diagnose failures and plan or run focused Flutter, widget and BLE tests for the AmbientCar application.
---

# Testing and diagnostics

1. Establish the observed behavior, expected result and reproduction steps.
   Inspect the relevant code, tests and error output before proposing a cause.
   Distinguish evidence from hypotheses and avoid exposing sensitive log data.
2. Start with the smallest relevant existing test:
   - UI and interaction: `flutter test test/widget_test.dart`
   - BLE discovery: `flutter test test/ble_device_filter_test.dart`
   - Protocol packets: `flutter test test/lenze_protocol_test.dart test/zycl_protocol_test.dart`
3. Reproduce the failure when possible. Add a focused regression test for the
   actual behavior and edge cases, using existing test patterns and fake
   services instead of requiring BLE hardware. Avoid tests of implementation
   details or unrelated changes.
4. Run `flutter analyze` for Dart changes and broaden to `flutter test` when
   warranted. If a tool or dependency is missing, report the exact failure and
   resolve it only as needed. Do not claim a test passed if it was not run.
5. For BLE issues, also use `ble-protocol`: investigate permissions, scanning,
   connection, write and disconnect behavior without inventing protocol frames.
   Automated tests do not establish physical controller or platform behavior.
   Consult `README.md` for device precautions; test only while parked and never
   initiate a factory reset without informed consent.
6. Report reproduction, commands and results, root cause or remaining
   hypotheses, and any unverified Android, iOS or hardware behavior separately.
