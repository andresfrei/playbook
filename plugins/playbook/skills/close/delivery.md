# Delivery in a declared project

How `close` and `release` deliver where `docs/playbook/technology.md` declares `Base branch:` and `Production:` (git-flow-1, git-flow-2). "Delivers" below is what the line `Delivery:` says closes: the work, or each unit; a worktree of its own delivers the work.

## Always

- Run each push, pull request, merge, branch deletion, and declared `command` in a Bash command of its own, with literal names and no variables: the hook `ask` asks when it cannot read them.
- Ask nothing before these commands: where one has to be asked, the hook's prompt is the question. When the owner refuses one, do not retry it: say what is pending, and go on as step 5 says for a merge of step 4, and with the next item for one of step 7.
- A command that reaches production, a merge into a production branch or a declared `command`, carries its summary in the `description` parameter of the Bash call, in the owner's language: "Goes to production: <the works or units since the last time, each with what changes for who uses the product>", as long as it needs. The permission prompt shows that `description` above the command, and it is what the owner decides on: a `description` such as "Merge the pull request", or none, leaves them without it, and so does a summary written only in the pull request.
- Never commit on the base, nor push it. With the session on the base, as when the units were delivered one by one or `audit` wrote something after the merge, create a branch from it first, such as `docs/<work>-close`, and deliver that branch as below.
- Never delete the base or a production branch.
- In a driven session, send every push, pull request, merge, and declared `command` to the session that drives it, also one the hook would let pass (driven-self-answer-1).

## Without `gh`

When a pull request is due, run `gh auth status` first. With `gh` missing or not signed in, the pull request and the merge are the owner's: do not merge or push the base in their place.

- Push the branch, stay on it, and tell the owner what is left to them: open the pull request into `<base>` with the title and the path of the description's file, and merge it, with the summary "Goes to production: ..." when the base is a production branch. Name what step 4 would not merge with, such as a finding not resolved or the repository's checks. Tell them to say, once it is merged, `/playbook:close <branch> is merged`, or the same with `/playbook:release`: a later session goes on from there.
- Steps 5 to 8 wait for that merge; the skill's own steps go on. `release` stops there, with no tag, and names what is left after the merge: the tag, its push, and `gh release create` with the path of the notes' file, which stays the owner's.
- When the owner says it is merged, `git fetch` and confirm it with `git merge-base --is-ancestor <branch> <remote>/<base>`, in place of `gh pr view`. Confirmed, go on from the update of the base in step 5. Not confirmed, go on only when the owner says it was a squash or a rebase and `<remote>/<base>` holds the change, and keep the branch, saying why; otherwise stop and tell the owner it is not in the base.
- In step 7, a pull request from the base to another production branch is left to the owner the same way, and confirmed with `git merge-base --is-ancestor <remote>/<base> <remote>/<production branch>`: `close` goes on with step 8, and `release` tags only once it is confirmed. A declared `command` still runs.

## Steps

1. Commit what is closed, with its wiki changes, and push its branch. When it does not deliver yet, such as a unit of a work with one pull request, stop here.
2. `gh pr create --base <base> --title <title> --body-file <file>`.
3. When the repository has checks, wait for them with `gh pr checks <number> --watch`. Just after the pull request opens it can report none although the repository has workflows for pull requests: look again.
4. `gh pr merge <number>`, with the `description` "Goes to production: ..." when the base is a production branch, the way the project merges: its rules, else how the last pull requests were merged, else `--merge`. Use `--admin` or `--auto` only when the project's rules say so.
   Do not merge with a check failing or pending, a finding of `reviewer` not resolved, a build that departs from its spec, or a review the repository requires: stop and tell the owner.
5. Go on with steps 5 to 8 only once `gh pr view <number> --json state` shows MERGED: a merge can be refused, or wait for `--auto` or a queue. Until then stay on the branch, which holds the work, and tell the owner the pull request is pending; the skill's own steps go on. Then update the base: `git switch <base>`, then `git pull --ff-only`. When it fails because the base diverged, stop and tell the owner; never reset it. In a worktree, where the base is checked out elsewhere: `git fetch`, then `git switch --detach <remote>/<base>`.
6. Delete the branch, when `gh pr view <number> --json state,headRefOid` shows MERGED and the same commit as `git rev-parse <branch>`: on the remote when it is still there, then the local one with `git branch -D <branch>`. With another commit, keep it and tell the owner: it holds work not merged. Stay on the base.
7. Production, after each merge, a unit's too, and before any other step of the skill: go through the line `Production:`, one item at a time, each merge or command with its `description` "Goes to production: ...". `none` has nothing to do.
   - a branch that is the base: step 4 already reached it;
   - another branch: a pull request from the base to it, the open one when there is one, with the checks and the limits of steps 3 and 4, merged with `--merge` unless the project's rules say otherwise: a squash would leave the two branches with different commits;
   - a `command`: run it from the updated base, as the project runs it.

   One refused here stays pending, is in the base, and goes up with the next.
8. With a unit of the work left, create its branch from the base, named as this one was.

With no remote there is no push and no pull request: when it delivers, merge the branch into the base locally, delete it with `git branch -d`, and go on with the commands of step 7.
