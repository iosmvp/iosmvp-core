# Public roadmap — MVP Stack Core

Open-core priorities for the **MIT** repository. Pro features (native Apple/Google auth, advanced Cursor workflows) ship in [MVP Stack Pro](https://iosmvp.com/#pricing).

## Shipped (Core)

- [x] SwiftUI MVVM reference app (Auth, Dashboard, Profile, Todos CRUD)
- [x] Go Lambda + DynamoDB handlers
- [x] AWS CDK stack (API Gateway JWT, Cognito email/password, tables)
- [x] `./mvp` CLI (setup, deploy, doctor, destroy)
- [x] Lite Cursor rules + 5 slash commands
- [x] CDK-owned Cognito + Amplify client-only iOS config

## Next (Core — community welcome)

- [x] GitHub Actions CI on every PR (Go build, CDK synth)
- [ ] Issue labels + good-first-issue triage
- [ ] README demo GIF / terminal recording
- [ ] `CHANGELOG.md` + semver GitHub releases
- [ ] Framework vs app layer docs (safe customer upgrades)

## Pro only (not in this repo)

- Native Sign in with Apple & Google (Cognito custom auth)
- Pro Cursor commands (`/wire-backend-to-view`, …)
- Architecture map generator
- Pro Continuity updates via private repo access

See [iosmvp.com/sign-in-with-apple-cognito](https://iosmvp.com/sign-in-with-apple-cognito) for the Pro auth story.

## How to influence the roadmap

1. Open a [Feature request](https://github.com/iosmvp/iosmvp-core/issues/new?template=feature_request.yml) — **Core scope only**
2. Comment on existing issues
3. Submit a PR (see [CONTRIBUTING.md](CONTRIBUTING.md))

Pro feature requests → [iosmvp.com](https://iosmvp.com/#pricing) or hello@iosmvp.com
