import 'dart:async';

import 'package:ambient_light/main.dart';
import 'package:ambient_light/protocol/zycl_protocol.dart';
import 'package:ambient_light/screens/color_tab.dart';
import 'package:ambient_light/screens/effects_tab.dart';
import 'package:ambient_light/screens/factory_settings_screen.dart';
import 'package:ambient_light/screens/settings_tab.dart';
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
  int? selectedBrightness;
  int? selectedVehicleOption;

  @override
  bool get supportsLegacyControls => false;

  @override
  bool get supportsZyclZones => true;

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
  Future<bool> setWelcomeMode(int id) async {
    selectedWelcomeMode = id;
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
    await tester.tap(find.text('Kolor stały 1'));
    await tester.pump();
    expect(ble.selectedFullColorEffect, 0);
    await tester.tap(find.text('Kolor stały 1'));
    await tester.pump();
    expect(ble.selectedFullColorEffect, isNull);

    await tester.tap(find.text('Pojazd').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Czerwono-pomarańczowy 1'));
    await tester.pump();
    expect(ble.selectedWelcomeMode, 0);
    await tester.tap(find.text('Czerwono-pomarańczowy 1'));
    await tester.pump();
    expect(ble.selectedWelcomeMode, isNull);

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
