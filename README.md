# flutter-ai-seed

Reusable AI setup for Flutter projects: portable skills, a project profile
template, tool-enforced configs (lints, skills validation, CI), and an
idempotent installer/updater.

## What it installs

Three layers, described in `core/ai/POLICY.md`:

- **Portable skills** (`core/skills/`): task-scoped rules that contain no
  project name, library name, path or SDK command. Installed to
  `.agents/skills/`.
- **Project profile** (`profile/AGENTS.template.md`): the only per-project
  file. Rendered into `AGENTS.md` from your answers.
- **Configs** (`configs/flutter/`): `analysis_options.yaml`, `skills_lint.yaml`,
  `test/skills_lint_test.dart`, and the GitHub Pages CI workflow.

External reference skills (Dart, Flutter, material, ponytail, skills_lint) are
not bundled; the installer prints the `npx skills add ...` commands to fetch
them (see `seed.json` for the pinned sources and commits).

## Install

Run from the seed checkout:

```sh
git clone https://github.com/mamuy-gu/flutter-ai-seed.git
cd flutter-ai-seed
dart pub get
dart run bin/flutter_ai_seed.dart init --project /path/to/project --answers answers.json
```

Or activate globally and run `flutter_ai_seed` from anywhere:

```sh
dart pub global activate --source git https://github.com/mamuy-gu/flutter-ai-seed.git
flutter_ai_seed init --project /path/to/project
```

`init` prompts for the profile values when `--answers` is omitted. It never
silently overwrites an existing file: identical files are adopted, differing
files are written next to the original as `<file>.seed`, and `--force`
overwrites them.

## Commands

| Command | Purpose |
| --- | --- |
| `flutter_ai_seed init` | Install into a project (`--project`, `--preset flutter`, `--answers file.json`, `--force`). |
| `flutter_ai_seed update` | Re-render and refresh managed files from the same seed version; skip files you edited by hand (`--force` to overwrite). |
| `flutter_ai_seed plan` | Dry-run of `update`: print what would change. |
| `flutter_ai_seed --version` | Print the seed version. |

## Answers file

`init` renders `AGENTS.md` from `profile/AGENTS.template.md` and needs one value
per `{{KEY}}` placeholder. Pass them non-interactively with `--answers`
(`-a`); without the flag the CLI prompts for each field. `--yes` requires
`--answers` and never prompts.

The file is a flat JSON object: keys are placeholder names, values are strings.

```json
{
  "FRAMEWORK": "Flutter",
  "VERSION": "3.50.2",
  "SDK_TOOLCHAIN": "",
  "PLATFORMS": "Android, iOS, Web"
}
```

Rules:

- `VERSION` also fills `flutter-version` in the CI workflow; `EXTRA_CI_STEPS`
  is injected into the workflow after the analyze step.
- A field with a default may be omitted; a missing required field is an error.
- Multiline fields are ordinary JSON strings with `\n`; in interactive mode
  they read lines until a blank one.
- Unknown keys are ignored, so one file can serve several presets.

| Key | Meaning | Required | Default |
| --- | --- | --- | --- |
| `FRAMEWORK` | Framework name | no | `Flutter` |
| `VERSION` | Framework version, also used by CI | yes | - |
| `SDK_TOOLCHAIN` | Note appended to the SDK line, e.g. a version manager the project uses on its own; leave empty for a plain SDK | no | `""` |
| `PLATFORMS` | Target platforms | yes | - |
| `STATE_MANAGEMENT` | State management library | yes | - |
| `STATE_DETAILS` | Extra sentence after the state entry | no | `" "` |
| `UI_SYSTEM` | UI system and theme | yes | - |
| `UI_LANGUAGE` | User-facing language | yes | - |
| `TEST_STACK` | Test packages and style | yes | - |
| `TEST_COMMAND` | Test command | yes | - |
| `CI` | CI target | yes | - |
| `CI_FILE` | Workflow file path | no | `.github/workflows/deploy.yml` |
| `CI_STEPS` | CI step summary | yes | - |
| `LINT_CONFIG` | Analyzer/formatter config | no | `analysis_options.yaml` |
| `EXTRA_LINTERS` | Extra linters | no | `bloc_lint` |
| `EXTRA_LINTERS_PURPOSE` | What the extra linters check | no | `state rules` |
| `LINT_COMMAND` | Command for the extra linters | yes | - |
| `CODE_GENERATION` | Code generation setup | yes | - |
| `CHECK_COMMANDS` | Checks after a code change (multiline) | yes | - |
| `PROJECT_STRUCTURE` | Directory map (multiline) | yes | - |
| `DART_STYLE_SKILLS` | Dart style skills | no | `dart-code-style`, `dart-dot-shorthands`, `dart-class-member-order`, `dart-modern-features` |
| `STATE_SKILLS` | State management skills | yes | - |
| `UI_REFERENCE_SKILL` | UI reference skill | no | `material-3` |
| `SOURCE_DIR` | App source directory | no | `lib` |
| `SKILLS_REFRESH_COMMANDS` | Skills refresh/validation commands (multiline) | yes | - |
| `MCP_SERVERS` | MCP servers available to the agent (multiline) | yes | - |
| `EXTRA_CI_STEPS` | Extra workflow steps, YAML (multiline) | no | `""` |

