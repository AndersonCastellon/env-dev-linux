# Headroom Proxy Configuration for Local CLI Agents

Guide to routing local CLI agents (`claude`, `codex`, `gentle-shell`) through the VPS Headroom proxy (`https://<HEADROOM_HOST>`), plus why `agy` (Antigravity CLI) is intentionally excluded.

## Summary

| Agent | Proxy Status | Config File | Endpoint | Auth Mechanism |
| :--- | :--- | :--- | :--- | :--- |
| **Claude Code (`claude`)** | Supported | `~/.claude/settings.json` (and `~/.bashrc`) | `https://<HEADROOM_HOST>` | `ANTHROPIC_CUSTOM_HEADERS` (`X-Headroom-Proxy-Token`) |
| **Codex (`codex`)** | Supported | `~/.codex/config.toml` | `https://<HEADROOM_HOST>/v1` | `http_headers` (`X-Headroom-Proxy-Token`) |
| **gentle-shell** | Supported | `~/.gentle-shell/agent/models.json` | `https://<HEADROOM_HOST>` & `/backend-api` | `headers` (`X-Headroom-Proxy-Token`) |
| **Antigravity CLI (`agy`)** | Not supported | `~/.gemini/antigravity-cli/settings.json` (untouched) | Google managed backend | Cannot attach custom `X-Headroom-Proxy-Token` header |

---

## Quick Verification (Proxy Reachability & Auth)

Before configuring or debugging any agent, verify the VPS proxy is healthy and enforces `X-Headroom-Proxy-Token`:

```bash
# 1. Health check (expected: HTTP 200)
curl -sS -o /dev/null -w "health: HTTP %{http_code}\n" https://<HEADROOM_HOST>/health

# 2. Auth gate without token (expected: HTTP 401)
curl -sS -o /dev/null -w "no-token: HTTP %{http_code}\n" https://<HEADROOM_HOST>/stats

# 3. Auth gate with token (expected: HTTP 200)
curl -sS -o /dev/null -w "with-token: HTTP %{http_code}\n" \
  -H "X-Headroom-Proxy-Token: <HEADROOM_PROXY_TOKEN>" \
  https://<HEADROOM_HOST>/stats
```

> [!CAUTION]
> Never commit your real proxy host URL or `X-Headroom-Proxy-Token` to git. Keep them only in local host configs with `chmod 600`.

---

## Agent Configurations

### 1. Claude Code (`claude`)

Configure the `env` block in `~/.claude/settings.json` (mode `0600`):

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://<HEADROOM_HOST>",
    "ANTHROPIC_CUSTOM_HEADERS": "X-Headroom-Proxy-Token: <HEADROOM_PROXY_TOKEN>"
  }
}
```

Optionally, export the same variables in `~/.bashrc` so interactive shells and child processes inherit them:

```bash
export ANTHROPIC_BASE_URL=https://<HEADROOM_HOST>
export ANTHROPIC_CUSTOM_HEADERS="X-Headroom-Proxy-Token: <HEADROOM_PROXY_TOKEN>"
```

### 2. Codex (`codex`)

Codex forbids overriding the built-in `[model_providers.openai]` section. Define a custom `[model_providers.headroom]` provider in `~/.codex/config.toml` (mode `0600`) and select it at the root:

```toml
model_provider = "headroom"

[model_providers.headroom]
name = "OpenAI via Headroom proxy"
base_url = "https://<HEADROOM_HOST>/v1"
wire_api = "responses"
supports_websockets = true
requires_openai_auth = true
http_headers = { "X-Headroom-Proxy-Token" = "<HEADROOM_PROXY_TOKEN>" }
```

**Known gotcha:** Older conversation threads tagged with the built-in `openai` provider may be hidden in `codex resume` while `model_provider = "headroom"` is active.

### 3. `gentle-shell`

Create or update `~/.gentle-shell/agent/models.json` (mode `0600`) to override the `anthropic` and `openai-codex` providers:

```json
{
  "$schema": "https://pi.dev/schemas/models.schema.json",
  "providers": {
    "anthropic": {
      "baseUrl": "https://<HEADROOM_HOST>",
      "headers": {
        "X-Headroom-Proxy-Token": "<HEADROOM_PROXY_TOKEN>"
      }
    },
    "openai-codex": {
      "baseUrl": "https://<HEADROOM_HOST>/backend-api",
      "headers": {
        "X-Headroom-Proxy-Token": "<HEADROOM_PROXY_TOKEN>"
      }
    }
  }
}
```

---

## Why `agy` (Antigravity CLI) Cannot Use the Headroom Proxy

`agy` (verified through `v1.5.23`) is left untouched and connects directly to Google's backend for two technical reasons:

1. **Managed backend in Google Account / Orchestrator mode:** `agy` routes requests through Google's managed Antigravity backend and ignores `GOOGLE_GEMINI_BASE_URL`.
2. **No custom header support:** Neither `~/.gemini/antigravity-cli/settings.json` nor `agy` CLI flags expose an option to attach custom HTTP headers (such as `X-Headroom-Proxy-Token`). Even if pointed at a custom endpoint in API-key mode, requests to a token-gated remote Headroom proxy would be rejected with `401 Unauthorized`.

---

## Verification Checklist

- [ ] `https://<HEADROOM_HOST>/health` returns `200`
- [ ] `https://<HEADROOM_HOST>/stats` returns `401` without token and `200` with `X-Headroom-Proxy-Token`
- [ ] `~/.claude/settings.json` has `ANTHROPIC_BASE_URL` and `ANTHROPIC_CUSTOM_HEADERS`
- [ ] `~/.codex/config.toml` has `model_provider = "headroom"` and `[model_providers.headroom]`
- [ ] `~/.gentle-shell/agent/models.json` overrides `anthropic` and `openai-codex` with `X-Headroom-Proxy-Token`
- [ ] All three local config files have restricted permissions (`0600`) and no real token is tracked in git
