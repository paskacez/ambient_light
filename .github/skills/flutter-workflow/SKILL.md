---
name: flutter-workflow
description: Implement and validate Flutter and Dart changes in the AmbientCar application, including widgets, Provider state and focused tests.
---

# Flutter workflow

1. Read the relevant screen, widget or service and its existing tests before
   changing behavior. Keep the Polish interface and existing Material theme.
2. Follow the existing Provider/ChangeNotifier state flow. Surface failures to
   users where appropriate and manage asynchronous work and disposal safely.
3. Add focused tests for changed behavior in the existing `test` files when
   practical. Widget tests use fake `BleService` implementations; avoid
   requiring a physical controller for automated tests.
4. Run the smallest relevant test, for example
   `flutter test test/widget_test.dart`, and run `flutter analyze` for Dart
   changes. Report failures or unavailable tools rather than claiming success.
5. For permission, platform or BLE changes, distinguish automated checks from
   Android/iOS device testing. See `README.md` for platform requirements and
   hardware test precautions.
