---
name: flutter-layout-spacing
description: >-
  Flutter layout spacing rules: prefer Column, Row and Wrap spacing over
  SizedBox gap widgets, use Padding for edges, and keep a consistent spacing
  scale. Use when building or refactoring Flutter UI.
metadata:
  source: local
---

# Flutter layout spacing

Prefer the parent's spacing properties over spacer widgets. Fewer widgets mean
less noise, and all gaps share the same value.

## Prefer spacing

Use `spacing` on `Column` and `Row`, and `spacing` plus `runSpacing` on `Wrap`:

```dart
Column(
  spacing: 12.0,
  children: [
    Text('Title'),
    Text('Body'),
  ],
);

Row(
  spacing: 16.0,
  children: [
    Icon(Icons.mic),
    Expanded(child: Text('Microphone')),
  ],
);

Wrap(
  spacing: 8.0,
  runSpacing: 8.0,
  children: chips,
);
```

Do not insert `SizedBox` only to create a gap:

```dart
// Avoid.
Column(
  children: [
    Text('Title'),
    const SizedBox(height: 12),
    Text('Body'),
  ],
);
```

## When SizedBox is appropriate

`SizedBox` is still valid for:

- a fixed size or constraint, such as `SizedBox(height: 230)`;
- an empty placeholder, such as `SizedBox.shrink()`;
- a gap that cannot be expressed by the parent's `spacing`, for example a
  one-off gap around a single child. Prefer `Padding` for that case.

## Padding for edges

Use `Padding` for outer edges and asymmetric space. Use the parent's `spacing`
for equal gaps between children.

```dart
Padding(
  padding: const .only(bottom: 8),
  child: Text('Baseline-aligned label'),
);
```

## Keep a scale

Use a small, consistent scale such as 4, 8, 12, 16 and 24. Do not mix arbitrary
values in one screen unless the design requires it.

If two gaps in one layout differ, group the children with `Padding` or a nested
layout instead of adding hidden `SizedBox` widgets.

## Checklist

- [ ] Equal gaps use `Column`/`Row`/`Wrap` spacing.
- [ ] No `SizedBox` used only as a spacer.
- [ ] Fixed sizes and empty placeholders still use `SizedBox`.
- [ ] Outer and asymmetric space uses `Padding`.
- [ ] Spacing values follow one consistent scale.
