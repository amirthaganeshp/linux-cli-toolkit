# 02.1 · Streaming Pipelines with `grep`, `awk`, `sed` & `jq`

## What They Mean & Why We Need Them
Loading a 10 GB log file into Python `readlines()` or a GUI editor crashes RAM. UNIX filters process streams **one line at a time (`O(1)` memory)** so chaining `grep | awk | sort -nr` inspects multi-gigabyte logs in seconds!

---

## 1. Visual Role of Each Filter Tool

```mermaid
flowchart LR
  Log["access.log (Stream)"] --> Grep["1. grep -E '500|502' (Filter matching lines)"]
  Grep --> Sed["2. sed 's/token=[^ ]*/token=***' (Mask/Replace)"]
  Sed --> Awk["3. awk '{cnt[$3]++} END{...}' (Aggregate columns)"]
  Awk --> Sort["4. sort -rn | head -n 10 (Top 10 failing endpoints)"]
```

| Tool | Primary Job | Signature Example |
|---|---|---|
| **`grep -rnE`** | Filter lines matching regex | `grep -rnE "ERROR\|500" /var/log/app` |
| **`sed`** | Stream search-and-replace | `sed -E 's/http:/https:/g' app.conf` |
| **`awk`** | Split columns (`$1, $2...`) & aggregate | `awk -F',' 'NR>1 {sum+=$3} END{print sum}'` (`log_summary.sh`) |
| **`jq`** | Parse, filter, and emit JSON cleanly | `jq -r '.items[] \| [.id, .status] \| @csv' payload.json` |
