#!/data/data/com.termux/files/usr/bin/bash
set -o pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LOG_LOCAL_DIR="$SCRIPT_DIR/.logs/builds"
LOG_SYSTEM_DIR="$HOME/.logs/grabbit/builds"
LOG_NAME="$(date +%F)-Build.log"

set_ver() {
    command -v svf >/dev/null 2>&1 || { echo "svf: not found"; return 1; }
    echo "bumping version"
    svf sync --yes || return 1
    svf next --yes || return 1
}

build_pkg() {
    command -v termux-create-package >/dev/null 2>&1 \
        || { echo "termux-create-package: not found"; return 1; }

    echo "building grab-cli"
    ( cd "$SCRIPT_DIR" && PYTHONWARNINGS=ignore termux-create-package ./packaging/grab.yaml ) \
        || { echo "grab-cli build failed"; return 1; }

    echo "building grabitui"
    ( cd "$SCRIPT_DIR" && PYTHONWARNINGS=ignore termux-create-package ./packaging/grabitui.yaml ) \
        || { echo "grabitui build failed"; return 1; }
}

install_it() {
    local ver
    ver="$(cat "$SCRIPT_DIR/VERSION")"
    [[ -n "$ver" ]] || { echo "VERSION empty"; return 1; }

    echo "installing grab-cli $ver"
    apt install -y "$SCRIPT_DIR/grab-cli_${ver}_all.deb" || return 1

    echo "installing grabitui $ver"
    apt install -y "$SCRIPT_DIR/grabitui_${ver}_all.deb" || return 1
}

update_repo() {
    echo "committing and pushing"
    ( cd "$SCRIPT_DIR" && git pull              ) || return 1
    ( cd "$SCRIPT_DIR" && git add .             ) || return 1
    ( cd "$SCRIPT_DIR" && git commit -m "build: generated new packages" ) || return 1
    ( cd "$SCRIPT_DIR" && git push              ) || return 1
}

log_it() {
    mkdir -p "$LOG_LOCAL_DIR" "$LOG_SYSTEM_DIR"
    {
        echo "=== build started $(date -Iseconds) ==="
        set_ver         || { echo "set_ver failed";      exit 1; }
        build_pkg       || { echo "build_pkg failed";    exit 1; }
        update_repo     || { echo "update_repo failed";  exit 1; }
        install_it      || { echo "install failed";      exit 1; }
        echo "=== build finished $(date -Iseconds) ==="
    } 2>&1 | tee -a "$LOG_LOCAL_DIR/$LOG_NAME" >> "$LOG_SYSTEM_DIR/$LOG_NAME"
}

log_it
