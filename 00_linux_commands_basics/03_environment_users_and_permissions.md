# 00.3 · Environment Variables, Shell Help, Users & Permissions

Complete **Syntax**, **When to Use**, and **How to Use (with real output)** for environment variables (`env`, `export`, `printenv`, `source`), shell productivity (`which`, `history`, `man`, `alias`, `unalias`, `cal`), user administration (`sudo`, `su`, `whoami`, `useradd`, `userdel`, `passwd`), and permissions (`chmod`, `chown`).

---

## 1. Environment Variables & Current-Shell Reload (`env`, `export`, `printenv`, `source`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`env`** | `env` | Print all exported environment variables | Debug `$PATH`, `LANG`, `HOME`, or proxy vars inside containers/CI. |
| **`export`** | `export VAR="value"` | Set & expose variable to child processes | Configure `WEB_PAGE`, `DATABASE_URL`, or `APP_ENV` for downstream scripts. |
| **`printenv`** | `printenv <VAR_NAME>` | Print the value of one specific env var | Cleanly read a single variable cleanly in scripts (`printenv HOSTNAME`). |
| **`source`** | `source <script.sh>` (`. <script.sh>`) | Execute file **inside current shell** | Apply `.bashrc` or `.env` exports immediately without spawning a subshell! |

### How to Use (From Red Hat Cheat Sheet Examples)

```bash
# env piped to more: inspect active environment variables cleanly
$ env | more
LANG=en_US.UTF-8
HOSTNAME=localhost.localdomain
USER=reselbob
HOME=/home/reselbob

# export & echo: set variable and verify
$ export WEB_PAGE="https://www.redhat.com/en"
$ echo $WEB_PAGE
https://www.redhat.com/en

# printenv: print one environment variable
$ printenv HOSTNAME
localhost.localdomain

# source: running ./script.sh creates a subshell that loses variables on exit;
# sourcing applies exports directly into your current terminal!
$ cat <<EOF > new_vars.sh
#!/bin/bash
export ALT_USER=barry
EOF
$ source ./new_vars.sh
$ echo $ALT_USER
barry
```

---

## 2. Executable Lookup, Manuals, History & Shortcuts (`which`, `man`, `history`, `alias`, `unalias`, `cal`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`which`** | `which <command>` | Print full executable path in `$PATH` | Check which Python/Node/binary version runs when you type a command. |
| **`man`** | `man <command>` | Open full offline manual pages | Look up exact flags (`q` quits, `/flag` searches inside `man`). |
| **`history`** | `history [N]` | Show previously run commands | Recover long commands from earlier (`!<number>` re-runs that command; `Ctrl+R` searches!). |
| **`alias`** | `alias name='cmd'` | Create short command shortcut | Save typing long safe flags (`alias ll='ls -lah'`, `alias rm='rm -i'`). |
| **`unalias`** | `unalias <name>` | Remove a defined alias (`-a` removes all) | Temporarily or permanently undo an alias overriding a standard binary. |
| **`cal`** | `cal [month year]` | Display calendar in terminal | Quick date/day-of-week check (`cal 12 2026` or `cal -y`). |

```bash
$ which clear
/usr/bin/clear

$ man cp
$ history 10
$ alias ll='ls -lhA'
$ unalias ll
$ cal
```

---

## 3. Users, Privilege Escalation & File Ownership (`sudo`, `su`, `whoami`, `useradd`, `userdel`, `passwd`, `chmod`, `chown`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`whoami`** | `whoami` | Print current effective username | Check whether terminal is running as `root` vs regular user (`jerryr`). |
| **`sudo`** | `sudo <command>` | Run single command with admin/root privileges (logged!) | Install packages, edit `/etc/`, restart services while staying least-privilege. |
| **`su`** | `su - <username>` | Switch into another user account (`-` loads target's login env) | Test permissions as service account (`su - postgres`). |
| **`useradd`** | `sudo useradd [-m -s /bin/bash] <user>` | Create a new user account | Provision service accounts or teammate logins (`-m` creates `/home/<user>`). |
| **`passwd`** | `passwd [username]` | Set or change user password | Change own password or (`sudo passwd bob`) set password for a new account. |
| **`userdel`** | `sudo userdel [-r] <user>` | Delete user account (`-r` deletes `/home` + mail) | Cleanly decommission departing users or temporary accounts. |
| **`chmod`** | `chmod <mode> <path>` | Change Read/Write/Execute permissions | Make scripts runnable (`chmod +x`) or lock secrets (`chmod 600 ~/.ssh/id_ed25519`). |
| **`chown`** | `sudo chown [-R] user:group <path>` | Change owning user & group | Fix "Permission Denied" after root created files inside `/srv/app`. |

```bash
$ whoami
jerryr

$ sudo useradd -m -s /bin/bash deploy_bot
$ sudo passwd deploy_bot
$ sudo chown -R deploy_bot:deploy_bot /opt/webapp
$ chmod 0750 /opt/webapp/start.sh
$ su - deploy_bot
$ sudo userdel -r temp_guest
```
