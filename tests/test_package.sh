#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[[ -f "$ROOT/packaging/grab.yaml" ]]
[[ -f "$ROOT/packaging/grabitui.yaml" ]]
grep -Fq 'Package: grab-cli' "$ROOT/packaging/grab.yaml"
grep -Fq 'Replaces: grab' "$ROOT/packaging/grab.yaml"
grep -Fq 'Conflicts: grab' "$ROOT/packaging/grab.yaml"
grep -Fq 'Depends: bash, curl, coreutils, grep, sed, gawk, python' "$ROOT/packaging/grab.yaml"
grep -Fq '  bin/urlinspect:' "$ROOT/packaging/grab.yaml"
grep -Fq '    source: bin/urlinspect' "$ROOT/packaging/grab.yaml"
grep -Fq "    set_shebang: '#!/data/data/com.termux/files/usr/bin/python'" "$ROOT/packaging/grab.yaml"
grep -Fq '  lib/grab/urlinspect.py:' "$ROOT/packaging/grab.yaml"
grep -Fq '    source: lib/grab/urlinspect.py' "$ROOT/packaging/grab.yaml"
grep -Fq 'share/doc/grab/VERSION:' "$ROOT/packaging/grab.yaml"
grep -Fq 'source: VERSION' "$ROOT/packaging/grab.yaml"
grep -Fq 'Package: grabitui' "$ROOT/packaging/grabitui.yaml"
grep -Fq 'Depends: grab-cli, python' "$ROOT/packaging/grabitui.yaml"
grep -Fq 'Maintainer: Johnathon Brock Mattson-McCarty' "$ROOT/packaging/grab.yaml"
grep -Fq '<crypto_code_weaver_syndicate@proton.me>' "$ROOT/packaging/grab.yaml"
[[ -f "$ROOT/build.sh" ]]
grep -Fq "termux-create-package ./packaging/grab.yaml" "$ROOT/build.sh"
grep -Fq "termux-create-package ./packaging/grabitui.yaml" "$ROOT/build.sh"
for f in bin/grab bin/grabitui bin/urlinspect lib/grab/urlinspect.py lib/arguments.sh lib/config.sh lib/destinations.sh lib/filenames.sh lib/logging.sh lib/validation.sh lib/downloader.sh lib/notifications.sh lib/discover.sh lib/http.sh lib/media.sh lib/pages.sh lib/site_mirror.sh lib/reporting.sh man/grab.1 man/grabitui.1 README.md docs/USAGE.md docs/CONFIGURATION.md docs/TROUBLESHOOTING.md docs/ARCHITECTURE.md docs/GRABITUI.md config/grab.conf.example; do [[ -f "$ROOT/$f" ]]; done

# The installed CLI must find the packaged version file outside PREFIX itself.
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/prefix/bin" "$TMP/prefix/lib/grab" "$TMP/prefix/share/doc/grab"
cp "$ROOT/bin/grab" "$TMP/prefix/bin/grab"
cp "$ROOT/bin/urlinspect" "$TMP/prefix/bin/urlinspect"
mkdir -p "$TMP/prefix/lib/grab"
cp "$ROOT/lib/grab/urlinspect.py" "$TMP/prefix/lib/grab/urlinspect.py"
python "$TMP/prefix/bin/urlinspect" --help >/dev/null
cp "$ROOT"/lib/*.sh "$TMP/prefix/lib/grab/"
cp "$ROOT/VERSION" "$TMP/prefix/share/doc/grab/VERSION"
[[ "$(PREFIX="$TMP/prefix" bash "$TMP/prefix/bin/grab" --version)" == "$(cat "$ROOT/VERSION")" ]]

# An unavailable configured microSD default must be visibly blocked in both forms.
grep -Fq 'Configured default unavailable (microSD)' "$ROOT/bin/grabitui"
grep -Fq '__unavailable__' "$ROOT/bin/grabitui"

[[ "$(grep -Fc 'self.storage_default_value = storage_configuration()' "$ROOT/bin/grabitui")" == 2 ]]
