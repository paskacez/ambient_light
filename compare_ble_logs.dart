#!/usr/bin/env dart
// test/compare_ble_logs.dart
// Porównuje logi BLE z obu aplikacji i generuje raport różnic

import 'dart:convert';
import 'dart:io';

class BleCommand {
  final DateTime timestamp;
  final String command;
  final String hexCommand;
  final String commandType;
  final Map<String, dynamic> parsedData;

  BleCommand({
    required this.timestamp,
    required this.command,
    required this.hexCommand,
    required this.commandType,
    required this.parsedData,
  });

  BleCommand.fromJson(Map<String, dynamic> json)
      : timestamp = DateTime.parse(json['timestamp'] as String),
        command = json['command'] as String,
        hexCommand = json['hex_command'] as String,
        commandType = json['type'] as String,
        parsedData = json['parsed_data'] as Map<String, dynamic>? ?? {};

  @override
  String toString() => '$timestamp | $commandType | $command';

  String toJsonString() => jsonEncode({
        'timestamp': timestamp.toIso8601String(),
        'command': command,
        'hex_command': hexCommand,
        'type': commandType,
      });
}

class ComparisonResult {
  final String testName;
  final BleCommand originalCommand;
  final BleCommand newCommand;
  final bool isMatching;
  final String difference;

  ComparisonResult({
    required this.testName,
    required this.originalCommand,
    required this.newCommand,
    required this.isMatching,
    required this.difference,
  });
}

class BleLogComparator {
  final List<ComparisonResult> results = [];
  int totalTests = 0;
  int passedTests = 0;
  int failedTests = 0;

  Future<void> compareLogFiles(
      String originalLogFile, String newLogFile) async {
    final originalFile = File(originalLogFile);
    final newFile = File(newLogFile);

    if (!await originalFile.exists()) {
      stdout.writeln('❌ Original log file not found: $originalLogFile');
      return;
    }

    if (!await newFile.exists()) {
      stdout.writeln('❌ New log file not found: $newLogFile');
      return;
    }

    stdout.writeln('📂 Comparing logs:');
    stdout.writeln('   Original: $originalLogFile');
    stdout.writeln('   New:      $newLogFile');

    final originalCommands = await _parseLogFile(originalFile);
    final newCommands = await _parseLogFile(newFile);

    _compareCommands(originalCommands, newCommands);
  }

  Future<List<BleCommand>> _parseLogFile(File file) async {
    final lines = await file.readAsLines();
    final commands = <BleCommand>[];

    for (final line in lines) {
      if (line.isEmpty) continue;

      try {
        final json = jsonDecode(line) as Map<String, dynamic>;
        commands.add(BleCommand.fromJson(json));
      } catch (e) {
        stdout.writeln('⚠️  Error parsing line: $line');
      }
    }

    return commands;
  }

  void _compareCommands(List<BleCommand> original, List<BleCommand> newCmds) {
    final maxLength =
        [original.length, newCmds.length].reduce((a, b) => a > b ? a : b);

    stdout.writeln('\n📊 Comparison Results:');
    stdout.writeln('━' * 80);

    for (int i = 0; i < maxLength; i++) {
      totalTests++;

      final origCmd = i < original.length ? original[i] : null;
      final newCmd = i < newCmds.length ? newCmds[i] : null;

      if (origCmd == null) {
        // Nowa aplikacja wysłała dodatkową komendę
        failedTests++;
        stdout.writeln('❌ [${i + 1}] EXTRA COMMAND in New app:');
        stdout.writeln('    ${newCmd!}');
        results.add(ComparisonResult(
          testName: 'Command ${i + 1}',
          originalCommand: BleCommand(
            timestamp: DateTime.now(),
            command: 'N/A',
            hexCommand: 'N/A',
            commandType: 'N/A',
            parsedData: {},
          ),
          newCommand: newCmd,
          isMatching: false,
          difference: 'Extra command in new app',
        ));
      } else if (newCmd == null) {
        // Nowa aplikacja nie wysłała komendy
        failedTests++;
        stdout.writeln('❌ [${i + 1}] MISSING COMMAND in New app:');
        stdout.writeln('    $origCmd');
        results.add(ComparisonResult(
          testName: 'Command ${i + 1}',
          originalCommand: origCmd,
          newCommand: BleCommand(
            timestamp: DateTime.now(),
            command: 'N/A',
            hexCommand: 'N/A',
            commandType: 'N/A',
            parsedData: {},
          ),
          isMatching: false,
          difference: 'Missing command in new app',
        ));
      } else if (origCmd.hexCommand == newCmd.hexCommand) {
        // Komendy są identyczne
        passedTests++;
        stdout.writeln(
            '✅ [${i + 1}] MATCH: ${origCmd.commandType.toUpperCase()}');
        stdout.writeln('    Command: ${origCmd.command}');
        results.add(ComparisonResult(
          testName: 'Command ${i + 1}',
          originalCommand: origCmd,
          newCommand: newCmd,
          isMatching: true,
          difference: 'None',
        ));
      } else {
        // Komendy się różnią
        failedTests++;
        stdout.writeln(
            '❌ [${i + 1}] MISMATCH: ${origCmd.commandType.toUpperCase()}');
        stdout.writeln('    Original: ${origCmd.command}');
        stdout.writeln('    New:      ${newCmd.command}');
        results.add(ComparisonResult(
          testName: 'Command ${i + 1}',
          originalCommand: origCmd,
          newCommand: newCmd,
          isMatching: false,
          difference: 'Command hex mismatch',
        ));
      }
    }

    _printSummary();
  }

