---
name: flutter-testing
description: >-
  Flutter test rules: unit tests for pure logic, bloc tests for state machines,
  widget tests for visible behaviour, hand-written fakes, deterministic time,
  and when pumpAndSettle is unsafe. Use when adding, fixing or reviewing tests.
metadata:
  source: local
---

# Flutter testing

Take the test stack and the test command from the project profile in
`AGENTS.md`. Support skills: `dart-add-unit-test` for suite structure,
`flutter-add-widget-test` for `WidgetTester` flows.

## Choosing the level

- Pure function or value object: unit test, no bindings, no widgets.
- State machine: bloc test with a fake data source, one group per event.
- Behaviour the user can see: widget test.
- Permissions, plugins or real devices: integration test, only when a widget
  test cannot express the check.

## Doubles

- Write fakes by hand when the interface is small; a fake states the behaviour
  the test depends on.
- Use generated mocks only when a build step already exists in the project.
- Never reach a real network, clock, file system or platform channel from a
  unit test.

## Determinism

- Control time: inject a clock or a scheduler instead of waiting in real time.
- No sleeping. Emit values, then await the processing.
- Every asynchronous test fails with a clear message when it times out.
- Tests do not depend on execution order or on shared mutable state.

## pumpAndSettle

- Do not call `pumpAndSettle` while an endless animation runs (progress
  indicators, blinking cursors, repeated motion): it times out.
- Pump a known number of frames or a duration instead, then assert the state.
- `pumpAndSettle` is fine for finite transitions; keep the default timeout.

## What to assert

- Assert user-visible results and emitted states, not private fields.
- Cover empty, error and boundary cases, not only the happy path.
- A bug fix ships with the test that reproduces the bug.
