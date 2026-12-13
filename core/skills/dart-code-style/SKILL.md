---
name: dart-code-style
description: >-
  Reusable Dart formatting and declaration style: parameter layout, collection
  literals, type inference, const usage, formatting workflow and class member
  order. Use when writing, reviewing or refactoring Dart code.
metadata:
  source: local
---

# Dart code style

Pair with `effective-dart`, `dart-modern-features`, `dart-dot-shorthands` and
`dart-class-member-order`.

## Formatting

- Run `dart format` on the changed directories. Do not align code by hand.
- Use the line width and trailing-comma mode configured by the project.
- Keep one parameter on the same line. Put two or more parameters one per line
  with a trailing comma.

```dart
void resize(double width) {}

void move({
  required double x,
  required double y,
}) {}
```

- Prefer `const` for constructors, literals and values that are known at compile
  time.
- Follow the project lint for quotes and other stylistic rules instead of
  re-formatting the codebase around a personal preference.

## Collections

Do not write element types on collection literals when the context gives the
type:

```dart
final values = [1, 2, 3];
final lookup = {'a': 1};
final groups = <String, List<int>>{};
```

An empty literal without a context still needs a type:

```dart
final frames = <Float32List>[];
final ids = <String>[];
```

Do not add a redundant type just to make a literal look explicit.

## Type inference

Infer types from initializers when the type is obvious:

```dart
const kReferenceHz = 440.0;
const kNoteNames = ['C', 'D', 'E'];
var counter = 0;
```

Keep explicit types for:

- fields without initializers;
- public API that needs a stable contract;
- values whose inferred type would be too broad or unclear.

Do not annotate a local variable only to repeat the initializer's type.

## Names and members

- Use enum, named-constructor and static-member dot shorthands where the context
  type is known, following `dart-dot-shorthands`.
- Do not use `.new` at call sites; write the class name for unnamed
  constructors.
- Keep class members in the order described by `dart-class-member-order`.
- Prefer names that describe the value, not its implementation type.

## Workflow

1. Make the smallest change that solves the task.
2. Run `dart format` on the changed directories.
3. Run `dart analyze` and fix every finding.
4. Run the relevant tests.
5. Read the diff once for naming, spacing and accidental noise.

## Review checklist

- [ ] Parameters follow the one-line or vertical rule.
- [ ] Collection literals rely on context instead of redundant element types.
- [ ] Field and constant types are inferred unless clarity requires them.
- [ ] `const`, dot shorthands and class member order follow the project rules.
- [ ] Formatting and analysis pass without manual alignment.
