#!/bin/sh
# shellcheck disable=SC2016 # the backticks are literal text, not a substitution
# Tests that release/SKILL.md names the two lines of technology.md by the words
# hooks/ask.sh reads in read_lines, and says that the hook asks for the tag's
# push and for gh release create (git-flow-5). Run from the repository root.
# SKILL and HOOK override the files.
SKILL=${SKILL:-plugins/playbook/skills/release/SKILL.md}
HOOK=${HOOK:-plugins/playbook/hooks/ask.sh}

# words: the lines read_lines matches, one a line, such as "Base branch:".
words() { sed -n '/^read_lines()/,/^}/p' "$HOOK" | sed -n 's|^ */^\([A-Za-z ]*:\)/.*|\1|p'; }

# problems: prints one line per thing the skill lacks.
problems() {
  w=$(words)
  [ "$(printf '%s\n' "$w" | grep -c ':')" -eq 2 ] || { echo 'read_lines does not match two lines'; return; }
  printf '%s\n' "$w" | while IFS= read -r l; do
    grep -qF "\`$l\`" "$SKILL" || printf 'the skill lacks %s\n' "$l"
  done
  grep -F 'git push origin v<version>' "$SKILL" | grep -F 'gh release create v<version>' |
    grep -qF 'the hook always asks for them' ||
    echo 'the skill does not say the hook asks for the tag push and gh release create'
}

failed=0
out=$(problems)
if [ -n "$out" ]; then printf 'not ok release-delivery: %s\n' "$out"; failed=1; else echo 'ok release-delivery'; fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

# selftest <case> <sed script> <expected text>: a copy of the skill changed by
# the script must be reported with the text.
selftest() {
  sed "$2" "$SKILL" > "$tmp/SKILL.md"
  out=$(SKILL="$tmp/SKILL.md" problems)
  if printf '%s\n' "$out" | grep -q "$3"; then printf 'ok %s\n' "$1"; else printf 'not ok %s: %s\n' "$1" "$out"; failed=1; fi
}
selftest base-removed 's/Base branch:/X/g' 'lacks Base branch:'
selftest production-removed 's/Production:/X/g' 'lacks Production:'
selftest asked-removed 's/the hook always asks for them/X/g' 'does not say the hook asks'

exit $failed
