import 'dart:convert';
import 'dart:io';

import 'package:flutter_ai_seed/src/manifest.dart';
import 'package:flutter_ai_seed/src/resource.dart';

/// Version declared by the fake seed manifest.
const String fixtureVersion = '9.9.9';

/// A pinned 40-character ref for the fake external skill.
const String fixtureExternalRef = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

/// Answers that fully render the fake seed templates.
const Map<String, String> fixtureAnswers = {'NAME': 'World', 'EXTRA': 'none'};

/// Every project-relative path the fake seed manages.
const List<String> fixturePaths = [
  '.agents/skills/alpha/SKILL.md',
  '.agents/skills/alpha/docs/notes.md',
  'docs/ai/POLICY.md',
  'AGENTS.md',
  '.github/workflows/deploy.yml',
];

String _join(String base, String rel) =>
    '$base${Platform.pathSeparator}${rel.replaceAll('/', Platform.pathSeparator)}';

/// A disposable fake seed checkout plus a target project, both under a
/// temporary directory.
class SeedFixture {
  SeedFixture._(this.temp, this.root, this.project);

  final Directory temp;
  final Directory root;
  final Directory project;

  static SeedFixture create() {
    final temp = Directory.systemTemp.createTempSync('flutter_ai_seed_test_');
    final root = Directory(_join(temp.path, 'seed'))..createSync();
    final project = Directory(_join(temp.path, 'project'))..createSync();
    final fixture = SeedFixture._(temp, root, project);
    fixture._writeSeed();
    return fixture;
  }

  Manifest get manifest => Manifest.load(root);

  Preset get preset => manifest.preset('demo');

  File rootFile(String rel) => resourceFile(root, rel);

  File projectFile(String rel) => File(_join(project.path, rel));

  Map<String, dynamic>? readLock() {
    final file = projectFile('ai-seed.lock.json');
    if (!file.existsSync()) {
      return null;
    }
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }

  void writeRoot(String rel, String contents) {
    _write(rootFile(rel), contents);
  }

  void writeProject(String rel, String contents) {
    _write(projectFile(rel), contents);
  }

  void writeProjectBytes(String rel, List<int> bytes) {
    final file = projectFile(rel);
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes);
  }

  String readProject(String rel) => projectFile(rel).readAsStringSync();

  File writeAnswers(Map<String, Object?> answers) {
    final file = File(_join(temp.path, 'answers.json'));
    file.writeAsStringSync(jsonEncode(answers));
    return file;
  }

  File writeRawAnswers(String contents) {
    final file = File(_join(temp.path, 'answers.json'));
    file.writeAsStringSync(contents);
    return file;
  }

  void dispose() {
    if (temp.existsSync()) {
      temp.deleteSync(recursive: true);
    }
  }

  void _writeSeed() {
    _write(rootFile('seed.json'), jsonEncode(_seedJson));
    _write(rootFile('configs/answers.schema.json'), jsonEncode(_answersSchema));
    _write(
      rootFile('profile/AGENTS.template.md'),
      '# Project\n\nHello {{NAME}}.\n',
    );
    _write(
      rootFile('configs/deploy.yml'),
      'name: {{NAME}}\nextra: {{EXTRA}}\n',
    );
    _write(rootFile('core/ai/POLICY.md'), '# Policy\n');
    _write(rootFile('core/skills/alpha/SKILL.md'), '# Alpha\n');
    _write(rootFile('core/skills/alpha/docs/notes.md'), 'alpha notes\n');
  }

  static const Map<String, Object?> _seedJson = {
    'name': 'test-seed',
    'version': fixtureVersion,
    'presets': {
      'demo': {
        'profileTemplate': 'profile/AGENTS.template.md',
        'answersSchema': 'configs/answers.schema.json',
        'skillsDir': 'core/skills',
        'skills': ['alpha'],
        'managed': [
          {'from': 'core/ai/POLICY.md', 'to': 'docs/ai/POLICY.md'},
        ],
        'rendered': [
          {'template': 'profile/AGENTS.template.md', 'to': 'AGENTS.md'},
          {
            'template': 'configs/deploy.yml',
            'to': '.github/workflows/deploy.yml',
          },
        ],
        'externalSkills': [
          {
            'source': 'dart-lang/skills',
            'ref': fixtureExternalRef,
            'skills': ['dart-add-unit-test'],
          },
        ],
        'skillsLintPackage': {
          'agent': 'generic',
          'skills': ['skills-lint-setup'],
        },
      },
    },
  };

  static const Map<String, Object?> _answersSchema = {
    'fields': [
      {'key': 'NAME', 'prompt': 'Name', 'required': true},
      {'key': 'EXTRA', 'prompt': 'Extra', 'default': 'none'},
      {'key': 'NOTES', 'prompt': 'Notes', 'multiline': true},
    ],
  };
}

void _write(File file, String contents) {
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(contents);
}
