import 'dart:async';

import 'package:ambient_light/main.dart';
import 'package:ambient_light/protocol/zycl_protocol.dart';
import 'package:ambient_light/screens/color_tab.dart';
import 'package:ambient_light/screens/effects_tab.dart';
import 'package:ambient_light/screens/factory_settings_screen.dart';
import 'package:ambient_light/screens/settings_tab.dart';
import 'package:ambient_light/screens/vehicle_tab.dart';
import 'package:ambient_light/services/ble_service.dart';
import 'package:ambient_light/widgets/ambientcar_startup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeBleService extends BleService {
  int? sentGroupId;
  bool resetSent = false;
  @override
  bool get connected => true;

  @override
  Future<bool> setPower(bool value) async {
    power = value;
    notifyListeners();
    return true;
  }

  @override
  Future<bool> setTrigger(
      {required bool secondByte, required int bit, required bool value}) async {
    final oldFlags = secondByte ? flags2 : flags1;
    final updated = value ? oldFlags | (1 << bit) : oldFlags & ~(1 << bit);
    if (secondByte) {
      flags2 = updated;
    } else {
      flags1 = updated;
    }
    notifyListeners();
    return true;
  }

  @override
  Future<bool> sendGroupId(int id) async {
    sentGroupId = id;
    return true;
  }

  @override
  Future<bool> reset() async {
    resetSent = true;
    return true;
  }
}

class FakeZyclBleService extends FakeBleService {
  Color? selectedColor;
  final List<int> sentFullColorEffects = [];
  int? selectedBrightness;
  int? selectedVehicleOption;
  int? selectedSpeed;
  int? selectedSoundSensitivity;
  int? sentEffectSwitch;
  ZyclDoorWarningColor? sentDoorWarningColor;
  bool? selectedDirection;
  bool rejectNewSettings = false;

  @override
  bool get supportsLegacyControls => false;

  @override
  bool get supportsZyclZones => true;

  @override
  Future<bool> setPower(bool value) async {
    power = value;
    selectedLightMode = value ? ZyclLightMode.on : ZyclLightMode.off;
    notifyListeners();
    return true;
  }

  @override
  Future<bool> setZyclLightMode(ZyclLightMode mode) async {
    if (rejectNewSettings) return false;
    if (mode != ZyclLightMode.followHeadlights) {
      return setPower(mode == ZyclLightMode.on);
    }
    selectedLightMode = mode;
    notifyListeners();
    return true;
  }

  @override
  Future<bool> setZyclBrightnessPartition(
      ZyclBrightnessPartition partition) async {
    if (rejectNewSettings) return false;
    selectedBrightnessPartition = partition;
    notifyListeners();
    return true;
  }

  @override
  Future<bool> setZyclNightDimming(bool enabled) async {
    if (rejectNewSettings) return false;
    selectedNightDimming = enabled;
    notifyListeners();
    return true;
  }

  @override
  Future<bool> setZyclControlMethod(ZyclControlMethod method) async {
    if (rejectNewSettings) return false;
    selectedControlMethod = method;
    notifyListeners();
    return true;
  }

  @override
  void setSpeed(int value) {
    selectedSpeed = value;
    speed = value;
    notifyListeners();
  }

  @override
  void setSoundSensitivity(int value) {
    selectedSoundSensitivity = value;
    soundSensitivity = value;
    notifyListeners();
  }

  @override
  Future<bool> setDirection(bool value) async {
    selectedDirection = value;
    reversed = value;
    notifyListeners();
    return true;
  }

  @override
  void setColor(Color value) {
    selectedColor = value;
  }

  @override
  Future<bool> setZyclBrightness(
      ZyclBrightnessChannel channel, int value) async {
    selectedBrightness = value;
    return true;
  }

  @override
  Future<bool> setFullColorEffect(int id) async {
    sentFullColorEffects.add(id);
    selectedFullColorEffect = id;
    notifyListeners();
    return true;
  }

  @override
  Future<bool> setSymphonyEffect(int id) async {
    selectedEffect = id;
    notifyListeners();
    return true;
  }

  @override
  Future<bool> setEffectSwitch(int id) async {
    sentEffectSwitch = id;
    selectedEffectSwitch = id;
    notifyListeners();
    return true;
  }

  @override
  Future<bool> setWelcomeMode(int id) async {
    selectedWelcomeMode = id;
    notifyListeners();
    return true;
  }

  @override
  Future<bool> setWelcomeColor(int id) async {
    selectedWelcomeColor = id;
    notifyListeners();
    return true;
  }

