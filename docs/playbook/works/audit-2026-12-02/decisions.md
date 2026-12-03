# Decisions of the audit of 2026-12-02

| ID | Date | Decision | Who decided | Their words |
|----|------|----------|-------------|-------------|
| audit-2026-12-02-1 | 2026-12-02 | The audit's tools finding is resolved by splitting the jobs: `~/.claude/skills/pause/SKILL.md` line 6, "Find the open work or unit of this session: its `docs/playbook/works/<work>/README.md` ("Where work stands")", collided with `close`, which keeps the next step in the line "Open work" of `docs/playbook/README.md`. `pause` now writes there and in the unit's row of `spec.md`, and is only for stopping in the middle of a unit; `close` closes a finished unit or work. The project's `CLAUDE.md` says so. | Andres Frei | Chose "Separar trabajos (Recomendado)" |
