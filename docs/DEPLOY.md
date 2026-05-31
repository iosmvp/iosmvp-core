# Deployment Guide

## One-command deploy

```bash
./mvp deploy
./mvp doctor   # optional: verify config + /health
```

## Auth: email/password only (default)

Deploy provisions Cognito for **email + password** sign-up. No `.env` file is required.

**Apple / Google sign-in is Pro-only.** Do not add Apple keys to `.env` expecting them to work on open-source core — see `docs/SUPPORT.md`.

## What gets deployed

CDK stack: `MvpBackendStack`

- Go Lambda (`backend/`) on `provided.al2023` (ARM64)
- HTTP API Gateway with CORS enabled
- Routes proxied to Lambda (`/{proxy+}`)
- Cognito User Pool + App Client
- DynamoDB tables (Users + Todos)

## Outputs

After deploy, CDK writes:

- `.mvp/outputs.json`

Also used to auto-configure:

- `ios/mvp-ios/Framework/Networking/Constants.swift` (API base URL)
- `ios/mvp-ios/amplifyconfiguration.json` + `ios/mvp-ios/awsconfiguration.json` (BASE-SAMPLE style Amplify JSON)

Example:

```json
{
  "MvpBackendStack": {
    "ApiBaseUrl": "https://abc123.execute-api.us-east-1.amazonaws.com"
  }
}
```

The deploy script uses this to update iOS automatically.

## Re-deploy after backend changes

```bash
./mvp deploy
```

No manual URL copy needed unless you deleted `.mvp/outputs.json`.

## Destroy stack

```bash
cd infra
cdk destroy MvpBackendStack
```

## Destroy bootstrap (optional)

CDK creates a separate bootstrap stack named `CDKToolkit` (roles + bucket). This is **not** removed when you destroy `MvpBackendStack`.

Important: `CDKToolkit` is **not defined by this template's CDK app**, so `cdk destroy CDKToolkit` may show a blank prompt or do nothing when run from this repo.

If you want to remove *everything* in that account/region, delete `CDKToolkit` via CloudFormation (recommended) or AWS CLI:

```bash
# Option A: CloudFormation console → Stacks → CDKToolkit → Delete

# Option B: CLI
aws cloudformation delete-stack --stack-name CDKToolkit --region us-east-1
aws cloudformation wait stack-delete-complete --stack-name CDKToolkit --region us-east-1
```

If deletion fails because the bootstrap assets bucket isn't empty, empty it first (bucket name usually starts with `cdk-hnb659fds-assets-...`).

## Region/account

Uses your default CDK env (`CDK_DEFAULT_ACCOUNT`, `CDK_DEFAULT_REGION`) from AWS profile.

To force region:

```bash
export CDK_DEFAULT_REGION=us-east-1
./mvp deploy
```
