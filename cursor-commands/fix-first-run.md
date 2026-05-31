---
description: Fix setup, deploy, Xcode, or simulator first-run issues
---

# Fix first run (setup / deploy / simulator)

Buyer is stuck before the app works end-to-end. **Diagnose first, fix second.**

## Read first

- `@START_HERE.md`
- `@docs/TROUBLESHOOTING.md`
- `@docs/SETUP.md`
- `@scripts/doctor.sh` (what it checks)

Ask what step failed: setup · deploy · Xcode · register · Home refresh · Todos.

---

## Phase 1 — Triage (no edits yet)

Run through this checklist and report ✓ / ✗ with evidence:

### Tools
- `node`, `npm`, `aws`, `cdk`, `go` on PATH (`go version` ≥ 1.24)
- Optional: `upx` (warn only)

### AWS
- `aws sts get-caller-identity` succeeds
- If AWS CLI hangs on macOS → point to official AWS CLI v2 installer (`docs/TROUBLESHOOTING.md`)

### Deploy outputs
- `.mvp/outputs.json` exists
- `curl` to `/health` from outputs URL succeeds
- `ios/mvp-ios/Framework/Networking/Constants.swift` has no `REPLACE_ME_AFTER_DEPLOY`
- `amplifyconfiguration.json` / `awsconfiguration.json` have no `REPLACE_ME_*`

### Xcode
- Opened `ios/mvp-ios.xcodeproj` (not a subfolder)
- Signing **Team** set; bundle ID changed from `com.yourcompany.mvpstarter`
- Amplify Swift package resolved (File → Packages)

### App flow
- Register → email verification → lands in tabs
- Home **Refresh** → `Connected: ok`
- Todos → create item

Suggest running (tell user to run in terminal; you may run if they want):

```bash
./mvp doctor
```

End with **root cause in one sentence** and **minimal fix steps** (numbered).

**STOP.** Ask: *"Want me to apply config/code fixes, or will you run the terminal steps?"*

---

## Phase 2 — Fix (after user confirms)

Only change files when necessary:

- Placeholders → remind `./mvp deploy` or `./mvp configure-ios` (prefer re-run over hand-editing JSON)
- Wrong API URL → `./mvp configure-ios`
- Code bugs → minimal fix; do not refactor unrelated files

After fixes, list what to re-test in the simulator.
