# Spec of the work resume-word

Status: Accepted (resume-word-2)

Learned: 2026-12-04

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

The rule of clean sessions (ask-to-clear-2) in `plugins/playbook/rules.md`, and `plugins/playbook/README.md`, told every owner to type `/clear` and "seguí", a Spanish word fixed for every language. `/claude-api prompt-audit` flagged it in the evaluation of Claude Code 2.1.335.

- Decided (resume-word-1): the agent tells the owner to type `/clear` and then a word to go on in the owner's language, such as "continue" or "seguí". The marker `(ask-to-clear-2)` stays, since `session-start.sh` and its tests find the line by it.

## Units

| Unit | Result | Check | Status |
|------|--------|-------|--------|
| resume-word | `rules.md` and the plugin's README name a word in the owner's language | `tests/hooks_test.sh` passes | Done |
