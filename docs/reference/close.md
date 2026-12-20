# close

The skill `/playbook:close` closes a work, or a unit of it, once it is built: it checks the build against the spec, has a risky change read, proposes lines for repeated mistakes, and updates the wiki.

## When it runs

- The owner says a work, or a unit of it, is built and asks to close it, finish it, or check it before delivery.
- It is not used for a small change with no work: run its tests and commit.

## What it reads

- The work's `spec.md`, including its line `Delivery:`, and the check it names.
- For a risky change (stored data, security, an interface others use, concurrency, delivery, untested code), the diff, which it writes to a file for [reviewer](reviewer.md).
- The mistakes and corrections of the work, and its `decisions.md`.
- The work's `learned.md` and `docs/playbook/learned.md`, the lines the agents [builder](builder.md) and [reviewer](reviewer.md) learned (subagent-learning-6).
- `docs/playbook/README.md` (the line "Last audit") and `docs/playbook/technology.md` (the line `Versioning:`).

## What it writes

- Fixes for each reviewer finding that breaks the spec or a recorded decision.
- For a repeated mistake or correction about code that a deterministic check can verify exactly (a linter rule, a test, a type), a check instead of a line, seen failing on the case before the correction and passing on the repository, and proposed only when the repository can pass it. The owner's yes writes it where the project already runs its checks without Claude (the linter's configuration, the test suite, CI, or a pre-commit hook), or, with none of these, in the line `Checks` of `CLAUDE.md`, which runs only when Claude runs it (verifiable-work-1, verifiable-work-5).
- Each line the owner accepts, when no check covers the correction exactly: in the project's `CLAUDE.md`, in `.claude/rules/<topic>.md` with `paths:`, or in a skill's gotchas.
- The reviewer's learned lines into the work's `learned.md`; then each learned line in its place (a shared page, `decisions.md`, a rule, the memory search tool, or nowhere), and both `learned.md` files emptied; only the lines sorted as "what happened and the cause found" go to the memory, never a decision (memory-scope-7, subagent-learning-7).
- For a unit: the unit marked done in `spec.md`, and the next unit in the line "Open work" of `docs/playbook/README.md`.
- For the whole work: what it decided, written into the shared pages (`product.md`, `technology.md`, `skills.md`, `design.md`) with each statement citing its decision; the open work cleared, except the lines `Waiting for` and `Request from`, which stay (session-requests-10); "Replaced by <ID>" on each replaced decision, with the shared pages' citations moved to the new one.
- When a pull request of its own delivers what is closed (the line `Delivery:`), its description in a file in the scratchpad, with the path named: why, what changes by decision, how it was checked and what was not, and how to undo it only for stored data or state outside the code. Whoever opens the pull request passes it with `gh pr create --body-file` (verifiable-work-1).
- It runs the [wiki](wiki.md) check and fixes what it lists.

## What it asks the owner

- One question at a time, with a recommendation.
- Each proposed check or line for the project's rules, accepted or not.
- One table of the learned lines, each with its place, accepted in one dialog or with some rows changed (subagent-learning-7).
- Each contradiction it finds between a shared page and the decisions.
- After a unit, whether to close the session here and continue in a clean one. The step reads the option Clean sessions itself (`${user_config.clean_sessions}`): `auto` closes without asking, `off` goes on in the same session, otherwise it asks (options-in-skills-1).
- For a whole work: whether to run [audit](audit.md) (when works closed since the last audit, there is none, or it found a contradiction), whether to run [audit-learning](audit-learning.md), and whether the work needs a new version, which it recommends as MAJOR, MINOR, or PATCH with the number. It recommends none when `Versioning:` says never. On a yes it runs [release](release.md).
- Push, pull requests, merges, and releases remain the owner's decisions.

## Connects to

- [define](define.md), which writes the spec this skill checks.
- [reviewer](reviewer.md), [audit](audit.md), [audit-learning](audit-learning.md), and [release](release.md).
- [wiki](wiki.md), [rules](rules.md), and [sessions](sessions.md).

Source: [plugins/playbook/skills/close/SKILL.md](../../plugins/playbook/skills/close/SKILL.md)
