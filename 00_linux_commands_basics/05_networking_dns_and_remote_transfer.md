# 00.5 · Networking, DNS Diagnostics, HTTP Transfer & SSH/File Sync

Complete **Syntax**, **When to Use**, and **How to Use (with real output)** for connectivity & ports (`ping`, `ip`, `netstat`, `traceroute`), DNS lookups (`nslookup`, `dig`), HTTP downloads (`wget`, `curl`), and SSH/file synchronization (`ssh`, `scp`, `rsync`).

---

## 1. Connectivity, Interfaces, Ports & Packet Path (`ping`, `ip`, `netstat`, `traceroute`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`ping`** | `ping -c 4 <host>` | Send ICMP echo packets & check RTT latency | Verify host reachability & packet loss before debugging app code (`-c 4` stops after 4!). |
| **`ip`** | `ip addr` / `ip route` | Inspect/manage network interfaces & routing tables | Check local IP (`192.168.86.34`), interface state (`UP`/`DOWN`), and default gateway. |
| **`netstat`** | `sudo netstat -anp \| grep tcp` | Show active TCP/UDP connections, listening ports & PIDs | Find what port/process is listening (`net-tools` package; modern built-in equivalent is `ss -tulpn`). |
| **`traceroute`** | `traceroute <host>` | Print every router hop & latency along path to destination | Diagnose *which hop* drops packets or spikes latency across networks. |

### How to Use (Includes Red Hat Cheat Sheet `ip addr` & `netstat` Outputs)

```bash
# ping: stop after 4 packets
$ ping -c 4 8.8.8.8

# ip addr: list interfaces and IPv4/IPv6 addresses
$ ip addr
1: lo: <LOOPBACK,UP,LOWER_UP> ... inet 127.0.0.1/8 scope host lo
2: enp0s3: <BROADCAST,MULTICAST,UP,LOWER_UP> ... inet 192.168.86.34/24

# netstat: show listening TCP sockets + owning process ID
$ sudo netstat -anp | grep tcp
tcp   0   0 0.0.0.0:22    0.0.0.0:*   LISTEN   1084/sshd
tcp   0   0 127.0.0.1:631 0.0.0.0:*   LISTEN   1087/cupsd

# traceroute: inspect hops to target domain
$ traceroute example.com
```

---

## 2. DNS Record Diagnostics (`nslookup`, `dig`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`nslookup`** | `nslookup <domain> [dns_server]` | Simple DNS IP lookup (available on Linux & Windows!) | Quickly verify whether `api.example.com` resolves to the right IP or if local DNS failed. |
| **`dig`** | `dig <domain> [A\|MX\|TXT\|+short]` | Detailed authoritative DNS response & TTL query | Debug propagating DNS records, TXT verification records, CNAME chains, and exact TTLs. |

```bash
$ nslookup github.com 8.8.8.8
$ dig example.com +short
$ dig example.com MX
```

---

## 3. HTTP Transfers & Remote SSH / File Sync (`wget`, `curl`, `ssh`, `scp`, `rsync`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`wget`** | `wget [-O file] <url>` | Non-interactive HTTP/HTTPS/FTP downloader (auto-retries, recursive mirrors `-r`) | Download binary releases/datasets straight onto headless servers (`-c` resumes broken transfers!). |
| **`curl`** | `curl [opts] <url>` | Flexible HTTP/REST client (`GET`, `POST`, headers, auth, `-i`, `-sSf`, `-o`) | Test REST APIs, check HTTP status codes in CI, upload JSON/text payloads. |
| **`ssh`** | `ssh [user@]<host>` | Encrypted remote terminal shell (or `-L` local tunnel) | Log into Linux VMs securely (`ssh 192.168.86.11` — Windows users often use Git Bash `ssh.exe`, PuTTY, or WinSCP). |
| **`scp`** | `scp [-r] <src> <user@host:dst>` | Encrypted one-shot file/directory copy over SSH | Quickly push/pull single files or folders over SSH. |
| **`rsync`** | `rsync -avz --progress <src> <dst>` | **Delta-only** resumable sync (copies *only changed bytes/files*!) | Transfer gigabytes of logs, datasets, or backups across servers fast (`--delete` mirrors cleanly). |

### How to Use

```bash
# curl GET saving to file (-o) & POST uploading file/header (-X -H -d)
$ curl https://developers.redhat.com/articles/2022/01/11/5-design-principles-microservices -o article.html
$ curl -X POST -H "Content-Type: text/plain" -d "data.txt" https://example.com/api/data

# wget: download remote webpage or dataset cleanly
$ wget https://developers.redhat.com/articles/2022/01/11/5-design-principles-microservices -O article.html

# ssh remote login & scp file copy
$ ssh 192.168.86.11
$ scp ./backup.tar.gz ops@192.168.86.11:/srv/backups/

# rsync: transfer ONLY modified deltas (-a archive, -v verbose, -z compress)
$ rsync -avz --progress ./dist/ ops@192.168.86.11:/var/www/app/
```
