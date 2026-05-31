#!/usr/bin/env bash

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
MVP_DIR="$ROOT_DIR/.mvp"
CONFIG_FILE="$MVP_DIR/config.json"
OUTPUTS_FILE="$MVP_DIR/outputs.json"
STACK_NAME="${STACK_NAME:-MvpBackendStack}"
IOS_CONFIG_FILE="$ROOT_DIR/ios/mvp-ios/Framework/Networking/Constants.swift"

log() {
  printf '%s\n' "$*"
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

require_cmd() {
  local cmd="$1"
  local hint="$2"
  command -v "$cmd" >/dev/null 2>&1 || die "$cmd is required. $hint"
}

run_with_timeout() {
  local seconds="$1"
  shift
  local cmd=("$@")

  "${cmd[@]}" &
  local pid=$!

  local start=$SECONDS
  while kill -0 "$pid" >/dev/null 2>&1; do
    if (( SECONDS - start >= seconds )); then
      kill -TERM "$pid" >/dev/null 2>&1 || true
      sleep 1
      kill -KILL "$pid" >/dev/null 2>&1 || true
      return 124
    fi
    sleep 0.2
  done

  wait "$pid"
}

read_api_url_from_outputs() {
  if [[ ! -f "$OUTPUTS_FILE" ]]; then
    die "Missing outputs file: $OUTPUTS_FILE (run ./mvp deploy first)"
  fi

  node - "$OUTPUTS_FILE" "$STACK_NAME" <<'NODE'
const fs = require("fs");
const [file, stackName] = process.argv.slice(2);
const outputs = JSON.parse(fs.readFileSync(file, "utf8"));
const url = outputs?.[stackName]?.ApiBaseUrl;
if (!url) {
  console.error(`ApiBaseUrl not found for stack ${stackName}`);
  process.exit(1);
}
process.stdout.write(String(url).replace(/\/$/, ""));
NODE
}