`profile/answers.schema.json` is the canonical field list: it holds the prompts
and defaults used by the interactive mode. A complete example:

```json
{
  "FRAMEWORK": "Flutter",
  "VERSION": "3.50.2",
  "SDK_TOOLCHAIN": "",
  "PLATFORMS": "Android, iOS, Web",
  "STATE_MANAGEMENT": "`flutter_bloc`",
  "STATE_DETAILS": " `main.dart` creates the BLoC; there is no manual start or stop action.",
  "UI_SYSTEM": "Material 3, dark theme",
  "UI_LANGUAGE": "Russian",
  "TEST_STACK": "`flutter_test`, `bloc_test`, hand-written fakes",
  "TEST_COMMAND": "`flutter test`",
  "CI": "GitHub Actions to GitHub Pages",
  "CI_STEPS": "format, analyze, bloc lint, test, build web, deploy",
  "LINT_COMMAND": "`dart run bloc_tools:bloc lint .`",
  "CODE_GENERATION": "none; `build_runner`/`freezed` are not part of the project",
  "CHECK_COMMANDS": "`dart format --output=none --set-exit-if-changed lib test`,\n  `flutter analyze`, `dart run bloc_tools:bloc lint .`, `flutter test`",
  "PROJECT_STRUCTURE": "- `lib/core/` - shared layers: `theme/`, `ui/`.\n- `lib/features/<feature>/` - `data/`, `domain/`, `presentation/`.\n- `test/` mirrors `lib/`.",
  "STATE_SKILLS": "`flutter-bloc-conventions`, `flutter-bloc-architecture`,\n  `flutter-bloc-ui-performance`",
  "SKILLS_REFRESH_COMMANDS": "`npx --yes skills update`,\n  `dart run skills_lint`",
  "MCP_SERVERS": "`dart` (`dart mcp-server`): analysis, runtime errors, hot reload, pub, tests.",
  "EXTRA_CI_STEPS": "      - name: Bloc lint\n        run: dart run bloc_tools:bloc lint ."
}
```

## Lockfile

`init` writes `ai-seed.lock.json` in the project: the seed version, your
answers, and a SHA-256 hash of every managed file. `update` uses it to tell
"seed-managed" files from files you edited, and to re-render `AGENTS.md`
without re-asking.

## Upgrading the seed itself

Re-activate the newer ref:

```sh
dart pub global activate --source git --ref v1.2.0 https://github.com/mamuy-gu/flutter-ai-seed.git
flutter_ai_seed update --project /path/to/project
```

## Structure

```
core/skills/        portable SKILL.md files (14)
core/ai/            POLICY.md, SKILL-CATALOG.md
profile/            AGENTS.template.md, answers.schema.json
configs/flutter/    analysis_options.yaml, skills_lint.yaml,
                    skills_lint_test.dart, deploy.yml
seed.json           manifest: skills, managed/rendered files, external skills
lib/src/            installer implementation
bin/                CLI entry point
test/               unit, installer, integrity and end-to-end CLI tests
```

## Development

The package requires the Dart SDK version declared in `pubspec.yaml`
(currently Dart 3.14+).

```sh
dart pub get
dart format --output=none --set-exit-if-changed lib test bin
dart analyze
dart test
```

Coverage:

```sh
dart test --coverage=coverage
dart run coverage:format_coverage --lcov \
  --in=coverage --out=coverage/lcov.info \
  --packages=.dart_tool/package_config.json --report-on=lib
```

`dart test` covers the library units, the CLI end-to-end through
`bin/flutter_ai_seed.dart`, and the consistency of `seed.json`, the templates
and the answers schema. CI runs the same checks on every push and pull request.

## License

MIT, see `LICENSE`.

