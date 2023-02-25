#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: audit_perms.sh [--fail-on-world-writable] PATH
Report files exceeding size or having world-writable permissions under PATH.
EOF
}

fail_ww=0
target=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --fail-on-world-writable) fail_ww=1; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) printf 'Unknown option: %s\n' "$1" >&2; exit 2 ;;
    *) target="$1"; shift ;;
  esac
done

if [[ -z "$target" || ! -d "$target" ]]; then
  printf 'Error: valid directory PATH is required\n' >&2
  exit 2
fi

ww_count=0
total_files=0

while IFS= read -r -d '' file; do
  total_files=$(( total_files + 1 ))
  if find "$file" -maxdepth 0 -perm -0002 -print -quit 2>/dev/null | grep -q .; then
    ww_count=$(( ww_count + 1 ))
    printf 'WORLD_WRITABLE: %s\n' "$file"
  fi
done < <(find "$target" -type f -print0)

printf 'Scanned %d files (%d world-writable)\n' "$total_files" "$ww_count"

if [[ "$fail_ww" -eq 1 && "$ww_count" -gt 0 ]]; then
  exit 1
fi
