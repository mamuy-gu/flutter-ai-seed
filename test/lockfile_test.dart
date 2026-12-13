import 'dart:convert';
import 'dart:io';

import 'package:flutter_ai_seed/src/lockfile.dart';
import 'package:test/test.dart';

Lockfile sampleLock() => Lockfile(
  seed: 'flutter-ai-seed',
  version: '1.2.3',
  preset: 'flutter',
  answers: const {'FRAMEWORK': 'Flutter', 'VERSION': '3.50.2'},
  files: const {'AGENTS.md': 'abc123', 'analysis_options.yaml': 'def456'},
);

void main() {
  late Directory temp;
  late File file;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('flutter_ai_seed_lock_');
    file = File('${temp.path}${Platform.pathSeparator}ai-seed.lock.json');
  });

  tearDown(() {
    if (temp.existsSync()) {
      temp.deleteSync(recursive: true);
    }
  });

  test('save then load round-trips every field', () {
    sampleLock().save(file);

    final loaded = Lockfile.load(file);
    expect(loaded.seed, 'flutter-ai-seed');
    expect(loaded.version, '1.2.3');
    expect(loaded.preset, 'flutter');
    expect(loaded.answers, {'FRAMEWORK': 'Flutter', 'VERSION': '3.50.2'});
    expect(loaded.files, {
      'AGENTS.md': 'abc123',
      'analysis_options.yaml': 'def456',
    });
  });

  test('save writes indented JSON with a trailing newline', () {
    sampleLock().save(file);

    final raw = file.readAsStringSync();
    expect(raw.endsWith('\n'), isTrue);
    expect(raw, contains('\n  "seed": "flutter-ai-seed"'));

    final json = jsonDecode(raw) as Map<String, dynamic>;
    expect(json['preset'], 'flutter');
    expect(json['files'], isA<Map<String, dynamic>>());
  });

  test('save creates missing parent directories', () {
    final nested = File(
      '${temp.path}${Platform.pathSeparator}a'
      '${Platform.pathSeparator}b'
      '${Platform.pathSeparator}ai-seed.lock.json',
    );
    sampleLock().save(nested);

    expect(nested.existsSync(), isTrue);
  });

  test('load converts non-string values to strings', () {
    file.writeAsStringSync(
      jsonEncode({
        'seed': 'seed',
        'version': '1.0.0',
        'preset': 'flutter',
        'answers': {'COUNT': 3, 'FLAG': true},
        'files': {'AGENTS.md': 1},
      }),
    );

    final loaded = Lockfile.load(file);
    expect(loaded.answers, {'COUNT': '3', 'FLAG': 'true'});
    expect(loaded.files, {'AGENTS.md': '1'});
  });

  test('load rejects a document without required keys', () {
    file.writeAsStringSync(jsonEncode({'seed': 'only-name'}));

    expect(() => Lockfile.load(file), throwsA(isA<TypeError>()));
  });
}
