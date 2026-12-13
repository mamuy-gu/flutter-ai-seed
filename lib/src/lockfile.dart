import 'dart:convert';
import 'dart:io';

/// Records which files the seed wrote, their SHA-256 hashes, and the answers
/// used to render them, so `update` can re-render and detect drift.
class Lockfile {
  Lockfile({
    required this.seed,
    required this.version,
    required this.preset,
    required this.answers,
    required this.files,
  });

  final String seed;
  final String version;
  final String preset;
  final Map<String, String> answers;
  final Map<String, String> files; // project-relative path (posix) -> sha256

  static Lockfile load(File file) {
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    return Lockfile(
      seed: json['seed'] as String,
      version: json['version'] as String,
      preset: json['preset'] as String,
      answers: (json['answers'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, v.toString()),
      ),
      files: (json['files'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, v.toString()),
      ),
    );
  }

  void save(File file) {
    file.parent.createSync(recursive: true);
    final body = const JsonEncoder.withIndent('  ').convert({
      'seed': seed,
      'version': version,
      'preset': preset,
      'answers': answers,
      'files': files,
    });
    file.writeAsStringSync('$body\n');
  }
}
