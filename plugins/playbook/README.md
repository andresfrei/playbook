# playbook

A Claude Code plugin that helps you build software fast: it defines each change with you before code, records your decisions in your words, and learns from its own mistakes.

```sh
claude plugin marketplace add andresfrei/playbook
claude plugin install playbook@playbook
```

Or in one command: `claude plugin install playbook --marketplace andresfrei/playbook`.

It needs Claude Code 2.1.337 or later (`engines` in `plugin.json`). Since Claude Code 2.1.323 a plugin outside its stated range is not installed or updated; in a check of a copy cloned from a URL, Claude Code refused with `` it needs Claude Code >=2.1.337, this is <your version>. Run `claude update`. ``. Claude Code 2.1.76 to 2.1.322 ignores the field, and versions before 2.1.76 reject the manifest with an `Unrecognized key` error, so update Claude Code first.

Each piece is described in the [reference](../../docs/reference/README.md).

## Delivery

Two lines in your project's `docs/playbook/technology.md` say where a change can go without asking you:

```text
Base branch: staging
Production: branch `main`
```

`Base branch:` is the branch works start from and are merged into. `Production:` is what puts a change in production by itself: `none`, a branch (``Production: branch `main` ``), a command (``Production: command `wrangler deploy` ``), or several separated by commas.

With both lines, a push, a pull request, and a merge that do not reach production are no longer asked, and `/playbook:close` does them and deletes the merged branch. Always asked: what reaches production, a release, and what cannot be undone, such as a force push. Without the lines, every push, pull request, and merge is asked. The [`ask` page](../../docs/reference/ask.md) lists every case.

## Clean sessions

When a task is done and the next one differs, Claude asks whether to close and go on in a clean session; on a yes it writes the next step, commits it, and tells you to type `/clear` and then a word to go on in your language, such as "continue" or "seguí". It follows Claude Code's best practices: "`/clear` between unrelated tasks. It costs nothing, and it means the next task doesn't keep paying for the previous one's history."

The option "Clean sessions" in the playbook plugin's row of `/config` has three values, and applies to every project:

- `ask`, the default: Claude asks, as above.
- `auto`: Claude does not ask; it closes as if you had said yes, writing the next step, committing, and telling you to type `/clear` and a word to go on.
- `off`: Claude never asks and never tells you to type `/clear`; it goes on in the same session.

A line in `CLAUDE.md` does not work: the plugin's rule wins over it (clean-sessions-switch-1). If you had turned the option off before this update, open the playbook row of `/config` after updating and check that it shows `off`; pick `off` there if it shows another value.

## Builder questions

In Build mode `builder`, Claude asks before it splits a unit too large for one `builder` and before it builds independent units at the same time. The option "Builder questions" in the playbook plugin's row of `/config` has two values, and applies to every project:

- `ask`, the default: Claude asks, as above.
- `auto`: Claude does both without asking and records each as a decision, with "Who decided" `Claude, by the playbook option Builder questions`.

It applies only in Build mode `builder`; in `main` and in a driven session it changes nothing. A line in `CLAUDE.md` does not turn the questions off: Claude Code's documentation says "Claude treats CLAUDE.md files as context, not enforced configuration", and the plugin's rule wins over it (builder-questions-3).

## Driven sessions

A launcher that drives a session, with no person at its terminal, marks it with `PLAYBOOK_DRIVEN_BY=<session name>`, in its environment or in the `env` of a settings file passed with `--settings`. The session answers by itself, with the recommended option, what the project's decisions, rules, and the playbook support, and records a decision (R7) in `decisions.md` with "Who decided" naming the driven session. It sends to the driving session, in text with SendMessage, only Product, Scope, Clarify, or Remote questions, any question it cannot answer that way, push, pull request, merge, release, a command that reaches production, secrets, and writes outside the project's folder, and opens no dialog. Without the variable nothing changes.

## Memory

Playbook uses a memory search tool when one is present: `define` searches it before interviewing you about a change, and `close` saves to it only each learned line it sorts as "what happened and the cause found". Decisions are not saved to the memory; they live only in `decisions.md` (memory-scope-7). It needs no setting. To turn it off, disable or uninstall that MCP server, also per project from `/mcp` (memory-search-2).

## Suggestions

`/playbook:suggest` sends a suggestion or a bug about playbook to its repository as a GitHub issue, only when you ask for it. Nothing of your project goes in it, no code, paths, names, or data, and nothing is sent without your yes to the full text, shown with a translation into your language.

## Data it keeps

The plugin keeps one line per answered dialog, with the question and answer text of every project, in `~/.claude/plugins/data/<id>/dialogs.jsonl` on your machine, never in a repository. `claude plugin uninstall` deletes that folder unless you pass `--keep-data`.