  @override
  Future<bool> setDoorWarningColor(ZyclDoorWarningColor color) async {
    sentDoorWarningColor = color;
    selectedDoorWarningColor = color;
    notifyListeners();
    return true;
  }

  @override
  Future<bool> setZyclOption(int command, bool enabled) async {
    selectedVehicleOption = command;
    zyclOptions[command] = enabled;
    return true;
  }
}

void main() {
  testWidgets('warianty nie sugerują niepotwierdzonych efektów',
      (tester) async {
    final ble = FakeZyclBleService();
    await tester.pumpWidget(ChangeNotifierProvider<BleService>.value(
      value: ble,
      child: const MaterialApp(home: Scaffold(body: EffectsTab())),
    ));
    await tester.scrollUntilVisible(
      find.text('Wariant 6'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Pulsowanie'), findsNothing);
    expect(find.text('Stroboskop'), findsNothing);
    await tester.tap(find.text('Wariant 6'));
    await tester.pump();
    expect(ble.sentEffectSwitch, 6);
    expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Wariant 6'))
            .selected,
        isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    ble.dispose();
  });

  testWidgets('nazwy pierwszych trybów odpowiadają porównaniu z oryginałem',
      (tester) async {
    final ble = FakeZyclBleService();
    await tester.pumpWidget(ChangeNotifierProvider<BleService>.value(
      value: ble,
      child: const MaterialApp(home: Scaffold(body: EffectsTab())),
    ));
    await tester.ensureVisible(find.text('Wielokolorowy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wielokolorowy'));
    await tester.pump();
    expect(ble.sentFullColorEffects, [1]);
    await tester.ensureVisible(find.text('Losowy kolor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Losowy kolor'));
    await tester.pump();
    expect(ble.sentFullColorEffects, [1, 2]);
    await tester.ensureVisible(find.text('Symphony'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Symphony'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Oddech'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oddech'));
    await tester.pump();
    expect(ble.selectedEffect, 2);
    await tester.pumpWidget(const SizedBox.shrink());
    ble.dispose();
  });

  testWidgets('ustawienia ZYCL nie zgadują stanu i reagują na wybór',
      (tester) async {
    final ble = FakeZyclBleService();
    await tester.pumpWidget(ChangeNotifierProvider<BleService>.value(
      value: ble,
      child: const MaterialApp(home: Scaffold(body: SettingsTab())),
    ));
    for (final label in [
      'Góra i dół',
      'Przód i tył',
      'Nocne wyłączone',
      'Nocne włączone',
      'Samochód i telefon',
      'Tylko telefon',
      'Włącz',
      'Wyłącz',
      'Podążaj za reflektorami',
    ]) {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
              .selected,
          isFalse);
    }

    Future<void> tapChoice(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pump();
    }

    await tapChoice('Góra i dół');
    expect(ble.selectedBrightnessPartition, ZyclBrightnessPartition.upperLower);
    await tapChoice('Przód i tył');
    expect(ble.selectedBrightnessPartition, ZyclBrightnessPartition.frontRear);
    await tapChoice('Nocne włączone');
    expect(ble.selectedNightDimming, isTrue);
    await tapChoice('Nocne wyłączone');
    expect(ble.selectedNightDimming, isFalse);
    await tapChoice('Tylko telefon');
    expect(ble.selectedControlMethod, ZyclControlMethod.phoneOnly);
    await tapChoice('Samochód i telefon');
    expect(ble.selectedControlMethod, ZyclControlMethod.carAndPhone);
    await tapChoice('Podążaj za reflektorami');
    expect(ble.selectedLightMode, ZyclLightMode.followHeadlights);
    await tapChoice('Włącz');
    expect(ble.selectedLightMode, ZyclLightMode.on);
    expect(ble.power, isTrue);
    await tapChoice('Wyłącz');
    expect(ble.selectedLightMode, ZyclLightMode.off);
    expect(ble.power, isFalse);

    ble.rejectNewSettings = true;
    await tapChoice('Góra i dół');
    expect(ble.selectedBrightnessPartition, ZyclBrightnessPartition.frontRear);
    await tester.pumpWidget(const SizedBox.shrink());
    ble.dispose();
  });

  testWidgets('tryb reflektorów blokuje niejednoznaczne przełączniki zasilania',
      (tester) async {
    final ble = FakeZyclBleService();
    await tester.pumpWidget(ChangeNotifierProvider<BleService>.value(
      value: ble,
      child: const AmbientApp(),
    ));
    await tester.pumpAndSettle();
    await ble.setZyclLightMode(ZyclLightMode.followHeadlights);
    await tester.pump();
    expect(tester.widget<Switch>(find.byType(Switch).first).onChanged, isNull);
    await tester.tap(find.text('Pojazd').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SwitchListTile>(find.widgetWithText(
              SwitchListTile, 'Aktywne Oświetlenie Ambientowe'))
          .onChanged,
      isNull,
    );
    expect(find.textContaining('poprzedni wybór ręczny'), findsOneWidget);
    await ble.setZyclLightMode(ZyclLightMode.on);
    await tester.pump();
    expect(
        tester.widget<Switch>(find.byType(Switch).first).onChanged, isNotNull);
    expect(ble.power, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    ble.dispose();
  });

  testWidgets('nowe ustawienia mieszczą się przy powiększonym tekście',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final ble = FakeZyclBleService();
    await tester.pumpWidget(ChangeNotifierProvider<BleService>.value(
      value: ble,
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
          child: child!,
        ),
        home: const Scaffold(body: SettingsTab()),
      ),
    ));
    await tester.scrollUntilVisible(
      find.text('Podążaj za reflektorami'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Podążaj za reflektorami'));
    await tester.pump();
    expect(ble.selectedLightMode, ZyclLightMode.followHeadlights);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    ble.dispose();
  });

  test('ustawienia ZYCL są odrzucane bez właściwego połączenia', () async {
    final ble = BleService();
    expect(
        await ble.setZyclBrightnessPartition(ZyclBrightnessPartition.frontRear),
        isFalse);
    expect(await ble.setZyclNightDimming(true), isFalse);
    expect(
        await ble.setZyclControlMethod(ZyclControlMethod.phoneOnly), isFalse);
    expect(await ble.setZyclLightMode(ZyclLightMode.followHeadlights), isFalse);
    expect(ble.selectedBrightnessPartition, isNull);
    expect(ble.selectedNightDimming, isNull);
    expect(ble.selectedControlMethod, isNull);
    expect(ble.selectedLightMode, isNull);
    expect(ble.status, contains('tylko dla sterownika ZYCL'));
    ble.dispose();
  });

  testWidgets('kolory ostrzeżenia drzwi wysyłają wybrany kolor',
      (tester) async {
    final ble = FakeZyclBleService();
    await tester.pumpWidget(ChangeNotifierProvider<BleService>.value(
      value: ble,
      child: const MaterialApp(home: Scaffold(body: VehicleTab())),
    ));
    for (final entry in {
      'Czerwony': ZyclDoorWarningColor.red,
      'Żółty': ZyclDoorWarningColor.yellow,
      'Różowy': ZyclDoorWarningColor.pink,
      'Niebieski': ZyclDoorWarningColor.blue,
    }.entries) {
      await tester.ensureVisible(find.text(entry.key).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(entry.key).first);
      await tester.pump();
      expect(ble.sentDoorWarningColor, entry.value);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    ble.dispose();
  });

  testWidgets('czułość dźwięku ZYCL umożliwia wybór poziomów 0–9',
      (tester) async {
    final ble = FakeZyclBleService();
    await tester.pumpWidget(ChangeNotifierProvider<BleService>.value(
      value: ble,
      child: const MaterialApp(home: Scaffold(body: SettingsTab())),
    ));
    final slider = find.byType(Slider);
    final rect = tester.getRect(slider);
    await tester.tapAt(Offset(rect.right - 20, rect.center.dy));
    await tester.pump();
    expect(ble.selectedSoundSensitivity, 9);
    await tester.tapAt(Offset(rect.left + 20, rect.center.dy));
    await tester.pump();
    expect(ble.selectedSoundSensitivity, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    ble.dispose();
  });

  testWidgets('ustawienia pojazdu ZYCL odpowiadają komendom oryginału',
      (tester) async {
    final ble = FakeZyclBleService();
    await tester.pumpWidget(ChangeNotifierProvider<BleService>.value(
      value: ble,
      child: const MaterialApp(home: Scaffold(body: VehicleTab())),
    ));
    final options = {
      'Powiązanie z radarem': 0x32,
      'Ostrzeżenie o Prędkości': 0x33,
      'Powiązanie ze skrętem': 0x34,
      'Powiązanie z klimatyzacją': 0x35,
      'Powiązanie z martwym polem': 0x44,
    };
    for (final option in options.entries) {
      await tester.ensureVisible(find.text(option.key));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option.key));
      await tester.pump();
      expect(ble.selectedVehicleOption, option.value);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    ble.dispose();
  });

  testWidgets('suwak prędkości ZYCL wybiera poziomy od 1 do 5', (tester) async {
    final ble = FakeZyclBleService();
    await tester.pumpWidget(ChangeNotifierProvider<BleService>.value(
      value: ble,
      child: const MaterialApp(home: Scaffold(body: EffectsTab())),
    ));
    await tester.scrollUntilVisible(
      find.text('Prędkość animacji: 1/5'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byType(Slider));
    await tester.pumpAndSettle();
    final rect = tester.getRect(find.byType(Slider));
    await tester.tapAt(Offset(rect.right - 20, rect.center.dy));
    await tester.pumpAndSettle();
    expect(ble.selectedSpeed, 5);
    expect(find.text('Prędkość animacji: 5/5'), findsOneWidget);
    await tester.ensureVisible(find.text('Do tyłu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Do tyłu'));
    await tester.pumpAndSettle();
    expect(ble.selectedDirection, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    ble.dispose();
  });

  testWidgets('animacja AmbientCar znika po przygotowaniu aplikacji',
      (tester) async {
    final ready = Completer<bool>();
    await tester.pumpWidget(MaterialApp(
      home: AmbientCarStartup(
        ready: ready.future,
        duration: const Duration(milliseconds: 300),
        child: const Scaffold(body: Text('Gotowe')),
      ),
    ));
    await tester.pump();
    expect(find.text('ŚWIATŁO, KTÓRE TWORZY ATMOSFERĘ'), findsOneWidget);
    final logo = find.byKey(const ValueKey('ambientcar-startup-logo'));
    final initialScale = tester.widget<Transform>(logo).transform.storage[0];
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.widget<Transform>(logo).transform.storage[0],
        closeTo(initialScale, 0.001));
    ready.complete(true);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final animatedScale = tester.widget<Transform>(logo).transform.storage[0];
    expect(animatedScale, greaterThan(initialScale));
    await tester.pump(const Duration(milliseconds: 201));
    expect(find.text('ŚWIATŁO, KTÓRE TWORZY ATMOSFERĘ'), findsNothing);
    expect(find.text('Gotowe'), findsOneWidget);
  });

  testWidgets(
      'panel fabryczny wymaga PIN-u i nie wysyła niezweryfikowanych komend',
      (tester) async {
    final ble = FakeBleService();
    await tester.pumpWidget(ChangeNotifierProvider<BleService>.value(
      value: ble,
      child: const AmbientApp(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ustawienia').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Otwórz panel fabryczny'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Otwórz panel fabryczny'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const ValueKey('factory-pin-field')), '0000');
    await tester.tap(find.text('Otwórz panel'));
    await tester.pumpAndSettle();
    expect(find.text('Nieprawidłowy kod PIN.'), findsOneWidget);

    await tester.enterText(
        find.byKey(const ValueKey('factory-pin-field')), '1689');
    await tester.tap(find.text('Otwórz panel'));
    await tester.pumpAndSettle();
    expect(find.text('Konfiguracja fabryczna'), findsOneWidget);
    expect(find.textContaining('Car model dial'), findsOneWidget);
    expect(find.textContaining('Function dialing'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Start flashing · zablokowane'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(FactorySettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Start flashing · zablokowane'));
    await tester.pumpAndSettle();
    expect(find.text('Komenda BLE niezweryfikowana'), findsOneWidget);
    expect(ble.sentGroupId, isNull);
    expect(ble.resetSent, isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    ble.dispose();
  });

  testWidgets('ZYCL udostępnia przechwycone kontrolki i blokuje Lenze',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final ble = FakeZyclBleService();
    await tester.pumpWidget(ChangeNotifierProvider<BleService>.value(
      value: ble,
      child: const AmbientApp(),
    ));
    await tester.pumpAndSettle();
    expect(
        tester.widget<Switch>(find.byType(Switch).first).onChanged, isNotNull);
    expect(
        tester.widget<Slider>(find.byType(Slider).first).onChanged, isNotNull);
    final diagramRect = tester.getRect(
        find.byKey(const ValueKey('ambientcar-interior-diagram')).first);
    await tester.tapAt(Offset(
      diagramRect.left + diagramRect.width * 0.21,
      diagramRect.top + diagramRect.height * 0.5,
    ));
    await tester.pump();
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Drzwi'))
          .selected,
      isTrue,
    );
    expect(find.text('Drzwi: 0/9'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Strefa 1'),
      160,
      scrollable: find
          .descendant(
            of: find.byType(ColorTab),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Strefa 1'));
    await tester.pump();
    expect(ble.colorZone, ZyclColorZone.zone1);
    await tester.scrollUntilVisible(
      find.text('Czerwony'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ColorTab),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Czerwony'));
    expect(ble.selectedColor, const Color(0xffff0000));

    await tester.tap(find.text('Pojazd').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('ustawienia DIP'), findsOneWidget);
    final trigger = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, 'Światła Powitalne (Welcome)'));
    expect(trigger.onChanged, isNotNull);
    await tester.tap(find.text('Światła Powitalne (Welcome)'));
    await tester.pump();
    expect(ble.selectedVehicleOption, 0x30);
    expect(ble.zyclOptions[0x30], isTrue);

    await tester.tap(find.text('Efekty').last);
    await tester.pumpAndSettle();
    expect(
      find.text(
          'Efekty obejmują całe oświetlenie; protokół nie potwierdza wyboru pojedynczej sekcji.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Kolor stały'));
    await tester.pump();
    expect(ble.selectedFullColorEffect, 0);
    await tester.tap(find.text('Kolor stały'));
    await tester.pump();
    expect(ble.selectedFullColorEffect, 0);
    expect(ble.sentFullColorEffects, [0, 0]);

    await tester.tap(find.text('Pojazd').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cztery drzwi 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cztery drzwi 1'));
    await tester.pump();
    expect(ble.selectedWelcomeMode, 3);
    await tester.ensureVisible(find.text('Czerwono-pomarańczowy 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Czerwono-pomarańczowy 1'));
    await tester.pump();
    expect(ble.selectedWelcomeColor, 0);
    expect(ble.selectedWelcomeMode, 3);
    await tester.tap(find.text('Czerwono-pomarańczowy 1'));
    await tester.pump();
    expect(ble.selectedWelcomeColor, isNull);

    await tester.tap(find.text('Ustawienia').last);
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Wyślij ID'))
            .onPressed,
        isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    ble.dispose();
  });

  testWidgets('nawigacja, zasilanie i przełączniki pojazdu', (tester) async {
    final ble = FakeBleService();
    await tester.pumpWidget(ChangeNotifierProvider<BleService>.value(
      value: ble,
      child: const AmbientApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('AmbientCar').first, findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Wybierz kolor'),
      160,
      scrollable: find
          .descendant(
            of: find.byType(ColorTab),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Wybierz kolor'), findsOneWidget);

    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    expect(ble.power, isTrue);

    await tester.tap(find.text('Pojazd').last);
    await tester.pumpAndSettle();
    expect(find.text('Funkcje pojazdu'), findsOneWidget);
    await tester.tap(find.text('Światła Powitalne (Welcome)'));
    await tester.pump();
    expect(ble.flags1, 1);

    await tester.tap(find.text('Efekty').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Tryby nie są dostępne dla tego typu sterownika.'),
      160,
      scrollable: find
          .descendant(
            of: find.byType(EffectsTab),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Tryby nie są dostępne dla tego typu sterownika.'),
        findsOneWidget);

    await tester.tap(find.text('Ustawienia').last);
    await tester.pumpAndSettle();
    expect(find.text('Konfiguracja techniczna'), findsOneWidget);
    await tester.ensureVisible(find.text('Wyślij ID'));
    await tester.pumpAndSettle();
    expect(ble.supportsLegacyControls, isTrue);
    expect(ble.busy, isFalse);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Wyślij ID'))
          .onPressed,
      isNotNull,
    );
    await tester.enterText(find.byType(TextField), '50001');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Wyślij ID'));
    await tester.pump();
    expect(find.text('Podaj liczbę od 0 do 50000.'), findsOneWidget);
    expect(ble.sentGroupId, isNull);
    await tester.enterText(find.byType(TextField), '50000');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Wyślij ID'));
    await tester.pump();
    expect(ble.sentGroupId, 50000);

    await tester.ensureVisible(find.text('Przywróć ustawienia fabryczne'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(SettingsTab), const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Przywróć ustawienia fabryczne'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anuluj'));
    await tester.pumpAndSettle();
    expect(ble.resetSent, isFalse);
    await tester.tap(find.text('Przywróć ustawienia fabryczne'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Przywróć'));
    await tester.pumpAndSettle();
    expect(ble.resetSent, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    ble.dispose();
  });
}
