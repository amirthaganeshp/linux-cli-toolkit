# 05.1 · Disk (`df`/`du`), Memory (`free -m`) & CPU Load Diagnostics

## What They Mean & Why We Need Them
Linux uses unused RAM as filesystem **page cache (`buff/cache`)** and releases it automatically when apps need memory—so misreading low `"free"` as an out-of-memory crisis causes false alarms! Look at **`available`** in `free -m`, combine `df -h` + `du -sh` for full disks, and compare `uptime` load averages against CPU core count (`nproc`).

---

## 1. Visual Triage Flow

```mermaid
flowchart LR
  Slow["Server Slow / Failing"] --> DF["1. df -h (Disk > 90%?)"]
  DF --> DU["du -sh /var/* (Find bloated log dir!)"]
  Slow --> Mem["2. free -m (Check 'available' MB, NOT 'free'!)"]
  Slow --> CPU["3. uptime & nproc (Load > nproc = CPU queue!)"]
```
