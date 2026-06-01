# iOS Minimum Viable Product (MVP) Starter — SwiftUI + Go Lambda + AWS CDK

Production-style **SwiftUI + Go Lambda + AWS CDK** starter kit for indie hackers and agencies building an iOS **Minimum Viable Product (MVP)**.

Note: “MVP” here means **Minimum Viable Product**, not the Model‑View‑Presenter pattern.

**→ Open [`START_HERE.md`](START_HERE.md) first.**

[![CI](https://github.com/iosmvp/iosmvp-core/actions/workflows/ci.yml/badge.svg)](https://github.com/iosmvp/iosmvp-core/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-emerald.svg)](LICENSE)

| | Core (this repo) | [MVP Stack Pro](https://iosmvp.com/#pricing) |
|---|---|---|
| iOS + Go + CDK + `./mvp deploy` | ✅ | ✅ |
| Email/password Cognito auth | ✅ | ✅ |
| Native Sign in with Apple & Google | — | ✅ |
| Lite Cursor rules + 5 slash commands | ✅ | ✅ |
| Pro AI workflows (`/wire-backend-to-view`, …) | — | ✅ |
| License | **MIT** | Proprietary |

**Website:** [iosmvp.com](https://iosmvp.com) · **Native Apple auth deep-dive:** [iosmvp.com/sign-in-with-apple-cognito](https://iosmvp.com/sign-in-with-apple-cognito)

---

## Why this exists

Every new SwiftUI + AWS MVP used to mean the same two weeks: Cognito vs Amplify confusion, API Gateway JWT tuning, Go handler boilerplate, and iOS config files that drift from CDK outputs. This repo compresses that into `./mvp deploy`.

Not a UI kit — **production plumbing** plus reference screens that prove auth, API, and CRUD work on your account.

---

## Quick start

```bash
./mvp setup
./mvp deploy
open ios/mvp-ios.xcodeproj
```

In Xcode: set **Team** → Run → Register → Todos CRUD.

```bash
./mvp doctor
```

---

## Architecture

```text
SwiftUI (MVVM)  →  API Gateway (JWT)  →  Go Lambda  →  DynamoDB
       ↓
Amplify client-only ──→ Cognito User Pool (CDK-owned)
```

- **CDK** creates Cognito, API, Lambda, tables
- **iOS** uses Amplify Swift SDK as client only — never `amplify push` auth
- **JWT authorizer** on `/me` and `/todos`

Details: [`docs/STRUCTURE.md`](docs/STRUCTURE.md) · [`docs/AMPLIFY.md`](docs/AMPLIFY.md)

---

## What's included (open source)

- **iOS** — MVVM reference screens (Splash, Auth, Dashboard, Profile, Todos CRUD)
- **Backend** — Go Lambda (`handlers/`, `models/`, DynamoDB)
- **Infra** — CDK: API Gateway + JWT, Cognito, DynamoDB
- **CLI** — `./mvp` (setup, deploy, doctor, destroy)
- **Cursor (lite)** — rules + `/fix-first-run`, `/fix-auth-cognito`, `/post-deploy-checklist`, …
- **Docs** — setup, deploy, architecture, troubleshooting

---

## Project layout

```text
├── START_HERE.md
├── mvp
├── ios/
├── backend/
├── infra/
├── scripts/
├── docs/
├── cursor-rules/
└── cursor-commands/
```

---

## Commands

| Command | Purpose |
|---|---|
| `./mvp setup` | Prerequisites + deps + install Cursor (lite) |
| `./mvp deploy` | Deploy stack + configure iOS |
| `./mvp doctor` | Validate tools and deploy outputs |
| `./mvp install-cursor` | Lite rules + commands |

---

## Upgrade to Pro

Need **native Sign in with Apple & Google** (no Cognito Hosted UI), Pro Cursor commands, and premium guides?

→ **[iosmvp.com — Get Pro ($199 one-time)](https://iosmvp.com/#pricing)**

Optional **Pro Continuity** ($149/year): updates, private repo access, email support.

---

## Contributing

PRs welcome on **`main` via fork**. See [CONTRIBUTING.md](CONTRIBUTING.md), [ROADMAP.md](ROADMAP.md), [SECURITY.md](SECURITY.md).

---

## Upgrading

Pulling a new Core release? See [`docs/UPGRADING.md`](docs/UPGRADING.md) — customize `Features/`, merge framework layer carefully.

---

## License

**MIT** — see [`LICENSE`](LICENSE). Pro overlay is sold separately at [iosmvp.com](https://iosmvp.com) and is not MIT.
