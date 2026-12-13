import 'dart:io';
import 'dart:isolate';

/// Locates the flutter_ai_seed package root, which holds `seed.json` and the
/// `core/`, `profile/` and `configs/` resources. Works both when run from a
/// clone and after `dart pub global activate`.
Future<Directory> resolveRoot() async {
  final uri = await Isolate.resolvePackageUri(
    Uri.parse('package:flutter_ai_seed/seed.json'),
  );
  if (uri != null && uri.scheme == 'file') {
    final dir = File.fromUri(uri).parent;
    if (File(_join(dir, 'seed.json')).existsSync()) {
      return dir;
    }
  }

  // Fallback for `dart run` from a checkout: walk up from the script location.
  var dir = File.fromUri(Platform.script).parent;
  while (true) {
    if (File(_join(dir, 'seed.json')).existsSync()) {
      return dir;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) {
      break;
    }
    dir = parent;
  }
  throw StateError('Cannot locate the flutter_ai_seed package root.');
}

String _join(Directory dir, String rel) {
  final normalized = rel.replaceAll('/', Platform.pathSeparator);
  return '${dir.path}${Platform.pathSeparator}$normalized';
}

/// Returns a file under the seed package root, with `/` separators accepted.
File resourceFile(Directory root, String rel) => File(_join(root, rel));

/// Returns a directory under the seed package root, with `/` separators.
Directory resourceDir(Directory root, String rel) => Directory(_join(root, rel));

/// Lists every file under [dir] recursively, returning paths relative to [dir]
/// with `/` separators.
List<String> listTree(Directory dir) {
  final result = <String>[];
  for (final entity in dir.listSync(recursive: true)) {
    if (entity is File) {
      result.add(entity.uri
          .toFilePath()
          .substring(dir.path.length + 1)
          .replaceAll(Platform.pathSeparator, '/'));
    }
  }
  result.sort();
  return result;
}
