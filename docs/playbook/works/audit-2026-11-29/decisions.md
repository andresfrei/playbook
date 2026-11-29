# Decisions of the audit of 2026-11-29

| ID | Date | Decision | Who decided | Their words |
|----|------|----------|-------------|-------------|
| audit-2026-11-29-1 | 2026-11-29 | From `audit-learning`'s reading of the answered dialogs: the first line of `plugins/playbook/rules.md`, and its copy in `docs/reference/rules.md`, now say "The owner's rules in `~/.claude/CLAUDE.md` and a project's own rules, in its `CLAUDE.md` or `.claude/rules/`, add to these and win over them". Why: the owner's line in `~/.claude/CLAUDE.md` "Do not ask whether to close and go on in a clean session", written 2026-11-28, was not followed: the hook recorded about 24 more such questions in other projects, each answered with the first option, because the rules let only a project's `CLAUDE.md` win, while R6 sends a delegation for every project to `~/.claude/CLAUDE.md`. For every project (R16). | Andres Frei | Chose "Sí, cambiar rules.md (Recomendado)" |
