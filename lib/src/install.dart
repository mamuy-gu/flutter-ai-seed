import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'lockfile.dart';
import 'manifest.dart';
import 'render.dart';
import 'resource.dart';

String sha256Bytes(List<int> bytes) => sha256.convert(bytes).toString();

String _native(String posix) => posix.replaceAll('/', Platform.pathSeparator);

class SyncReport {
  final List<String> written = [];
  final List<String> adopted = [];
  final List<String> unchanged = [];
  final List<String> drifted = [];
  final List<String> conflicts = [];
}

class Installer {
  Installer({
    required this.root,
    required this.project,
    required this.manifest,
    required this.presetName,
    required this.preset,
    required this.answers,
  });

  final Directory root;
  final Directory project;
  final Manifest manifest;
  final String presetName;
  final Preset preset;
  final Map<String, String> answers;

  File projectFile(String posixPath) =>
      File('${project.path}${Platform.pathSeparator}${_native(posixPath)}');

  Lockfile? loadLock() {
    final file = File(
      '${project.path}${Platform.pathSeparator}ai-seed.lock.json',
    );
    return file.existsSync() ? Lockfile.load(file) : null;
  }

  /// Computes every file the seed writes: skills, managed files and rendered
  /// templates. Keys are project-relative paths with `/` separators.
  Map<String, List<int>> computeFiles() {
    final files = <String, List<int>>{};
    for (final name in preset.skills) {
      final dir = resourceDir(root, '${preset.skillsDir}/$name');
      for (final rel in listTree(dir)) {
        files['.agents/skills/$name/$rel'] = resourceFile(
          root,
          '${preset.skillsDir}/$name/$rel',
        ).readAsBytesSync();
      }
    }
    for (final mapping in preset.managed) {
      files[mapping.to] = resourceFile(root, mapping.from).readAsBytesSync();
    }
    for (final mapping in preset.rendered) {
      final template = resourceFile(root, mapping.template).readAsStringSync();
      final rendered = renderTemplate(template, answers);
      final unresolved = unresolvedPlaceholders(rendered);
      if (unresolved.isNotEmpty) {
        stderr.writeln(
          'warning: unresolved placeholders in ${mapping.to}: '
          '${unresolved.join(', ')}',
        );
      }
      files[mapping.to] = utf8.encode(rendered);
    }
    return files;
  }

  /// Compares what the seed wants against the project and the previous lock,
  /// applying changes unless [dryRun] is set. [force] overwrites drifted or
  /// conflicting files.
  SyncReport sync({required bool dryRun, required bool force}) {
    final report = SyncReport();
    final lock = loadLock();
    final wanted = computeFiles();

    final newFileHashes = <String, String>{};

    for (final entry in wanted.entries) {
      final path = entry.key;
      final newBytes = entry.value;
      final newHash = sha256Bytes(newBytes);
      final target = projectFile(path);
      final oldHash = lock?.files[path];

      if (!target.existsSync()) {
        _record(report.written, dryRun, path, 'add');
        if (!dryRun) {
          target.parent.createSync(recursive: true);
          target.writeAsBytesSync(newBytes);
        }
        newFileHashes[path] = newHash;
        continue;
      }

      final currentBytes = target.readAsBytesSync();
      final currentHash = sha256Bytes(currentBytes);

      if (oldHash != null) {
        if (currentHash == oldHash) {
          // Seed-managed and not edited since install.
          if (currentHash == newHash) {
            report.unchanged.add(path);
          } else {
            _record(report.written, dryRun, path, 'update');
            if (!dryRun) {
              target.parent.createSync(recursive: true);
              target.writeAsBytesSync(newBytes);
            }
          }
          newFileHashes[path] = newHash;
        } else {
          // Edited since install: drift.
          if (force) {
            _record(report.written, dryRun, path, 'overwrite (drifted)');
            if (!dryRun) target.writeAsBytesSync(newBytes);
            newFileHashes[path] = newHash;
          } else {
            report.drifted.add(path);
          }
        }
        continue;
      }

      // No lockfile entry: pre-existing or newly introduced file.
      if (currentHash == newHash) {
        report.adopted.add(path);
        newFileHashes[path] = newHash;
      } else if (force) {
        _record(report.written, dryRun, path, 'overwrite');
        if (!dryRun) target.writeAsBytesSync(newBytes);
        newFileHashes[path] = newHash;
      } else {
        _record(report.conflicts, dryRun, path, 'conflict (wrote .seed)');
        if (!dryRun) {
          File('${target.path}.seed').parent.createSync(recursive: true);
          File('${target.path}.seed').writeAsBytesSync(newBytes);
        }
      }
    }

    if (!dryRun) {
      final lock = Lockfile(
        seed: manifest.name,
        version: manifest.version,
        preset: presetName,
        answers: answers,
        files: newFileHashes,
      );
      lock.save(
        File('${project.path}${Platform.pathSeparator}ai-seed.lock.json'),
      );
    }

    return report;
  }

  void _record(List<String> list, bool dryRun, String path, String action) {
    list.add(dryRun ? '$path (would $action)' : '$path ($action)');
  }
}
