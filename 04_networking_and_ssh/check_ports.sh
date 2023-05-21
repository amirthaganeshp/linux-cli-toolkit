#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: check_ports.sh [--timeout SEC] HOST:PORT [HOST:PORT...]
Probe TCP connectivity using Bash /dev/tcp with per-target timeout.
EOF
}

timeout_s=2
while [[ $# -gt 0 ]]; do
  case "$1" in
    --timeout) timeout_s="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    -*) printf 'Unknown option: %s\n' "$1" >&2; exit 2 ;;
    *) break ;;
  esac
done

if [[ $# -eq 0 ]]; then
  printf 'Error: at least one HOST:PORT target is required\n' >&2
  exit 2
fi
if ! [[ "$timeout_s" =~ ^[1-9][0-9]*$ ]]; then
  printf 'Error: --timeout must be a positive integer\n' >&2
  exit 2
fi

failures=0
for target in "$@"; do
  host="${target%:*}"
  port="${target##*:}"
  if [[ -z "$host" || -z "$port" || "$host" == "$target" ]] || ! [[ "$port" =~ ^[0-9]+$ ]]; then
    printf 'INVALID %s\n' "$target" >&2
    failures=$(( failures + 1 ))
    continue
  fi
  if timeout "$timeout_s" bash -c "exec 3<>/dev/tcp/${host}/${port}" 2>/dev/null; then
    printf 'OPEN %s:%s\n' "$host" "$port"
  else
    printf 'CLOSED %s:%s\n' "$host" "$port"
    failures=$(( failures + 1 ))
  fi
done

if (( failures > 0 )); then
  exit 1
fi
