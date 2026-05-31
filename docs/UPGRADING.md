# Upgrading MVP Stack Core

How to pull updates without breaking your app customizations.

## Framework vs App (enforced layout)

```text
Framework/ (MVP Stack-owned — safe to replace on upgrade)
├── backend/framework/          handlers, helpers, models, variables
├── backend/main.go
├── backend/app/routes.go       router entry (extend via new app files)
├── ios/mvp-ios/Framework/      networking, auth, storage, design system
├── infra/lib/framework/        Cognito, API Gateway, Lambda, users table
├── infra/lib/mvp-backend-stack.ts
└── scripts/ + mvp CLI

App/ (customer-owned — customize freely)
├── backend/app/handlers/       feature handlers (todos, your routes)
├── backend/app/models/
├── ios/mvp-ios/App/            screens, navigation, feature APIs
└── infra/lib/app/              app tables and routes (e.g. todos)
```

**Rule:** Add screens under `App/Features/`, add API clients under `App/API/`, and register new backend routes in `backend/app/routes.go` (or a new `routes_*.go` file). Avoid editing `Framework/` files unless you accept merge work on upgrades.

## Upgrade process

1. **Back up** your project (git commit or zip).
2. Check [GitHub Releases](https://github.com/iosmvp/iosmvp-core/releases) or re-download Core.
3. Run `./scripts/upgrade-dry-run.sh v1.0.0 v1.1.0` to list framework files that changed.
4. Merge framework paths only — do not blindly overwrite `App/`.
5. Re-run `./mvp deploy` if CDK or Cognito config changed.
6. Run `./mvp configure-ios` and clean-build in Xcode.

## Pro customers

Pro Continuity subscribers pull updates from the **private Pro repo** or new Pro zip releases. Same rules: merge framework layer, keep your `App/` work.

See [iosmvp.com/#pro-continuity](https://iosmvp.com/#pro-continuity).

## Breaking changes

Major version bumps (e.g. v1 → v2) include migration notes in release notes. Watch `CHANGELOG.md` when we start tagging releases.
