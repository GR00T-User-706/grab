grab_main() {
  local type=generic url='' output='' filename='' quiet=0 verbose=0 dry=0 overwrite=0 force_direct=0 yes=0 op='download' arg endopts=0 type_seen=0 storage='' discover_match=''
  while (($#)); do
    arg="$1"; shift
    if (( ! endopts )); then
      case "$arg" in
        --) endopts=1; continue;;
        --help|-h) print_help; return 0;;
        --version) [[ -n "${GRAB_VERSION_FILE:-}" && -f "$GRAB_VERSION_FILE" ]] && cat "$GRAB_VERSION_FILE" || printf 'unknown\n'; return 0;;
        --check) op=check; continue;;
        --logs) op=logs; continue;;
        --errors) op=errors; continue;;
        --clear-logs) op=clear-logs; continue;;
        --config) op=config-edit; continue;;
        --config-show) op=config; continue;;
        --list-types) op=types; continue;;
        --list-destinations) op=destinations; continue;;
        --discover) op=discover; continue;;
        --inspect-url) op=inspect-url; continue;;
        --discover-list) op=discover-list; continue;;
        --discover-match)
          op=discover-match
          (($#)) || { printf 'grab: --discover-match requires a file extension such as mp4 or zip\n' >&2; return 2; }
          discover_match="$1"; shift; continue;;
        --storage)
          (($#)) || { printf 'grab: --storage requires internal, sdcard, or termux\n' >&2; return 2; }
          storage="$1"; shift; continue;;
        --internal-storage|--internal) storage=internal; continue;;
        --sdcard|--sd) storage=sdcard; continue;;
        --termux-storage|--termux) storage=termux; continue;;
        --video|--audio|--image|--document|--page|--site|--script|--archive|--generic)
          (( type_seen == 0 )) || { printf 'grab: conflicting or repeated type flags\n' >&2; return 2; }
          type="${arg#--}"; type_seen=1; continue;;
        --output|-o) (($#)) || { printf 'grab: %s requires a directory\n' "$arg" >&2; return 2; }; output="$1"; shift; continue;;
        --filename|-f) (($#)) || { printf 'grab: %s requires a filename\n' "$arg" >&2; return 2; }; filename="$1"; shift; continue;;
        --type|-t) (($#)) || { printf 'grab: %s requires a type\n' "$arg" >&2; return 2; }; type="$1"; type_seen=1; shift; continue;;
        --quiet|-q) quiet=1; continue;;
        --verbose|-v) verbose=1; continue;;
        --dry-run) dry=1; continue;;
        --overwrite) overwrite=1; continue;;
        --force-direct) force_direct=1; continue;;
        --yes|-y) yes=1; continue;;
        -*) printf 'grab: unknown option: %s\nUse --help for usage.\n' "$arg" >&2; return 2;;
      esac
    fi
    if [[ -z "$url" ]]; then url="$arg"; else printf 'grab: unexpected extra argument: %s\n' "$arg" >&2; return 2; fi
  done

  if [[ "$op" == config-edit ]]; then config_edit; return $?; fi
  if [[ "$op" == inspect-url ]]; then
    [[ -n "$url" ]] || { printf 'grab: --inspect-url requires a URL\n' >&2; return 2; }
    if command -v urlinspect >/dev/null 2>&1; then
      urlinspect "$url"
    elif [[ -x "$SELF_DIR/urlinspect" ]]; then
      "$SELF_DIR/urlinspect" "$url"
    else
      printf 'grab: urlinspect is not installed and the source-tree helper was not found\\n' >&2
      return 127
    fi
    return $?
  fi
  config_load || return 78
  log_init

  case "$op" in
    check) check_environment; return $?;;
    logs) show_logs all; return $?;;
    errors) show_logs errors; return $?;;
    clear-logs) clear_logs; return $?;;
    config) config_show; return $?;;
    config-edit) config_edit; return $?;;
    types) print_types; return $?;;
    destinations) list_destinations; return $?;;
    discover)
      [[ -n "$url" ]] || { printf 'grab: --discover requires a page URL\n' >&2; return 2; }
      case "$storage" in ''|primary|internal|sdcard|termux) ;; *) printf 'grab: unsupported storage: %s\n' "$storage" >&2; return 2;; esac
      if [[ -n "$storage" ]]; then
        GRAB_STORAGE_DEFAULT="$storage"
        [[ "$storage" != sdcard ]] || storage_available sdcard || { printf 'grab: microSD storage is not configured as an absolute, existing, writable directory\n' >&2; return 73; }
      fi
      if [[ -n "$output" && "$output" != /* ]]; then output="$PWD/$output"; fi
      discover_run "$url" "$storage" "$output" "$yes" "$dry"; return $?;;
    discover-list)
      [[ -n "$url" ]] || { printf 'grab: --discover-list requires a page URL\n' >&2; return 2; }
      discover_list "$url"; return $?;; 
    discover-match)
      [[ -n "$url" ]] || { printf 'grab: --discover-match requires a page URL\n' >&2; return 2; }
      case "$storage" in ''|primary|internal|sdcard|termux) ;; *) printf 'grab: unsupported storage: %s\n' "$storage" >&2; return 2;; esac
      if [[ -n "$storage" ]]; then
        GRAB_STORAGE_DEFAULT="$storage"
        [[ "$storage" != sdcard ]] || storage_available sdcard || { printf 'grab: microSD storage is not configured as an absolute, existing, writable directory\n' >&2; return 73; }
      fi
      if [[ -n "$output" && "$output" != /* ]]; then output="$PWD/$output"; fi
      discover_match_run "$url" "$discover_match" "$storage" "$output" "$yes" "$dry"; return $?;;
  esac

  [[ -n "$url" ]] || { printf 'grab: missing URL\nUse --help for usage.\n' >&2; return 2; }
  case "$type" in generic|video|audio|image|document|page|site|script|archive) ;; *) printf 'grab: unsupported type: %s\n' "$type" >&2; return 2;; esac
  case "$storage" in ''|primary|internal|sdcard|termux) ;; *) printf 'grab: unsupported storage: %s\n' "$storage" >&2; return 2;; esac
  validate_url "$url" || return 2
  if (( verbose && quiet )); then printf 'grab: --quiet and --verbose cannot be combined\n' >&2; return 2; fi
  if (( force_direct )) && [[ "$type" != video && "$type" != audio ]]; then
    printf 'grab: --force-direct requires --video or --audio\n' >&2
    return 2
  fi

  if [[ -n "$storage" ]]; then
    GRAB_STORAGE_DEFAULT="$storage"
    [[ "$storage" != sdcard ]] || storage_available sdcard || { printf 'grab: microSD storage is not configured as an absolute, existing, writable directory\n' >&2; return 73; }
  fi
  if [[ -n "$output" ]]; then
    [[ "$output" == /* ]] || output="$PWD/$output"
  else
    output=$(destination_for_type "$type") || { printf 'grab: cannot resolve destination for storage %s\n' "$GRAB_STORAGE_DEFAULT" >&2; return 73; }
  fi

  if [[ -n "$filename" ]]; then
    validate_name "$filename" || { printf 'grab: filename must be a single safe path component\n' >&2; return 2; }
  fi
  if (( overwrite )) && [[ -z "$filename" ]]; then printf 'grab: --overwrite requires --filename\n' >&2; return 2; fi
  if (( overwrite )) && [[ -e "$output/$filename" ]]; then
    printf 'grab: explicit overwrite requested for %s\n' "$output/$filename" >&2
    GRAB_OVERWRITE_TARGET="$output/$filename"
  else
    GRAB_OVERWRITE_TARGET=''
  fi

  if (( ! dry )); then
    confirm_download "$yes" "$type download from $(sanitize_url "$url") to $output" || return $?
  fi

  local rc=0
  GRAB_QUIET="$quiet"
  case "$type" in
    site) handle_site_mirror "$url" "$output" "$dry" || rc=$?;;
    video|audio) handle_media "$type" "$url" "$output" "$filename" "$dry" "$verbose" "$force_direct" || rc=$?;;
    page|generic|image|document|script|archive) download_generic "$url" "$type" "$output" "$filename" "$dry" "$verbose" || rc=$?;;
  esac
  return "$rc"
}

confirm_download() {
  local bypass="${1:-0}" description="${2:-download}" answer
  (( bypass == 1 )) && return 0
  [[ "${GRAB_CONFIRM_DOWNLOADS:-1}" == 0 ]] && return 0
  if [[ ! -t 0 ]]; then
    printf 'grab: confirmation is enabled but no interactive terminal is available; use --yes or set [download] confirm=false\n' >&2
    return 64
  fi
  printf 'Proceed with %s? [y/N]: ' "$description"
  IFS= read -r answer || return 64
  case "$answer" in
    y|Y|yes|YES|Yes) return 0;;
    *) printf 'Download cancelled; nothing was transferred.\n'; return 1;;
  esac
}
