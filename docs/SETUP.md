# Setup Guide

**Start with [`START_HERE.md`](../START_HERE.md)** for the full buyer walkthrough.

## 1. Install tools

| Tool | Required | Install |
|---|---|---|
| Xcode | Yes | Mac App Store |
| Node.js 18+ | Yes | https://nodejs.org/ |
| Go 1.24+ | Yes | https://go.dev/dl/ |
| AWS CLI | Yes | Install **AWS CLI v2** from AWS docs (recommended). Homebrew installs can break due to Python/libexpat issues on new macOS versions. `https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html` |
| AWS CDK CLI | Yes | `npm i -g aws-cdk` |
| Amplify CLI | No | `npm i -g @aws-amplify/cli` (only if you want `amplify init`) |
| Docker | No | Not required (Lambda bundling uses local `go build`) |
| UPX | Recommended | `brew install upx` (keeps Lambda package smaller) |
| Python | No | Not required (scripts use Node.js) |

## 2. Configure AWS

```bash
aws configure
aws sts get-caller-identity
```

Your IAM user/role needs permission to create Lambda, API Gateway, Cognito, DynamoDB, IAM, and CloudFormation resources.

## 3. Run project setup

From the template root:

```bash
./mvp setup
```

## 4. Deploy backend + configure iOS

```bash
./mvp deploy
```

If deploy logs didn’t print “Updated iOS backend URL”, run:

```bash
./mvp configure-ios
```

This updates:

- `ios/mvp-ios/Framework/Networking/Constants.swift` (API URL)
- `ios/mvp-ios/amplifyconfiguration.json`
- `ios/mvp-ios/awsconfiguration.json`

Sign in with Apple / Google is **Pro only** (email/password in open-source core). See `docs/SUPPORT.md`.

## 5. Run the iOS app

```bash
open ios/mvp-ios.xcodeproj
```

In Xcode:

1. Select the **mvp-ios** target → **Signing & Capabilities** → choose your **Team**.
2. Wait for Swift packages to resolve (Amplify is pre-linked).
3. Run on a simulator.
4. **Register** with email/password.
5. **Home** tab → tap **Refresh** (should show `Connected: ok`).
6. **Todos** tab → add a task.

Validate setup:

```bash
./mvp doctor
```

## Amplify (optional folder only)

The Xcode project already includes **Amplify Swift** packages. You do **not** need the Amplify CLI for auth to work.

If you want an `amplify/` folder (BASE-SAMPLE style), from `ios/mvp-ios/`:

```bash
amplify init
```

**Do not** run `amplify add auth` or `amplify push` — CDK already created Cognito. See [`AMPLIFY.md`](AMPLIFY.md).

## Expected result

- `GET /health` returns `{ "message": "ok", ... }`
- Dashboard shows connected status after **Refresh**
- Todos list/create works when signed in
- Profile shows your email and **Log out** works

## More

- What's included: [`WHATS_INCLUDED.md`](WHATS_INCLUDED.md)
- Deploy / destroy: [`DEPLOY.md`](DEPLOY.md)
- Problems: [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md)
