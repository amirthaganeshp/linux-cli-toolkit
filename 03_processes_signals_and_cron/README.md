# 03 · Processes, Signals (`SIGTERM`/`SIGKILL`), Retries & Cron Locks

Keep scheduled jobs idempotent using exponential backoff (`retry_cmd.sh`) and atomic directory locks (`lock_run.sh` + `trap` cleanup).

## Guides & Scripts
- **[01_signals_backoff_and_atomic_locks.md](01_signals_backoff_and_atomic_locks.md)** — How `SIGTERM (15)` vs `SIGKILL (9)` works, exponential backoff retries, and why `mkdir` lockdirs + `trap` beat naive PID files.
- Scripts: [retry_cmd.sh](retry_cmd.sh) · [lock_run.sh](lock_run.sh)
