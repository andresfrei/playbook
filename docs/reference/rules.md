# rules

The rules are a short file of about 50 lines that the playbook loads at the start of every session, in every project where it is on, except the two rules for `builder` mode, which load only when the Build mode is `builder`.

## What they are

- "The owner" is the person Claude works for. The owner's rules in `~/.claude/CLAUDE.md` and a project's own rules, in its `CLAUDE.md` or `.claude/rules/`, add to these and win over them; the hooks that ask before heavy actions ask anyway.
- They are grouped as talking to the owner, deciding, the wiki, building, learning, and delivering. Most carry a number, from R1 to R24 with gaps, so decisions and skills can cite them.
- What they say, in short:
  - Reply in the owner's language; write code, documentation, and commits in English. Answer briefly. Ask one question at a time, with a recommendation. Verify before stating.
  - Define a change larger than a small one with [define](define.md) before it is built. Only the owner decides; record each decision with the owner's words. Heavy actions are asked for, light ones done, medium ones asked once (R18).
  - Keep the wiki true to the code, and write it so any agent understands it without the conversation.
  - Choose the simplest solution, climbing R9's ladder (no code, standard library, platform feature, a dependency already in the project, local code, a new dependency or abstraction last) and never collapsing a seam the design asks for; a change in behaviour comes with its tests; a risky change is read by [reviewer](reviewer.md) before delivery (R20).
  - Build mode `main` or `builder` says who builds each unit; see [build-mode](build-mode.md). Ask whether to close and continue in a clean session at the end of a task or unit; see [sessions](sessions.md).
  - When the same mistake happens twice, propose one line for the project's rules.
  - Conventional commits with no AI attribution (R13). What reaches production, a force push, the deletion of a branch not merged, tags, and releases are the owner's decisions; in a project that declares `Base branch:` and `Production:`, a push, pull request, or merge that does not reach production is not asked, and elsewhere each is (R14).

## When they load

- The hook [session-start](session-start.md) prints them at the start of each session; the hook [wiki-readme](wiki-readme.md) prints the project's `docs/playbook/README.md` apart.
- The two rules for `builder` mode, the ones about evaluating the load of a brief and about building independent units at the same time, are printed only when the Build mode is `builder`, in every kind of session. The line that defines the mode is printed always. The hook reads the mode as [build-mode](build-mode.md) says.
- A session in which the mode changes to `builder` gets those two rules at its next start; `SessionStart` runs again on `/clear` and after a compaction.

## Connects to

- [session-start](session-start.md), which loads them, and [ask](ask.md), which enforces R14.
- [define](define.md), [close](close.md), [builder](builder.md), [reviewer](reviewer.md).
- [wiki](wiki.md), [build-mode](build-mode.md), and [sessions](sessions.md).

Source: [plugins/playbook/rules.md](../../plugins/playbook/rules.md)
