# VPS toolchain baseline

Reference state of a clean Ubuntu VPS toolchain. Use it to
reproduce the toolchain on another host with `scripts/provision-tools.sh`.

## Installed toolchain

| Area | Item | Version / note |
| :--- | :--- | :--- |
| apt (manual) | `tmux`, `htop`, `micro`, `make`, `tailscale`, `eatmydata`, `ssh-import-id` | base utilities |
| apt (manual) | `docker.io`, `docker-buildx-plugin`, `docker-compose-plugin` | container runtime |
| `~/.local/bin` | `claude` | symlink to `~/.local/share/claude/versions/<ver>` (2.1.327) |
| `~/.local/bin` | `agy` | Antigravity CLI, official installer: `curl -fsSL https://antigravity.google/cli/install.sh \| bash` |
| `~/.local/bin` | `gh`, `engram` | engram 3.7.2 is the single copy shared by gentle-ai and gentle-shell |
| nvm | Node v26.13.1, npm 12.2.3 | no other global npm packages |
| Gentle Shell | 5.1.0 (bundled in `~/.gentle-shell`, Pi 1.6.0) | own Node/npm/pnpm, independent from nvm |
| Gentle AI | 5.1.0 assets provisioned in `~/.gentle-shell/agent` | Pi packages: `gentle-engram`, `pi-web-access`, `pi-btw` |

## Gotchas

- `gentle-shell upgrade` keeps the old global `gentle-pi` on purpose. It must be
  removed with `npm uninstall -g gentle-pi`, otherwise a shell that loads nvm
  before `~/.gentle-shell/bin` resolves the old version.
- `~/.bashrc` is not read by non-interactive SSH commands. Call binaries by full
  path in scripts (for example `~/.gentle-shell/bin/gentle-shell`) or use `bash -ic`.
- `gentle-shell setup` may print an instruction about `~/go/bin` for engram. No
  Go binary is created in practice; keep the `~/.local/bin/engram` copy.
- Do not use `pkill -f <pattern>` inside `ssh host '...'`: the remote shell's own
  command line matches the pattern and kills the session. Use `pkill -x <name>`
  or kill by PID.
- `~/.local/share/claude/versions` normally holds a single version, the one the
  `claude` symlink points to. Never delete it.

## Resource watch-list

On low-memory / no-swap hosts, consider disabling unused system services:
`ModemManager`, `multipathd`, `udisks2`, `fwupd`, `upower`
(`sudo ./scripts/vps-hardening.sh --apply --swap 2G --services`).
`multipathd.socket` and the static `fwupd` unit may still wake on demand.

Re-run `scripts/audit-vps.sh` to refresh these numbers.
