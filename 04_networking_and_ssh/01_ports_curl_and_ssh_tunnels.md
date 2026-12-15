# 04.1 · Port Diagnostics (`ss`), TCP Readiness & SSH Tunnels

## What They Mean & Why We Need Them
Exposing Postgres (`5432`) or Redis (`6379`) to the public internet invites immediate brute-force attacks. **SSH Local Port Forwarding (`-L`)** opens an encrypted tunnel through a bastion host so your laptop connects to `localhost:15432` and talks safely to a private VPC database!

---

## 1. Visual SSH Local Tunnel (`ssh -N -L 15432:db.internal:5432 bastion`)

```text
Your Laptop                    Bastion Host (SSH)               Private DB (No Public IP)
localhost:15432 ───[SSH Tunnel]──▶ bastion:22 ───[Private VPC]──▶ db.internal:5432
```

| Command | Flags Explained | Use Case |
|---|---|---|
| **`ss -tulpn`** | `-t` TCP, `-u` UDP, `-l` listening, `-p` process PID, `-n` numeric ports | Check what service occupies port `8080` or `5432` |
| **`ssh -N -L lport:host:rport user@bastion`** | `-N` do not open remote shell; `-L` bind local forward port | Encrypted database / admin UI access without public exposure |
| **`curl -sSfI https://...`** | `-s` silent, `-S` show errors, `-f` non-zero on HTTP 4xx/5xx, `-I` headers | CI/CD health checks (`check_ports.sh`) |
