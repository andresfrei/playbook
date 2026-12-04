#!/bin/sh
# Tests of plugins/playbook/scripts/import-dialogs.sh. Run from the repository root.
script=$PWD/plugins/playbook/scripts/import-dialogs.sh
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0

ok() { printf 'ok   %s\n' "$1"; }
bad() { printf 'FAIL %s\n' "$1"; failed=1; }
# when NAME CMD...: ok when the command succeeds.
when() { n=$1; shift; if "$@"; then ok "$n"; else bad "$n"; fi; }
# dlg TIME ID SESSION CWD QUESTION: an answered dialog line of a transcript.
dlg() {
  printf '{"type":"user","cwd":"%s","sessionId":"%s","timestamp":"%s","toolUseResult":{"questions":[{"question":"%s","header":"h","options":[{"label":"A","description":"d"}],"multiSelect":false}],"answers":{"%s":"A"}},"message":{"content":[{"type":"tool_result","tool_use_id":"%s"}]}}\n' "$4" "$3" "$1" "$5" "$5" "$2"
}

proj=$tmp/projects
mkdir -p "$proj/-a" "$proj/-b/sub/deep"
{
  dlg 2026-11-28T02:00:00.000Z toolu_2 s1 /a "second?"
  dlg 2026-11-28T01:00:00.000Z toolu_1 s1 /a "first?"
  printf '{"type":"user","timestamp":"2026-11-28T01:30:00.000Z","toolUseResult":"rejected","message":{"content":[{"type":"tool_result","tool_use_id":"toolu_r"}]}}\n'
  printf 'not json {\n'
} > "$proj/-a/one.jsonl"
{
  printf '{"type":"user","timestamp":"2026-11-28T01:40:00.000Z","toolUseResult":{"stdout":"x"},"message":{"content":[{"type":"tool_result","tool_use_id":"toolu_b"}]}}\n'
  dlg 2026-11-28T03:00:00.000Z toolu_3 s2 /b "third?"
  dlg 2026-11-28T03:00:00.000Z toolu_3 s2 /b "third?"
} > "$proj/-b/sub/deep/two.jsonl"

data=$tmp/data
mkdir -p "$data"
printf '{"time":"2026-11-28T00:00:00Z","input":{"session_id":"s0","tool_use_id":"toolu_2","tool_response":{}}}\n' > "$data/dialogs.jsonl"
CLAUDE_PLUGIN_DATA=$data
export CLAUDE_PLUGIN_DATA

out=$(sh "$script" "$proj" 2>"$tmp/err"); rc=$?
when "first run exits 0" [ "$rc" -eq 0 ]
when "first run writes the marker" [ -s "$data/imported" ]
when "summary line" [ "$out" = "imported 2 dialogs, 1 already present" ]
f=$data/dialogs.jsonl
when "three lines in the file" [ "$(wc -l < "$f" | tr -d ' ')" = 3 ]
when "existing id kept once, as hook" [ "$(jq -r 'select(.input.tool_use_id=="toolu_2") | .origin // "hook"' "$f")" = hook ]
if jq -e -s '.[1].input.tool_use_id=="toolu_1" and .[2].input.tool_use_id=="toolu_3"' "$f" >/dev/null; then ok "appended in time order"; else bad "appended in time order"; fi
if jq -e -s '.[1] == {time:"2026-11-28T01:00:00.000Z",origin:"import",input:{session_id:"s1",cwd:"/a",tool_name:"AskUserQuestion",tool_use_id:"toolu_1",tool_response:{questions:[{question:"first?",header:"h",options:[{label:"A",description:"d"}],multiSelect:false}],answers:{"first?":"A"}}}}' "$f" >/dev/null; then ok "imported line has its fields"; else bad "imported line has its fields"; fi
if jq -e -s '.[2].input.cwd=="/b" and .[2].input.session_id=="s2"' "$f" >/dev/null; then ok "nested file imported"; else bad "nested file imported"; fi

before=$(cksum < "$f")
out=$(sh "$script" "$proj" 2>/dev/null); rc=$?
when "second run exits 0" [ "$rc" -eq 0 ]
when "second run adds none" [ "$out" = "imported 0 dialogs, 3 already present" ]
when "second run leaves the file" [ "$before" = "$(cksum < "$f")" ]

# Transcripts with no dialog.
empty=$tmp/empty
mkdir -p "$empty/-c"
printf '{"type":"assistant"}\n' > "$empty/-c/x.jsonl"
before=$(cksum < "$f")
if sh "$script" "$empty" 2>"$tmp/err" >/dev/null; then bad "no dialog exits 1"; else ok "no dialog exits 1"; fi
when "no dialog names the internal format" grep -q internal "$tmp/err"
when "no dialog leaves the file" [ "$before" = "$(cksum < "$f")" ]
CLAUDE_PLUGIN_DATA=$tmp/nodlg sh "$script" "$empty" >/dev/null 2>&1
when "no dialog still writes the marker" [ -s "$tmp/nodlg/imported" ]

# No transcripts at all.
mkdir "$tmp/none"
if sh "$script" "$tmp/none" 2>"$tmp/err" >/dev/null; then bad "no transcripts exits 1"; else when "no transcripts exits 1" [ -s "$tmp/err" ]; fi
if sh "$script" "$tmp/missing" 2>/dev/null >/dev/null; then bad "missing folder exits 1"; else ok "missing folder exits 1"; fi

