# Contributing to MVP Stack Core

Thanks for helping improve the open-source core.

## How changes land on `main`

**`main` is protected** — no direct pushes from contributors. All changes go through **pull requests**.

1. **Fork** [github.com/iosmvp/iosmvp-core](https://github.com/iosmvp/iosmvp-core)
2. **Clone your fork** and create a branch (`git checkout -b fix/deploy-docs`)
3. Make changes, commit, push to **your fork**
4. Open a **Pull Request** into `iosmvp/iosmvp-core` → `main`
5. A maintainer reviews and merges

Do not request write access to push directly to `main` — PRs from forks are the intended workflow.

## Code of conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md). Report issues to hello@iosmvp.com.

## Scope

This repo is **MIT** (`LICENSE`). Proprietary Pro commands and docs live in a separate paid overlay — do not commit Pro files here.

**In scope:** iOS app, Go backend, CDK infra, `./mvp` CLI, lite Cursor commands/rules, docs.

**Out of scope:** Pro slash commands (`/wire-backend-to-view`, etc.), storefront, paid docs.

## Before you open a PR

- Keep the diff focused — one logical change per PR when possible
- Run `./mvp doctor` after infra or deploy script changes
- Update `START_HERE.md` if onboarding steps change
- Describe **what** and **why** in the PR body

## Development (monorepo maintainers only)

If you work in the private `MVP/` monorepo, see the [Maintainer guide](../docs/MAINTAINER.md) at the monorepo root (`docs/MAINTAINER.md`, **not** `core/docs/`).

Quick habit:

```bash
cd core
./mvp setup
# Commit in core/, open PR to iosmvp-core main — never push directly once branch protection is on
```

Maintainers: merge via GitHub PR UI even for your own work, so `main` stays consistent with branch protection.

