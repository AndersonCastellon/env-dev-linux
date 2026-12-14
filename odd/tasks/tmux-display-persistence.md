# Persist the tmux X11 clipboard environment

One configuration change, verified in isolation before live application and GitHub delivery.

## Specs

- S1: “ahora como aplicar este cambio de forma global y permanente?”
- S2: “aplicalo de forma permanente, documentalo en este repo y sube todo a mi github”

## Tasks

- T1 · S1–S2 · Persist the tmux display environment, add regression coverage and document it · worker · done in `ec26729`
- T2 · S1–S2 · Apply to the live tmux server and verify the inherited display · inline · done (runtime only)
- T3 · S2 · Assess, review as required, then publish the feature branch · inline · in progress

## Log

- L1: aplicalo de forma permanente, documentalo en este repo y sube todo a mi github
- L2: A headless attach without `-E` marks `DISPLAY` as removed; `-E` preserves it but stops all attach-time environment updates. A per-window display override previously restored X11 copy on select.
- L3: Independent verification found session-option shadowing in the reload guard. The worker corrected it with a same-socket global lookup. Independent rerun and staged snapshot: six tmux 3.7b regressions passed; isolated mouse input confirmed ordinary drag still reaches the app and explicit prefix + drag copies.
- L4: The installed tmux config points to this repo. Applied only the new guard to the active server, cleared the stale `-DISPLAY` marker from `agents`, and verified a temporary new window reaches X11. All other `update-environment` entries stayed unchanged.
