# Cursor commands (open source)

Lite **`/` commands** for this starter. Install:

```bash
./mvp install-cursor
```

Type `/` in **Agent** chat.

---

## Included in open source (5 commands)

| Command | Use when |
|---|---|
| `/fix-first-run` | Setup, deploy, Xcode, or simulator issues |
| `/fix-auth-cognito` | Login/register fails or 401 on protected routes |
| `/xcode-first-open` | Signing, SPM, bundle ID, first Run |
| `/post-deploy-checklist` | After `./mvp deploy` — doctor, health, CRUD smoke test |
| `/explain-request-flow` | Trace View → API Gateway → Lambda → DynamoDB |

---

## Pro commands ([MVP Stack Pro](https://mvpstack.dev/#pricing))

| Command | Use when |
|---|---|
| `/wire-backend-to-view` | SwiftUI screen → full stack (Go + CDK + iOS) |
| `/add-feature` | New domain end-to-end |
| `/scaffold-crud-like-todos` | Clone Todos CRUD for a new resource |
| `/connect-view-to-api` | Wire iOS when backend exists |
| `/sync-api-models` | Fix Go ↔ Swift JSON drift |
| `/add-backend-route` | Handler + CDK route only |
| `/add-ios-screen` | New SwiftUI feature scaffold |
| `/destroy-aws-stack` | Guided teardown |
| `/record-demo` | Landing video script |
| `/architecture-map` | Live system diagram (iOS ↔ AWS) |

Pro zip merges these into `cursor-commands/` automatically.

---

## Typical journey

```text
./mvp setup     →  /fix-first-run or /xcode-first-open
./mvp deploy    →  /post-deploy-checklist
New feature     →  Pro: /wire-backend-to-view  ·  OSS: copy SampleCRUD/
401             →  /fix-auth-cognito
```

Reference: `ios/mvp-ios/App/Features/Examples/SampleCRUD/`.
