#!/bin/sh
# Tests that the agent reviewer keeps the line "tools: Read, Glob, Grep"
# exactly, so it stays read-only and opens no documentation on the web
# (spec-review-2).
# Run from the repository root. AGENT overrides the input.
AGENT=${AGENT:-plugins/playbook/agents/reviewer.md}

# problems: prints one line per check that fails.
problems() {
  grep -qx 'tools: Read, Glob, Grep' "$AGENT" 2>/dev/null || echo 'the line "tools: Read, Glob, Grep" of the agent is missing or changed'
}

failed=0
out=$(problems)
if [ -n "$out" ]; then printf 'not ok spec-review: %s\n' "$out"; failed=1; else echo 'ok spec-review'; fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
cp "$AGENT" "$tmp/agent.md"

# selftest <case> <expected text>: problems must report the text.
selftest() {
  out=$(AGENT="$tmp/agent.md" problems)
  if printf '%s\n' "$out" | grep -q "$2"; then printf 'ok %s\n' "$1"; else printf 'not ok %s: %s\n' "$1" "$out"; failed=1; fi
}
sed 's/^tools: .*/&, WebFetch/' "$AGENT" > "$tmp/agent.md"
selftest tool-added 'tools: Read, Glob, Grep'
grep -v '^tools:' "$AGENT" > "$tmp/agent.md"
selftest tools-line-removed 'tools: Read, Glob, Grep'

exit $failed
