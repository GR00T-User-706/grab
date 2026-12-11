#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
[[ "$(bash "$ROOT/bin/grab" --version)" == "$(cat "$ROOT/VERSION")" ]]
if bash "$ROOT/bin/grab" --not-a-real-option >/dev/null 2>&1; then exit 1; fi
if bash "$ROOT/bin/grab" --video --audio https://example.org/x >/dev/null 2>&1; then exit 1; fi
if bash "$ROOT/bin/grab" --force-direct https://example.org/x >/dev/null 2>&1; then exit 1; fi
bash "$ROOT/bin/grab" --help | grep -q -- '--storage'
bash "$ROOT/bin/grab" --help | grep -q -- '--config-show' 

# A malformed configuration must not block the configuration editor.
mkdir -p "$TMP/config/grab"
printf '[storage]\nnot a valid assignment\n' > "$TMP/config/grab/grab.conf"
HOME="$TMP" XDG_CONFIG_HOME="$TMP/config" bash "$ROOT/bin/grab" --config > "$TMP/config-edit.out"
grep -Fq "$TMP/config/grab/grab.conf" "$TMP/config-edit.out"
