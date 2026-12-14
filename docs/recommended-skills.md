# Recommended Agent Skills

Reference catalog of the skills installed across this environment's CLI coding agents (`agy`, `gentle-shell`, `claude`, and `codex`), including how they are stored and symlinked from a single source of truth.

## Quick Path: Skill Storage & Symlinks

All four agents discover skills from their respective user-level `skills/` directories:

| Agent | Skill Directory |
| :--- | :--- |
| `agy` (Antigravity) | `~/.agents/skills/` (plus `~/.gemini/config/skills/` overrides) |
| `gentle-shell` | `~/.gentle-shell/agent/skills/` |
| `claude` (Claude Code) | `~/.claude/skills/` |
| `codex` (Codex CLI) | `~/.codex/skills/` |

To keep a skill updated from one place without duplicating files, store or clone it under `~/.local/share/` and symlink the skill directory into each agent:

```bash
SRC=~/.local/share/<repo-or-skills-dir>/<skill-name>
for dst in \
  ~/.agents/skills/<skill-name> \
  ~/.gentle-shell/agent/skills/<skill-name> \
  ~/.claude/skills/<skill-name> \
  ~/.codex/skills/<skill-name>; do
  ln -sfn "$SRC" "$dst"
done
```

---

## Recommended Skills Catalog

### Frontend, UI/UX & Web Platform

