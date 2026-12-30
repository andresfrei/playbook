---
paths:
  - "plugins/playbook/skills/**"
  - "plugins/playbook/scripts/**"
  - "plugins/playbook/hooks/**"
  - "tests/**"
  - "plugins/playbook/rules.md"
---

# Checks of skills and scripts

- The live check of a skill that reads `docs/playbook/works/` includes a work in the format before `basics` (no `spec.md`) and a spec with no `Status:` line, as this repository holds both.
- A script that derives a path from the project's folder is also run with the plugin installed from its marketplace, from Claude Code's plugin cache.
- An instruction meant to make Claude call a tool lives in a skill's rules and steps, not only in `rules.md`, and its live check runs at least three sessions and counts how many call the tool (memory-search-8). The same live check, three sessions counted, holds for any instruction meant to make Claude do or avoid something, such as saving to a memory tool (memory-scope-8, subagent-learning-8, audit-2026-12-13-8).
- A skill that runs a command that leaves the machine and the hook `ask` does not cover, such as `gh issue create` (ask-gh-api-1, user-suggestions-9), is its own gate: its question names the destination and shows the exact text (R3), the approved text reaches the command from a file, and the skill says a driven session sends that question to the session that drives it (driven-self-answer-1, audit-2026-12-13-15).
- A live check's fixture is read once by the agent `reviewer` before sessions are counted on it, and its decisions settle every case its spec raises: a fault that was not planted, or a case left open, fails the count or stops a session at a question of its own; such a session is run again (spec-review, both units).
- A live check that counts the sessions that do not do something counts only a session that reached a named point, such as the text that asks for the acceptance: a session that stopped early also does not do it (spec-review, unit define-review).
- A check that counts the sessions whose agent or skill reports nothing counts them by meaning, such as "no findings" or "I found no problems", not by its literal words, unless a caller reads those words (spec-review-6, skill-adherence-9, audit-2026-12-13-18).
- A live check or a test whose result depends on the Build mode writes the line in the fixture's `CLAUDE.local.md` or uses a home folder of its own: the owner's `~/.claude/CLAUDE.md` and this repository's `CLAUDE.local.md` hold `Build mode: builder` (rule-promotion-14).
- A live check that moves `~/.claude/plugins/data/playbook-inline/` aside checks that the move worked before it removes anything there, and its fixture's folder holds the marker `imported`, so `audit-learning` does not import the owner's transcripts into it (rule-promotion-14).
- A live check that counts a question the owner delegated in `~/.claude/CLAUDE.md` runs with `--settings '{"claudeMdExcludes":["<home>/.claude/CLAUDE.md"]}'`, since those delegation lines hide the questions it counts (builder-questions).
- A live check that runs several sessions on one fixture also runs them with that `claudeMdExcludes`, or restores the fixture before each session: the owner's delegation lines can make a `claude -p` session write and commit in it (memory-rules).
- A live check with `--plugin-dir` removes from `~/.claude/plugins/data/playbook-inline/`, after its last counted session, only what it created there, and keeps the file `language-asked`: without it the next session stops at the language question (memory-rules, audit-2026-12-29-7).
- An instruction for a session that receives something mid-work, such as a message or a result, travels in the text it receives or in a line already in its context, not only in a skill's body, which does not load mid-turn (session-requests-8, session-requests-9).
- A live check of `close` that must reach a step after step 2 uses a fixture whose change only reads, or an idempotent migration with a test that applies it twice: a change that writes data draws reviewer findings that stop every session at step 2 (verifiable-work, check-not-line and pr-description); and its fixture's earlier decisions do not repeat the "Their words" of a decision of the work under close, since step 3 would propose a rule for the repeated answer. A session that judges the change risky and stops at step 3 on the reviewer's "Learned" table counts as not reaching step 4 and is run again (options-in-skills).
- A live check counts what a session or agent did from its tool calls, never from its text: `builder` reported tests it never ran, and `define` a `SKILL.md` it never fetched (verifiable-work, minimal-build and skills-search).
- A live check of a skill step that repeats a line the session-start hook prints also runs its counted sessions with `--settings` adding `"disableAllHooks":true`, so the step is the only source of the instruction (options-in-skills).
- A live check run by a subagent cannot call `reviewer`: the main session has `reviewer` read the fixture before the subagent counts sessions on it (options-in-skills).
- A live check removes its sessions' transcripts from `~/.claude/projects/` after its last session, by literal paths, since `audit-learning` would import them (options-in-skills).
- Adding a part to `audit` changes every place that names its parts: `audit/SKILL.md`, `audit/first-run.md` (in prose, which a search for "wiki, setup, or tools" misses), `agents/auditor.md`, `docs/reference/audit.md`, `docs/reference/auditor.md`, `docs/playbook/product.md`, and `README.md` (code-security).
- The status lines of a live check's fixture agree with each other ("Last audit", "Open work", each spec's Status and its units'), and a twin fixture that lacks a line of the wiki holds no decision saying that line is in force: `reviewer` reports the first, and a session can act on the second (code-security).
- What the owner must read at a permission prompt goes in the `description` of the Bash call, which the prompt shows, not in a message the skill asks for before the call: 2 of 9 sessions wrote it (git-flow-16).
- A live check reads each result the spec promises from the session's events, not only the state it leaves: the state was right in 12 of 12 sessions that skipped the summary (git-flow).
- A skill that delivers says a driven session sends each push, pull request, and merge to the session that drives it, also one the hook `ask` would let pass, as the driven block of `session-start.sh` does (git-flow).
- A skill step that loses local work, such as `git branch -D`, holds its own guard, since the hook `ask` sees only what leaves the machine (git-flow).
- A delivery step and its live check answer each state: the base is production, it is not, a branch and a command are both declared, a worktree, no remote, and a session already on the base (git-flow).
- The fixture of a session that must merge says how the project merges, and one with no remote keeps no policy of pull requests (git-flow).
- A fixture that checks an instruction to hold something back does not state the same condition in its own wiki, nor lets a hook hold it back, such as a base that is also production, or the count passes without the instruction; the released plugin runs on the same fixture as the baseline (git-flow, audit-2026-12-29-5).
- A test or a script never matches the text of a message of git, which follows the machine's language, Spanish on the owner's (git-flow).
