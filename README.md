# Linux Foundation & Toolkit — Visual Reference & Portable Operations Scripts

Visually explained, segmented Linux guides paired with `shellcheck`-clean scripts for backups, `awk`/`sed`/`grep`/`jq` pipelines, atomic cron locks, SSH tunnels, and system health diagnostics.

**Live Interactive Visual Lab:** https://amirthaganeshp.github.io/linux-cli-toolkit/

---

## Segmented Curriculum (Visual `.md` Guides + Tested Scripts)

| Module | Topic Guides (`.md`) | Scripts |
|---|---|---|
| [`00_linux_commands_basics/`](00_linux_commands_basics/README.md) | [Core Linux Commands Cheat Sheet & Sandbox](00_linux_commands_basics/README.md) | [cli_basics_walkthrough.sh](00_linux_commands_basics/cli_basics_walkthrough.sh) |
| [`01_filesystem_and_permissions/`](01_filesystem_and_permissions/README.md) | [01 Permissions (`chmod`), `find -print0` & `tar` Backups](01_filesystem_and_permissions/01_permissions_backups_and_find.md) | [safe_backup.sh](01_filesystem_and_permissions/safe_backup.sh), [audit_perms.sh](01_filesystem_and_permissions/audit_perms.sh) |
| [`02_text_processing_awk_sed_jq/`](02_text_processing_awk_sed_jq/README.md) | [01 Streaming Pipelines: `grep`, `awk`, `sed` & `jq`](02_text_processing_awk_sed_jq/01_grep_awk_sed_and_csv_ndjson.md) | [log_summary.sh](02_text_processing_awk_sed_jq/log_summary.sh), [csv_to_ndjson.sh](02_text_processing_awk_sed_jq/csv_to_ndjson.sh) |
| [`03_processes_signals_and_cron/`](03_processes_signals_and_cron/README.md) | [01 Process Signals, Backoff & Atomic `mkdir` Locks](03_processes_signals_and_cron/01_signals_backoff_and_atomic_locks.md) | [retry_cmd.sh](03_processes_signals_and_cron/retry_cmd.sh), [lock_run.sh](03_processes_signals_and_cron/lock_run.sh) |
| [`04_networking_and_ssh/`](04_networking_and_ssh/README.md) | [01 Listening Ports (`ss`), `curl` & SSH Tunnels](04_networking_and_ssh/01_ports_curl_and_ssh_tunnels.md) | [check_ports.sh](04_networking_and_ssh/check_ports.sh), [ssh_tunnel_helper.sh](04_networking_and_ssh/ssh_tunnel_helper.sh) |
| [`05_system_diagnostics/`](05_system_diagnostics/README.md) | [01 Disk (`df`/`du`), Memory (`free`) & CPU Load](05_system_diagnostics/01_disk_memory_load_thresholds.md) | [sys_snapshot.sh](05_system_diagnostics/sys_snapshot.sh) |

---

## Running Tests

```bash
bash tests/run_tests.sh
```
