# Spec of the work release-cadence

Status: Accepted (release-cadence-2)

Learned: 2026-12-04

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why (release-cadence-1)

A project whose line `Versioning:` says "after several works together" (delivery-versioning-3) merges works to its main branch and releases only when the owner asks. Today `close` then says nothing about versions, so nobody sees how much is waiting, and `release` drafts its notes from "the changes since the last tag" with no rule on how to find them, so a release of several works risks notes of the last one only.

With a declared `version`, pushed commits do not reach users until the version changes (https://code.claude.com/docs/en/plugins/host-marketplace.md, read 2026-12-04), so accumulating on the main branch is already safe; what is missing is seeing and releasing what accumulated.

## What changes

1. `close`, step 8, under "after several works together": instead of recommending a version, list the works closed since the last tag, by name, as "Not released since <tag>: <work>, <work>". A work counts when a file of its folder `docs/playbook/works/<work>/` changed in `git log <last tag>..HEAD`; with no tag, every closed work counts. It still recommends a version only when the owner asks, and runs `release` on a yes, as today.
2. `release`, step 4: the notes cover every work closed since the last tag, found the same way, each from its spec's "What and why" and the commits that built it; changes with no work, such as an audit's fixes, come from the commits. The draft names each work it covers.

## Out of scope

- Release channels, stable and latest, as two marketplaces on two refs (release-cadence-1).
- Changing this repository's own line `Versioning:` (audit-decided-2): resolved apart, after the work.
- A changelog file kept by hand.

## Check

- `check-wiki.sh`, the tests, `shellcheck`, and `claude plugin validate .` pass.
- Live check, in a throwaway repository with a tag `v0.1.0`, a `technology.md` whose line `Versioning:` says after several works together, and two works with commits after the tag: `claude -p --plugin-dir plugins/playbook` closing the second work prints both works as not released since `v0.1.0` and recommends no version; `/playbook:release 0.2.0` drafts notes naming both works. The data it writes under `~/.claude/plugins/data/playbook-inline/` is removed afterwards.

## Units

| Unit | What | Check | State |
|------|------|-------|-------|
| close-pending | Change 1 | The close half of the live check | Done |
| release-notes | Change 2 | The release half of the live check | Done |
