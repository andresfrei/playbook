#!/bin/sh
# Tests that the agent reviewer keeps the security list of four points, which it
# applies to a diff and to a spec, and the seventh point of a spec
# (code-security-3).
# Run from the repository root. AGENT overrides the input.
AGENT=${AGENT:-plugins/playbook/agents/reviewer.md}

# The phrase that marks each piece in the agent.
SECRETS='Secrets or keys in the code or the logs'
INJECTION='used without validation (injection)'
AUTHORIZATION='reached without permission (authorization)'
EXPOSED='Personal or internal data exposed'
SEVENTH='with no requirement or check of the spec covering it'
COUNT='in these seven points'

# problems: prints one line per check that fails.
problems() {
  for phrase in "$SECRETS" "$INJECTION" "$AUTHORIZATION" "$EXPOSED" "$SEVENTH" "$COUNT"; do
    grep -qF "$phrase" "$AGENT" 2>/dev/null || printf 'the agent lacks "%s"\n' "$phrase"
  done
}

failed=0
out=$(problems)
if [ -n "$out" ]; then printf 'not ok reviewer-security: %s\n' "$out"; failed=1; else echo 'ok reviewer-security'; fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

# selftest <case> <phrase>: on a copy without the lines that hold the phrase,
# problems must report it.
selftest() {
  grep -vF "$2" "$AGENT" > "$tmp/agent.md"
  out=$(AGENT="$tmp/agent.md" problems)
  if printf '%s\n' "$out" | grep -qF "lacks \"$2\""; then printf 'ok %s\n' "$1"; else printf 'not ok %s: %s\n' "$1" "$out"; failed=1; fi
}
selftest secrets-removed "$SECRETS"
selftest injection-removed "$INJECTION"
selftest authorization-removed "$AUTHORIZATION"
selftest exposed-removed "$EXPOSED"
selftest seventh-point-removed "$SEVENTH"
selftest seven-count-removed "$COUNT"

exit $failed
