# Amplify (iOS) Setup — CDK owns Cognito

This template uses:

- **AWS CDK** to create **Cognito User Pool + App Client**
- **API Gateway JWT authorizer** to protect routes (`/me`, `/todos`)
- **Amplify (iOS)** as the client-side auth SDK to sign up / sign in and fetch a **bearer JWT**

## Important concept (avoid duplicated Cognito)

If Cognito is created by CDK, you should **NOT** run:

- `amplify add auth`
- `amplify push`

Those commands would create a *second* Cognito setup managed by Amplify, and then:

- iOS signs in against Amplify’s Cognito
- API Gateway authorizer expects CDK’s Cognito
- Result: authenticated API calls fail with **401/403**

## The correct flow (recommended)

### 1) Deploy backend + generate iOS config

From the template root:

```bash
./mvp deploy
```

This updates:

- `ios/mvp-ios/amplifyconfiguration.json`
- `ios/mvp-ios/awsconfiguration.json`
- `ios/mvp-ios/Framework/Networking/Constants.swift` (API base URL)

## Social login (Apple / Google / etc.)

This starter ships **email + password auth only** to keep onboarding simple and reduce AWS/Cognito edge cases.

If you want social login, treat it as an **add-on** (recommended via paid support), because it requires:

- Hosted UI domain configuration
- OAuth redirect URLs that must match your app
- Apple Developer (keys/Services ID) if using Apple Sign-In

The **shipped CDK stack does not configure** Hosted UI or Apple/Google IdPs. It is intentionally **not enabled** in the default UX.

See `docs/SUPPORT.md` for Pro social login.

### 2) Open Xcode (packages already linked)

This template ships with **Amplify Swift** SPM dependencies pre-linked (`Amplify`, `AWSCognitoAuthPlugin`).

Open `ios/mvp-ios.xcodeproj` and let Xcode resolve packages on first open.

`amplifyconfiguration.json` and `awsconfiguration.json` live in `ios/mvp-ios/` and are included via the synchronized app folder.

### 3) Run the app

- Register / Login screens use Amplify Auth.
- API calls attach `Authorization: Bearer <JWT>` from Cognito session.

## Optional: `amplify init` (only if you want the Amplify folder)

Amplify CLI creates an `amplify/` directory when you run `amplify init`.

You can run this if you want the same folder structure as `BASE-SAMPLE`:

```bash
cd ios/mvp-ios
amplify init
```

But again: **do not** add/push auth in this template, because auth infra already exists via CDK.

## Troubleshooting

### Amplify fails to configure

Most common causes:

- `amplifyconfiguration.json` is **not included** in the app target bundle
- You didn’t add the SPM packages (`Amplify`, `AWSCognitoAuthPlugin`)

### API calls return 401/403 after login

Usually means the Cognito used by iOS does not match the API Gateway authorizer’s Cognito.

Fix:

- Re-run `./mvp deploy` to regenerate `amplifyconfiguration.json`
- Ensure you did **not** run `amplify add auth` / `amplify push`

