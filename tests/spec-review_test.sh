#!/bin/sh
# Tests that the agent reviewer keeps the line "tools: Read, Glob, Grep"
# exactly in its frontmatter, so it stays read-only and opens no documentation on the web
# (spec-review-2), and that the skill define names the agent reviewer
# (spec-review-1).
# Run from the repository root. AGENT and SKILL override the inputs.
AGENT=${AGENT:-plugins/playbook/agents/reviewer.md}
SKILL=${SKILL:-plugins/playbook/skills/define/SKILL.md}
MENTION="agent \`reviewer\`"

# problems: prints one line per check that fails.
problems() {
  awk '/^---$/{n++; next} n==1' "$AGENT" 2>/dev/null | grep -qx 'tools: Read, Glob, Grep' || echo 'the line "tools: Read, Glob, Grep" of the agent is missing or changed'
  grep -qF "$MENTION" "$SKILL" 2>/dev/null || echo 'the skill define does not name the agent reviewer'
}

failed=0
out=$(problems)
if [ -n "$out" ]; then printf 'not ok spec-review: %s\n' "$out"; failed=1; else echo 'ok spec-review'; fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
cp "$AGENT" "$tmp/agent.md"
cp "$SKILL" "$tmp/skill.md"

# selftest <case> <expected text>: problems must report the text.
selftest() {
  out=$(AGENT="$tmp/agent.md" SKILL="$tmp/skill.md" problems)
  if printf '%s\n' "$out" | grep -q "$2"; then printf 'ok %s\n' "$1"; else printf 'not ok %s: %s\n' "$1" "$out"; failed=1; fi
}
sed 's/^tools: .*/&, WebFetch/' "$AGENT" > "$tmp/agent.md"
selftest tool-added 'tools: Read, Glob, Grep'
{ sed 's/^tools: .*/&, WebFetch/' "$AGENT"; echo 'tools: Read, Glob, Grep'; } > "$tmp/agent.md"
selftest tools-line-only-in-body 'tools: Read, Glob, Grep'
grep -v '^tools:' "$AGENT" > "$tmp/agent.md"
selftest tools-line-removed 'tools: Read, Glob, Grep'
cp "$AGENT" "$tmp/agent.md"
sed "s/$MENTION/the reader/g" "$SKILL" > "$tmp/skill.md"
selftest define-mention-removed 'does not name the agent reviewer'

exit $failed
