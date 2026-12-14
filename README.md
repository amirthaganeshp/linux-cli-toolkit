# Linux CLI Toolkit

Portable, `shellcheck`-clean Bash utilities for filesystem backups, log/CSV text pipelines, process retry wrappers, network readiness checks, and system diagnostics.

**Live Interactive Visual Lab:** https://amirthaganeshp.github.io/linux-cli-toolkit/

## Modules

| Module | Scripts | Focus |
|---|---|---|
| `00_linux_commands_basics` | [README.md](00_linux_commands_basics/README.md), [cli_basics_walkthrough.sh](00_linux_commands_basics/cli_basics_walkthrough.sh) | Core Linux commands cheat sheet (`ls`, `find`, `grep`, `awk`, `ps`, `df`, `ss`, `tar`) + walkthrough |
| `01_filesystem_and_permissions` | [safe_backup.sh](01_filesystem_and_permissions/safe_backup.sh), [audit_perms.sh](01_filesystem_and_permissions/audit_perms.sh) | `tar` backups with retention pruning, `find -print0` permission audits |
| `02_text_processing_awk_sed_jq` | [log_summary.sh](02_text_processing_awk_sed_jq/log_summary.sh), [csv_to_ndjson.sh](02_text_processing_awk_sed_jq/csv_to_ndjson.sh) | Access-log aggregation and CSV-to-NDJSON streaming via `awk` |
| `03_processes_signals_and_cron` | [retry_cmd.sh](03_processes_signals_and_cron/retry_cmd.sh), [lock_run.sh](03_processes_signals_and_cron/lock_run.sh) | Exponential backoff retry wrapper, atomic `mkdir` cron locking & traps |
| `04_networking_and_ssh` | [check_ports.sh](04_networking_and_ssh/check_ports.sh), [ssh_tunnel_helper.sh](04_networking_and_ssh/ssh_tunnel_helper.sh) | TCP readiness probes and safe SSH `-N -L` tunnel builder |
| `05_system_diagnostics` | [sys_snapshot.sh](05_system_diagnostics/sys_snapshot.sh) | Portable disk/memory/load snapshot with threshold exit codes |

## Running Tests

```bash
bash tests/run_tests.sh
```
