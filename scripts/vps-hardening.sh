#!/usr/bin/env bash
# Optional VPS hardening and slimming. Requires sudo.
# Dry-run by default: prints what would change. Add --apply to execute.
#
# Usage: sudo ./scripts/vps-hardening.sh [--apply] [--swap [SIZE]] [--services] [--firewall [--public-web]]
#   --swap [SIZE]      Create /swapfile (default 2G) when no swap is active.
#   --services         Disable services that a headless VPS does not need.
#   --firewall         Run scripts/vps-ufw-tailscale.sh (see its flags).
#   --public-web       With --firewall: keep 80/tcp and 443/tcp open (reverse proxy hosts).
set -euo pipefail

APPLY=0
DO_SWAP=0
DO_SERVICES=0
DO_FIREWALL=0
PUBLIC_WEB=0
SWAP_SIZE="2G"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --swap)
      DO_SWAP=1
      if [[ ${2:-} =~ ^[0-9]+[MG]$ ]]; then SWAP_SIZE="$2"; shift; fi
      ;;
    --services) DO_SERVICES=1 ;;
    --firewall) DO_FIREWALL=1 ;;
    --public-web) PUBLIC_WEB=1 ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo: sudo $0 $*" >&2
  exit 1
fi

run() {
  if [[ $APPLY -eq 1 ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[dry-run] $*"
  fi
}

if [[ $DO_SWAP -eq 1 ]]; then
  echo "== swap =="
  if [[ -n "$(swapon --show --noheadings)" ]]; then
    echo "Swap already active, skipping."
  elif [[ -e /swapfile ]]; then
    echo "/swapfile exists but is not active; resolve manually."
  else
    run fallocate -l "$SWAP_SIZE" /swapfile
    run chmod 600 /swapfile
    run mkswap /swapfile
    run swapon /swapfile
    if [[ $APPLY -eq 1 ]]; then
      grep -q '^/swapfile ' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
      echo 'vm.swappiness=10' > /etc/sysctl.d/99-swappiness.conf
      sysctl -p /etc/sysctl.d/99-swappiness.conf
    else
      echo "[dry-run] add /swapfile to /etc/fstab and set vm.swappiness=10"
    fi
  fi
fi

if [[ $DO_SERVICES -eq 1 ]]; then
  echo "== services =="
  for svc in ModemManager multipathd udisks2 fwupd upower; do
    if systemctl list-unit-files "${svc}.service" --no-legend | grep -q .; then
      run systemctl disable --now "${svc}.service"
    fi
  done
fi

if [[ $DO_FIREWALL -eq 1 ]]; then
  echo "== firewall =="
  if ! ip link show tailscale0 >/dev/null 2>&1; then
    echo "tailscale0 not found: refusing to touch the firewall (would lock SSH out)." >&2
    exit 1
  fi
  args=()
  [[ $PUBLIC_WEB -eq 1 ]] && args+=(--public-web)
  if [[ $APPLY -eq 1 ]]; then
    "$REPO_DIR/scripts/vps-ufw-tailscale.sh" "${args[@]}"
  else
    echo "[dry-run] scripts/vps-ufw-tailscale.sh ${args[*]:-}"
  fi
fi

[[ $APPLY -eq 1 ]] || echo "Dry-run only. Re-run with --apply to execute."
