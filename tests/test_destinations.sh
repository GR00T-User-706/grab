#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/validation.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/config.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/destinations.sh"
config_defaults

[[ "$(destination_for_type generic)" == "/storage/emulated/0/Download" ]]
[[ "$(destination_for_type script)" == "/storage/emulated/0/Download/Scripts" ]]

GRAB_STORAGE_DEFAULT=sdcard
[[ "$(destination_for_type script)" == "/storage/0189-0080/Download/Scripts" ]]

GRAB_STORAGE_DEFAULT=termux
[[ "$(destination_for_type script)" == "$HOME/Download/Scripts" ]]

GRAB_DEST_SCRIPT="/custom/scripts"
[[ "$(destination_for_type script)" == "/custom/scripts" ]]
