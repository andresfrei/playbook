#!/bin/sh
# Tests that close/SKILL.md and rules.md name the two lines of technology.md by
# the words ask.sh reads (read_lines), that close no longer stops before the
# push, and that its unit step delivers before it decides whether to close
# (git-flow-1, git-flow-2).
# Run from the repository root. SKILL, DELIVERY, RULES, and HOOK override the
# checked files.
SKILL=${SKILL:-plugins/playbook/skills/close/SKILL.md}
DELIVERY=${DELIVERY:-plugins/playbook/skills/close/delivery.md}
RULES=${RULES:-plugins/playbook/rules.md}
HOOK=${HOOK:-plugins/playbook/hooks/ask.sh}

# words: the line starts that read_lines of the hook matches, one per line.
words() { sed -n '/^read_lines()/,/^}/p' "$HOOK" | sed -n 's|^ */^\([^/]*:\)/.*|\1|p'; }

# problems <skill> <rules>: prints one line for each thing missing.
problems() {
  for f in "$1" "$2"; do
    words | while IFS= read -r word; do
      grep -qF "\`$word\`" "$f" || printf 'no %s in %s\n' "$word" "$f"
    done
  done
  grep -qF 'do not push or open the pull request' "$1" && printf 'still stops before the push in %s\n' "$1"
  awk '/^[0-9]+\. .*ask-to-clear-1/ {
      deliver = index($0, "deliver as the section \"Delivery\"")
      decide = index($0, "decide whether to close")
      if (deliver && decide && deliver < decide) found = 1
    }
    END { exit !found }' "$1" || printf 'no delivery before the clean-session decision in %s\n' "$1"
}

failed=0
if [ "$(words | wc -l | tr -d ' ')" -eq 2 ]; then echo 'ok hook-words'; else printf 'not ok hook-words: %s\n' "$(words)"; failed=1; fi
out=$(problems "$SKILL" "$RULES")
if [ -n "$out" ]; then printf 'not ok close-delivery: %s\n' "$out"; failed=1; else echo 'ok close-delivery'; fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

# removed <name> <expected problem> <skill> <rules>: a broken copy must fail.
removed() {
  out=$(problems "$3" "$4")
  if printf '%s\n' "$out" | grep -qF "$2"; then echo "ok $1"; else printf 'not ok %s: %s\n' "$1" "$out"; failed=1; fi
}
sed 's/Base branch:/X/g' "$SKILL" > "$tmp/skill-base.md"
removed skill-base-removed 'no Base branch: in' "$tmp/skill-base.md" "$RULES"
sed 's/Production:/X/g' "$RULES" > "$tmp/rules-production.md"
removed rules-production-removed 'no Production: in' "$SKILL" "$tmp/rules-production.md"
{ cat "$SKILL"; echo 'do not push or open the pull request'; } > "$tmp/skill-stops.md"
removed stops-before-push 'still stops before the push' "$tmp/skill-stops.md" "$RULES"
sed 's/deliver as the section "Delivery"/X/g' "$SKILL" > "$tmp/skill-order.md"
removed delivery-removed 'no delivery before' "$tmp/skill-order.md" "$RULES"

# told <delivery>: the merge of step 4 and the items of step 7 carry the summary
# in the call's description, which the permission prompt shows (git-flow-16).
told() {
  awk '/^4\. / { four = index($0, "`description` \"Goes to production:") }
    /^7\. / { seven = index($0, "`description` \"Goes to production:") }
    END { exit !(four && seven) }' "$1"
}
if told "$DELIVERY"; then echo 'ok production-summary'; else echo 'not ok production-summary'; failed=1; fi
sed '/^4\. /s/"Goes to production:/X/' "$DELIVERY" > "$tmp/delivery.md"
if told "$tmp/delivery.md"; then echo 'not ok production-summary-removed'; failed=1; else echo 'ok production-summary-removed'; fi

# without_gh <delivery>: a section says what to do with no gh, and leaves the
# pull request and the merge to the owner (audit-2026-12-29-5).
without_gh() {
  # shellcheck disable=SC2016 # the backticks are text of the file
  sed -n '/^## Without `gh`/,/^## Steps/p' "$1" | grep -F 'not signed in' | grep -qF 'the pull request and the merge are the owner'
}
if without_gh "$DELIVERY"; then echo 'ok without-gh'; else echo 'not ok without-gh'; failed=1; fi
sed 's/not signed in/X/' "$DELIVERY" > "$tmp/no-gh.md"
if without_gh "$tmp/no-gh.md"; then echo 'not ok without-gh-removed'; failed=1; else echo 'ok without-gh-removed'; fi

# prompted <skill>: a skill that can reach production outside delivery.md puts
# the summary in the call's description and opens no dialog before it
# (git-flow-17).
# shellcheck disable=SC2016 # the backticks are text of the skill
prompted() { grep -F '"Goes to production:' "$1" | grep -F '`description`' | grep -qF 'no dialog'; }
for s in request audit; do
  f=plugins/playbook/skills/$s/SKILL.md
  if prompted "$f"; then echo "ok production-prompt: $s"; else echo "not ok production-prompt: $s"; failed=1; fi
  sed 's/"Goes to production:/X/' "$f" > "$tmp/$s.md"
  if prompted "$tmp/$s.md"; then echo "not ok production-prompt-removed: $s"; failed=1; else echo "ok production-prompt-removed: $s"; fi
done

exit $failed
