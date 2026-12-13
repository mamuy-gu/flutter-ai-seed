import 'dart:io';
import 'dart:isolate';

/// Locates the flutter_ai_seed package root, which holds `seed.json` and the
/// `core/`, `profile/` and `configs/` resources. Works both when run from a
/// clone and after `dart pub global activate`.
Future<Directory> resolveRoot() async {
  // `package:` URIs point into `lib/`, so start from a known library file and
  // walk up to the directory that holds `seed.json`.
  final uri = await Isolate.resolvePackageUri(
    Uri.parse('package:flutter_ai_seed/src/resource.dart'),
  );
  if (uri != null && uri.scheme == 'file') {
    final found = _findRoot(File.fromUri(uri).parent);
    if (found != null) {
      return found;
    }
  }

  // Fallback for `dart run` from a checkout: walk up from the script location.
  if (Platform.script.scheme == 'file') {
    final found = _findRoot(File.fromUri(Platform.script).parent);
    if (found != null) {
      return found;
    }
  }
  throw StateError('Cannot locate the flutter_ai_seed package root.');
}

Directory? _findRoot(Directory start) {
  var dir = start;
  while (true) {
    if (File(_join(dir, 'seed.json')).existsSync()) {
      return dir;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) {
      return null;
    }
    dir = parent;
  }
}

String _join(Directory dir, String rel) {
  final normalized = rel.replaceAll('/', Platform.pathSeparator);
  return '${dir.path}${Platform.pathSeparator}$normalized';
}

/// Returns a file under the seed package root, with `/` separators accepted.
File resourceFile(Directory root, String rel) => File(_join(root, rel));

/// Returns a directory under the seed package root, with `/` separators.
Directory resourceDir(Directory root, String rel) =>
    Directory(_join(root, rel));

/// Lists every file under [dir] recursively, returning paths relative to [dir]
/// with `/` separators.
List<String> listTree(Directory dir) {
  final result = <String>[];
  for (final entity in dir.listSync(recursive: true)) {
    if (entity is File) {
      result.add(
        entity.uri
            .toFilePath()
            .substring(dir.path.length + 1)
            .replaceAll(Platform.pathSeparator, '/'),
      );
    }
  }
  result.sort();
  return result;
}
