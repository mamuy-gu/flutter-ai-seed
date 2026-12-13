import 'dart:io';

import 'package:args/command_runner.dart';

import 'answers.dart';
import 'install.dart';
import 'lockfile.dart';
import 'manifest.dart';
import 'resource.dart';

const _lockfileName = 'ai-seed.lock.json';

Future<int> run(List<String> args) async {
  final root = await resolveRoot();
  final manifest = Manifest.load(root);

  if (args.length == 1 && (args.first == '--version' || args.first == '-v')) {
    stdout.writeln('flutter_ai_seed ${manifest.version}');
    return 0;
  }

  final runner = CommandRunner<int>(
    'flutter_ai_seed',
    'Installs and updates the reusable Flutter AI setup.',
  );

  runner.addCommand(_InitCommand(root, manifest));
  runner.addCommand(_UpdateCommand(root, manifest, dryRun: false));
  runner.addCommand(_UpdateCommand(root, manifest, dryRun: true));

  try {
    return await runner.run(args) ?? 0;
  } on UsageException catch (e) {
    stderr.writeln(e.message);
    stderr.writeln('Run `flutter_ai_seed help` for usage.');
    return 64;
  }
}

Directory _resolveProject(String? path) {
  final dir = Directory(path ?? '.');
  if (!dir.existsSync()) {
    throw UsageException('Project directory does not exist: ${dir.path}', '');
  }
  return dir.absolute;
}

String _join(String a, String b) => '$a${Platform.pathSeparator}$b';

class _InitCommand extends Command<int> {
  _InitCommand(this.root, this.manifest) {
    argParser
      ..addOption('project', abbr: 'p', help: 'Target project directory.')
      ..addOption('preset', defaultsTo: 'flutter', help: 'Preset to install.')
      ..addOption('answers', abbr: 'a', help: 'JSON file with profile answers.')
      ..addFlag('yes', abbr: 'y', help: 'Require --answers; do not prompt.')
      ..addFlag('force', abbr: 'f', help: 'Overwrite conflicting files.');
  }

  final Directory root;
  final Manifest manifest;

  @override
  String get name => 'init';

  @override
  String get description => 'Install the seed into a project.';

  @override
  Future<int> run() async {
    final project = _resolveProject(argResults!['project'] as String?);
    final presetName = argResults!['preset'] as String;
    final preset = manifest.preset(presetName);
    final answersFile = argResults!['answers'] as String?;
    final yes = argResults!['yes'] as bool;
    final force = argResults!['force'] as bool;

    if (yes && answersFile == null) {
      throw UsageException('--yes requires --answers <file>.', '');
    }

    final answers = await gatherAnswers(root, preset, answersFile: answersFile);

    final installer = Installer(
      root: root,
      project: project,
      manifest: manifest,
      presetName: presetName,
      preset: preset,
      answers: answers,
    );

    stdout.writeln(
      'Installing ${manifest.name} ${manifest.version} (preset $presetName) '
      'into ${project.path}',
    );
    final report = installer.sync(dryRun: false, force: force);
    _printReport(report);
    _printExternalCommands(preset);
    stdout.writeln('Wrote $_lockfileName.');
    return 0;
  }
}

class _UpdateCommand extends Command<int> {
  _UpdateCommand(this.root, this.manifest, {required this.dryRun}) {
    argParser
      ..addOption('project', abbr: 'p', help: 'Target project directory.')
      ..addFlag(
        'force',
        abbr: 'f',
        help: 'Overwrite drifted or conflicting files.',
      );
  }

  final Directory root;
  final Manifest manifest;
  final bool dryRun;

  @override
  String get name => dryRun ? 'plan' : 'update';

  @override
  String get description => dryRun
      ? 'Show what an update would change, without writing.'
      : 'Update the project from the installed seed version.';

  @override
  Future<int> run() async {
    final project = _resolveProject(argResults!['project'] as String?);
    final force = argResults!['force'] as bool;

    final lockFile = File(_join(project.path, _lockfileName));
    if (!lockFile.existsSync()) {
      throw UsageException(
        'No $_lockfileName in ${project.path}; run `flutter_ai_seed init` first.',
        '',
      );
    }
    final lock = Lockfile.load(lockFile);
    final preset = manifest.preset(lock.preset);

    final installer = Installer(
      root: root,
      project: project,
      manifest: manifest,
      presetName: lock.preset,
      preset: preset,
      answers: lock.answers,
    );

    stdout.writeln(
      '${dryRun ? 'Planning' : 'Updating'} ${lock.seed} ${lock.version} '
      '-> ${manifest.version} in ${project.path}',
    );
    final report = installer.sync(dryRun: dryRun, force: force);
    _printReport(report);
    if (!dryRun) {
      stdout.writeln('Updated $_lockfileName.');
    }
    return 0;
  }
}

void _printReport(SyncReport report) {
  void section(String title, List<String> items) {
    if (items.isEmpty) return;
    stdout.writeln('$title (${items.length}):');
    for (final item in items) {
      stdout.writeln('  $item');
    }
  }

  section('Written', report.written);
  section('Adopted (already identical)', report.adopted);
  section('Unchanged', report.unchanged);
  section('Drifted (skipped)', report.drifted);
  section('Conflicts (.seed written)', report.conflicts);

  if (report.drifted.isNotEmpty) {
    stdout.writeln('Run with --force to overwrite drifted files.');
  }
}

void _printExternalCommands(Preset preset) {
  final lines = <String>[
    'External skills are not copied; install them with the skills CLI:',
  ];
  for (final ext in preset.externalSkills) {
    lines.add(
      '  npx --yes skills add ${ext.source}@${ext.ref} '
      '--skill ${ext.skills.join(' --skill ')}',
    );
  }
  lines.add(
    '  npx --yes skills add package:skills_lint --agent '
    '${preset.skillsLintPackage.agent} --skill '
    '${preset.skillsLintPackage.skills.join(' --skill ')}',
  );
  stdout.writeln(lines.join('\n'));
}
