# Task-skill catalog

Maps task areas to portable skills (local `SKILL.md`) and to the installed
helper skills that support them. A **slot** is a documented capability without
a local skill yet: create or install it when a project needs it. Installed
skills are kept so another project can use them without a reinstall.

## Active skills

### UI and theming

- Portable skills: `flutter-theming-and-ui` (tokens, directional widgets,
  adaptive layout, accessibility) and `flutter-layout-spacing` (gaps and
  padding).
- Installed: `material-3`, `flutter-build-responsive-layout`,
  `flutter-fix-layout-issues`.
- Optional: `flutter-add-widget-preview` for widget previews.

### State management and architecture

- Portable skills: `flutter-bloc-architecture`, `flutter-bloc-conventions`,
  `flutter-bloc-ui-performance`; the profile lists them as the state trio.
- Installed: `flutter-apply-architecture-best-practices` for the UI/Logic/Data
  layering.
- Slot for other projects: `flutter-state-management` — a router for whichever
  state library the profile names.

### Immutable state

- Portable skill: `dart-copy-with-nullable` — clearing nullable fields in
  `copyWith` through a typed `Nullable` value object, with no sentinels or
  casts. The project keeps the wrapper in its shared core layer next to the
  states that use it.

### Testing

- Portable skill: `flutter-testing` — unit, bloc and widget tests, fakes,
  deterministic time, `pumpAndSettle` rules.
- Installed: `dart-add-unit-test`, `flutter-add-widget-test`.
- Slots: `dart-generate-test-mocks`, `flutter-add-integration-test`,
  `dart-collect-coverage`, `dart-migrate-to-checks-package`.

### Build, CI and platform

- Portable skill: `flutter-build-and-ci` — SDK manager, lockfile, CI order,
  web base href, platform dependency managers.
- Installed: `dart-run-static-analysis`, `dart-resolve-package-conflicts`.
- Slots: `dart-build-cli-app`, `dart-setup-ffi-assets`, `dart-use-ffigen`,
  `dart-use-path-package`.
- Config, not prose: the format gate
  (`dart format --output=none --set-exit-if-changed`) runs as the first CI
  step; the lint set lives in `analysis_options.yaml`.

### Dev workflow

- Portable skill: `flutter-hot-reload` — discover a running app through the
  Dart MCP server, choose reload or restart, skip irrelevant edits.
- Installed: `dart-fix-runtime-errors`.

### AI context maintenance

- Portable skill: `ai-context-maintenance` — where a rule belongs, add and
  update skills, validate, share with other projects.
- Installed: `skills-lint-setup`, `skills-lint-validation`.

### Dart language and docs

- Portable skills: `dart-code-style`, `dart-dot-shorthands`,
  `dart-class-member-order`, `dart-private-named-parameters` — mandatory
  before code (see the profile).
- Installed references: `dart-modern-features`,
  `dart-use-primary-constructors`, `dart-use-pattern-matching`,
  `dart-write-documentation`, `dart-use-doc-examples`, `effective-dart`.

### Cross-cutting

- `ponytail` — the smallest change that fully solves the task.

## Slots for other projects or later

### Networking and data

- Slot: `flutter-networking-and-dtos` — DTO mapping, nullable fields, codegen,
  request cancellation, timeouts, typed errors.
- Installed helpers: `flutter-use-http-package`,
  `flutter-implement-json-serialization`.
- Activate when a project talks to an API.

### Navigation

- Slot: `flutter-routing` — route table, parameters, deep links, auth
  redirects.
- Installed helper: `flutter-setup-declarative-routing`.
- Activate when a project has more than one screen or deep links.

### Localization

- Slot: `flutter-localization` — ARB files, generated localizations, locale
  resolution.
- Installed helper: `flutter-setup-localization`.
- Activate when user-facing text is not hardcoded in one language.

## Adding a portable skill

Follow `docs/ai/POLICY.md`: one task, no project-specific values, the trigger in
the description, validate with the project's skills lint. Do not duplicate an
installed skill; reference it from the portable skill instead. Add the skill to
`flutter-ai-seed` (the seed repo) so every project gets it through
`flutter_ai_seed update`, rather than editing a single project in place.
