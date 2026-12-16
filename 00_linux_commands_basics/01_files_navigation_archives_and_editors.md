# 00.1 · Files, Navigation, Search, Archives & Editors

Complete quick reference with **Syntax**, **When to Use**, and **How to Use (with real output)** for directory navigation, file search, file manipulation, compression, and terminal editors.

---

## 1. Navigation & File Discovery (`ls`, `pwd`, `cd`, `locate`, `find`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`ls`** | `ls [options] [path]` | List directory contents | Inspect files, permissions (`-l`), hidden files (`-a`), and human sizes (`-h`). |
| **`pwd`** | `pwd` | Show current directory path | Confirm exact working directory before running `rm`, `mv`, or relative paths. |
| **`cd`** | `cd <dir>` | Change working directory | Move into project folders (`cd -` returns to previous dir; `cd ~/` goes home). |
| **`locate`** | `locate <pattern>` | Instant database filename search | Find files across the entire OS in milliseconds (uses updatedb index). |
| **`find`** | `find <dir> [criteria]` | Live recursive directory search | Search real-time by `-name`, `-type`, size (`-size`), or age (`-mtime`). |

### How to Use (`ls`, `pwd`, `cd`, `locate`, `find`)

```bash
# pwd & cd: check location, move home, or hop back
$ pwd
/home/guest
$ cd ~/ && cd -

# ls: list files including hidden .secrets/.env with permissions & sizes
$ ls -la
total 4
drwxrwxr-x. 5 guest guest 60 Jan 12 11:36 .
drwxr-xr-x. 3 guest guest 68 Jan 12 11:33 ..
drwxrwxr-x. 2 guest guest 25 Jan 12 11:37 docs
-rw-rw-r--. 1 guest guest 15 Jan 12 11:36 .secrets

# ls inside a specific directory
$ ls -l docs
total 4
-rw-rw-r--. 1 guest guest 49 Jan 12 11:37 hithere.txt

# locate: instant DB-indexed lookup (run `sudo updatedb` if newly created)
$ locate nginx.conf
/etc/nginx/nginx.conf

# find: live search across / starting from root with sudo (or target project dir)
$ sudo find / -name hostname
/etc/hostname
/usr/bin/hostname

# find: search logs larger than 10MB safely (space-safe -print0)
$ find /var/log -type f -name "*.log" -size +10M
```

---

## 2. File & Directory Operations (`mkdir`, `rmdir`, `rm`, `cp`, `mv`, `touch`, `file`, `ln`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`mkdir`** | `mkdir [-p] <dir>` | Create new directory | Make workspace dirs (`-p` creates nested parents without errors). |
| **`rmdir`** | `rmdir <empty_dir>` | Remove an **empty** directory | Safely delete a folder *only* if completely empty (won't erase accidental files!). |
| **`rm`** | `rm [-r] [-f] <target>` | Delete files or directories | Delete unwanted files (`-r` recursive folder, `-f` no prompt—double-check path!). |
| **`cp`** | `cp [-r/-a] <src> <dst>` | Copy files or directories | Duplicate configs before editing (`-a` preserves perms & subdirs). |
| **`mv`** | `mv <src> <dst>` | Move or rename files/folders | Rename a file in place OR relocate files/dirs cleanly. |
| **`touch`** | `touch <file>` | Create empty file or refresh mtime | Create placeholder files/markers or update modification timestamps. |
| **`file`** | `file <path>` | Detect true file type via magic bytes | Check whether a mystery file is ASCII text, gzip, PNG, or ELF binary (even without extension!). |
| **`ln`** | `ln -s <target> <link>` | Create symbolic (soft) or hard links | Point `/app/current` cleanly to versioned release `/app/releases/v2`. |

### How to Use

```bash
# mkdir: create single or nested directories
$ mkdir ~/documents
$ mkdir -p ./app/logs/archive

# touch & file: create a file and verify its content type
$ touch helloworld.txt
$ file /bin/bash
/bin/bash: ELF 64-bit LSB pie executable, x86-64

# cp: back up a file and inspect contents
$ cp helloworld.txt helloworld.bak
$ cat helloworld.bak
Hello World!

# mv: rename directory or file cleanly
$ mv ./documents ./docs-bak
$ mv ./docs-bak/hithere.txt ./docs-bak/new_hithere.txt

# ln: create symbolic link (target first, link name second!)
$ ln -s /opt/releases/v2.1 /opt/current

# rmdir vs rm: safe empty dir removal vs recursive deletion
$ rmdir ./empty_scratch
$ rm hithere.txt
$ rm -rf ./documents
```

---

## 3. Archives & Compression (`zip`, `unzip`, `tar`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`zip`** | `zip -r <out.zip> <src>` | Bundle & compress into `.zip` | Share archives with Windows/macOS teammates or Lambda uploads. |
| **`unzip`** | `unzip <in.zip> [-d dir]` | Extract `.zip` archive | Unpack downloaded `.zip` releases cleanly (`-d` sets destination dir). |
| **`tar`** | `tar [options] <archive> <src>` | Bundle & gzip/extract UNIX `.tar.gz` | Linux backups preserving full file permissions & symlinks. |

### How to Use

```bash
# tar: compress directory (-c create, -v verbose, -z gzip, -f filename)
$ tar -cvzf docs.tar.gz documents/
documents/
documents/1.txt
documents/2.txt

# tar: extract into target folder (-x extract, -C change directory)
$ tar -xvf docs.tar.gz -C ./new-docs

# zip & unzip
$ zip -r bundle.zip ./docs
$ unzip bundle.zip -d ./restored_docs
```

---

## 4. Terminal Text Editors (`nano`, `vi`, `jed`)

| Editor | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`nano`** | `nano <file>` | Beginner-friendly editor with bottom shortcut bar (`^O` Save, `^X` Exit) | Quick config edits on Ubuntu/Debian servers. |
| **`vi`** | `vi <file>` | Modal editor pre-installed on nearly *every* Linux/container (`i` Insert, `Esc :wq` Save/Quit, `Esc :q!` Quit without saving) | Minimal Docker containers or rescue shells lacking `nano`. |
| **`jed`** | `jed <file>` | Fast lightweight S-Lang terminal editor with drop-down menus (`F10`) & syntax highlighting | Multi-file terminal editing with Emacs/CUA keybindings (`Ctrl+X Ctrl+S` save, `Ctrl+X Ctrl+C` quit). |

```bash
$ nano /etc/hosts        # Ctrl+O Enter saves, Ctrl+X exits
$ vi deploy.sh           # Press 'i' to type -> Esc -> :wq Enter to save & quit
$ jed config.ini         # Lightweight menu-driven terminal editor
```
