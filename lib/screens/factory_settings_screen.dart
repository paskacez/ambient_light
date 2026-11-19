import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/ambientcar_section_header.dart';
import '../widgets/glass_card.dart';

class FactorySettingsScreen extends StatefulWidget {
  const FactorySettingsScreen({super.key});

  @override
  State<FactorySettingsScreen> createState() => _FactorySettingsScreenState();
}

class _FactorySettingsScreenState extends State<FactorySettingsScreen> {
  final List<bool> _modelDials = List<bool>.filled(8, false);
  final List<bool> _functionDials = List<bool>.filled(8, false);
  final _frontBeadsController = TextEditingController(text: '30');
  final _rearBeadsController = TextEditingController(text: '30');
  final _stripSerialController = TextEditingController(text: '0');
  final _customerSerialController = TextEditingController(text: '0');
  final Map<String, String> _directions = {
    'Lewy przód': 'Tył',
    'Lewy tył': 'Tył',
    'Prawy przód': 'Tył',
    'Prawy tył': 'Tył',
  };
  String? _draftStatus;

  @override
  void dispose() {
    _frontBeadsController.dispose();
    _rearBeadsController.dispose();
    _stripSerialController.dispose();
    _customerSerialController.dispose();
    super.dispose();
  }

  void _markDraftChanged() {
    if (_draftStatus != null) {
      setState(() => _draftStatus = null);
    }
  }

  void _saveDialDraft() {
    setState(() {
      _draftStatus =
          'Wybór diali zachowano na tym ekranie. Nie wysłano komendy do sterownika.';
    });
  }

  Future<void> _explainUnverifiedAction(String action) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Komenda BLE niezweryfikowana'),
        content: Text(
          'Nie wykonano: $action. Format tej komendy nie został potwierdzony '
          'w przechwyconej komunikacji, dlatego aplikacja nie wysłała danych '
          'do sterownika.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Rozumiem'),
          ),
        ],
      ),
    );
  }

  Widget _dialCard(String title, List<bool> dials) => GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: List.generate(
                dials.length,
                (index) => FilterChip(
                  label: Text('${index + 1}'),
                  selected: dials[index],
                  onSelected: (selected) => setState(() {
                    dials[index] = selected;
                    _draftStatus = null;
                  }),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _beadCountField(String label, TextEditingController controller) =>
      Expanded(
        child: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: label),
          onChanged: (_) => _markDraftChanged(),
        ),
      );

  Widget _directionSelector(String label) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 6),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Przód', label: Text('Przód')),
              ButtonSegment(value: 'Tył', label: Text('Tył')),
            ],
            selected: {_directions[label]!},
            onSelectionChanged: (selection) => setState(() {
              _directions[label] = selection.first;
              _draftStatus = null;
            }),
          ),
        ],
      );

  Widget _serialField(
    String label,
    TextEditingController controller,
    String action,
  ) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: label),
              onChanged: (_) => _markDraftChanged(),
            ),
          ),
          const SizedBox(width: 10),
          IconButton.outlined(
            tooltip: 'Zmniejsz numer',
            onPressed: () {
              final current = int.tryParse(controller.text) ?? 0;
              if (current > 0) {
                controller.text = '${current - 1}';
                _markDraftChanged();
              }
            },
            icon: const Icon(Icons.remove),
          ),
          IconButton.outlined(
            tooltip: 'Zwiększ numer',
            onPressed: () {
              final current = int.tryParse(controller.text) ?? 0;
              controller.text = '${current + 1}';
              _markDraftChanged();
            },
            icon: const Icon(Icons.add),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => _explainUnverifiedAction(action),
            child: const Text('Importuj'),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Ustawienia fabryczne')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const AmbientCarSectionHeader(
              eyebrow: 'AmbientCar · Panel zaawansowany',
              title: 'Konfiguracja fabryczna',
              subtitle: 'Ustawienia sterownika i instalacji oświetlenia.',
            ),
            GlassCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: Colors.amber),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Tryb bezpieczny: komendy BLE panelu fabrycznego nie '
                      'zostały jeszcze potwierdzone. Możesz przygotować '
                      'ustawienia, ale aplikacja nie zapisuje ich w sterowniku.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _dialCard('Wybór modelu samochodu · Car model dial', _modelDials),
            const SizedBox(height: 12),
            _dialCard('Wybór funkcji · Function dialing', _functionDials),
            if (_draftStatus != null) ...[
              const SizedBox(height: 10),
              Text(
                _draftStatus!,
                key: const ValueKey('factory-draft-status'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _saveDialDraft,
              child: const Text('Zatwierdź wybór diali'),
            ),
            const SizedBox(height: 14),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Konfiguracja montażu pasków',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _beadCountField('Lampy z przodu', _frontBeadsController),
                      const SizedBox(width: 12),
                      _beadCountField('Lampy z tyłu', _rearBeadsController),
                    ],
                  ),
                  const SizedBox(height: 18),
                  for (final side in [
                    'Lewy przód',
                    'Lewy tył',
                    'Prawy przód',
                    'Prawy tył',
                  ]) ...[
                    _directionSelector(side),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Import parametrów paska świetlnego',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _serialField(
                    'Numer seryjny',
                    _stripSerialController,
                    'import parametrów paska',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Import kodu klienta',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _serialField(
                    'Numer seryjny',
                    _customerSerialController,
                    'import kodu klienta',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fabryczny interfejs oświetlenia ambientowego',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Flashowanie może zmienić konfigurację sterownika i '
                    'wymaga potwierdzonej komendy dla tego zestawu.',
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _explainUnverifiedAction(
                          'aktywacja interfejsu / Start flashing'),
                      icon: const Icon(Icons.memory),
                      label: const Text('Start flashing · zablokowane'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Uczenie przycisków sterownika',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  for (final action in [
                    'Przycisk wybudzania · Wake button',
                    'Duży tryb przepływu · Large flowing mode',
                    'Podtryb przepływu · Flowing sub mode',
                    'Tryb / Jasność +',
                    'Tryb / Jasność −',
                  ]) ...[
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => _explainUnverifiedAction(
                            'uczenie przycisku „$action”'),
                        child: Text(action),
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
}
