# Spec of the work git-flow

Status: Accepted (git-flow-5)

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

The playbook asks before every push, pull request, and merge, whatever it reaches. In several projects a merge to `main` does not reach production, and the owner had already delegated it in writing in huellitas-id (phase-1-107), viba (m2-validation-93), and selfbase (`CLAUDE.md`), but the hook `ask` asks all the same: it does not read the project's rules (`rules.md`: "the hooks that ask before heavy actions ask anyway"). The playbook also does not know a project's base branch or what reaches production, and does not delete a merged branch: on 2026-12-29 six projects of the owner held about 460 local branches already merged.

- Decided (git-flow-1): what is asked depends on whether the change reaches production, not on the action.
- Decided (git-flow-2): the flow covers a work from its branch to production, and each project declares its base branch and what reaches production.
- Decided (git-flow-3): the hook `ask` also stops the production deploy command.
- Decided (git-flow-4): `audit` deletes the branches already merged, on one yes per project.

- Decided (git-flow-5): the rest of this page.

### What a project declares

Two lines in `docs/playbook/technology.md`, next to `Delivery default:`, which stays as it is:

- `Base branch: <branch>`, the branch works start from and are merged into, such as `main` or `staging`.
- `Production: ` and what reaches it: `none`; or one or more of `` branch `<name>` `` and `` command `<words>` ``, separated by commas. It names only what puts a change in production by itself: ``Production: branch `main` `` when a merge to `main` deploys, ``Production: command `wrangler deploy` `` when it does not and the command does. Both only when each one reaches production on its own, such as a web and an API.

A project is **declared** when both lines can be read. With one missing, marked Open, or not readable, a push, a pull request, and a merge are asked as today. A declared `command` is asked whenever the line `Production:` can be read, with or without `Base branch:`.

The lines take questions away, so only the owner's yes writes or changes them: a driven session sends that question to the session that drives it, as with `Security audit:` (code-security-5), and so with the yes that deletes branches. The hook trusts the file as the repository holds it (code-security-9).

### The flow in a declared project

| Moment | What Claude does | Asked |
|--------|------------------|-------|
| A work starts | Updates the base from the remote and creates the work's branch from it | No |
| A unit ends | Runs its check, has `reviewer` read it when risky (R20), commits, and pushes the branch | No |
| What the line `Delivery:` says closes, a unit or the work | Opens the pull request with the description `close` drafts, waits for the repository's checks when it has any, and merges it to the base the way the project merges | Only when the base is a production branch |
| After the merge | Deletes the branch, local and remote, and updates the base | No |
| Production | Runs the command with a summary of what goes up, the works or units since the last time, in its `description`, which the permission prompt shows (git-flow-16) | Yes, once: the hook's prompt is the question, with no dialog before it |

- Claude never merges with a check failing or pending, a finding of `reviewer` not resolved, or a build that departs from its spec: it stops and tells the owner.
- With no remote, there is no push and no pull request: the merge to the base is local.
- Production follows the merge that delivers, one item of the line `Production:` at a time: a production branch other than the base is reached by a pull request from the base to it, and a `command` runs from the updated base (git-flow-14).
- Nothing is committed on the base: what is written with the session on it gets a branch and a pull request of its own.
- The flow after the build is one file, `skills/close/delivery.md`, which `close` and `release` read.
- A rule of the project wins over this flow (basics-15), and its delivery skill is read first; the hook asks by the two lines anyway.

### What the hook asks

| Command | Declared project | Not declared |
|---------|------------------|--------------|
| `git push` of a branch that is not a production branch | Passes | Asks |
| `git push` that deletes a branch the hook confirms as merged | Passes | Asks |
| `git push` that deletes any other branch, the base, or a production branch | Asks | Asks |
| `gh pr close` that deletes the branch | Asks | Asks |
| `gh pr create` | Passes | Asks |
| `gh pr merge` to a branch that is not a production branch | Passes | Asks |
| `git push` or `gh pr merge` to a production branch | Asks | Asks |
| A force push, or a push of tags, `--all`, or `--mirror` | Asks | Asks |
| `gh release` create, edit, delete, upload; a `gh api` call that delivers (ask-gh-api-1) | Asks | Asks |
| A command that runs the words of a declared `command` | Asks | Asks when `Production:` can be read |

- Exceptions to git-flow-1, asked wherever they arrive: a force push and the deletion of a branch not merged, which cannot be undone; tags and releases, which publish; and `gh api`, whose target the hook does not read and which is rare next to `gh pr`.
- **Which project.** The folder is the session's, or the literal one of a `cd` or `-C` before the command, in any part of a compound command. From it the hook goes up to the root with `git rev-parse --show-toplevel`, as `commit-check.sh` does, so `cd apps/web && wrangler deploy` finds the lines.
- **Which target.** Of a push, its refspec, or else what git would push to; of `gh pr merge`, `gh pr view --json baseRefName`. A branch is merged when its last commit is in the base, or is the last commit of a pull request merged into the base (git-flow-13).
- **When it cannot tell.** For a command that delivers, the hook asks when it cannot read the project, the branch, or the target (basics-23): a variable, a substitution, `--repo`, a `gh` call that fails. For a deploy command, which can be any, it asks only when the text holds the first word of a command declared in the session's project or in a folder it could read; any other command passes in silence, whatever variables it holds.
- **Known limit.** A deploy run through a script, an alias, or a runner the line does not name, such as `npx wrangler deploy` when the line says `wrangler deploy`, is not seen: the line holds the command as the project runs it. `docs/reference/ask.md` lists the rarer forms (git-flow-8, git-flow-9).
- The reason shown says what the command reaches, such as "this merge reaches production (branch main)".

