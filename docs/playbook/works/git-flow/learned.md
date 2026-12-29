# Learned in the work git-flow

- `project_dir` and `field` in `hooks/lib.sh` both run `awk`, so a hook cannot know the session's folder from its input without `awk`.
- The wiki is at the repository's root while a session or a `cd` may be in a subfolder; a hook that reads `docs/playbook/` must go up with `git rev-parse --show-toplevel`, as `commit-check.sh` and `session-start.sh` do.
- `tests/hooks_test.sh` runs the hook scripts directly; for `ask.sh`, the only test of `hooks.json` counts that each entry has `onFailure`, so a missing or wrong entry is not noticed.
- A new line of `technology.md` that takes away a question needs the guard `Security audit:` has: a driven session sends that question to the session that drives it.
- An offline test that covers the words of several skills ties together the units that change them, so those units cannot each pass their check when built at the same time.
- `has` in `hooks/lib.sh` does not see `eval git push` with unquoted words, because each word after `eval` is read as its own text.
- An awk function in `lib.sh`'s program cannot share a name with another function's local variable: `gawk` accepted it in the tests, but it is not portable.
- `tests/hooks_test.sh` is checked by what `grep -v '^ok'` prints, so a test name built from a multi-line command must have its newlines removed.
- In `hooks/lib.sh`, the reader reads command substitutions and shell texts after the whole outer command, so their position relative to a `cd` or `git checkout`, and a wrapper such as `xargs` or `sudo` before `sh -c`, are lost unless they are carried over.
- A PreToolUse hook sees the repository before the command runs, so any check of the current branch, config, or remotes must also look for commands in the same line that change them; an alias can hide such a change.
- A heredoc with an unquoted delimiter runs the backticks and `$()` in its body, so a pull request description written with `<<EOF` can run a command it only meant to mention.
- The `if` filters of `hooks.json` decide whether `ask.sh` runs at all, so a delivery form added to `ask.sh` also needs an entry that lets it through.
- `has` in `hooks/lib.sh` runs one `awk` per form searched, so each new form in `ask.sh` adds a few milliseconds to every command the hook sees.
- A live check of a hook with `--plugin-dir` turns off the installed copy with `--settings '{"enabledPlugins":{"playbook@playbook":false}}'`: the installed hook would ask too and hide the result.
- A live check's fixture that asks for a direct push to production does not also declare a delivery by pull request: R8 makes the session question the request before the hook is reached.
- The subagent's "Learned" lines are appended to `learned.md`, which can already exist from the definition: read it first (it was overwritten once and restored from git).
