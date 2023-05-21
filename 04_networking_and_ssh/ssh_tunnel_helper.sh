#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ssh_tunnel_helper.sh --host USER@HOST --local PORT --remote HOST:PORT [--dry-run]
Validate parameters and build/run an SSH local port-forwarding command with KeepAlive.
EOF
}

ssh_host=""
local_port=""
remote_target=""
dry_run=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --host) ssh_host="${2:-}"; shift 2 ;;
    --local) local_port="${2:-}"; shift 2 ;;
    --remote) remote_target="${2:-}"; shift 2 ;;
    --dry-run) dry_run=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown argument: %s\n' "$1" >&2; exit 2 ;;
  esac
done

if [[ -z "$ssh_host" || -z "$local_port" || -z "$remote_target" ]]; then
  printf 'Error: --host, --local, and --remote are required\n' >&2
  exit 2
fi
if ! [[ "$local_port" =~ ^[1-9][0-9]*$ ]] || (( local_port < 1024 || local_port > 65535 )); then
  printf 'Error: --local port must be in 1024..65535\n' >&2
  exit 2
fi
if ! [[ "$remote_target" =~ ^[^:]+:[0-9]+$ ]]; then
  printf 'Error: --remote must be HOST:PORT\n' >&2
  exit 2
fi

cmd=(
  ssh -N
  -o ExitOnForwardFailure=yes
  -o ServerAliveInterval=30
  -o ServerAliveCountMax=3
  -L "127.0.0.1:${local_port}:${remote_target}"
  "$ssh_host"
)

if [[ "$dry_run" -eq 1 ]]; then
  printf '%s\n' "${cmd[*]}"
  exit 0
fi

exec "${cmd[@]}"
