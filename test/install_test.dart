import 'dart:convert';

import 'package:flutter_ai_seed/src/install.dart';
import 'package:test/test.dart';

import 'support/seed_fixture.dart';

void main() {
  late SeedFixture fixture;

  setUp(() => fixture = SeedFixture.create());
  tearDown(() => fixture.dispose());

  Installer buildInstaller({Map<String, String>? answers}) {
    final manifest = fixture.manifest;
    return Installer(
      root: fixture.root,
      project: fixture.project,
      manifest: manifest,
      presetName: 'demo',
      preset: manifest.preset('demo'),
      answers: answers ?? fixtureAnswers,
    );
  }

  Map<String, dynamic> lockFiles() =>
      (fixture.readLock()!['files'] as Map).cast<String, dynamic>();

  String projectHash(String path) =>
      sha256Bytes(fixture.projectFile(path).readAsBytesSync());

  group('computeFiles', () {
    test('lists skills, managed files and rendered templates', () {
      final files = buildInstaller().computeFiles();

      expect(files.keys.toSet(), fixturePaths.toSet());
      expect(utf8.decode(files['AGENTS.md']!), '# Project\n\nHello World.\n');
      expect(utf8.decode(files['docs/ai/POLICY.md']!), '# Policy\n');
      expect(utf8.decode(files['.agents/skills/alpha/SKILL.md']!), '# Alpha\n');
      expect(
        utf8.decode(files['.agents/skills/alpha/docs/notes.md']!),
        'alpha notes\n',
      );
      expect(
        utf8.decode(files['.github/workflows/deploy.yml']!),
        'name: World\nextra: none\n',
      );
    });

    test('leaves placeholders without an answer unresolved', () {
      final files = buildInstaller(answers: {'EXTRA': 'x'}).computeFiles();

      expect(utf8.decode(files['AGENTS.md']!), contains('{{NAME}}'));
    });
  });

  group('sync on a fresh project', () {
    test('writes every file and records it in the lock file', () {
      final report = buildInstaller().sync(dryRun: false, force: false);

      expect(
        report.written.toSet(),
        fixturePaths.map((path) => '$path (add)').toSet(),
      );
      expect(report.adopted, isEmpty);
      expect(report.unchanged, isEmpty);
      expect(report.drifted, isEmpty);
      expect(report.conflicts, isEmpty);

      for (final path in fixturePaths) {
        expect(fixture.projectFile(path).existsSync(), isTrue, reason: path);
      }
      expect(fixture.readProject('docs/ai/POLICY.md'), '# Policy\n');
      expect(fixture.readProject('AGENTS.md'), '# Project\n\nHello World.\n');
      expect(
        fixture.readProject('.github/workflows/deploy.yml'),
        'name: World\nextra: none\n',
      );

      final lock = fixture.readLock()!;
      expect(lock['seed'], 'test-seed');
      expect(lock['version'], fixtureVersion);
      expect(lock['preset'], 'demo');
      expect(lock['answers'], fixtureAnswers);
      expect(lockFiles().keys.toSet(), fixturePaths.toSet());
      for (final path in fixturePaths) {
        expect(lockFiles()[path], projectHash(path), reason: path);
      }
    });

    test('loadLock returns null before install and the lock afterwards', () {
      expect(buildInstaller().loadLock(), isNull);

      buildInstaller().sync(dryRun: false, force: false);
      final lock = buildInstaller().loadLock();

      expect(lock, isNotNull);
      expect(lock!.seed, 'test-seed');
      expect(lock.preset, 'demo');
    });

    test('is idempotent on a second run', () {
      buildInstaller().sync(dryRun: false, force: false);

      final report = buildInstaller().sync(dryRun: false, force: false);

      expect(report.unchanged.toSet(), fixturePaths.toSet());
      expect(report.written, isEmpty);
      expect(report.adopted, isEmpty);
      expect(report.drifted, isEmpty);
      expect(report.conflicts, isEmpty);
    });

    test('updates files whose resource changed in the seed', () {
      buildInstaller().sync(dryRun: false, force: false);
      fixture.writeRoot('core/ai/POLICY.md', '# Policy v2\n');

      final report = buildInstaller().sync(dryRun: false, force: false);

      expect(report.written, ['docs/ai/POLICY.md (update)']);
      expect(report.unchanged, hasLength(fixturePaths.length - 1));
      expect(fixture.readProject('docs/ai/POLICY.md'), '# Policy v2\n');
      expect(
        lockFiles()['docs/ai/POLICY.md'],
        projectHash('docs/ai/POLICY.md'),
      );
    });
  });

  group('sync with user edits', () {
    test('skips drifted files and keeps the edit', () {
      buildInstaller().sync(dryRun: false, force: false);
      fixture.writeProject('AGENTS.md', 'edited by hand\n');

      final report = buildInstaller().sync(dryRun: false, force: false);

      expect(report.drifted, ['AGENTS.md']);
      expect(report.written, isEmpty);
      expect(fixture.readProject('AGENTS.md'), 'edited by hand\n');
      expect(fixture.projectFile('AGENTS.md.seed').existsSync(), isFalse);
      expect(lockFiles().containsKey('AGENTS.md'), isFalse);
    });

    test('overwrites drifted files when forced', () {
      buildInstaller().sync(dryRun: false, force: false);
      fixture.writeProject('AGENTS.md', 'edited by hand\n');

      final report = buildInstaller().sync(dryRun: false, force: true);

      expect(report.written, ['AGENTS.md (overwrite (drifted))']);
      expect(fixture.readProject('AGENTS.md'), '# Project\n\nHello World.\n');
      expect(lockFiles()['AGENTS.md'], projectHash('AGENTS.md'));
    });
  });

  group('sync with pre-existing files', () {
    test('adopts a file that already matches the seed', () {
      final wanted = buildInstaller().computeFiles();
      fixture.writeProjectBytes('AGENTS.md', wanted['AGENTS.md']!);

      final report = buildInstaller().sync(dryRun: false, force: false);

      expect(report.adopted, ['AGENTS.md']);
      expect(report.conflicts, isEmpty);
      expect(report.written, hasLength(fixturePaths.length - 1));
      expect(fixture.readProject('AGENTS.md'), '# Project\n\nHello World.\n');
      expect(lockFiles()['AGENTS.md'], projectHash('AGENTS.md'));
    });

    test('writes a .seed file next to a conflicting file', () {
      final wanted = buildInstaller().computeFiles();
      fixture.writeProject('AGENTS.md', 'mine\n');

      final report = buildInstaller().sync(dryRun: false, force: false);

      expect(report.conflicts, ['AGENTS.md (conflict (wrote .seed))']);
      expect(fixture.readProject('AGENTS.md'), 'mine\n');
      expect(
        utf8.decode(fixture.projectFile('AGENTS.md.seed').readAsBytesSync()),
        utf8.decode(wanted['AGENTS.md']!),
      );
      expect(lockFiles().containsKey('AGENTS.md'), isFalse);
    });

    test('overwrites a conflicting file when forced', () {
      fixture.writeProject('AGENTS.md', 'mine\n');

      final report = buildInstaller().sync(dryRun: false, force: true);

      expect(report.written, contains('AGENTS.md (overwrite)'));
      expect(fixture.readProject('AGENTS.md'), '# Project\n\nHello World.\n');
      expect(fixture.projectFile('AGENTS.md.seed').existsSync(), isFalse);
    });
  });

  group('sync in dry-run mode', () {
    test('reports additions without writing files or a lock', () {
      final report = buildInstaller().sync(dryRun: true, force: false);

      expect(
        report.written.toSet(),
        fixturePaths.map((path) => '$path (would add)').toSet(),
      );
      expect(fixture.project.listSync(), isEmpty);
      expect(fixture.readLock(), isNull);
    });

    test('reports a conflict without writing a .seed file', () {
      fixture.writeProject('AGENTS.md', 'mine\n');

      final report = buildInstaller().sync(dryRun: true, force: false);

      expect(report.conflicts, ['AGENTS.md (would conflict (wrote .seed))']);
      expect(fixture.readProject('AGENTS.md'), 'mine\n');
      expect(fixture.projectFile('AGENTS.md.seed').existsSync(), isFalse);
      expect(fixture.readLock(), isNull);
    });

    test('reports drift without touching the edited file', () {
      buildInstaller().sync(dryRun: false, force: false);
      fixture.writeProject('AGENTS.md', 'edited by hand\n');

      final report = buildInstaller().sync(dryRun: true, force: false);

      expect(report.drifted, ['AGENTS.md']);
      expect(fixture.readProject('AGENTS.md'), 'edited by hand\n');
      expect(lockFiles()['AGENTS.md'], isNot(projectHash('AGENTS.md')));
    });
  });

  test('sha256Bytes hashes bytes as lowercase hex', () {
    expect(
      sha256Bytes(utf8.encode('abc')),
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
  });
}
