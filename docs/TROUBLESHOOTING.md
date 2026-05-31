# Troubleshooting

Run this first:

```bash
./mvp doctor
```

## Auth / login fails immediately

1. Open `ios/mvp-ios.xcodeproj` and wait for **Swift Package** resolution (Amplify).
2. Confirm `amplifyconfiguration.json` has no `REPLACE_ME_*` strings (`./mvp deploy`).
3. Do **not** run `amplify add auth` / `amplify push` (see `docs/AMPLIFY.md`).
4. In Cursor: `/fix-auth-cognito`

## I expected Sign in with Apple

The default template is **email/password only**. Apple/Google login is Pro-only. See `docs/SUPPORT.md` — do not add Apple keys to `.env` expecting them to work on the open-source core.

## `/me` or Dashboard shows decode error

Re-run `./mvp deploy` and **Refresh** on Home. If you changed backend `User` JSON, update `ios/mvp-ios/Features/Profile/User.swift` to match.

## `./mvp deploy` fails on AWS credentials

Run:

```bash
aws sts get-caller-identity
```

If this fails, run `aws configure` or refresh SSO credentials.

## AWS CLI hangs or crashes (macOS / Homebrew)

If `aws --version` or `aws configure list` hangs/crashes, your AWS CLI install is broken (not your AWS account).

Recommended fix on macOS:

1. Install **AWS CLI v2** using the official AWS installer (bundled; avoids Homebrew Python issues):

`https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html`
2. Ensure `aws --version` works instantly.

Workaround checks:

```bash
type aws
which aws
aws --version
```

## `./mvp setup` hangs on “Installing infra dependencies”

- Use **Node.js 20 or 22** (`node -v`). On older Node or some Homebrew setups, `npm install` can stall — try `nvm use 22` then `./mvp setup` again.
- First run downloads CDK deps; wait 1–2 minutes before Ctrl+C.

## Deploy shows lots of Go / UPX output

Older zips printed `go env` during bundling (looked like macOS build — harmless). Newer builds are quiet; you should only see CDK progress and `✅ MvpBackendStack`. First deploy ~60–90s is normal.

## `cdk destroy` says “--app is required”

You must run destroy from **`infra/` inside the template root**, not from `ios/`:

```bash
./mvp destroy
# or: cd infra && cdk destroy MvpBackendStack
```

## Only 3 Cursor commands after setup

You have an **old zip**. Re-download from the site, or run `./mvp install-cursor` — you should see **14** commands (e.g. `/fix-first-run`, `/fix-auth-cognito`).

## Health check fails after deploy

1. Confirm URL in `ios/mvp-ios/Framework/Networking/Constants.swift`
2. Test manually:

```bash
curl "$(node -p "JSON.parse(require('fs').readFileSync('.mvp/outputs.json','utf8')).MvpBackendStack.ApiBaseUrl.replace(/\\/$/,'')")/health"
```

3. Check CloudWatch logs for the Lambda function in AWS Console

## iOS shows "Backend URL is not configured"

Run:

```bash
./mvp configure-ios
```

Or redeploy:

```bash
./mvp deploy
```

## CDK bootstrap errors

Run once per account/region:

```bash
cd infra && cdk bootstrap
```

## Go bundling errors during CDK deploy

Ensure Go is installed and available in PATH:

```bash
go version
```

CDK bundles Go inside Docker during deploy. Use Go 1.24+ for this template.

## CORS issues

The stack enables CORS on API Gateway. If you add custom auth middleware, keep JSON responses and CORS headers in backend helpers.
