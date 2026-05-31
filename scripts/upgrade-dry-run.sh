#!/usr/bin/env bash
# List framework files that changed between two git refs (for safe upgrades).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT/scripts/lib/framework-paths.sh"

FROM_REF="${1:-HEAD~1}"
TO_REF="${2:-HEAD}"

if ! git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Error: run from a git checkout of MVP Stack core." >&2
  exit 1
fi

echo "Framework changes ($FROM_REF..$TO_REF):"
changed=0
for path in "${FRAMEWORK_PATHS[@]}"; do
  while IFS= read -r file; do
    [[ -z "$file" ]] && continue
    printf '  %s\n' "$file"
    changed=1
  done < <(git -C "$ROOT" diff --name-only "$FROM_REF" "$TO_REF" -- "$path" 2>/dev/null || true)
done

if [[ "$changed" -eq 0 ]]; then
  echo "  (none)"
fi

echo ""
echo "App paths (review manually — do not blindly overwrite):"
for path in "${APP_PATHS[@]}"; do
  while IFS= read -r file; do
    [[ -z "$file" ]] && continue
    printf '  %s\n' "$file"
  done < <(git -C "$ROOT" diff --name-only "$FROM_REF" "$TO_REF" -- "$path" 2>/dev/null || true)
done
