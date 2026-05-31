#!/usr/bin/env node
/**
 * Runs `cdk deploy` with --parameters built from env vars (safe for multiline Apple .p8 keys).
 */
const { spawnSync } = require("node:child_process");
const path = require("node:path");

const stackName = process.env.STACK_NAME || "MvpBackendStack";
const outputsFile = process.env.OUTPUTS_FILE;
if (!outputsFile) {
  console.error("OUTPUTS_FILE is required");
  process.exit(1);
}

const infraDir = path.resolve(__dirname, "../../infra");

const envToParam = [
  ["HOSTED_UI_DOMAIN_PREFIX", "HostedUiDomainPrefix"],
  ["HOSTED_UI_CALLBACK_URL", "HostedUiCallbackUrl"],
  ["HOSTED_UI_LOGOUT_URL", "HostedUiLogoutUrl"],
  ["APPLE_SERVICES_ID", "AppleServicesId"],
  ["APPLE_TEAM_ID", "AppleTeamId"],
  ["APPLE_KEY_ID", "AppleKeyId"],
  ["APPLE_PRIVATE_KEY", "ApplePrivateKey"],
];

const args = ["deploy", stackName, "--outputs-file", outputsFile, "--require-approval", "never"];

for (const [envKey, paramName] of envToParam) {
  const value = process.env[envKey];
  if (value != null && String(value).trim() !== "") {
    args.push("--parameters", `${paramName}=${value}`);
  }
}

const result = spawnSync("cdk", args, {
  cwd: infraDir,
  stdio: "inherit",
  env: process.env,
});

process.exit(result.status ?? 1);
