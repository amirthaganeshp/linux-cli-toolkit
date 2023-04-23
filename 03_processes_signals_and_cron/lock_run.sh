#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: lock_run.sh --lock-dir DIR -- CMD [ARGS...]
Execute CMD only if an atomic mkdir lock can be acquired; release lock on exit.
EOF
}

lock_dir=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --lock-dir) lock_dir="${2:-}"; shift 2 ;;
    --) shift; break ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown argument: %s\n' "$1" >&2; exit 2 ;;
  esac
done

if [[ -z "$lock_dir" || $# -eq 0 ]]; then
  printf 'Error: --lock-dir and command after -- are required\n' >&2
  exit 2
fi

if ! mkdir "$lock_dir" 2>/dev/null; then
  printf 'Lock busy: %s\n' "$lock_dir" >&2
  exit 75
fi

cleanup() {
  rmdir "$lock_dir" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

"$@"
