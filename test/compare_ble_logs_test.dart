import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../compare_ble_logs.dart';

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('ble_comparison_test_');
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  Future<String> writeLog(String name, List<String> commands) async {
    final file = File('${directory.path}${Platform.pathSeparator}$name');
    final lines = commands.map((command) => jsonEncode({
          'timestamp': '2026-01-01T00:00:00.000',
          'command': '[$command]',
          'hex_command': command,
          'type': 'power',
          'parsed_data': <String, dynamic>{},
        }));
    await file.writeAsString(lines.join('\n'));
    return file.path;
  }

  test('compares matching, mismatched and missing commands', () async {
    final original = await writeLog('original.jsonl', ['0701', '0700', '0701']);
    final updated = await writeLog('new.jsonl', ['0701', '0701']);
    final comparator = BleLogComparator();

    await comparator.compareLogFiles(original, updated);

    expect(comparator.totalTests, 3);
    expect(comparator.passedTests, 1);
    expect(comparator.failedTests, 2);
    expect(comparator.results.map((result) => result.difference), [
      'None',
      'Command hex mismatch',
      'Missing command in new app',
    ]);
    expect(comparator.results.last.newCommand.command, 'N/A');
  });

  test('reports extra commands in the new log', () async {
    final original = await writeLog('original.jsonl', []);
    final updated = await writeLog('new.jsonl', ['0701']);
    final comparator = BleLogComparator();

    await comparator.compareLogFiles(original, updated);

    expect(comparator.failedTests, 1);
    expect(comparator.results.single.difference, 'Extra command in new app');
    expect(comparator.results.single.originalCommand.command, 'N/A');
  });
}
