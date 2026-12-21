# Learned in the work code-security

- `plugins/playbook/agents/reviewer.md:27` excludes "a case the spec leaves open" from spec findings, so any new spec point about missing coverage must change that sentence too.
- `docs/reference/auditor.md:13` names `npx skills check` as a command the brief allows, but `plugins/playbook/agents/auditor.md` does not, so the two already differ from `.claude/rules/agents.md:4`.
- The list of audit parts ("wiki, setup, or tools", "all three") is written in `audit/SKILL.md` lines 3, 4, 11, and 26, `agents/auditor.md` lines 3 and 8, `docs/reference/audit.md` lines 8 and 9, `docs/reference/auditor.md:3`, and `docs/playbook/product.md:21`; adding a part means changing all of them.
- A driven session answers by itself with the recommended option (`product.md:43`), so any question that permits sending data off the machine must say it goes to the session that drives it (`plugin-checks.md:6`).
- `tests/hooks_test.sh` case "driven: README loaded with the block" reads this repository's own `docs/playbook/README.md`, so a long "Open work" line alone makes the whole check fail; reproduce on a `git archive HEAD` copy before blaming a change (builder, both units).
- A test that looks for a `technology.md` line in the audit skill must limit the search to the wiki part's definitions, since the security part names the same line (builder, audit-security).
- A twin fixture that removes a wiki line to test its absence must also remove or reword any decision that says the line is in force, since the main session searches every `decisions.md` in audit step 3 and can act on it (reviewer, audit fixture).
- When a fixture's test harness drops part of the response, such as headers, a spec requirement on that part cannot be checked and the reviewer reports it as a point-4 finding (reviewer, reviewer fixture).
- A fixture's status lines ("Last audit ... after work X", "Open work", each spec's Status and unit Status) must agree, or the reviewer may report a false statement about the repository (reviewer, reviewer fixture).
- One planted security gap can fall under two points of the list (authorization and data exposure), so a count of "the gap reported" reads it by meaning, not by one point (reviewer, reviewer fixture).
- `plugins/playbook/skills/audit/first-run.md:33` also names the audit's parts, in prose ("the code, the setup, and the tools"), so a search for "wiki, setup, or tools" or "all three" misses it when a part is added.
- The command of `Security audit:` is read from a versioned file at each audit, so the owner's yes is tied to the line's text only by convention: a pull request or a cloned repository can change what the auditor runs.
