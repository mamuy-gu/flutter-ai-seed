---
name: flutter-build-and-ci
description: >-
  Flutter build and CI rules: run tooling through the pinned SDK manager, keep
  lockfiles committed, order CI steps so cheap checks fail first, configure the
  web base path and platform dependency managers. Use when changing build
  config, dependencies or CI.
metadata:
  source: local
---

# Flutter build and CI

The SDK manager, pinned versions and CI commands come from the project profile
in `AGENTS.md`; the CI file is the source of truth for the pipeline itself.
Support skills: `dart-run-static-analysis`, `dart-resolve-package-conflicts`.

## Local builds

- Call the project's SDK wrapper for every command. A globally installed SDK
  may differ from the pinned one.
- After a dependency change, update the lockfile and commit it with the
  manifest.
- Never add a dependency the current task does not need.

## CI pipeline

Order the steps by cost, so a cheap failure stops the run early:

1. format check, 2. static analysis, 3. domain linters, 4. tests, 5. build,
6. deploy.

- The artifact that CI uploads is the artifact that gets deployed.
- Pin the action versions and the SDK version used by CI.
- Cache the SDK and package downloads, not the build output.
- Deploy only from the main branch, and only after the tests pass.

## Web

- Set the base path to the deployment sub-path, or assets and deep links break.
- Check the served page without the trailing slash and keep the browser console
  clean.

## Platform dependencies

- iOS: one dependency manager per project. Do not mix pods and Swift packages
  for the same plugin without checking its documentation.
- Android: the JDK and Gradle versions belong to the repository, not to the
  machine; update them together with the plugins.
- A native dependency change is a build-and-run change: verify it on a device
  or simulator.

## Checklist

- A clean checkout plus the documented commands produce a working build.
- The lockfile is committed and the SDK version is pinned in the repository.
