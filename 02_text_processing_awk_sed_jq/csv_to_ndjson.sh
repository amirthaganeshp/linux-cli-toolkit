#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: csv_to_ndjson.sh CSV_FILE
Convert a simple comma-separated CSV file (with header) into NDJSON lines.
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

csv_file="${1:-}"
if [[ -z "$csv_file" || ! -f "$csv_file" ]]; then
  printf 'Error: readable CSV_FILE is required\n' >&2
  exit 2
fi

awk -F',' '
function trim(s) {
  gsub(/^[ \t\r]+|[ \t\r]+$/, "", s)
  return s
}
function esc(s) {
  gsub(/\\/, "\\\\", s)
  gsub(/"/, "\\\"", s)
  return s
}
NR == 1 {
  ncols = NF
  for (i = 1; i <= ncols; i++) {
    hdr[i] = trim($i)
  }
  next
}
/^[ \t\r]*$/ { next }
{
  printf "{"
  for (i = 1; i <= ncols; i++) {
    val = (i <= NF) ? trim($i) : ""
    printf "\"%s\":\"%s\"", esc(hdr[i]), esc(val)
    if (i < ncols) printf ","
  }
  printf "}\n"
}
' "$csv_file"
