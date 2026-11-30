# session-start

The hook `session-start` loads the playbook's rules, and the project's wiki README when there is one, into the start of every session.

## When it runs

- At `SessionStart`, in every session. [adopt](adopt.md) runs after it.

## What it reads

- `rules.md` of the plugin, see [rules](rules.md).
- `docs/playbook/README.md` at the root of the git repository, also when the session starts in a subfolder; without a git repository, the session's folder.
- The plugin option `language`, and the record `language-asked` in the plugin's data folder.
- The environment variable `PLAYBOOK_DRIVEN_BY`, see Driven session below.

## What it writes

- It prints to the session's context, in this order:
  1. The language. When the option `language` is set, a line telling Claude to reply in it. When the option is empty and no `language-asked` record exists, a line telling Claude to ask the person once, with `AskUserQuestion`, which language to reply in, and to point them to the playbook row of `/config` to save it; the hook then creates the record. Without a plugin data folder nothing is asked.
  2. The rules.
  3. The wiki README, headed "The wiki: docs/playbook/README.md". The rules and the README must fit together in 9,000 characters, under the 10,000-character cap of hook output; when the README is too long, the hook prints a line asking Claude to read it first and shorten it instead.
  4. Again the line to talk in the chosen language, when the option is set.
- With the option `clean_sessions` off (`false` or `0`) and no driven session, the hook prints the rules without the line of `ask-to-clear-2`, then one line saying not to ask to close and not to tell the person to type `/clear`; the README budget counts that line (clean-sessions-switch-2, clean-sessions-switch-3).
- It writes no project file. The only file it creates is the `language-asked` record.

## Driven session

- A launcher marks a session that no person answers with `PLAYBOOK_DRIVEN_BY=<session name>`, in its environment or in the `env` of a settings file passed with `--settings`.
- The hook then prints the rules without the line of `ask-to-clear-2`, followed by a block (driven-self-answer-1, driven-self-answer-3, driven-self-answer-5): the session answers by itself, with the recommended option, what the project's decisions, rules, and the playbook support, and goes on; when the answer is a decision (R7), it records it in `decisions.md` with "Who decided" naming the driven session (driven-self-answer-2). It sends to that session with SendMessage, in text with the type first, only a Product, Scope, Clarify, or Remote question, any question it cannot answer that way, a push, pull request, merge, release, or secret, and anything it would write outside the project's folder, as a proposal; then it ends the turn and opens no dialog. It asks no language and creates no `language-asked` record; the lines of the option `language` still print. The README budget counts the block.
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
