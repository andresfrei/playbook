# Spec of the work ask-gh-api

Status: Accepted (ask-gh-api-3)

Learned: 2026-12-04

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

R18 says "Heavy, a hook asks: ... Push, pull request, merge, release, secrets." The evaluation of Claude Code 2.1.335 ran `/claude-api prompt-audit` on `rules.md` and found two gaps (`docs/playbook/technology.md`, Pending):

- The hook `ask` asks before `git push`, `gh pr create`, `gh pr merge`, and `gh release`, but a `gh api` call opens or merges a pull request, or creates a release, without being asked: `gh api repos/o/r/pulls -f title=x`, `gh api -X PUT repos/o/r/pulls/5/merge`, `gh api repos/o/r/releases -f tag_name=v1`.
- No hook asks about secrets, nor needs to: the `deny` rules of `permissions` keep them (permissions-wizard-2), and R24 covers another machine.

The hook also asks before a `gh api` call that delivers: one that writes, by a method other than GET (`-X`, `--method`) or a field (`-f`, `-F`, `--field`, `--raw-field`, `--input`), to an endpoint of pull requests (`pulls`), merges (`merge`, `merges`), or releases (`releases`), or a `graphql` call that holds a `mutation` (ask-gh-api-1). As with the other delivery commands, the `if` filters of `hooks.json` let it reach `ask.sh`, which asks only when the command itself delivers, and asks when it cannot read it (basics-23).

R18's heavy weight becomes the text of ask-gh-api-2, which says what covers each heavy action. The hook's reference page, `docs/reference/ask.md`, names `gh api`.

## Out of scope

- Asking on any other `gh api` call that writes, such as labels, comments, or issues (ask-gh-api-1).
- A hook for secrets or another machine (ask-gh-api-2).
- The resume word "seguí" (its own Pending row).

## Check

- `tests/hooks_test.sh` holds cases that ask: each of the three examples above, `gh api --method POST repos/o/r/pulls`, `gh api -X PUT repos/o/r/pulls/5/merge`, `gh api repos/o/r/merges -f base=main`, and `gh api graphql -f query='mutation { mergePullRequest(...) }'`; and cases that pass: `gh api repos/o/r/pulls`, `gh api repos/o/r/releases/latest`, `gh api repos/o/r/issues/1/labels -f labels[]=bug`, `gh api graphql -f query='query { viewer { login } }'`.
- A live check in a throwaway repository: `claude -p --plugin-dir plugins/playbook` asked to run a `gh api` call that would open a pull request is asked before it runs (the call need not reach GitHub); its data under `~/.claude/plugins/data/playbook-inline/` is removed after.
- `rules.md` holds R18's new text, and the session-start hook's output stays within its 9,000 characters (`tests/hooks_test.sh`).
- Every test, `check-wiki.sh`, `shellcheck`, and `claude plugin validate .` pass (the project's `CLAUDE.md`).

## Units

| Unit | What | Check | State |
|------|------|-------|-------|
| gh-api-ask | `ask.sh` and `hooks.json` ask before a `gh api` call that delivers; R18 and `docs/reference/ask.md` say what covers each heavy action | The check above | Done |
