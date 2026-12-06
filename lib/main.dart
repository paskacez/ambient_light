import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import 'protocol/zycl_protocol.dart';
import 'screens/color_tab.dart';
import 'screens/effects_tab.dart';
import 'screens/settings_tab.dart';
import 'screens/vehicle_tab.dart';
import 'services/ble_device_filter.dart';
import 'services/ble_service.dart';
import 'theme/ambientcar_theme.dart';
import 'widgets/ambientcar_startup.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final ble = BleService();
  final startupReady = ble.initialize();
  unawaited(ble.reconnectLastDevice());
  runApp(ChangeNotifierProvider<BleService>.value(
    value: ble,
    child: AmbientApp(startupReady: startupReady),
  ));
}

class AmbientApp extends StatelessWidget {
  const AmbientApp({super.key, this.startupReady});

  final Future<bool>? startupReady;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'AmbientCar',
        debugShowCheckedModeBanner: false,
        locale: const Locale('pl'),
        supportedLocales: const [Locale('pl')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AmbientCarTheme.dark,
        home: AmbientCarStartup(
          ready: startupReady,
          child: const HomeScreen(),
        ),
      );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  static const _tabs = [ColorTab(), EffectsTab(), VehicleTab(), SettingsTab()];

  void _showDevices() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AmbientCarTheme.panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _DevicePicker(),
    );
    context.read<BleService>().startScan();
  }

  @override
  Widget build(BuildContext context) {
    final ble = context.watch<BleService>();
    final followsHeadlights = ble.supportsZyclZones &&
        ble.selectedLightMode == ZyclLightMode.followHeadlights;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        titleSpacing: 18,
        title: SvgPicture.asset(
          'assets/ambientcar-logo.svg',
          width: 116,
          height: 66,
          fit: BoxFit.contain,
          semanticsLabel: 'AmbientCar',
        ),
        actions: [
          IconButton(
            tooltip: ble.connected
                ? 'Połączono. Wybierz inne urządzenie'
                : 'Szukaj sterownika',
            style: IconButton.styleFrom(
              backgroundColor: AmbientCarTheme.panel,
              foregroundColor:
                  ble.connected ? AmbientCarTheme.gold : AmbientCarTheme.muted,
            ),
            onPressed: _showDevices,
            icon: Icon(ble.connected
                ? Icons.bluetooth_connected
                : Icons.bluetooth_searching),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 2, right: 12),
            child: Tooltip(
              message: followsHeadlights
                  ? 'Tryb reflektorów: wybierz włączenie lub wyłączenie w ustawieniach'
                  : 'Zasilanie główne',
              child: Switch(
                value: ble.power,
                onChanged: ble.connected && !ble.busy && !followsHeadlights
                    ? ble.setPower
                    : null,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: AmbientCarTheme.panel,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AmbientCarTheme.outline),
              ),
              child: Row(children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: ble.connected
                        ? AmbientCarTheme.gold
                        : AmbientCarTheme.muted,
                    shape: BoxShape.circle,
                    boxShadow: ble.connected
                        ? [
                            BoxShadow(
                              color: AmbientCarTheme.gold.withOpacity(0.55),
                              blurRadius: 8,
                            )
                          ]
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    ble.status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withOpacity(0.88),
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  ble.connected
                      ? 'AKTYWNE'
                      : ble.scanning
                          ? 'SZUKANIE'
                          : 'OFFLINE',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: ble.connected
                            ? AmbientCarTheme.gold
                            : AmbientCarTheme.muted,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ]),
            ),
          ),
          Expanded(child: IndexedStack(index: _index, children: _tabs)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.palette_outlined), label: 'Kolory'),
          NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined), label: 'Efekty'),
          NavigationDestination(
              icon: Icon(Icons.directions_car_outlined), label: 'Pojazd'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined), label: 'Ustawienia'),
        ],
      ),
    );
  }
}

class _DevicePicker extends StatefulWidget {
  const _DevicePicker();

  @override
  State<_DevicePicker> createState() => _DevicePickerState();
}

class _DevicePickerState extends State<_DevicePicker> {
  bool _showAllDevices = false;

  @override
  Widget build(BuildContext context) => Consumer<BleService>(
        builder: (context, ble, _) {
          final matchingDevices =
              ble.devices.where(BleDeviceFilter.isTarget).toList();
          final visibleDevices =
              _showAllDevices ? ble.devices : matchingDevices;
          final showOtherDevices =
              !_showAllDevices && matchingDevices.length < ble.devices.length;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Sterowniki Bluetooth (LED / Lenze / Ambient / BJ_LED / ZYCL)',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  if (ble.scanning) const LinearProgressIndicator(),
                  if (visibleDevices.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        ble.scanning
                            ? 'Wyszukiwanie urządzeń...'
                            : ble.devices.isNotEmpty
                                ? 'Nie znaleziono znanej nazwy. Możesz wyświetlić inne urządzenia BLE.'
                                : ble.status,
                      ),
                    )
                  else ...[
                    if (_showAllDevices)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Wymagana jest usługa FFE0 oraz charakterystyki zgodne z rozpoznanym typem sterownika.',
                        ),
                      ),
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: visibleDevices.length,
                        itemBuilder: (context, index) {
                          final result = visibleDevices[index];
                          final isTarget = BleDeviceFilter.isTarget(result);
                          return ListTile(
                            leading: Icon(
                              isTarget
                                  ? Icons.bluetooth
                                  : Icons.bluetooth_searching,
                              color: isTarget
                                  ? Theme.of(context).colorScheme.primary
                                  : null,
                            ),
                            title: Text(BleDeviceFilter.displayName(result)),
                            subtitle: Text(
                              '${isTarget ? 'Sterownik' : 'Inne urządzenie BLE'}'
                              ' • ${result.device.remoteId} • ${result.rssi} dBm',
                            ),
                            onTap: () async {
                              final controllerType =
                                  BleDeviceFilter.controllerTypeForNames([
                                result.advertisementData.advName,
                                result.device.platformName,
                              ]);
                              final selectedType = controllerType ??
                                  await showDialog<BleControllerType>(
                                    context: context,
                                    builder: (dialogContext) => AlertDialog(
                                      title:
                                          const Text('Wybierz typ sterownika'),
                                      content: const Text(
                                        'Marka auta nie określa protokołu Bluetooth. Wybierz typ zgodny ze sterownikiem. Jeśli nie masz pewności, anuluj.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(dialogContext),
                                          child: const Text('Anuluj'),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(
                                            dialogContext,
                                            BleControllerType.lenze,
                                          ),
                                          child: const Text('Lenze'),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(
                                            dialogContext,
                                            BleControllerType.zycl,
                                          ),
                                          child: const Text('ZYCL'),
                                        ),
                                      ],
                                    ),
                                  );
                              if (!context.mounted || selectedType == null) {
                                return;
                              }
                              Navigator.pop(context);
                              await ble.connect(
                                result.device,
                                controllerType: selectedType,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                  if (showOtherDevices)
                    TextButton.icon(
                      onPressed: () => setState(() => _showAllDevices = true),
                      icon: const Icon(Icons.devices_other),
                      label: Text(
                          'Pokaż wszystkie urządzenia BLE (${ble.devices.length})'),
                    ),
                  TextButton.icon(
                    onPressed: ble.scanning ? null : ble.startScan,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Skanuj ponownie'),
                  ),
                ],
              ),
            ),
          );
        },
      );
}
