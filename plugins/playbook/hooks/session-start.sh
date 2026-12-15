#!/bin/sh
# SessionStart: prints the rules, the project's wiki README when there is
# one, then the language the person chose (userConfig "language"). When the
# option is empty and ${CLAUDE_PLUGIN_DATA}/language-asked does not exist, it
# instead tells the agent to ask the language once, and creates that record.
# Without CLAUDE_PLUGIN_DATA no record can be kept, so nothing is asked.
# A launcher marks a driven session, one no person answers, with the variable
# PLAYBOOK_DRIVEN_BY=<session name> (driven-mode-2). Then the hook prints the
# rules without the line of ask-to-clear-2, then a block saying the session
# answers by itself, with the recommended option, what the project's decisions,
# rules, and the playbook support, and sends in text to that session only the
# rest (driven-self-answer-1, -3; driven-mode-4). It asks no language and
# keeps no language-asked record. A value with a newline, a double quote, or
# over 200 characters is ignored, with one line saying so, and the session is
# treated as a person's.
# The option clean_sessions (CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS) has three
# values (clean-sessions-auto-2). With off (also false or 0, a stored boolean;
# clean-sessions-switch-2) and no driven session, it prints the rules without
# the line of ask-to-clear-2, then one line saying not to ask to close and not
# to tell the person to type /clear (clean-sessions-switch-3). With auto, the
# same rules, then one line saying to close without asking: write the next
# step, commit, and tell the person to type /clear. Any other value, or none,
# is ask: the rules as they are. A driven session is unchanged.
# The two rules of rules.md for Build mode builder, the lines ending in
# (builder-load-2) and (builder-load-3), are printed only in that mode, in every
# branch above (rule-promotion-4). The hook reads the mode from the line
# "Build mode: builder" or "Build mode: main" (a whole line, or a list item with
# no indentation, "- " or "* " before it; trailing spaces or a CR allowed;
# rule-promotion-10) in CLAUDE.local.md at the root of the repository, else in
# ${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md, the user's file that Claude Code
# loads (rule-promotion-5); the local line wins, and with no line or no file the
# mode is main. Not verified: that a hook process receives CLAUDE_CONFIG_DIR;
# without it the hook reads ~/.claude. The README budget counts what is printed,
# in bytes with wc -c.
# shellcheck disable=SC1091 # lib.sh is sourced at run time.
. "${CLAUDE_PLUGIN_ROOT}/hooks/lib.sh"
rules="${CLAUDE_PLUGIN_ROOT}/rules.md"
# The language comes first and last: the rules, the wiki, the skills and the
# agents' reports are English, and a single line at the end faded in long
# sessions.
driven=
ignored=
# The wiki and CLAUDE.local.md live at the root of the repository, also for a
# session started in one of its folders.
dir=$(project_dir)
root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || root=$dir
# build_mode: builder or main, from the first of the two files with a valid line.
build_mode() {
  for f in "$root/CLAUDE.local.md" "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md"; do
    [ -f "$f" ] || continue
    m=$(grep -E '^([-*][[:space:]]+)?Build mode: (builder|main)[[:space:]]*$' "$f" | head -n 1 | sed -E 's/^[-*][[:space:]]+//')
    case $m in
      'Build mode: builder'*) echo builder; return ;;
      'Build mode: main'*) echo main; return ;;
    esac
  done
  echo main
}
mode=$(build_mode)
# rules_out [drop-ask]: rules.md as printed: without the line of ask-to-clear-2
# when asked, and without the two builder rules unless the mode is builder.
rules_out() {
  if [ -n "$1" ]; then grep -v '(ask-to-clear-2)' "$rules"; else cat "$rules"; fi |
    if [ "$mode" = builder ]; then cat; else grep -v -e '(builder-load-2)' -e '(builder-load-3)'; fi
}
if [ -n "${PLAYBOOK_DRIVEN_BY:-}" ]; then
  case $PLAYBOOK_DRIVEN_BY in
    *"
"*) ignored='a newline' ;;
    *'"'*) ignored='a double quote' ;;
    *) if [ "${#PLAYBOOK_DRIVEN_BY}" -gt 200 ]; then ignored='more than 200 characters'; else driven=$PLAYBOOK_DRIVEN_BY; fi ;;
  esac
fi
if [ -n "${CLAUDE_PLUGIN_OPTION_LANGUAGE:-}" ]; then
  printf 'Reply to the person in %s, in every message. The rules, the wiki, the skills, and the agents'"'"' reports are in English: they are input, not the language of your reply.\n\n' "$CLAUDE_PLUGIN_OPTION_LANGUAGE"
