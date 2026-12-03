#!/usr/bin/env bash
# Read-only audit: resource usage, running services and user-installed tooling.
# Safe to run on any host. Output is plain text suitable for pasting into notes.
set -uo pipefail

section() { printf '\n## %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

section "System"
uptime
free -h
df -h /

section "Top processes by memory"
ps aux --sort=-%mem | head -11 | cut -c1-200

if have docker; then
  section "Docker containers"
  docker ps --format '{{.Names}}\t{{.Image}}\t{{.Status}}' 2>&1
  docker stats --no-stream --format '{{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}' 2>&1
fi

section "Listening sockets"
ss -tlnp 2>/dev/null | head -30

section "Running systemd services"
systemctl list-units --type=service --state=running --no-legend | awk '{print $1}'

section "Manually installed apt packages"
apt-mark showmanual | tr '\n' ' '; echo

section "User binaries (~/.local/bin)"
ls -la "$HOME/.local/bin" 2>&1

section "Node toolchain (nvm)"
export NVM_DIR="$HOME/.nvm"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  # shellcheck disable=SC1091
  . "$NVM_DIR/nvm.sh"
  node -v
  npm ls -g --depth=0 2>&1
  npm outdated -g 2>&1 | head
fi

section "Gentle stack"
if [[ -x "$HOME/.gentle-shell/bin/gentle-shell" ]]; then
  "$HOME/.gentle-shell/bin/gentle-shell" --version 2>&1
fi
have engram && engram version
