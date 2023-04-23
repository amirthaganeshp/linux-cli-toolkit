#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: retry_cmd.sh [--attempts N] [--delay SEC] -- CMD [ARGS...]
Run CMD with exponential backoff up to N attempts, preserving final exit status.
EOF
}

attempts=3
delay=1

while [[ $# -gt 0 ]]; do
  case "$1" in
    --attempts) attempts="${2:-}"; shift 2 ;;
    --delay) delay="${2:-}"; shift 2 ;;
    --) shift; break ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown argument: %s\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ $# -eq 0 ]]; then
  printf 'Error: command after -- is required\n' >&2
  exit 2
fi
if ! [[ "$attempts" =~ ^[1-9][0-9]*$ ]] || ! [[ "$delay" =~ ^[0-9]+$ ]]; then
  printf 'Error: --attempts (>=1) and --delay (>=0) must be integers\n' >&2
  exit 2
fi

sleep_s="$delay"
rc=0
for (( i = 1; i <= attempts; i++ )); do
  if "$@"; then
    exit 0
  else
    rc=$?
  fi
  if (( i < attempts )); then
    printf 'Attempt %d/%d failed (exit=%d); retrying in %ds...\n' "$i" "$attempts" "$rc" "$sleep_s" >&2
    if (( sleep_s > 0 )); then
      sleep "$sleep_s"
      sleep_s=$(( sleep_s * 2 ))
    fi
  fi
done

exit "$rc"
