# Runbook: provisioning a new VPS

Ordered procedure to rebuild a VPS node. Scripts are idempotent;
steps marked **manual** need a human (interactive login or secrets).

## 1. Base access

1. Create the non-root user with sudo and add your SSH public key to `~/.ssh/authorized_keys`.
2. Keep `PasswordAuthentication no` in `/etc/ssh/sshd_config.d/` (cloud images already ship it).
3. **manual** Install Tailscale and join the tailnet:
   ```bash
   curl -fsSL https://tailscale.com/install.sh | sh
   sudo tailscale up
   ```
4. Confirm you can SSH over the Tailscale name **before** any firewall change.

## 2. Repository and agent node

```bash
git clone https://github.com/AndersonCastellon/env-dev-linux.git ~/env-dev-linux
cd ~/env-dev-linux
sudo apt update && sudo apt install -y --no-install-recommends mosh tmux openssh-server
./scripts/install.sh
sudo loginctl enable-linger "$USER"
```

`install.sh` symlinks `~/.tmux.conf`. It needs no sudo. Start or attach to a persistent `tmux` session anytime with `tmux new -A -s main`.

## 3. Toolchain

```bash
./scripts/provision-tools.sh
```

Open a new shell afterwards so PATH changes apply. Then verify with `./scripts/audit-vps.sh`.

## 4. Manual logins

| Tool | Command |
| :--- | :--- |
| GitHub CLI | `gh auth login` then `gh auth setup-git` (writes the git credential helper) |
| Claude Code | `claude` (follow the login prompt) |
| Antigravity CLI | `agy` (follow the login prompt) |
| Tailscale | `sudo tailscale up` (step 1) |

## 5. Hardening (optional, needs sudo)

Always dry-run first:

```bash
sudo ./scripts/vps-hardening.sh --swap --services --firewall --public-web
sudo ./scripts/vps-hardening.sh --apply --swap --services --firewall --public-web
```

- Hosts without public web services can drop `--public-web`.
- The firewall step refuses to run if `tailscale0` is missing, to avoid locking SSH out.
- `--public-web` is required on any host behind Traefik; without it 80/443 get blocked.

## 6. Applications (separate repositories)

Application stacks (reverse proxy, databases, services) live in their own repositories with their own compose files and can be deployed after the base node is ready. Bring up your shared reverse proxy / Docker networks first, then each app.

## 7. Secrets and keys to recreate (never commit)

- App `.env` files (from each repository's `.env.example`).
- Deploy keys in `~/.ssh` and `~/.ssh/config` host entries.
- TLS certificates (e.g. Traefik `acme.json`, regenerated automatically by Let's Encrypt).
- Tool state: `~/.claude`, `~/.engram`, `~/.gentle-shell/agent`, `~/.gemini`.
- Database contents and backups (restore per each app's own docs).