CLAUDE_PLUGIN_DATA=$tmp/nofolder sh "$script" "$tmp/missing" >/dev/null 2>&1
when "missing folder still writes the marker" [ -s "$tmp/nofolder/imported" ]

# Unset or empty data folder.
if env -u CLAUDE_PLUGIN_DATA sh "$script" "$proj" 2>/dev/null >/dev/null; then bad "unset data exits 1"; else ok "unset data exits 1"; fi
if CLAUDE_PLUGIN_DATA='' sh "$script" "$proj" 2>/dev/null >/dev/null; then bad "empty data exits 1"; else ok "empty data exits 1"; fi

# A fresh data folder is created.
CLAUDE_PLUGIN_DATA=$tmp/fresh/data sh "$script" "$proj" >/dev/null 2>&1
when "fresh data folder gets 3 lines" [ "$(wc -l < "$tmp/fresh/data/dialogs.jsonl" 2>/dev/null | tr -d ' ')" = 3 ]

# Secrets are covered with [redacted] and each written line is still valid JSON (review-5-8-1).
# redact_case NAME SECRET TEXT: a transcript whose question holds TEXT with SECRET in it.
n=0
redact_case() {
  n=$((n + 1))
  rp=$tmp/rproj-$n; rd=$tmp/rdata-$n
  mkdir -p "$rp"
  dlg 2026-11-28T04:00:00.000Z "toolu_r$n" s9 /r "$(printf '%s' "$3" | sed "s|SECRET|$2|")" > "$rp/t.jsonl"
  CLAUDE_PLUGIN_DATA=$rd sh "$script" "$rp" >/dev/null 2>&1
  rline=$(cat "$rd/dialogs.jsonl" 2>/dev/null)
  case $rline in *'[redacted]'*) r1=1 ;; *) r1=0 ;; esac
  case $rline in *"$2"*) r2=1 ;; *) r2=0 ;; esac
  if [ "$r1" = 1 ] && [ "$r2" = 0 ] && [ "$(wc -l < "$rd/dialogs.jsonl" | tr -d ' ')" = 1 ] && printf '%s' "$rline" | jq -e . >/dev/null 2>&1; then ok "redacts $1"; else bad "redacts $1: $rline"; fi
}
redact_case sk sk-abcdefghijklmnopqrstuvwx1234 'my key is SECRET ok'
redact_case ghp ghp_abcdefghijklmnopqrstuvwxyz0123456789 'token SECRET.'
redact_case ghs ghs_abcdefghijklmnopqrstuvwxyz0123456789 'SECRET'
redact_case github_pat github_pat_11ABCDEFG0abcdefghijklmnop 'pat SECRET end'
redact_case AKIA AKIAIOSFODNN7EXAMPLE 'aws SECRET end'
redact_case xox xoxb-123456789012-abcdefABCDEF 'slack SECRET end'
redact_case password hunter2secret 'login password=SECRET and more'
redact_case PASSWORD-case hunter2secret 'PASSWORD=SECRET'
redact_case token tok3nvalue99 'curl token=SECRET&x=1'
redact_case secret s3cr3tvalue 'secret=SECRET, next'
redact_case api_key apikeyvalue123 'api_key=SECRET'
redact_case after-newline sk-abcdefghijklmnopqrstuvwx1234 'line one\nSECRET\nline two'
redact_case private-key 'MIIEvQIBADANBgkqhkiG9w0BAQEFAASC' '-----BEGIN PRIVATE KEY-----\nSECRET\nabcd==\n-----END PRIVATE KEY-----\nafter'

# No false positive: ordinary words stay as they were.
mkdir -p "$tmp/pproj"
plain='task-abcdefghijklmnopqrstuvwxyz1234 skill-abcdefghijklmnopqrstuvwx risk-management a token is a word and password rules'
dlg 2026-11-28T04:00:00.000Z toolu_p1 s9 /r "$plain" > "$tmp/pproj/t.jsonl"
CLAUDE_PLUGIN_DATA=$tmp/pdata sh "$script" "$tmp/pproj" >/dev/null 2>&1
pline=$(cat "$tmp/pdata/dialogs.jsonl" 2>/dev/null)
case $pline in
  *'[redacted]'*) bad "keeps ordinary words: $pline" ;;
  *"$plain"*) if printf '%s' "$pline" | jq -e . >/dev/null 2>&1; then ok "keeps ordinary words"; else bad "keeps ordinary words: invalid JSON"; fi ;;
  *) bad "keeps ordinary words: $pline" ;;
esac

# With the filter missing it writes nothing and exits 1.
mkdir -p "$tmp/nofilter"
cp "$script" "$tmp/nofilter/import-dialogs.sh"
if CLAUDE_PLUGIN_DATA=$tmp/nofdata sh "$tmp/nofilter/import-dialogs.sh" "$tmp/pproj" 2>"$tmp/err" >/dev/null; then bad "filter missing exits 1"; else when "filter missing exits 1, writes nothing" [ ! -e "$tmp/nofdata/dialogs.jsonl" ]; fi

exit $failed
