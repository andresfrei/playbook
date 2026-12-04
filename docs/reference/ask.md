# ask

The hook `ask` makes Claude Code ask the owner before a delivery action (rule R14).

## When it runs

- At `PreToolUse` of a Bash command, when the command matches one of the filters of `hooks.json`: `git push`, `gh pr create`, `gh pr merge`, `gh release create`, `gh release edit`, `gh release delete`, `gh release upload`, `gh api`, and the forms with options between the words, such as `git -C dir push` or `gh -R o/r api`. The hook is set to block when it fails.
- The filters are best-effort: Claude Code also runs the hook for a command holding `$()`, backticks, or a variable. So the hook reads the command itself and asks only when it really pushes, creates or merges a pull request, or creates, edits, deletes, or uploads to a release. A `gh api` call counts as delivering when it writes, by a method other than GET (`-X`, `--method`) or by a field (`-f`, `-F`, `--field`, `--raw-field`, `--input`) with no method, to an endpoint with a `pulls`, `merge`, `merges`, or `releases` segment, or when it is a `graphql` call that holds a `mutation`; what the hook cannot read counts too (basics-23): a `graphql` query that is in a file or comes from a command substitution or a variable, and a write whose endpoint is missing or holds a substitution or a variable (`gh api "$ep" -f x=1`, `$'\x70ulls'`). A `gh api` run by `xargs` gets arguments from its input, so its endpoint counts as unreadable: it asks when it writes, and passes when it does not. It reads groups of short flags such as `-iXPUT`, and ignores redirections such as `2>&1`. Any other `gh api` call, and a GET with fields, passes without asking (ask-gh-api-1). It looks through wrappers such as `timeout` and `sudo`, and into a command a shell runs.

## What it reads

- The hook's input: the Bash command.

## What it writes

- Nothing to disk. For a delivery command it answers with the decision "ask" and a reason saying that push, pull requests, merges, and releases are the owner's decisions; `gh api` is asked with the same reason. When it cannot read the command, it asks too, with a reason saying so. For any other command it prints nothing.

## What it asks the owner

- To confirm the push, the pull request, the merge, or the release, also when a `gh api` call makes it. Nothing else.

## Connects to

- [rules](rules.md), where R14 states the rule.
- [release](release.md) and [close](close.md), which end with commands this hook asks about.
- [commit-check](commit-check.md), the other `PreToolUse` hook.
- [permissions](permissions.md), for rules that ask on a forced push as well.

Source: [plugins/playbook/hooks/ask.sh](../../plugins/playbook/hooks/ask.sh), with helpers in [lib.sh](../../plugins/playbook/hooks/lib.sh), wired in [hooks.json](../../plugins/playbook/hooks/hooks.json)
