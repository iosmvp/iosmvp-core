---
description: Wire Go + CDK + ViewModel to an existing SwiftUI screen (analyze → confirm → build)
---

# Wire backend to this SwiftUI view

You are in the **iOS MVP Starter**: SwiftUI (MVVM) + Go Lambda + API Gateway + Cognito JWT + DynamoDB (CDK).

The user wants backend functionality for an **existing SwiftUI screen**. Work in two phases. **Never skip Phase 1.**

## Required reading (before any edits)

Read these project files and follow them exactly:

- `@cursor-rules/add-feature.md` — end-to-end checklist
- `@cursor-rules/ios.md` — MVVM boundaries
- `@cursor-rules/backend.md` — Go handler patterns
- `@ios/mvp-ios/App/Features/Examples/SampleCRUD/` — reference CRUD (Todos): View, ViewModel, models, APIService usage
- `@ios/mvp-ios/App/API/TodoAPI.swift`
- `@backend/app/handlers/todos.go` and `@backend/models/` — reference backend shape

If the user did not @-mention a view, ask them to @-mention the SwiftUI view file (and ViewModel if separate) before continuing.

---

## Phase 1 — Discover (mandatory · no code changes)

Analyze the target view(s) and infer what backend support is needed.

### 1. Inventory the UI

From the SwiftUI view (and ViewModel if present), list:

- **Screen name** and file path(s)
- **User-visible entities** (e.g. “habit”, “note”, “project”) and fields shown in the UI
- **Actions** implied by buttons, forms, lists, swipe actions, `.task`, sheets (create, list, update, delete, toggle, search, etc.)
- **State already in the view** (`@State`, `@StateObject`, hardcoded sample data) vs wired to a ViewModel
- **Gaps**: UI-only mock data, TODOs, empty `Task { }`, or ViewModel methods that do not call the API yet

### 2. Propose the API contract

Draft a minimal REST design:

| Method | Path | Auth (JWT?) | Request body | Response |
|---|---|---|---|---|
| … | … | yes (default) / public | … | … |

Rules:

- Protected routes use the same JWT authorizer pattern as `/todos` (see `@infra/lib/mvp-backend-stack.ts`).
- JSON field names must match between Go `json` tags and Swift `Codable` (camelCase as in existing models).
- Prefer **one DynamoDB table per resource**; say explicitly if a new table is required.

### 3. Propose file plan

List files you will **create or modify** (no edits yet):

**Backend:** `backend/models/…`, `backend/handlers/…`, `backend/main.go`  
**Infra (if new table or route):** `infra/lib/mvp-backend-stack.ts`  
**iOS:** feature folder under `Features/…`, `APIService.swift`, ViewModel, View tweaks, navigation in `AppTabView` if needed

### 4. Confirmation questions

Ask the user to confirm using a **numbered checklist**. Use the AskQuestion tool when available; otherwise plain text is fine.

Include only what you cannot infer confidently:

1. **Resource name** (plural REST segment, e.g. `notes`, `habits`)
2. **Routes** — which of list / create / update / delete / patch apply?
3. **Auth** — JWT-protected (default) or public?
4. **Persistence** — new DynamoDB table vs reuse an existing table (rare)
5. **Navigation** — new tab, push link from Dashboard, or leave as-is?
6. **Deploy** — should you remind them to run `./mvp deploy` after backend/infra changes?

End Phase 1 with this exact stop line:

> **Waiting for your confirmation.** Reply with answers (or “approved as proposed”) and I will implement Phase 2. I will not edit files until you confirm.

**STOP. Do not create, modify, or delete any files in Phase 1.**

---

## Phase 2 — Implement (only after explicit user approval)

Proceed only when the user has confirmed the plan (answered the checklist or said “go ahead” / “approved”).

### Implementation rules

1. Follow `@cursor-rules/add-feature.md` in order: model → handler → route → CDK (if needed) → iOS model → APIService → ViewModel → View → navigation.
2. Match existing naming and patterns from Todos (`SampleCRUD`) — do not invent a new architecture.
3. Keep business logic out of SwiftUI views; no `URLSession` in views.
4. Do **not** run `amplify add auth` or `amplify push`.
5. Do **not** hardcode API URLs outside `Constants.swift`.

### View / ViewModel wiring

- Replace mock/local-only data with ViewModel calls to `APIService.shared`.
- Use `@MainActor` on ViewModels, `async` actions, `@Published` state, loading/error flags like Todos.
- Preserve existing UI layout and styling unless the user asked to change it.

### When done

Provide a short summary:

- Files changed
- New API routes
- Whether `./mvp deploy` is required
- How to test in the app (sign in → screen → CRUD)

If backend or infra changed, tell the user to run:

```bash
./mvp deploy
./mvp doctor
```

Then run the iOS app and exercise the screen.
