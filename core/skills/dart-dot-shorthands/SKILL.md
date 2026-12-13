---
name: dart-dot-shorthands
description: >-
  Use when writing or reviewing Dart code that can omit a type name before an
  enum value, named constructor, static member, or constant. Covers context
  types, const declarations, limits and rules.
metadata:
  source: https://dart.dev/language/dot-shorthands
---

# Dart dot shorthands

Requires Dart 3.10 or newer; the constructor declarations below require 3.13 or
newer.

Use `.foo` when the surrounding context type is known and the compiler and
linter accept it. One exception: do not use `.new` at call sites for unnamed
constructors. Write the class name (`ThemeData(...)`, `PitchDetector(...)`); it
reads better.

## Context type

The context type is the type the surrounding expression is expected to have.
It comes from a variable declaration, parameter, return type, collection
element, switch case, or the left side of `==`/`!=`.

```dart
enum Status { running, stopped }
Status status = .running;
Status pick(bool run) => run ? .running : .stopped;
```

## Enums

Use shorthand in assignments, returns, arguments, switch cases, and the right
side of equality checks. A typed parameter gives a collection its element
context.

```dart
bool isRunning = status == .running;

Status next = switch (status) {
  .running => .stopped,
  .stopped => .running,
};

void setModes(List<Status> modes) {}
setModes([.running, .stopped]);
```

## Named constructors

Named and factory constructors use the same syntax, including generic classes:

```dart
void setSize(Size size) {}
setSize(const .fromHeight(56));

List<int> typed = .filled(3, 0);

final theme = ThemeData(
  colorScheme: .fromSeed(seedColor: const Color(0xFF7C5CFF)),
);
```

## Constructor declarations and calls

Declarations may use the concise constructor syntax: `new(...)` for an unnamed
constructor and `new name(...)` for a named one. The ban is only on `.new` at
call sites; there, write the class name for readability:

```dart
class PageState extends State<Page> {
  final controller = ScrollController();
}

ThemeData theme() => ThemeData(brightness: .dark);

void configure(RecordConfig config) {}
configure(RecordConfig(encoder: .pcm16bits));
```

## Static members

Static methods, getters, and fields use shorthand when the context type is the
declaring type:

```dart
int port = .parse('8080');
BigInt zero = .zero;
Future<void> start() => .value();
Stream<int> emptyStream() => const .empty();
```

## Constants

Omit the type when the initializer makes it clear, even for top-level and
static constants:

```dart
const kA4Hz = 440.0;
const kTuningPresets = [TuningPreset(...), TuningPreset(...)];
const _inTuneColor = Color(0xFF4ADE80);
```

Because the constant type is inferred, its initializer has no context, so
constructors inside constant declarations stay explicit. Shorthand still works
when a typed context wraps the const expression:

```dart
void setSize(Size size) {}
setSize(const .fromHeight(56));
```

## Limits

- **Broad context resolves the broad type.** `EdgeInsetsGeometry` exposes
  `zero`, `all`, `only`, and `fromLTRB`; `BorderRadiusGeometry` exposes `zero`
  and `circular`. Therefore `Padding(padding: const .all(24))` and
  `RoundedRectangleBorder(borderRadius: .circular(24))` work.
- **Subtype constructors are not inherited.** `ShapeBorder`, `Widget`,
  `Object?`, and `InlineSpan` do not expose the concrete subtype constructor.
  Keep `RoundedRectangleBorder`, `Text`, `AppBarTheme`, and `TextSpan` explicit
  in those contexts. `ThemeData.appBarTheme` is typed `Object?`, so keep
  `AppBarTheme(...)`.
- **Equality is asymmetric.** The shorthand must be on the right side:
  `status == .running` works; `.running == status` does not. A complex right
  side and a cast that erases the type do not work.
- **No context, no shorthand.** `final x = Foo();`, `final status = .running;`,
  and expression statements such as `.log('x');` do not compile.
- **Operators don't pass context inward.** `center + Offset(1, 2) * 3` has no
  context for the `Offset` receiver; keep the explicit constructor or add a
  typed local.
- **Chains.** The resolved value must match the original context type after the
  chain; `.fromCharCode(72).toLowerCase()` works for a `String` context.
- **Nullable and `FutureOr`.** Static members of `T` work for `T?` and
  `FutureOr<T>`, not for `Null` or `Future`.

## Rules

- Never use `.new` at call sites; write the class name.
- Omit types on constants whose initializer makes the type clear, including
  global and static constants.
- Do not add a redundant type annotation just to enable shorthand. Use it where
  the type is already explicit or provided by context.
- Run the project formatter and analyzer after edits.
