# build-mode

Build mode says who builds each unit of a spec.

## The line

One line, in `~/.claude/CLAUDE.md` for every project or in the project's `CLAUDE.local.md` for one:

- `Build mode: main`: the main session builds, with `/clear` and `/model sonnet` between units.
- `Build mode: builder`: the agent [builder](builder.md) on Sonnet builds from a brief, and the main session verifies with the tests and the diff.

The local line wins; with no line it is `main`. [define](define.md) asks once when neither file has it.

The hook [session-start](session-start.md) reads the same line to decide what it prints (rule-promotion-4): a whole line, which may also be a list item with no indentation (`- Build mode: builder` or `* Build mode: builder`; rule-promotion-10), in `CLAUDE.local.md` at the root of the repository and else in `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md`. When `CLAUDE_CONFIG_DIR` is set, Claude Code does not load `~/.claude/CLAUDE.md`, so the hook reads the file of that folder. Not verified: that a hook process receives that variable; without it the hook reads `~/.claude`. The audit's table of what loads at startup reads the mode the same way.

## In builder mode

- The two rules for `builder`, on evaluating the load and on building independent units at the same time, load only in this mode, in every kind of session. In `main` they are not printed.
- A session in which the mode changes to `builder`, as the step of [define](define.md) that asks for the mode can do, gets those two rules at its next start: `SessionStart` runs again on `/clear` and after a compaction.
- The main session proposes to split a unit too large for one builder, and to build independent units at the same time. You decide.
- It verifies each unit with the tests and the diff, and with [reviewer](reviewer.md) when the change is risky.

## Connects to

- [builder](builder.md), [reviewer](reviewer.md), [define](define.md), [close](close.md).
- [rules](rules.md), which state the mode, and [sessions](sessions.md).

Source: [plugins/playbook/rules.md](../../plugins/playbook/rules.md)
