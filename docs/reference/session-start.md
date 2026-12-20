# session-start

The hook `session-start` loads the playbook's rules, and the project's wiki README when there is one, into the start of every session.

## When it runs

- At `SessionStart`, in every session. [adopt](adopt.md) runs after it.

## What it reads

- `rules.md` of the plugin, see [rules](rules.md).
- `docs/playbook/README.md` at the root of the git repository, also when the session starts in a subfolder; without a git repository, the session's folder.
- The plugin option `language`, and the record `language-asked` in the plugin's data folder.
- The environment variable `PLAYBOOK_DRIVEN_BY`, see Driven session below.
- The Build mode, to know whether to print the two builder rules, see Build mode below.

## What it writes

- It prints to the session's context, in this order:
  1. The language. When the option `language` is set, a line telling Claude to reply in it. When the option is empty and no `language-asked` record exists, a line telling Claude to ask the person once, with `AskUserQuestion`, which language to reply in, and to point them to the playbook row of `/config` to save it; the hook then creates the record. Without a plugin data folder nothing is asked.
  2. The rules, without the two builder rules unless the Build mode is `builder`. With `builder_questions` `auto` in `builder`, they are left out too, and two other lines are printed after the rules (see below).
  3. The wiki README, headed "The wiki: docs/playbook/README.md". What is printed of the rules and the README must fit together in 9,000 characters, counted in bytes, under the 10,000-character cap of hook output; when the README is too long, the hook prints a line asking Claude to read it first and shorten it instead.
  4. Again the line to talk in the chosen language, when the option is set.
- The option `clean_sessions` has three values: `ask` (the default), `auto`, and `off` (clean-sessions-auto-2). Any value other than `off`, `false`, `0`, and `auto`, or none, is `ask`: the rules as they are. `false` and `0` are still read as `off`, since a user who turned the option off before the type changed holds a stored boolean.
  - `off`, with no driven session: the hook prints the rules without the line of `ask-to-clear-2`, then one line saying not to ask to close and not to tell the person to type `/clear` (clean-sessions-switch-2, clean-sessions-switch-3).
  - `auto`, with no driven session: the hook prints the rules without that line, then one line saying not to ask to close and go on in a clean session, but to write the next step, commit, and tell the person to type `/clear` and a word to go on.
  - The README budget counts the line of either value. A driven session is unchanged by the option.
  - The skills `define` (step 11) and `close` (step 4) also read the option, as `${user_config.clean_sessions}` in the step's text (options-in-skills-1). Live check of 2026-12-19, Claude Code 2.1.353, with `--plugin-dir` and the option set by `--settings '{"pluginConfigs":{"playbook@inline":{"options":{"clean_sessions":"auto"}}}}'`: with `auto`, 3 of 3 `define` sessions reaching step 11 and 3 of 3 `close` sessions reaching step 4 committed and told the line to type, asking nothing about closing; with the option unset, the skill received the default `ask` (not the reference left as written), and 1 `define` and 2 `close` sessions asked in text and did not commit. Counted from the commits, since `AskUserQuestion` is not a tool of `claude -p`. Those sessions also got the hook's `auto` line, so a second run, at close, separated the step from the hook: with `--settings` adding `"disableAllHooks":true` to the option `auto`, on fixtures `reviewer` read first, 3 of 3 `define` sessions and 3 of 3 `close` sessions received `auto` in the step, committed, and told the line to type, with no hook output and no question about closing. Not checked: `off`, a driven session, an interactive session.
  - A value stored before the option changed type, live check of 2026-12-14 on Claude Code 2.1.347, in a throwaway `CLAUDE_CONFIG_DIR`, with the plugin installed from a marketplace whose entry has a `url` source, so it is cloned into the cache: the option turned off in 5.11.2 with `claude plugin configure --values-stdin` is stored as `"clean_sessions": false` under `pluginConfigs` in `settings.json`. After the update to a copy with the new manifest, `settings.json` still holds `false`, the hook receives `false` in `CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS` and prints the line of `off`, and `claude plugin configure --json` lists the option as unset, with `ask` as its input. The option stays off, but its row can show `ask` until the user picks `off` there. Not checked: the row of `/config` itself, which needs an interactive session, and a plugin installed another way.
