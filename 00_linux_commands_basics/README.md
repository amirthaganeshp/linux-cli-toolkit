# 00 · Linux Filesystem Anatomy & Basic Commands Demo

Start here before `01_filesystem_and_permissions`. This guide explains how Linux organizes files and commands, documents every essential command (`pwd`, `ls`, `cd`, `mkdir`, `cp`, `mv`, `rm`, `cat`, `head`, `tail`, `grep`, `find`, `chmod`, `tar`), includes dummy files in `demo_sandbox/`, and provides a runnable script (`cli_basics_walkthrough.sh`) that demonstrates what happens step by step when you run each command.

---

## 1. Anatomy of Linux & a Shell Command

### Linux Filesystem Hierarchy
```text
/
├── bin/ , usr/bin/   # User binaries (ls, cp, grep, python)
├── etc/              # System configuration files
├── home/<user>/      # Personal user files
├── tmp/              # Temporary scratch files (cleared on reboot)
└── var/log/          # System & application log files
```

### Anatomy of a Command
```text
grep  -rn  "ERROR"  ./demo_sandbox/logs/
 │     │      │              │
 │     │      │              └── Target path (argument)
 │     │      └── Pattern (argument)
 │     └── Flags / options (-r recursive, -n line numbers)
 └── Command / executable
```

Every process also has **3 standard streams**: `0` (`stdin` keyboard/input), `1` (`stdout` normal output), and `2` (`stderr` errors). You connect commands with **pipes (`|`)** and redirect output with **`>`** (overwrite) or **`>>`** (append).

---

## 2. Core Commands Reference (With Dummy-Folder Examples)

### Navigation & Inspection
| Command | What It Does | Example |
|---|---|---|
| `pwd` | Print working directory | `pwd` → `/home/user/linux-cli-toolkit` |
| `ls` | List files & permissions | `ls -lah demo_sandbox/` |
| `cd` | Change directory (`cd -` goes back) | `cd demo_sandbox` |
| `cat` | Print entire file contents | `cat demo_sandbox/notes.txt` |
| `head` / `tail` | First / last `N` lines | `head -n 2 demo_sandbox/logs/app.log` |
| `wc` | Count lines (`-l`), words (`-w`), bytes (`-c`) | `wc -l demo_sandbox/logs/app.log` |

### Creating, Copying, Moving & Deleting Files
| Command | What It Does | Example |
|---|---|---|
| `mkdir` | Create folders (`-p` creates parents) | `mkdir -p work/archive/2023` |
| `touch` | Create empty file or update timestamp | `touch work/notes.txt` |
| `cp` | Copy files or folders (`-r` recursive) | `cp demo_sandbox/notes.txt work/notes_copy.txt` |
| `mv` | Move or rename file/folder | `mv work/notes_copy.txt work/renamed.txt` |
| `rm` | Delete file (`-r` folder; be careful!) | `rm -f work/renamed.txt` |
| `chmod` | Change permissions (`750`, `+x`) | `chmod +x deploy.sh` |

### Searching, Pipes & Archives
| Command | What It Does | Example |
|---|---|---|
| `grep` | Search text (`-r` recursive, `-n` line num, `-i` ignore case) | `grep -rn "ERROR" demo_sandbox/` |
| `find` | Find files by name/type/size/age | `find demo_sandbox -type f -name "*.log"` |
| `sort` / `uniq` | Sort lines & count unique values | `sort app.log \| uniq -c \| sort -nr` |
| `awk` / `sed` | Extract columns / stream-replace text | `awk '{print $1, $2}' app.log` |
| `tar` | Bundle & compress (`.tar.gz`) | `tar -czf logs.tar.gz -C demo_sandbox logs` |
| `df` / `du` | Check free disk / directory sizes | `df -h && du -sh demo_sandbox/*` |

---

## 3. Dummy Files & What Happens When You Execute Them

Look inside [demo_sandbox/](demo_sandbox):
- [demo_sandbox/notes.txt](demo_sandbox/notes.txt)
- [demo_sandbox/logs/app.log](demo_sandbox/logs/app.log)
- [demo_sandbox/data/users.csv](demo_sandbox/data/users.csv)

Run the demo script (it copies `demo_sandbox/` into a temporary folder so your repo stays clean, executes `mkdir`, `cp`, `mv`, `rm`, `ls`, `cat`, `head`, `grep`, `find`, `sort | uniq -c`, and `tar`, and prints **before/after** results):

```bash
bash 00_linux_commands_basics/cli_basics_walkthrough.sh --dir .
```
