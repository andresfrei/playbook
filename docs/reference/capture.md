# capture

The hook `capture` stores each dialog the owner answers, so the plugin can learn from them later (dialog-learning-2).

## When it runs

- At `PostToolUse` of the tool `AskUserQuestion`, after the owner answered.

## What it reads

- The hook's input, as it arrives: the questions, their options, and the answers.

## What it writes

- One line per answered dialog in `dialogs.jsonl`, at `$CLAUDE_PLUGIN_DATA/dialogs.jsonl`: the plugin's data folder, under `~/.claude/plugins/data/<plugin id>/`. A line holds the UTC time and the hook's input, with raw newlines removed: the text of the questions, their options, and the answers, of every project. The file stays on the machine.
- It parses nothing. With no data folder it writes nothing. It prints nothing and always exits 0, so it never blocks an answer.

## The filter

- Before it writes a line, it covers what looks like a secret with `[redacted]` and keeps the rest, so the line stays valid JSON (review-5-8-1). `import-dialogs.sh` applies the same filter. It is the sed script [redact.sed](../../plugins/playbook/scripts/redact.sed), which replaces only the characters of the secret (for a private key, the whole block from its `BEGIN` line to its `END` line), never a quote or a backslash escape.
- These patterns are covered:
  - Token prefixes: `sk-`, `ghp_` and the other GitHub prefixes `gho_`, `ghu_`, `ghs_`, `ghr_`, `github_pat_`, `AKIA` and `ASIA` (AWS access key ids), and `xoxb-`, `xoxp-`, `xoxa-`, `xoxr-`, `xoxs-` (Slack). A prefix counts after a character that is not a letter, a digit, or `_`, and only with a minimum token length, so words such as `task-` or `skill` are kept.
  - `-----BEGIN … PRIVATE KEY-----` blocks, up to `-----END … PRIVATE KEY-----`, or to the end of the text when there is no END line.
  - The value after `password=`, `token=`, `secret=`, and `api_key=` (also `api-key=`), in any case.
- It is best-effort: a secret of a shape not in the list is kept, and so is a secret written in a way the patterns do not read, such as a password after `:`, one with spaces in it, the part of a value after `'`, `,`, `;`, `&`, or a quote, or a PGP private key block. Do not rely on it to keep a secret out of the file.
- If the filter file is missing, the hook writes no line, since a line with a secret is worse than a missing line; `import-dialogs.sh` says so and exits 1.

## The switch

- `PLAYBOOK_CAPTURE=off` turns the hook off (review-5-8-3): it writes nothing, creates no file or folder, prints nothing, and exits 0. Any other value, or none, leaves it on.
- Set it in the `env` key of a settings file: `~/.claude/settings.json` for every project, or `.claude/settings.local.json` for one project. Claude Code's settings reference says `env` "Set environment variables for every session and for the subprocesses Claude Code starts from it."

```json
{"env": {"PLAYBOOK_CAPTURE": "off"}}
```

- It stops new lines only: what `dialogs.jsonl` already holds stays. To remove it, delete the file (see the next section).
- It does not touch `import-dialogs.sh`, which still fills the file from the transcripts when `audit-learning` runs it.

## How long it keeps them

- `dialogs.jsonl` keeps every dialog with no limit (review-5-8-2): it grows with no limit and nothing deletes or shortens it.
- Deleting it is safe. It loses only the history `audit-learning` reads; the hook starts a new file at the next answer, and `audit-learning` can import the transcripts again once the marker `imported` is deleted.

## The import

- `sh plugins/playbook/scripts/import-dialogs.sh [PROJECTS_DIR]` fills `dialogs.jsonl` with the dialogs answered before the hook existed. `audit-learning` runs it on its first run (dialog-learning-6): the script writes the marker `imported` in the data folder before it looks for transcripts, also when it then finds none, so it runs once.
- It reads every `*.jsonl` under `PROJECTS_DIR` (default `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects`) and takes the lines that are an answered `AskUserQuestion` (a `toolUseResult` with `questions` and `answers`). Anything else is ignored.
- It appends, in time order, one line per dialog in the same file and shape as the hook's, with `"origin":"import"`; a line with no `origin` is from the hook. It skips every `tool_use_id` already in the file, so a second run adds none. It prints how many it imported and how many were already present.
- The transcript format "is internal to Claude Code and changes between versions" (sessions.md). When transcripts exist and none holds an answered dialog, it says so on stderr, writes nothing, and exits 1. It also exits 1 with no transcripts, with no `jq`, or with no `CLAUDE_PLUGIN_DATA`.

## What it asks the owner

- Nothing.

## Connects to

- [ask](ask.md) and [commit-check](commit-check.md), the `PreToolUse` hooks; this is the only `PostToolUse` hook.

Source: [plugins/playbook/hooks/capture.sh](../../plugins/playbook/hooks/capture.sh), wired in [hooks.json](../../plugins/playbook/hooks/hooks.json)
