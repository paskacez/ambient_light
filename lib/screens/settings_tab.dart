import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../services/ble_service.dart';
import '../widgets/glass_card.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  final _groupController = TextEditingController();
  String? _groupError;

  @override
  void dispose() {
    _groupController.dispose();
    super.dispose();
  }

  Future<void> _sendId(BleService ble) async {
    final value = int.tryParse(_groupController.text);
    if (value == null || value < 0 || value > 50000) {
      setState(() => _groupError = 'Podaj liczbę od 0 do 50000.');
      return;
    }
    setState(() => _groupError = null);
    await ble.sendGroupId(value);
  }

  Future<void> _confirmReset(BleService ble) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Przywrócenie ustawień fabrycznych'),
        content: const Text(
            'Czy na pewno wysłać komendę przywrócenia ustawień fabrycznych?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Anuluj')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Przywróć')),
        ],
      ),
    );
    if (confirmed == true) await ble.reset();
  }

  @override
  Widget build(BuildContext context) {
    final ble = context.watch<BleService>();
    final enabled = ble.supportsLegacyControls && !ble.busy;
    return ListView(padding: const EdgeInsets.all(16), children: [
      GlassCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Konfiguracja techniczna',
              style: Theme.of(context).textTheme.titleLarge),
          if (ble.connected && !ble.supportsLegacyControls)
            const Text(
                'Te funkcje nie zostały jeszcze potwierdzone dla tego sterownika.'),
          const SizedBox(height: 20),
          const Text('Kierunek Wyjścia Skrzynki Głównej'),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Prosty')),
              ButtonSegment(value: true, label: Text('Odwrócony')),
            ],
            selected: {ble.reversed},
            onSelectionChanged:
                enabled ? (value) => ble.setDirection(value.first) : null,
          ),
          const SizedBox(height: 24),
          Text('Generator ID Podskrzynek',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _groupController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(5)
            ],
            decoration: InputDecoration(
                labelText: 'ID grupy (0–50000)', errorText: _groupError),
            onChanged: (_) {
              if (_groupError != null) setState(() => _groupError = null);
            },
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 8, children: [
            OutlinedButton(
              onPressed: () {
                _groupController.text = ble.generateGroupId().toString();
                setState(() => _groupError = null);
              },
              child: const Text('Generuj ID'),
            ),
            FilledButton(
                onPressed: enabled ? () => _sendId(ble) : null,
                child: const Text('Wyślij ID')),
          ]),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tryb Kompatybilności (Wersje < 5.0)'),
            value: ble.legacy,
            onChanged: enabled ? ble.setLegacy : null,
          ),
          const SizedBox(height: 16),
          Text('Przywrócenie Ustawień Fabrycznych',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade800,
                foregroundColor: Colors.white),
            onPressed: enabled ? () => _confirmReset(ble) : null,
            icon: const Icon(Icons.warning_amber),
            label: const Text('Przywróć ustawienia fabryczne'),
          ),
        ]),
      ),
    ]);
  }
}
