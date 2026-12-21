#!/bin/sh
# Tests that the skill audit keeps its security part: the argument `security`,
# the part itself, its place in the parts the steps launch (code-security-6),
# and the definition `Security audit:` in the wiki part (code-security-4).
# Run from the repository root. SKILL overrides the input.
SKILL=${SKILL:-plugins/playbook/skills/audit/SKILL.md}

# section <start> <end>: the lines of the skill from a line matching start up to
# the next one matching end.
section() {
  awk -v s="$1" -v e="$2" '$0 ~ s {on=1; print; next} on && $0 ~ e {exit} on' "$SKILL" 2>/dev/null
}

# problems: prints one line per check that fails.
problems() {
  awk '/^---$/{n++; next} n==1' "$SKILL" 2>/dev/null | grep -q '^argument-hint: .*[[|]security[]|]' || echo 'the argument-hint does not name security'
  grep -qx '## Security part' "$SKILL" 2>/dev/null || echo 'the part "## Security part" is missing'
  section '^## Steps$' '^## ' | grep -qF '(wiki, setup, tools, security)' || echo 'the steps do not list security among the parts'
  # shellcheck disable=SC2016 # the backticks are literal text of the skill
  section '[*][*]Definitions[.][*][*]' '^The main session' | grep -q '^ *- .*`Security audit:`' || echo 'the definitions of the wiki part lack Security audit:'
}

failed=0
out=$(problems)
if [ -n "$out" ]; then printf 'not ok audit-security: %s\n' "$out"; failed=1; else echo 'ok audit-security'; fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

# selftest <case> <expected text>: problems must report the text.
selftest() {
  out=$(SKILL="$tmp/skill.md" problems)
  if printf '%s\n' "$out" | grep -q "$2"; then printf 'ok %s\n' "$1"; else printf 'not ok %s: %s\n' "$1" "$out"; failed=1; fi
}
sed '/^argument-hint:/s/|security//' "$SKILL" > "$tmp/skill.md"
selftest argument-removed 'argument-hint does not name security'
grep -vx '## Security part' "$SKILL" > "$tmp/skill.md"
selftest part-removed '"## Security part" is missing'
sed 's/(wiki, setup, tools, security)/(wiki, setup, tools)/' "$SKILL" > "$tmp/skill.md"
selftest part-not-launched 'steps do not list security'
grep -v '^ *- the security audit:' "$SKILL" > "$tmp/skill.md"
selftest definition-removed 'lack Security audit:'

exit $failed
