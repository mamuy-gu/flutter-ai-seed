import 'dart:convert';
import 'dart:io';

import 'package:flutter_ai_seed/src/resource.dart';

/// Captured outcome of one `bin/flutter_ai_seed.dart` invocation.
class CliResult {
  const CliResult(this.exitCode, this.stdout, this.stderr);

  final int exitCode;
  final String stdout;
  final String stderr;
}

/// Runs the CLI in a child Dart process so exit codes and output are observed
/// exactly as a user would see them.
Future<CliResult> runCli(List<String> args, {required Directory root}) async {
  final script =
      '${root.path}${Platform.pathSeparator}bin'
      '${Platform.pathSeparator}flutter_ai_seed.dart';
  final result = await Process.run(
    Platform.resolvedExecutable,
    ['run', script, ...args],
    workingDirectory: root.path,
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );
  return CliResult(
    result.exitCode,
    result.stdout as String,
    result.stderr as String,
  );
}

/// Locates the real package root, which holds `seed.json` and `pubspec.yaml`.
Future<Directory> packageRoot() => resolveRoot();
