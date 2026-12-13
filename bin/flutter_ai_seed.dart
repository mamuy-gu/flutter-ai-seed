import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:flutter_ai_seed/src/cli.dart';

Future<void> main(List<String> args) async {
  try {
    exitCode = await run(args);
  } on UsageException catch (e) {
    stderr.writeln(e.message);
    exitCode = 64;
  } catch (e) {
    stderr.writeln('error: $e');
    exitCode = 1;
  }
}
