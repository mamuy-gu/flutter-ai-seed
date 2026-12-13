---
name: dart-private-named-parameters
description: Use when a constructor initializes private fields from named parameters, or when replacing `_x = x` initializer-list boilerplate. Covers Dart 3.12+ `this._x` syntax, its constraints and how it interacts with primary constructors.
metadata:
  source: dart.dev/language/constructors#private-named-parameters
---

# Private named parameters (Dart 3.12+)

Requires language version 3.12 or newer.

## When to use

Use a private named parameter when a constructor only copies a named argument
into a private field:

```dart
// Before 3.12.
final class Point {
  const Point({required double x, required double y}) : _x = x, _y = y;

  final double _x;
  final double _y;
}

// Dart 3.12+.
final class Point {
  const Point({required this._x, required this._y});

  final double _x;
  final double _y;
}
```

The caller always uses the public name, without the underscore:

```dart
const point = Point(x: 1, y: 2);
```

Optional and default values work like any other named parameter:

```dart
final class PointPrivate {
  const PointPrivate({this._x, this._y = 0.0});

  final double? _x;
  final double _y;
}
```

## Constraints

- **Initializing formals only.** Only `this._field` may be private. A plain
  named parameter cannot start with an underscore: `void f({int _x})` is still
  an error.
- **Public name strips one underscore.** `this._x` is called as `x:`; the name
  must have a valid public counterpart. `this._` and `this._2x` are invalid.
- **No conflicts.** The private name and the generated public name must not
  clash with any other parameter of the same constructor.
- **Initializer lists use the private name.** `Point({required this._x}) : assert(_x >= 0);`
- **Super parameters use the public name.** When a superclass declares
  `Tool({required this._price})`, the subclass forwards it as
  `Hammer({required super.price})`.

## Primary constructors

Private named parameters combine with primary constructors, but `final` or
`var` is only allowed in declaring parameters:

```dart
final class Point(final double _x, final double _y);

// Named variant keeps the public call site `Point(x: 1, y: 2)`.
final class Settings({required this._volume, this._muted = false}) {
  final double _volume;
  final bool _muted;
}
```

## When not to use

- The constructor does real work: validation, clamping, computed fields,
  defaults from other arguments. Keep an initializer list or a factory.
- The field is public: use a regular `this.x` parameter.
- The class exposes the field intentionally: a leading underscore means
  library-private, so do not add it just to shorten the call site.

## Lints that reinforce this

`use_declaring_parameters` prefers `this._x` over a manual assignment,
`initialize_in_field_declaration` moves defaults to the field declaration, and
`unnecessary_primary_constructor_body` drops empty constructor bodies. All
three are enabled in `analysis_options.yaml`.
