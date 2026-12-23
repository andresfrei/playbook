#!/bin/sh
# SessionStart: prints the project's wiki README when there is one. It is a hook
# of its own, apart from session-start.sh, because Claude Code caps the output
# of each hook at 10,000 characters and measures each on its own (hooks.md), so
# the README does not share the cap with the rules (readme-budget-1). Past the cap Claude would
# get only a file path, so a README over 9,000 bytes is not printed: one line
# asks to read it first and shorten it.
# shellcheck disable=SC1091 # lib.sh is sourced at run time.
. "${CLAUDE_PLUGIN_ROOT}/hooks/lib.sh"
budget=9000
# The wiki lives at the root of the repository, also for a session started in
# one of its folders.
dir=$(project_dir)
root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || root=$dir
readme=$root/docs/playbook/README.md
[ -f "$readme" ] || exit 0
if [ "$(wc -c < "$readme" | tr -d ' ')" -le "$budget" ]; then
  printf '# The wiki: docs/playbook/README.md\n\n'
  cat "$readme"
else
  printf 'docs/playbook/README.md is over %s characters, too long to load: read it first, and shorten it.\n' "$budget"
fi
