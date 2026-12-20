import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/services/progress_service.dart';

String _ymd(DateTime d) => d.toIso8601String().substring(0, 10);
String _daysAgo(int n) =>
    _ymd(ProgressService.addCivilDays(DateTime.now(), -n));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('cena nova grava o registro que o servidor reconta', () async {
    final p = ProgressService();
    await p.completeMission(
      'amc-01',
      227,
      correct: 9,
      total: 10,
      mode: 'caminhada',
    );
    final e = p.sceneLog['amc-01@caminhada']!;
    expect(
      {
        for (final k in ['d', 'c', 't', 's', 'v']) k: e[k],
      },
      {'d': _daysAgo(0), 'c': 9, 't': 10, 's': 227, 'v': 2},
    );
    // Hora do fim: ordem das cenas do dia no servidor.
    expect(e['o'], isA<int>());
    expect(p.toCloudMap()['sceneLog'], contains('amc-01@caminhada'));
  });

  test('replay não entra no registro', () async {
    final p = ProgressService();
    await p.completeMission('amc-01', 60, correct: 5, total: 5);
    await p.completeMission('amc-01', 60, correct: 5, total: 5);
    expect(p.sceneLog.keys, ['amc-01']);
    await p.completeMission('amc-02', 60, isReplay: true, correct: 5, total: 5);
    expect(p.sceneLog.containsKey('amc-02'), isFalse);
  });

  test('nuvem: união, entrada local fica e velhas saem', () async {
    final p = ProgressService();
    await p.completeMission('a', 60, correct: 5, total: 5, mode: 'semente');
    await p.applyFromCloud({
      'version': 2,
      'sceneLog': {
        'a@semente': {'d': _daysAgo(0), 'c': 0, 't': 5, 's': 10},
        'b@semente': {'d': _daysAgo(3), 'c': 5, 't': 5, 's': 80},
        'velha@semente': {'d': _daysAgo(90), 'c': 5, 't': 5, 's': 80},
        'lixo': 'x',
      },
    });
    expect(p.sceneLog['a@semente']!['s'], 60);
    expect(p.sceneLog['b@semente']!['s'], 80);
    expect(p.sceneLog.containsKey('velha@semente'), isFalse);
    expect(p.sceneLog.containsKey('lixo'), isFalse);
  });
}
