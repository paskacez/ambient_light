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
    'Kolor stały',
    'Wielokolorowy',
    'Losowy kolor',
    'Tryb Full Color 4',
    'Tryb Full Color 5',
    'Tryb Full Color 6',
    'Tryb Full Color 7',
    'Tryb Full Color 8',
    'Tryb Full Color 9',
    'Tryb Full Color 10',
    'Tryb Full Color 11',
    'Tryb Full Color 12',
    'Tryb Full Color 13',
    'Tryb Full Color 14',
    'Tryb Full Color 15',
    'Tryb Full Color 16',
    'Tryb Full Color 17',
    'Tryb Full Color 18',
    'Tryb Full Color 19',
    'Tryb Full Color 20',
    'Tryb Full Color 21',
  ];
  static const _symphonyModes = [
    'Symfonia',
    'Cień światła',
    'Oddech',
    'Smuga światła',
    'Rozsuwanie',
    'Fala światła',
    'Odsłanianie kurtyny',
    'Zasłanianie kurtyny',
    'Piętrzenie',
    'Goniące światło',
    'Magia',
    'Meteor',
    'Świetlny ogon · wielokolorowy',
    'Świetlny ogon · wiele kolorów',
    'Świetlny ogon · jeden kolor',
    'Rytm · spektrum',
    'Rytm · rozciąganie',
    'Rytm · fala światła',
    'Rytm · przyciąganie',
    'Rytm · wiązka światła',
    'Rytm · jeden kolor',
    'Sport · rozciąganie',
    'Sport · przyciąganie',
    'Sport · czerwony i niebieski',
    'Synchronizacja RGB',
    'Tryb Symphony 26',
    'Tryb Symphony 27',
    'Tryb Symphony 28',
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
            : 'Wariant ${ble.selectedEffectSwitch}';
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
                    : '$activeEffect · ostatni wybór w aplikacji, bez potwierdzenia sterownika',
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
            if (isZycl && _modeGroup == 0)
              const Text(
                  'Działanie trybów Full Color 4–21 nie zostało potwierdzone.'),
            if (isZycl && _modeGroup == 1)
              const Text(
                  'Działanie trybów Symphony 26–28 nie zostało potwierdzone.'),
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
                              if (_modeGroup == 0 && index == 0 && !selected) {
                                ble.setFullColorEffect(index);
                              } else if (!selected) {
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
              const Text('Warianty efektu'),
              const Text(
                  'Wariant może zmieniać kolory bieżącej animacji; wynik zależy od trybu i sterownika.'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var id = 1; id <= 6; id++)
                    ChoiceChip(
                      label: Text('Wariant $id'),
                      selected: ble.selectedEffectSwitch == id,
                      onSelected:
                          ble.busy ? null : (_) => ble.setEffectSwitch(id),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Prędkość animacji: ${ble.speed}/5'),
              Slider(
                value: ble.speed.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: '${ble.speed}/5',
                onChanged: (value) => ble.setSpeed(value.round()),
              ),
              const SizedBox(height: 16),
              const Text('Kierunek animacji'),
              const SizedBox(height: 8),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Do przodu')),
                  ButtonSegment(value: true, label: Text('Do tyłu')),
                ],
                selected: {ble.reversed},
                onSelectionChanged:
                    ble.busy ? null : (value) => ble.setDirection(value.first),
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
