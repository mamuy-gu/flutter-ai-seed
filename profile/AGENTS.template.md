# Project instructions

## Project profile

- SDK: {{SDK_MANAGER}} with {{FRAMEWORK}} {{VERSION}} ({{SDK_CONFIG}}); run every
  command through {{SDK_COMMAND}}, never a global {{SDK_BINARY}}.
- Platforms: {{PLATFORMS}}.
- State: {{STATE_MANAGEMENT}}.{{STATE_DETAILS}}
- UI: {{UI_SYSTEM}}; user-facing text is {{UI_LANGUAGE}}.
- Tests: {{TEST_STACK}} ({{TEST_COMMAND}}).
- CI: {{CI}} ({{CI_FILE}}) runs {{CI_STEPS}}.
- Lints: {{LINT_CONFIG}} for formatter and analyzer, {{EXTRA_LINTERS}} for
  {{EXTRA_LINTERS_PURPOSE}} ({{LINT_COMMAND}}). Change them there.
- Code generation: {{CODE_GENERATION}}.
- Language: code, comments, doc comments and commit messages are English.
- Checks after a code change: {{CHECK_COMMANDS}}.

## Project structure

{{PROJECT_STRUCTURE}}

## Mandatory skills

- Dart code: {{DART_STYLE_SKILLS}}; `effective-dart` for style questions.
- State: {{STATE_SKILLS}}.
- UI: `flutter-theming-and-ui`, then {{UI_REFERENCE_SKILL}}.
- Tests: `flutter-testing`.
- Build, CI, dependencies: `flutter-build-and-ci`.
- After editing `{{SOURCE_DIR}}/**/*.dart`: `flutter-hot-reload`; skip
  comment-only edits.
- Skills, this file or `docs/ai/`: `ai-context-maintenance`.

## Skills

- Local skills live in `.agents/skills/` and are not listed in
  `skills-lock.json`. Installed skills come from the skills CLI and are never
  edited by hand.
- Refresh and validate: {{SKILLS_REFRESH_COMMANDS}}.

## MCP servers

- {{MCP_SERVERS}}

## AI context layout

- Policy: `docs/ai/POLICY.md`; task map: `docs/ai/SKILL-CATALOG.md`.
- Install and update this setup with the `flutter_ai_seed` CLI
  (https://github.com/mamuy-gu/flutter-ai-seed); see `docs/ai/POLICY.md`.
