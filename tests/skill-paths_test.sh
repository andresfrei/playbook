#!/bin/sh
# Tests that no Markdown file of a skill, other than its SKILL.md, uses a
# ${CLAUDE_...} variable: Claude Code substitutes them only in SKILL.md, and a
# file opened with Read shows them as they are (prompt-audit-1).
# Run from the repository root. SKILLS overrides the checked folder.
SKILLS=${SKILLS:-plugins/playbook/skills}

# problems: prints each line that uses such a variable, with its file.
problems() {
  # shellcheck disable=SC2016 # the variable is text to find
  find "$SKILLS" -type f -name '*.md' ! -name SKILL.md -exec grep -Hn '\${CLAUDE_' {} +
}

failed=0
out=$(problems)
if [ -n "$out" ]; then printf 'not ok skill-paths: %s\n' "$out"; failed=1; else echo 'ok skill-paths'; fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/skills/probe"
# shellcheck disable=SC2016 # the variable is text for the fixture
printf 'Run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/x.sh"`.\n' > "$tmp/skills/probe/other.md"
out=$(SKILLS="$tmp/skills" problems)
case $out in *other.md:1:*) echo 'ok variable-found' ;; *) printf 'not ok variable-found: %s\n' "$out"; failed=1 ;; esac

exit $failed
