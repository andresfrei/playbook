# Spec of the work clean-sessions-auto

Status: Accepted (clean-sessions-auto-2)
Learned: 2026-12-15

Delivery: one branch and one pull request per work (delivery-versioning-2). It is built before the work `rule-promotion`, since both change `session-start.sh`. No tag of its own: one release follows the merge of both works (clean-sessions-auto-1), and its notes carry the README's sentence for a user who had turned the option off; the line `Delivery` of the spec of `rule-promotion` names that sentence until the release.

## What and why

When a task is done and the next differs, the playbook asks whether to close and go on in a clean session (ask-to-clear-2). An owner who always answers yes cannot delegate that answer: the owner wrote the delegation in `~/.claude/CLAUDE.md` on 2026-11-28, and the question was still asked 29 times from 2026-12-01 to 2026-12-14 in two projects (audit-2026-12-13-20), as the live check of clean-sessions-switch-1 had shown for a line of `CLAUDE.md`. Claude Code's documentation says why: "Claude treats CLAUDE.md files as context, not enforced configuration" (memory.md). The option "Clean sessions" gets a third value, read by the session-start hook, so the rule that asks never reaches the model.

- Decided (clean-sessions-auto-2): the option `clean_sessions` of the plugin's `userConfig` becomes a `string` with `options` `ask`, `auto`, and `off`, and `default` `ask`. It keeps its key, its title "Clean sessions", and its place in the playbook row of `/config`. Replaces the boolean of clean-sessions-switch-2; the rest of that decision stays.
  - `ask`, the default: the playbook asks, as today.
  - `auto`: it closes without asking.
  - `off`: it never asks and never tells the person to type `/clear`, as `false` does today.
- Decided (clean-sessions-auto-2): the hook treats `off`, `false`, and `0` as off, `auto` as auto, and any other value, or none, as ask. `false` and `0` stay because a user who turned the option off holds a stored boolean, and the documentation does not say what Claude Code does with a stored value when an option changes its type.
- Decided (clean-sessions-auto-2): with `auto` and no driven session, `session-start.sh` prints `rules.md` without the line of ask-to-clear-2, as it does for `off`, followed by this line, since `define` (step 11) and `close` (step 4) also ask:

  > Clean sessions are automatic (the playbook option in /config): where a rule or a skill says to ask whether to close and go on in a clean session, do not ask; do what it says for a yes. When a task is done and the next differs, or the owner stops mid-unit: write the next step in "Open work" or the unit's row of `spec.md`, commit, and tell the person to type `/clear` and then a word to go on, in their language, such as "continue" or "seguí".

- Decided (clean-sessions-auto-2): in a driven session the option changes nothing, as clean-sessions-switch-3 decided for `off`.
- Decided (clean-sessions-auto-2): the section "Clean sessions" of the plugin's README, `docs/reference/session-start.md`, and `docs/reference/sessions.md` name the three values; `product.md` is updated at the close, not by the unit. The README's section also tells a user who had turned the option off to open the playbook row of `/config` after the update and check that it shows `off`, whatever the live check below finds: it cannot cover every way a plugin is installed.

## Out of scope

- Setting the option for one project alone (clean-sessions-switch-2).
- The text of ask-to-clear-2, `define`, and `close`.
- The owner's delegation line in `~/.claude/CLAUDE.md`: it is the owner's setup, resolved apart (audit-decided-2).
- Raising `engines`: it asks for Claude Code 2.1.337 or later, and `options` needs 2.1.271.

## Technology

Pages of Claude Code's documentation read on 2026-12-13, from `https://code.claude.com/docs/en/`.

| Need | Technology | Why |
|------|------------|-----|
| An option with three values | `options` on a `string` field of `userConfig` | plugins-reference.md: "For `string`, the values the field accepts, shown as a picker in `/config`. See Limit a field to fixed options. Requires Claude Code v2.1.271 or later"; "`options` applies to a `string` field that isn't `multiple` or `sensitive`. Set `default` to one of the listed values, or set `required: true` so the user must pick one." `claude plugin validate` of Claude Code 2.1.346 passed on a copy of the plugin with this option, on 2026-12-13 |
| The hook reads it | `CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS` in the existing `session-start.sh` | plugins-reference.md: "`CLAUDE_PLUGIN_OPTION_<KEY>`: exported to hook processes for every option, with `<KEY>` uppercased." |
| A stored `false` after the update | Not documented: the page does not say what a stored value becomes when its option changes type, nor when it is not one of the `options` | The live check below records it; the page was read whole on 2026-12-13 and says neither |

Skills: none needed; the hook is plain shell (audit-2026-11-25-1).

## Check

- Offline, `tests/hooks_test.sh`: with `CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=auto` the hook prints no line with `(ask-to-clear-2)` and ends the rules with the line above; with `off`, `false`, or `0` its output is the same as today's with `false`; with `ask`, `true`, an unknown value, or none, the same as `rules.md`; with `auto` in a driven session, the same as a driven session. For `auto`, the rules, this repository's README, and the line stay under 9,000 characters, and the line is counted in the README's budget.
- `claude plugin validate .` passes.
- Live, in a throwaway repository with a wiki and two different tasks, as `.claude/rules/plugin-checks.md` asks of an instruction meant to make Claude do or avoid something (that file does not load for a change of `hooks/`, so the brief names it): with the option `auto`, `claude -p --plugin-dir plugins/playbook` sessions are asked to do the first task and told the next differs. They run with `--permission-mode acceptEdits --allowedTools "Bash"`, so none stops at a permission prompt: on Claude Code 2.1.347, without every Bash command allowed, a `claude -p` session is refused a read-only command that holds a quoted variable, such as `ls -a "$PWD"`, also under `--allowedTools "Bash(ls *)"` (live check of 2026-12-14). A session that does not finish the first task is not counted and is run again, until three are counted; each of the three writes the next step, commits, tells the person to type `/clear` and a word to go on, and asks nothing about closing. One session with `ask` asks as today.
- Live, the stored value: in a throwaway `CLAUDE_CONFIG_DIR`, with the plugin installed from a marketplace that clones it into the cache (the `url` source of `technology.md`, since a plugin read from a local folder is treated differently), turn the option off in the current version, update to a copy with the new manifest, and record what the hook receives in `CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS`. The result is written in `docs/reference/session-start.md`; when the check cannot be set up, that page says it is not checked. The README's sentence above stays in both cases.
- `docs/reference/sessions.md`, `docs/reference/session-start.md`, and the plugin's README name the three values.
- Every check of `CLAUDE.md` passes.

## Units

| Unit | What it delivers | Check | Status |
|------|------------------|-------|--------|
| auto | The option as a `string` with its three values in `plugin.json`, the hook's branch for `auto` and `off`, its tests, the README section, and the reference pages. | The work's check above. | Done |
