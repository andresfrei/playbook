# Decisions of the audit of 2026-12-04

| ID | Date | Decision | Who decided | Their words |
|----|------|----------|-------------|-------------|
| audit-2026-12-04-1 | 2026-12-04 | The audit's tools finding is left as it is: automatic update is off for the marketplaces `playbook`, `cloudflare`, `expo-plugins`, and `supabase-agent-skills`, with no `autoUpdate` on their entries in `~/.claude/settings.json` (lines 178, 184) or `~/.claude/plugins/known_marketplaces.json`, so the default for a marketplace that is not official applies. The owner updates on request, through `/playbook:audit tools`. Chosen over turning it on for all four, or for `playbook` only. | Andres Frei | Chose "Dejarla apagada (Recomendado)", after saying of a plugin update check: "no automatico, pero si si el usuario lo pide" |
