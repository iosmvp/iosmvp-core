---
description: Fix login, register, or 401 on /me and /todos
---

# Fix auth & Cognito

Login, register, verification, or **401 on protected routes** (`/me`, `/todos`).

## Read first

- `@cursor-rules/cognito-amplify.md`
- `@docs/AMPLIFY.md`
- `@docs/TROUBLESHOOTING.md` (Auth section)
- `@ios/mvp-ios/Framework/Auth/AuthService.swift`
- `@ios/mvp-ios/amplifyconfiguration.json`

---

## Phase 1 — Diagnose (no edits)

1. **Forbidden check:** Did they run `amplify add auth` or `amplify push`? If yes → explain second User Pool problem; recovery = redeploy CDK stack + `./mvp configure-ios`, do not use Amplify CLI for auth.

2. **Config scan:** Search for `REPLACE_ME` in:
   - `amplifyconfiguration.json`
   - `awsconfiguration.json`
   - `Constants.swift`

3. **Compare IDs** (if `.mvp/outputs.json` exists):
   - `CognitoUserPoolId` / `CognitoUserPoolClientId` in outputs vs Amplify JSON

4. **Symptom mapping:**
   - Fails at login/register → config or SPM
   - Login works, API 401 → pool/client mismatch with API Gateway JWT authorizer
   - `/me` decode error → model mismatch (suggest `/sync-api-models`)

5. **Xcode:** Amplify packages resolved? Clean build folder?

Propose the **smallest recovery path** (usually `./mvp deploy` then `./mvp configure-ios`).

**STOP.** Wait for user confirmation before editing files.

---

## Phase 2 — Fix (after approval)

- Re-apply iOS config from outputs (or instruct `./mvp configure-ios`)
- Fix only obvious JSON typos if deploy already succeeded
- Never add `amplify push` or second Cognito stack
- Do not implement Apple/Google Sign-In in open-source core — Pro feature only (`docs/SUPPORT.md`)

Verify: register or sign in → Home Refresh → Todos list loads.
