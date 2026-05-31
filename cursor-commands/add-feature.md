---
description: Add a new domain end-to-end (plan → confirm → build)
---

# Add a new feature (full stack)

Add a **new domain** to the MVP starter (backend + infra + iOS), even if there is no SwiftUI screen yet.

## Required reading

- `@cursor-rules/add-feature.md`
- `@cursor-rules/general.md`
- `@ios/mvp-ios/App/Features/Examples/SampleCRUD/` — copy this CRUD pattern
- `@backend/app/handlers/todos.go`

---

## Phase 1 — Plan (mandatory · no code)

Ask the user to confirm (AskQuestion tool if available):

1. **Feature name** (e.g. Notes, Habits)
2. **REST resource** (plural path segment, e.g. `notes`)
3. **Operations** — which routes: `GET` list, `POST` create, `PATCH` update, `DELETE`, etc.
4. **Fields** — name, type, required/optional (match what they want on iOS)
5. **Auth** — JWT protected (default) or public?
6. **New DynamoDB table?** — yes/no (default: yes for a new resource)
7. **iOS placement** — `Features/<Name>/`, tab vs nested navigation

Produce:

- Proposed API table (method, path, body, response)
- File list to create/edit
- One-line description of the iOS screen behavior

**STOP.** Wait for explicit approval before Phase 2.

---

## Phase 2 — Build (after approval)

Implement following `@cursor-rules/add-feature.md`:

1. `backend/models/<resource>.go`
2. `backend/handlers/<resource>.go`
3. Routes in `backend/main.go`
4. CDK table + routes in `infra/lib/mvp-backend-stack.ts` if needed
5. iOS models, `APIService` methods, ViewModel, View
6. Wire navigation in `Core/Navigation/AppTabView.swift` if appropriate

Remind the user when deploy is needed:

```bash
./mvp deploy
```

Test: sign in → use the new screen → verify persistence.
