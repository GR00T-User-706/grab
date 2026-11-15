#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/validation.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/filenames.sh"
[[ "$(url_basename 'https://x.invalid/a.txt?q=1')" == a.txt ]]
[[ "$(content_type_extension 'application/pdf')" == pdf ]]
! validate_name '../escape'
