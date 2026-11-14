import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/ble_service.dart';
import '../widgets/glass_card.dart';

class VehicleTab extends StatelessWidget {
  const VehicleTab({super.key});

  @override
  Widget build(BuildContext context) {
    final ble = context.watch<BleService>();
    Widget trigger(String title, int bit, {bool secondByte = false}) {
      final flags = secondByte ? ble.flags2 : ble.flags1;
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(title),
        value: flags & (1 << bit) != 0,
        onChanged: ble.supportsLegacyControls && !ble.busy
            ? (value) =>
                ble.setTrigger(secondByte: secondByte, bit: bit, value: value)
            : null,
      );
    }

    return ListView(padding: const EdgeInsets.all(16), children: [
      GlassCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Funkcje pojazdu',
              style: Theme.of(context).textTheme.titleLarge),
          Text(ble.connected && !ble.supportsLegacyControls
              ? 'Funkcje pojazdu nie zostały jeszcze potwierdzone dla tego sterownika.'
              : 'Sterownik nie udostępnia odczytu ustawień. Zmiana przełącznika wysyła wszystkie widoczne ustawienia funkcji pojazdu.'),
          const SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Aktywne Oświetlenie Ambientowe'),
            subtitle: Text('Brak zdefiniowanej komendy sterownika.'),
            value: false,
            onChanged: null,
          ),
          trigger('Światła Powitalne (Welcome)', 0),
          trigger('Ostrzeżenie o Otwarciu Drzwi', 1),
          trigger('Ostrzeżenie o Prędkości', 2),
          trigger('Sygnalizacja Niezapiętych Pasów', 3),
          trigger('Sygnalizacja Czujników Cofania', 0, secondByte: true),
          trigger('Dynamiczny Kierunkowskaz', 1, secondByte: true),
          trigger('Sygnalizacja Świateł Awaryjnych', 2, secondByte: true),
        ]),
      ),
    ]);
  }
}
