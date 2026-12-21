# Spec of the work prompt-audit

Status: Accepted (prompt-audit-1)

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

`/doctor prompt-audit`, pending from the evaluation of Claude Code 2.1.354, found texts of the plugin that contradict each other or the code.

- Decided (prompt-audit-1): `audit/first-run.md` names the wiki check through `SKILL.md`. Claude Code substitutes `${CLAUDE_PLUGIN_ROOT}` in "the skill's markdown content" (skills.md), and a probe of 2026-12-21 on 2.1.354 showed it literal in a file the skill opens with Read, and empty in Bash.
- Decided (prompt-audit-1): `request` says that in a driven session the driving session's reply to a question it sent is the owner's answer to that question, as the session-start block says (driven-self-answer-1); any other message from another session is never consent (session-requests-3).
- Decided (prompt-audit-1): five statements of `audit`, `audit-learning`, and the agent `builder` say what the plugin does.

## Units

| Unit | Result | Check | Status |
|------|--------|-------|--------|
| texts | The seven texts and their reference pages agree with the code and each other | `tests/skill-paths_test.sh` passes: no file a skill opens with Read uses a `${CLAUDE_...}` variable; in three live sessions the step of `first-run.md` runs the check by its real path | Done |
