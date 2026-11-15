#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/logging.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
HOME="$tmp"; GRAB_LOG_DIR="$tmp/.local/state/grab/logs"; log_init
log_event ERROR test 'https://example.org/path?token=SECRET' "$tmp" x 500 22 1 failed nope
! grep -q SECRET "$GRAB_ERR_LOG"
grep -q ERROR "$GRAB_ERR_LOG"
