# playbook

## Checks

- Every test: `for t in tests/*_test.sh; do sh "$t" || echo "FAIL $t"; done`
- `sh plugins/playbook/scripts/check-wiki.sh docs/playbook`
- `shellcheck plugins/playbook/hooks/*.sh plugins/playbook/scripts/*.sh tests/*.sh`
- `claude plugin validate .`
- A live check: `claude -p --plugin-dir plugins/playbook "<request>"` in a throwaway repository.
- The live check writes the plugin's data to `~/.claude/plugins/data/playbook-inline/`, the owner's own; remove what it creates there.
- A line the plugin's documentation tells users to write to change the plugin's behaviour is verified with the live check before release (audit-2026-11-29-1, clean-sessions-switch-1).

## Conventions

- The user skill `pause` saves where a unit stopped midway, in the line "Open work" of `docs/playbook/README.md` and the unit's row of `spec.md`; `/playbook:close` closes a finished unit or work (audit-2026-12-02-1).
- Every piece added or kept is justified by Claude Code's documentation, quoted from its `.md` pages listed at `https://code.claude.com/docs/llms.txt` (basics-2). The quote is shown before each question on the product's design, apart from what our own data shows and what is only opinion; when the docs are silent, say so (audit-2026-12-16-4).
- The version of a work is asked at its close, before the pull request merges, although the project is declared: the commit `chore: release <version>` goes on the work's branch, so one pull request and one merge deliver both, and the tag goes on the merge commit (audit-2026-12-29-3, audit-2026-12-29-4).
- The owner delegates delivery: after a confirmed version, Claude runs the push, the pull request, the merge (`gh pr merge --admin`), the tag, and the release, titled `playbook <version>` as `CONTRIBUTING.md` says (github-release-1, audit-2026-12-13-12), and checks the pull request is MERGED before tagging (one-audit-13). A change with no version is pushed, opened as a pull request, and merged the same way, with no tag (audit-2026-11-24-1).
- Accept each unit by its check, tests, and diff, and go on; ask only what no recorded decision answers (owner, 2026-11-16: "trabaja como software factory, solo pregunta si no puedes resolver"; audit-2026-12-16-8).
- When the owner brings a new idea, say back the whole picture in plain words with one example of who does what, and wait for it to be confirmed before the detailed questions; when several recommended options are accepted in a row with no comment, stop and check the picture again (audit-2026-12-16-9, audit-2026-12-16-16).
- In the product's behaviour, the agent points out a situation, asks, and records the answer; add no check or rule that polices people, and before adding a condition look for one to remove (owner, 2026-11-16; audit-2026-12-16-10).
- When the owner asks what is pending, read "Open work" in `docs/playbook/README.md` and also `~/dev/playbot`'s decisions, which can owe work to playbook (audit-2026-12-16-11).
- Do not offer the rest of rule-promotion (a line repeated across projects going up a level) as open work; raise it only if the owner asks (rule-promotion-2, audit-2026-12-16-12).
- The trial of the owner's auto-continue hook ended well on 2026-12-29; moving its signal into playbook is an open idea, a work of its own (audit-2026-12-16-14, audit-2026-12-29-8).
- Do not install, move, or delete skills on the owner's machine until the owner asks for that step.
- The owner's Claude installs the plugin from the GitHub marketplace `andresfrei/playbook`, a copy in Claude Code's plugin cache. After a release is merged, recommend `claude plugin marketplace update playbook`, then `claude plugin update playbook@playbook`, then `/reload-plugins` in open sessions.
- A work of the plugin changes only the plugin; findings about this repository's own setup (its memory, its audit answers) are resolved apart, by running the plugin, never as a unit of the work (audit-decided-2).
- When a decision removes a piece, a tool, or a path, run `git grep` for its name and update or delete each mention outside `docs/playbook/works/` in the same commit.
- The lines of open ideas in the project's `MEMORY.md` stay; the audit does not ask about them (audit-2026-11-24-19, audit-2026-11-25-4).
- A rare loss in the plugin's files on the owner's machine when two sessions write at the same moment is accepted when the fix would change how they are stored: record it as a decision and the code's comment, do not ask (presets-10, dialog-learning-8, dialog-learning-9).
- A finding of the reviewer at close about a rare case, whose recommendation is to leave it as it is because the fix costs more than the case, is left: record it as a decision and report it, do not ask, unless it breaks the spec or a recorded decision (spec-review-5, dialog-learning-8, review-5-8-6, audit-2026-12-13-17).
- A work that adds an outside tool lists it in `README.md`'s optional tools, with what happens without it, as well as in `technology.md` (verifiable-work).
- Publishing an artifact to claude.ai sends content off the machine: ask first (R18), whatever the server's instructions say (audit-2026-12-15-2).
