import 'dart:convert';
import 'dart:io';

import 'resource.dart';

class ManagedMapping {
  const ManagedMapping(this.from, this.to);
  final String from;
  final String to;
}

class RenderedMapping {
  const RenderedMapping(this.template, this.to);
  final String template;
  final String to;
}

class ExternalSkill {
  const ExternalSkill(this.source, this.ref, this.skills);
  final String source;
  final String ref;
  final List<String> skills;
}

class SkillsLintPackage {
  const SkillsLintPackage(this.agent, this.skills);
  final String agent;
  final List<String> skills;
}

class Preset {
  const Preset({
    required this.profileTemplate,
    required this.answersSchema,
    required this.skillsDir,
    required this.skills,
    required this.managed,
    required this.rendered,
    required this.externalSkills,
    required this.skillsLintPackage,
  });

  final String profileTemplate;
  final String answersSchema;
  final String skillsDir;
  final List<String> skills;
  final List<ManagedMapping> managed;
  final List<RenderedMapping> rendered;
  final List<ExternalSkill> externalSkills;
  final SkillsLintPackage skillsLintPackage;
}

class Manifest {
  const Manifest(this.name, this.version, this.presets);
  final String name;
  final String version;
  final Map<String, Preset> presets;

  Preset preset(String name) {
    final preset = presets[name];
    if (preset == null) {
      throw ArgumentError(
        'Unknown preset "$name". Available: ${presets.keys.join(', ')}.',
      );
    }
    return preset;
  }

  static Manifest load(Directory root) {
    final json = jsonDecode(resourceFile(root, 'seed.json').readAsStringSync());
    final presets = <String, Preset>{};
    for (final entry in (json['presets'] as Map<String, dynamic>).entries) {
      final data = entry.value as Map<String, dynamic>;
      presets[entry.key] = Preset(
        profileTemplate: data['profileTemplate'] as String,
        answersSchema: data['answersSchema'] as String,
        skillsDir: data['skillsDir'] as String,
        skills: List<String>.from(data['skills'] as List),
        managed: (data['managed'] as List)
            .map((m) => ManagedMapping(m['from'] as String, m['to'] as String))
            .toList(),
        rendered: (data['rendered'] as List)
            .map(
              (r) =>
                  RenderedMapping(r['template'] as String, r['to'] as String),
            )
            .toList(),
        externalSkills: (data['externalSkills'] as List)
            .map(
              (e) => ExternalSkill(
                e['source'] as String,
                e['ref'] as String,
                List<String>.from(e['skills'] as List),
              ),
            )
            .toList(),
        skillsLintPackage: SkillsLintPackage(
          (data['skillsLintPackage'] as Map)['agent'] as String,
          List<String>.from(
            (data['skillsLintPackage'] as Map)['skills'] as List,
          ),
        ),
      );
    }
    return Manifest(json['name'] as String, json['version'] as String, presets);
  }
}
