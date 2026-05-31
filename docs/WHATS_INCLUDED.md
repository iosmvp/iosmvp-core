# What's included

This product is an **architecture accelerator**, not a consumer app template.

## You are buying

1. **Time** — skip 1–2 weeks of AWS + iOS wiring
2. **Structure** — MVVM iOS + layered Go Lambda (proven on client projects)
3. **Deploy path** — one command to a working stack
4. **Proof screens** — enough UI to validate auth + API + CRUD
5. **Cursor rules + slash commands** — AI stays on-structure; `/fix-first-run`, `/post-deploy-checklist`, etc.
6. **Demo script** — `docs/DEMO_VIDEO_SCRIPT.md` for marketing recordings

## Reference production screens (iOS)

| Screen | Folder | Demonstrates |
|---|---|---|
| Splash | `Features/Splash/` | Professional first launch |
| Auth | `Features/Auth/` | Cognito email register/login/verify |
| Dashboard | `Features/Dashboard/` | Live `/health` + `/me` |
| Profile | `Features/Profile/` | Session + logout |
| Todos | `App/Features/Examples/SampleCRUD/` | Protected CRUD pattern to copy |

## Backend (Go Lambda)

| Endpoint | Auth | Purpose |
|---|---|---|
| `GET /health` | Public | Deploy smoke test |
| `GET /me` | JWT | User profile sync |
| `GET /todos` | JWT | List user's todos |
| `POST /todos` | JWT | Create todo |
| `PUT/PATCH/DELETE /todos/{id}` | JWT | Update, toggle, delete |

## Infrastructure (CDK)

- HTTP API Gateway + CORS
- Go Lambda (ARM64)
- Cognito User Pool + app client (email/password; no social login in default template)
- DynamoDB: Users + Todos
- JWT authorizer on protected routes

## What is intentionally not included

- **Sign in with Apple & Google** — Pro only (see `docs/SUPPORT.md`)
- **Live architecture map** — Pro only (`PRO_START_HERE.md`, `./mvp architecture-map`)
- Chat, feeds, ecommerce UI kits
- 20+ screens or heavy design systems
- Payment/billing in the template
- Multi-environment CI/CD (add when you need it)

## How to extend (the real workflow)

1. Add handler + model in `backend/`
2. `./mvp deploy`
3. Add `APIService` method + ViewModel + View in `ios/`
4. Use Cursor: `./mvp install-cursor` then `/wire-backend-to-view` or `/add-feature`

See `ios/mvp-ios/ARCHITECTURE.md` and `backend/ARCHITECTURE.md`.
