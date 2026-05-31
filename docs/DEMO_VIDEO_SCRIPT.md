# Demo video script (~90 seconds)

Use this to record a landing-page / Gumroad demo. Keep the terminal and simulator visible.

In Cursor, run **`/record-demo`** for a guided walkthrough of this script.

## Hook (0:00–0:10)

**On screen:** Zip folder or website download.

**Say:**  
*"This is a production-style iOS MVP starter — SwiftUI, Go Lambda, Cognito email auth, and AWS CDK — so you skip weeks of AWS wiring."*

## Deploy (0:10–0:35)

**On screen:** Terminal in unzipped `ios-go-lambda-starter/`.

```bash
./mvp setup
./mvp deploy
```

**Say:**  
*"Two commands. Setup checks your tools and installs Cursor commands. Deploy provisions API Gateway, Lambda, Cognito, DynamoDB, and auto-configures the iOS app. No .env required for email login."*

**On screen:** Brief flash of `.mvp/outputs.json` or terminal showing health check success.

## Xcode (0:35–0:50)

```bash
open ios/mvp-ios.xcodeproj
```

**Say:**  
*"Amplify is already linked. Pick your signing team and run."*

## App walkthrough (0:50–1:20)

**On screen:** Simulator.

1. Splash → **Register** (email/password).
2. **Home** → tap **Refresh** → show `Connected: ok`.
3. **Todos** → add one item.
4. **Profile** → email visible → **Log out**.

**Say:**  
*"Auth, live API, profile, and CRUD are already wired. These are reference production screens — copy the pattern, not the pixels."*

## Cursor (1:20–1:35)

**On screen:** Cursor — open `App/Features/Examples/SampleCRUD/TodosView.swift`, type `/` → **`/wire-backend-to-view`**.

**Say:**  
*"Slash commands analyze your screen, ask what you want, then wire Go, CDK, and the ViewModel. Fourteen commands for deploy fixes, auth, and new features — all included."*

## Close (1:35)

**Say:**  
*"From download to working backend and app in under an hour. Link in description."*

---

## B-roll ideas

- Folder tree: `ios/`, `backend/`, `infra/`, `cursor-rules/`, `cursor-commands/`
- `./mvp doctor` all green
- Type `/` in Agent chat — show command list
- AWS Console (optional): Lambda + Cognito — 2 seconds only

## Thumbnail text

**SwiftUI + Go Lambda**  
**Deploy in minutes**

## Do not show (avoid buyer confusion)

- Filling Apple keys in `.env` (not wired in default stack)
- “Sign in with Apple” button (not in template UI)
