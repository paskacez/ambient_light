import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../protocol/zycl_protocol.dart';
import '../services/ble_service.dart';
import '../widgets/ambientcar_section_header.dart';
import '../widgets/glass_card.dart';

class _WelcomeColor {
  const _WelcomeColor(this.name, this.color);

  final String name;
  final Color color;
}

class VehicleTab extends StatelessWidget {
  const VehicleTab({super.key});

  static const _welcomeModes = [
    'Obwód deski',
    'Obwód drzwi',
    'Drzwi i powrót',
    'Cztery drzwi 1',
    'Cztery drzwi 2',
    'Cztery drzwi 3',
  ];

  static const _welcomeColors = [
    _WelcomeColor('Czerwono-pomarańczowy 1', Color(0xffe82900)),
    _WelcomeColor('Czerwono-pomarańczowy 2', Color(0xfffc3700)),
    _WelcomeColor('Żółty', Color(0xfff7fc02)),
    _WelcomeColor('Zielony', Color(0xff00fe00)),
    _WelcomeColor('Cyjan', Color(0xff32feff)),
    _WelcomeColor('Niebieski 1', Color(0xff0a22f0)),
    _WelcomeColor('Fioletowy', Color(0xff712bf1)),
    _WelcomeColor('Koralowy 1', Color(0xffe63539)),
    _WelcomeColor('Różowy', Color(0xffe842f3)),
    _WelcomeColor('Biały', Color(0xffffffff)),
    _WelcomeColor('Miętowy 1', Color(0xff7af893)),
    _WelcomeColor('Miętowy 2', Color(0xff8bfab6)),
    _WelcomeColor('Koralowy 2', Color(0xffe7464c)),
    _WelcomeColor('Zielony pastelowy', Color(0xffcdfca6)),
    _WelcomeColor('Niebieski 2', Color(0xff5970fc)),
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
              subtitle: ble.selectedLightMode == ZyclLightMode.followHeadlights
                  ? const Text(
                      'Tryb reflektorów wybrany w tej sesji. Przełącznik pokazuje poprzedni wybór ręczny; zmień tryb w ustawieniach.')
                  : null,
              value: ble.power,
              onChanged: ble.busy ||
                      ble.selectedLightMode == ZyclLightMode.followHeadlights
                  ? null
                  : (value) => ble.setPower(value),
            ),
            zyclSwitch('Światła Powitalne (Welcome)', 0x30),
            const Divider(),
            zyclSwitch('Ostrzeżenie o Otwarciu Drzwi', 0x31),
            Text('Kolor ostrzeżenia drzwi',
                style: Theme.of(context).textTheme.titleMedium),
            const Text(
                'Wybór pokazuje tylko kolor wysłany w tej sesji, nie odczyt ze sterownika.'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in const {
                  ZyclDoorWarningColor.red: 'Czerwony',
                  ZyclDoorWarningColor.yellow: 'Żółty',
                  ZyclDoorWarningColor.pink: 'Różowy',
                  ZyclDoorWarningColor.blue: 'Niebieski',
                }.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: ble.selectedDoorWarningColor == entry.key,
                    onSelected: ble.busy
                        ? null
                        : (_) => ble.setDoorWarningColor(entry.key),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
                'Poniższe funkcje mogą nie być obsługiwane. Oryginalna aplikacja zgłaszała brak obsługi na testowanym zestawie.'),
            zyclSwitch('Powiązanie z radarem', 0x32),
            zyclSwitch('Ostrzeżenie o Prędkości', 0x33),
            zyclSwitch('Powiązanie ze skrętem', 0x34),
            zyclSwitch('Powiązanie z klimatyzacją', 0x35),
            zyclSwitch('Powiązanie z martwym polem', 0x44),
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
                    label: Text(_welcomeModes[id]),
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
            const SizedBox(height: 12),
            Text('Kolor świateł powitalnych',
                style: Theme.of(context).textTheme.titleMedium),
            const Text('Ponowne dotknięcie odznacza wybór tylko w aplikacji.'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var id = 0; id < _welcomeColors.length; id++)
                  ChoiceChip(
                    avatar: CircleAvatar(
                      backgroundColor: _welcomeColors[id].color,
                      radius: 8,
                    ),
                    label: Text(_welcomeColors[id].name),
                    selected: ble.selectedWelcomeColor == id,
                    onSelected: ble.busy
                        ? null
                        : (selected) {
                            if (!selected) {
                              ble.clearSelectedWelcomeColor();
                            } else {
                              ble.setWelcomeColor(id);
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
