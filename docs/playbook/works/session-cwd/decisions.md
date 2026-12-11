# Decisions of the work session-cwd

| ID | Date | Decision | Who decided | Their words |
|----|------|----------|-------------|-------------|
| session-cwd-1 | 2026-12-10 | `session-start.sh` and `adopt.sh` find the wiki from the `cwd` of the hook's input, and from `CLAUDE_PROJECT_DIR` only when `cwd` is missing or is no folder. Accepted cost: when Claude ran `cd` to another repository before `/clear`, that repository's wiki loads. | Andres Frei | Shown that after `/cd` from A to B and `/clear` the wiki of A loaded, with that cost: "Arreglarlo ahora (Recomendado)" |
