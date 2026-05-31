# Cursor Rules — General

## Goal

Keep this starter stable while using AI to move fast.

## Do

- Keep folder boundaries: `ios/`, `backend/`, `infra/`, `scripts/`
- Make small, focused changes
- Update docs when changing deploy/setup flow
- Preserve `./mvp deploy` auto-configuration behavior

## Don't

- Move business logic into `infra/` or iOS views
- Hardcode AWS account IDs, secrets, or production URLs in source
- Break the standard project layout without updating docs

## Workflow

1. New feature → follow `add-feature.md` checklist
2. Backend change → `./mvp deploy`
3. iOS API change → update `APIService.swift` + ViewModel + View
4. Infra change → `./mvp deploy` and verify outputs still include `ApiBaseUrl`

Install rules in Cursor: `./mvp install-cursor` (or `./mvp install-cursor-rules`)

Auth pitfalls: see `cognito-amplify.md`. Stuck on first run: use `/fix-first-run` in Agent chat.
