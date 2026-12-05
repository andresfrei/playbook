---
paths:
  - "plugins/playbook/skills/**"
  - "plugins/playbook/scripts/**"
  - "plugins/playbook/rules.md"
---

# Checks of skills and scripts

- The live check of a skill that reads `docs/playbook/works/` includes a work in the format before `basics` (no `spec.md`) and a spec with no `Status:` line, as this repository holds both.
- A script that derives a path from the project's folder is also run with the plugin installed from its marketplace, from Claude Code's plugin cache.
- An instruction meant to make Claude call a tool lives in a skill's rules and steps, not only in `rules.md`, and its live check runs at least three sessions and counts how many call the tool (memory-search-8).
