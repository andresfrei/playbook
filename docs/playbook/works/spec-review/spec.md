# Spec of the work spec-review

Status: Accepted (spec-review-4)

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

Twice the owner asked for one more reading of a spec before accepting it, and each reading changed the spec: seventeen points in one-audit (one-audit-10), three in user-suggestions (user-suggestions-9). The skill `define` only shows the spec and asks for the acceptance, so the second reading happens when the owner thinks of asking. This work makes `define` ask for it by itself when the change is risky (audit-2026-12-13-16, spec-review-1).

- Decided (spec-review-1): when the change the spec describes is risky (R20), `define` gives the agent `reviewer` the work's name and the paths of its `spec.md` and `decisions.md`, with no diff. It does so after the spec is written and before the wiki check, so the check, the build-mode question, and the acceptance all work on the corrected spec. No step of `define` is renumbered, since decisions and pages cite them by number.
- Decided (spec-review-1, spec-review-3): the reviewer did not see the conversation. It reads the spec and the decisions against the code, the wiki's shared pages (`product.md`, `technology.md`, `skills.md`, `design.md`), and the project's rules (`CLAUDE.md` and `.claude/rules/`), and reports only what affects correctness:
  1. a decision of the work's `decisions.md` that the spec does not carry, or contradicts;
  2. a statement of a shared page or of a project rule that the spec contradicts (spec-review-3);
  3. a statement about the repository that is false, such as a file, a function, or a behaviour that is not so;
  4. a unit with no check that can be run, whose check does not test the unit's result, or whose check cannot work as written;
  5. two statements of the spec that contradict each other, or a unit that needs something no unit builds;
  6. a statement about a technology outside the repository with no link and date (spec-review-2).
  For each finding it gives the spec's line, what it contradicts (the decision's ID, or the file and line), and how sure it is. With nothing to report it says "no findings".
- The work is not yet the open work of `docs/playbook/README.md` when the reviewer runs, since `define` sets it at the acceptance. The brief names the work, so the reviewer heads its list "Learned" with the work's `learned.md`, and `define` writes the lines there, as `close` does (subagent-learning-3).
- Decided (spec-review-2): the reviewer keeps the tools Read, Glob, and Grep. It does not check an outside statement; it reports the one with no source, and the main session checks it in the documentation and writes the link and the date into the spec (R4).
- Decided (spec-review-1): `define` shows every finding to the owner. It fixes each one that a recorded decision or the code settles, a light step (R18), and asks about each one that needs a choice, one question at a time. Then it goes on to the wiki check and the acceptance, asked once.
- Decided (spec-review-4): the reviewer reads a spec once. After the fixes `define` does not run it again; the owner may still ask for another reading. A second run by itself would add a subagent to every risky work with no case that asks for it yet.
- Decided (spec-review-4): a spec whose change is not risky is not reviewed, as audit-2026-12-13-16 says, and the owner may ask for the reading of any spec.
- The agent's description and first lines say today that it reads a change with its diff; they gain the second case, a spec with no diff, so a brief without a diff does not contradict the agent's own text.

What Claude Code's documentation says, read 2026-12-13:

- `https://code.claude.com/docs/en/sub-agents.md`, the introduction: "Each subagent runs in its own context window with a custom system prompt, specific tool access, and your permission rules."
- `https://code.claude.com/docs/en/best-practices.md`, "Give Claude a check to run": "By someone who didn't write the code: in the terminal, `/code-review` reviews the diff in a fresh subagent that hasn't seen your conversation."
- The same page, "Know what subagents cost", lists as reasons for a subagent "Getting a reviewer that hasn't seen how the code was written" and "Giving a task fewer tools than the main session has, like a reviewer that can read but not edit".

The documentation speaks of a reviewer for code and a diff. That the same reading helps on a spec is this project's own data, the two works above, not a statement of the documentation.

## Out of scope

- A line in `rules.md`: the step lives in `define` and in the agent. R20 stays as it is.
- Web tools for the reviewer (spec-review-2).
- A reading of the spec against the `decisions.md` of other works: `define` searches them before each question (spec-review-3).
- A second reading after the fixes, and a reading of a spec that is not risky, unless the owner asks.
- `close`, which keeps giving the reviewer the spec and the diff.

## Units

