# wiki-readme

The hook `wiki-readme` loads the project's wiki README into the start of every session.

## When it runs

- At `SessionStart`, in every session, next to [session-start](session-start.md) and [adopt](adopt.md).

## What it reads

- `docs/playbook/README.md` at the root of the git repository, also when the session starts in a subfolder; without a git repository, the session's folder.

## What it writes

- Nothing to disk. It prints the README to the session's context, headed "The wiki: docs/playbook/README.md". With no README it prints nothing.
- A README over 9,000 characters, counted in bytes, is not printed: one line asks Claude to read it first and shorten it. Claude Code replaces a hook's output over 10,000 characters with a file path.
- It is a hook of its own because Claude Code measures the output of each hook on its own, "even when several hooks run for the same event" ([hooks](https://code.claude.com/docs/en/hooks.md), read 2026-12-23), so the README does not share that cap with the rules (readme-budget-1).

## What it asks the owner

- Nothing.

## Connects to

- [wiki](wiki.md), whose README it loads, and [session-start](session-start.md), which loads the rules.
- [audit](audit.md), whose setup part reports a README over the 9,000 characters with `startup-context.sh`.

Source: [plugins/playbook/hooks/wiki-readme.sh](../../plugins/playbook/hooks/wiki-readme.sh), wired in [hooks.json](../../plugins/playbook/hooks/hooks.json)
