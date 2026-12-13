---
name: flutter-hot-reload
description: >-
  Apply Flutter hot reload or hot restart after editing app sources: skip
  comment-only and out-of-scope edits, find the running app through the Dart MCP
  server, choose reload versus restart, and verify the result. Use after changes
  under the app source directory.
metadata:
  source: local
---

# Flutter hot reload

Trigger this after editing a `.dart` file in the app source directory named in
the project profile in `AGENTS.md`.

## When to skip

- Edits outside the app source directory: tests, integration tests, benchmarks,
  build scripts, tooling.
- Changes that only touch comments, doc comments or whitespace.

## Find the running app

1. List the running apps or DTD URIs with the Dart MCP server.
2. Connect to the instance that belongs to this project. When several apps are
   running, connect to each and keep the one whose workspace matches the
   current directory.
3. If nothing is running, report that instead of starting an app unasked.

## Choose the action

- `hot_reload` for widget trees, `build` methods, layout, styles and method
  bodies: state is preserved.
- `hot_restart` for `main`, `initState`, global or static state, new top-level
  declarations, changed constructor signatures, or a reload that reported an
  unsupported change.
- Prefer reload while the user reproduces a bug; a restart drops the state they
  are looking at.
- If reload fails, report the compiler error, fix it, and reload again.

## After the action

- Confirm the tool reported a successful reload or restart.
- If the change needs a plugin, platform view or native rebuild that reload
  cannot apply, say that a full restart or rebuild is required.
