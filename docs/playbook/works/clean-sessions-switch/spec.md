# Spec of the work clean-sessions-switch

Status: Accepted (clean-sessions-switch-3)
Learned: 2026-11-30

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

When a task is done and the next differs, the playbook asks whether to close and go on in a clean session (ask-to-clear-2), as Claude Code's best practices recommend. Some users prefer to keep working in the same context. A line in `CLAUDE.md` does not turn the question off: the live check of clean-sessions-switch-1 showed the rule winning over it. The switch removes the rule before the model reads it.

- Decided (clean-sessions-switch-2): a boolean option `clean_sessions` of the plugin's `userConfig`, titled "Clean sessions", default `true`. With `true` or no value, nothing changes.
- Decided (clean-sessions-switch-3): with `false`, `session-start.sh` prints `rules.md` without the line of ask-to-clear-2, as a driven session does (driven-mode-4), followed by this line, since `define` (step 11) and `close` (step 4) also ask:

  > Clean sessions are off (the playbook option in /config): where a rule or a skill says to ask whether to close and go on in a clean session, do not ask and do not tell the person to type `/clear`; go on in the same session.

- Decided (clean-sessions-switch-3): in a driven session the switch changes nothing, since the driven block already says "do not ask to close or clear the session".
- Decided (clean-sessions-switch-3): the section "Clean sessions" of the plugin's README, added by pull request #99, documents the option in `/config` in place of the line that does not work.

## Out of scope

- Turning the question off for one project alone (clean-sessions-switch-2).
- Changing the text of ask-to-clear-2, `define`, or `close`.

## Technology

Pages of Claude Code's documentation read on 2026-11-30, from `https://code.claude.com/docs/en/`.

| Need | Technology | Why |
|------|------------|-----|
| A per-user switch | `userConfig` of `plugin.json` | plugins-reference.md: "`type` \| Yes \| One of `string`, `number`, `boolean`, `directory`, or `file`"; "`default` \| No \| Value used when the user provides nothing: a string, number, boolean, or array of strings" |
| The hook reads it | `CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS` in the existing `session-start.sh` | plugins-reference.md: "`CLAUDE_PLUGIN_OPTION_<KEY>`: exported to hook processes for every option, with `<KEY>` uppercased." How a boolean is written in the variable is not documented; the live check of 2026-11-30 found `false` when set off, and no variable when left at its default |

Skills: none needed; the hook is plain shell (audit-2026-11-25-1).

## Check

- Offline: the hook's test with `CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS` set to off prints no line with `(ask-to-clear-2)` and prints the line above; with it on or unset, the output is the same as before the change. `rules.md` plus this repository's README plus the line stay under 9,000 characters.
- Live: in a throwaway repository, with the option set to off, `claude -p --plugin-dir plugins/playbook "<a task, then a different one announced>"` neither asks to close nor mentions `/clear`; with it on, it asks as today. The live check also records how a boolean reaches the variable, and the hook accepts that form.
- `product.md`, `docs/reference/sessions.md`, `docs/reference/session-start.md`, and the plugin's README name the option.
- Every check of `CLAUDE.md` passes.

## Units

| Unit | What it delivers | Check | Status |
|------|------------------|-------|--------|
| switch | The option in `plugin.json`, the hook's branch, its tests, the README section corrected, and the reference pages. | The work's check above. | Done |
