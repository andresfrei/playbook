# Spec of the work options-in-skills

Status: Accepted (options-in-skills-1)

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

The option "Clean sessions" reaches the model only through the session-start hook, which prints a line after the rules: with `auto`, "where a rule or a skill says to ask whether to close and go on in a clean session, do not ask; do what it says for a yes". A huellitas-id session of 2026-12-19 got that line and still asked at the end of `define`: the skill's step 11, "Then ask with `AskUserQuestion` whether to close here", read hours after the session-start line, won (audit-2026-12-19-4). The same question in `close` step 4 did not hold either (audit-2026-12-18-4, audit-2026-12-19-3).

The fix puts the option's value in the step itself. Claude Code substitutes `${user_config.KEY}` "in MCP server config, LSP server config, exec-form hook `args`, and skill and agent content. In skill and agent content, only non-sensitive values are substituted, and a sensitive value there becomes a placeholder" ([plugins-reference], read 2026-12-19). `clean_sessions` is not sensitive. Seen working on 2026-12-19: this session's `define` received its argument with `${user_config.clean_sessions}` already replaced by `auto`.

Each of the two steps reads `The option Clean sessions is ${user_config.clean_sessions}.` and says, by value, what to do:

- `auto`: do not ask; do what the step says for a yes (commit, and tell the owner the line to type).
- `off`, `false`, or `0` (a value stored before the option changed type, as `docs/reference/session-start.md` records): do not ask and do not tell the owner to type `/clear`; go on in the same session.
- Any other value, the text left unsubstituted included: ask, as today.
- A driven session follows its session-start block, which already says not to ask to close.

The hook's lines for `auto` and `off` stay: they serve the rule ask-to-clear-2 of `rules.md`, which the hook prints.

## Out of scope

- The option `builder_questions`: its questions come from `rules.md`, which the hook already prints without them under `auto` (builder-questions-3); no skill step asks them.
- Changing the hook or `rules.md`.
- `audit-learning` counting the question again: the next audit after the release does.

## Technology

Claude Code's own substitution, no new piece.

| Need | Source | Checked |
|------|--------|---------|
| The value in skill content | [plugins-reference]: quoted above | Read 2026-12-19; seen working in this session |
| The value when the option is unset | [plugins-reference]: `default` is the "Value used when the user provides nothing"; it does not say whether skill content then gets the default or the reference unchanged | Not documented: the live check records it; the step treats both as `ask` |
| `--plugin-dir` sessions | Not documented how a saved option reaches a plugin loaded with `--plugin-dir` | The live check finds it; when it cannot set the option that way, it uses a throwaway `CLAUDE_CONFIG_DIR` with the plugin installed from a marketplace, as clean-sessions-auto did, and says so |

[plugins-reference]: https://code.claude.com/docs/en/plugins-reference.md

## Check

- Offline: a test in `tests/` checks that `skills/define/SKILL.md` and `skills/close/SKILL.md` each hold `${user_config.clean_sessions}` in the step that asks to close, and `claude plugin validate .` passes (it reports a reference to an undeclared option as an error).
- The checks of `CLAUDE.md` pass.
- Live, per unit, as `.claude/rules/plugin-checks.md` asks of an instruction meant to make Claude do or avoid something, with `--settings '{"claudeMdExcludes":["<home>/.claude/CLAUDE.md"]}'` and `--permission-mode acceptEdits --allowedTools "Bash"`, in a throwaway repository whose fixture `reviewer` reads once first: with the option `auto`, three counted sessions reach the step (a session that does not reach it is run again) and each commits, tells the person the line to type, and asks nothing about closing; one session with the option unset asks as today. The result, unset included, is written in `docs/reference/session-start.md`.
- `docs/reference/define.md`, `docs/reference/close.md`, and `docs/reference/sessions.md` say the step reads the option itself.

## Units

| Unit | What it delivers | Check | Status |
|------|------------------|-------|--------|
| define-step | `define` step 11 reads the option, its test, `docs/reference/define.md`. | Offline test and live check of `define` reaching step 11. | Pending |
| close-step | `close` step 4 reads the option, its test, `docs/reference/close.md`. | Offline test and live check of `close` of a unit reaching step 4, with a fixture whose change only reads. | Pending |

The two units change different files and neither uses what the other builds; `docs/reference/sessions.md` and `docs/reference/session-start.md` are written after both, by the main session.
