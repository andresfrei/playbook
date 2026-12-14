#!/bin/sh
# shellcheck disable=SC2016  # the sh -c bodies expand in the child shell
# Tests of plugins/playbook/scripts/dialog-table.sh. Run from the repository root.
script=$PWD/plugins/playbook/scripts/dialog-table.sh
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0

ok() { printf 'ok   %s\n' "$1"; }
bad() { printf 'FAIL %s\n' "$1"; failed=1; }
# when NAME CMD...: ok when the command succeeds.
when() { n=$1; shift; if "$@"; then ok "$n"; else bad "$n"; fi; }
# has NAME TEXT: ok when the output holds the line TEXT exactly.
has() { if printf '%s\n' "$out" | grep -qxF -- "$2"; then ok "$1"; else bad "$1"; fi; }
hasnt() { if printf '%s\n' "$out" | grep -qF -- "$2"; then bad "$1"; else ok "$1"; fi; }
# q QUESTION HEADER OPT1 OPT2 [MULTI]: a question object.
q() {
  printf '{"question":"%s","header":"%s","options":[{"label":"%s","description":"d"},{"label":"%s","description":"d"}],"multiSelect":%s}' "$1" "$2" "$3" "$4" "${5:-false}"
}
# line TIME ORIGIN CWD ID QUESTIONS ANSWERS: ORIGIN may be empty (the hook).
line() {
  o=
  [ -n "$2" ] && o="\"origin\":\"$2\","
  printf '{"time":"%s",%s"input":{"session_id":"s","cwd":"%s","tool_name":"AskUserQuestion","tool_use_id":"%s","tool_response":{"questions":[%s],"answers":{%s}}}}\n' "$1" "$o" "$3" "$4" "$5" "$6"
}

data=$tmp/data
mkdir -p "$data"
f=$data/dialogs.jsonl
{
  # /p/b: hook lines. Session took first; Session departed with own words.
  line 2026-11-01T01:00:00Z "" /p/b t1 "$(q 'Go on?' Session Yes No)" '"Go on?":"Yes"'
  line 2026-11-01T02:00:00Z "" /p/b t2 "$(q 'Clear now?' Session Yes No)" '"Clear now?":"Do it later"'
  # Multi-question dialog: Scope departs to the second option, Product takes first.
  line 2026-11-01T03:00:00Z "" /p/b/sub t3 "$(q 'Which scope?' Scope Small Big),$(q 'What for?' Product Users Team)" '"Which scope?":"Big","What for?":"Users"'
  # Untyped headers.
  line 2026-11-01T04:00:00Z "" /p/b t4 "$(q 'Version?' Siguiente 0.1 0.2)" '"Version?":"0.2"'
  line 2026-11-01T05:00:00Z "" /p/b t5 "$(q 'Other?' Seguir A B)" '"Other?":"A"'
  # Import lines in the sibling-prefix project /p/bc and in /p/b.
  line 2026-10-31T01:00:00Z import /p/bc t6 "$(q 'Go on?' Session Yes No)" '"Go on?":"No"'
  line 2026-10-31T02:00:00Z import /p/bc t7 "$(q 'Pick' Delivery Merge Wait)" '"Pick":"Merge"'
  line 2026-10-30T01:00:00Z import /p/b t8 "$(q 'Pick many' Setup X Y true)" '"Pick many":"X, Y"'
  printf 'not json {\n'
  printf '{"time":"2026-11-01T06:00:00Z","input":{"cwd":"/p/b","tool_use_id":"t9","tool_response":{"other":1}}}\n'
  printf '{"time":"2026-11-01T07:00:00Z","input":"x"}\n'
} > "$f"
CLAUDE_PLUGIN_DATA=$data
export CLAUDE_PLUGIN_DATA

out=$(sh "$script" /p/b 2>"$tmp/err"); rc=$?
when "exits 0" [ "$rc" -eq 0 ]
when "no stderr" [ ! -s "$tmp/err" ]

