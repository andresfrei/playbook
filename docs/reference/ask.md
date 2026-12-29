# ask

The hook `ask` makes Claude Code ask the owner before a delivery action that reaches production, or that it cannot tell about (rule R14), and before a command the project declares as reaching production.

## When it runs

- At `PreToolUse` of every Bash command: `hooks.json` has no filter, because a declared command can be any. The hook is set to block when it fails.
- A command that can neither deliver nor deploy leaves early. The hook reads the command itself and acts only when it really pushes, creates or merges a pull request, creates, edits, deletes, or uploads to a release, or runs a declared command. A `gh api` call counts as delivering when it writes, by a method other than GET (`-X`, `--method`) or by a field (`-f`, `-F`, `--field`, `--raw-field`, `--input`) with no method, to an endpoint with a `pulls`, `merge`, `merges`, or `releases` segment, or when it is a `graphql` call that holds a `mutation`; what the hook cannot read counts too (basics-23): a `graphql` query that is in a file or comes from a command substitution or a variable, and a write whose endpoint is missing or holds a substitution or a variable (`gh api "$ep" -f x=1`, `$'\x70ulls'`). A `gh api` run by `xargs` gets arguments from its input, so its endpoint counts as unreadable: it asks when it writes, and passes when it does not. It reads groups of short flags such as `-iXPUT`, and ignores redirections such as `2>&1`. Any other `gh api` call, and a GET with fields, passes without asking (ask-gh-api-1). It looks through wrappers such as `timeout`, `sudo`, `exec`, and `setsid`, and into a command a shell runs, also from a heredoc or `<<<`, and into the substitutions of a heredoc whose delimiter is not quoted. `gh pr new` and `gh release new` count as `create`; `git subtree push` and `git send-pack` count as delivering.

## What it asks

- A release command, a delivering `gh api` call, `git subtree push`, and `git send-pack`: always.
- `gh pr close` with `-d` or `--delete-branch`: always, since a pull request closed without a merge leaves a branch that can hold work not merged. Without the option it passes.
- A push, a pull request created, and a pull request merged: always, unless the project is declared (below). In a declared project:

| Command | Passes | Asks |
|---------|--------|------|
| `git push` | a branch that is not a production branch | a production branch; a force push; tags, `--all`, `--mirror`, `--prune`, wildcards |
| `git push` that deletes | a branch confirmed as merged | any other branch, the base, a production branch |
| `gh pr create` | yes | with `--repo` |
| `gh pr merge` | into a branch that is not a production branch | into a production branch; with `-d`, when the branch it deletes is the base or a production one |

- A command that runs a declared `command`: always.
- With `git push <remote> ...` declared, with or without options, any push to that remote, whatever it sends.
- A compound command asks when any of its parts asks.

## The declared command

- It counts whenever the line `Production:` can be read, with or without `Base branch:`.
- Its words are plain words. One that holds `$`, a backtick, `;`, `&`, `|`, `<`, `>`, a parenthesis, a quote, or a backslash makes the whole line not readable.
- The declared words are read as the command is. A wrapper or an assignment at the start, such as `sudo`, is dropped on both sides.
- A command runs a declared one when its program is the same and each other declared word is among its arguments, in any order. Folders of the program are ignored, a leading `./` and a final `/` are dropped, and `--name=value` counts as two words.
- With `wrangler deploy` declared, `wrangler --config c deploy`, `timeout 60 wrangler deploy`, and `bash -c "wrangler deploy"` ask. `wrangler dev`, `echo wrangler deploy`, and `git commit -m "wrangler deploy"` pass.
- The project is the one of the folder where that command runs: the session's, or the one of a literal `cd` or `-C` before it.
- A declared command that holds `-C`, such as `make -C ../infra deploy`, is also matched from the folder it starts in.

## The project

- It is declared by two lines of `docs/playbook/technology.md`, at the repository's root, each written once:
  - `Base branch: <branch>`, the branch may be in backticks.
  - `Production: none`, or one or more items separated by commas: `` branch `<name>` `` and `` command `<words>` ``.
  - A branch is written by its name, not as a ref: `refs/heads/main`, `heads/main`, or `origin/main` is not readable.
  - After the value, a decision reference in parentheses and a final period are accepted. With a line missing, repeated, `Open`, or with anything else in it, the project is not declared.
- The folder is the session's, or the literal one of a `cd` or `git -C` before the command; from it the hook goes up to the repository's root.

## When it cannot tell

For a declared command, it asks only when the command may run one, and says so. Any other command passes in silence, whatever variables it holds.

- A value the hook cannot read can stand for a declared word: `wrangler $ACTION` asks. What follows the value in the same word is not compared, and `xargs` adds one such value, at the end. `make VERSION=$(git describe) build` passes with `make deploy` declared.
- It can stand for several words: `wrangler $ARGS` asks with `wrangler deploy --env production` declared. It stands for none once another subcommand is written, that is, a literal word that is neither declared nor an option: `npm run test "$FILE"` passes with `npm run deploy` declared, and `git commit -m "$(cat x)"` and `git -C "$d" status` with `git push heroku main` (git-flow-8). So with `sh deploy.sh` declared, a loop that runs `sh "$t"` for each test asks too; declared and run as `./deploy.sh`, it does not.
- A program that is a value, such as `$W deploy`, matches when the text holds the declared program.
- When the folder cannot be told (the folder cases below, or `sudo` or `env` with options), the commands of the session's project and of every folder the command names are matched. A folder named only by an option of `env` or `sudo` is not one of them. A leading `~` or `$HOME` in those names is read as the home folder.
- When the command cannot be read to its end, it asks when the text holds the program of a command declared in one of those projects.
- A folder that is no repository, or a project with no readable `Production:`, declares no command.

