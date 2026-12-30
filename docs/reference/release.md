# release

The skill `/playbook:release` sets a new version of the project, commits it, drafts the release notes, and delivers them. The owner is asked before anything publishes.

## When it runs

- The owner runs `/playbook:release` (optionally with a version) or asks for a release, or says yes when [close](close.md) recommends a version. Never because the work looks ready.

## What it reads

- First, the project's rules and its delivery skill, which win over the skill's own steps (basics-15).
- The lines `Base branch:` and `Production:` of `docs/playbook/technology.md`. The project is declared when both can be read.
- The line `Versioning:` of `docs/playbook/technology.md`, or else the manifest files of the project's technology, to find where the version is declared. When the line says never, it stops and tells the owner.
- The current version and the last tag (`git describe --tags --abbrev=0`), and the changes since that tag.

## What it writes

- On a branch, the new version in each file that declares it, committed as `chore: release <version>`. In a declared project the branch starts from the updated base (`git pull --ff-only`, or the local base with no remote). When the project's rules put the version commit on the branch of an open work, they win.
- The release notes, drafted and shown: what changed, and for a MAJOR version how to move from the one before.

## What it delivers

What is asked depends on what reaches production, and the [ask](ask.md) hook asks it, with no question of the skill's own (git-flow-1, git-flow-5). In a driven session, every push, pull request, merge, and release goes to the session that drives it (driven-self-answer-1).

- Declared project: it follows the same file as [close](close.md), `delivery.md`: the branch pushed, its pull request merged into the base, the branch deleted, and production reached, where the hook asks.
- It confirms the pull request is MERGED, tags the merge (`git tag v<version>`), and runs `git push origin v<version>` and `gh release create v<version>` with the notes from a file. Both publish, so the hook always asks for them, each in a Bash command of its own.
- When the owner refuses a prompt of the hook, a merge or a deploy too, it stops, tags nothing after it, and tells them the commands left.
- Declared, with `gh` missing or not signed in: it pushes the branch and stops with no tag; the pull request, its merge, and the release on GitHub are left to the owner (audit-2026-12-29-5).
- Declared with no remote: it merges into the base locally, deletes the branch, and tags; nothing is pushed or published.
- Not declared: it tells the owner the commands left to run or approve: push the branch, open and merge the pull request, `git tag v<version>` on the merge, `git push origin v<version>`, and `gh release create v<version>` with the notes.

## What it asks the owner

- To confirm the version. Given none, it proposes one by Semantic Versioning (MAJOR breaks an existing use, MINOR adds, PATCH fixes), with the number each kind gives.

## Connects to

- [close](close.md), which recommends the version and runs this skill on a yes.
- [ask](ask.md) and [wiki](wiki.md).

Source: [plugins/playbook/skills/release/SKILL.md](../../plugins/playbook/skills/release/SKILL.md), [delivery.md](../../plugins/playbook/skills/close/delivery.md)
