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
[[ "$GRAB_CONFIRM_DOWNLOADS" == 1 ]]
sed -i 's#confirm=true#confirm=false#' "$GRAB_CONFIG_FILE"
config_load
[[ "$GRAB_CONFIRM_DOWNLOADS" == 0 ]]
sed -i 's#confirm=false#confirm=true#' "$GRAB_CONFIG_FILE"
config_load
grep -Fq '# sdcard=/path/to/XYZ' "$GRAB_CONFIG_FILE"
[[ "$GRAB_STORAGE_TERMUX" == "$HOME" ]]
[[ "$(destination_for_type script)" == /storage/emulated/0/Download/Scripts ]]

mkdir -p "$TMP/card"
cat >> "$GRAB_CONFIG_FILE" <<EOF
[storage]
sdcard=$TMP/card
EOF
config_load
[[ "$GRAB_STORAGE_SDCARD" == "$TMP/card" ]]
sed -i 's#default=primary#default=termux#' "$GRAB_CONFIG_FILE"
config_load
[[ "$GRAB_STORAGE_DEFAULT" == termux ]]
[[ "$(destination_for_type generic)" == "$HOME/Download" ]]
sed -i 's#default=termux#default=sdcard#' "$GRAB_CONFIG_FILE"
config_load
[[ "$GRAB_STORAGE_DEFAULT" == sdcard ]]
sed -i "s#sdcard=$TMP/card#sdcard=$TMP/missing#" "$GRAB_CONFIG_FILE"
config_load
if destination_for_type generic >/dev/null 2>&1; then
  printf 'missing microSD directory should not resolve\n' >&2
  exit 1
fi
