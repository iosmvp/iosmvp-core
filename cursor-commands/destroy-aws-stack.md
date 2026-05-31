---
description: Guided AWS stack teardown (destructive — confirm first)
---

# Destroy AWS stack (teardown)

User wants to **remove AWS resources** this template created. Destructive — confirm carefully.

## Read first

- `@START_HERE.md` (Deleting AWS resources)
- `@docs/DEPLOY.md`

---

## Phase 1 — Confirm (no commands run yet)

Warn:

- Deletes API Gateway, Lambda, Cognito User Pool, DynamoDB tables (data loss)
- iOS app will stop working until they redeploy
- Optional `CDKToolkit` bootstrap stack is separate

Ask explicitly:

1. **Region** they deployed to (default from `CDK_DEFAULT_REGION` or `us-east-1`)
2. **Stack name** (default `MvpBackendStack`)
3. Delete bootstrap bucket too? (usually no unless leaving AWS entirely)

Prefer the built-in CLI (from template root):

```bash
./mvp destroy
```

Or manually:

```bash
cd infra
cdk destroy MvpBackendStack
```

Optional bootstrap cleanup (CloudFormation console or CLI) — only if they confirmed.

**STOP** until user types confirmation (e.g. "yes destroy").

---

## Phase 2 — After destroy

Remind them:

- iOS JSON may still have old pool IDs — fine for local UI-only; redeploy replaces
- To start fresh: `./mvp deploy`
- Do not commit `.mvp/outputs.json` with secrets (gitignored in packages)

Do not run destructive shell commands unless the user explicitly asks you to execute them.