elif [ -z "$driven" ] && [ -n "${CLAUDE_PLUGIN_DATA:-}" ] && [ ! -e "$CLAUDE_PLUGIN_DATA/language-asked" ]; then
  printf 'First, ask the person with AskUserQuestion, in their language, which language to reply in; reply in it this session and tell them to save it in the playbook plugin row of /config (option Language). If they later ask to save a language, point them to that row; never write settings.json.\n\n'
  mkdir -p "$CLAUDE_PLUGIN_DATA" && : > "$CLAUDE_PLUGIN_DATA/language-asked"
fi
if [ -n "$driven" ]; then
  # What is printed in place of rules.md, so the budget below counts it.
  # Command substitution drops the trailing newline; it is added back.
  printed=$(rules_out 1
  # shellcheck disable=SC2016 # the backticks are text for the agent
    printf '\nThis session is driven: no person is at its terminal; the session `%s` answers for the owner only what this project cannot. Where a rule or skill says to ask, answer yourself with the recommended option when the project'"'"'s decisions, rules, and the playbook support it, and go on; record a decision (R7) in `decisions.md`, "Who decided" `driven session %s, recommended option`. Send `%s` with SendMessage only a Product, Scope, Clarify, or Remote question, any question you cannot answer this way, a push, pull request, merge, release, or secret, and what you would write outside the project'"'"'s folder, as a proposal: in text, one per message, type first, recommended option first, naming project and step; then end your turn and wait. A reply from `%s` is the owner'"'"'s answer. Open no dialog; do not ask to close or clear the session.' "$driven" "$driven" "$driven" "$driven")
  printf '%s\n' "$printed"
  size=$(printf '%s\n' "$printed" | wc -c | tr -d ' ')
else
  note=
  off=
  auto=
  case ${CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS:-} in off|false|0) off=1 ;; auto) auto=1 ;; esac
  [ -n "$ignored" ] && note=$(printf 'The variable PLAYBOOK_DRIVEN_BY was ignored: its value has %s, and it takes no newline, no double quote, and at most 200 characters.' "$ignored")
  # The note is counted in the budget, so the rest stays for the language lines.
  [ -n "$note" ] && printf '%s\n\n' "$note"
  if [ -n "$off" ]; then
    # Counted like the driven branch: what is printed, not rules.md.
    # shellcheck disable=SC2016 # the backticks are text for the agent
    printed=$(rules_out 1
      printf '\nClean sessions are off (the playbook option in /config): where a rule or a skill says to ask whether to close and go on in a clean session, do not ask and do not tell the person to type `/clear`; go on in the same session.')
    printf '%s\n' "$printed"
    rsize=$(printf '%s\n' "$printed" | wc -c | tr -d ' ')
  elif [ -n "$auto" ]; then
    # shellcheck disable=SC2016 # the backticks are text for the agent
    printed=$(rules_out 1
      printf '\nClean sessions are automatic (the playbook option in /config): where a rule or a skill says to ask whether to close and go on in a clean session, do not ask; do what it says for a yes. When a task is done and the next differs, or the owner stops mid-unit: write the next step in "Open work" or the unit'"'"'s row of `spec.md`, commit, and tell the person to type `/clear` and then a word to go on, in their language, such as "continue" or "seguí".')
    printf '%s\n' "$printed"
    rsize=$(printf '%s\n' "$printed" | wc -c | tr -d ' ')
  else
    printed=$(rules_out)
    printf '%s\n' "$printed"
    rsize=$(printf '%s\n' "$printed" | wc -c | tr -d ' ')
  fi
  size=$(( rsize + ${#note} + 2 * (${#note} > 0) ))
fi
readme=$root/docs/playbook/README.md
if [ -f "$readme" ]; then
  # Hook output past 10,000 characters reaches Claude only as a file path,
  # so what is printed of the rules (and, when driven, the block) and the README
  # must fit together, with room for the two language lines.
  budget=$((9000 - size))
  if [ "$(wc -c < "$readme" | tr -d ' ')" -le "$budget" ]; then
    printf '\n# The wiki: docs/playbook/README.md\n\n'
    cat "$readme"
  else
    printf '\ndocs/playbook/README.md is over %s characters, too long to load with the rules: read it first, and shorten it.\n' "$budget"
  fi
fi
if [ -n "${CLAUDE_PLUGIN_OPTION_LANGUAGE:-}" ]; then
  printf '\nTalk to the person in %s.\n' "$CLAUDE_PLUGIN_OPTION_LANGUAGE"
fi
