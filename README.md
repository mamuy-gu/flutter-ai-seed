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

## Lockfile

`init` writes `ai-seed.lock.json` in the project: the seed version, your
answers, and a SHA-256 hash of every managed file. `update` uses it to tell
"seed-managed" files from files you edited, and to re-render `AGENTS.md`
without re-asking.

## Upgrading the seed itself

Re-activate the newer ref:

```sh
dart pub global activate --source git --ref v1.0.0 https://github.com/mamuy-gu/flutter-ai-seed.git
flutter_ai_seed update --project /path/to/project
```

## Structure

```
core/skills/        portable SKILL.md files (14)
core/ai/            POLICY.md, SKILL-CATALOG.md
profile/            AGENTS.template.md, answers.schema.json
configs/flutter/    analysis_options.yaml, skills_lint.yaml,
                    skills_lint_test.dart, deploy.yml, fvmrc.template
seed.json           manifest: skills, managed/rendered files, external skills
lib/src/            installer implementation
bin/                CLI entry point
```
