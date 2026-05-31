#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/lib/common.sh"

"$(dirname "$0")/install-cursor-rules.sh"
"$(dirname "$0")/install-cursor-commands.sh"

log ""
log "Cursor rules + commands ready. In Agent chat, type / to see commands."
