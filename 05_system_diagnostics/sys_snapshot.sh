#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: sys_snapshot.sh [--disk-warn PCT] [--path DIR]
Print host OS, load/memory (when available), and disk utilization for DIR.
Exits 1 if disk usage >= PCT (default 95).
EOF
}

disk_warn=95
target_path="."

while [[ $# -gt 0 ]]; do
  case "$1" in
    --disk-warn) disk_warn="${2:-}"; shift 2 ;;
    --path) target_path="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown argument: %s\n' "$1" >&2; exit 2 ;;
  esac
done

if ! [[ "$disk_warn" =~ ^[0-9]+$ ]] || (( disk_warn < 1 || disk_warn > 100 )); then
  printf 'Error: --disk-warn must be 1..100\n' >&2
  exit 2
fi

sys_info="$(uname -srm)"
printf 'system=%s\n' "$sys_info"

if [[ -r /proc/loadavg ]]; then
  read -r load1 load5 load15 _ < /proc/loadavg
  printf 'load_avg=%s %s %s\n' "$load1" "$load5" "$load15"
fi

if command -v free >/dev/null 2>&1; then
  mem_line="$(free -m | awk '/^Mem:/ { printf "used_mb=%s total_mb=%s", $3, $2 }')"
  printf 'memory=%s\n' "$mem_line"
fi

disk_pct="$(df -P "$target_path" | awk 'NR==2 { gsub(/%/, "", $5); print $5 }')"
printf 'disk_path=%s disk_used_pct=%s%%\n' "$target_path" "$disk_pct"

if (( disk_pct >= disk_warn )); then
  printf 'ALERT: disk usage %s%% >= threshold %s%%\n' "$disk_pct" "$disk_warn" >&2
  exit 1
fi
