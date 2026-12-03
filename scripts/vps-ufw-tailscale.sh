#!/usr/bin/env bash
set -euo pipefail

# Reference UFW setup for Ubuntu VPS nodes only.
# Restricts SSH (22/tcp) and Mosh (60000:61000/udp) strictly to tailscale0.
# Do NOT run on a personal desktop unless you explicitly want UFW enabled.
#
# Usage: sudo ./scripts/vps-ufw-tailscale.sh [--public-web]
#   --public-web  Also allow 80/tcp and 443/tcp from anywhere. Required on hosts that
#                 serve public traffic through a reverse proxy (for example Traefik),
#                 otherwise the services behind it become unreachable.

PUBLIC_WEB=0
for arg in "$@"; do
  case "$arg" in
    --public-web) PUBLIC_WEB=1 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "Run this script with sudo: sudo $0" >&2
  exit 1
fi

if ! ip link show tailscale0 >/dev/null 2>&1; then
  echo "tailscale0 not found. Bring Tailscale up first, or SSH would be locked out." >&2
  exit 1
fi

ufw default deny incoming
ufw default allow outgoing
ufw allow in on tailscale0 to any port 22 proto tcp
ufw allow in on tailscale0 to any port 60000:61000 proto udp
if [[ $PUBLIC_WEB -eq 1 ]]; then
  ufw allow 80/tcp
  ufw allow 443/tcp
fi
ufw --force enable
ufw status verbose
