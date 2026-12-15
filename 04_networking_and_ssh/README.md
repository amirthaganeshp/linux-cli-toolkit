# 04 · Networking Probes, Listening Ports & SSH Tunnels

Debug open TCP ports (`ss -tulpn`), automate TCP readiness checks (`check_ports.sh`), and forward private database ports securely through bastions (`ssh -N -L`).

## Guides & Scripts
- **[01_ports_curl_and_ssh_tunnels.md](01_ports_curl_and_ssh_tunnels.md)** — Visual SSH local `-L` tunnel architecture, `ss` port flags decoded, and `curl` / TCP readiness checks.
- Scripts: [check_ports.sh](check_ports.sh) · [ssh_tunnel_helper.sh](ssh_tunnel_helper.sh)
