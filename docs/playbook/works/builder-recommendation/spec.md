# Spec of the work builder-recommendation

Status: Accepted (builder-recommendation-4)

Learned: 2026-12-04

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why (builder-recommendation-1)

`define` asks the build mode only when neither `~/.claude/CLAUDE.md` nor `CLAUDE.local.md` holds the line `Build mode:` (build-mode-4). When the line says `main` and the spec comes out large, nothing suggests `builder`, the mode where the main session defines and verifies and the agent `builder` builds each unit, and where units that do not depend on each other run at the same time (builder-load-3).

After it writes the spec and before it asks for acceptance, `define` recommends `Build mode: builder` when the spec is large and the mode is `main`. It writes the line only on the owner's yes, and never switches the mode by itself. The recommendation says plainly what the mode gains: fewer manual handoffs and units built in parallel, not fewer tokens.

## What changes

1. `define`, after it writes the spec, reads the mode: the line of `CLAUDE.local.md`, else the line of `~/.claude/CLAUDE.md` (build-mode-2). When the mode is `main` and the spec holds two or more units that change different files and none uses what another builds (builder-load-2, builder-recommendation-2), it asks once, in one dialog, whether to switch to `builder` for this project, recommending yes.
2. On a yes, it writes `Build mode: builder` in the project's `CLAUDE.local.md`, replacing a line `Build mode:` already there, never in `~/.claude/CLAUDE.md` (builder-recommendation-3). On a no, the mode stays `main`; the no is not recorded as a decision, since the mode is the developer's choice and not the project's (build-mode-1).
3. When no line exists at all, the dialog of build-mode-4 puts `builder` first as the recommended option when the spec is large by the same measure, and `main` first otherwise; it does not ask twice. (builder-recommendation-4)
4. The acceptance message of step 11 follows the mode as it stands after the answer (build-mode-6).
5. `product.md`, item 1 or 2, says that `define` recommends `builder` for a large spec under `main` and writes the line only on a yes.

## Out of scope

- Switching the mode without asking, or writing it in `~/.claude/CLAUDE.md` (builder-recommendation-1, builder-recommendation-3).
- Recommending `main` when the mode is `builder` and the spec is small.
- A count of units, files, or tokens as the measure (builder-load-2).
- Recommending during `close` or between units: only `define`, once per work.

## Check

- `check-wiki.sh`, the tests, `shellcheck`, and `claude plugin validate .` pass.
- Live check, in a throwaway repository whose `CLAUDE.local.md` says `Build mode: main`: `claude -p --plugin-dir plugins/playbook` with a request to define a change of two independent units shows the recommendation dialog; with a change of one unit, it does not. The data it writes under `~/.claude/plugins/data/playbook-inline/` is removed afterwards.

## Units

| Unit | What | Check | State |
|------|------|-------|-------|
| recommend | Changes 1 to 5 | The check above | Done |
