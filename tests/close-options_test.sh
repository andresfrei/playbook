#!/bin/sh
# Tests that the step of close/SKILL.md that asks whether to close (the numbered
# line holding ask-to-clear-1) reads the option itself, with
# ${user_config.clean_sessions} (options-in-skills-1).
# Run from the repository root. FILE overrides the checked file.
FILE=${FILE:-plugins/playbook/skills/close/SKILL.md}

# problems: prints a line when the step is missing or lacks the reference.
problems() {
  line=$(grep -E '^[0-9]+\. .*ask-to-clear-1' "$1")
  if [ -z "$line" ]; then printf 'no step with ask-to-clear-1 in %s\n' "$1"; return; fi
  # shellcheck disable=SC2016 # the text is literal
  printf '%s\n' "$line" | grep -qF '${user_config.clean_sessions}' || printf 'no clean_sessions reference in the step of %s\n' "$1"
}

failed=0
out=$(problems "$FILE")
if [ -n "$out" ]; then printf 'not ok close-options: %s\n' "$out"; failed=1; else echo 'ok close-options'; fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
# shellcheck disable=SC2016 # the text is literal
sed 's/\${user_config\.clean_sessions}/X/g' "$FILE" > "$tmp/SKILL.md"
out=$(problems "$tmp/SKILL.md")
if printf '%s\n' "$out" | grep -q 'no clean_sessions reference'; then echo 'ok reference-removed'; else printf 'not ok reference-removed: %s\n' "$out"; failed=1; fi

exit $failed
