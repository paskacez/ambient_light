import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/ble_service.dart';
import '../widgets/glass_card.dart';

class VehicleTab extends StatelessWidget {
  const VehicleTab({super.key});

  @override
  Widget build(BuildContext context) {
    final ble = context.watch<BleService>();
    final isZycl = ble.supportsZyclZones;

    Widget zyclSwitch(String title, int command) => SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(title),
          value: ble.zyclOptions[command] ?? false,
          onChanged: isZycl && !ble.busy
              ? (value) => ble.setZyclOption(command, value)
              : null,
        );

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
          Text(isZycl
              ? 'Sterownik nie odczytuje bieżących ustawień. Wartości przełączników pokazują tylko zmiany wysłane w tej sesji; sprawdź reakcję każdej funkcji w samochodzie.'
              : 'Połącz sterownik ZYCL, aby zmieniać ustawienia pojazdu.'),
          if (isZycl) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Aktywne Oświetlenie Ambientowe'),
              value: ble.power,
              onChanged: ble.busy ? null : (value) => ble.setPower(value),
            ),
            zyclSwitch('Światła Powitalne (Welcome)', 0x30),
            const Divider(),
            zyclSwitch('Ostrzeżenie o Otwarciu Drzwi', 0x31),
            zyclSwitch('Ostrzeżenie o Prędkości', 0x32),
            zyclSwitch('Sygnalizacja Niezapiętych Pasów', 0x33),
            zyclSwitch('Sygnalizacja Czujników Cofania', 0x34),
            zyclSwitch('Dynamiczny Kierunkowskaz', 0x35),
            zyclSwitch('Sygnalizacja Świateł Awaryjnych', 0x44),
            const SizedBox(height: 12),
            Text('Tryb świateł powitalnych',
                style: Theme.of(context).textTheme.titleMedium),
            Wrap(
              spacing: 8,
              children: [
                for (var id = 1; id <= 13; id++)
                  ChoiceChip(
                    label: Text('$id'),
                    selected: ble.selectedWelcomeMode == id,
                    onSelected: ble.busy ? null : (_) => ble.setWelcomeMode(id),
                  ),
              ],
            ),
          ] else ...[
            trigger('Światła Powitalne (Welcome)', 0),
            trigger('Ostrzeżenie o Otwarciu Drzwi', 1),
            trigger('Ostrzeżenie o Prędkości', 2),
            trigger('Sygnalizacja Niezapiętych Pasów', 3),
            trigger('Sygnalizacja Czujników Cofania', 0, secondByte: true),
            trigger('Dynamiczny Kierunkowskaz', 1, secondByte: true),
            trigger('Sygnalizacja Świateł Awaryjnych', 2, secondByte: true),
          ],
        ]),
      ),
    ]);
  }
}
