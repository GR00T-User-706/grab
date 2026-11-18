#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

export GRAB_CONFIG_FILE="$TMP/grab.conf"
source "$ROOT/lib/validation.sh"
source "$ROOT/lib/config.sh"
source "$ROOT/lib/destinations.sh"

config_write_default
[[ -f "$GRAB_CONFIG_FILE" ]]
config_load
[[ "$GRAB_STORAGE_DEFAULT" == primary ]]
[[ "$GRAB_STORAGE_PRIMARY" == /storage/emulated/0 ]]
[[ -z "$GRAB_STORAGE_SDCARD" ]]
[[ "$GRAB_STORAGE_TERMUX" == "$HOME" ]]
[[ "$(destination_for_type script)" == /storage/emulated/0/Download/Scripts ]]

sed -i 's#default=primary#default=termux#; s#^sdcard=.*#sdcard=/storage/test-card#' "$GRAB_CONFIG_FILE"
config_load
[[ "$GRAB_STORAGE_DEFAULT" == termux ]]
[[ "$GRAB_STORAGE_SDCARD" == /storage/test-card ]]
[[ "$(destination_for_type generic)" == "$HOME/Download" ]]
