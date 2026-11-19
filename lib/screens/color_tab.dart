import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';

import '../protocol/zycl_protocol.dart';
import '../services/ble_service.dart';
import '../theme/ambientcar_theme.dart';
import '../widgets/ambientcar_interior_diagram.dart';
import '../widgets/ambientcar_section_header.dart';
import '../widgets/glass_card.dart';

class ColorTab extends StatefulWidget {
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
  State<ColorTab> createState() => _ColorTabState();
}

class _ColorTabState extends State<ColorTab> {
  ZyclBrightnessChannel _brightnessChannel = ZyclBrightnessChannel.dashboard;

  @override
  Widget build(BuildContext context) {
    final ble = context.watch<BleService>();
    final selectedBrightness =
        ble.zyclBrightness[ZyclBrightnessChannel.values.indexOf(
      _brightnessChannel,
    )];
    final brightnessLabel = switch (_brightnessChannel) {
      ZyclBrightnessChannel.dashboard => 'Deska rozdzielcza',
      ZyclBrightnessChannel.doors => 'Drzwi',
      ZyclBrightnessChannel.feet => 'Przestrzeń nóg',
    };
    final colorHex = (ble.color.value & 0x00ffffff)
        .toRadixString(16)
        .padLeft(6, '0')
        .toUpperCase();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const AmbientCarSectionHeader(
          eyebrow: 'AmbientCar · Światło',
          title: 'Zbuduj atmosferę',
          subtitle: 'Dopasuj kolor wnętrza do swojego nastroju.',
        ),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Wnętrze samochodu',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Podgląd z góry · dotknij obszaru, aby wybrać jasność.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              AmbientCarInteriorDiagram(
                color: ble.connected ? ble.color : AmbientCarTheme.gold,
                selectedBrightnessChannel: _brightnessChannel,
                onBrightnessChannelSelected: (channel) =>
                    setState(() => _brightnessChannel = channel),
              ),
              if (ble.supportsZyclZones)
                Text(
                  'Kolor na rysunku jest podglądem; fizyczny zakres Strefy 1/2 zależy od sterownika.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              if (ble.supportsZyclZones) ...[
                const SizedBox(height: 8),
                Text('$brightnessLabel: $selectedBrightness/9'),
                Slider(
                  value: selectedBrightness.toDouble(),
                  min: 0,
                  max: 9,
                  divisions: 9,
                  label: '$selectedBrightness',
                  onChanged: ble.busy
                      ? null
                      : (level) => ble.setZyclBrightness(
                            _brightnessChannel,
                            level.round(),
                          ),
                ),
              ] else
                Text(
                  ble.connected
                      ? 'Ten sterownik nie udostępnia osobnej regulacji jasności sekcji.'
                      : 'Podgląd ilustracyjny. Połącz sterownik ZYCL, aby zmieniać jasność sekcji.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: ble.color,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.28)),
                boxShadow: [
                  BoxShadow(
                    color: ble.color.withOpacity(0.4),
                    blurRadius: 18,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('AKTUALNY ODCIEŃ',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AmbientCarTheme.muted,
                            letterSpacing: 1.2,
                          )),
                  const SizedBox(height: 4),
                  Text('#$colorHex',
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
            Icon(Icons.light_mode_outlined,
                color: AmbientCarTheme.gold.withOpacity(0.9)),
          ]),
        ),
        const SizedBox(height: 16),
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
                  'Kolor wyślesz do wybranej strefy. Jej fizyczny zakres zależy od sterownika.'),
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
            if (!ble.supportsZyclZones) ...[
              Text('Jasność Całkowita: ${ble.brightness}%'),
              if (ble.connected)
                const Text(
                    'Regulacja jasności nie została potwierdzona dla tego sterownika.'),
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
            ],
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
              children: ColorTab._presets.entries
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
            if (ble.supportsZyclZones)
              const Text(
                  'Kolory można wysłać do całego zestawu lub do Strefy 1/2. Przypisanie tych stref do konkretnych elementów auta nie jest znane.')
            else
              const Text(
                  'Wybór stref jest dostępny po połączeniu ze sterownikiem ZYCL.'),
          ]),
        ),
      ],
    );
  }
}
