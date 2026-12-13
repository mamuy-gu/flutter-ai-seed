# AI context policy

A project's AI setup lives in three layers. The reusable parts ship in the
`flutter-ai-seed` repository and are deployed with its `flutter_ai_seed` CLI;
portable rules live in skills, project bindings live in `AGENTS.md`.

## One home per rule

| Kind of rule | Home | Test |
| --- | --- | --- |
| Enforced by a tool | Configs: `.fvmrc`, `analysis_options.yaml`, `skills_lint.yaml`, `.github/workflows/` | Can a command fail the build when the rule is broken? |
| Applies to every session and is short | "Project profile" block in `AGENTS.md` | Must the agent know it before choosing a task? |
| Applies only to a task | `SKILL.md` under `.agents/skills/` | Would it be noise in unrelated sessions? |

Do not copy the same rule into several layers. `AGENTS.md` may point to a skill
or a config, but it must not restate its content.

## Layers

### Configs

The enforceable truth:

- `.fvmrc` — pinned Flutter SDK.
- `analysis_options.yaml` — formatter width, analyzer errors and lints.
- `skills_lint.yaml` and `test/skills_lint_test.dart` — skill validation.
- `.github/workflows/deploy.yml` — the CI gate and the web deploy.
- `skills-lock.json` — the installed skill set.

A config value is never copied into prose. Skills and `AGENTS.md` refer to the
config instead.

### Project profile (`AGENTS.md`)

Short facts that must be known before any task: SDK manager, platforms, state
management, UI system and language, test stack, CI, lints, and the list of
mandatory skills. This is the only file that is different in every project.

### Skills (`.agents/skills`)

Task-scoped procedures. Local skills are committed to git and are not listed in
`skills-lock.json`; installed skills are copied and must not be edited.

### Catalog (`docs/ai/SKILL-CATALOG.md`)

The task map: which portable skill covers a task, which installed skills
support it, and which slots are kept for other projects or later.

## Portable skills

A skill is portable when:

- its name contains no project name and no library name;
- its body contains no project commands, paths, package names, or natural
  language;
- it reads the values it needs from the "Project profile" block in `AGENTS.md`;
- it covers one task, and its description states the trigger.

Project-specific rules belong to the profile. If a library name is unavoidable,
put it in the profile and keep the skill about the task: `flutter-networking-and-dtos`
describes DTO mapping and cancellation, while Dio, Retrofit or `http` live in the
profile.

## Sharing with another project

The portable skills, the profile template and the configs are published in
`flutter-ai-seed` (`https://github.com/mamuy-gu/flutter-ai-seed`). Install them
into a project with the CLI and keep only the profile local:

```sh
flutter_ai_seed init --project /path/to/project --answers answers.json
```

The installer copies the portable skills, renders `AGENTS.md` from the
template and your answers, copies the configs, and records `ai-seed.lock.json`.
`flutter_ai_seed update` refreshes the managed files and re-renders the profile
without re-asking; it skips files edited by hand unless `--force` is passed.

Do not copy skills by hand between projects. Change a skill in `flutter-ai-seed`
and update the projects, so there is one source of truth.

## Checklist for a new project

1. Run `flutter_ai_seed init --project <project> --answers answers.json`.
2. Review the rendered `AGENTS.md` and the adopted configs.
3. Install the external skills printed by the installer with the skills CLI.
4. Run the skills lint and the test command from the profile.
5. Commit `ai-seed.lock.json` together with the installed files.
6. Do not edit installed skill copies; update them with the skills CLI instead.

## Smells

- The same rule appears in `AGENTS.md`, a skill, and a config.
- A skill is named after the project or a library.
- A skill contains `fvm`, a repository path, or the UI language.
- `AGENTS.md` grows because a procedure was added instead of a skill.
- An installed skill is edited in place.
