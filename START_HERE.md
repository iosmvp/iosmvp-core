# Start here (open source core)

**Built for:** solo devs shipping **SwiftUI + AWS serverless** with **Cursor**. Auth + API + CRUD working before product UI.

**Goal:** live backend + working app in about **30–45 minutes** (first time).

### Cursor cheat sheet (open source — type `/` in Agent)

| Stuck or goal | Command |
|---|---|
| Setup / deploy / simulator | `/fix-first-run` |
| Login or 401 | `/fix-auth-cognito` |
| First Xcode open | `/xcode-first-open` |
| After `./mvp deploy` | `/post-deploy-checklist` |
| Learn the stack | `/explain-request-flow` |

**Pro** adds `/wire-backend-to-view`, `/add-feature`, `/scaffold-crud-like-todos`, and more — [mvpstack.dev](https://mvpstack.dev/#pricing).

---

## What you get (open source)

| Included | What it proves |
|---|---|
| **Reference screens** | Auth, Dashboard, Profile, Todos CRUD |
| **MVVM iOS** | `Framework/` + `App/` — copy for new screens |
| **Go Lambda** | Handlers, models, DynamoDB |
| **One-command deploy** | `./mvp deploy` → API Gateway, Lambda, Cognito, DynamoDB |
| **Auto iOS config** | API URL + Cognito JSON from CDK outputs |
| **Lite Cursor workflows** | 5 slash commands + architecture rules |
| **Docs** | Setup, deploy, Amplify, troubleshooting |

Not a UI kit — **infrastructure + architecture** you extend.

---

## Quick start (3 steps)

### 1. Prerequisites (one-time)

- Mac with **Xcode**
- **Node.js 18+**, **Go 1.24+**, **AWS CLI**
- **UPX** (recommended): `brew install upx`
- AWS account with deploy permissions

```bash
npm i -g aws-cdk
aws configure
aws sts get-caller-identity   # must succeed
```

AWS CLI install guide: https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html

### 2. Setup + deploy

```bash
./mvp setup
./mvp deploy
# If iOS config wasn't updated:
./mvp configure-ios
```

After deploy:

- `ios/mvp-ios/Framework/Networking/Constants.swift`
- `ios/mvp-ios/amplifyconfiguration.json`
- `ios/mvp-ios/awsconfiguration.json`

```bash
curl "$(node -p "JSON.parse(require('fs').readFileSync('.mvp/outputs.json','utf8')).MvpBackendStack.ApiBaseUrl.replace(/\\/$/,'')")/health"
```

Email/password Cognito only. Sign in with Apple / Google is a Pro feature — see `docs/SUPPORT.md`.

### 3. Run the iOS app

```bash
open ios/mvp-ios.xcodeproj
```

1. Set **Team** (Signing).
2. Change **Bundle Identifier** from `com.yourcompany.mvpstarter`.
3. **Run** on simulator → **Register** → **Home** → **Refresh** → **Todos**.

---

## Verify

```bash
./mvp doctor
```

---

## Add a feature (manual pattern)

```text
Backend handler + model  →  CDK route  →  ./mvp deploy  →  iOS APIService + ViewModel + View
```

Copy `backend/app/handlers/todos.go` and `ios/mvp-ios/App/Features/Examples/SampleCRUD/`.

See `ios/mvp-ios/ARCHITECTURE.md` and `backend/ARCHITECTURE.md`.

**Pro:** use `/wire-backend-to-view` or `/add-feature` for guided AI workflows.

---

## Destroy AWS stack

```bash
./mvp destroy
```

---

## Cognito + Amplify

| Do | Don't |
|---|---|
| `./mvp deploy` | `amplify add auth` / `amplify push` |

See `docs/AMPLIFY.md`.

---

## Docs map

| File | When |
|---|---|
| `docs/SETUP.md` | Detailed install |
| `docs/DEPLOY.md` | Re-deploy, destroy |
| `docs/AMPLIFY.md` | Auth model |
| `docs/STRUCTURE.md` | Layout + request flow |
| `docs/TROUBLESHOOTING.md` | When stuck |
| `cursor-commands/README.md` | Slash commands |

---

## Cursor

```bash
./mvp install-cursor
```

Open **this folder** in Cursor → **Agent** → `/` → pick a command → **Enter**.

Menu empty? `docs/CURSOR_COMMANDS.md`.

---

## Commands

```bash
./mvp setup
./mvp deploy
./mvp doctor
./mvp configure-ios
./mvp install-cursor
./mvp help
```

---

## Stuck?

1. `./mvp doctor`
2. `docs/TROUBLESHOOTING.md`
3. `/fix-first-run` or `/fix-auth-cognito` in Cursor
