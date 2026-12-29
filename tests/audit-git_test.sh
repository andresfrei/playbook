#!/bin/sh
# Tests that the skill audit keeps its git part: the definitions `Base branch:`
# and `Production:` by the words the hook ask reads, the script that lists the
# merged branches, and a driven session sending both questions, the one of the
# two lines and the one that deletes (git-flow-4, git-flow-5).
# Run from the repository root. SKILL and HOOK override the inputs.
SKILL=${SKILL:-plugins/playbook/skills/audit/SKILL.md}
HOOK=${HOOK:-plugins/playbook/hooks/ask.sh}

# problems: prints one line per check that fails.
problems() {
  defs=$(awk '/[*][*]Definitions[.][*][*]/{on=1} /^The main session/{on=0} on' "$SKILL" 2>/dev/null)
  for w in 'Base branch:' 'Production:'; do
    grep -qF "/^$w/" "$HOOK" || echo "the hook does not read $w"
    printf '%s\n' "$defs" | grep -q "^ *- .*\`$w" || echo "the definitions of the wiki part lack $w"
  done
  # shellcheck disable=SC2016 # the variable is text of the skill
  grep -qF 'sh "${CLAUDE_PLUGIN_ROOT}/scripts/merged-branches.sh"' "$SKILL" || echo 'the script merged-branches.sh is not run'
  # shellcheck disable=SC2016 # the backticks are literal text of the skill
  grep '^- For a missing `Base branch:` or `Production:`' "$SKILL" | grep -q 'a driven session sends the question' ||
    echo 'a driven session does not send the question of the two lines'
  grep '^- For the merged branches' "$SKILL" | grep -q 'A driven session sends this question' ||
    echo 'a driven session does not send the question of the branches'
}

failed=0
out=$(problems)
if [ -n "$out" ]; then printf 'not ok audit-git: %s\n' "$out"; failed=1; else echo 'ok audit-git'; fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

# selftest <case> <expected text>: problems must report the text.
selftest() {
  out=$(SKILL="$tmp/skill.md" problems)
  if printf '%s\n' "$out" | grep -q "$2"; then printf 'ok %s\n' "$1"; else printf 'not ok %s: %s\n' "$1" "$out"; failed=1; fi
}
grep -v '^ *- the base branch:' "$SKILL" > "$tmp/skill.md"
selftest base-removed 'lack Base branch:'
grep -v '^ *- what reaches production:' "$SKILL" > "$tmp/skill.md"
selftest production-removed 'lack Production:'
sed 's|scripts/merged-branches.sh|scripts/other.sh|' "$SKILL" > "$tmp/skill.md"
selftest script-removed 'is not run'
sed 's/a driven session sends the question/the session asks/' "$SKILL" > "$tmp/skill.md"
selftest driven-lines-removed 'question of the two lines'
sed 's/A driven session sends this question[^.]*\.//' "$SKILL" > "$tmp/skill.md"
selftest driven-branches-removed 'question of the branches'

exit $failed
