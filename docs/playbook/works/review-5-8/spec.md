# Spec of the work review-5-8

Status: Accepted (review-5-8-5)

Learned: 2026-12-04

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

The owner's review of version 5.8 (2026-12-03) found four gaps for a new user.

- `capture` stores every answered dialog as it arrives, in plain text, forever, with no switch of its own. A secret typed into an answer stays on disk. Decided: it covers known secret patterns with `[redacted]`, in the hook and in the import (review-5-8-1); it keeps every dialog with no limit, and says so (review-5-8-2); `PLAYBOOK_CAPTURE=off` in a settings file's `env` turns it off (review-5-8-3). `docs/reference/capture.md` states the file's path, what a line holds, the filter, the retention, and the switch.
- The root README lists "Small change: Claude just does it" with no criterion. It states the one the rules use: a change that could be finished from the request and the diff alone.
- `docs/reference/` does not say what happens when two units would change the same file in builder mode: they are not built at the same time, but one after the other (builder-load-3).
- `docs/reference/commit-check.md` does not say how long the wiki check takes: about half a second on this repository's wiki (measured 2026-12-03).

## Out of scope

- The website's wording in `~/dev/neuralmind`.
- Deleting or rewriting the dialogs already stored.
- Any other secret store, such as transcripts, which are Claude Code's.

## Units

| Unit | Result | Check | Status |
|------|--------|-------|--------|
| capture-redact | `capture.sh` and `import-dialogs.sh` write each pattern of review-5-8-1 as `[redacted]` and keep the rest of the line valid JSON; `capture.md` states the path, a line's content, the filter, and the retention (review-5-8-2) | New cases in `tests/hooks_test.sh` and `tests/import-dialogs_test.sh` pass; `jq` parses each written line | Done |
| capture-off | With `PLAYBOOK_CAPTURE=off`, `capture.sh` writes nothing; `capture.md` states the switch and where to set it | A case in `tests/hooks_test.sh` passes; the live check with `"env": {"PLAYBOOK_CAPTURE": "off"}` in a throwaway repository's `.claude/settings.local.json` adds no line to `dialogs.jsonl` | Done: `claude -p` has no `AskUserQuestion`, so the live check ran `capture.sh` from a project `PostToolUse` hook on Bash; with `off` it wrote nothing, with `on` one line |
| review-docs | The root README states the small-change criterion; `builder.md` says two units sharing a file are built one after the other; `commit-check.md` says the check takes about half a second | `tests/reference_test.sh` and `check-wiki.sh` pass; the three sentences are in the diff | Done |

## The check that says it is done

Every test, `check-wiki.sh`, `shellcheck`, and `claude plugin validate .` pass (the checks of `CLAUDE.md`), and the live check of capture-off adds no line.
