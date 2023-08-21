#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

PASS=0
FAIL=0

assert_eq() {
  local expected="$1" actual="$2" label="$3"
  if [[ "$expected" == "$actual" ]]; then
    PASS=$(( PASS + 1 ))
    printf 'PASS: %s\n' "$label"
  else
    FAIL=$(( FAIL + 1 ))
    printf 'FAIL: %s (expected=%q actual=%q)\n' "$label" "$expected" "$actual" >&2
  fi
}

assert_contains() {
  local haystack="$1" needle="$2" label="$3"
  if [[ "$haystack" == *"$needle"* ]]; then
    PASS=$(( PASS + 1 ))
    printf 'PASS: %s\n' "$label"
  else
    FAIL=$(( FAIL + 1 ))
    printf 'FAIL: %s (missing %q in %q)\n' "$label" "$needle" "$haystack" >&2
  fi
}

# 0. cli_basics_walkthrough.sh
basics_out="$(bash "$ROOT_DIR/00_linux_commands_basics/cli_basics_walkthrough.sh" --dir "$ROOT_DIR")"
assert_contains "$basics_out" "staged=notes_renamed.txt remaining_after_rm=0 lines=5 errors=1" "cli_basics_walkthrough runs mkdir/cp/mv/rm/grep/tar on dummy sandbox"
assert_contains "$basics_out" "shell_scripts=" "cli_basics_walkthrough scans shell scripts"

# 1. safe_backup.sh dry-run and real archive + pruning
mkdir -p "$TMP_DIR/src" "$TMP_DIR/backups"
printf 'hello\n' > "$TMP_DIR/src/data.txt"
dry_out="$(bash "$ROOT_DIR/01_filesystem_and_permissions/safe_backup.sh" --src "$TMP_DIR/src" --dest "$TMP_DIR/backups" --dry-run)"
assert_contains "$dry_out" "[dry-run]" "safe_backup dry-run"

# Create 3 older dummy archives and verify --keep 2 prunes down to 2
touch "$TMP_DIR/backups/src_20220101T000000Z.tar.gz"
touch "$TMP_DIR/backups/src_20220102T000000Z.tar.gz"
touch "$TMP_DIR/backups/src_20220103T000000Z.tar.gz"
bash "$ROOT_DIR/01_filesystem_and_permissions/safe_backup.sh" --src "$TMP_DIR/src" --dest "$TMP_DIR/backups" --keep 2 >/dev/null
archive_count="$(find "$TMP_DIR/backups" -maxdepth 1 -type f -name 'src_*.tar.gz' | wc -l | tr -d ' ')"
assert_eq "2" "$archive_count" "safe_backup retention keeps newest 2"

# 2. audit_perms.sh
perm_out="$(bash "$ROOT_DIR/01_filesystem_and_permissions/audit_perms.sh" "$TMP_DIR/src")"
assert_contains "$perm_out" "Scanned 1 files" "audit_perms scans directory"

# 3. log_summary.sh
cat > "$TMP_DIR/access.log" <<'EOF'
2023-04-01T10:00:00Z GET /api/health 200 12.5
2023-04-01T10:00:01Z GET /api/items 200 30.0
2023-04-01T10:00:02Z POST /api/items 201 45.5
2023-04-01T10:00:03Z GET /api/missing 404 8.0
EOF
log_out="$(bash "$ROOT_DIR/02_text_processing_awk_sed_jq/log_summary.sh" "$TMP_DIR/access.log")"
assert_contains "$log_out" "total=4 avg_ms=24.00 max_ms=45.50" "log_summary aggregates totals and latency"
assert_contains "$log_out" "2xx=3 4xx=1 5xx=0" "log_summary status buckets"
assert_contains "$log_out" "top_endpoint=/api/items (2)" "log_summary top endpoint"

# 4. csv_to_ndjson.sh
cat > "$TMP_DIR/users.csv" <<'EOF'
name, role
Alice , Data Engineer
Bob , ML Engineer
EOF
ndjson_out="$(bash "$ROOT_DIR/02_text_processing_awk_sed_jq/csv_to_ndjson.sh" "$TMP_DIR/users.csv")"
expected_ndjson=$'{"name":"Alice","role":"Data Engineer"}\n{"name":"Bob","role":"ML Engineer"}'
assert_eq "$expected_ndjson" "$ndjson_out" "csv_to_ndjson trims and formats NDJSON"

# 5. retry_cmd.sh
counter_file="$TMP_DIR/attempts.txt"
printf '0\n' > "$counter_file"
flaky_script="$TMP_DIR/flaky.sh"
cat > "$flaky_script" <<EOF
#!/usr/bin/env bash
n=\$(cat "$counter_file")
n=\$(( n + 1 ))
printf '%s\n' "\$n" > "$counter_file"
if (( n < 2 )); then exit 42; fi
printf 'recovered\n'
EOF
chmod +x "$flaky_script"
retry_out="$(bash "$ROOT_DIR/03_processes_signals_and_cron/retry_cmd.sh" --attempts 3 --delay 0 -- bash "$flaky_script" 2>/dev/null)"
assert_eq "recovered" "$retry_out" "retry_cmd succeeds on second attempt"

# 6. lock_run.sh
lock_dir="$TMP_DIR/job.lock"
lock_out="$(bash "$ROOT_DIR/03_processes_signals_and_cron/lock_run.sh" --lock-dir "$lock_dir" -- printf 'locked_ok')"
assert_eq "locked_ok" "$lock_out" "lock_run executes guarded command"
mkdir "$lock_dir"
set +e
bash "$ROOT_DIR/03_processes_signals_and_cron/lock_run.sh" --lock-dir "$lock_dir" -- printf 'should_skip' 2>/dev/null
busy_rc=$?
set -e
rmdir "$lock_dir"
assert_eq "75" "$busy_rc" "lock_run exits 75 when lock is busy"

# 7. check_ports.sh invalid/closed handling
set +e
closed_out="$(bash "$ROOT_DIR/04_networking_and_ssh/check_ports.sh" --timeout 1 127.0.0.1:59999)"
closed_rc=$?
set -e
assert_eq "1" "$closed_rc" "check_ports returns 1 on closed port"
assert_contains "$closed_out" "CLOSED 127.0.0.1:59999" "check_ports reports closed target"

# 8. ssh_tunnel_helper.sh dry-run
ssh_out="$(bash "$ROOT_DIR/04_networking_and_ssh/ssh_tunnel_helper.sh" --host user@bastion --local 5432 --remote db.internal:5432 --dry-run)"
assert_contains "$ssh_out" "-L 127.0.0.1:5432:db.internal:5432 user@bastion" "ssh_tunnel_helper builds safe tunnel command"

# 9. sys_snapshot.sh
snap_out="$(bash "$ROOT_DIR/05_system_diagnostics/sys_snapshot.sh" --disk-warn 100 --path "$TMP_DIR")"
assert_contains "$snap_out" "disk_used_pct=" "sys_snapshot reports disk utilization"

printf '\nSummary: %d passed, %d failed\n' "$PASS" "$FAIL"
(( FAIL == 0 ))
