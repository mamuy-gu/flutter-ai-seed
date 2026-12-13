---
name: dart-copy-with-nullable
description: >-
  Clear nullable fields in an immutable copyWith without a sentinel: wrap the
  argument in a typed nullable value object so `null` means "clear" and an
  omitted argument means "keep". Use when a copyWith cannot distinguish those
  two intents, or when replacing Object sentinels and `as` casts.
metadata:
  source: local
---

# Nullable copyWith arguments

`copyWith({T? value})` cannot express two different intents: "keep the current
value" and "set the field to `null`". An `Object?` sentinel with `as` casts
fixes the ambiguity but loses type checking.

Wrap nullable arguments in a value object.

## The wrapper

```dart
final class Nullable<T> extends Equatable {
  const new(this.value);

  /// Clears a nullable field in `copyWith`.
  static const clear = Nullable<Never>(null);

  /// Explicit value; `null` clears the field.
  final T? value;

  @override
  List<Object?> get props => [value];
}
```

`Nullable<Never>` is assignable to `Nullable<int>`, `Nullable<String>` and any
other type argument, so one `clear` constant clears every nullable field.

## Using it

```dart
State copyWith({
  Foo? foo,
  Nullable<int>? index,
  Nullable<String>? label,
}) => State(
  foo: foo ?? this.foo,
  index: index == null ? this.index : index.value,
  label: label == null ? this.label : label.value,
);
```

```dart
state.copyWith();                        // keep every nullable field
state.copyWith(index: Nullable(3));      // set
state.copyWith(index: .clear);           // clear
state.copyWith(index: const Nullable(null)); // clear, spelled out
```

The argument type is `Nullable<T>?`, so dot shorthand applies: write `.clear`,
not `Nullable.clear`.

## Rules

- Wrap only nullable fields. A non-nullable field keeps the usual
  `null means keep` rule.
- Use dot shorthand for the constant: the parameter type is `Nullable<T>?`, so
  `.clear` is enough. Write the full `Nullable.clear` only where no context
  type exists.
- Never cast the wrapped value: `value` is already `T?`.
- Do not add `clearX: bool` flags: they repeat the field list and drift.
- Do not use an `Object?` sentinel with `as` casts: the analyzer cannot check
  them.
- Keep the wrapper immutable, `const` and value-equal, so tests can compare it.
- Put the wrapper in the shared core layer next to the states that use it.

## Readable toString

A class based on `Equatable` needs `stringify: true`, otherwise `toString()`
prints only the runtime type. Set it once for the project instead of on every
class:

```dart
EquatableConfig.stringify = true;
```

Call it in the app entry point before the first state is created, and in the
test bootstrap so test failures print full objects.