# Counts, whole file: Session 3 (2 first of... Yes, own, No) -> 1/3 = 33%, 2 projects.
has "Session row" "| Session | 3 | 33% | 2 |"
has "Delivery row" "| Delivery | 1 | 100% | 1 |"
has "Setup row" "| Setup | 1 | 0% | 1 |"
has "Scope row" "| Scope | 1 | 0% | 1 |"
has "Product row" "| Product | 1 | 100% | 1 |"
has "untyped row" "| untyped | 2 | 50% | 1 |"
hasnt "no row for an empty type" "| Accept |"
hasnt "invalid and shapeless lines add no row" "| Load |"

# Own words in /p/b only: "Do it later". The multiSelect X, Y is made of labels.
has "own-words count of the project" "Own-words answers in /p/b: 1"

# Departures of /p/b only (not /p/bc), in time order.
dep=$(printf '%s\n' "$out" | sed -n '/^Departures in/,/^Untyped questions/p')
when "departure with question" sh -c 'printf "%s\n" "$1" | grep -qF -- "[Session] Clear now?"' _ "$dep"
when "departure with options" sh -c 'printf "%s\n" "$1" | grep -qxF -- "  options: Yes (recommended) / No"' _ "$dep"
when "departure with answer" sh -c 'printf "%s\n" "$1" | grep -qxF -- "  answer: Do it later"' _ "$dep"
when "departure of the multi-question dialog" sh -c 'printf "%s\n" "$1" | grep -qF -- "[Scope] Which scope?"' _ "$dep"
when "departure of a multiSelect with labels" sh -c 'printf "%s\n" "$1" | grep -qF -- "[Setup] Pick many"' _ "$dep"
when "first-option answers are no departure" sh -c '! printf "%s\n" "$1" | grep -qF -- "[Product]"' _ "$dep"
when "other project is no departure" sh -c '! printf "%s\n" "$1" | grep -qF -- "[Session] Go on?"' _ "$dep"
when "departures in time order" sh -c 'a=$(printf "%s\n" "$1" | grep -n "Pick many" | cut -d: -f1); b=$(printf "%s\n" "$1" | grep -n "Clear now" | cut -d: -f1); [ "$a" -lt "$b" ]' _ "$dep"

# Untyped block: both untyped questions, every project, as JSON lines.
when "untyped block has the version question" sh -c 'printf "%s\n" "$1" | grep -qF -- "{\"id\":\"t4\",\"question\":\"Version?\",\"header\":\"Siguiente\",\"options\":[\"0.1\",\"0.2\"],\"answer\":\"0.2\"}"' _ "$out"
when "untyped block has the other question" sh -c 'printf "%s\n" "$1" | grep -qF -- "\"id\":\"t5\""' _ "$out"

# The sibling project, run on its own.
out2=$(sh "$script" /p/bc 2>/dev/null)
when "sibling lists its own departure" sh -c 'printf "%s\n" "$1" | grep -qF -- "[Session] Go on?"' _ "$out2"
when "sibling does not list /p/b departures" sh -c '! printf "%s\n" "$1" | grep -qF -- "Clear now?"' _ "$out2"
when "trailing slash on PROJECT_DIR" sh -c 'printf "%s\n" "$1" | grep -qxF -- "Own-words answers in /p/b: 1"' _ "$(sh "$script" /p/b/ 2>/dev/null | sed 's#/p/b/:#/p/b:#')"

# TYPES_FILE moves one question out of untyped.
types=$tmp/types.jsonl
{
  printf '{"id":"t4","question":"Version?","type":"Delivery"}\n'
  printf 'bad line\n'
  printf '{"id":"t5","question":"Other?","type":"Nonsense"}\n'
} > "$types"
out=$(sh "$script" /p/b "$types" 2>/dev/null)
has "typed question joins Delivery" "| Delivery | 2 | 50% | 2 |"
has "untyped drops to one" "| untyped | 1 | 100% | 1 |"
hasnt "typed question leaves the untyped block" '"id":"t4"'
when "a word outside the list is ignored" sh -c 'printf "%s\n" "$1" | grep -qF -- "\"id\":\"t5\""' _ "$out"
when "typed departure is listed with its type" sh -c 'printf "%s\n" "$1" | grep -qF -- "[Delivery] Version?"' _ "$out"

