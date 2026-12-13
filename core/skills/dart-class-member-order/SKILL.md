---
name: dart-class-member-order
description: >-
  Recommended member order for Dart and Flutter classes: constructors,
  constants, static factories, final fields, static members, mutable fields,
  getters, setters, operators, methods, build, equality and diagnostics. Use
  when creating or reorganizing a class.
metadata:
  source: local
---

# Dart class member order

Keep the same member order in every class. A stable layout makes diffs smaller
and makes navigation predictable. Apply the same spirit to enums and
extensions.

## Order

1. Constructors. The unnamed or default constructor comes first, followed by
   named and factory constructors.
2. Constants of the same type as the class.
3. Static methods that return the same type as the class.
4. `final` fields initialized from the constructor.
5. Other static methods.
6. Static properties and constants.
7. For each mutable field, in field order: getter, private field, setter.
8. Read-only properties, except `hashCode`.
9. Operators, except `operator ==`.
10. Methods, except `toString` and `build`.
11. `build` for `Widget` and `State` classes.

After that, in this order:

- `operator ==`
- `hashCode`
- `toString`
- diagnostic members such as `debugFillProperties` and
  `debugDescribeChildren`

## Notes

- `final` fields that are not initialized from the constructor stay with the
  other fields. Keep related fields together.
- A getter that exposes a mutable private field belongs to that field, not to
  unrelated read-only properties.
- `@override` does not change the category. Place the member where its kind
  belongs.
- `Equatable.props` is a read-only property: keep it with the other read-only
  properties, before methods, not at the end of the class.
- Keep annotations and doc comments attached to their member.
- For enums: values first, then the constructor, fields, getters and methods.
- Extensions have no constructor. Keep their members in the same category
  order.
- `eval` and other generated members follow the category they belong to; do
  not move them to the end just because a generator created them.

## Example

```dart
final class Money {
  const Money(this.cents);

  const Money.empty() : cents = 0;

  static const zero = Money(0);

  static Money parse(String source) => Money(_digitsOnly(source));

  final int cents;

  static int _digitsOnly(String source) =>
      int.parse(source.replaceAll(RegExp(r'\D'), ''));

  static const maxCents = 1000000;

  int get dollars => cents ~/ 100;

  Money add(Money other) => Money(cents + other.cents);

  @override
  bool operator ==(Object other) => other is Money && other.cents == cents;

  @override
  int get hashCode => cents.hashCode;

  @override
  String toString() => 'Money($cents)';
}
```

For a `Widget` or `State`, `build` is last among methods. Equality, hash code,
`toString` and diagnostic overrides come after it.
