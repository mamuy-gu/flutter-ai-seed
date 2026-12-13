import 'dart:io';

import 'package:flutter_ai_seed/src/resource.dart';
import 'package:test/test.dart';

String _join(String base, String rel) =>
    '$base${Platform.pathSeparator}${rel.replaceAll('/', Platform.pathSeparator)}';

void main() {
  late Directory temp;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('flutter_ai_seed_resource_');
  });

  tearDown(() {
    if (temp.existsSync()) {
      temp.deleteSync(recursive: true);
    }
  });

  group('resourceFile', () {
    test('accepts posix paths and joins them natively', () {
      final file = resourceFile(temp, 'core/skills/alpha/SKILL.md');

      expect(file.path, _join(temp.path, 'core/skills/alpha/SKILL.md'));
    });

    test('is case-preserving and does not create the file', () {
      final file = resourceFile(temp, 'Missing/File.md');

      expect(file.existsSync(), isFalse);
    });
  });

  group('resourceDir', () {
    test('accepts posix paths and joins them natively', () {
      final dir = resourceDir(temp, 'configs/flutter');

      expect(dir.path, _join(temp.path, 'configs/flutter'));
      expect(dir.existsSync(), isFalse);
    });
  });

  group('listTree', () {
    test('returns only files, sorted, with posix-relative paths', () {
      for (final rel in ['b.txt', 'a/z.txt', 'a/y.md']) {
        final file = File(_join(temp.path, rel));
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(rel);
      }
      Directory(_join(temp.path, 'empty')).createSync();

      expect(listTree(temp), ['a/y.md', 'a/z.txt', 'b.txt']);
    });

    test('returns an empty list for an empty directory', () {
      expect(listTree(temp), isEmpty);
    });
  });

  group('resolveRoot', () {
    test('finds the package root that holds seed.json', () async {
      final root = await resolveRoot();

      expect(File(_join(root.path, 'seed.json')).existsSync(), isTrue);
      expect(File(_join(root.path, 'pubspec.yaml')).existsSync(), isTrue);
    });
  });
}
