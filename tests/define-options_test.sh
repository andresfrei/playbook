#!/bin/sh
# Tests that the step of define/SKILL.md that asks whether to close and continue
# in a clean session (the line holding ask-to-clear-1) also holds the option
# shellcheck disable=SC2016 # the dollar sign is literal text, not an expansion
# `${user_config.clean_sessions}`, so the skill reads the option itself
# (options-in-skills-1). Run from the repository root. SKILL overrides the file.
SKILL=${SKILL:-plugins/playbook/skills/define/SKILL.md}

# problems: prints one line when the step lacks the option or is missing.
problems() {
  line=$(grep -F 'ask-to-clear-1' "$SKILL" | grep -E '^[0-9]+\.' | head -n 1)
  if [ -z "$line" ]; then echo 'no numbered step holds ask-to-clear-1'; return; fi
  printf '%s\n' "$line" | grep -qF '${user_config.clean_sessions}' ||
    echo 'the step holding ask-to-clear-1 lacks ${user_config.clean_sessions}'
}

failed=0
out=$(problems)
if [ -n "$out" ]; then printf 'not ok define-options: %s\n' "$out"; failed=1; else echo 'ok define-options'; fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
sed 's/\${user_config\.clean_sessions}/X/g' "$SKILL" > "$tmp/SKILL.md"
out=$(SKILL="$tmp/SKILL.md" problems)
if printf '%s\n' "$out" | grep -q 'lacks'; then echo 'ok option-removed'; else printf 'not ok option-removed: %s\n' "$out"; failed=1; fi

exit $failed
