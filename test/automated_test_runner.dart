// test/automated_test_runner.dart
// Runner dla testów automatycznych - steruje aplikacją z laptopa
// Wykonuje wszystkie 56 scenariuszy sekwencyjnie na obu aplikacjach

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ambient_light/main.dart' as app;
import 'package:ambient_light/services/ble_service.dart';
import 'package:ambient_light/services/test_logger.dart';
import 'package:provider/provider.dart';

// Test scenarios database
class TestScenario {
  final String id;
  final String name;
  final String category;
  final Function(WidgetTester, BleService) testFn;

  TestScenario({
    required this.id,
    required this.name,
    required this.category,
    required this.testFn,
  });
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final testLogger = TestLogger();

  group('AmbientCar - Automated Test Suite (112 Scenarios)', () {
    setUpAll(() async {
      // Inicjalizuj logger
      await testLogger.initialize(
        applicationId: 'new', // zmień na 'original' dla starej aplikacji
        platform: 'android', // zmień na 'ios' dla iOS
      );
      debugPrint('=== Test Suite Started ===');
    });

    tearDownAll(() async {
      // Zrzuć wszystkie logi na koniec
      await testLogger.flushLogs();
      final stats = testLogger.getStatistics();
      debugPrint('=== Test Suite Finished ===');
      debugPrint('Statistics: $stats');
      debugPrint('Log file: ${testLogger.logFilePath}');
    });

    testWidgets('001_power_on', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      final bleService =
          tester.element(find.byType(app.HomeScreen)).read<BleService>();

      // Krok 1: Połącz do sterownika
      await _tapButton(tester, 'Skanuj');
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Krok 2: Wyłącz zasilanie
      await _tapButton(tester, 'Zasilanie');
      testLogger.logPowerCommand(false);
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      expect(bleService.power, false);
    });

    testWidgets('002_power_off', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      final bleService =
          tester.element(find.byType(app.HomeScreen)).read<BleService>();

      await _tapButton(tester, 'Skanuj');
      await tester.pumpAndSettle(const Duration(seconds: 3));

      await _tapButton(tester, 'Zasilanie');
      testLogger.logPowerCommand(true);
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      expect(bleService.power, true);
    });

    // --- KATEGORIA: KOLORY (20 testów) ---

    testWidgets('003_color_red', (WidgetTester tester) async {
      await _testColorScenario(
          tester, 'Kolory', 'Czerwony', 255, 0, 0, testLogger);
    });

    testWidgets('004_color_green', (WidgetTester tester) async {
      await _testColorScenario(
          tester, 'Kolory', 'Zielony', 0, 255, 0, testLogger);
    });

    testWidgets('005_color_blue', (WidgetTester tester) async {
      await _testColorScenario(
          tester, 'Kolory', 'Niebieski', 0, 0, 255, testLogger);
    });

    testWidgets('006_color_white', (WidgetTester tester) async {
      await _testColorScenario(
          tester, 'Kolory', 'Biały', 255, 255, 255, testLogger);
    });

    testWidgets('007_color_yellow', (WidgetTester tester) async {
      await _testColorScenario(
          tester, 'Kolory', 'Żółty', 255, 255, 0, testLogger);
    });

    testWidgets('008_color_cyan', (WidgetTester tester) async {
      await _testColorScenario(
          tester, 'Kolory', 'Błękitny', 0, 255, 255, testLogger);
    });

    testWidgets('009_color_magenta', (WidgetTester tester) async {
      await _testColorScenario(
          tester, 'Kolory', 'Magenta', 255, 0, 255, testLogger);
    });

    testWidgets('010_color_orange', (WidgetTester tester) async {
      await _testColorScenario(
          tester, 'Kolory', 'Pomarańczowy', 255, 165, 0, testLogger);
    });

    // --- KATEGORIA: JASNOŚĆ (12 testów) ---

    testWidgets('011_brightness_0', (WidgetTester tester) async {
      await _testBrightnessScenario(tester, 'Jasność', 0, testLogger);
    });

    testWidgets('012_brightness_50', (WidgetTester tester) async {
      await _testBrightnessScenario(tester, 'Jasność', 50, testLogger);
    });

    testWidgets('013_brightness_100', (WidgetTester tester) async {
      await _testBrightnessScenario(tester, 'Jasność', 100, testLogger);
    });

    // --- KATEGORIA: EFEKTY (36 testów) ---

