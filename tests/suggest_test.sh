#!/bin/sh
# Tests that plugin.json names the plugin's repository, that every input and
# textarea label of the issue templates is a heading of the skill suggest,
# written there in backticks as "### <label>", that no template or link
# carries labels=, and that the skill passes no label flag and no title typed
# into the command (user-suggestions-4, -6, -7, -9).
# Run from the repository root. PLUGIN, TEMPLATES, and SKILL override the inputs.
PLUGIN=${PLUGIN:-plugins/playbook/.claude-plugin/plugin.json}
TEMPLATES=${TEMPLATES:-.github/ISSUE_TEMPLATE}
SKILL=${SKILL:-plugins/playbook/skills/suggest/SKILL.md}

# problems: prints one line per check that fails.
problems() {
  grep -Eq '"repository": *"https://github.com/' "$PLUGIN" 2>/dev/null || echo 'plugin.json has no repository starting https://github.com/'
  for t in bug idea; do
    f="$TEMPLATES/$t.yml"
    [ -f "$f" ] || { printf 'no template %s\n' "$t"; continue; }
    awk '/- type:/{t=$3} /^ +label:/ && (t=="textarea" || t=="input"){sub(/^ +label: */,""); print}' "$f" |
      while IFS= read -r l; do
        grep -qF "\`### $l\`" "$SKILL" 2>/dev/null || printf 'skill has no heading "### %s" of %s.yml\n' "$l" "$t"
      done
    grep -q 'labels=' "$f" && printf 'labels= in %s.yml\n' "$t"
  done
  grep -q 'labels=' "$SKILL" 2>/dev/null && echo 'labels= in the skill'
  grep -q -e '--label' "$SKILL" 2>/dev/null && echo 'a label flag in the skill'
  grep -q -e "--title [\"']<" "$SKILL" 2>/dev/null && echo 'the title typed into the command in the skill'
}

failed=0
out=$(problems)
if [ -n "$out" ]; then printf 'not ok suggest: %s\n' "$out"; failed=1; else echo 'ok suggest'; fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/t"
cp "$TEMPLATES"/*.yml "$tmp/t/"
cp "$PLUGIN" "$tmp/plugin.json"
cp "$SKILL" "$tmp/SKILL.md"

# selftest <case> <expected text>: problems must report the text.
selftest() {
  out=$(PLUGIN="$tmp/plugin.json" TEMPLATES="$tmp/t" SKILL="$tmp/SKILL.md" problems)
  if printf '%s\n' "$out" | grep -q "$2"; then printf 'ok %s\n' "$1"; else printf 'not ok %s: %s\n' "$1" "$out"; failed=1; fi
}
grep -v '"repository"' "$PLUGIN" > "$tmp/plugin.json"
selftest repository-removed 'no repository'
cp "$PLUGIN" "$tmp/plugin.json"
grep -vF '### Why it is a problem' "$SKILL" > "$tmp/SKILL.md"
selftest heading-removed 'no heading "### Why it is a problem"'
cp "$SKILL" "$tmp/SKILL.md"
echo 'https://github.com/o/r/issues/new?labels=bug' >> "$tmp/t/bug.yml"
selftest labels-in-template 'labels= in bug.yml'
cp "$TEMPLATES/bug.yml" "$tmp/t/bug.yml"
echo 'issues/new?labels=bug' >> "$tmp/SKILL.md"
selftest labels-in-skill 'labels= in the skill'
cp "$SKILL" "$tmp/SKILL.md"
echo 'gh issue create --label bug' >> "$tmp/SKILL.md"
selftest label-flag-in-skill 'a label flag in the skill'
cp "$SKILL" "$tmp/SKILL.md"
echo 'gh issue create --title "<title>"' >> "$tmp/SKILL.md"
selftest title-typed 'the title typed into the command in the skill'

exit $failed
