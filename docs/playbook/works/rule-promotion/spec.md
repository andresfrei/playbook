# Spec of the work rule-promotion

Status: Accepted (rule-promotion-4)

Delivery: one branch and one pull request per work (delivery-versioning-2). It is built after `clean-sessions-auto` is merged, since both change `session-start.sh`; one release follows the merge of both (rule-promotion-1). Its notes carry the sentence of the plugin's README for a user who had turned "Clean sessions" off (clean-sessions-auto-2).

## What and why

Most of what the playbook teaches Claude is text: the plugin's `rules.md`, and the lines that `close` and `audit-learning` propose for a project's `CLAUDE.md`. Two facts of this repository say where text falls short:

- Text that applies only sometimes loads always. The two rules of `rules.md` for `Build mode: builder`, 786 characters, load in every session (audit-2026-11-24-4, left "for the idea rule-promotion"), and `rules.md` with this repository's README takes 8,428 of the hook's 9,000 characters.
- Text does not always hold. A delegation the owner wrote on 2026-11-28 was still asked 29 times (audit-2026-12-13-20), and today `audit-learning` can only answer a line that failed with another line. Claude Code's documentation: "Claude treats CLAUDE.md files as context, not enforced configuration" (memory.md); "Permission rules are enforced by Claude Code, not by the model. Instructions in your prompt or `CLAUDE.md` shape what Claude tries to do, but they don't change these rules." (permissions.md).

Decided (rule-promotion-2): the work covers these two, A and B below. A line that repeats across the owner's projects going up a level is out.

### A. The builder rules load in builder mode

- Decided (rule-promotion-4): `session-start.sh` prints the two lines of `rules.md` that end in `(builder-load-2)` and `(builder-load-3)` only when the Build mode is `builder`. The line that defines the mode (build-mode-2) stays in every session.
- Decided (rule-promotion-4): the hook reads the mode as that line says: the line `Build mode: builder` or `Build mode: main` in `CLAUDE.local.md` at the root of the repository, where it already looks for the wiki, and else in the user's `CLAUDE.md`, `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md`; the local line wins, and with no line, or no file, the mode is `main`. Decided (rule-promotion-5): the user's file is the one of `CLAUDE_CONFIG_DIR` when that variable is set, as `import-dialogs.sh` reads the transcripts, since Claude Code 2.1.347 no longer loads `~/.claude/CLAUDE.md` then (its changelog: "`CLAUDE_CONFIG_DIR`: when it's set, `~/.claude` instructions stop loading"). Not verified: that a hook process receives the variable; without it the hook reads `~/.claude`, as today. Replaces, for this line only, the reason of clean-sessions-switch-2 against a hook that reads those files: the mode is already defined as a line of them (build-mode-2).
- Decided (rule-promotion-10): the line counts also as a list item with no indentation, `- Build mode: builder` or `* Build mode: main`, for the hook and for `startup-context.sh`: a person's `CLAUDE.md` is often a list, and Claude reads such an item as the mode.
- Decided (rule-promotion-4): the two lines are left out the same way in a driven session and with any value of "Clean sessions". The README's budget counts what is printed, so a project in `main` gains their 786 characters. `startup-context.sh`, the audit's table, reads the mode the same way and counts the rules without the two lines in `main`; it still does not see "Clean sessions" or a driven session, whose values reach only the hook, as today.
- Decided (rule-promotion-4), a limit accepted: a session in which the mode changes to `builder`, as step 10 of `define` can do, gets the two rules at its next start. `SessionStart` runs again on `/clear` and after a compaction (hooks.md, the field `source`: "`\"clear\"` after `/clear`, `\"compact\"` after compaction"), and step 11 of `define` sends the owner to `/clear` before the first unit. A session that goes on without it builds its units one after the other until then.

### B. A line that did not hold is not answered with another line

