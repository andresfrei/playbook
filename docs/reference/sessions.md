# sessions

Why sessions are short.

## Why

The context each request carries is what costs. Claude Code's documentation: "Use `/clear` to start fresh when switching to unrelated work"; "Each model has its own cache. Switching with `/model` means the next request reads the entire conversation history with no cache hits"; "Pick your model and effort level at the top of a session."

## What the playbook does

- It cuts a session where the handoff is already written: at the end of a task when the next is a different one, and after a unit, it asks whether to close there. On a yes you type `/clear`, since Claude cannot run built-in commands. The option "Clean sessions" of the plugin's row in `/config` has three values for every project: `ask` (the default) asks; `auto` closes without asking, writing the handoff, committing, and telling you to type `/clear`; `off` never asks and never tells you to type `/clear` (clean-sessions-switch-2, clean-sessions-switch-3, clean-sessions-auto-2). Besides the session-start hook, the steps that ask to close, step 11 of `define` and step 4 of `close`, read the option themselves through `${user_config.clean_sessions}`, which Claude Code fills in when the skill loads, so the value holds hours after the session started (options-in-skills-1).
- Choose the model at the start, not mid-way.
- A fresh session beats `--resume`, since "your first message after a break longer than the cache lifetime misses the cache and reprocesses your full context."
- For cheaper searches, copy `extras/Explore.md` to `~/.claude/agents/`: it runs Claude Code's Explore on `haiku`.

## Connects to

- [define](define.md) and [close](close.md), which ask whether to close the session.
- [build-mode](build-mode.md), [rules](rules.md), and [session-start](session-start.md).

Source: [plugins/playbook/extras/Explore.md](../../plugins/playbook/extras/Explore.md)
