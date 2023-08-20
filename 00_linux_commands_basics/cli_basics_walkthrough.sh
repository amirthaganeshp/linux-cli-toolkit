#!/usr/bin/env bash
set -euo pipefail

# Hands-on walkthrough of core Linux commands: find, grep, sort/uniq, wc, and tar.
usage() {
  cat <<'EOF'
Usage: cli_basics_walkthrough.sh [--dir <path>]
Demonstrates core Linux file inspection, text filtering, and archive commands on a temp sandbox.
EOF
}

TARGET_DIR=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dir) TARGET_DIR="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown argument: %s\n' "$1" >&2; exit 2 ;;
  esac
done

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

mkdir -p "$work_dir/logs"
cat > "$work_dir/logs/app.log" <<'EOF'
INFO startup complete
WARN slow query 120ms
ERROR connection refused
WARN slow query 120ms
INFO healthcheck ok
EOF

line_count="$(wc -l < "$work_dir/logs/app.log" | tr -d ' ')"
err_count="$(grep -c '^ERROR' "$work_dir/logs/app.log" || true)"
top_msg="$(sort "$work_dir/logs/app.log" | uniq -c | sort -nr | head -n 1 | awk '{$1=$1; print}')"

tar -czf "$work_dir/logs.tar.gz" -C "$work_dir" logs
archive_entries="$(tar -tzf "$work_dir/logs.tar.gz" | wc -l | tr -d ' ')"

printf 'lines=%s errors=%s top=%q archive_entries=%s\n' \
  "$line_count" "$err_count" "$top_msg" "$archive_entries"

if [[ -n "$TARGET_DIR" && -d "$TARGET_DIR" ]]; then
  sh_count="$(find "$TARGET_DIR" -maxdepth 3 -type f -name '*.sh' | wc -l | tr -d ' ')"
  printf 'scanned_dir=%s shell_scripts=%s\n' "$TARGET_DIR" "$sh_count"
fi
