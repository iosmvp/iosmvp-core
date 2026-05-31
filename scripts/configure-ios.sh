#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/lib/common.sh"

API_URL="$(read_api_url_from_outputs)"
[[ -f "$IOS_CONFIG_FILE" ]] || die "Missing iOS config file: $IOS_CONFIG_FILE"

CURRENT_URL="$(grep 'static let apiBaseURL' "$IOS_CONFIG_FILE" | sed -n 's/.*= "\(.*\)".*/\1/p' || true)"
[[ -n "$CURRENT_URL" ]] || die "Could not find apiBaseURL in Framework/Networking/Constants.swift"

if [[ "$CURRENT_URL" == "$API_URL" ]]; then
  log "🧩 iOS backend URL already configured:"
  log "  $API_URL"
  log "  -> $IOS_CONFIG_FILE"
else
  node - "$IOS_CONFIG_FILE" "$API_URL" <<'NODE'
const fs = require("fs");
const [file, apiUrl] = process.argv.slice(2);
let text = fs.readFileSync(file, "utf8");
const re = /(static let apiBaseURL = ")([^"]*)(")/;
const next = text.replace(re, `$1${apiUrl}$3`);
if (next === text) {
  console.error("Could not update apiBaseURL in Framework/Networking/Constants.swift");
  process.exit(1);
}
fs.writeFileSync(file, next);
NODE

  log "🧩 Updated iOS backend URL:"
  log "  $API_URL"
  log "  -> $IOS_CONFIG_FILE"
fi

# Update Amplify JSON config files (BASE-SAMPLE style) so users can include them in Xcode target.
IOS_AMPLIFY_JSON="$ROOT_DIR/ios/mvp-ios/amplifyconfiguration.json"
IOS_AWS_JSON="$ROOT_DIR/ios/mvp-ios/awsconfiguration.json"

if [[ -f "$IOS_AMPLIFY_JSON" || -f "$IOS_AWS_JSON" ]]; then
  node - "$OUTPUTS_FILE" "$STACK_NAME" "$IOS_AMPLIFY_JSON" "$IOS_AWS_JSON" <<'NODE'
const fs = require("fs");
const [outputsFile, stackName, amplifyJson, awsJson] = process.argv.slice(2);
const outputs = JSON.parse(fs.readFileSync(outputsFile, "utf8"));
const stack = outputs?.[stackName] ?? {};
const region = stack.AwsRegion ?? "";
const userPoolId = stack.CognitoUserPoolId ?? "";
const clientId = stack.CognitoUserPoolClientId ?? "";
if (!region || !userPoolId || !clientId) {
  console.error("Missing Cognito outputs (AwsRegion/CognitoUserPoolId/CognitoUserPoolClientId).");
  process.exit(1);
}
function patch(file) {
  if (!file || !fs.existsSync(file)) return;
  let text = fs.readFileSync(file, "utf8");
  text = text.replaceAll("REPLACE_ME_AWS_REGION", region);
  text = text.replaceAll("REPLACE_ME_USER_POOL_ID", userPoolId);
  text = text.replaceAll("REPLACE_ME_USER_POOL_CLIENT_ID", clientId);
  fs.writeFileSync(file, text);
}
patch(amplifyJson);
patch(awsJson);
NODE

  log "🧩 Updated Amplify JSON config:"
  [[ -f "$IOS_AMPLIFY_JSON" ]] && log "  -> $IOS_AMPLIFY_JSON"
  [[ -f "$IOS_AWS_JSON" ]] && log "  -> $IOS_AWS_JSON"
fi
