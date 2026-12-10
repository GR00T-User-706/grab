#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[[ -f "$ROOT/packaging/grab.yaml" ]]
[[ -f "$ROOT/packaging/grabitui.yaml" ]]
grep -Fq 'Package: grab-cli' "$ROOT/packaging/grab.yaml"
grep -Fq 'Replaces: grab' "$ROOT/packaging/grab.yaml"
grep -Fq 'Conflicts: grab' "$ROOT/packaging/grab.yaml"
grep -Fq 'Package: grabitui' "$ROOT/packaging/grabitui.yaml"
grep -Fq 'Depends: grab-cli, python' "$ROOT/packaging/grabitui.yaml"
grep -Fq 'Maintainer: "Johnathon Brock Mattson-McCarty <crypto_code_weaver_syndicate@proton.me>"' "$ROOT/packaging/grab.yaml"
[[ ! -e "$ROOT/scripts/build-package.sh" ]]
for f in bin/grab bin/grabitui lib/arguments.sh lib/config.sh lib/destinations.sh lib/filenames.sh lib/logging.sh lib/validation.sh lib/downloader.sh lib/notifications.sh lib/discover.sh lib/http.sh lib/media.sh lib/pages.sh lib/site_mirror.sh lib/reporting.sh man/grab.1 man/grabitui.1 README.md docs/USAGE.md docs/CONFIGURATION.md docs/TROUBLESHOOTING.md docs/ARCHITECTURE.md docs/GRABITUI.md config/grab.conf.example; do [[ -f "$ROOT/$f" ]]; done
