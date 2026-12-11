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
bash "$ROOT/bin/grab" --help | grep -q -- '--yes'

mkdir -p "$TMP/config/grab"
printf '[storage]\nnot a valid assignment\n' > "$TMP/config/grab/grab.conf"
HOME="$TMP" XDG_CONFIG_HOME="$TMP/config" bash "$ROOT/bin/grab" --config > "$TMP/config-edit.out"
grep -Fq "$TMP/config/grab/grab.conf" "$TMP/config-edit.out"

mkdir -p "$TMP/confirm/grab"
cat > "$TMP/confirm/grab/grab.conf" <<'EOF'
[download]
confirm=true
EOF
if HOME="$TMP" XDG_CONFIG_HOME="$TMP/confirm" bash "$ROOT/bin/grab" --output "$TMP/no-tty" https://example.org/file >/dev/null 2>&1; then
  printf 'expected non-interactive confirmation refusal\n' >&2
  exit 1
fi
HOME="$TMP" XDG_CONFIG_HOME="$TMP/confirm" bash "$ROOT/bin/grab" --dry-run --output "$TMP/dry-run-target" https://example.org/file >/dev/null
[[ ! -e "$TMP/dry-run-target" ]]

if HOME="$TMP" XDG_CONFIG_HOME="$TMP/empty-config" bash "$ROOT/bin/grab" --storage sdcard --output "$TMP/out" https://example.org/file >/dev/null 2>&1; then
  printf 'unconfigured microSD selection should fail\\n' >&2
  exit 1
fi
