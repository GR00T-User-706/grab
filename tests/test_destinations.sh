#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/lib/validation.sh"
source "$ROOT/lib/config.sh"
source "$ROOT/lib/destinations.sh"
config_defaults

[[ "$(destination_for_type generic)" == "/storage/emulated/0/Download" ]]
[[ "$(destination_for_type script)" == "/storage/emulated/0/Download/Scripts" ]]

GRAB_STORAGE_DEFAULT=sdcard
if destination_for_type script >/dev/null 2>&1; then
  printf 'unconfigured microSD storage should not resolve\n' >&2
  exit 1
fi
CARD_ROOT="$(mktemp -d)"
trap 'rm -rf "$CARD_ROOT"' EXIT
GRAB_STORAGE_SDCARD="$CARD_ROOT"
[[ "$(destination_for_type script)" == "$CARD_ROOT/Download/Scripts" ]]
GRAB_STORAGE_SDCARD=relative/path
if storage_available sdcard; then
  printf 'relative microSD path must be unavailable\n' >&2
  exit 1
fi
GRAB_STORAGE_SDCARD="$CARD_ROOT/missing"
if storage_available sdcard; then
  printf 'nonexistent microSD path must be unavailable\n' >&2
  exit 1
fi

GRAB_STORAGE_DEFAULT=termux
[[ "$(destination_for_type script)" == "$HOME/Download/Scripts" ]]
GRAB_DEST_SCRIPT="/custom/scripts"
[[ "$(destination_for_type script)" == "/custom/scripts" ]]
