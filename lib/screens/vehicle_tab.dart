import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/ble_service.dart';
import '../widgets/ambientcar_section_header.dart';
import '../widgets/glass_card.dart';

class _WelcomeMode {
  const _WelcomeMode(this.name, this.color);

  final String name;
  final Color color;
}

class VehicleTab extends StatelessWidget {
  const VehicleTab({super.key});

  static const _welcomeModes = [
    _WelcomeMode('Czerwono-pomarańczowy 1', Color(0xffe82900)),
    _WelcomeMode('Czerwono-pomarańczowy 2', Color(0xfffc3700)),
    _WelcomeMode('Żółty', Color(0xfff7fc02)),
    _WelcomeMode('Zielony', Color(0xff00fe00)),
    _WelcomeMode('Cyjan', Color(0xff32feff)),
    _WelcomeMode('Niebieski 1', Color(0xff0a22f0)),
    _WelcomeMode('Fioletowy', Color(0xff712bf1)),
    _WelcomeMode('Koralowy 1', Color(0xffe63539)),
    _WelcomeMode('Różowy', Color(0xffe842f3)),
    _WelcomeMode('Biały', Color(0xffffffff)),
    _WelcomeMode('Miętowy 1', Color(0xff7af893)),
    _WelcomeMode('Miętowy 2', Color(0xff8bfab6)),
    _WelcomeMode('Koralowy 2', Color(0xffe7464c)),
    _WelcomeMode('Zielony pastelowy', Color(0xffcdfca6)),
    _WelcomeMode('Niebieski 2', Color(0xff5970fc)),
  ];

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
      const AmbientCarSectionHeader(
        eyebrow: 'AmbientCar · Samochód',
        title: 'Sterowanie pojazdem',
        subtitle: 'Zarządzaj oświetleniem i funkcjami wnętrza.',
      ),
      GlassCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Funkcje pojazdu',
              style: Theme.of(context).textTheme.titleLarge),
          Text(isZycl
              ? 'Sterownik nie odczytuje bieżących ustawień. Wartości przełączników pokazują tylko zmiany wysłane w tej sesji; sprawdź reakcję każdej funkcji w samochodzie.'
              : 'Połącz sterownik ZYCL, aby zmieniać ustawienia pojazdu.'),
          if (isZycl) ...[
            const Text(
                'Jeśli funkcja nie reaguje, sprawdź zgodność z modelem auta i konfigurację sterownika (np. ustawienia DIP, jeśli są używane). Konfiguracja innej marki nie jest uniwersalna.'),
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
            const Text(
                'Ponowne dotknięcie odznacza wybór w aplikacji. Nie wyłącza trybu w sterowniku.'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var id = 0; id < _welcomeModes.length; id++)
                  ChoiceChip(
                    avatar: CircleAvatar(
                      backgroundColor: _welcomeModes[id].color,
                      radius: 8,
                    ),
                    label: Text(_welcomeModes[id].name),
                    selected: ble.selectedWelcomeMode == id,
                    onSelected: ble.busy
                        ? null
                        : (selected) {
                            if (!selected) {
                              ble.clearSelectedWelcomeMode();
                            } else {
                              ble.setWelcomeMode(id);
                            }
                          },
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
