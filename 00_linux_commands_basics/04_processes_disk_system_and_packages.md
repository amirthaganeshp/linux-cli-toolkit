# 00.4 · Processes, Disk Usage, System Control & Package Managers

Complete **Syntax**, **When to Use**, and **How to Use (with real output)** for processes (`top`, `htop`, `ps`, `time`, `watch`, `jobs`, `kill`), disk & OS health (`df`, `du`, `uname`, `hostname`, `systemctl`, `shutdown`, `poweroff`, `reboot`), and packages (`apt`, `dnf`, `yum`).

---

## 1. Processes, Jobs, Watch & Timing (`top`, `htop`, `ps`, `time`, `watch`, `jobs`, `kill`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`top`** | `top` (or `top \| more`) | Live CPU, load, RAM, and running tasks snapshot | Diagnose high CPU spikes, load averages, or memory hogs right away. |
| **`htop`** | `htop` | Interactive color process monitor (tree view, F9 kill, search) | Easier visual CPU/core bars, tree view (`F5`), and filtering (`F4`) than `top`. |
| **`ps`** | `ps aux` | Static point-in-time snapshot of all processes | Scriptable PID lookups (`ps aux \| grep gunicorn`). |
| **`time`** | `time <command>` | Measure real, user CPU, and kernel sys duration | Benchmark whether script slowness is CPU (`user`) or disk/network wait (`real >> user`). |
| **`watch`** | `watch -n <sec> "<cmd>"` | Re-run command periodically refreshing terminal | Watch file copy progress, queue size, or `kubectl get pods` every 2s. |
| **`jobs`** | `jobs [-l]` | List background/stopped shell jobs (`cmd &`, `Ctrl+Z`) | Check `%1`, `%2` job numbers before running `fg %1` or `bg %1`. |
| **`kill`** | `kill [-SIGNAL] <pid>` | Send termination/reload signal to PID | Graceful stop (`kill <pid>` = `SIGTERM 15`), reload (`-HUP`), or force (`-9`). |

### How to Use

```bash
# top: inspect header summary & top processes cleanly via more
$ top | more
top - 12:02:29 up 5 days, 20:20, 2 users, load average: 0.01, 0.02, 0.00
Tasks: 201 total, 2 running, 199 sleeping, 0 stopped, 0 zombie
MiB Mem : 7770.8 total, 5409.8 free, 1240.8 used, 1120.2 buff/cache

# ps aux: inspect first 10 processes
$ ps aux | more -10
USER  PID %CPU %MEM   VSZ   RSS TTY STAT START TIME COMMAND
root    1  0.0  0.1 175932 14212 ?  Ss   Jan07 0:06 /usr/lib/systemd/systemd

# time, watch, jobs, kill
$ time python etl.py
real 0m1.420s   user 0m0.810s   sys 0m0.090s

$ watch -n 2 "df -h /var/log"
$ sleep 60 &
$ jobs -l
[1]+ 4821 Running                 sleep 60 &
$ kill 10              # Send SIGTERM to PID 10 (use kill -9 ONLY if hung!)
```

---

## 2. Disk, System Info, `systemd` Services & Power (`df`, `du`, `uname`, `hostname`, `systemctl`, `shutdown`, `poweroff`, `reboot`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`df`** | `df -h` | Show mounted filesystem free/used space | Check whether `/` or `/var` hit 100% capacity (`-h` = GB/MB). |
| **`du`** | `du -sh <path>` | Show total disk usage per folder/file | Find *which* directory ate all disk space (`du -sh /var/*`). |
| **`uname`** | `uname -a` | Show kernel name, architecture (`x86_64`/`aarch64`), OS release | Verify ARM vs AMD64 architecture before pulling binaries or containers. |
| **`hostname`** | `hostname [-I]` | Show machine hostname (or `-I` local IPs) | Confirm which server/environment your SSH shell landed on! |
| **`systemctl`** | `sudo systemctl <action> <svc>` | Start, stop, restart, enable, check systemd daemons | Control `nginx`, `docker`, `postgresql`, or background watchdog units. |
| **`shutdown`** | `sudo shutdown -h +5` / `-r now` | Scheduled graceful halt or reboot notifying logged-in users | Safely reboot/halt prod hosts with a warning countdown (`-c` cancels!). |
| **`poweroff`** | `sudo poweroff` | Immediately power down the OS cleanly | Shut down VM or local hardware cleanly. |
| **`reboot`** | `sudo reboot` | Immediately restart Linux cleanly | Reboot server after kernel upgrades. |

```bash
$ df -h && du -sh /var/log/*
$ uname -a
Linux prod-node 6.8.0 #1 SMP PREEMPT_DYNAMIC x86_64 GNU/Linux
$ hostname

$ sudo systemctl status nginx --no-pager
$ sudo systemctl restart nginx
$ sudo shutdown -r +2 "Kernel update reboot"
$ sudo poweroff
$ sudo reboot
```

---

## 3. Package Management (`apt`, `dnf`, `yum`)

| Tool | Linux Family | What It Does | Common Usage (`When to Use`) |
|---|---|---|---|
| **`apt`** | Ubuntu / Debian (`deb`) | Install, update, upgrade, remove packages | `sudo apt update && sudo apt install -y jq curl htop` |
| **`dnf`** | Fedora / RHEL 8–9 / Alma / Rocky | Modern fast replacement for `yum` (`rpm`) | `sudo dnf install -y nginx` · `sudo dnf update -y` |
| **`yum`** | RHEL 7 / CentOS legacy (`rpm`) | Classic Red Hat package manager | `sudo yum -y install net-tools` (gives `netstat`, `arp`, `ifconfig`!) |
