---
name: ai-context-maintenance
description: >-
  Maintain a project's AI setup: decide whether a rule belongs to a config, the
  project profile or a skill, add and update skills, validate them, and keep the
  set portable to other projects. Use when editing AGENTS.md, adding a skill or
  refreshing installed skills.
metadata:
  source: local
---

# AI context maintenance

The layering rule and the portability requirements live in the project's AI
policy document; the task map lives in its skill catalog. `AGENTS.md` links to
both. Support skills: `skills-lint-setup` and `skills-lint-validation`.

## Where a rule belongs

- A tool can fail the build when the rule is broken: put it in a config.
- The agent must know it before choosing any task: put one short line in the
  project profile.
- It matters only for one kind of task: put it in a skill.

A rule that already lives in a config is never restated in prose; point to the
config instead.

## Writing a skill

- One task per skill; the trigger goes into the frontmatter description.
- No project name, library name, repository path, SDK command or UI language in
  the body. Read those from the project profile.
- Keep the body to decisions, step order and checklists. Tutorials stay in the
  installed reference skills.
- Reference an installed skill by name instead of copying it.
- Do not edit an installed skill: the next update overwrites it.

## Adding a skill

1. Check the catalog for an existing skill or slot for the task.
2. Create the directory and `SKILL.md` with valid frontmatter.
3. Register it in the catalog.
4. Run the project's skills validation and its test command.

## Refreshing installed skills

1. Update the installed set with the skills CLI.
2. Review the diff of installed skills before committing.
3. Run validation, analysis and tests; a new skill can break the linter.
4. Remove a skill only when the catalog says no project needs it.

## Sharing with another project

The portable skills, profile template and configs live in `flutter-ai-seed`
(`https://github.com/mamuy-gu/flutter-ai-seed`). Install and update them with
the `flutter_ai_seed` CLI instead of copying files by hand. Change a rule in
the seed once, then run `flutter_ai_seed update` in the projects that use it.
The profile stays local to each project.