# No untyped question: no block.
g=$tmp/g/dialogs.jsonl
mkdir -p "$tmp/g"
line 2026-11-01T01:00:00Z "" /p/b a1 "$(q 'Go on?' Session Yes No)" '"Go on?":"Yes"' > "$g"
out=$(CLAUDE_PLUGIN_DATA=$tmp/g sh "$script" /p/b 2>/dev/null)
hasnt "no untyped block when none" "Untyped questions"

# A subfolder or worktree inside a project is that project; a sibling prefix is not.
h=$tmp/h/dialogs.jsonl
mkdir -p "$tmp/h"
{
  line 2026-11-01T01:00:00Z "" /u/app a1 "$(q 'Go on?' Session Yes No)" '"Go on?":"Yes"'
  line 2026-11-01T02:00:00Z "" /u/app/web a2 "$(q 'Go on?' Session Yes No)" '"Go on?":"Yes"'
  line 2026-11-01T03:00:00Z "" /u/app/.claude/worktrees/x a3 "$(q 'Go on?' Session Yes No)" '"Go on?":"Yes"'
  line 2026-11-01T04:00:00Z "" /u/apps a4 "$(q 'Go on?' Session Yes No)" '"Go on?":"Yes"'
} > "$h"
out=$(CLAUDE_PLUGIN_DATA=$tmp/h sh "$script" /u/app 2>/dev/null)
has "subfolders and worktrees count as one project" "| Session | 4 | 100% | 2 |"

# A container (a folder with no .git) absorbs nothing; a folder with .git (a directory
# or a file, as a worktree has) or one gone from the disk absorbs what is under it.
mkdir -p "$tmp/c/app/.git" "$tmp/c/app/web" "$tmp/c/lib" "$tmp/sp ace/proj"
printf 'gitdir: x\n' > "$tmp/c/lib/.git"
cdir=$tmp/cd
mkdir -p "$cdir"
cwds() { # cwds FILE CWD...: one Session line per cwd
  cf=$1; shift; cn=0; : > "$cf"
  for cw in "$@"; do
    cn=$((cn + 1))
    line 2026-11-01T01:00:00Z "" "$cw" "c$cn" "$(q 'Go on?' Session Yes No)" '"Go on?":"Yes"' >> "$cf"
  done
}
mkdir -p "$cdir/a" "$cdir/b" "$cdir/d" "$cdir/e"
cwds "$cdir/a/dialogs.jsonl" "$tmp/c" "$tmp/c/app" "$tmp/c/app/web" "$tmp/c/lib" "$tmp/c/gone" "$tmp/c/gone/x"
out=$(CLAUDE_PLUGIN_DATA=$cdir/a sh "$script" "$tmp/c" 2>/dev/null)
has "a container counts itself; projects absorb their subfolders" "| Session | 6 | 100% | 4 |"
cwds "$cdir/b/dialogs.jsonl" "$tmp/c/app" "$tmp/c/app/web" "$tmp/c/lib" "$tmp/c/gone" "$tmp/c/gone/x"
out=$(CLAUDE_PLUGIN_DATA=$cdir/b sh "$script" "$tmp/c" 2>/dev/null)
has "without the container the count is 3" "| Session | 5 | 100% | 3 |"
cwds "$cdir/d/dialogs.jsonl" "$tmp/c" "$tmp/c/app"
out=$(CLAUDE_PLUGIN_DATA=$cdir/d sh "$script" "$tmp/c" 2>/dev/null)
has "a container and one project under it are 2" "| Session | 2 | 100% | 2 |"
cwds "$cdir/e/dialogs.jsonl" "$tmp/sp ace" "$tmp/sp ace/proj"
out=$(CLAUDE_PLUGIN_DATA=$cdir/e sh "$script" "$tmp" 2>/dev/null)
has "a container with a space in its name absorbs nothing" "| Session | 2 | 100% | 2 |"

