#!/usr/bin/env bash
# Framework paths — MVP Stack-owned files safe to replace on upgrade.
# Customer-owned code lives under backend/app/, ios/mvp-ios/App/, infra/lib/app/.
set -euo pipefail

FRAMEWORK_PATHS=(
  backend/main.go
  backend/framework
  backend/app/routes.go
  ios/mvp-ios/Framework
  infra/lib/mvp-backend-stack.ts
  infra/lib/framework
  scripts/lib/common.sh
  mvp
)

APP_PATHS=(
  backend/app/handlers/todos.go
  backend/app/models/todo.go
  ios/mvp-ios/App
  infra/lib/app
)

export FRAMEWORK_PATHS APP_PATHS
