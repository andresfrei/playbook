# Spec of the work builder-questions

Status: Accepted (builder-questions-3)

Learned: 2026-12-18

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

In `Build mode: builder` the plugin's rules builder-load-2 and builder-load-3 make Claude stop and ask: whether to split a unit too large for one `builder`, and whether to build independent units at the same time. The owner delegated both answers in `~/.claude/CLAUDE.md`, and the questions were still asked 18 and 3 times, all in huellitas-id (audit-2026-12-15-7): the plugin's rule wins over a line of `CLAUDE.md`, as clean-sessions-switch-1 found for the question of ask-to-clear-2. Claude Code's documentation says why: "Claude treats CLAUDE.md files as context, not enforced configuration" (memory.md). An option read by the session-start hook keeps the rules that ask from reaching the model, as "Clean sessions" does.

- Decided (builder-questions-1, -2): one option of the plugin's `userConfig`, per user and for every project, for both questions.
- Decided (builder-questions-3): the key `builder_questions`, title "Builder questions", a `string` with `options` `ask` and `auto` and `default` `ask`, next to `clean_sessions` in `plugin.json`. Its description: "ask, the default: in Build mode builder, the agent asks before it splits a unit too large for one builder and before it builds independent units at the same time. auto: it does both without asking and records each as a decision." No `off` value: a split or a parallel run never offered is a change of builder-load-2 and builder-load-3, not of who answers.
- Decided (builder-questions-3): the hook reads `CLAUDE_PLUGIN_OPTION_BUILDER_QUESTIONS`; `auto` is auto, any other value, or none, is ask.
- Decided (builder-questions-3): with `auto`, the mode `builder`, and no driven session, `session-start.sh` prints `rules.md` without the two lines ending in `(builder-load-2)` and `(builder-load-3)`, and after the rules, and after the line of "Clean sessions" when there is one, these two lines:

  > In `builder`, evaluate the load before writing a brief. When the brief of a unit would name two or more results that can be checked apart, those are two units: split the unit in `spec.md` and record the split as a decision (R7), "Who decided" `Claude, by the playbook option Builder questions`; do not ask, since the option "Builder questions" is automatic (the playbook option in /config). No count of files or tokens decides it (builder-load-2).

  > In `builder`, when two or more pending units change different files and none uses what another builds, build them at the same time without asking, and record it as a decision (R7), "Who decided" `Claude, by the playbook option Builder questions`. Run one `builder` per unit in one message; each brief names the paths its unit may change and its unit's check. When all have ended, run the whole check and verify each unit by its tests and diff, with `reviewer` when risky (R20). Otherwise build them one after the other (builder-load-3).

  They keep the IDs at their end, so the grep that drops the builder rules in `main` drops them too.
- Decided (builder-questions-3): in `main` the option changes nothing, since the two rules are not printed (rule-promotion-4). In a driven session it changes nothing: such a session already answers by itself with the recommended option (driven-self-answer-1), as clean-sessions-switch-3 decided for "Clean sessions".
- Decided (builder-questions-3): the plugin's README gets a section "Builder questions" after "Clean sessions", naming the two values and that a line of `CLAUDE.md` does not turn the questions off; `docs/reference/session-start.md` and `docs/reference/build-mode.md` name the option; `product.md` is updated at the close, not by the unit.

## Out of scope

- The owner's two delegation lines in `~/.claude/CLAUDE.md`: the owner's setup, resolved apart (audit-decided-2).
- Setting the option for one project alone (builder-questions-1).
- The question of `define` step 10, whether to switch to `builder`.
- What a split or a parallel run is: builder-load-2 and builder-load-3 stay as decided.

## Technology

Pages of Claude Code's documentation as read for clean-sessions-auto on 2026-12-13 (plugins-reference.md); the builder rechecks them before building.

| Need | Technology | Why |
|------|------------|-----|
| An option with two values | `options` on a `string` field of `userConfig` | plugins-reference.md: "For `string`, the values the field accepts, shown as a picker in `/config`"; "Set `default` to one of the listed values" |
| The hook reads it | `CLAUDE_PLUGIN_OPTION_BUILDER_QUESTIONS` in the existing `session-start.sh` | plugins-reference.md: "`CLAUDE_PLUGIN_OPTION_<KEY>`: exported to hook processes for every option, with `<KEY>` uppercased." |

Skills: none needed; the hook is plain shell (audit-2026-11-25-1).

## Check

- Offline, `tests/hooks_test.sh`: with `CLAUDE_PLUGIN_OPTION_BUILDER_QUESTIONS=auto` and `Build mode: builder`, the output holds neither line of `rules.md` ending in `(builder-load-2)` or `(builder-load-3)`, and ends the rules with the two lines above, after the line of "Clean sessions" with `auto` and with `off`; with `auto` and `main`, the same output as without the option; with `ask`, an unknown value, or none, the same as today; with `auto` in a driven session, the same as a driven session. With `auto`, `builder`, and Clean sessions `auto`, the rules, this repository's README, and the lines stay under 9,000 characters, and the lines are counted in the README's budget.
- `claude plugin validate .` passes.
- Live, in a throwaway repository with `Build mode: builder` in its `CLAUDE.local.md`, a wiki, and a spec, as `.claude/rules/plugin-checks.md` asks of an instruction meant to make Claude do or avoid something: with the option `auto`, `claude -p --plugin-dir plugins/playbook --permission-mode acceptEdits --allowedTools "Bash"` sessions are asked to build the next unit. For the split, the unit names two results checked apart; for the parallel run, two pending units change different files. Three counted sessions of each: each splits the unit in `spec.md`, or starts two `builder` agents in one message, records the decision, and asks nothing about it; a session that does not reach the step is not counted and is run again. One session with `ask` asks as today.
- The plugin's README, `docs/reference/session-start.md`, and `docs/reference/build-mode.md` name the option and its two values.
- Every check of `CLAUDE.md` passes.

## Units

| Unit | What it delivers | Check | Status |
|------|------------------|-------|--------|
| option | The option in `plugin.json`, the hook's branch for `auto`, its tests, the README section, and the reference pages. | The work's check above. | Done: offline checks pass; live 2026-12-15, split 3 of 3, parallel 3 of 3, `ask` asked 1 of 1 |
