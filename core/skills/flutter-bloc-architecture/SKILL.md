---
name: flutter-bloc-architecture
description: >-
  Architecture standards for flutter_bloc features: state design, layer
  boundaries, provider lifecycle, event concurrency and bloc_test coverage. Use
  when designing a new feature, choosing between a single state and sealed
  states, reviewing BLoC code, or writing BLoC tests.
metadata:
  source: local
---

# Flutter BLoC architecture

This skill covers structure, state design, lifecycle and testing. It does not
redefine event or state names: follow `flutter-bloc-conventions`. For
widget-level subscriptions and rebuild scoping see
`flutter-bloc-ui-performance`; for class member order see
`dart-class-member-order`.

## State shape

Prefer **one state class with a status enum and `copyWith`**. It is the default:
most screens update several independent parts, keep old data visible while new
data loads, and need a form or a list to survive a refresh or an error.

Reach for **sealed subclasses** only when the branches are mutually exclusive
and carry genuinely different data, so a nullable field or a status enum cannot
express them. When in doubt, keep one state class and add a status value. Pick
one shape per feature and do not mix them just to avoid a migration.

```dart
enum CatalogStatus { initial, loading, success, failure }

final class CatalogState extends Equatable {
  const CatalogState({
    this.status = CatalogStatus.initial,
    this.items = const [],
    this.query = '',
    this.error,
  });

  final CatalogStatus status;
  final List<Item> items;
  final String query;
  final String? error;

  CatalogState copyWith({
    CatalogStatus? status,
    List<Item>? items,
    String? query,
    String? error,
  }) => CatalogState(
    status: status ?? this.status,
    items: items ?? this.items,
    query: query ?? this.query,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [status, items, query, error];
}
```

Rules that apply to both shapes:

- Every field is `final`. All state and event classes implement `Equatable` or
  use `freezed`, so identical emissions are suppressed and tests stay stable.
- State holds data only. Do not put `BuildContext`, controllers, subscriptions,
  callbacks or streams into state.
- Cheap derived getters are fine. Move expensive calculations to the domain
  layer or the bloc.
- Store large collections with frequent item updates as `Map<Id, Item>` plus
  an ordered `List<Id>`. A flat `List` is fine for small or read-only lists.
- Keep user-facing localization out of domain models when the app has several
  locales. Store an error code or a typed failure and format it in the UI. A
  ready-made message is acceptable for a single-locale app.

## Bloc or Cubit

Both map inputs to state. Pick by the shape of the flow, not by habit.

- **Cubit** for simple, direct updates: a method call emits the next state, there
  are no meaningful events, and the feature is local and low complexity (toggles,
  filters, form flags, theme mode). Public methods stay `void`; callers read the
  result from `state`.
- **Bloc** when user actions deserve explicit events, the flow has
  loading/success/failure transitions, or the logic benefits from a state machine
  (auth, pagination, checkout, sync, multi-step workflows).
- Do not use a Bloc for trivial widget-local state; keep it in the widget or lift
  it to a Cubit.

Dependencies: a Flutter app needs only `flutter_bloc` (it pulls in `bloc`); a
Dart-only library uses `bloc` alone. Do not add both to one app.

## Boundaries

- A bloc or cubit maps inputs to states. Network, database, cache and DTO
  mapping belong to repositories, services and use cases.
- Inject dependencies through the constructor. Never create services inside a
  bloc or reach for a service locator in its methods.
- A bloc must not know about another bloc. Share a reactive repository or
  coordinate the two in the UI with `BlocListener`.
- Never pass `BuildContext` to a bloc, cubit, event or state. Navigation,
  snackbars and dialogs are UI responsibilities.
- Keep one bloc per feature responsibility. A bloc that owns the whole app is
  harder to test and impossible to dispose with a screen.
- A bloc may own timers and subscriptions, but it must cancel them in
  `close()`.
- Do not over-layer a small feature. Pure input-to-domain calculations may stay
  in the bloc, and an event handler may call an injected service. Data access
  and DTO mapping still belong outside the bloc.

## Lifecycle

- Global blocs such as authentication, theme and locale live above
  `MaterialApp` in a `MultiBlocProvider`.
- Screen, modal and form blocs are created where that route or screen is built,
  so `BlocProvider` closes them when the screen leaves the tree.
- A bloc created manually is closed manually. A bloc owned by `BlocProvider` is
  never closed by the widget.
- Widget subscriptions, narrowing and one-shot side effects follow
  `flutter-bloc-ui-performance`.

## Concurrency

By default event handlers can run concurrently. Async handlers for start, stop,
submit or navigation can interleave and produce stale states.

- If a feature has only one or two guarded operations, a synchronous boolean
  guard set before the first `await` is enough.
- Add `bloc_concurrency` when ordering or de-duplication matters:
  - `restartable()` for search and autocomplete;
  - `droppable()` for submit buttons and pagination;
  - `sequential()` for an ordered queue;
  - `concurrent()` when handlers are independent.
- Do not silently drop a user action that the UI presented as available. Disable
  the control or show a pending state instead.

```dart
on<SearchChanged>(_onSearchChanged, transformer: restartable());
on<FormSubmitted>(_onFormSubmitted, transformer: droppable());
```

`bloc_concurrency` is a separate dependency. Add it when a feature needs a
transformer, not pre-emptively.

## Testing

Test every bloc and cubit with `blocTest` from `bloc_test`.

- Cover the full emission chain, including intermediate loading and error
  states. Do not assert only the final state.
- Use `isA<StateType>().having(...)` to verify the fields that matter.
- Cover validation, empty results, cancellation, permission failures, timeouts
  and stream errors.
- Verify side effects: service calls, call counts and "no call" cases.
- Prefer hand-written fakes or stubs for small interfaces. They are explicit and
  need no code generation. Use a mocking package only when the dependency has a
  large surface and interaction verification is central to the test.
- Test `copyWith` and state equality when they are custom. Missing props cause
  duplicate emissions and flaky UI.
- Use `seed` to start from an existing state, `wait` for debounce or timers, and
  `act` for multi-step flows.
- Do not test private methods. Drive behavior through events or public cubit
  methods.

```dart
blocTest<LoginBloc, LoginState>(
  'emits loading and success for valid credentials',
  build: () => LoginBloc(auth: fakeAuth),
  act: (bloc) => bloc.add(
    const LoginSubmitted(email: 'user@example.com', password: 'secret'),
  ),
  expect: () => [
    isA<LoginState>().having((state) => state.status, 'status', LoginStatus.loading),
    isA<LoginState>().having((state) => state.status, 'status', LoginStatus.success),
  ],
  verify: (_) {
    expect(fakeAuth.loginCalls, 1);
  },
);
```

## Review checklist

- [ ] One state class with a status enum by default; sealed only when branches
      carry genuinely different data.
- [ ] All fields are `final` and equality includes every field.
- [ ] No `BuildContext`, controllers or subscriptions in state.
- [ ] I/O lives outside the bloc; dependencies are injected.
- [ ] No bloc references another bloc.
- [ ] Provider scope and `close()` ownership are correct.
- [ ] Async handlers use guards or concurrency transformers intentionally.
- [ ] Tests cover loading, success, failure and side effects.
- [ ] Names follow the project's Bloc conventions.