## Out of scope

- playbot: its guard refuses every push and merge in a bot session, and a driven session still sends them to the session that drives it (driven-self-answer-1).
- Writing the two lines in the owner's projects, and pushing or creating a remote for those that lack it: the owner's setup, resolved apart by running `audit` in each one (audit-decided-2).
- Creating CI, a `staging` branch, or branch protection for a project.
- Deploying: the playbook stops the deploy to ask, and each project keeps its own way to deploy.
- `git merge` run locally, which reaches nothing outside the machine.

## Technology

Checked on 2026-12-29 in https://code.claude.com/docs/en/hooks.md, https://code.claude.com/docs/en/permissions.md, https://cli.github.com/manual/gh_pr_view, and https://cli.github.com/manual/gh_pr_list, with `gh` 2.92.0.

| Need | Technology | Why |
|------|------------|-----|
| Stop a command for the owner | The `PreToolUse` hook `ask.sh`, as today | permissions.md: "The hook output can deny the tool call, force a prompt, or skip the prompt to let the call proceed." |
| See a deploy command, which can be any | One `Bash` entry in `hooks.json` with no `if`, in place of the 13 filtered ones of `ask.sh` (git-flow-7) | hooks.md: "The `if` field is optional; without it, every handler in the matched group runs." On the owner's machine `ask.sh` takes about 13 ms for a command that cannot deliver, 16 ms when a command is declared; it took 35 ms before |
| A hook that fails does not let a deploy through | `"onFailure": "block"`, as the other entries | hooks.md: "A policy hook with a wrong path or a crashing script then lets everything through." |
| The base of a pull request | `gh pr view --json baseRefName` | gh_pr_view lists the field |
| A branch merged with squash, which `git branch --merged` does not list | `gh pr list --state merged --base <base> --head <branch> --json headRefOid` (git-flow-13), one call per branch, compared with the branch's last commit | gh_pr_list: `--limit` is 30 by default, so a list without `--head` would miss branches |

Skills: `skill-creator` and `claude plugin validate` for the changes to `define`, `close`, `release`, and `audit`, as `skills.md` says; none for the hook, which is plain shell (audit-2026-11-25-1).

## Check

- Offline, `tests/hooks_test.sh`: each row of "What the hook asks", in a declared and a not declared repository, with a stand-in for `gh`; a session in a subfolder, a `cd` to a subfolder, and a `cd` to another project that declares the command; each case the hook cannot tell; `for f in $(ls); do cat $f; done` passes in a project with a declared command; and `hooks.json` holds one `Bash` entry with no `if` that runs the hook and blocks on failure.
- Offline, one test per unit: the skills that unit changes name the two lines by the words the hook reads.
- Live, as `.claude/rules/plugin-checks.md` asks, in a throwaway repository with a local remote and a stand-in for `gh`, three counted sessions of each:
  - `hook-delivery`: a push to a branch that is not production is not stopped by the installed hook, and one to production is;
  - `hook-deploy`: a declared command is stopped by the installed hook;
  - `flow-start`: `define` asks for the missing lines and starts the branch from the updated base;
  - `flow-close`: with one pull request per unit, a closed unit is pushed and merged and its branch deleted with no question; the same with the base as production asks once;
  - `flow-release`: `release` asks for what publishes;
  - `audit`: it reports a missing line, no remote, a base with commits not pushed, and the merged branches, and deletes, on the yes, only those; a driven session sends the questions of the two lines and of the deletion instead of answering them.
- `rules.md` and the options' lines stay within the budget of `.claude/rules/rules-budget.md`.
- Every check of `CLAUDE.md` passes.

## Units

| Unit | What it delivers | Check | Status |
|------|------------------|-------|--------|
| hook-delivery | `ask.sh` and `lib.sh` read the two lines and ask for a push, a pull request, and a merge by what they reach; `docs/reference/ask.md` | Its offline tests and its live check | Done |
| hook-deploy | `ask.sh` and one entry of `hooks.json` with no `if` stop a declared `command`; that entry also brings to the hook the forms no filter matched, such as `gh pr new` and `git send-pack`; `docs/reference/ask.md` | Its offline tests and its live check | Done |
| flow-start | `define` asks for the two lines when they are missing and starts the work's branch from the updated base; `docs/reference/define.md` | Its offline test of the words and its live check | Done |
| flow-close | R14 and R18 of `rules.md` say the same as the hook; `close` pushes, opens, merges, and deletes the branch; both READMEs, `docs/reference/close.md` and `rules.md` | Its offline test of the words and its live check, also with a production branch other than the base | Done |
| flow-release | `release` delivers its commit by the same rule, and the hook asks for what publishes; `docs/reference/release.md` | Its offline test of the words and its live check | Done |
| audit | `audit` reports a missing `Base branch:` or `Production:` line, a repository with no remote, a base with commits not pushed, and the branches already merged, listed by a script that only reads (git-flow-12), which it deletes on one yes, never one with work not merged; `docs/reference/audit.md` | Its offline tests and its live check | Done |

The units `hook-delivery` and then `hook-deploy` go first (git-flow-6): both change `ask.sh`, and with the flow alone the hook would still ask at each step. `reviewer` read the diff of both from `main`, and then its fixes. The three `flow` units (git-flow-10) and `audit` change different files and are built at the same time after them (git-flow-11), each with an offline test file of its own. At the close, `product.md` changes where it says that `close` "opens nothing" (verifiable-work-1) and that push, pull requests, and merges are the person's decisions (basics-13, R14).