| Skill | Agents | Purpose & Triggers | Source |
| :--- | :--- | :--- | :--- |
| `modern-web-guidance` | `agy`, `gentle-shell`, `claude`, `codex` | Search/retrieve modern HTML, CSS, DOM, accessibility, CWV, and client-side JS guidance via `npx modern-web-guidance@latest`. | [`GoogleChrome/modern-web-guidance`](https://github.com/GoogleChrome/modern-web-guidance) → `~/.local/share/modern-web-guidance/skills/modern-web-guidance` |
| `frontend-design` | `agy`, `gentle-shell`, `claude`, `codex` | Aesthetic direction, typography, palette, and intentional visual design for new UIs or redesigns. | [`anthropics/claude-plugins-official`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/frontend-design/skills/frontend-design) → `~/.local/share/skills/frontend-design` |
| `ui-ux-pro-max` | `agy`, `gentle-shell`, `claude`, `codex` | Searchable local UI/UX design intelligence (styles, palettes, font pairings, UX rules, charts, stacks) with Python scripts. | [`nextlevelbuilder/ui-ux-pro-max-skill`](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) → `~/.local/share/ui-ux-pro-max-skill/.claude/skills/ui-ux-pro-max` |
| `web-design-guidelines` | `agy`, `gentle-shell`, `claude`, `codex` | Audit UI code for Web Interface Guidelines compliance, accessibility, and UX best practices. | [`vercel-labs/agent-skills`](https://github.com/vercel-labs/agent-skills/tree/main/skills/web-design-guidelines) → `~/.local/share/vercel-agent-skills/skills/web-design-guidelines` |

### Workflow, Git, Docs & Review

| Skill | Agents | Purpose & Triggers | Location |
| :--- | :--- | :--- | :--- |
| `chained-pr` | `agy`, `claude`, `codex` | Split oversized PRs (400+ lines) into stacked, reviewable slices. | `~/.agents/skills/chained-pr` |
| `work-unit-commits` | `agy`, `claude`, `codex` | Plan commits as reviewable work units, keeping tests and docs alongside code. | `~/.agents/skills/work-unit-commits` |
| `cognitive-doc-design` | `agy`, `claude`, `codex` | Structure guides, READMEs, RFCs, and review docs to minimize cognitive load. | `~/.agents/skills/cognitive-doc-design` |
| `judgment-day` | `agy`, `claude`, `codex` | Explicit blind dual adversarial review (`jd-judge-a` / `jd-judge-b`) with scoped fix rounds. | `~/.agents/skills/judgment-day` |
| `go-testing` | `agy`, `claude`, `codex` | Focused Go testing patterns, coverage, Bubbletea `teatest`, and golden files. | `~/.agents/skills/go-testing` |

### Skill Authoring & Prompting

| Skill | Agents | Purpose & Triggers | Location |
| :--- | :--- | :--- | :--- |
| `skill-creator` | `agy`, `claude`, `codex` | Author new LLM-first skills with valid frontmatter and concise triggers. | `~/.agents/skills/skill-creator` |
| `skill-improver` | `agy`, `claude`, `codex` | Audit, refactor, and upgrade existing skills. | `~/.agents/skills/skill-improver` |
| `skill-registry` | `agy`, `claude`, `codex` | Index available skills by trigger and path after skill changes. | `~/.agents/skills/skill-registry` |
| `prompt-master` | `agy`, `gentle-shell`, `claude` | Generate and refine optimized prompts when explicitly asked to write or improve a prompt for an AI tool. | `~/.local/share/skills/prompt-master` |

### Memory, Research, Browser & Domain Tools

| Skill | Agents | Purpose & Triggers | Location |
| :--- | :--- | :--- | :--- |
| `anderverse-brain` | `agy`, `gentle-shell`, `claude`, `codex` | Cross-project curated memory, VPS playbooks, reusable bugfixes, and architecture patterns alongside Engram. | `~/projects/anderverse-brain/skills/anderverse-brain` |
| `nlm-skill` | `agy`, `gentle-shell`, `claude` | Automate Gemini Notebook (NotebookLM) via `nlm` CLI and MCP (notebooks, sources, audio/reports, research). | `~/.agents/skills/nlm-skill` |
| `terminal-browser` | `agy`, `claude` | Embedded browser running inside the terminal split pane for live previews and DOM interaction. | `~/.local/share/terminal-browser/app/skills/default/terminal-browser` |
| `edgartools` | `agy` | Query and analyze SEC filings using EdgarTools. | `~/.agents/skills/edgartools` |
| `moshi-visuals` | `claude`, `codex` | Render inline HTML charts, diagrams, tables, or mockups in Moshi chat. | `~/.claude/skills/moshi-visuals` |

### Codebase Knowledge Graph (`understand-*`)

Installed in `agy` from `~/.understand-anything/repo/understand-anything-plugin/skills/`:

| Skill | Purpose |
| :--- | :--- |
| `understand` | Analyze a codebase into an interactive knowledge graph of architecture and relationships. |
| `understand-chat` | Query a codebase using its generated knowledge graph. |
| `understand-dashboard` | Launch the interactive web dashboard for the knowledge graph. |
| `understand-diff` | Analyze git diffs or PRs for affected components and risks. |
| `understand-domain` | Extract business domain flows into an interactive domain graph. |
| `understand-explain` | Deep-dive explanation of a specific file, function, or module. |
| `understand-figma` | Analyze a Figma file via REST API into a design knowledge graph. |
| `understand-knowledge` | Analyze an LLM wiki knowledge base into a clustered knowledge graph. |
| `understand-onboard` | Generate an onboarding guide from a codebase. |

### Gentle Shell Workflow Skills

Installed specifically in `~/.gentle-shell/agent/skills/`:

| Skill | Purpose |
| :--- | :--- |
| `domain-modeling` | Build and sharpen a project's domain model, `GLOSSARY.md`, and ADRs. |
| `grilling` | Stress-test a plan, decision, or idea through focused questioning. |
| `grill-me` | Manual interview workflow (`/grill-me`) to sharpen a plan or design. |
| `grill-with-docs` | Interview workflow that produces ADRs and glossary docs as decisions are made. |
| `handoff` | Compact the current conversation into a handoff document for the next agent session. |

---

## Verification Checklist

- [ ] Every symlink in `~/.agents/skills/`, `~/.gentle-shell/agent/skills/`, `~/.claude/skills/`, and `~/.codex/skills/` resolves to an existing directory containing `SKILL.md`:
  ```bash
  for d in ~/.agents/skills ~/.gentle-shell/agent/skills ~/.claude/skills ~/.codex/skills; do
    find "$d" -maxdepth 2 -name SKILL.md | sort
  done
  ```
- [ ] CLI-backed skills work in the current shell:
  - `npx -y modern-web-guidance@latest --help`
  - `python3 --version` (required by `ui-ux-pro-max` local search scripts)
