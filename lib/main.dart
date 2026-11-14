import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/color_tab.dart';
import 'screens/effects_tab.dart';
import 'screens/settings_tab.dart';
import 'screens/vehicle_tab.dart';
import 'services/ble_device_filter.dart';
import 'services/ble_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ChangeNotifierProvider(
    create: (_) => BleService()..initialize(),
    child: const AmbientApp(),
  ));
}

class AmbientApp extends StatelessWidget {
  const AmbientApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Oświetlenie Ambient',
        debugShowCheckedModeBanner: false,
        locale: const Locale('pl'),
        supportedLocales: const [Locale('pl')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xff0f172a),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff00e5ff),
            brightness: Brightness.dark,
            primary: const Color(0xff00e5ff),
            surface: const Color(0xff172337),
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(backgroundColor: Color(0xff0f172a)),
          sliderTheme: const SliderThemeData(
              showValueIndicator: ShowValueIndicator.always),
        ),
        home: const HomeScreen(),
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
      builder: (_) => const _DevicePicker(),
    );
    context.read<BleService>().startScan();
  }

  @override
  Widget build(BuildContext context) {
    final ble = context.watch<BleService>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Oświetlenie Ambient'),
        actions: [
          IconButton(
            tooltip: 'Wyszukaj sterownik Bluetooth',
            onPressed: _showDevices,
            icon: Icon(Icons.bluetooth,
                color: ble.connected ? Colors.greenAccent : Colors.redAccent),
          ),
          Tooltip(
            message: 'Zasilanie główne',
            child: Switch(
              value: ble.power,
              onChanged:
                  ble.supportsLegacyControls && !ble.busy ? ble.setPower : null,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: Colors.white.withOpacity(0.04),
            child: Row(children: [
              Icon(ble.connected ? Icons.link : Icons.link_off,
                  size: 18,
                  color: ble.connected ? Colors.greenAccent : Colors.redAccent),
              const SizedBox(width: 8),
              Expanded(child: Text(ble.status)),
            ]),
          ),
          Expanded(child: IndexedStack(index: _index, children: _tabs)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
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
                            onTap: () {
                              Navigator.pop(context);
                              ble.connect(result.device);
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
