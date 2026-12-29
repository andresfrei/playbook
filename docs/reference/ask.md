# ask

The hook `ask` makes Claude Code ask the owner before a delivery action that reaches production, or that it cannot tell about (rule R14).

## When it runs

- At `PreToolUse` of a Bash command, when the command matches one of the filters of `hooks.json`: `git push`, `gh pr create`, `gh pr merge`, `gh release create`, `gh release edit`, `gh release delete`, `gh release upload`, `gh api`, and the forms with options between the words, such as `git -C dir push` or `gh -R o/r api`. The hook is set to block when it fails.
- The filters are best-effort: Claude Code also runs the hook for a command holding `$()`, backticks, or a variable. So the hook reads the command itself and acts only when it really pushes, creates or merges a pull request, or creates, edits, deletes, or uploads to a release. A `gh api` call counts as delivering when it writes, by a method other than GET (`-X`, `--method`) or by a field (`-f`, `-F`, `--field`, `--raw-field`, `--input`) with no method, to an endpoint with a `pulls`, `merge`, `merges`, or `releases` segment, or when it is a `graphql` call that holds a `mutation`; what the hook cannot read counts too (basics-23): a `graphql` query that is in a file or comes from a command substitution or a variable, and a write whose endpoint is missing or holds a substitution or a variable (`gh api "$ep" -f x=1`, `$'\x70ulls'`). A `gh api` run by `xargs` gets arguments from its input, so its endpoint counts as unreadable: it asks when it writes, and passes when it does not. It reads groups of short flags such as `-iXPUT`, and ignores redirections such as `2>&1`. Any other `gh api` call, and a GET with fields, passes without asking (ask-gh-api-1). It looks through wrappers such as `timeout`, `sudo`, `exec`, and `setsid`, and into a command a shell runs, also from a heredoc or `<<<`, and into the substitutions of a heredoc whose delimiter is not quoted. `gh pr new` and `gh release new` count as `create`; `git subtree push` and `git send-pack` count as delivering. The filters of `hooks.json` do not yet cover every one of these forms.

## What it asks

- A release command, a delivering `gh api` call, `git subtree push`, and `git send-pack`: always.
- A push, a pull request created, and a pull request merged: always, unless the project is declared (below). In a declared project:

| Command | Passes | Asks |
|---------|--------|------|
| `git push` | a branch that is not a production branch | a production branch; a force push; tags, `--all`, `--mirror`, `--prune`, wildcards |
| `git push` that deletes | a branch confirmed as merged | any other branch, the base, a production branch |
| `gh pr create` | yes | with `--repo` |
| `gh pr merge` | into a branch that is not a production branch | into a production branch; with `-d`, when the branch it deletes is the base or a production one |

- A compound command asks when any of its deliveries asks.

## The project

- It is declared by two lines of `docs/playbook/technology.md`, at the repository's root, each written once:
  - `Base branch: <branch>`, the branch may be in backticks.
  - `Production: none`, or one or more items separated by commas: `` branch `<name>` `` and `` command `<words>` ``.
  - A branch is written by its name, not as a ref: `refs/heads/main`, `heads/main`, or `origin/main` is not readable.
  - After the value, a decision reference in parentheses and a final period are accepted. With a line missing, repeated, `Open`, or with anything else in it, the project is not declared.
- The folder is the session's, or the literal one of a `cd` or `git -C` before the command; from it the hook goes up to the repository's root.

## When it cannot tell

It asks (basics-23). The main cases:

- The command: a quote left open; a process substitution (`<(` or `>(`); a delivery through `xargs`, `sudo`, or `env` with options, also inside the text of a shell they run; a `GIT_*`, `GH_*`, `HOME`, `XDG_CONFIG_HOME`, or `CDPATH` assignment or export anywhere in it.
- The folder: a folder that is a variable, a substitution, `~`, or does not exist; `cd` with no folder or with options; `pushd`, `popd`; a `cd` inside parentheses, a substitution, or a shell's text, in a command with `if`, a loop, or braces, or joined by `|`, `||`, or `&`; a delivery inside a shell's text or a substitution when the command has a `cd`, or also runs `ssh`, `docker`, or a similar program.
- The repository: `--git-dir`, `--work-tree`, `-R`, `--repo`, a pull request given as a URL.
- The push: `git -c`; an option the hook does not know; a value from a variable or a substitution; a remote that is not a configured one; a name that is a tag; a detached HEAD with no branch named; a configuration that changes what is sent (`remote.<name>.push` or `.mirror`, `push.default` other than `simple` or `current`, `push.followTags`, pushing of submodules).
- What the same command changes first, since the hook runs before all of it: the current branch, when the push or merge depends on it; the configuration, a remote, a tag, or the pull request; `technology.md`, when the command names it; a pull request opened, or a branch deleted, before a merge; a `git` or `gh` subcommand the hook does not know, which can be an alias, such as `git co main`. What comes after a delivery does not count (`git push && git checkout staging`), unless the order is not known: with `if`, a loop, braces, a function, a single `&`, or the change or the delivery inside a substitution or a shell's text. These forms only read and change nothing: `git branch` alone or with `--show-current`, `-v`, `-vv`, `-a`, `-r`, `--list`; `git remote` alone, `-v`, `show`, `get-url`; `git config` starting with `--get`, `--get-all`, `--list`, `-l`, `get`, or `list`, with no other option; `git tag` alone, `-l`, `--list`.
- A `git` or `gh` call that fails or answers nothing.

A branch is confirmed as merged when its last commit on the remote is in the base branch of that remote, as last fetched, or is the last commit of a merged pull request.

## What it reads

- The hook's input: the Bash command and the session's folder.
- Only for a command that delivers: `docs/playbook/technology.md`, the repository's branches, tags, remotes, and configuration (`git`), the remote's branch to delete (`git ls-remote`), and the pull request (`gh pr view`, `gh pr list`).

## What it writes

- Nothing to disk. When it asks, it answers with the decision "ask" and a reason: what the command reaches, such as `this merge reaches production (branch main)`, that the two lines are missing or not readable, what it could not tell, or, for a release or `gh api`, that push, pull requests, merges, and releases are the owner's decisions. Otherwise it prints nothing.

## Limits

- A delivery that is itself run through a script, an alias, `eval` with unquoted words, or `git submodule foreach` is not seen, and neither is what a sourced script changes.
- Also not seen: a command piped into a shell (`echo "git push" | sh`), a program named by a variable (`$SUDO git push`), a function written in one line as `function f { ... }`, and a command run on another machine (`ssh host "git push"`).

## Connects to

- [rules](rules.md), where R14 states the rule.
- [release](release.md) and [close](close.md), which end with commands this hook asks about.
- [commit-check](commit-check.md), the other `PreToolUse` hook.
- [permissions](permissions.md), for rules that ask on a forced push as well.

Source: [plugins/playbook/hooks/ask.sh](../../plugins/playbook/hooks/ask.sh), with helpers in [lib.sh](../../plugins/playbook/hooks/lib.sh), wired in [hooks.json](../../plugins/playbook/hooks/hooks.json)
