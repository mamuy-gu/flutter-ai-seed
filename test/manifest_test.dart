import 'package:test/test.dart';

import 'support/seed_fixture.dart';

void main() {
  late SeedFixture fixture;

  setUp(() => fixture = SeedFixture.create());
  tearDown(() => fixture.dispose());

  test('loads name, version and presets', () {
    final manifest = fixture.manifest;

    expect(manifest.name, 'test-seed');
    expect(manifest.version, fixtureVersion);
    expect(manifest.presets.keys, ['demo']);
  });

  test('parses every preset property', () {
    final preset = fixture.preset;

    expect(preset.profileTemplate, 'profile/AGENTS.template.md');
    expect(preset.answersSchema, 'configs/answers.schema.json');
    expect(preset.skillsDir, 'core/skills');
    expect(preset.skills, ['alpha']);

    expect(preset.managed, hasLength(1));
    expect(preset.managed.single.from, 'core/ai/POLICY.md');
    expect(preset.managed.single.to, 'docs/ai/POLICY.md');

    expect(preset.rendered, hasLength(2));
    expect(preset.rendered.first.template, 'profile/AGENTS.template.md');
    expect(preset.rendered.first.to, 'AGENTS.md');
    expect(preset.rendered.last.template, 'configs/deploy.yml');
    expect(preset.rendered.last.to, '.github/workflows/deploy.yml');

    expect(preset.externalSkills, hasLength(1));
    expect(preset.externalSkills.single.source, 'dart-lang/skills');
    expect(preset.externalSkills.single.ref, fixtureExternalRef);
    expect(preset.externalSkills.single.skills, ['dart-add-unit-test']);

    expect(preset.skillsLintPackage.agent, 'generic');
    expect(preset.skillsLintPackage.skills, ['skills-lint-setup']);
  });

  test('looks up a preset by name', () {
    expect(fixture.manifest.preset('demo').skills, ['alpha']);
  });

  test('throws for an unknown preset and lists available ones', () {
    expect(
      () => fixture.manifest.preset('missing'),
      throwsA(
        isA<ArgumentError>()
            .having(
              (error) => error.message,
              'message',
              contains('Unknown preset "missing"'),
            )
            .having((error) => error.message, 'message', contains('demo')),
      ),
    );
  });
}
