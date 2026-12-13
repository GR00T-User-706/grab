discover_resolve_url() {
  local base="$1" ref="$2" scheme authority basepath suffix path normalized
  ref="${ref//&amp;/&}"
  ref="${ref%%#*}"
  [[ -n "$ref" ]] || return 1
  case "$ref" in
    http://*|https://*) printf '%s\n' "$ref"; return 0;;
    //*) scheme="${base%%:*}"; printf '%s:%s\n' "$scheme" "$ref"; return 0;;
    \#*) return 1;;
  esac
  [[ "$ref" =~ ^[A-Za-z][A-Za-z0-9+.-]*: ]] && return 1
  [[ "$base" =~ ^([A-Za-z][A-Za-z0-9+.-]*)://([^/?#]+)([^?#]*) ]] || return 1
  scheme="${BASH_REMATCH[1]}"; authority="${BASH_REMATCH[2]}"; basepath="${BASH_REMATCH[3]:-/}"
  [[ -n "$basepath" ]] || basepath=/
  if [[ "$ref" == \?* ]]; then
    path="$basepath"; suffix="$ref"
  else
    suffix=''
    if [[ "$ref" == /* ]]; then path="${ref%%\?*}"; [[ "$ref" == *\?* ]] && suffix="?${ref#*\?}"
    else
      local refpath="${ref%%\?*}"
      [[ "$ref" == *\?* ]] && suffix="?${ref#*\?}"
      path="${basepath%/*}/$refpath"
    fi
  fi
  normalized=$(awk -v p="$path" 'BEGIN { n=split(p,a,"/"); out=""; for(i=1;i<=n;i++){ if(a[i]=="" || a[i]==".") continue; if(a[i]=="..") { sub(/\/[^/]*$/, "", out); continue } out=out "/" a[i] } if(out=="") out="/"; if(p ~ /\/$/ && out!="/") out=out "/"; print out }')
  printf '%s://%s%s%s\n' "$scheme" "$authority" "$normalized" "$suffix"
}

discover_classify_url() {
  local lower="${1%%\?*}"
  lower="${lower,,}"
  case "$lower" in
    *.mp4|*.m4v|*.mkv|*.webm|*.mov|*.avi|*.mpeg|*.mpg) printf video;;
    *.mp3|*.m4a|*.aac|*.ogg|*.opus|*.wav|*.flac) printf audio;;
    *.jpg|*.jpeg|*.png|*.gif|*.webp|*.svg|*.avif|*.bmp|*.ico) printf image;;
    *.pdf|*.doc|*.docx|*.odt|*.rtf|*.txt|*.csv|*.xls|*.xlsx|*.ppt|*.pptx) printf document;;
    *.zip|*.tar|*.gz|*.xz|*.bz2|*.7z|*.rar|*.tgz) printf archive;;
    *.sh|*.bash|*.py|*.pl|*.rb|*.js|*.ps1) printf script;;
    *.html|*.htm|*/) printf page;;
    *) printf generic;;
  esac
}

discover_extract_links() {
  local html_file="$1" attr_re
  attr_re="(href|src|data-src|poster)[[:space:]]*=[[:space:]]*(\"[^\"]*\"|'[^']*'|[^[:space:]>]+)"
  {
    tr '\n' ' ' < "$html_file" \
      | sed 's/</\n</g' \
      | grep -Eoi "$attr_re" \
      | sed -E "s/^[^=]*=[[:space:]]*//; s/^[\"']//; s/[\"']$//" || true
    grep -Eo 'https?://[^"<>[:space:]]+' "$html_file" \
      | sed "s/[),;']*$//" || true
  }
}

discover_candidates() {
  local page_url="$1" html_file="$2" raw resolved kind count=0
  local -A seen=()
  while IFS= read -r raw; do
    resolved="$(discover_resolve_url "$page_url" "$raw")" || continue
    [[ "$resolved" == http://* || "$resolved" == https://* ]] || continue
    [[ "$resolved" != *[[:space:]]* ]] || continue
    [[ "$resolved" == "$page_url" ]] && continue
    [[ -n "${seen[$resolved]:-}" ]] && continue
    seen[$resolved]=1
    kind="$(discover_classify_url "$resolved")"
    ((count+=1))
    printf '%s\t%s\t%s\n' "$count" "$kind" "$resolved"
    if (( count >= 200 )); then break; fi
  done < <(discover_extract_links "$html_file")
  return 0
}

discover_list() {
  local url="$1" tmpdir html headers status effective ctype
  validate_url "$url" || return 2
  tmpdir=$(mktemp -d "${TMPDIR:-/tmp}/grab-discover.XXXXXX") || return 73
  html="$tmpdir/page"; headers="$tmpdir/headers"; status="$tmpdir/status"; effective="$tmpdir/effective"
  local download_rc=0
  http_download "$url" "$html" "$headers" "$status" "$effective" 10485760 >/dev/null || download_rc=$?
  if (( download_rc != 0 )); then rm -rf -- "$tmpdir"; return "$download_rc"; fi
  local html_bytes; html_bytes=$(wc -c < "$html" | tr -d ' ')
  if (( html_bytes > 10485760 )); then printf 'grab: discovery page exceeds the 10 MiB inspection limit\n' >&2; rm -rf -- "$tmpdir"; return 65; fi
  ctype=$(awk 'tolower($0) ~ /^content-type:/ {sub(/^[^:]*:[[:space:]]*/, ""); sub(/\r$/, ""); value=$0} END{print tolower(value)}' "$headers")
  if [[ "$ctype" != *text/html* && "$ctype" != *application/xhtml+xml* ]] && ! head -c 512 "$html" | grep -Eiq '<!doctype[[:space:]]+html|<html([[:space:]>])'; then
    printf 'grab: discovery target did not return an HTML page (%s)\n' "${ctype:-unknown content type}" >&2
    rm -rf -- "$tmpdir"; return 65
  fi
  discover_candidates "$(cat "$effective")" "$html"
  local rc=$?; rm -rf -- "$tmpdir"; return "$rc"
}

discover_run() {
  local url="$1" storage="$2" output="$3" yes="${4:-0}" dry="${5:-0}" rows choice index kind candidate count=0 rc=0
  local -a selected=()
  rows=$(discover_list "$url") || return $?
  if [[ -z "$rows" ]]; then printf 'No downloadable links were discovered.\n'; return 0; fi
  printf 'Discovered candidates:\n'
  printf '%s\n' "$rows" | while IFS=$'\t' read -r index kind candidate; do printf '  %s) %-9s %s\n' "$index" "$kind" "$candidate"; done
  printf 'Select candidate numbers separated by commas, a for all, or n to cancel: '
  IFS= read -r choice || return 0
  [[ -n "$choice" && "$choice" != n && "$choice" != N ]] || { printf 'Discovery cancelled; nothing downloaded.\n'; return 0; }
  if [[ "$choice" == a || "$choice" == A ]]; then count=$(printf '%s\n' "$rows" | wc -l | tr -d ' ')
  else
    local token
    IFS=',' read -r -a selected <<< "$choice"
    for token in "${selected[@]}"; do
      [[ "$token" =~ ^[0-9]+$ ]] || { printf 'grab: invalid candidate selection: %s\n' "$token" >&2; return 2; }
      if ! printf '%s\n' "$rows" | awk -F '\t' -v n="$token" '$1==n {found=1} END{exit !found}'; then printf 'grab: candidate does not exist: %s\n' "$token" >&2; return 2; fi
      ((count+=1))
    done
  fi
  if [[ "$dry" != 1 ]]; then
    confirm_download "$yes" "$count selected discovery candidate(s)" || return $?
  fi
  while IFS=$'\t' read -r index kind candidate; do
    local selected_flag=0 token
    if [[ "$choice" == a || "$choice" == A ]]; then selected_flag=1
    else for token in "${selected[@]}"; do [[ "$token" == "$index" ]] && selected_flag=1; done; fi
    (( selected_flag )) || continue
    local -a args=(--yes)
    [[ "$dry" == 1 ]] && args+=(--dry-run)
    args+=(--type "$kind")
    [[ -n "$storage" ]] && args+=(--storage "$storage")
    [[ -n "$output" ]] && args+=(--output "$output")
    args+=("$candidate")
    grab_main "${args[@]}" || rc=$?
  done <<< "$rows"
  return "$rc"
}


discover_filter_extension() {
  local rows="$1" extension="$2" index kind candidate path lower
  while IFS=$'\t' read -r index kind candidate; do
    [[ -n "$candidate" ]] || continue
    path="${candidate%%\?*}"
    path="${path%%#*}"
    lower="${path,,}"
    [[ "$lower" == *."$extension" ]] || continue
    printf '%s\t%s\t%s\n' "$index" "$kind" "$candidate"
  done <<< "$rows"
}

discover_match_run() {
  local url="$1" extension="$2" storage="$3" output="$4" yes="$5" dry="$6"
  local rows matches index kind candidate count=0 rc=0 confirm_rc candidate_rc
  extension="${extension#.}"
  extension="${extension,,}"
  [[ "$extension" =~ ^[a-z0-9]{1,12}$ ]] || {
    printf 'grab: discovery match must be a file extension such as mp4 or zip\n' >&2
    return 2
  }
  rows=$(discover_list "$url") || return $?
  matches=$(discover_filter_extension "$rows" "$extension")
  count=$(printf '%s\n' "$matches" | awk 'NF { n++ } END { print n+0 }')
  if (( count == 0 )); then
    printf 'No .%s URLs found in the page source.\n' "$extension"
    log_event INFO discover-match "$url" "$output" "" "" 0 0 no-match "extension=.$extension"
    return 0
  fi
  printf 'Found %s .%s match(es). Each candidate will be handled separately.\n' "$count" "$extension"
  while IFS=$'\t' read -r index kind candidate; do
    [[ -n "$candidate" ]] || continue
    printf '\n[%s/%s] %s\n' "$index" "$count" "$candidate"
    if [[ "$dry" != 1 ]]; then
      if confirm_download "$yes" "discovered .$extension URL $candidate"; then
        log_event INFO discover-match "$candidate" "$output" "" "" 0 0 accepted "extension=.$extension"
      else
        confirm_rc=$?
        if (( confirm_rc == 1 )); then
          printf 'Skipped.\n'
          log_event INFO discover-match "$candidate" "$output" "" "" 0 0 declined "extension=.$extension"
          continue
        fi
        log_event ERROR discover-match "$candidate" "$output" "" "" "$confirm_rc" 0 0 failed "confirmation unavailable"
        rc="$confirm_rc"
        continue
      fi
    else
      log_event INFO discover-match "$candidate" "$output" "" "" 0 0 dry-run "extension=.$extension"
    fi
    local -a args=(--yes --type "$kind")
    [[ "$dry" == 1 ]] && args+=(--dry-run)
    [[ -n "$storage" ]] && args+=(--storage "$storage")
    [[ -n "$output" ]] && args+=(--output "$output")
    args+=("$candidate")
    if grab_main "${args[@]}"; then
      [[ "$dry" == 1 ]] || log_event INFO discover-match "$candidate" "$output" "" "" 0 0 success "extension=.$extension"
    else
      candidate_rc=$?
      log_event ERROR discover-match "$candidate" "$output" "" "" "$candidate_rc" 0 0 failed "download failed"
      rc="$candidate_rc"
    fi
  done <<< "$matches"
  return "$rc"
}