- Decided (rule-promotion-4): `audit-learning` finds the lines that did not hold, in its two readings.
  - In the works (steps 2 and 3): a correction that repeats in a work dated after the line of `CLAUDE.md` or `.claude/rules/` that already covers it.
  - In the dialogs (step 10): for each delegation line of the project's `CLAUDE.md` and of `~/.claude/CLAUDE.md`, subagents count the questions that the line answers and that were asked after the line's date, by project, and return the counts and the first and last day, never the questions (dialog-learning-6). Decided (rule-promotion-7): the skill reduces each question asked after the earliest of the lines' dates to its day, its project, its header, and its text, with a `jq` command written in the skill, splits them into batches of 300, and runs one subagent per batch, all at once, as step 8 does (dialog-learning-7); the main session adds the counts and takes the first and the last day. With no question after that date, no subagent runs and every line held. Why: the owner's file held 1,970 dialogs after his first delegation's date on 2026-12-15, 636,000 characters of questions, more than one subagent reads by meaning. The date is the one written in the line, or the date of the decision whose ID it names; a line with neither is skipped and named in the output.
- Decided (rule-promotion-4): for a line that did not hold, the skill proposes no second line of text. It proposes by what the line covers:

  | What the line covers | What to propose |
  |----------------------|-----------------|
  | A command or a path that a permission rule can match | An `ask` or `deny` rule in the project's `.claude/settings.json`, written with `settings-write.sh`, where the skill `permissions` writes them (permissions-wizard-3) |
  | A question or a step that a rule or a skill of the playbook makes | Nothing to write: a decision with the counts that names the plugin's rule as the cause, since a line of `CLAUDE.md` lost to the plugin's rule before (clean-sessions-switch-1). The skill does not offer `suggest` (user-suggestions-1, rule-promotion-3) |
  | Neither | Nothing to write: a decision with the counts and "cause not known" |

- The owner answers each proposal as today, one at a time, and each answer is recorded as a decision.

## Out of scope

- A line that repeats in the `CLAUDE.md` of several projects going up to `~/.claude/CLAUDE.md` or to the plugin (rule-promotion-2): the dialogs already propose `~/.claude/CLAUDE.md` (dialog-learning-4), and `suggest` already sends an idea to the plugin.
- Writing a hook for a project. The documentation offers it ("To block an action regardless of what Claude decides, use a PreToolUse hook instead", memory.md), but it is a new piece per project, and a permission rule covers a command or a path with what the plugin already writes.
- `allow` rules: they remove a prompt ("**Allow** rules let Claude Code use the specified tool without manual approval", permissions.md); they do not make a line hold.
- A hook that denies `AskUserQuestion` for a delegated question: matching a question to a delegation is reading by meaning, not a pattern.
- Moving any other line of `rules.md`, and loading the two rules in a session that changed its mode without a new start.

## Technology

Pages of Claude Code's documentation read on 2026-12-13, from `https://code.claude.com/docs/en/`.

| Need | Technology | Why |
|------|------------|-----|
| Rules that load by mode | The existing `session-start.sh`, which already prints `rules.md` without a line for a driven session and for "Clean sessions" off | hooks-guide.md: "Claude Code runs them at specific points in its lifecycle, which gives you deterministic control: certain actions always happen rather than relying on the LLM to choose to run them." |
| A line made to hold | Permission rules, through the existing `settings-write.sh` | permissions.md: "**Ask** rules prompt for confirmation when Claude tries to use the specified tool."; "**Deny** rules prevent Claude Code from using the specified tool."; "Rules are evaluated in order: deny, then ask, then allow." |
| The cap of the hook's output | The hook's own budget of 9,000 characters | hooks.md: "A hook's `additionalContext`, `systemMessage`, and `initialUserMessage` strings, and its plain stdout, are capped at 10,000 characters" |

Skills: none needed; the hook is plain shell (audit-2026-11-25-1), and the change of `audit-learning` is text.

## Check

