import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import 'support/cli.dart';

final String _sep = Platform.pathSeparator;

String _join(String base, String rel) =>
    '$base$_sep${rel.replaceAll('/', _sep)}';

String _readSeedVersion(Directory root) {
  final file = File(_join(root.path, 'seed.json'));
  final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  return json['version'] as String;
}

Map<String, String> validAnswers() => {
  'FRAMEWORK': 'Flutter',
  'VERSION': '3.50.2',
  'PLATFORMS': 'Android, iOS',
  'STATE_MANAGEMENT': '`flutter_bloc`',
  'UI_SYSTEM': 'Material 3',
  'UI_LANGUAGE': 'English',
  'TEST_STACK': '`flutter_test`',
  'TEST_COMMAND': 'flutter test',
  'CI': 'GitHub Actions to GitHub Pages',
  'CI_STEPS': 'format, analyze and test',
  'LINT_COMMAND': 'dart run bloc_lint',
  'CODE_GENERATION': '`build_runner`',
  'CHECK_COMMANDS': 'dart analyze\ndart test',
  'PROJECT_STRUCTURE': 'lib/\ntest/',
  'STATE_SKILLS': '`flutter-bloc-conventions`',
  'SKILLS_REFRESH_COMMANDS': 'npx skills update',
  'MCP_SERVERS': 'none',
  'EXTRA_CI_STEPS': '',
};

void main() {
  late Directory root;
  late Directory temp;
  late String seedVersion;

  setUpAll(() async {
    root = await packageRoot();
    seedVersion = _readSeedVersion(root);
  });

  setUp(() {
    temp = Directory.systemTemp.createTempSync('flutter_ai_seed_cli_');
  });

  tearDown(() {
    if (temp.existsSync()) {
      temp.deleteSync(recursive: true);
    }
  });

  Directory newProject() =>
      Directory(_join(temp.path, 'project'))..createSync();

  File newAnswers([Map<String, String>? answers]) {
    final file = File(_join(temp.path, 'answers.json'));
    file.writeAsStringSync(jsonEncode(answers ?? validAnswers()));
    return file;
  }

  test('--version prints the seed version', () async {
    final result = await runCli(['--version'], root: root);

    expect(result.exitCode, 0);
    expect(result.stdout.trim(), 'flutter_ai_seed $seedVersion');
    expect(result.stderr, isEmpty);
  });

  test('-v is an alias for --version', () async {
    final result = await runCli(['-v'], root: root);

    expect(result.exitCode, 0);
    expect(result.stdout.trim(), 'flutter_ai_seed $seedVersion');
  });

  test('init installs files and writes a lock file', () async {
    final project = newProject();
    final answers = newAnswers();

    final result = await runCli([
      'init',
      '--project',
      project.path,
      '--answers',
      answers.path,
    ], root: root);

    expect(result.exitCode, 0, reason: result.stderr);
    expect(result.stdout, contains('Installing flutter-ai-seed'));
    expect(result.stdout, contains('Wrote ai-seed.lock.json.'));

    for (final path in [
      'AGENTS.md',
      'ai-seed.lock.json',
      'analysis_options.yaml',
      'skills_lint.yaml',
      'test/skills_lint_test.dart',
      '.github/workflows/deploy.yml',
    ]) {
      expect(
        File(_join(project.path, path)).existsSync(),
        isTrue,
        reason: path,
      );
    }
    expect(
      Directory(_join(project.path, '.agents/skills')).existsSync(),
      isTrue,
    );

    final agents = File(_join(project.path, 'AGENTS.md')).readAsStringSync();
    expect(agents, contains('Flutter 3.50.2'));
    expect(agents, isNot(contains('{{')));
  });

  test('a second init is idempotent', () async {
    final project = newProject();
    final answers = newAnswers();
    final args = ['init', '--project', project.path, '--answers', answers.path];

    await runCli(args, root: root);
    final second = await runCli(args, root: root);

    expect(second.exitCode, 0, reason: second.stderr);
    expect(second.stdout, contains('Unchanged'));
    expect(second.stdout, isNot(contains('Written (')));
  });

  test('--yes without --answers fails with a usage error', () async {
    final project = newProject();

    final result = await runCli([
      'init',
      '--project',
      project.path,
      '--yes',
    ], root: root);

    expect(result.exitCode, 64);
    expect(result.stderr, contains('--yes requires --answers'));
  });

  test('init rejects a project directory that does not exist', () async {
    final missing = _join(temp.path, 'missing');

    final result = await runCli([
      'init',
      '--project',
      missing,
      '--answers',
      newAnswers().path,
    ], root: root);

    expect(result.exitCode, 64);
    expect(result.stderr, contains('Project directory does not exist'));
  });

  test('init reports an unknown preset as an error', () async {
    final project = newProject();

    final result = await runCli([
      'init',
      '--project',
      project.path,
      '--preset',
      'nope',
      '--answers',
      newAnswers().path,
    ], root: root);

    expect(result.exitCode, 1);
    expect(result.stderr, contains('Unknown preset'));
  });

  test('init reports a missing required answer as an error', () async {
    final project = newProject();
    final answers = validAnswers()..remove('VERSION');

    final result = await runCli([
      'init',
      '--project',
      project.path,
      '--answers',
      newAnswers(answers).path,
    ], root: root);

    expect(result.exitCode, 1);
    expect(result.stderr, contains('Missing required answer "VERSION"'));
  });

  test('plan and update require an existing lock file', () async {
    final project = newProject();

    for (final command in ['plan', 'update']) {
      final result = await runCli([
        command,
        '--project',
        project.path,
      ], root: root);

      expect(result.exitCode, 64, reason: command);
      expect(result.stderr, contains('No ai-seed.lock.json'));
    }
  });

  test('plan and update work after init', () async {
    final project = newProject();
    final answers = newAnswers();
    await runCli([
      'init',
      '--project',
      project.path,
      '--answers',
      answers.path,
    ], root: root);

    final lock = File(_join(project.path, 'ai-seed.lock.json'));
    final agents = File(_join(project.path, 'AGENTS.md'));
    final lockBefore = lock.readAsStringSync();
    final agentsBefore = agents.readAsStringSync();

    final plan = await runCli(['plan', '--project', project.path], root: root);
    expect(plan.exitCode, 0, reason: plan.stderr);
    expect(plan.stdout, contains('Planning'));
    expect(plan.stdout, contains('Unchanged'));
    expect(lock.readAsStringSync(), lockBefore);
    expect(agents.readAsStringSync(), agentsBefore);

    final update = await runCli([
      'update',
      '--project',
      project.path,
    ], root: root);
    expect(update.exitCode, 0, reason: update.stderr);
    expect(update.stdout, contains('Updating'));
    expect(update.stdout, contains('Unchanged'));
    expect(lock.readAsStringSync(), lockBefore);
    expect(agents.readAsStringSync(), agentsBefore);
  });

  test('an unknown command fails with a usage error', () async {
    final result = await runCli(['do-something'], root: root);

    expect(result.exitCode, 64);
    expect(result.stderr, contains('Could not find a command named'));
  });
}
