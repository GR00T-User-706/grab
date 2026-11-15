#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/config.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/destinations.sh"
config_defaults
[[ "$(destination_for_type script)" == "$HOME/storage/shared/Download/Scripts" ]]
