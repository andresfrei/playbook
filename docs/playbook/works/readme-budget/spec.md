# Spec of the work readme-budget

Status: Accepted (readme-budget-1, readme-budget-2)

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

Two faults found by the internal audit of 2026-12-23, in one patch.

- The rules and the wiki's README shared 9,000 characters of one hook's output, so in half of the owner's projects the README was replaced by a line asking to read it. Claude Code's hooks page says: "Claude Code measures each string on its own, even when several hooks run for the same event" (https://code.claude.com/docs/en/hooks.md, read 2026-12-23). The README gets a hook of its own (readme-budget-1).
- Only the skill `close` told the caller to write the diff to a file, while R20 also sends changes to `reviewer`, which has no shell. R20 and the agent's description now ask for the file (readme-budget-2).

Out of scope: fewer questions, and splitting the long skills, the other two findings of that audit.

## Units

| Unit | Result | Check | Status |
|------|--------|-------|--------|
| readme-hook | `wiki-readme.sh` prints a README of up to 9,000 bytes; `session-start.sh` prints no README | `tests/hooks_test.sh` and `tests/startup-context_test.sh` pass; live: 3 sessions of 3 with the options `auto` and a README of about 4,000 characters answer, with no tool, a fact written at its end | Done: 3 of 3 on 2026-12-23, Claude Code 2.1.357 |
| reviewer-diff | A caller gives `reviewer` the path of a file with the diff | Live: in 3 sessions of 3 the tool call to `reviewer` names a file written before it that holds the diff | Done: 3 of 3 on 2026-12-23, Claude Code 2.1.357 |
