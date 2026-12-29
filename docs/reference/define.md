# define

The skill `/playbook:define` defines a change with the owner before any code is written, and records each decision in the owner's words.

## When it runs

- The owner asks for a change larger than a small one: a feature, a new technology, or a new project.
- The owner asks to define, specify, or plan a change before it is built.
- It is not used for a small change, one that could be finished from the request and the diff alone.

## What it reads

- `docs/playbook/README.md`. When there is none and the repository already holds code, it offers to run [audit](audit.md) first.
- The `decisions.md` of every work, before each question, so it cites a decision that already answers instead of asking again.
- The project's code, so it asks only what the code cannot answer.
- For a new technology: its current documentation (version, limits, price), the technology's official repository for skills, then the results of `npx skills find` (telemetry off, `DISABLE_TELEMETRY=1`); `npx` is optional, and without it only the official repository is searched and the owner is told. It reads a skill's `SKILL.md` before proposing it (verifiable-work-4).
- The line `Build mode:` in `~/.claude/CLAUDE.md` and in `CLAUDE.local.md`.
- In a git repository, the lines `Base branch:` and `Production:` of `docs/playbook/technology.md`, which the hook [ask](ask.md) also reads; when one is missing, what the repository shows (the remote's default branch, CI workflows, deploy scripts and configuration) to propose it.
- For a risky spec, the findings of [reviewer](reviewer.md), which it shows to the owner.

## What it writes

- For a new project without a wiki, `docs/playbook/README.md` first.
- In a git repository, the work's branch, before the work's folder: from the base updated with `git pull --ff-only` (from the local base with no remote, from `<remote>/<base>` in a worktree with the base checked out elsewhere), named by the project's convention, else `feat/<work>`. A branch the owner already made for the work is kept, and a project's own rule wins (git-flow-2, git-flow-5, basics-15). It stops when the base diverged.
- The lines `Base branch:` and `Production:`, only on the owner's yes; on "not now", `Open`.
- A folder `docs/playbook/works/<name>/` with `spec.md` (what and why, out of scope, technology and skills chosen, the check, and the units) and `decisions.md` (one row per decision, with the owner's words).
- On a new technology, the link and the date of each check; `design.md` for a new project with an interface; a skill only after the owner says yes.
- For a risky spec (stored data, security, an interface others use, concurrency, delivery, untested code), once, after writing it: it runs [reviewer](reviewer.md) with no diff, shows the findings, fixes in the spec each one a decision or the code settles, asks about each one that needs a choice, checks each outside statement the reviewer reports as not checked (link and date), and writes the reviewer's "Learned" lines to the work's `learned.md` (spec-review-1, spec-review-2, spec-review-4).
- The line `Delivery:` in the spec, copied from `technology.md`.
- The line `Build mode:` in `~/.claude/CLAUDE.md` or `CLAUDE.local.md`, when neither has it and the owner chooses where.
- The accepted spec as a decision, and the work as the open work in `docs/playbook/README.md`, with its first unit named as the next one.
- It runs the [wiki](wiki.md) check and fixes what it lists. It writes no code, scaffold, or dependency until the owner accepts the spec.

## What it asks the owner

- One question at a time, with a recommendation, asking with `AskUserQuestion` when available.
- The type of change, which the owner may correct: a feature on the project's technology, a feature that adds or replaces a technology, or a new project.
- The interview itself: what the change does, for whom, what is out of scope, how it will be checked.
- The lines `Base branch:` and `Production:` when either is missing, once, in one dialog that shows both and says what they take away: a push, a pull request, and a merge that do not reach production are no longer asked. A driven session sends this question to the session that drives it. A line marked `Open` is not asked again.
- What to do with uncommitted changes, before it creates the branch.
- Each technology, skill, and design choice, and the optional lines `Delivery default:` and `Versioning:` for a new project.
- Whether to install or write a skill, after it has read the candidate.
- The build mode, once, when no file has it.
- Each finding of the reviewer that needs a choice.
- Acceptance of the spec, once; then whether to close the session and continue in a clean one. The step reads the option Clean sessions itself (`${user_config.clean_sessions}`): `auto` closes without asking, `off` goes on in the same session, otherwise it asks (options-in-skills-1).

## Connects to

- [audit](audit.md), offered when the project has code and no wiki.
- [reviewer](reviewer.md), which reads a risky spec before its acceptance.
- [close](close.md), which closes the work this skill defines.
- [builder](builder.md) and [build-mode](build-mode.md), which build the units.
- [wiki](wiki.md), [rules](rules.md), and [sessions](sessions.md).

Source: [plugins/playbook/skills/define/SKILL.md](../../plugins/playbook/skills/define/SKILL.md)
