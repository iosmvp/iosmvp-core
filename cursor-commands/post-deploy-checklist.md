---
description: Verify deploy, doctor, /health, and simulator CRUD
---

# Post-deploy checklist

User changed **backend** or **infra** and needs confidence everything still works.

## Read first

- `@docs/DEPLOY.md`
- `@scripts/doctor.sh`
- `@START_HERE.md` (verify section)

---

## Phase 1 — Automated checks

Guide the user (run commands in terminal when possible):

```bash
./mvp deploy          # if they haven't yet
./mvp doctor
./mvp configure-ios   # if doctor shows REPLACE_ME
```

Health check:

```bash
curl "$(node -p "JSON.parse(require('fs').readFileSync('.mvp/outputs.json','utf8')).MvpBackendStack.ApiBaseUrl.replace(/\\/$/,'')")/health"
```

Verify files updated:

- `Constants.swift` — real API URL
- `amplifyconfiguration.json` / `awsconfiguration.json` — no placeholders

Report pass/fail for each.

---

## Phase 2 — Simulator smoke test

Checklist for the user (or note what to test):

1. Clean build in Xcode (⌘⇧K then Run)
2. **Register** new account OR sign in
3. **Home** → Refresh → `Connected: ok`
4. **Todos** → add → toggle → edit → delete
5. **Profile** → email visible → **Log out**

If anything fails, map to:

- Auth → `/fix-auth-cognito`
- Decode error → `/sync-api-models`
- General → `/fix-first-run`

No code changes unless a check failed and user wants fixes.
