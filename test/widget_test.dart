import 'package:ambient_light/main.dart';
import 'package:ambient_light/protocol/zycl_protocol.dart';
import 'package:ambient_light/screens/color_tab.dart';
import 'package:ambient_light/screens/settings_tab.dart';
import 'package:ambient_light/services/ble_service.dart';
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
  testWidgets('ZYCL udostępnia przechwycone kontrolki i blokuje Lenze',
      (tester) async {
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
    final trigger = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, 'Światła Powitalne (Welcome)'));
    expect(trigger.onChanged, isNotNull);
    await tester.tap(find.text('Światła Powitalne (Welcome)'));
    await tester.pump();
    expect(ble.selectedVehicleOption, 0x30);
    expect(ble.zyclOptions[0x30], isTrue);

    await tester.tap(find.text('Efekty').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tryb 1'));
    expect(ble.selectedFullColorEffect, 0);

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
    expect(find.text('Oświetlenie Ambient'), findsOneWidget);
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
    expect(find.text('Tryby nie są dostępne dla tego typu sterownika.'),
        findsOneWidget);

    await tester.tap(find.text('Ustawienia').last);
    await tester.pumpAndSettle();
    expect(find.text('Konfiguracja techniczna'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '50001');
    await tester.tap(find.text('Wyślij ID'));
    await tester.pump();
    expect(find.text('Podaj liczbę od 0 do 50000.'), findsOneWidget);
    expect(ble.sentGroupId, isNull);
    await tester.enterText(find.byType(TextField), '50000');
    await tester.tap(find.text('Wyślij ID'));
    await tester.pump();
    expect(ble.sentGroupId, 50000);

    await tester.scrollUntilVisible(
      find.text('Przywróć ustawienia fabryczne'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(SettingsTab),
            matching: find.byType(Scrollable),
          )
          .first,
    );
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
