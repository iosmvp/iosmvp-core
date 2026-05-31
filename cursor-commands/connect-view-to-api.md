---
description: Hook APIService + ViewModel when the backend route already exists
---

# Connect view to existing API

The **backend route already exists** (or will be added separately). Wire the SwiftUI screen to it without redesigning the API.

Use when: View/ViewModel exist, handlers are deployed, but the UI still uses mocks or empty `Task { }` blocks.

## Required reading

- `@cursor-rules/ios.md`
- `@ios/mvp-ios/App/API/TodoAPI.swift`
- `@ios/mvp-ios/App/Features/Examples/SampleCRUD/TodosViewModel.swift` — reference wiring

---

## Phase 1 — Discover (no code)

1. Read the user’s @-mentioned View + ViewModel (+ model types if any).
2. Find matching methods in `APIService` and Go handlers; if missing, say which **backend** pieces are still needed and suggest `/wire-backend-to-view` or `/add-feature` instead.
3. List each UI action → API call mapping (load, create, update, delete, toggle).
4. Confirm: error/loading/offline behavior should match Todos (`NetworkMonitor`, `errorText`, haptics) — yes/no?

**STOP** until the user approves the mapping.

---

## Phase 2 — Wire (after approval)

- Add or extend `APIService` methods only if missing; match existing request/response types.
- Update ViewModel: `@Published` state, `async` functions, optimistic updates only where Todos does.
- Update View: `Task { await viewModel… }`, disable actions when offline if applicable.
- Do not change Go/CDK unless the user explicitly asked.

Summarize how to test in the simulator.
