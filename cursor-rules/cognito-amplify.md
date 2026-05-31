# Cognito + Amplify (do not break auth)

## Golden rule

**AWS CDK owns Cognito.** The iOS app uses **Amplify Swift SDK as a client only**.

| Do | Don't |
|---|---|
| `./mvp deploy` | `amplify add auth` |
| `./mvp configure-ios` after deploy | `amplify push` (creates a second User Pool) |
| Edit `amplifyconfiguration.json` only via deploy/configure-ios | Hand-edit pool IDs from the AWS Console |

## Config files (must stay in sync)

After deploy, these must match `.mvp/outputs.json`:

- `ios/mvp-ios/amplifyconfiguration.json`
- `ios/mvp-ios/awsconfiguration.json`
- `ios/mvp-ios/Framework/Networking/Constants.swift` (`apiBaseURL`)

If any contain `REPLACE_ME_*`, run `./mvp deploy` or `./mvp configure-ios`.

## Symptoms of a broken setup

- Login/register fails immediately
- 401 on `/me` or `/todos` after “successful” login
- iOS Cognito pool ≠ API Gateway JWT issuer

**Fix:** `./mvp deploy` → `./mvp configure-ios` → clean build in Xcode. Never run `amplify push`.

## Social login (Apple/Google)

Not enabled in open-source core. Apple/Google social login ships with Pro. See `docs/SUPPORT.md`.
