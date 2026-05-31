---
description: Align Go JSON models with Swift Codable types
---

# Sync API models (Go ↔ Swift)

Fix JSON decode errors, missing fields, or drift between backend and iOS.

## Read first

- `@backend/models/`
- `@ios/mvp-ios/Features/Profile/User.swift`
- `@ios/mvp-ios/App/Features/Examples/SampleCRUD/TodoModels.swift`
- `@ios/mvp-ios/App/API/TodoAPI.swift`
- `@backend/app/handlers/todos.go` and `@backend/framework/handlers/me.go` (or user handler)

---

## Phase 1 — Compare (no edits)

User should @-mention the failing screen or error message.

1. Identify the endpoint (e.g. `GET /me`, `GET /todos`).
2. Read Go struct `json` tags and actual handler response shape.
3. Read Swift `Codable` types used by `APIService`.
4. Produce a **field diff table**:

| Field | Go type/tag | Swift property | Match? |
|---|---|---|---|

5. Note naming rules: camelCase JSON, `todoId` vs `id` if mapped in handler.

**STOP.** Show diff and proposed changes. Wait for approval.

---

## Phase 2 — Align (after approval)

- Update **both sides** if the contract should change, or the side that's wrong
- Prefer matching existing Todos/User patterns
- Update `APIService` only if request/response types change
- Remind: `./mvp deploy` if Go handlers changed; Xcode rebuild for Swift

Test: reproduce the failing call (Home Refresh, Todos load).
