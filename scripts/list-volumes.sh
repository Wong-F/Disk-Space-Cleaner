#!/usr/bin/env bash
# List local volumes with free space. macOS / Linux. Usage: list-volumes.sh [--json]
set -euo pipefail

JSON=false
[[ "${1:-}" == "--json" ]] && JSON=true

platform="$(uname -s | tr '[:upper:]' '[:lower:]')"
home="${HOME:-/tmp}"

bytes_to_gb() {
  awk -v b="${1:-0}" 'BEGIN { printf "%.2f", b / 1024 / 1024 / 1024 }'
}

used_pct() {
  awk -v t="${1:-1}" -v u="${2:-0}" 'BEGIN { if (t <= 0) print "0.0"; else printf "%.1f", 100 * u / t }'
}

role_for_mount() {
  local mount="$1"
  case "$platform" in
    darwin)
      if [[ "$mount" == "/" ]]; then echo system; return; fi
      ;;
    linux)
      if [[ "$mount" == "/" ]] || [[ "$home" == "$mount"* ]]; then echo system; return; fi
      ;;
  esac
  echo data
}

emit_row() {
  local id="$1" mount="$2" label="$3" total="$4" used="$5" avail="$6"
  local total_gb free_gb pct role
  total_gb="$(bytes_to_gb "$total")"
  free_gb="$(bytes_to_gb "$avail")"
  pct="$(used_pct "$total" "$used")"
  role="$(role_for_mount "$mount")"
  if $JSON; then
    printf '{"id":"%s","mount":"%s","label":"%s","total_gb":%s,"free_gb":%s,"used_pct":%s,"role":"%s","platform":"%s"}\n' \
      "$id" "$mount" "$label" "$total_gb" "$free_gb" "$pct" "$role" "$platform"
  else
    printf "%-16s %-24s %8s GB %8s GB %6s%% %-8s %s\n" \
      "$id" "$label" "$total_gb" "$free_gb" "$pct" "$role" "$mount"
  fi
}

if $JSON; then echo '['; fi
first=true

while IFS= read -r line; do
  mount=$(echo "$line" | awk '{print $NF}')
  [[ -z "$mount" || "$mount" == "/dev" ]] && continue
  case "$mount" in
    /System/Volumes/Preboot|/System/Volumes/VM|/System/Volumes/Hardware|/System/Volumes/Update|/System/Volumes/xarts|/System/Volumes/iSCPreboot|/System/Volumes/Recovery|/private/var/vm) continue ;;
    /boot|/boot/efi|/snap/*|/run/*|/dev/*|/proc|/sys|/tmp|/var/lib/docker/overlay2/*) continue ;;
  esac
  total=$(echo "$line" | awk '{print $2}')
  used=$(echo "$line" | awk '{print $3}')
  avail=$(echo "$line" | awk '{print $4}')
  [[ "$total" =~ ^[0-9]+$ ]] || continue
  (( total < 1048576 )) && continue  # skip tiny mounts (<1MB in 1K blocks)

  id="$mount"
  label="$mount"
  if [[ "$platform" == "darwin" ]]; then
    label=$(diskutil info "$mount" 2>/dev/null | awk -F': ' '/Volume Name/ {print $2; exit}')
    [[ -z "$label" ]] && label="$mount"
  elif [[ "$platform" == "linux" ]]; then
    dev=$(echo "$line" | awk '{print $1}')
    id="$dev"
    label=$(lsblk -no LABEL "$dev" 2>/dev/null | head -1)
    [[ -z "$label" ]] && label="$mount"
  fi

  if $JSON; then
    $first || echo ','
    first=false
    emit_row "$id" "$mount" "$label" "$((total * 1024))" "$((used * 1024))" "$((avail * 1024))"
  else
    emit_row "$id" "$mount" "$label" "$((total * 1024))" "$((used * 1024))" "$((avail * 1024))"
  fi
done < <(df -Pk 2>/dev/null | tail -n +2)

if $JSON; then echo ']'; else
  echo
  echo "Columns: id | label | total | free | used% | role | mount"
fi