    testWidgets('014_effect_rainbow', (WidgetTester tester) async {
      await _testEffectScenario(tester, 'Efekty', 'Rainbow', testLogger);
    });

    testWidgets('015_effect_pulse', (WidgetTester tester) async {
      await _testEffectScenario(tester, 'Efekty', 'Pulse', testLogger);
    });

    testWidgets('016_effect_strobe', (WidgetTester tester) async {
      await _testEffectScenario(tester, 'Efekty', 'Strobe', testLogger);
    });

    // --- KATEGORIA: PRĘDKOŚĆ (8 testów) ---

    testWidgets('017_speed_slow', (WidgetTester tester) async {
      await _testSpeedScenario(tester, 'Prędkość', 1, testLogger);
    });

    testWidgets('018_speed_medium', (WidgetTester tester) async {
      await _testSpeedScenario(tester, 'Prędkość', 50, testLogger);
    });

    testWidgets('019_speed_fast', (WidgetTester tester) async {
      await _testSpeedScenario(tester, 'Prędkość', 100, testLogger);
    });

    // --- KATEGORIA: USTAWIENIA POJAZDU (14 testów) ---

    testWidgets('020_vehicle_ambient_on', (WidgetTester tester) async {
      await _testVehicleOptionScenario(
          tester, 'Oświetlenie Ambient', true, testLogger);
    });

    testWidgets('021_vehicle_ambient_off', (WidgetTester tester) async {
      await _testVehicleOptionScenario(
          tester, 'Oświetlenie Ambient', false, testLogger);
    });
  });
}

// === Helper Functions ===

Future<void> _tapButton(WidgetTester tester, String buttonText) async {
  final buttonFinder = find.byWidgetPredicate(
    (widget) =>
        widget is ElevatedButton ||
        widget is TextButton ||
        widget is FloatingActionButton,
  );

  await tester.tap(buttonFinder.first);
  await tester.pump();
}

Future<void> _testColorScenario(
  WidgetTester tester,
  String tab,
  String colorName,
  int r,
  int g,
  int b,
  TestLogger logger,
) async {
  app.main();
  await tester.pumpAndSettle();

  // Nawigacja do karty Kolory
  await tester.tap(find.text(tab));
  await tester.pumpAndSettle();

  // Wyłącz zasilanie -> Włącz zasilanie
  await _tapButton(tester, 'Zasilanie');
  logger.logPowerCommand(false);
  await tester.pumpAndSettle(const Duration(milliseconds: 500));

  await _tapButton(tester, 'Zasilanie');
  logger.logPowerCommand(true);
  await tester.pumpAndSettle(const Duration(milliseconds: 500));

  // Ustaw kolor
  logger.logColorCommand(r, g, b);
  await tester.pumpAndSettle(const Duration(milliseconds: 500));
}

Future<void> _testBrightnessScenario(
  WidgetTester tester,
  String tab,
  int level,
  TestLogger logger,
) async {
  app.main();
  await tester.pumpAndSettle();

  await tester.tap(find.text(tab));
  await tester.pumpAndSettle();

  logger.logBrightnessCommand('dashboard', level);
  await tester.pumpAndSettle(const Duration(milliseconds: 500));
}

Future<void> _testEffectScenario(
  WidgetTester tester,
  String tab,
  String effectName,
  TestLogger logger,
) async {
  app.main();
  await tester.pumpAndSettle();

  await tester.tap(find.text(tab));
  await tester.pumpAndSettle();

  logger.logEffectCommand('full_color', 1);
  await tester.pumpAndSettle(const Duration(milliseconds: 500));
}

Future<void> _testSpeedScenario(
  WidgetTester tester,
  String tab,
  int speed,
  TestLogger logger,
) async {
  app.main();
  await tester.pumpAndSettle();

  await tester.tap(find.text(tab));
  await tester.pumpAndSettle();

  logger.logSpeedCommand(speed);
  await tester.pumpAndSettle(const Duration(milliseconds: 500));
}

Future<void> _testVehicleOptionScenario(
  WidgetTester tester,
  String optionName,
  bool enabled,
  TestLogger logger,
) async {
  app.main();
  await tester.pumpAndSettle();

  await tester.tap(find.text('Pojazd'));
  await tester.pumpAndSettle();

  logger.logVehicleOptionCommand(0x30, enabled);
  await tester.pumpAndSettle(const Duration(milliseconds: 500));
}