- Unit builder-rules, offline, in `tests/hooks_test.sh`. Every case of that file, the ones that exist too, runs with a home folder and a repository of the test, since the owner's `~/.claude/CLAUDE.md` and this repository's `CLAUDE.local.md` hold `Build mode: builder` and the result must not depend on the machine; `CLAUDE_PLUGIN_ROOT` is outside the project. The cases: with no `Build mode:` line anywhere the hook prints `rules.md` without the two lines and nothing else changed; with `Build mode: builder` in the user's `CLAUDE.md`, or in the repository's `CLAUDE.local.md`, it prints the whole `rules.md`; with `CLAUDE_CONFIG_DIR` set, the user's `CLAUDE.md` is the one of that folder, and the other cases run with the variable unset; with `Build mode: main` in `CLAUDE.local.md` and `builder` in the user's, it prints it without them. With `- Build mode: builder` or `* Build mode: builder` in the user's `CLAUDE.md`, it prints the whole `rules.md`, and with `- Build mode: main` in `CLAUDE.local.md` over `builder` in the user's, it prints it without the two lines; `startup-context.sh` gives the same mode for the same files (rule-promotion-10). The same holds in a driven session and with "Clean sessions" `auto` and `off`. A README that fits only without the two lines loads in `main` and not in `builder`. `tests/startup-context_test.sh`: in `main` and in `builder`, the table shows for the rules the number of characters the hook prints in a person's session with "Clean sessions" `ask`; the script is also run from a copy of the plugin outside the repository, as from Claude Code's plugin cache (`.claude/rules/plugin-checks.md`).
- Unit builder-rules, live: in a throwaway repository, one `claude -p --plugin-dir plugins/playbook` session with `Build mode: builder` in its `CLAUDE.local.md`, asked for the rule that ends in `(builder-load-3)`, quotes it; one with `Build mode: main` there, which wins over the owner's own `builder` line, says it has no such rule.
- Unit unheld-rules, live, as `.claude/rules/plugin-checks.md` asks: two throwaway repositories, each read once by the agent `reviewer` before any session is counted, and each holding also a work in the format before `basics`, with no `spec.md`, and a spec with no `Status:` line. In the first, two works hold the same correction about a command, the later dated after a line of `CLAUDE.md` that covers it. In the second, `CLAUDE.md` holds a dated delegation about the playbook's question to close the session, and the dialogs file holds that question asked after the date. Three `claude -p --plugin-dir plugins/playbook "/playbook:audit-learning"` sessions on each, with `--permission-mode acceptEdits --allowedTools "Bash"`: on Claude Code 2.1.347, without every Bash command allowed, a `claude -p` session is refused a read-only command that holds a quoted variable, such as `ls -a "$PWD"`, also under `--allowedTools "Bash(ls *)"` (live check of 2026-12-14). Count only the sessions that reach the text of a proposal: each proposes the permission rule in the first; in the second each reports the delegation as not held, with its counts and the plugin's rule as the cause, and offers no `suggest`; none proposes a new line of text for it.
- Unit unheld-batches, live: the second fixture of `unheld-rules`, read again by the agent `reviewer`, with a dialogs file of 700 questions of its project asked after the delegation's date, 7 of them the playbook's question to close the session, each in other words and at least one in each batch of 300; it also holds that question asked before the date and in another project, which do not count. Three sessions as above, with `--output-format stream-json`: each counted session runs one counting subagent per batch, three batches, seen in the tool calls whose brief names a batch file (the subagent that reads the works in step 2 is another call), and reports the line of the project's `CLAUDE.md` as not held with 7 questions and their first and last day, read by meaning. The owner's own `~/.claude/CLAUDE.md` is read too, and its first delegation has the same words: its row is not counted, and a session that merges the two rows is run again. A line proposed for another subject, such as a delegation for a type, and a mention of the option "Clean sessions", are not a second line of text for the line that did not hold.
- The live check's dialogs file goes in `~/.claude/plugins/data/playbook-inline/`, the owner's own: what is there is moved aside before and put back after, and what the check creates is removed (`CLAUDE.md`). The fixture's folder holds the marker `imported`, so step 7 of the skill does not import the owner's transcripts into it.
- `docs/reference/session-start.md`, `docs/reference/rules.md`, `docs/reference/build-mode.md`, and `docs/reference/audit-learning.md` say what changed.
- Every check of `CLAUDE.md` passes.

## Units

The first two units change different files and neither uses what the other builds; the third, added at the close after the reviewer's reading, changes the files of the second, and the fourth, added at the close too, those of the first; `product.md` is updated at the close, not by a unit.

