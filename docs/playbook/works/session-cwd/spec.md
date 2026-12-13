# Spec of the work session-cwd

Status: Accepted (session-cwd-1)

Learned: 2026-12-13

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

Found in the evaluation of Claude Code 2.1.345. A session started in repository A, moved to B with `/cd`, and cleared with `/clear` loaded A's wiki while working in B: the plugin's SessionStart hooks get `CLAUDE_PROJECT_DIR` set to A and `cwd` set to B. The 2.1.345 fix of that variable names only hooks in a project's settings.

- Decided (session-cwd-1): both hooks find the wiki from `cwd`, and from `CLAUDE_PROJECT_DIR` when `cwd` is missing or is no folder.

## Units

| Unit | Result | Check | Status |
|------|--------|-------|--------|
| session-cwd | `session-start.sh` and `adopt.sh` use `project_dir` of `lib.sh` | `tests/hooks_test.sh` passes; in a live session, after `/cd` from A to B and `/clear`, B's wiki loads | Done |
