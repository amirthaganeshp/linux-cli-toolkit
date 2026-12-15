# 01.1 · Permissions (`chmod`), `find -print0` & `tar` Backups

## What They Mean & Why We Need Them
Mistakes on Linux filesystems happen when people set overly open `chmod 777` permissions (security risk!) or loop `for f in $(find ...)` over files with spaces (`"my report.txt"` splits into two broken paths!). Using **octal least-privilege bits (`0750`/`0640`)** and **NUL-delimited `find -print0`** makes ops scripts bulletproof.

---

## 1. Visual `rwx` Octal Anatomy & Safe Pipeline

```text
chmod 0750 deploy.sh
  ├── 7 (4+2+1 = rwx) ─▶ Owner (User) can Read, Write, Execute
  ├── 5 (4+0+1 = r-x) ─▶ Group can Read & Execute
  └── 0 (0+0+0 = ---) ─▶ Others blocked completely!
```

```mermaid
flowchart LR
  Src["Source Folder /var/app"] --> Tar["tar -czf backup_YYYYMMDD.tar.gz"]
  Tar --> Check{"Verify exit code 0"}
  Check -- Success --> Prune["Rotate: remove backups older than N days"]
```

| Pattern | Broken Naive Version | Safe Production Version (`audit_perms.sh` / `safe_backup.sh`) |
|---|---|---|
| **Handle spaces in filenames** | `for f in $(find .)` (splits spaces!) | `find . -type f -print0 \| while IFS= read -r -d '' f; do ...` |
| **Find world-writable files** | Manual `ls -l` scanning | `find /path -xdev -perm -0002 -print0` |
| **Compress + extract backups** | Copy raw directory manually | `tar -czf out.tar.gz dir/` (`-xzf` extracts cleanly) |
