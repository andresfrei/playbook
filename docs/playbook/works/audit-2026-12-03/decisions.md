# Decisions of the audit of 2026-12-03

| ID | Date | Decision | Who decided | Their words |
|----|------|----------|-------------|-------------|
| audit-2026-12-03-1 | 2026-12-03 | The audit's setup finding is left as it is: `/skill-doctor`, "1 skill synced from claude.ai loaded but never used. Each one adds to the system prompt every turn. Disable in /skills, or turn it off on claude.ai — a deleted synced copy is re-downloaded on the next sync.", lists the claude.ai sync skill `artifact-emulator` (about 260 tokens) as never used. It stays in this project's listing. | Claude, by the owner's delegation in `~/.claude/CLAUDE.md` | "Do not ask in an audit whether to hide skills that /skill-doctor reports as never used: leave them and report them" |
