---
name: flutter-bloc-conventions
description: Official Bloc naming conventions and the official bloc_lint rule set. Use when naming or reviewing Bloc/Cubit classes, events, states or files, or when setting up or fixing the bloc linter.
metadata:
  source: bloclibrary.dev
---

# flutter_bloc conventions and lints

Pair with `flutter-bloc-architecture` for state design, boundaries, concurrency
and testing, and with `flutter-bloc-ui-performance` for widget subscriptions.
This skill covers names and the official linter.

## Names

Events are past tense — `BlocSubject` + optional noun + verb. The base class is
`BlocSubjectEvent`, the first event is `BlocSubjectStarted`.

```dart
sealed class AuthenticationEvent {}

final class AuthenticationStarted extends AuthenticationEvent {}

final class AuthenticationLogoutPressed extends AuthenticationEvent {}
```

States are nouns, and the default is **a single `BlocSubjectState` class with a
`BlocSubjectStatus` enum** of `initial`, `loading`, `success`, `failure`, plus
`copyWith` and the data fields the screen needs.

```dart
enum AuthenticationStatus { initial, loading, success, failure }

final class AuthenticationState extends Equatable {
  const AuthenticationState({
    this.status = AuthenticationStatus.initial,
    this.user,
  });

  final AuthenticationStatus status;
  final User? user;

  @override
  List<Object?> get props => [status, user];
}
```

Use sealed subclasses only when the branches are mutually exclusive and carry
genuinely different data that the single class cannot express. Then the base
class is `BlocSubjectState` and the branches are `BlocSubject` + `Initial` |
`InProgress` | `Success` | `Failure`.

```dart
sealed class AuthenticationState {}

final class AuthenticationSuccess extends AuthenticationState {}

final class AuthenticationFailure extends AuthenticationState {}
```

A domain-specific branch name is allowed when the canonical four cannot express
the state, for example `AuthenticationSignedOut`.

One bloc or cubit per file — `counter_cubit.dart`, `authentication_bloc.dart`.
Generate with `bloc new cubit --name counter` / `bloc new bloc --name
authentication` instead of inlining them in a widget file.

## Linter

`bloc_lint` is the official rule set (Dart >= 3.14). These are **not** analyzer
lints: `dart analyze` and `flutter analyze` ignore them. The `bloc` CLI from
`bloc_tools` runs them, so install both as dev dependencies and leave the
project's existing lint set in place:

```bash
fvm dart pub add dev:bloc_lint dev:bloc_tools
```

Add the recommended rules to `analysis_options.yaml`; the `bloc:` key is read by
`bloc lint` and ignored by the analyzer:

```yaml
include: package:bloc_lint/recommended.yaml
```

Run it, and wire the same command into CI next to the analyzer:

```bash
fvm dart run bloc_tools:bloc lint .
```

Recommended rules: `avoid_flutter_imports`, `avoid_public_bloc_methods`,
`avoid_public_fields`, `prefer_file_naming_conventions`,
`prefer_void_public_cubit_methods`. Also available: `avoid_build_context_extensions`,
`prefer_bloc`, `prefer_build_context_extensions`, `prefer_cubit`.

What the recommended set checks in code:
- UI talks to a `Bloc` through `add(event)` only - no public helper methods.
- Public `Cubit` methods are `void`; callers read data from `state`.
- Blocs and cubits import `package:bloc` / `package:flutter_bloc`, never Flutter
  widgets, and expose no public fields.

`avoid_public_fields` and `avoid_public_bloc_methods` target the bloc/cubit
instance, not its state and event classes.
