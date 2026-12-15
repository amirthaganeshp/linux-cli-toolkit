# 03.1 · Process Signals, Exponential Backoff & Atomic `mkdir` Locks

## What They Mean & Why We Need Them
If a cron job runs every 5 minutes but one slow batch takes 8 minutes, two instances overlap and corrupt shared output! Similarly, hammering a flaky API every 0ms keeps it crushed. **Atomic `mkdir` locks** (`POSIX` guarantees `mkdir` is atomic!) prevent overlapping runs, **`trap` cleanup** removes locks on exit, and **exponential backoff** spaces retries cleanly (`1s → 2s → 4s`).

---

## 1. Signals & Atomic Cron Lock Flow

```mermaid
flowchart LR
  Cron["Cron Starts Job"] --> Mkdir{"mkdir /tmp/job.locklink"}
  Mkdir -- Already exists --> Exit["Exit 0 cleanly (Skip overlap!)"]
  Mkdir -- Created! --> Trap["Register: trap 'rmdir lockdir' EXIT INT TERM"]
  Trap --> Run["Run payload (cleanup runs even on Ctrl+C / SIGTERM!)"]
```

| Signal | Number | Can Be Caught by `trap`? | Use Case |
|---|---|---|---|
| **`SIGTERM`** | `15` | **Yes!** | Graceful shutdown: flush buffers, remove lock, exit cleanly |
| **`SIGINT`** | `2` | **Yes!** | Interactive `Ctrl+C` terminal interrupt |
| **`SIGKILL`** | `9` | **No** (Kernel terminates instantly!) | Last-resort kill on frozen processes (skips `trap` cleanup!) |
