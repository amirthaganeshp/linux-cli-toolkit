#!/usr/bin/env bash
set -euo pipefail

# Interactive walkthrough of basic Linux commands (mkdir, cp, mv, rm, ls, cat, grep, find, tar)
# operating on a copy of demo_sandbox/ inside a safe temporary directory.
usage() {
  cat <<'EOF'
Usage: cli_basics_walkthrough.sh [--dir <path>]
Demonstrates basic Linux file, search, pipe, and archive commands on demo_sandbox/.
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

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SANDBOX_SRC="$SCRIPT_DIR/demo_sandbox"

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

# Copy dummy sandbox into temp directory so repo files remain untouched
cp -r "$SANDBOX_SRC" "$work_dir/sandbox"

# 1. mkdir, cp, mv, rm, ls demo
mkdir -p "$work_dir/sandbox/staging"
cp "$work_dir/sandbox/notes.txt" "$work_dir/sandbox/staging/notes_copy.txt"
mv "$work_dir/sandbox/staging/notes_copy.txt" "$work_dir/sandbox/staging/notes_renamed.txt"
ls -la "$work_dir/sandbox/staging" >/dev/null
staged_files="$(find "$work_dir/sandbox/staging" -maxdepth 1 -type f -exec basename {} \; | tr '\n' ',' | sed 's/,$//')"
rm -f "$work_dir/sandbox/staging/notes_renamed.txt"
remaining_after_rm="$(find "$work_dir/sandbox/staging" -type f | wc -l | tr -d ' ')"

# 2. head, grep, wc, sort | uniq -c demo
line_count="$(wc -l < "$work_dir/sandbox/logs/app.log" | tr -d ' ')"
err_count="$(grep -c 'ERROR' "$work_dir/sandbox/logs/app.log" || true)"
top_msg="$(awk '{print $2, $3, $4}' "$work_dir/sandbox/logs/app.log" | sort | uniq -c | sort -nr | head -n 1 | awk '{$1=$1; print}')"

# 3. tar archive demo
tar -czf "$work_dir/logs.tar.gz" -C "$work_dir/sandbox" logs
archive_entries="$(tar -tzf "$work_dir/logs.tar.gz" | wc -l | tr -d ' ')"

printf 'staged=%s remaining_after_rm=%s lines=%s errors=%s top=%q archive_entries=%s\n' \
  "$staged_files" "$remaining_after_rm" "$line_count" "$err_count" "$top_msg" "$archive_entries"

if [[ -n "$TARGET_DIR" && -d "$TARGET_DIR" ]]; then
  sh_count="$(find "$TARGET_DIR" -maxdepth 3 -type f -name '*.sh' | wc -l | tr -d ' ')"
  printf 'scanned_dir=%s shell_scripts=%s\n' "$TARGET_DIR" "$sh_count"
fi
