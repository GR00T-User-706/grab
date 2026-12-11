#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if ! command -v python3 >/dev/null 2>&1; then printf 'SKIP: local HTTP integration requires optional python3 test helper\n'; exit 0; fi
TMP=$(mktemp -d); PORTFILE="$TMP/port"; mkdir -p "$TMP/home/config/grab" "$TMP/bin"
NOTIFY_LOG="$TMP/notifications"
cat > "$TMP/bin/termux-notification" <<'EOF_NOTIFY'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$GRAB_TEST_NOTIFY_LOG"
EOF_NOTIFY
cat > "$TMP/bin/yt-dlp" <<'EOF_YTDLP'
#!/usr/bin/env bash
exit 0
EOF_YTDLP
chmod +x "$TMP/bin/termux-notification" "$TMP/bin/yt-dlp"
cat > "$TMP/home/config/grab/grab.conf" <<EOF_CONFIG
[download]
confirm=false
[tools]
ytdlp=$TMP/bin/yt-dlp
EOF_CONFIG
cleanup() { [[ -n "${SPID:-}" ]] && kill "$SPID" 2>/dev/null || true; rm -rf "$TMP"; }
trap cleanup EXIT
GRAB_TEST_PORT_FILE="$PORTFILE" python3 "$ROOT/tests/http_fixture.py" >"$TMP/server.log" 2>&1 & SPID=$!
for _ in {1..50}; do [[ -s "$PORTFILE" ]] && break; sleep 0.1; done
[[ -s "$PORTFILE" ]] || { cat "$TMP/server.log" >&2; exit 1; }
port=$(cat "$PORTFILE")
run_grab() { HOME="$TMP/home" XDG_CONFIG_HOME="$TMP/home/config" XDG_STATE_HOME="$TMP/home/state" GRAB_TEST_NOTIFY_LOG="$NOTIFY_LOG" PATH="$TMP/bin:$PATH" bash "$ROOT/bin/grab" "$@"; }
run_grab --output "$TMP/out" --filename fixture.txt "http://127.0.0.1:$port/file"
cmp "$TMP/out/fixture.txt" <(printf 'grab integration fixture\n')
# A media extension before query parameters must be recognized as direct.
run_grab --video --output "$TMP/out" --filename signed.mp4 "http://127.0.0.1:$port/file.mp4?token=test&expires=123"
test -s "$TMP/out/signed.mp4"
# --force-direct bypasses media extraction for extensionless signed URLs.
run_grab --force-direct --video --output "$TMP/out" --filename forced.mp4 "http://127.0.0.1:$port/file?token=test&expires=123"
test -s "$TMP/out/forced.mp4"
if run_grab --force-direct --output "$TMP/out" "http://127.0.0.1:$port/file" >/dev/null 2>&1; then
  printf 'expected --force-direct to require --video or --audio\n' >&2
  exit 1
fi
run_grab --output "$TMP/out" --filename fixture.txt "http://127.0.0.1:$port/file" >/dev/null
test -f "$TMP/out/fixture (1).txt"
run_grab --output "$TMP/out" --filename fixture.txt --overwrite "http://127.0.0.1:$port/file" >/dev/null
if run_grab --output "$TMP/out" "http://127.0.0.1:$port/missing"; then printf 'expected HTTP 404 failure\n' >&2; exit 1; fi
# --yes must bypass the default confirmation in a non-interactive invocation.
sed -i 's#confirm=false#confirm=true#' "$TMP/home/config/grab/grab.conf"
run_grab --yes --output "$TMP/out" --filename yes-bypass.txt "http://127.0.0.1:$port/file"
test -s "$TMP/out/yes-bypass.txt"
sed -i 's#confirm=true#confirm=false#' "$TMP/home/config/grab/grab.conf"
run_grab --video --output "$TMP/out" "http://127.0.0.1:$port/media?id=1"
grep -q 'Download finished' "$NOTIFY_LOG"
grep -q 'Download failed' "$NOTIFY_LOG"
grep -q 'Media' "$NOTIFY_LOG"
HOME="$TMP/home" XDG_CONFIG_HOME="$TMP/home/config" XDG_STATE_HOME="$TMP/home/state" bash "$ROOT/bin/grab" --errors | grep -q 'ERROR'
printf 'HTTP integration passed: downloads, collision, overwrite, transfer notifications, yt-dlp success notification, and error log.\n'
