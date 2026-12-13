---
name: flutter-bloc-ui-performance
description: >-
  UI performance rules for flutter_bloc: narrow rebuilds with BlocBuilder,
  BlocSelector, context.select and records, protect heavy subtrees, optimize
  lists, and keep side effects in listeners. Use when building or reviewing
  screens bound to BLoC state.
metadata:
  source: local
---

# Flutter BLoC UI performance

Pair with `flutter-bloc-architecture` for state design and with
`dart-class-member-order` for class layout. This skill covers rebuild scope and
widget subscriptions.

## Choose the smallest subscription

| Need | Use |
| --- | --- |
| The whole screen really depends on every state | A high-level `BlocBuilder` or `context.watch`, rarely |
| One field | `BlocSelector` or `context.select` |
| Two or three fields | A record selector |
| A side effect tied to a transition | `BlocListener` with `listenWhen` |
| Both rendering and a side effect | `BlocConsumer` |
| A list container | A selector on IDs or length |
| One list item | A selector inside the item widget |
| An interaction callback | `context.read<Bloc>().add(...)` |

## Context APIs

- `context.read<T>()` reads once and does not subscribe. Never read
  `context.read<Bloc>().state` in `build` to render data: the widget will show
  stale values. Use `read` for `add(...)` in callbacks and for a point-in-time
  state snapshot when the callback really needs it.
- `context.watch<T>()` subscribes the current element. Calling it above
  `Scaffold` rebuilds the whole screen on every emission; use it only when the
  entire screen genuinely depends on every state change.
- `context.select<T, R>((value) => value.field)` subscribes to one derived
  value. Use it only inside a small leaf widget or a `Builder`, otherwise the
  whole subtree still rebuilds. Several `select` calls can read from different
  blocs in one small widget.
- `BlocSelector<Bloc, State, Selected>` is the explicit equivalent. It works
  without a context extension and creates its own isolated element.
- `BlocBuilder<Bloc, State>` is for the state itself or for a view that needs
  most of it. `buildWhen` is extra narrowing on an already small widget, not a
  replacement for moving the builder down the tree; add it only when equality is
  not enough.
- `BlocListener<Bloc, State>` is for navigation, snackbars and dialogs. Add
  `listenWhen` when the effect belongs to one transition, not to every state.
- `BlocConsumer` combines both; keep the rendering in `builder` and the effect
  in `listener`.

`buildWhen` and `listenWhen` receive the previous and current state. Keep them
cheap, pure and based on immutable values.

## Rebuild scope

- Wrap the smallest widget that actually displays the selected data, not its
  parent container.
- Hoist static and heavy subtrees outside `BlocBuilder`: `Scaffold`, page
  headers, backgrounds, maps and complex vector graphics. Mark immutable
  widgets `const`.
- `BlocBuilder` has no `child` parameter, so a widget built inside `builder`
  is rebuilt with the state. Move static children out or make them `const`.
- For `CustomPaint`, select only the values that affect the painter and keep a
  correct `shouldRepaint`. Do not rebuild the painter for unrelated state.
- Avoid selecting a whole state object when one field changes. Select the
  field, a small immutable value, or a record of related fields.
- Do not use `buildWhen` to compensate for a subscription that is too high in
  the tree. Narrow the widget first.

## Records and equality

Records compare their fields structurally, so a named record is a compact
selector for two or three values:

```dart
BlocSelector<CatalogBloc, CatalogState, ({String query, bool isLoading})>(
  selector: (state) => (query: state.query, isLoading: state.isLoading),
  builder: (context, selected) => ...,
);
```

Records only help when their fields have useful equality. For custom classes,
implement `Equatable` or `freezed`; otherwise the selector falls back to
identity and rebuilds too often. Never put mutable collections or mutable
objects in a selected record.

## Lists

Wrapping a whole `ListView.builder` in a builder that emits on every item
change rebuilds every visible row.

- Subscribe the list container to the list of IDs or to the length. Compare ID
  collections with `listEquals`, or use an immutable equatable collection:
  `buildWhen: (previous, current) => !listEquals(previous.itemIds, current.itemIds)`.
  A plain `List` uses identity equality, so `previous.itemIds != current.itemIds`
  is not a content comparison.
- Pass only the item ID and a `ValueKey(itemId)` to the row widget.
- Inside the row, subscribe to that item:
  `context.select((FeedBloc bloc) => bloc.state.itemsMap[itemId])`.
- Handle `null` after deletion and keep the row widget small.
- Do not rebuild the list for a single item's like, badge or selection change.

## Side effects

- Never navigate, show a snackbar or open a dialog from a `builder`. The
  builder can run many times and during tests.
- Put the effect in `BlocListener` or in the `listener` of `BlocConsumer`.
- Provide `listenWhen` when the effect should run only on a specific
  transition:

```dart
BlocListener<OrderBloc, OrderState>(
  listenWhen: (previous, current) =>
      previous.status != current.status &&
      current.status == OrderStatus.failure,
  listener: (context, state) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(state.error ?? 'Order failed')),
  ),
  child: const OrderForm(),
);
```

- Prefer a listener over a permanent `hasError` or `navigateTo` flag in state.
  If a one-shot flag is unavoidable, reset it after the UI handles it.

## Callbacks

- In `onPressed`, `onTap`, `onChanged` and similar callbacks, use only
  `context.read<Bloc>().add(...)`.
- Never call `context.watch` or `context.select` in a callback. They subscribe
  the widget; callbacks need a one-time read.
- If a callback needs current data, either pass it in the event or read
  `context.read<Bloc>().state` once. Do not add a subscription just to read a
  snapshot.

## Anti-patterns

- `BlocBuilder` around `Scaffold`, the whole page or the whole list.
- `context.read<Bloc>().state` inside `build`.
- `context.watch` at the root when only a label changes.
- A `BlocListener` without `listenWhen` for a one-transition effect.
- Selecting the full state when a single field drives the UI.
- Using `buildWhen` instead of moving the builder down the tree.
- Rebuilding every row because the list container subscribes to all item data.

## Review checklist

- [ ] The rebuild scope is the smallest widget that uses the data.
- [ ] Static and heavy subtrees live outside builders or are `const`.
- [ ] One to three fields use a record selector; custom types have equality.
- [ ] Lists select IDs or length at the container and item data inside rows.
- [ ] Side effects live in listeners with `listenWhen` where needed.
- [ ] Callbacks use `context.read` only.
- [ ] No `context.read(...).state` renders data in `build`.
- [ ] No navigation, snackbar or dialog runs from a builder.
