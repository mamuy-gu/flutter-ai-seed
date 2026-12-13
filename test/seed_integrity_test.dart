import 'dart:convert';
import 'dart:io';

import 'package:flutter_ai_seed/src/manifest.dart';
import 'package:flutter_ai_seed/src/render.dart';
import 'package:flutter_ai_seed/src/resource.dart';
import 'package:test/test.dart';

void main() {
  late Directory root;
  late Manifest manifest;

  setUpAll(() async {
    root = await resolveRoot();
    manifest = Manifest.load(root);
  });

  test('pubspec declares the manifest name and version', () {
    final pubspec = File('${root.path}${Platform.pathSeparator}pubspec.yaml')
        .readAsStringSync();

    final name = RegExp(
      r'^name:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec)?.group(1);
    final version = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec)?.group(1);

    expect(name, manifest.name.replaceAll('-', '_'));
    expect(version, manifest.version);
  });

  test('every preset points at existing resources', () {
    expect(manifest.presets, isNotEmpty);

    for (final entry in manifest.presets.entries) {
      final preset = entry.value;
      final reason = 'preset ${entry.key}';

      expect(
        resourceFile(root, preset.profileTemplate).existsSync(),
        isTrue,
        reason: '$reason profileTemplate',
      );
      expect(
        resourceFile(root, preset.answersSchema).existsSync(),
        isTrue,
        reason: '$reason answersSchema',
      );
      expect(
        resourceDir(root, preset.skillsDir).existsSync(),
        isTrue,
        reason: '$reason skillsDir',
      );

      for (final skill in preset.skills) {
        expect(
          resourceFile(
            root,
            '${preset.skillsDir}/$skill/SKILL.md',
          ).existsSync(),
          isTrue,
          reason: '$reason skill $skill',
        );
      }

      for (final mapping in preset.managed) {
        expect(
          resourceFile(root, mapping.from).existsSync(),
          isTrue,
          reason: '$reason managed ${mapping.from}',
        );
      }

      for (final mapping in preset.rendered) {
        expect(
          resourceFile(root, mapping.template).existsSync(),
          isTrue,
          reason: '$reason rendered ${mapping.template}',
        );
      }
    }
  });

  test('skills and managed targets are unique per preset', () {
    for (final entry in manifest.presets.entries) {
      final preset = entry.value;
      final reason = 'preset ${entry.key}';

      expect(preset.skills, isNotEmpty, reason: reason);
      expect(
        preset.skills.toSet(),
        hasLength(preset.skills.length),
        reason: '$reason has duplicate skills',
      );

      final targets = [
        ...preset.managed.map((mapping) => mapping.to),
        ...preset.rendered.map((mapping) => mapping.to),
      ];
      expect(targets, isNotEmpty, reason: reason);
      expect(
        targets.toSet(),
        hasLength(targets.length),
        reason: '$reason has duplicate targets',
      );
    }
  });

  test('external skills are pinned to a commit with a skill list', () {
    for (final entry in manifest.presets.entries) {
      final preset = entry.value;

      expect(preset.externalSkills, isNotEmpty, reason: entry.key);
      for (final external in preset.externalSkills) {
        expect(external.source, isNotEmpty);
        expect(
          RegExp(r'^[0-9a-f]{40}$').hasMatch(external.ref),
          isTrue,
          reason: '${external.source} ref must be a full commit hash',
        );
        expect(external.skills, isNotEmpty);
      }

      expect(preset.skillsLintPackage.agent, isNotEmpty);
      expect(preset.skillsLintPackage.skills, isNotEmpty);
    }
  });

  test('the answers schema is unique and covers rendered placeholders', () {
    for (final entry in manifest.presets.entries) {
      final preset = entry.value;
      final reason = 'preset ${entry.key}';

      final schema = jsonDecode(
        resourceFile(root, preset.answersSchema).readAsStringSync(),
      ) as Map<String, dynamic>;
      final fields = (schema['fields'] as List)
          .map((field) => (field as Map<String, dynamic>)['key'] as String)
          .toList();

      expect(fields, isNotEmpty, reason: reason);
      expect(
        fields.toSet(),
        hasLength(fields.length),
        reason: '$reason has duplicate answer keys',
      );

      final placeholders = <String>{};
      for (final mapping in preset.rendered) {
        placeholders.addAll(
          unresolvedPlaceholders(
            resourceFile(root, mapping.template).readAsStringSync(),
          ),
        );
      }

      expect(placeholders, isNotEmpty, reason: reason);
      expect(
        fields.toSet().containsAll(placeholders),
        isTrue,
        reason:
            '$reason is missing answers for '
            '${placeholders.difference(fields.toSet()).join(', ')}',
      );
      expect(
        fields.toSet().difference(placeholders),
        isEmpty,
        reason:
            '$reason declares unused answers '
            '${fields.toSet().difference(placeholders).join(', ')}',
      );
    }
  });
}
