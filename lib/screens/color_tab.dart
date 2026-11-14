import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';

import '../protocol/zycl_protocol.dart';
import '../services/ble_service.dart';
import '../widgets/glass_card.dart';

class ColorTab extends StatelessWidget {
  const ColorTab({super.key});

  static const _presets = <String, Color>{
    'Czerwony': Color(0xffff0000),
    'Niebieski': Color(0xff0000ff),
    'Zielony': Color(0xff00ff00),
    'Cyjan': Colors.cyan,
    'Fioletowy': Colors.purple,
    'Pomarańczowy': Colors.orange,
    'Zimny Biały': Color(0xffe6f4ff),
  };

  @override
  Widget build(BuildContext context) {
    final ble = context.watch<BleService>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Wybierz kolor',
                style: Theme.of(context).textTheme.titleLarge),
            if (!ble.connected)
              const Text('Połącz sterownik, aby zmienić kolor.'),
            if (ble.supportsZyclZones) ...[
              const SizedBox(height: 12),
              SegmentedButton<ZyclColorZone>(
                segments: const [
                  ButtonSegment(
                      value: ZyclColorZone.all, label: Text('Wszystkie')),
                  ButtonSegment(
                      value: ZyclColorZone.zone1, label: Text('Strefa 1')),
                  ButtonSegment(
                      value: ZyclColorZone.zone2, label: Text('Strefa 2')),
                ],
                selected: {ble.colorZone},
                onSelectionChanged: (value) => ble.selectColorZone(value.first),
              ),
              const Text(
                  'Strefy są w wersji testowej; ich działanie wymaga sprawdzenia w samochodzie.'),
            ],
            IgnorePointer(
              ignoring: !ble.connected,
              child: Opacity(
                opacity: ble.connected ? 1 : 0.5,
                child: ColorPicker(
                  pickerColor: ble.color,
                  onColorChanged: ble.setColor,
                  enableAlpha: false,
                  displayThumbColor: true,
                  labelTypes: const [],
                  pickerAreaHeightPercent: 0.7,
                ),
              ),
            ),
            Text('Jasność Całkowita: ${ble.brightness}%'),
            if (ble.connected && !ble.supportsLegacyControls)
              const Text(
                  'Regulacja jasności nie została jeszcze potwierdzona dla tego sterownika.'),
            Slider(
              value: ble.brightness.toDouble(),
              min: 0,
              max: 100,
              divisions: 100,
              label: '${ble.brightness}%',
              onChanged: ble.supportsLegacyControls
                  ? (value) => ble.setBrightness(value.round())
                  : null,
            ),
          ]),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Szybkie kolory',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _presets.entries
                  .map((entry) => ActionChip(
                        avatar: CircleAvatar(backgroundColor: entry.value),
                        label: Text(entry.key),
                        onPressed: ble.connected
                            ? () => ble.setColor(entry.value)
                            : null,
                      ))
                  .toList(),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Strefy Oświetlenia',
                style: Theme.of(context).textTheme.titleLarge),
            const Text(
                'Sterowanie poszczególnymi częściami samochodu jest niedostępne: nie określono ich komend.'),
            for (final name in [
              'Deska Rozdzielcza',
              'Drzwi Przednie',
              'Drzwi Tylne',
              'Przestrzeń Nóg'
            ])
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(name),
                  value: false,
                  onChanged: null),
          ]),
        ),
      ],
    );
  }
}
