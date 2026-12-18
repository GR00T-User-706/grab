#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/lib/validation.sh"
source "$ROOT/lib/logging.sh"
source "$ROOT/lib/discover.sh"

unit_log=$(mktemp)
DISCOVER_TEST_CONFIRM_COUNT=0
DISCOVER_TEST_DOWNLOAD_COUNT=0
discover_list() { printf '1\tarchive\thttps://example.org/one.zip\n2\tarchive\thttps://example.org/two.zip\n'; }
confirm_download() {
  ((DISCOVER_TEST_CONFIRM_COUNT+=1))
  (( DISCOVER_TEST_CONFIRM_COUNT == 1 )) && return 1
  return 0
}
grab_main() { ((DISCOVER_TEST_DOWNLOAD_COUNT+=1)); return 0; }
log_event() { printf '%s\t%s\n' "$2" "$9" >> "$unit_log"; }
discover_match_run 'https://example.org/' zip '' '' 0 0 >/dev/null
[[ "$DISCOVER_TEST_CONFIRM_COUNT" == 2 ]]
[[ "$DISCOVER_TEST_DOWNLOAD_COUNT" == 1 ]]
grep -Fq $'discover-match\tdeclined' "$unit_log"
grep -Fq $'discover-match\tsuccess' "$unit_log"
rm -f "$unit_log"
source "$ROOT/lib/logging.sh"
source "$ROOT/lib/discover.sh"
[[ "$(discover_resolve_url 'https://example.org/a/b/page.html' '../docs/file.pdf?x=1')" == 'https://example.org/a/docs/file.pdf?x=1' ]]
[[ "$(discover_resolve_url 'https://example.org/a/b/page.html' '/root/file.zip')" == 'https://example.org/root/file.zip' ]]
[[ "$(discover_resolve_url 'https://example.org/a/b/page.html' '//cdn.example.org/file.mp4')" == 'https://cdn.example.org/file.mp4' ]]
if discover_resolve_url 'https://example.org/a/b/page.html' 'javascript:void(0)'; then
  printf 'javascript URL was not filtered\n' >&2
  exit 1
fi
if ! command -v python3 >/dev/null 2>&1; then printf 'SKIP: discovery HTTP integration requires optional python3 test helper\n'; exit 0; fi
TMP=$(mktemp -d)
PORTFILE="$TMP/port"
cleanup() { [[ -n "${SPID:-}" ]] && kill "$SPID" 2>/dev/null || true; rm -rf "$TMP"; }
trap cleanup EXIT
GRAB_TEST_PORT_FILE="$PORTFILE" python3 "$ROOT/tests/http_fixture.py" >"$TMP/server.log" 2>&1 & SPID=$!
for _ in {1..50}; do [[ -s "$PORTFILE" ]] && break; sleep 0.1; done
[[ -s "$PORTFILE" ]] || { cat "$TMP/server.log" >&2; exit 1; }
port=$(cat "$PORTFILE")
match_output=$(HOME="$TMP/home" XDG_CONFIG_HOME="$TMP/config" XDG_STATE_HOME="$TMP/state" bash "$ROOT/bin/grab" --discover-match zip --yes --output "$TMP/matches" "http://127.0.0.1:$port/page")
grep -Fq 'source-only.zip?token=fixture' <<< "$match_output"
[[ "$(find "$TMP/matches" -maxdepth 1 -type f | wc -l | tr -d ' ')" == 2 ]]
grep -Fq $'\tdiscover-match\t' "$TMP/state/grab/logs/grab.log"
output=$(HOME="$TMP/home" XDG_CONFIG_HOME="$TMP/config" XDG_STATE_HOME="$TMP/state" bash "$ROOT/bin/grab" --discover-list "http://127.0.0.1:$port/page")
grep -Fq $'\tarchive\thttp://127.0.0.1:' <<< "$output"
grep -Fq $'\timage\thttp://127.0.0.1:' <<< "$output"
grep -Fq $'\tdocument\thttp://127.0.0.1:' <<< "$output"
if grep -Eiq 'mailto:|javascript:' <<< "$output"; then
  printf 'unsafe/non-HTTP link appeared in discovery results\n' >&2
  exit 1
fi
many_output=$(HOME="$TMP/home" XDG_CONFIG_HOME="$TMP/config" XDG_STATE_HOME="$TMP/state" bash "$ROOT/bin/grab" --discover-list "http://127.0.0.1:$port/many")
many_count=$(printf '%s\\n' "$many_output" | awk 'NF { count++ } END { print count+0 }')
[[ "$many_count" == 250 ]] || {
  printf 'expected 250 discovery candidates, got %s\\n' "$many_count" >&2
  exit 1
}
if bash "$ROOT/bin/grab" --discover-list "http://127.0.0.1:$port/large-unknown" >/dev/null 2>&1; then
  printf 'oversized unknown-length discovery response was accepted\n' >&2
  exit 1
else
  rc=$?
  [[ "$rc" == 63 ]] || { printf 'expected size-limit exit 63, got %s\n' "$rc" >&2; exit 1; }
fi
dry_output="$TMP/dry-run-output"
printf '1\n' | HOME="$TMP/home" XDG_CONFIG_HOME="$TMP/config" XDG_STATE_HOME="$TMP/state" bash "$ROOT/bin/grab" --dry-run --discover "http://127.0.0.1:$port/page" --output "$dry_output" > "$TMP/dry-run.log"
grep -Fq 'DRY RUN:' "$TMP/dry-run.log"
[[ ! -e "$dry_output" ]]
printf 'Discovery tests passed: URL resolution, filtering, extraction, streaming size cap, and dry-run safety.\n'
