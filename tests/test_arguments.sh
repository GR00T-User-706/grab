#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[[ "$(bash "$ROOT/bin/grab" --version)" == "$(cat "$ROOT/VERSION")" ]]
if bash "$ROOT/bin/grab" --not-a-real-option >/dev/null 2>&1; then exit 1; fi
if bash "$ROOT/bin/grab" --video --audio https://example.org/x >/dev/null 2>&1; then exit 1; fi
if bash "$ROOT/bin/grab" --force-direct https://example.org/x >/dev/null 2>&1; then exit 1; fi
bash "$ROOT/bin/grab" --help | grep -q -- '--storage'\nbash "$ROOT/bin/grab" --help | grep -q -- '--config-show' 
