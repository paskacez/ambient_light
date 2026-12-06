import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'ble_device_filter.dart';

class LastController {
  const LastController({required this.id, required this.type});

  final String id;
  final BleControllerType type;
}

class LastControllerStore {
  static const _key = 'last_ble_controller';

  Future<LastController?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_key);
    if (encoded == null) return null;
    final data = jsonDecode(encoded);
    if (data is! Map<String, dynamic> ||
        data['id'] is! String ||
        (data['id'] as String).trim().isEmpty ||
        data['type'] is! String) {
      throw const FormatException('Nieprawidłowe dane sterownika.');
    }
    final types =
        BleControllerType.values.where((type) => type.name == data['type']);
    if (types.length != 1) {
      throw const FormatException('Nieznany typ zapamiętanego sterownika.');
    }
    return LastController(id: data['id'] as String, type: types.single);
  }

  Future<void> save(LastController controller) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _key,
      jsonEncode({'id': controller.id, 'type': controller.type.name}),
    );
    if (!saved) throw StateError('Nie udało się zapisać sterownika.');
  }
}
