#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: safe_backup.sh --src DIR --dest DIR [--keep N] [--dry-run]
Create a timestamped .tar.gz archive of DIR in DEST and keep the newest N backups.
EOF
}

src=""
dest=""
keep=5
dry_run=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --src) src="${2:-}"; shift 2 ;;
    --dest) dest="${2:-}"; shift 2 ;;
    --keep) keep="${2:-}"; shift 2 ;;
    --dry-run) dry_run=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown argument: %s\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ -z "$src" || -z "$dest" ]]; then
  printf 'Error: --src and --dest are required\n' >&2
  exit 2
fi
if [[ ! -d "$src" ]]; then
  printf 'Error: source directory does not exist: %s\n' "$src" >&2
  exit 1
fi
if ! [[ "$keep" =~ ^[1-9][0-9]*$ ]]; then
  printf 'Error: --keep must be a positive integer\n' >&2
  exit 2
fi

base_name="$(basename "$src")"
stamp="$(date -u +%Y%m%dT%H%M%SZ)"
archive="${dest}/${base_name}_${stamp}.tar.gz"

if [[ "$dry_run" -eq 1 ]]; then
  printf '[dry-run] would archive %s -> %s (keep=%s)\n' "$src" "$archive" "$keep"
  exit 0
fi

mkdir -p "$dest"
tar -czf "$archive" -C "$(dirname "$src")" "$base_name"
printf 'Created %s\n' "$archive"

# Prune older archives beyond --keep (sorted lexicographically by UTC timestamp)
mapfile -t archives < <(find "$dest" -maxdepth 1 -type f -name "${base_name}_*.tar.gz" | sort)
total="${#archives[@]}"
if (( total > keep )); then
  prune_count=$(( total - keep ))
  for (( i = 0; i < prune_count; i++ )); do
    rm -f "${archives[$i]}"
    printf 'Pruned %s\n' "${archives[$i]}"
  done
fi