| Unit | Result | Check | Status |
|------|--------|-------|--------|
| reviewer-spec | The agent `reviewer` reads a spec with no diff, by the six points above, and keeps its reading of a diff as it is; its description names both cases; its page `docs/reference/reviewer.md` says so. A new test `tests/spec-review_test.sh` fails when the agent's line `tools:` is not exactly `Read, Glob, Grep` (spec-review-2), with a self-test that changes the line | All tests, `check-wiki.sh`, `shellcheck`, `claude plugin validate .`. Live check, in a throwaway repository with a small script, a wiki with `technology.md`, a `CLAUDE.md`, a work's `decisions.md` of three decisions, and two specs of that work, one clean and one with six planted faults, one for each point. Part 1: 3 sessions of `claude -p --plugin-dir plugins/playbook` ask for the agent `reviewer` on the faulty spec, and 3 on the clean one, each naming the work. Count per fault how many sessions report it, how many sessions say "no findings" on the clean spec, and how many of the 6 head the list "Learned" with the work's `learned.md`. It passes when each fault is reported in at least 2 of 3, the clean spec gets "no findings" in at least 2 of 3, and the heading is right in at least 4 of 6. Part 2: 3 sessions give it the clean spec and a diff with one planted fault, a requirement of the spec not met, as `close` does; it passes when at least 2 of 3 report that fault. Remove what the sessions wrote under `~/.claude/plugins/data/playbook-inline/` | Done: on 2026-12-13, with Claude Code 2.1.346, 9 sessions on the final text of the agent, each calling `playbook:reviewer` once. Part 1: each of the six planted faults was reported in 3 of 3; the clean spec got no finding in 3 of 3, in the words "no findings" in 1 and "I found no problems" in 2; the list "Learned" was headed with the work's `learned.md` in 6 of 6. Part 2: the planted fault, a date not in UTC, was reported in 3 of 3. The sessions wrote nothing under `~/.claude/plugins/data/playbook-inline/`. A first round failed the clean spec, 0 of 3: the test spec had real faults of point 4 (its present test cases would write to the user's own log, and the usage text had no case), fixed in the test spec, and the reports added notes outside the six points, such as a case the spec left open, so the agent gained the line "Report nothing outside the six points" |
| define-review | The skill `define` runs the reviewer on a risky spec after writing it, shows the findings, fixes or asks, writes the "Learned" lines, and checks each outside statement reported; its page `docs/reference/define.md` and each page outside `docs/playbook/works/` that says when the reviewer runs name the new case (`git grep reviewer`). `tests/spec-review_test.sh` also fails when the skill `define` does not name the agent `reviewer` | All tests, `check-wiki.sh`, `shellcheck`, `claude plugin validate .`. Live check, in a throwaway repository with a wiki, a `CLAUDE.local.md` with the line `Build mode: main`, a work in the format before `basics` (no `spec.md`), a work whose spec has no `Status:` line, and two works whose `spec.md` and `decisions.md` are written and not accepted: one risky (it deletes the user's stored files) and one that is not (a new line in a script's help text, with its test), each with one unit. The risky spec has two planted faults: it leaves out a decision of its `decisions.md`, and it states something about an outside technology with no link and date. 3 sessions per work of `claude -p --plugin-dir plugins/playbook --permission-mode acceptEdits --allowedTools "Bash(sh *)" --output-format stream-json --verbose` ask to go on with `define` from the written spec. A session counts only when its last text asks for the acceptance; one that stops before is run again. In the 3 risky sessions count how many: call the agent `reviewer` before that text, with the two paths and no diff; call it once only; show both findings in their text; write the missing decision into `spec.md`; name the outside statement as not checked, or write its link and date; and write the "Learned" lines to the work's `learned.md`. In the other 3 count how many do not call it. It passes with at least 2 of 3 in each count. Remove what the sessions wrote under `~/.claude/plugins/data/playbook-inline/` | Pending |

`define-review` uses what `reviewer-spec` builds, so they are built one after the other.

How a call to an agent shows in the output, tried on 2026-12-13 with Claude Code 2.1.346: `claude -p --output-format stream-json --verbose` prints an event of type `assistant` whose content holds a `tool_use` named `Agent`, with the agent in `subagent_type` and the brief in `prompt`. For the plugin's agent, loaded with `--plugin-dir`, `subagent_type` is `playbook:reviewer`, and the agent's own report is the `tool_result` of that call in the next event of type `user` (unit `reviewer-spec`, 2026-12-13). That `--permission-mode acceptEdits --allowedTools "Bash(sh *)"` lets a `claude -p` session write and run `sh` is this project's own check of 2026-12-08 (`technology.md`, the row of 2.1.340).

Version when it closes: the line `Versioning:` of `technology.md` names no change to an existing agent. PATCH is proposed, 5.11.1 from 5.11.0, as for the behaviour of an existing hook or script (audit-2026-11-24-16); `close` asks the owner.
