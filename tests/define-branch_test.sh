#!/bin/sh
# Tests that define/SKILL.md names the lines Base branch: and Production: by the
# words the hook ask reads (git-flow-5), and that step 3, which asks for them,
# says a driven session sends the question. Run from the repository root.
# shellcheck disable=SC2016 # the backticks are literal text, not a command
# SKILL and HOOK override the files.
SKILL=${SKILL:-plugins/playbook/skills/define/SKILL.md}
HOOK=${HOOK:-plugins/playbook/hooks/ask.sh}

# problems: prints one line for each thing the skill or the hook lacks.
problems() {
  step=$(sed -n '/^3\. /,/^4\. /p' "$SKILL")
  for w in 'Base branch: <branch>' 'Production: none' 'branch `<name>`' 'command `<words>`' \
    'A driven session does not answer this question by itself'; do
    printf '%s\n' "$step" | grep -qF -- "$w" || echo "step 3 lacks: $w"
  done
  for w in '/^Base branch:/' '/^Production:/' '(branch|command) `'; do
    grep -qF -- "$w" "$HOOK" || echo "the hook no longer reads: $w"
  done
}

failed=0
out=$(problems)
if [ -n "$out" ]; then printf 'not ok define-branch: %s\n' "$out"; failed=1; else echo 'ok define-branch'; fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
sed -e 's/Base branch:/Base:/g' -e 's/Production:/Prod:/g' -e 's/driven session/X/g' "$SKILL" > "$tmp/SKILL.md"
out=$(SKILL="$tmp/SKILL.md" problems)
for w in 'Base branch:' 'Production:' 'A driven session'; do
  if printf '%s\n' "$out" | grep -qF "step 3 lacks: $w"; then echo "ok removed: $w"; else printf 'not ok removed: %s\n' "$w"; failed=1; fi
done

exit $failed