For a delivery it asks (basics-23). The main cases:

- The command: a quote left open; a process substitution (`<(` or `>(`); a delivery through `xargs`, `sudo`, or `env` with options, also inside the text of a shell they run; a `GIT_*`, `GH_*`, `HOME`, `XDG_CONFIG_HOME`, or `CDPATH` assignment or export anywhere in it.
- The folder: a folder that is a variable, a substitution, `~`, or does not exist; `cd` with no folder or with options; `pushd`, `popd`; a `cd` inside parentheses, a substitution, or a shell's text, in a command with `if`, a loop, or braces, or joined by `|`, `||`, or `&`; a delivery inside a shell's text or a substitution when the command has a `cd`, or also runs `ssh`, `docker`, or a similar program.
- The subcommand: a value where it goes, such as `git $a origin main` or `gh pr $ACTION 9`, when the text also holds `push` or `send-pack` for `git`, or `pr`, `release`, or `api` for `gh`. This does not depend on the project being declared. The endpoint of `gh api` is not a subcommand.
- The order: a pull request opened anywhere in the command, or a branch both pushed and deleted, when the order they run in is not the one written (a substitution, a function, `if`, a loop, braces, a single `&`).
- The repository: `--git-dir`, `--work-tree`, `-R`, `--repo`, a pull request given as a URL.
- The push: `git -c`; an option the hook does not know; a value from a variable or a substitution; a remote that is not a configured one; a name that is a tag; a detached HEAD with no branch named; a configuration that changes what is sent (`remote.<name>.push` or `.mirror`, `push.default` other than `simple` or `current`, `push.followTags`, pushing of submodules).
- What the same command changes first, since the hook runs before all of it: the current branch, when the push or merge depends on it; the configuration, a remote, a tag, or the pull request; `technology.md`, when the command names it; a pull request opened, or a branch deleted, before a merge; a `git` or `gh` subcommand the hook does not know, which can be an alias, such as `git co main`. What comes after a delivery does not count (`git push && git checkout staging`), unless the order is not known: with `if`, a loop, braces, a function, a single `&`, or the change or the delivery inside a substitution or a shell's text. These forms only read and change nothing: `git branch` alone or with `--show-current`, `-v`, `-vv`, `-a`, `-r`, `--list`; `git remote` alone, `-v`, `show`, `get-url`; `git config` starting with `--get`, `--get-all`, `--list`, `-l`, `get`, or `list`, with no other option; `git tag` alone, `-l`, `--list`.
- A `git` or `gh` call that fails or answers nothing.

A branch is confirmed as merged when its last commit on the remote is in the base branch of that remote, as last fetched, or is the last commit of a pull request merged into that base (git-flow-13).

## What it reads

- The hook's input: the Bash command and the session's folder.
- For any command: `docs/playbook/technology.md` of the session's project. For a command with `cd`, `pushd`, or `-C`, also of the folders it goes to.
- Only for a command that delivers: the repository's branches, tags, remotes, and configuration (`git`), the remote's branch to delete (`git ls-remote`), and the pull request (`gh pr view`, `gh pr list`).

## What it writes

- Nothing to disk. When it asks, it answers with the decision "ask" and a reason: what the command reaches, such as `this merge reaches production (branch main)` or `this command reaches production (command wrangler deploy)`, that the two lines are missing or not readable, what it could not tell, or, for a release, `gh api`, `git send-pack`, or `git subtree`, that these are the owner's decisions wherever they arrive. Otherwise it prints nothing.

## Limits

- A deploy run through a script, an alias, or a runner the line does not name is not seen: `npx wrangler deploy` passes when the line says `wrangler deploy`. Declare the command as the project runs it.
- A deploy is also not seen through `eval` with unquoted words, a pipe into a shell, or on another machine (`ssh host "wrangler deploy"`). `-C` is read only with its folder as the next word.
- A declared word is also not seen in a variable after another literal word (`make build $T`, `wrangler --config c $ACTION`), in braces (`make {build,deploy}`), or as a folder written another way, such as its absolute path.
- A subcommand that `xargs` takes from its input is not seen: `echo push origin main | xargs git`.
- What comes between a `<<WORD` written inside quotes or a comment and a later line that holds only `WORD` is not read.
- A delivery or a deploy run through a wrapper the hook does not know (`flock`, `doas`, `find -exec`), or as the text of `env -S`, is not seen.
- An option in a variable is not seen by the check of `gh pr close`: `gh pr close 5 $OPTS` passes.
- Other arguments of a declared command do not count, so its dry run asks too: `wrangler deploy --dry-run`.
- A delivery that is itself run through a script, an alias, `eval` with unquoted words, or `git submodule foreach` is not seen, and neither is what a sourced script changes.
- Also not seen: a command piped into a shell (`echo "git push" | sh`), a program named by a variable (`$SUDO git push`), a function written in one line as `function f { ... }`, and a command run on another machine (`ssh host "git push"`).

## Connects to

- [rules](rules.md), where R14 states the rule.
- [release](release.md) and [close](close.md), which deliver in a declared project and leave the questions to this hook, and [audit](audit.md), which deletes merged branches.
- [commit-check](commit-check.md), the other `PreToolUse` hook.
- [permissions](permissions.md), for rules that ask on a forced push as well.

Source: [plugins/playbook/hooks/ask.sh](../../plugins/playbook/hooks/ask.sh), with helpers in [lib.sh](../../plugins/playbook/hooks/lib.sh), wired in [hooks.json](../../plugins/playbook/hooks/hooks.json)
