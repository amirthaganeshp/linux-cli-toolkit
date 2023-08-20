# Linux CLI Commands Basics

Quick-reference guide to core Linux shell commands used in day-to-day engineering, debugging, and the scripts in this toolkit.

## 1. Navigation & File Inspection

| Command | Example | Purpose |
|---|---|---|
| `pwd` | `pwd` | Print current working directory |
| `ls` | `ls -lah` | List files (`-l` long, `-a` hidden, `-h` human sizes) |
| `cd` | `cd /var/log` / `cd -` | Change directory (`-` jumps to previous dir) |
| `tree` | `tree -L 2` | Visualize directory tree up to depth 2 |
| `file` | `file archive.tar.gz` | Detect file type from header bytes |
| `stat` | `stat app.log` | Show size, permissions, inode, and timestamps |
| `cat` / `less` | `less +F app.log` | View file (`+F` follows live appends) |
| `head` / `tail` | `tail -n 50 -f app.log` | Inspect first/last lines or stream new lines |

## 2. File Operations & Permissions

| Command | Example | Purpose |
|---|---|---|
| `mkdir` | `mkdir -p src/logs` | Create nested directories safely |
| `cp` | `cp -r src/ backup/` | Copy files or directories recursively |
| `mv` | `mv old.txt new.txt` | Rename or move files/directories |
| `rm` | `rm -rf build/` | Remove files/directories (use with caution) |
| `ln` | `ln -s /opt/app/bin/cli /usr/local/bin/cli` | Create symbolic link |
| `chmod` | `chmod 750 deploy.sh` / `chmod +x run.sh` | Change permissions (octal or symbolic) |
| `chown` | `chown -R appuser:appgroup /var/lib/app` | Change file owner and group |

## 3. Search, Text Processing & Pipes

| Command | Example | Purpose |
|---|---|---|
| `find` | `find . -type f -name '*.log' -mtime +7` | Locate files by name, type, size, or age |
| `grep` | `grep -rnE "ERROR\|WARN" logs/` | Recursive extended-regex text search |
| `wc` | `wc -l access.log` | Count lines (`-l`), words (`-w`), or bytes (`-c`) |
| `sort` / `uniq` | `sort access.log \| uniq -c \| sort -nr` | Frequency counts sorted descending |
| `cut` | `cut -d',' -f1,3 users.csv` | Extract delimited columns |
| `awk` | `awk '$4 >= 500 {print $1, $3}' access.log` | Filter & aggregate structured columns |
| `sed` | `sed -n '1,20p' config.conf` | Stream-edit or slice line ranges |
| `jq` | `jq '.items[] \| {id, status}' data.json` | Query and reshape JSON |
| `xargs` | `find . -name '*.tmp' -print0 \| xargs -0 rm -f` | Safely pass null-delimited paths to commands |

## 4. Processes, Disk & System Health

| Command | Example | Purpose |
|---|---|---|
| `ps` | `ps aux \| grep python` | Snapshot running processes |
| `pgrep` / `pkill` | `pgrep -fa uvicorn` | Find/signal processes by pattern |
| `kill` | `kill -TERM 1234` / `kill -9 1234` | Graceful stop (`TERM`) vs force kill (`KILL`) |
| `top` / `htop` | `top -o %CPU` | Live CPU/memory process monitor |
| `df` | `df -h` | Filesystem disk free space |
| `du` | `du -sh * \| sort -h` | Directory sizes sorted human-readably |
| `free` | `free -h` | RAM and swap usage |
| `uptime` | `uptime` | Uptime and 1/5/15-min load averages |

## 5. Networking & Archives

| Command | Example | Purpose |
|---|---|---|
| `ss` | `ss -tulpn` | List listening TCP/UDP sockets & PIDs |
| `curl` | `curl -fsS -I https://example.com` | HTTP status/headers check (`-f` fails on 4xx/5xx) |
| `dig` / `nslookup` | `dig +short github.com` | DNS resolution lookup |
| `ssh` / `scp` | `scp -i ~/.ssh/key file.tar.gz user@host:/tmp/` | Remote shell & encrypted file copy |
| `tar` | `tar -czf out.tar.gz src/` / `tar -xzf out.tar.gz` | Create or extract `.tar.gz` archives |

## Runnable Walkthrough

```bash
bash 00_linux_commands_basics/cli_basics_walkthrough.sh --dir .
```
