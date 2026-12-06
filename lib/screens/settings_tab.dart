import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'factory_settings_screen.dart';
import '../protocol/zycl_protocol.dart';
import '../services/ble_service.dart';
import '../widgets/ambientcar_section_header.dart';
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

  Future<void> _openFactoryPanel() async {
    final unlocked = await showDialog<bool>(
      context: context,
      builder: (_) => const _FactoryPinDialog(),
    );
    if (!mounted || unlocked != true) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const FactorySettingsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ble = context.watch<BleService>();
    final enabled = ble.supportsLegacyControls && !ble.busy;
    return ListView(padding: const EdgeInsets.all(16), children: [
      const AmbientCarSectionHeader(
        eyebrow: 'AmbientCar · Ustawienia',
        title: 'Konfiguracja sterownika',
        subtitle: 'Zaawansowane ustawienia Twojego zestawu.',
      ),
      if (ble.supportsZyclZones) ...[
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Czułość dźwięku: ${ble.soundSensitivity}/9',
                  style: Theme.of(context).textTheme.titleMedium),
              const Text(
                  'Wartość jest lokalna; reakcja zależy od sterownika i warunków dźwiękowych.'),
              Slider(
                value: ble.soundSensitivity.toDouble(),
                min: 0,
                max: 9,
                divisions: 9,
                label: '${ble.soundSensitivity}/9',
                onChanged: ble.busy
                    ? null
                    : (value) => ble.setSoundSensitivity(value.round()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Jasność i sterowanie',
                  style: Theme.of(context).textTheme.titleLarge),
              const Text(
                  'Wybór pokazuje tylko komendy wysłane w tej sesji, nie stan sterownika. Początkowo ustawienia są nieznane.'),
              const SizedBox(height: 16),
              Text('Podział jasności',
                  style: Theme.of(context).textTheme.titleMedium),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final entry in const {
                  ZyclBrightnessPartition.upperLower: 'Góra i dół',
                  ZyclBrightnessPartition.frontRear: 'Przód i tył',
                }.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: ble.selectedBrightnessPartition == entry.key,
                    onSelected: ble.busy
                        ? null
                        : (_) => ble.setZyclBrightnessPartition(entry.key),
                  ),
              ]),
              const SizedBox(height: 12),
              Text('Przyciemnianie nocne',
                  style: Theme.of(context).textTheme.titleMedium),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final entry in const {
                  false: 'Nocne wyłączone',
                  true: 'Nocne włączone',
                }.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: ble.selectedNightDimming == entry.key,
                    onSelected: ble.busy
                        ? null
                        : (_) => ble.setZyclNightDimming(entry.key),
                  ),
              ]),
              const SizedBox(height: 12),
              Text('Metoda sterowania',
                  style: Theme.of(context).textTheme.titleMedium),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final entry in const {
                  ZyclControlMethod.carAndPhone: 'Samochód i telefon',
                  ZyclControlMethod.phoneOnly: 'Tylko telefon',
                }.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: ble.selectedControlMethod == entry.key,
                    onSelected: ble.busy
                        ? null
                        : (_) => ble.setZyclControlMethod(entry.key),
                  ),
              ]),
              const SizedBox(height: 12),
              Text('Tryb włączania',
                  style: Theme.of(context).textTheme.titleMedium),
              const Text(
                  'W trybie reflektorów rzeczywisty stan światła zależy od auta. Ręczne włączenie lub wyłączenie zastępuje ten tryb.'),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final entry in const {
                  ZyclLightMode.on: 'Włącz',
                  ZyclLightMode.off: 'Wyłącz',
                  ZyclLightMode.followHeadlights: 'Podążaj za reflektorami',
                }.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: ble.selectedLightMode == entry.key,
                    onSelected: ble.busy
                        ? null
                        : (_) => ble.setZyclLightMode(entry.key),
                  ),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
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
          const SizedBox(height: 24),
          Text('Panel fabryczny',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Text(
              'Zaawansowana konfiguracja diali, pasków świetlnych i przycisków sterownika.'),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _openFactoryPanel,
              icon: const Icon(Icons.lock_outline),
              label: const Text('Otwórz panel fabryczny'),
            ),
          ),
        ]),
      ),
    ]);
  }
}

class _FactoryPinDialog extends StatefulWidget {
  const _FactoryPinDialog();

  @override
  State<_FactoryPinDialog> createState() => _FactoryPinDialogState();
}

class _FactoryPinDialogState extends State<_FactoryPinDialog> {
  final _pinController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_pinController.text == '1689') {
      Navigator.pop(context, true);
    } else {
      setState(() => _error = 'Nieprawidłowy kod PIN.');
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Panel fabryczny'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Wprowadź kod dostępu do zaawansowanej konfiguracji.'),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('factory-pin-field'),
              controller: _pinController,
              autofocus: true,
              obscureText: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              decoration: InputDecoration(
                labelText: 'Kod PIN',
                errorText: _error,
              ),
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Anuluj'),
          ),
          FilledButton(
            onPressed: _submit,
            child: const Text('Otwórz panel'),
          ),
        ],
      );
}
