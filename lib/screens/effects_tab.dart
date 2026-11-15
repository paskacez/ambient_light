import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/ble_service.dart';
import '../widgets/glass_card.dart';

class EffectsTab extends StatefulWidget {
  const EffectsTab({super.key});

  @override
  State<EffectsTab> createState() => _EffectsTabState();
}

class _EffectsTabState extends State<EffectsTab> {
  int _modeGroup = 0;
  static const _fullColorModes = [
    'Tryb 1',
    'Tryb 2',
    'Tryb 3',
    'Tryb 4',
    'Tryb 5',
    'Tryb 6',
    'Tryb 7',
    'Tryb 8',
    'Tryb 9',
    'Tryb 10',
    'Tryb 11',
    'Tryb 12',
    'Tryb 13',
    'Tryb 14',
    'Tryb 15',
    'Tryb 16',
    'Tryb 17',
    'Tryb 18',
    'Tryb 19',
    'Tryb 20',
  ];
  static const _symphonyModes = [
    'Symfonia 1',
    'Symfonia 2',
    'Symfonia 3',
    'Symfonia 4',
    'Symfonia 5',
    'Symfonia 6',
    'Symfonia 7',
    'Symfonia 8',
    'Symfonia 9',
    'Symfonia 10',
    'Symfonia 11',
    'Symfonia 12',
    'Symfonia 13',
    'Symfonia 14',
    'Symfonia 15',
    'Symfonia 16',
    'Symfonia 17',
    'Symfonia 18',
    'Symfonia 19',
    'Symfonia 20',
    'Symfonia 21',
    'Symfonia 22',
    'Symfonia 23',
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
    final selectedMode = _modeGroup == 0
        ? ble.selectedFullColorEffect
        : ble.selectedEffect == null
            ? null
            : ble.selectedEffect! - 1;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
                          : (_) => _modeGroup == 0
                              ? ble.setFullColorEffect(index)
                              : ble.setSymphonyEffect(index + 1),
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
                min: 0,
                max: 100,
                divisions: 100,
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
