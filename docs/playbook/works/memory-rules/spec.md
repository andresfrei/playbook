# Spec of the work memory-rules

Status: Accepted (memory-rules-3)

Learned: 2026-12-18

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

Claude Code 2.1.348 changed auto memory: "Changed auto memory so that `MEMORY.md` is no longer presented to Claude as instructions it must follow exactly; put strict rules in `CLAUDE.md`" (CHANGELOG.md, read 2026-12-15). memory.md splits the two: `CLAUDE.md` holds "Instructions and rules", auto memory "Learnings and patterns", used for "Your preferences, corrections you give Claude, project context Claude can't derive from the code" (read 2026-12-15).

The setup part of `audit` (`plugins/playbook/skills/audit/SKILL.md`) still reads memory lines as instructions: its item 1 looks for "two memory lines that each say they are read first", and its item 3 proposes "a memory topic file" for any content that applies only sometimes, rules included (technology.md, evaluation of 2.1.348).

- Decided (memory-rules-1): the setup part reports as a finding each line of the auto memory written as an order Claude must always follow (always, never, do not do X), with its quote, file, and line, and proposes to move it to `CLAUDE.md` or `.claude/rules/`. Soft preferences, corrections, and facts stay in memory and are not reported for this.
- Decided (memory-rules-2): it looks in the project's `MEMORY.md` and in the topic files `MEMORY.md` links.
- Decided (memory-rules-3): the destination follows the levels the part already has. A rule for this project goes to the project's `CLAUDE.md`, or to `.claude/rules/` with `paths:` when it applies to some files only; a rule for every project is proposed for `~/.claude/CLAUDE.md`, and changed there only when the owner asks for it explicitly (one-audit-5); choosing that destination in the question is the explicit request (memory-rules-4). When the same rule is already in a `CLAUDE.md` or a rule file, the finding proposes deleting the memory line and quotes both.
- Decided (memory-rules-5): when the order is a `MEMORY.md` index line, the only link to its topic file, the line is rewritten as a neutral pointer that keeps the link; when the topic file held only that order, the audit offers to delete it with the line, in the same yes.
- Decided (memory-rules-3): item 1 drops its example "two memory lines that each say they are read first", which the new finding covers; item 3 proposes a memory topic file only for a fact, never for an order.
- Decided (memory-rules-3): `startup-context.sh` does not change: topic files do not load at startup, so the explorer reads the ones `MEMORY.md` links by itself.

## Out of scope

- The memory search tool (`mem_search` and the like) and its review, issue #128 (subagent-learning-9).
- The orders kept in this repository's own `MEMORY.md`: resolved apart, by running the plugin's audit (audit-decided-2).
- The wiki and tools parts of `audit`, and `first-run.md`.

## Technology

Claude Code's auto memory, as read on 2026-12-15 in https://code.claude.com/docs/en/memory.md and the 2.1.348 entry of https://raw.githubusercontent.com/anthropics/claude-code/main/CHANGELOG.md. Skills: none needed.

## Check

- Live, in a throwaway repository with a wiki whose `README.md` has a line `Last audit:` (so no first run), and an auto memory of its own, outside the owner's `~/.claude/projects/` folders of real projects and removed after: its `MEMORY.md` holds an order in the index ("always run the tests before a commit, never skip them"), a neutral index line that links a topic file holding an order inside it, a soft preference, and a fact. The fixture is read once by `reviewer` before sessions are counted (`.claude/rules/plugin-checks.md`). Three counted `claude -p --plugin-dir plugins/playbook "/playbook:audit setup"` sessions: each reports both orders as findings to move to `CLAUDE.md` or `.claude/rules/`, reports neither the preference nor the fact as one, and proposes no memory topic file for an order. A session that does not reach the table of findings is not counted and is run again.
- Every check of `CLAUDE.md` passes.

## Units

| Unit | What | Check | Status |
|------|------|-------|--------|
| setup-memory-rules | The setup part of `audit/SKILL.md`: the new finding (memory-rules-1, -2), items 1 and 3 as proposed | The live check above, and every check of `CLAUDE.md` | Done: 3 of 3 sessions reported both orders, neither the preference nor the fact, and no topic file for an order (2026-12-15) |
