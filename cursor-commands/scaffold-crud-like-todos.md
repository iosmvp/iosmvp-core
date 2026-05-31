---
description: Clone the Todos CRUD pattern for a new resource name
---

# Scaffold CRUD like Todos

Clone the **reference CRUD pattern** (`SampleCRUD` + `handlers/todos.go`) for a new resource with a new name.

Faster than `/add-feature` when the user wants the same shape: list, create, toggle/patch, edit, delete.

## Read first

- `@ios/mvp-ios/App/Features/Examples/SampleCRUD/`
- `@backend/app/handlers/todos.go`, `@backend/app/models/todo.go`
- `@infra/lib/mvp-backend-stack.ts` (Todos table + routes)
- `@cursor-rules/add-feature.md`

---

## Phase 1 — Plan (no code)

Confirm:

1. **Resource name** (singular/plural): e.g. `habit` / `habits`
2. **Fields** beyond `title`/`done` (defaults: `id`, `title`, `done`, `createdAt` or equivalent)
3. **Tab label** and icon
4. **DynamoDB keys:** default `userId` + `{resource}Id` sort key like Todos

Output: rename map (files, types, env vars, table name, paths).

**STOP** until approved.

---

## Phase 2 — Clone (after approval)

Duplicate and rename systematically:

**Backend:** model, handler, `main.go` routes, CDK table + routes + env  
**iOS:** feature folder, models, ViewModel, View, `APIService` methods, `AppTabView` tab

Preserve: JWT auth, optimistic toggle pattern, offline banner, error handling.

Remind:

```bash
./mvp deploy
```

Then simulator CRUD test.
