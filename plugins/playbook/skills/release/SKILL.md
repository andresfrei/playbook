---
name: release
description: Release a new version of the project. Sets the version, commits, drafts the release notes, and delivers them; the owner is asked before anything publishes.
argument-hint: "[version]"
background: false
---

## When to use

- The owner runs `/playbook:release` or asks for a release, or says yes when `close` recommends a version (agent-runs-skills-1). Never because the work looks ready.

## Steps

1. Read the project's rules and its delivery skill first: they win over these steps (basics-15). The project is declared when the lines `Base branch:` and `Production:` of `docs/playbook/technology.md` can both be read; a line missing, Open, or not readable means it is not. Find where the project declares its version, as the line `Versioning:` of `docs/playbook/technology.md` says (delivery-versioning-3), or else the manifest files of its technology. When the line says never, stop and tell the owner. Read the current version and the last tag with `git describe --tags --abbrev=0`.
2. Take the version from `$ARGUMENTS`, or propose one by Semantic Versioning from the changes since the last tag: MAJOR breaks an existing use, MINOR adds, PATCH fixes. Name the number each kind gives from the current version next to it, such as "PATCH: 5.5.1" from 5.5.0 (audit-decided-4). Ask the owner to confirm it.
3. On a branch, change the version in each file that declares it, and commit `chore: release <version>`. In a declared project the branch starts from the updated base: switch to the base and `git pull --ff-only`; with no remote, from the local base; in a worktree with the base checked out elsewhere, `git fetch` and branch from `<remote>/<base>`. When the pull fails because the base diverged, stop and tell the owner. When the project's rules put the version commit on the branch of an open work, they win.
4. Draft the release notes: what changed, in a few lines per change, and for a MAJOR version how to move from the one before. They cover every work closed since the last tag from step 1 (release-cadence-1). A work counts when a file of its folder `docs/playbook/works/<work>/` changed in `git log <last tag>..HEAD`; with no tag, every closed work counts. Each work's notes come from its spec's "What and why" and the commits that built it; changes with no work, such as an audit's fixes, come from the commits. The draft names each work it covers. Show them.
5. Once the notes are shown, deliver. What is asked depends on what reaches production, and the hook `ask` asks it: the skill adds no question of its own (git-flow-1, git-flow-5). In a driven session, every push, pull request, merge, and release goes to the session that drives it, also one the hook would let pass (driven-self-answer-1).
   - Declared: read `${CLAUDE_PLUGIN_ROOT}/skills/close/delivery.md` and follow it: it pushes the branch, merges its pull request into the base, deletes the branch, and reaches production. Then, on the updated base and only once the pull request is MERGED, tag the merge (`git tag v<version>`) and run `git push origin v<version>` and `gh release create v<version>` with the notes from a file. Both publish, so the hook always asks for them: run each in a Bash command of its own with literal names, with no dialog before it, since the hook's prompt is the question. When the owner refuses one of these two, or anything of that file that takes the version to the base or to production, stop there, with no tag after it, and tell them the commands left: a release differs in this from what that file says of a refusal.
   - Declared with no remote: the same file says how to merge locally; then tag. Nothing is pushed or published.
   - Not declared: tell the owner the commands left, which are theirs to run or approve: push the branch, open and merge the pull request, then `git tag v<version>` on the merge, `git push origin v<version>`, and `gh release create v<version>` with the notes.

## Output

- The version, the files changed, the commit, the notes, what was pushed, merged, tagged, and published, and the commands left for the owner, if any.