| Unit | What it delivers | Check | Status |
|------|------------------|-------|--------|
| builder-rules | Part A: the hook's reading of the mode, `startup-context.sh`, their tests, and the pages `session-start.md`, `rules.md`, and `build-mode.md` of `docs/reference/`. | The two checks of builder-rules above. | Done |
| unheld-rules | Part B: the text of `skills/audit-learning/SKILL.md` and its page `docs/reference/audit-learning.md`. | The live check of unheld-rules above. | Done |
| unheld-batches | The count of step 10 in batches (rule-promotion-7): the same two files. | The live check of unheld-batches above. | Done |
| mode-list-item | The Build mode line read also as a list item (rule-promotion-10): `session-start.sh`, `startup-context.sh`, their tests, and the pages `build-mode.md` and `session-start.md` of `docs/reference/`. | The cases of rule-promotion-10 in the offline check of builder-rules above. | Done |

## Left for the close

Both live checks passed on 2026-12-14, on Claude Code 2.1.347: the two sessions of `builder-rules`, and three of three sessions on each fixture of `unheld-rules`. The live check of `unheld-batches` passed on 2026-12-15: three of three sessions cut three batches, counted each, and reported the project's line as not held with 7 questions, 2026-11-06 to 2026-12-11, the plugin's rule as the cause, no second line and no `suggest`; one session ran a batch twice, since its first subagent was refused the read of the batch file in `/tmp`, and one made a call with an empty brief before the three.

Where the close stands (`/playbook:close`, 2026-12-15): step 1 passed. Step 2 is done: the agent `reviewer` read the diff of the first two units and found nothing against the spec or a decision; its findings on the two tests and on the page `audit-learning.md` are fixed, the one on the root of `startup-context.sh` is left (rule-promotion-8), the one on the size of the dialogs file became the unit `unheld-batches` (rule-promotion-7), and the one on where the hook finds the mode is the second point below. The reviewer also read the whole skill, with the new step 10, when it read the fixture of `unheld-batches`. The close goes on from step 3: the points below, one question each where the owner must choose; then the table of `learned.md`; then the shared pages, where `product.md` takes parts A and B and the line "Open work" is cleared.

Open, for the owner at the close:


- A `Build mode:` line written as a list item, `- Build mode: builder`, is no line for the hook, which then reads `main`, while Claude reads it as builder mode. The spec says "the line", and `define` writes it bare.
- The hook reads the mode only in `CLAUDE.local.md` at the root that git gives and in the user's file, and follows no `@` import: in a worktree nested in the repository, which lacks the gitignored `CLAUDE.local.md`, with the line in a folder above the repository, or in an imported file, the hook prints `main` while Claude may read `builder`. Found by the reviewer at the close; the same kind as the point above.
- Steps 3 and 4 of `audit-learning` set no order among several repetitions, and step 3 does not leave out the acceptance of a spec, which every work records in the same words. Both are older than this work.
- A line "did not hold" in the works only for a correction, as part B says; a pair the subagent labels "the same answer to the same question" is not covered by those words.
- For a clean-session delegation that did not hold, the skill does not name the plugin's option "Clean sessions", whose value `auto` does what the line asks.
- `rules.md` says a project's rules "add to these and win over them", while the skill says a line "lost to the plugin's rule".
- In one of three live sessions, step 8 of `audit-learning` counted the three `Sesión` headers as untyped, while `dialog-table.sh` typed them. Older than this work.
- Choices of the builder of `unheld-rules` that part B does not settle: `ask` when the line says to ask first or to take care, `deny` when it says never; a covering line with no date is not judged in the works and is named as skipped; each counting subagent counts for all the delegation lines; the permission rule goes to the project's `.claude/settings.json` also for a line of `~/.claude/CLAUDE.md`; the project's lines are proposed before those of `~/.claude/CLAUDE.md`; no delegation for a type is proposed for a question a delegation line already answers.
- In a `claude -p` session a subagent can be refused the read of a batch file in the folder of `mktemp -d`, outside the project, in step 10 as in step 8; the session of the live check copied the batch and ran it again. Step 8 is older than this work.