  void _printSummary() {
    final passRate = totalTests > 0
        ? ((passedTests / totalTests) * 100).toStringAsFixed(1)
        : '0.0';

    stdout.writeln('\n${'━' * 80}');
    stdout.writeln('📈 SUMMARY:');
    stdout.writeln('   Total Commands:  $totalTests');
    stdout.writeln('   Passed:          $passedTests ✅');
    stdout.writeln('   Failed:          $failedTests ❌');
    stdout.writeln('   Pass Rate:       $passRate%');
    stdout.writeln('${'━' * 80}\n');
  }

  Future<void> generateHtmlReport(String outputPath) async {
    final buffer = StringBuffer();

    buffer.writeln('<!DOCTYPE html>');
    buffer.writeln('<html>');
    buffer.writeln('<head>');
    buffer.writeln('<title>BLE Command Comparison Report</title>');
    buffer.writeln('<meta charset="UTF-8">');
    buffer.writeln('<style>');
    buffer.writeln('''
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body { 
        font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace;
        background: #f5f5f5;
        padding: 20px;
    }
    .container {
        max-width: 1400px;
        margin: 0 auto;
        background: white;
        padding: 30px;
        border-radius: 8px;
        box-shadow: 0 2px 10px rgba(0,0,0,0.1);
    }
    h1 {
        color: #333;
        margin-bottom: 10px;
    }
    .subtitle {
        color: #666;
        font-size: 14px;
        margin-bottom: 30px;
    }
    .summary {
        display: grid;
        grid-template-columns: repeat(4, 1fr);
        gap: 15px;
        margin-bottom: 30px;
    }
    .card {
        background: #f9f9f9;
        padding: 20px;
        border-radius: 6px;
        border-left: 4px solid #007AFF;
    }
    .card.pass { border-left-color: #34C759; }
    .card.fail { border-left-color: #FF3B30; }
    .card-value {
        font-size: 32px;
        font-weight: bold;
        color: #333;
    }
    .card-label {
        font-size: 12px;
        color: #999;
        margin-top: 8px;
        text-transform: uppercase;
    }
    table {
        width: 100%;
        border-collapse: collapse;
        margin-top: 20px;
        font-size: 13px;
    }
    th {
        background: #f0f0f0;
        padding: 12px;
        text-align: left;
        font-weight: 600;
        border-bottom: 2px solid #ddd;
        color: #333;
    }
    td {
        padding: 12px;
        border-bottom: 1px solid #eee;
    }
    tr:hover { background: #f9f9f9; }
    .status {
        font-weight: 600;
        padding: 4px 8px;
        border-radius: 3px;
        text-align: center;
    }
    .status.pass {
        background: #E8F5E9;
        color: #34C759;
    }
    .status.fail {
        background: #FFEBEE;
        color: #FF3B30;
    }
    .command-cell {
        font-family: 'Monaco', 'Courier New', monospace;
        font-size: 12px;
        background: #f5f5f5;
        padding: 8px;
        border-radius: 4px;
    }
    .footer {
        margin-top: 30px;
        padding-top: 20px;
        border-top: 1px solid #eee;
        color: #999;
        font-size: 12px;
    }
    ''');
    buffer.writeln('</style>');
    buffer.writeln('</head>');
    buffer.writeln('<body>');
    buffer.writeln('<div class="container">');
    buffer.writeln('<h1>🔄 BLE Command Comparison Report</h1>');
    buffer.writeln('<div class="subtitle">');
    buffer.writeln('Generated: ${DateTime.now().toIso8601String()}');
    buffer.writeln('</div>');

    // Summary cards
    final passRate = totalTests > 0
        ? ((passedTests / totalTests) * 100).toStringAsFixed(1)
        : '0.0';
    buffer.writeln('<div class="summary">');
    buffer.writeln('<div class="card">');
    buffer.writeln('<div class="card-value">$totalTests</div>');
    buffer.writeln('<div class="card-label">Total Commands</div>');
    buffer.writeln('</div>');

    buffer.writeln('<div class="card pass">');
    buffer.writeln('<div class="card-value">$passedTests</div>');
    buffer.writeln('<div class="card-label">Passed</div>');
    buffer.writeln('</div>');

    buffer.writeln('<div class="card fail">');
    buffer.writeln('<div class="card-value">$failedTests</div>');
    buffer.writeln('<div class="card-label">Failed</div>');
    buffer.writeln('</div>');

    buffer.writeln('<div class="card">');
    buffer.writeln('<div class="card-value">$passRate%</div>');
    buffer.writeln('<div class="card-label">Pass Rate</div>');
    buffer.writeln('</div>');
    buffer.writeln('</div>');

    // Results table
    buffer.writeln('<h2>Command Comparison Details</h2>');
    buffer.writeln('<table>');
    buffer.writeln('<thead>');
    buffer.writeln('<tr>');
    buffer.writeln('<th>#</th>');
    buffer.writeln('<th>Status</th>');
    buffer.writeln('<th>Type</th>');
    buffer.writeln('<th>Original Command</th>');
    buffer.writeln('<th>New Command</th>');
    buffer.writeln('<th>Difference</th>');
    buffer.writeln('</tr>');
    buffer.writeln('</thead>');
    buffer.writeln('<tbody>');

    for (int i = 0; i < results.length; i++) {
      final result = results[i];
      final statusClass = result.isMatching ? 'pass' : 'fail';
      final statusText = result.isMatching ? '✅ PASS' : '❌ FAIL';

      buffer.writeln('<tr>');
      buffer.writeln('<td>${i + 1}</td>');
      buffer.writeln(
          '<td><span class="status $statusClass">$statusText</span></td>');
      buffer.writeln('<td>${result.originalCommand.commandType}</td>');
      buffer.writeln(
          '<td><code class="command-cell">${result.originalCommand.command}</code></td>');
      buffer.writeln(
          '<td><code class="command-cell">${result.newCommand.command}</code></td>');
      buffer.writeln('<td>${result.difference}</td>');
      buffer.writeln('</tr>');
    }

    buffer.writeln('</tbody>');
    buffer.writeln('</table>');

    buffer.writeln('<div class="footer">');
    buffer.writeln('<p><strong>Report Details:</strong></p>');
    buffer.writeln('<ul>');
    buffer
        .writeln('<li>Generated at: ${DateTime.now().toIso8601String()}</li>');
    buffer.writeln('<li>Total Tests: $totalTests</li>');
    buffer.writeln('<li>Pass Rate: $passRate%</li>');
    buffer.writeln(
        '<li>Status: ${failedTests == 0 ? '✅ All tests passed!' : '❌ Some tests failed'}</li>');
    buffer.writeln('</ul>');
    buffer.writeln('</div>');

    buffer.writeln('</div>');
    buffer.writeln('</body>');
    buffer.writeln('</html>');

    final reportFile = File(outputPath);
    await reportFile.writeAsString(buffer.toString());
    stdout.writeln('✅ Report saved: $outputPath');
  }
}

Future<void> main(List<String> args) async {
  stdout.writeln('🔄 BLE Log Comparator\n');

  if (args.length < 2) {
    stdout.writeln(
        'Usage: dart compare_ble_logs.dart <original_log> <new_log> [output_report]');
    stdout.writeln('\nExample:');
    stdout.writeln(
        '  dart compare_ble_logs.dart logs/original_android.jsonl logs/new_android.jsonl output.html');
    exit(1);
  }

  final comparator = BleLogComparator();
  await comparator.compareLogFiles(args[0], args[1]);

  final outputPath = args.length > 2 ? args[2] : 'comparison_report.html';
  await comparator.generateHtmlReport(outputPath);
}
