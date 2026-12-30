# close

The skill `/playbook:close` closes a work, or a unit of it, once it is built: it checks the build against the spec, has a risky change read, proposes lines for repeated mistakes, updates the wiki, and, in a declared project, delivers it.

## When it runs

- The owner says a work, or a unit of it, is built and asks to close it, finish it, or check it before delivery.
- It is not used for a small change with no work: run its tests and commit.

## What it reads

- The work's `spec.md`, including its line `Delivery:`, and the check it names.
- For a risky change (stored data, security, an interface others use, concurrency, delivery, untested code), the diff, which it writes to a file for [reviewer](reviewer.md).
- The mistakes and corrections of the work, and its `decisions.md`.
- The work's `learned.md` and `docs/playbook/learned.md`, the lines the agents [builder](builder.md) and [reviewer](reviewer.md) learned (subagent-learning-6).
- `docs/playbook/README.md` (the line "Last audit") and `docs/playbook/technology.md` (the lines `Versioning:`, `Base branch:`, and `Production:`).
- The project's rules and its delivery skill, which win over its own delivery steps (basics-15).

## What it writes

- Fixes for each reviewer finding that breaks the spec or a recorded decision.
- For a repeated mistake or correction about code that a deterministic check can verify exactly (a linter rule, a test, a type), a check instead of a line, seen failing on the case before the correction and passing on the repository, and proposed only when the repository can pass it. The owner's yes writes it where the project already runs its checks without Claude (the linter's configuration, the test suite, CI, or a pre-commit hook), or, with none of these, in the line `Checks` of `CLAUDE.md`, which runs only when Claude runs it (verifiable-work-1, verifiable-work-5).
- Each line the owner accepts, when no check covers the correction exactly: in the project's `CLAUDE.md`, in `.claude/rules/<topic>.md` with `paths:`, or in a skill's gotchas.
- The reviewer's learned lines into the work's `learned.md`; then each learned line in its place (a shared page, `decisions.md`, a rule, the memory search tool, or nowhere), and both `learned.md` files emptied; only the lines sorted as "what happened and the cause found" go to the memory, never a decision (memory-scope-7, subagent-learning-7).
- For a unit: the unit marked done in `spec.md`, and the next unit in the line "Open work" of `docs/playbook/README.md`.
- For the whole work: what it decided, written into the shared pages (`product.md`, `technology.md`, `skills.md`, `design.md`) with each statement citing its decision; the open work cleared, except the lines `Waiting for` and `Request from`, which stay (session-requests-10); "Replaced by <ID>" on each replaced decision, with the shared pages' citations moved to the new one.
- When a pull request of its own delivers what is closed (the line `Delivery:`), its description in a file in the scratchpad, with the path named: why, what changes by decision, how it was checked and what was not, and how to undo it only for stored data or state outside the code. The pull request is opened with `gh pr create --body-file`, by the skill in a declared project and by the owner elsewhere (verifiable-work-1, git-flow-2).
- It runs the [wiki](wiki.md) check and fixes what it lists.

## How it delivers

A project is declared when the lines `Base branch:` and `Production:` of `docs/playbook/technology.md` can both be read; [ask](ask.md) says how they are written. Elsewhere the skill drafts the description and leaves the push, the pull request, and the merge to the owner.

In a declared project it follows `delivery.md`, which [release](release.md) reads too (git-flow-1, git-flow-2):

- A closed unit or work is committed and its branch pushed, without asking. Nothing is committed on the base: what is written with the session on it gets a branch of its own.
- What `Delivery:` says closes, the work or a unit, gets its pull request. The skill waits for the repository's checks and merges it the way the project merges. It does not merge with a check failing or pending, a finding of `reviewer` not resolved, a build that departs from its spec, or a required review missing, and uses `--admin` or `--auto` only when the project's rules say so.
- After the merge it updates the base and deletes the branch, local and remote, when its last commit is the one merged; with a unit of the work left, it creates the branch of that unit from the base. It never resets a base that diverged and never deletes the base or a production branch.
- In a driven session, every push, pull request, merge, and declared command goes to the session that drives it (driven-self-answer-1).
- Then production, each item of the line apart: a merge into the base when that is the production branch, a pull request from the base to another production branch (git-flow-14), or a declared command. Each carries a summary of what goes up in the `description` of its Bash call, which the permission prompt shows (git-flow-16); the prompt of the hook `ask` is the question. On a no nothing is retried. While the pull request into the base is not merged, by a no or because it waits in a queue, the skill stays on the branch: no production, no deletion, no branch for the next unit.
- With `gh` missing or not signed in, it pushes the branch and leaves the pull request and the merge to the owner. Once the owner says it is merged, it confirms it with git and goes on; a branch merged with squash cannot be confirmed so, and is kept (audit-2026-12-29-5).
- With no remote there is no push and no pull request: it merges locally.
- A unit is delivered before the skill decides whether to close the session.

## What it asks the owner

- One question at a time, with a recommendation.
- Each proposed check or line for the project's rules, accepted or not.
- One table of the learned lines, each with its place, accepted in one dialog or with some rows changed (subagent-learning-7).
- Each contradiction it finds between a shared page and the decisions.
- After a unit, whether to close the session here and continue in a clean one. The step reads the option Clean sessions itself (`${user_config.clean_sessions}`): `auto` closes without asking, `off` goes on in the same session, otherwise it asks (options-in-skills-1).
- For a whole work: whether to run [audit](audit.md) (when works closed since the last audit, there is none, or it found a contradiction), whether to run [audit-learning](audit-learning.md), and whether the work needs a new version, which it recommends as MAJOR, MINOR, or PATCH with the number. It recommends none when `Versioning:` says never, or while the pull request of the work is not merged in a declared project. On a yes it runs [release](release.md).
- What reaches production, a force push, the deletion of a branch not merged, tags, and releases remain the owner's decisions, and so is every push, pull request, and merge in a project that is not declared (R14).

## Connects to

- [define](define.md), which writes the spec this skill checks.
- [reviewer](reviewer.md), [audit](audit.md), [audit-learning](audit-learning.md), and [release](release.md).
- [wiki](wiki.md), [rules](rules.md), and [sessions](sessions.md).

Source: [plugins/playbook/skills/close/SKILL.md](../../plugins/playbook/skills/close/SKILL.md), [delivery.md](../../plugins/playbook/skills/close/delivery.md)
