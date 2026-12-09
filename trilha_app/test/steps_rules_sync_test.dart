import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// functions/steps_rules.json is the single source of steps numbers. The
/// Dart side is generated; this fails when someone edits the JSON and forgets
/// `python3 tool/steps_rules_gen.py`.
void main() {
  test('steps_rules.g.dart matches functions/steps_rules.json', () {
    final generated = File('lib/models/steps_rules.g.dart').readAsStringSync();
    // --stdout: compara sem reescrever o arquivo no meio da suíte.
    final result = Process.runSync('python3', [
      'tool/steps_rules_gen.py',
      '--stdout',
    ]);
    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(
      result.stdout as String,
      generated,
      reason: 'Run python3 tool/steps_rules_gen.py and commit the result.',
    );
  });
}
