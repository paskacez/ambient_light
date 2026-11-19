import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/ble_service.dart';
import '../theme/ambientcar_theme.dart';
import '../widgets/ambientcar_interior_diagram.dart';
import '../widgets/ambientcar_section_header.dart';
import '../widgets/glass_card.dart';

class EffectsTab extends StatefulWidget {
  const EffectsTab({super.key});

  @override
  State<EffectsTab> createState() => _EffectsTabState();
}

class _EffectsTabState extends State<EffectsTab> {
  int _modeGroup = 0;
  static const _fullColorModes = [
    'Kolor stały 1',
    'Kolor stały 2',
    'Kolor stały 3',
    'Oddech 1',
    'Oddech 2',
    'Oddech 3',
    'Gradient 1',
    'Gradient 2',
    'Gradient 3',
    'Gradient 4',
    'Gradient 5',
    'Gradient 6',
    'Stroboskop 1',
    'Stroboskop 2',
    'Stroboskop 3',
    'Rytm muzyki 1',
    'Rytm muzyki 2',
    'Rytm muzyki 3',
    'Tryb sportowy 1',
    'Tryb sportowy 2',
    'Tryb sportowy 3',
  ];
  static const _symphonyModes = [
    'Symfonia 1',
    'Symfonia 2',
    'Symfonia 3',
    'Smuga światła 1',
    'Smuga światła 2',
    'Smuga światła 3',
    'Smuga światła 4',
    'Smuga światła 5',
    'Smuga światła 6',
    'Smuga światła 7',
    'Smuga światła 8',
    'Smuga światła 9',
    'Świetlny ogon 1',
    'Świetlny ogon 2',
    'Świetlny ogon 3',
    'Rytm muzyki 1',
    'Rytm muzyki 2',
    'Rytm muzyki 3',
    'Rytm muzyki 4',
    'Rytm muzyki 5',
    'Rytm muzyki 6',
    'Tryb sportowy 1',
    'Tryb sportowy 2',
    'Tryb sportowy 3',
    'Synchronizacja RGB',
    'Narastająca sekwencja 1',
    'Narastająca sekwencja 2',
    'Narastająca sekwencja 3',
  ];
  static const _quickEffects = [
    'Pulsowanie',
    'Tęcza',
    'Stroboskop',
    'Oddech',
    'Fala',
    'Rytm muzyki',
  ];

  @override
  Widget build(BuildContext context) {
    final ble = context.watch<BleService>();
    final isZycl = ble.supportsZyclZones;
    final modes = _modeGroup == 0 ? _fullColorModes : _symphonyModes;
    final selectedMode =
        _modeGroup == 0 ? ble.selectedFullColorEffect : ble.selectedEffect;
    final activeEffect = selectedMode != null
        ? modes[selectedMode]
        : ble.selectedEffectSwitch == null
            ? null
            : _quickEffects[ble.selectedEffectSwitch! - 1];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const AmbientCarSectionHeader(
          eyebrow: 'AmbientCar · Efekty',
          title: 'Efekty i animacje',
          subtitle: 'Wybierz scenę świetlną i ustaw jej tempo.',
        ),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Podgląd kabiny',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              AmbientCarInteriorDiagram(
                color: ble.connected ? ble.color : AmbientCarTheme.gold,
                compact: true,
              ),
              const SizedBox(height: 8),
              Text(
                activeEffect == null
                    ? 'Efekty obejmują całe oświetlenie; protokół nie potwierdza wyboru pojedynczej sekcji.'
                    : '$activeEffect · efekt dla całego oświetlenia',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Tryby oświetlenia',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Full Color')),
                ButtonSegment(value: 1, label: Text('Symphony')),
              ],
              selected: {_modeGroup},
              onSelectionChanged: isZycl
                  ? (value) => setState(() => _modeGroup = value.first)
                  : null,
            ),
            const SizedBox(height: 16),
            if (!isZycl)
              const Text('Połącz sterownik ZYCL, aby zmieniać tryby.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var index = 0; index < modes.length; index++)
                    ChoiceChip(
                      label: Text(modes[index]),
                      selected: selectedMode == index,
                      onSelected: ble.busy
                          ? null
                          : (selected) {
                              if (!selected) {
                                ble.clearSelectedEffect(
                                    fullColor: _modeGroup == 0);
                              } else if (_modeGroup == 0) {
                                ble.setFullColorEffect(index);
                              } else {
                                ble.setSymphonyEffect(index);
                              }
                            },
                    ),
                ],
              ),
            if (isZycl) ...[
              const SizedBox(height: 20),
              const Text('Szybkie efekty'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var id = 1; id <= 6; id++)
                    ChoiceChip(
                      label: Text(_quickEffects[id - 1]),
                      selected: ble.selectedEffectSwitch == id,
                      onSelected:
                          ble.busy ? null : (_) => ble.setEffectSwitch(id),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Prędkość animacji: ${ble.speed}%'),
              Slider(
                value: ble.speed.toDouble(),
                min: 1,
                max: 100,
                divisions: 99,
                label: '${ble.speed}%',
                onChanged: (value) => ble.setSpeed(value.round()),
              ),
            ],
            if (ble.connected && !isZycl)
              const Text('Tryby nie są dostępne dla tego typu sterownika.'),
          ]),
        ),
      ],
    );
  }
}
