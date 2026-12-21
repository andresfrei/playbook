# Learned in the work code-security

- `plugins/playbook/agents/reviewer.md:27` excludes "a case the spec leaves open" from spec findings, so any new spec point about missing coverage must change that sentence too.
- `docs/reference/auditor.md:13` names `npx skills check` as a command the brief allows, but `plugins/playbook/agents/auditor.md` does not, so the two already differ from `.claude/rules/agents.md:4`.
- The list of audit parts ("wiki, setup, or tools", "all three") is written in `audit/SKILL.md` lines 3, 4, 11, and 26, `agents/auditor.md` lines 3 and 8, `docs/reference/audit.md` lines 8 and 9, `docs/reference/auditor.md:3`, and `docs/playbook/product.md:21`; adding a part means changing all of them.
- A driven session answers by itself with the recommended option (`product.md:43`), so any question that permits sending data off the machine must say it goes to the session that drives it (`plugin-checks.md:6`).
