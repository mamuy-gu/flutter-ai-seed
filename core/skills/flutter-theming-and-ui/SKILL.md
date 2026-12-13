---
name: flutter-theming-and-ui
description: >-
  UI rules for Flutter apps: theme tokens instead of hardcoded colors, spacing
  and text styles, theme extensions, directional widgets for RTL, adaptive
  layout and accessibility. Use when building, restyling or reviewing screens
  and widgets.
metadata:
  source: local
---

# Flutter theming and UI

Take the UI system, theme mode and text language from the project profile in
`AGENTS.md`. Support skills: `material-3` for components and tokens,
`flutter-layout-spacing` for gaps and padding,
`flutter-build-responsive-layout` for window size classes,
`flutter-fix-layout-issues` for overflows and unbounded constraints.

## Tokens only

- Take colors from the color scheme, never from literals or palette constants.
- Take spacing, radius, elevation and duration from one scale owned by the
  theme; do not invent a new value per widget.
- Take text styles from the text theme. When the theme cannot express a
  variant, add it to a theme extension instead of a widget-local constant.
- Both brightness modes read the same tokens; a widget does not branch on
  brightness.

## Theming

- Extend the theme with `ThemeExtension` for dimensions, gradients and other
  values the built-in color scheme and text theme do not cover.
- Read an extension through one accessor, not through a lookup repeated in
  every `build` method.
- A screen composes widgets; it does not redefine the app theme.

## Layout

- Use directional widgets and directional insets so right-to-left layouts work.
- Let `LayoutBuilder` or window size classes choose the structure, not a
  width comparison against magic numbers.
- Prefer `Column`, `Row` and `Wrap` spacing over spacer gaps, and padding at
  the edges.
- Avoid fixed heights for text containers; text scales with the system setting.

## Accessibility

- Every icon-only control has a semantics label or a tooltip.
- Interactive targets are at least 48x48 logical pixels.
- Text stays readable at the largest font scale: no clipped labels, no ellipsis
  on primary actions.

## Review checklist

- No raw color values, numeric font sizes or ad-hoc paddings in widgets.
- No width comparisons outside the layout helper.
- The screen works in right-to-left mode and at a large text scale.
