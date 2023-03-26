#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: log_summary.sh LOG_FILE
Summarize space-delimited HTTP logs: "TIMESTAMP METHOD PATH STATUS LATENCY_MS".
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

log_file="${1:-}"
if [[ -z "$log_file" || ! -f "$log_file" ]]; then
  printf 'Error: readable LOG_FILE is required\n' >&2
  exit 2
fi

awk '
NF >= 5 && $4 ~ /^[0-9]+$/ && $5 ~ /^[0-9]+(\.[0-9]+)?$/ {
  total++
  status_grp = int($4 / 100) "xx"
  by_group[status_grp]++
  lat_sum += $5
  if ($5 > lat_max) lat_max = $5
  endpoints[$3]++
}
END {
  if (total == 0) {
    print "total=0"
    exit 0
  }
  printf "total=%d avg_ms=%.2f max_ms=%.2f\n", total, lat_sum / total, lat_max
  printf "2xx=%d 4xx=%d 5xx=%d\n", by_group["2xx"]+0, by_group["4xx"]+0, by_group["5xx"]+0
  top_ep = ""
  top_cnt = 0
  for (ep in endpoints) {
    if (endpoints[ep] > top_cnt || (endpoints[ep] == top_cnt && ep < top_ep)) {
      top_ep = ep
      top_cnt = endpoints[ep]
    }
  }
  printf "top_endpoint=%s (%d)\n", top_ep, top_cnt
}
' "$log_file"
