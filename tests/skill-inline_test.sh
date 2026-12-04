#!/bin/sh
# Tests that every skill of the plugin runs inline in the conversation: its
# frontmatter has `background: false` and no `context: fork`, since every skill
# asks the owner with AskUserQuestion, which a subagent lacks (skill-background-1).
# Run from the repository root. SKILLS overrides the checked folder.
SKILLS=${SKILLS:-plugins/playbook/skills}

# problems: prints one line per skill that could leave the conversation.
problems() {
  for f in "$SKILLS"/*/SKILL.md; do
    [ -f "$f" ] || continue
    s=$(basename "$(dirname "$f")")
    fm=$(awk '/^---$/{n++; next} n==1' "$f")
    printf '%s\n' "$fm" | grep -qx 'background: false' || printf 'no background: false in %s\n' "$s"
    printf '%s\n' "$fm" | grep -qx 'context: fork' && printf 'context: fork in %s\n' "$s"
  done
}

failed=0
out=$(problems)
if [ -n "$out" ]; then printf 'not ok skill-inline: %s\n' "$out"; failed=1; else echo 'ok skill-inline'; fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
cp -R "$SKILLS" "$tmp/skills"

# selftest <case> <expected text>: problems must report the text.
selftest() {
  out=$(SKILLS="$tmp/skills" problems)
  if printf '%s\n' "$out" | grep -q "$2"; then printf 'ok %s\n' "$1"; else printf 'not ok %s: %s\n' "$1" "$out"; failed=1; fi
}
grep -vx 'background: false' "$SKILLS/define/SKILL.md" > "$tmp/skills/define/SKILL.md"
selftest background-removed 'no background: false in define'
awk '/^---$/{n++; if(n==2) print "context: fork"} {print}' "$SKILLS/close/SKILL.md" > "$tmp/skills/close/SKILL.md"
selftest fork-added 'context: fork in close'

exit $failed
