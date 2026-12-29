# Learned in the work git-flow

- `project_dir` and `field` in `hooks/lib.sh` both run `awk`, so a hook cannot know the session's folder from its input without `awk`.
- The wiki is at the repository's root while a session or a `cd` may be in a subfolder; a hook that reads `docs/playbook/` must go up with `git rev-parse --show-toplevel`, as `commit-check.sh` and `session-start.sh` do.
- `tests/hooks_test.sh` runs the hook scripts directly; for `ask.sh`, the only test of `hooks.json` counts that each entry has `onFailure`, so a missing or wrong entry is not noticed.
- A new line of `technology.md` that takes away a question needs the guard `Security audit:` has: a driven session sends that question to the session that drives it.
- An offline test that covers the words of several skills ties together the units that change them, so those units cannot each pass their check when built at the same time.