# A multiSelect whose chosen label holds a comma is made of labels, not own words.
k=$tmp/k/dialogs.jsonl
mkdir -p "$tmp/k"
{
  line 2026-11-01T01:00:00Z "" /p/k c1 "$(q 'Checks?' Setup 'Tests, lint' Build true)" '"Checks?":"Tests, lint, Build"'
  line 2026-11-01T02:00:00Z "" /p/k c2 "$(q 'Checks?' Setup 'Tests, lint' Build true)" '"Checks?":"Tests, docs"'
} > "$k"
out=$(CLAUDE_PLUGIN_DATA=$tmp/k sh "$script" /p/k 2>/dev/null)
has "a label with a comma is not own words" "Own-words answers in /p/k: 1"

# Spanish headers (translated-headers-1): each of the fourteen is typed as its English word.
sp=$tmp/sp/dialogs.jsonl
mkdir -p "$tmp/sp"
{
  n=0
  for pair in Sesión:Session Aceptar:Accept Entrega:Delivery Carga:Load Registro:Record Hallazgo:Finding Remoto:Remote Configuración:Setup Producto:Product Técnica:Technical Diseño:Design Alcance:Scope Problema:Problem Aclarar:Clarify; do
    n=$((n + 1))
    line "2026-11-02T00:00:$(printf '%02d' "$n")Z" "" /p/s "s$n" "$(q "Q$n?" "${pair%%:*}" A B)" "\"Q$n?\":\"B\""
  done
  line 2026-11-02T01:00:00Z "" /p/s s20 "$(q 'Next?' Siguiente A B)" '"Next?":"A"'
  line 2026-11-02T01:00:01Z "" /p/s s21 "$(q 'Lower?' sesión A B)" '"Lower?":"A"'
} > "$sp"
out=$(CLAUDE_PLUGIN_DATA=$tmp/sp sh "$script" /p/s 2>/dev/null)
for e in Session Accept Delivery Load Record Finding Remote Setup Product Technical Design Scope Problem Clarify; do
  has "Spanish header shows as $e" "| $e | 1 | 0% | 1 |"
done
has "other header stays untyped" "| untyped | 2 | 100% | 1 |"
hasnt "no Spanish word in the table" "| Sesión"
when "departure shows the English type" sh -c 'printf "%s\n" "$1" | grep -qF -- "[Design] Q11?"' _ "$out"
when "Siguiente is in the untyped block" sh -c 'printf "%s\n" "$1" | grep -qF -- "\"header\":\"Siguiente\""' _ "$out"
# TYPES_FILE still accepts only the English words.
printf '{"id":"s20","question":"Next?","type":"Sesión"}\n' > "$tmp/types_es.jsonl"
out=$(CLAUDE_PLUGIN_DATA=$tmp/sp sh "$script" /p/s "$tmp/types_es.jsonl" 2>/dev/null)
when "TYPES_FILE ignores a Spanish word" sh -c 'printf "%s\n" "$1" | grep -qF -- "\"id\":\"s20\""' _ "$out"

# Errors.
if sh "$script" 2>"$tmp/err" >/dev/null; then bad "no PROJECT_DIR exits 1"; else when "no PROJECT_DIR exits 1" [ -s "$tmp/err" ]; fi
if env -u CLAUDE_PLUGIN_DATA sh "$script" /p/b 2>"$tmp/err" >/dev/null; then bad "unset data exits 1"; else when "unset data exits 1" [ -s "$tmp/err" ]; fi
mkdir "$tmp/empty"
if CLAUDE_PLUGIN_DATA=$tmp/empty sh "$script" /p/b 2>"$tmp/err" >/dev/null; then bad "no file exits 1"; else when "no file exits 1" [ -s "$tmp/err" ]; fi
if sh "$script" /p/b "$tmp/missing" 2>/dev/null >/dev/null; then bad "missing TYPES_FILE exits 1"; else ok "missing TYPES_FILE exits 1"; fi
mkdir "$tmp/nojq"
ln -s "$(command -v sh)" "$tmp/nojq/sh"
if PATH=$tmp/nojq sh "$script" /p/b 2>"$tmp/err" >/dev/null; then bad "no jq exits 1"; else when "no jq exits 1" grep -q jq "$tmp/err"; fi

exit $failed
