import 'dart:convert';
import 'dart:io';

import 'manifest.dart';
import 'resource.dart';

class AnswerField {
  const AnswerField({
    required this.key,
    required this.prompt,
    this.defaultValue = '',
    this.required = false,
    this.multiline = false,
  });

  final String key;
  final String prompt;
  final String defaultValue;
  final bool required;
  final bool multiline;

  factory AnswerField.fromJson(Map<String, dynamic> json) => AnswerField(
    key: json['key'] as String,
    prompt: json['prompt'] as String,
    defaultValue: (json['default'] as String?) ?? '',
    required: (json['required'] as bool?) ?? false,
    multiline: (json['multiline'] as bool?) ?? false,
  );
}

List<AnswerField> loadSchema(Directory root, Preset preset) {
  final json = jsonDecode(
    resourceFile(root, preset.answersSchema).readAsStringSync(),
  );
  return (json['fields'] as List)
      .map((f) => AnswerField.fromJson(f as Map<String, dynamic>))
      .toList();
}

/// Reads one line of interactive input, or `null` at end of input.
typedef LineReader = String? Function();

/// Writes a prompt to the interactive output.
typedef LineWriter = void Function(String text);

String _promptLine(String prompt, String defaultValue) {
  final suffix = defaultValue.isEmpty ? '' : ' [$defaultValue]';
  return '$prompt$suffix: ';
}

String _readMultiline(LineReader readLine) {
  final buffer = <String>[];
  while (true) {
    final line = readLine();
    if (line == null || line.trim().isEmpty) {
      break;
    }
    buffer.add(line);
  }
  return buffer.join('\n');
}

/// Gathers answers: from [answersFile] when given, otherwise interactively.
/// Fields with a default fall back to it when no answer is provided.
///
/// [readLine] and [write] default to the process stdin/stdout; tests pass
/// in-memory replacements instead.
Future<Map<String, String>> gatherAnswers(
  Directory root,
  Preset preset, {
  String? answersFile,
  LineReader? readLine,
  LineWriter? write,
}) async {
  final fields = loadSchema(root, preset);
  final result = <String, String>{};

  if (answersFile != null) {
    final data = jsonDecode(File(answersFile).readAsStringSync());
    if (data is! Map<String, dynamic>) {
      throw ArgumentError('Answers file must contain a JSON object.');
    }
    for (final field in fields) {
      final raw = data[field.key];
      if (raw == null) {
        if (field.defaultValue.isNotEmpty) {
          result[field.key] = field.defaultValue;
        } else if (field.required) {
          throw ArgumentError(
            'Missing required answer "${field.key}" (${field.prompt}).',
          );
        } else {
          result[field.key] = '';
        }
      } else {
        result[field.key] = raw.toString();
      }
    }
    return result;
  }

  final reader = readLine ?? stdin.readLineSync;
  final writer = write ?? ((text) => stdout.write(text));

  for (final field in fields) {
    writer(_promptLine(field.prompt, field.defaultValue));
    final value = field.multiline ? _readMultiline(reader) : (reader() ?? '');
    if (value.isEmpty) {
      if (field.defaultValue.isNotEmpty) {
        result[field.key] = field.defaultValue;
      } else if (field.required) {
        throw ArgumentError('A value is required for "${field.key}".');
      } else {
        result[field.key] = '';
      }
    } else {
      result[field.key] = value;
    }
  }
  return result;
}