- The option `builder_questions` has two values: `ask` (the default) and `auto` (builder-questions-3). Any other value, or none, is `ask`: the rules as they are.
  - `auto`, with the Build mode `builder` and no driven session: the hook prints the rules without the two lines ending in `(builder-load-2)` and `(builder-load-3)`, and after the rules, and after the line of `clean_sessions` when there is one, two lines that keep those IDs: to split a unit too large for one `builder`, and to build independent units at the same time, without asking, and to record each as a decision, "Who decided" `Claude, by the playbook option Builder questions`.
  - The README budget counts the two lines. In `main` and in a driven session the option changes nothing.
- It writes no project file. The only file it creates is the `language-asked` record.

## Build mode

- The two lines of `rules.md` that end in `(builder-load-2)` and `(builder-load-3)`, the rules for `builder`, are printed only when the Build mode is `builder` (rule-promotion-4). The line that defines the mode stays in every session.
- The hook reads the mode from a whole line, `Build mode: builder` or `Build mode: main`. The line may also be a list item with no indentation, with the marker `-` or `*` and then spaces or tabs, such as `- Build mode: builder` (rule-promotion-10); an indented item is no line. Trailing spaces or a CR are allowed, anything else on the line makes it no line. It looks first in `CLAUDE.local.md` at the root of the git repository, where it also finds the wiki, and then in `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md`. The first file with a line decides, so the local line wins. With no line, or no file, the mode is `main`.
- The user's file is the one of `CLAUDE_CONFIG_DIR` when that variable is set, since Claude Code 2.1.347 no longer loads `~/.claude/CLAUDE.md` then (rule-promotion-5). Not verified: that a hook process receives that variable; without it the hook reads `~/.claude/CLAUDE.md`.
- The two lines are left out the same way in every kind of session: a person's with `clean_sessions` `ask`, `auto`, and `off`, and a driven one. The README budget counts what is printed, so a project in `main` has the bytes of those two lines left over; with `builder` the output is what it was, unless `builder_questions` is `auto`.
- Accepted limit: a session in which the mode changes to `builder` gets the two rules at its next start. `SessionStart` runs again on `/clear` and after a compaction.

## Driven session

- A launcher marks a session that no person answers with `PLAYBOOK_DRIVEN_BY=<session name>`, in its environment or in the `env` of a settings file passed with `--settings`.
- The hook then prints the rules without the line of `ask-to-clear-2`, followed by a block (driven-self-answer-1, driven-self-answer-3, driven-self-answer-5): the session answers by itself, with the recommended option, what the project's decisions, rules, and the playbook support, and goes on; when the answer is a decision (R7), it records it in `decisions.md` with "Who decided" naming the driven session (driven-self-answer-2). It sends to that session with SendMessage, in text with the type first, only a Product, Scope, Clarify, or Remote question, any question it cannot answer that way, a push, pull request, merge, release, or secret, and anything it would write outside the project's folder, as a proposal; then it ends the turn and opens no dialog. It asks no language and creates no `language-asked` record; the lines of the option `language` still print. The README budget counts the block, and the two builder rules are left out unless the mode is `builder`.
- A value with a newline, a double quote, or over 200 characters is ignored: the hook prints the rules for a person and one line saying so.
- Unset or empty, nothing changes.

## What it asks the owner

- Nothing itself. When the language is not set and not yet asked, it tells Claude to ask once.

## Connects to

- [rules](rules.md) and [wiki](wiki.md), the content it loads.
- [adopt](adopt.md), the other `SessionStart` hook.
- [sessions](sessions.md), on why the start is kept small.
- [audit](audit.md), whose setup part measures the same 9,000-character budget with `startup-context.sh`.

Source: [plugins/playbook/hooks/session-start.sh](../../plugins/playbook/hooks/session-start.sh), wired in [hooks.json](../../plugins/playbook/hooks/hooks.json)
