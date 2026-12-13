# Spec of the work skill-background

Status: Accepted (skill-background-1)

Learned: 2026-12-13

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

Claude Code 2.1.337 added "Run in background" for a running skill in Desktop, cloud and Remote Control sessions. A skill sent to the background runs as a subagent, and sub-agents.md removes `AskUserQuestion` from subagents; every skill of the plugin asks the owner.

- Decided (skill-background-1): every skill runs inline, with `background: false` in its frontmatter and no `context: fork`.

## Units

| Unit | Result | Check | Status |
|------|--------|-------|--------|
| skill-background | The seven skills set `background: false` | `tests/skill-inline_test.sh` passes | Done |
