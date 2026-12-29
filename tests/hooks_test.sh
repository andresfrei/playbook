#!/bin/sh
# Tests of the hooks of plugins/playbook. Run from the repository root.
# shellcheck disable=SC2015,SC2016
real=$(pwd)
CLAUDE_PLUGIN_ROOT=$real/plugins/playbook; export CLAUDE_PLUGIN_ROOT
hooks=$CLAUDE_PLUGIN_ROOT/hooks
# The hooks read their input from stdin; a run with no input gets an empty one.
exec </dev/null
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
# The owner's ~/.claude/CLAUDE.md and this repository's CLAUDE.local.md hold
# "Build mode: builder", so no case reads them: each runs with a home folder and
# a project folder of the test, and CLAUDE_CONFIG_DIR unset (rule-promotion-4).
mkdir -p "$tmp/home/.claude" "$tmp/project"
HOME=$tmp/home; export HOME
unset CLAUDE_CONFIG_DIR CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS CLAUDE_PLUGIN_OPTION_BUILDER_QUESTIONS
cd "$tmp/project" || exit 1
# This repository's README, in a repository of the test, in Build mode builder:
# the mode this repository uses.
thisrepo=$tmp/thisrepo
mkdir -p "$thisrepo/docs/playbook"
cp "$real/docs/playbook/README.md" "$thisrepo/docs/playbook/README.md"
printf 'Build mode: builder\n' > "$thisrepo/CLAUDE.local.md"
# main_rules: rules.md as the hook prints it without Build mode builder.
main_rules() { grep -v -e '(builder-load-2)' -e '(builder-load-3)' "$CLAUDE_PLUGIN_ROOT/rules.md"; }
failed=0
ok() { printf 'ok %s\n' "$1"; }
bad() { printf 'not ok %s: %s\n' "$1" "$2"; failed=1; }

# A repository with a valid wiki, committed.
repo=$tmp/repo
mkdir -p "$repo/docs/playbook/works/a"
printf '# W\n' > "$repo/docs/playbook/README.md"
printf '| ID | Date | Decision | Who | Their words |\n|---|---|---|---|---|\n| a-1 | d | x | O | "yes" |\n' > "$repo/docs/playbook/works/a/decisions.md"
git -C "$repo" init -q && git -C "$repo" add -A && git -C "$repo" -c user.name=t -c user.email=t@t commit -qm init

commit() { # commit <cwd> <command>
  printf '{"cwd":"%s","tool_input":{"command":"%s"}}' "$1" "$2" | sh "$hooks/commit-check.sh"
}

out=$(commit "$repo" "git commit -m x")
[ -z "$out" ] && ok "clean wiki: silent" || bad "clean wiki" "$out"

printf '[x](gone.md)\n' >> "$repo/docs/playbook/README.md"
out=$(commit "$repo" "git commit -m x")
case $out in *'"deny"'*gone.md*) ok "broken wiki: deny" ;; *) bad "broken wiki" "$out" ;; esac

out=$(commit "$tmp" "cd repo && git commit -m x")
case $out in *'"deny"'*) ok "cd <dir>: found" ;; *) bad "cd <dir>" "$out" ;; esac

out=$(commit "/" "git -C $repo commit -m x")
case $out in *'"deny"'*) ok "git -C <dir>: found" ;; *) bad "git -C <dir>" "$out" ;; esac

out=$(commit "$repo" "git -C $repo commit -m \\\"fix: push\\\"")
case $out in *'"deny"'*) ok "broken wiki, commit message naming push: deny" ;; *) bad "commit message naming push" "$out" ;; esac

# A quoted folder, as Claude often writes it, and a folder with a space.
cp -R "$repo" "$tmp/my repo"
for c in "cd 'repo' && git commit -m x" "cd '$repo' && git commit -m x" 'cd \"repo\" && git commit -m x' \
  "cd 'my repo' && git commit -m x" 'cd my\\ repo && git commit -m x' "git -C 'my repo' commit -m x" \
  "cd '$tmp' && git -C 'my repo' commit -m x"; do
  case $(commit "$tmp" "$c") in *'"deny"'*) ok "broken wiki: $c" ;; *) bad "broken wiki: $c" "no deny" ;; esac
done

# A value with a quote inside it, and a folder the hook cannot resolve.
for c in "git -c user.name='Andres Frei' commit -m x" "sh -c 'git add -A && git commit -m x'" \
  "# Don't stage the lockfile\\ngit add src && git commit -m x\\n# now it's safe" 'git -C \"$(git rev-parse --show-toplevel)\" commit -m x' \
  'git -C \"$root\"/. commit -m x' 'cat <<EOF > f\n$(git commit -m x)\nEOF' 'git --config-env a=B commit -m x'; do
  case $(commit "$repo" "$c") in *'"deny"'*) ok "broken wiki: $c" ;; *) bad "broken wiki: $c" "no deny" ;; esac
done

out=$(commit "$repo" 'cat <<'"'"'EOF'"'"' > f\n$(git commit -m x)\nEOF')
[ -z "$out" ] && ok "broken wiki, commit in a quoted heredoc: silent" || bad "commit in a quoted heredoc" "$out"

out=$(commit "$repo" 'for f in $(ls); do cat $f; done')
[ -z "$out" ] && ok "broken wiki, not a commit: silent" || bad "broken wiki, not a commit" "$out"

out=$(commit "$tmp" "git commit -m x")
[ -z "$out" ] && ok "not a repository: silent" || bad "not a repository" "$out"

# ask.sh runs for every Bash command and, with nothing declared, asks only for
# one that delivers.
ask() { printf '{"tool_input":{"command":"%s"}}' "$1" | sh "$hooks/ask.sh"; }
for c in 'git push origin main' 'cd x && git push' 'git -C ../a push -u origin b' 'gh pr create --fill' \
  'gh -R o/r pr merge 3' 'gh release create v1' 'echo hi\ngit push' 'gh release upload v1 a.tgz' \
  'timeout 120 git push origin main' 'timeout -s KILL 5m git push' 'nohup git push' 'nice -n 10 git push' \
  'stdbuf -oL git push' 'command git push' 'echo main | xargs git push origin' 'git --no-pager push' \
  'git -c push.default=current push' 'FOO=1 git push' 'if git push; then echo ok; fi' \
  "git -C 'my repo' push" 'git -C \"my own repo\" push origin main' 'git -C my\\ repo push' "gh -R 'o/r' pr merge 3" \
  'gh api repos/o/r/pulls -f title=x' 'gh api -X PUT repos/o/r/pulls/5/merge' 'gh api repos/o/r/releases -f tag_name=v1' \
  'gh api --method POST repos/o/r/pulls' 'gh api repos/o/r/merges -f base=main' \
  "gh api graphql -f query='mutation { mergePullRequest(input: {pullRequestId: 1}) }'" \
  'gh api -XPUT repos/o/r/pulls/5/merge' 'gh api --method=POST repos/o/r/releases' 'gh -R o/r api repos/o/r/pulls -f title=x' \
  'gh api -H \"Accept: x\" repos/o/r/pulls/5/merge -X PUT' 'gh api repos/o/r/pulls --input body.json' \
  'gh api graphql --input q.json' 'gh api graphql -F query=@m.graphql' 'gh api repos/o/r/labels; gh api repos/o/r/pulls -f title=x' \
  'bash -c \"gh api repos/o/r/releases -f tag_name=v1\"' 'gh api repos/o/r/pulls?draft=1 -f title=x'; do
  case $(ask "$c") in *'"permissionDecision":"ask"'*) ok "ask: $c" ;; *) bad "ask: $c" "did not ask" ;; esac
done
for c in 'for f in $(ls); do cat $f; done' 'git status --porcelain' 'echo git push' 'gh release view v1' \
  'cat "$f" | grep push' 'git log -n 3' 'git stash push -u -m wip' 'git commit -m \"fix: ask before push\"' \
  'command -v git' 'gh issue create --title \"pr create\"' 'git log --grep push' "git -C 'my repo' stash push" \
  'gh api repos/o/r/pulls' 'gh api repos/o/r/releases/latest' 'gh api repos/o/r/issues/1/labels -f labels[]=bug' \
  "gh api graphql -f query='query { viewer { login } }'" 'gh api -X GET repos/o/r/pulls -f state=open' \
  'gh api -X GET repos/o/r/pulls -F per_page=5' 'gh api repos/o/r/issues -f title=x' 'gh api user' \
  'gh api repos/o/r/issues/1/comments -f body=\"see pulls/5\"' 'gh api repos/o/r/pulls | jq .' \
  'echo gh api repos/o/r/pulls -f title=x' 'gh api graphql -f query=\"query { viewer { login } }\"'; do
  out=$(ask "$c")
  [ -z "$out" ] && ok "silent: $c" || bad "silent: $c" "$out"
done

# Quotes, substitutions, and heredocs; one command a line, escaped as JSON.
while IFS= read -r c; do
  case $(ask "$c") in *'"permissionDecision":"ask"'*) ok "ask: $c" ;; *) bad "ask: $c" "did not ask" ;; esac
done <<'CASES'
git -C \"$repo\"/sub push origin main
gh -R \"$owner\"/repo pr merge 3
git -C 'R&D docs' push
git -C 'my repo (old)' push
git -C 'my repo ' push
git -c http.extraheader=\"AUTHORIZATION: basic x\" push
git --git-dir='my repo/.git' push
GIT_SSH_COMMAND='ssh -i key' git push
git -C \"$(pwd)\" push
git -C \"$(git rev-parse --show-toplevel)\" push -u origin b
echo \"$(git push)\"
echo `git push`
{ git push; }
(cd x && git push)
git \\\n  push origin main
git commit -m \"$(cat <<'EOF'\ndon't stop (yet\nEOF\n)\" && git push
cat <<EOF > notes.txt\nit's here\nEOF\ngit push
git commit -m \"it's done && git push
bash -c \"cd repo && git push origin main\"
sh -c 'git add -A && git commit -m x && git push'
bash -lc 'eval \"gh pr merge 3 --squash\"'
env GIT_TERMINAL_PROMPT=0 git push origin main
env -u GIT_DIR git push
sudo -u deploy git push
git tag -l 'v*' | xargs -n 1 git push origin
git branch --format='%(refname:short)' | xargs -I{} git push origin {}
bash <<'EOF'\ncd repo\ngit push\nEOF
ssh host bash -s <<EOF\ngit push origin main\nEOF
# Let's ship it\ngit push origin main\n# that's all
/usr/bin/git push
git push>/dev/null
git push 2>&1 | tail -3
timeout \"$T\" git push
time -p git push
command -p git push
gh api graphql -f query='\n  mutation { mergePullRequest(input: {pullRequestId: 1}) }'
gh api graphql -f query=\"$(cat <<'EOF'\nmutation { mergePullRequest(input: {}) }\nEOF\n)\"
gh api graphql -f query=\"$(cat m.graphql)\"
gh api graphql -f query=\"$Q\"
gh api graphql -f query=$Q
gh api graphql -f query=`cat m.graphql`
gh api -X PUT \"$ep\"
gh api \"$ep\" -f x=1
gh api repos/$o/$r/issues/1 -X PUT
xargs gh api -X PUT
echo repos/o/r/pulls/5/merge | xargs gh api -X PUT
gh api -iXPUT repos/o/r/pulls/5/merge
gh api repos/o/r/pulls -if title=x
gh api repos/o/r/pulls -ifx=1
gh api repos/o/r/pulls/5/merge 2>&1 -X PUT
gh api repos/o/r/pulls -f title=x &>/dev/null
gh api repos/o/r/pulls -f title=x >/dev/null 2>&1
echo repos/o/r/pulls | xargs -I{} gh api {} -f title=x
xargs -I EP gh api -X POST EP
xargs -i gh api {} -X PUT
xargs --replace=EP gh api EP --input body.json
echo repos/o/r/pulls | xargs gh api -f title=x
sudo xargs -n 1 gh api -X PUT
gh api graphql -f query=$'\\x6dutation{x}'
gh api -X POST $'repos/o/r/\\x70ulls'
gh api -X POST $'repos/o/r/pulls' 
CASES
while IFS= read -r c; do
  out=$(ask "$c")
  [ -z "$out" ] && ok "silent: $c" || bad "silent: $c" "$out"
done <<'CASES'
git commit -m \"x; git push\"
git commit -m 'docs: git push asks'
echo \"git push\"
git -c user.name='Andres Frei' commit -m x
cat <<EOF\ngit push\nEOF
git commit -m \"$(cat <<'EOF'\nfix: ask before git push\n\ngh pr create is asked too\nEOF\n)\"
git -C 'my repo' log --grep \"gh pr merge\"
bash -c \"echo git push\"
ls # git push
# git push\nls
env | grep GIT
sudo -u deploy git status
gh api repos/o/r/issues/1/labels -f labels[]=bug graphql
gh api repos/o/r/issues/1/labels -f labels[]=bug > out/graphql
gh api graphql -f query='query($o: String!) { repository(owner: $o) { id } }' -f o=x
gh api graphql -f query='query { viewer { login } }' -f owner=\"$o\"
gh api repos/o/r/issues -f title=\"$t\"
gh api -X GET \"$ep\"
gh api \"$ep\"
gh api repos/o/r/pulls 2>&1
gh api repos/o/r/pulls > pulls.json
gh api repos/o/r/issues/1/labels -f labels[]=bug 2>&1 | tail -3
xargs gh api repos/o/r/pulls
echo repos/o/r/pulls | xargs gh api
xargs -I{} gh api {} -X GET
gh api repos/o/r/issues -X GET $'x'
CASES

# When the hook cannot read the command, it asks; and a hook that fails blocks.
mkdir -p "$tmp/noawk"
printf '#!/bin/sh\nexit 2\n' > "$tmp/noawk/awk"
chmod +x "$tmp/noawk/awk"
out=$(printf '{"tool_input":{"command":"ls"}}' | PATH="$tmp/noawk:$PATH" sh "$hooks/ask.sh" 2>/dev/null)
case $out in *'"permissionDecision":"ask"'*'could not read'*) ok "ask: awk fails" ;; *) bad "ask: awk fails" "$out" ;; esac
# A declared command can be any, so one entry with no filter runs ask.sh.
entry=$(awk '/[{][ \t]*$/ { e = "" } { e = e $0 "\n" } /^[ \t]*[}],?[ \t]*$/ { if (e ~ /ask\.sh/) printf "%s", e; e = "" }' "$hooks/hooks.json")
[ "$(grep -c 'ask.sh' "$hooks/hooks.json")" = 1 ] && ok "hooks.json: one entry runs ask.sh" || bad "hooks.json" "not one ask.sh entry"
case $entry in *'"if"'*) bad "hooks.json: no if" "$entry" ;; *ask.sh*) ok "hooks.json: no if" ;; *) bad "hooks.json: no if" "no entry" ;; esac
case $entry in *'"onFailure": "block"'*) ok "hooks.json: blocks on failure" ;; *) bad "hooks.json: blocks on failure" "$entry" ;; esac

# ask.sh in a project that declares its base and production branches (git-flow).
# d is a clone of a bare remote: base staging, production main. o is another
# that declares other lines, u one that declares nothing.
dl=$tmp/delivery
mkdir -p "$dl/gh" "$dl/heads"
g() { r=$1; shift; git -C "$r" -c user.name=t -c user.email=t@t "$@" >/dev/null 2>&1; }
declare_lines() { mkdir -p "$1/docs/playbook" && printf '%b' "$2" > "$1/docs/playbook/technology.md"; }
git init -q --bare "$dl/remote.git"
git init -q "$dl/d"
d=$dl/d
g "$d" symbolic-ref HEAD refs/heads/staging
declare_lines "$d" 'Base branch: staging\nProduction: branch `main`\n'
mkdir -p "$d/sub/deep"; echo s > "$d/sub/deep/f"
g "$d" add -A; g "$d" commit -m init
g "$d" remote add origin "$dl/remote.git"
g "$d" branch main; g "$d" branch merged; g "$d" tag v1
for b in squashed unmerged stale; do g "$d" checkout -b "$b" staging; g "$d" commit --allow-empty -m "$b"; done
g "$d" push origin staging main merged squashed unmerged stale
# The remote's stale moved on after d last saw it, while its tracking ref is merged.
g "$d" update-ref refs/remotes/origin/stale staging
g "$d" rev-parse squashed
git -C "$d" rev-parse squashed > "$dl/heads/squashed"
g "$d" checkout -b feat staging
# u declares nothing; o declares base main and no production branch but staging.
cp -R "$d" "$dl/u"; rm "$dl/u/docs/playbook/technology.md"
cp -R "$d" "$dl/o"; declare_lines "$dl/o" 'Base branch: main\nProduction: branch `feat`\n'
# A stand-in for gh that logs the folder and the arguments it is run with.
cat > "$dl/gh/gh" <<'GH'
#!/bin/sh
printf '%s|%s\n' "$(pwd)" "$*" >> "$GHDIR/log"
case "$1 $2" in
  'pr view')
    case $* in *' 404 '*) exit 1 ;; *' 405 '*) exit 0 ;; *' 9 '*) base=main; head=feat ;; *' 8 '*) base=staging; head=main ;; *) base=staging; head=feat ;; esac
    case $* in *headRefName*) echo "$head" ;; *) echo "$base" ;; esac ;;
  # every pull request here was merged into staging
  'pr list') [ "$6" = staging ] && cat "$GHDIR/heads/$8" 2>/dev/null; exit 0 ;;
  *) exit 1 ;;
esac
GH
chmod +x "$dl/gh/gh"
GHDIR=$dl; export GHDIR

# askin <cwd> <command>: the command as written in a shell, escaped here.
askin() {
  c=$(printf '%s' "$2" | awk '{ gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); printf "%s%s", (NR > 1 ? "\\n" : ""), $0 }')
  printf '{"cwd":"%s","tool_input":{"command":"%s"}}' "$1" "$c" | PATH="$dl/gh:$PATH" sh "$hooks/ask.sh" 2>&1
}
name_of() { printf '%s in %s: %s' "$1" "${2#"$dl/"}" "$3" | tr '\n' ' '; }
passes() { # passes <cwd> <command>
  out=$(askin "$1" "$2"); n=$(name_of passes "$1" "$2")
  [ -z "$out" ] && ok "$n" || bad "$n" "$out"
}
asks() { # asks <cwd> <words of the reason> <command>
  out=$(askin "$1" "$3"); n=$(name_of asks "$1" "$3")
  case $out in *'"permissionDecision":"ask"'*"$2"*) ok "$n" ;; *) bad "$n" "${out:-silent}" ;; esac
}
missing='are missing or not readable'

# Merged by a pull request into staging, while the base is main (git-flow-13).
asks "$dl/o" 'cannot confirm that it is merged' 'git push origin --delete squashed'

# gh pr close deletes the branch of a pull request that was not merged.
for c in 'gh pr close 5 -d' 'gh pr close --delete-branch 5' 'gh pr close 5 -dc "not needed"' 'gh -R o/r pr close 5 -c x -d' \
  'bash -c "gh pr close 5 -d"'; do
  asks "$d" 'deletes its branch' "$c"
  asks "$dl/u" 'deletes its branch' "$c"
done
for c in 'gh pr close 5' 'gh pr close 5 -c "no longer needed, see -d"' 'gh pr close 5 --comment -d' 'gh pr close 5 -cd' \
  'gh pr close 5 --delete-branch=false' 'echo gh pr close 5 -d'; do
  passes "$d" "$c"
  passes "$dl/u" "$c"
done

# Each row of the spec, declared and not declared.
for c in 'git push origin feat' 'git push' 'git push -u origin feat' 'git push origin --delete merged' \
  'git push origin :merged' 'git push -d origin squashed' 'gh pr create --fill' 'gh pr merge' 'gh pr merge 3 --squash'; do
  passes "$d" "$c"
  asks "$dl/u" "$missing" "$c"
done
while IFS='|' read -r why c; do
  asks "$d" "$why" "$c"
  asks "$dl/u" 'R14' "$c"
done <<'CASES'
cannot confirm that it is merged|git push origin --delete unmerged
cannot confirm that it is merged|git push origin :stale
cannot confirm that it is merged|git push origin :gone
the base or a production one|git push origin --delete staging
the base or a production one|git push origin :main
reaches production (branch main)|git push origin main
reaches production (branch main)|git push origin HEAD:main
reaches production (branch main)|git push origin feat:refs/heads/main
reaches production (branch main)|git push origin feat:heads/main
reaches production (branch main)|git push origin feat main
this merge reaches production (branch main)|gh pr merge 9
an option that forces|git push --force origin feat
does not know: -f|git push -f origin feat
does not know: -uf|git push -uf origin feat
an option that forces|git push --force-with-lease origin feat
an option that forces|git push --force-with-lease=feat:abc origin feat
an option that forces|git push --force-if-includes origin feat
an option that forces|git push --forc origin feat
this push forces|git push origin +feat
an option that forces|git push --tags
an option that forces|git push --follow-tags origin feat
an option that forces|git push --all origin
an option that forces|git push --branches origin
an option that forces|git push --mirror origin
an option that forces|git push --prune origin feat
an option that forces|git push --del origin merged
an option that forces|git push --repo=origin feat
an option that forces|git push --receive-pack=x origin feat
an option that forces|git push --recurse-submodules=on-demand origin feat
sends a tag|git push origin tag v1
v1 is a tag|git push origin v1
v1 is a tag|git push origin v1:newname
tags publish|git push origin refs/tags/v1:feat
sends every matching branch|git push origin :
is a branch|git push origin 'refs/heads/*:refs/heads/*'
is a branch|git push origin ^main feat
is a branch|git push origin feat:refs/notes/x
is a branch|git push origin feat:tags/x
is a branch|git push origin 'feat:{main,x}'
HEAD of the remote|git push origin feat:HEAD
a variable or a substitution|git push origin "$B"
a variable or a substitution|git push origin $(git branch --show-current)
a variable or a substitution|git push origin $'main'
is not a configured remote|git push ../remote.git feat
is not a configured remote|git push https://github.com/o/r feat
releases are the owner|gh release create v1
CASES

# A new branch that does not exist yet passes by its name.
passes "$d" 'git checkout -b feat2 && git add -A && git commit -m x && git push -u origin feat2'
passes "$d" 'git push -o ci.skip -uq origin feat'
passes "$d" 'git push --push-option ci.skip origin feat 2>&1 | tail -3'
passes "$d" 'git add -A && git commit -m "fix: push to main" && git push'
passes "$d" 'gh pr create --title "Don'"'"'t stop" --body "$(cat <<'"'"'EOF'"'"'
- Refactor the thing
It'"'"'s (done)
EOF
)"'
passes "$d" 'gh pr create --title "$T" --body-file /tmp/b'
passes "$d" 'gh pr merge 3 --squash --delete-branch --body "$(cat <<'"'"'EOF'"'"'
x
EOF
)"'
passes "$d" 'gh pr merge -sd'
passes "$d" 'git push && gh pr create --fill'
passes "$d" 'timeout 60 git push origin feat'
passes "$d" 'env FOO=1 git push origin feat'
passes "$d" 'git --no-pager push origin feat'
passes "$d" 'if true; then git push origin feat; fi'

# Which project: the session's folder, a cd, or git -C, up to the root.
passes "$d/sub/deep" 'git push origin feat'
passes "$d" 'cd sub && git push origin feat'
passes "$d" 'cd sub/deep; cd .. && git push'
passes "$d" 'git -C sub push origin feat'
passes "$d" 'git -C sub -C deep push'
passes "$dl" 'cd d && git add -A && git push'
passes "$dl/u" "cd ../d && git push origin feat"
passes "$dl/u" "git -C $d push origin feat"
passes "$dl/u" "cd $d/sub && gh pr create --fill"
asks "$d" "$missing" 'cd ../u && git push origin feat'
asks "$d" "$missing" "git -C $dl/u push origin feat"
asks "$d" "$missing" 'cd ../u && gh pr merge 3'
asks "$dl/o" 'branch feat' 'git push origin feat'
asks "$d" 'branch feat' 'cd ../o && git push origin feat'
passes "$dl/o" "cd $d && git push origin feat"
asks "$d" 'reaches production (branch main)' 'git push origin feat && git push origin main'
asks "$d" "$missing" 'git push origin feat && git -C ../u push'

# The two lines: readable forms, then the rest.
declare_lines "$d" 'Base branch: `staging` (git-flow-2).\r\nProduction: branch `main`, command `wrangler deploy`, branch `live` (a-1, b-2)\r\nDelivery default: Open.\r\n'
passes "$d" 'git push origin feat'
asks "$d" 'branch live' 'git push origin live'
asks "$d" 'branch main' 'git push origin main'
for lines in 'Base branch: staging.\nProduction: none.\n' 'Base branch: staging\nProduction: command `wrangler deploy, all` (x-1).\n'; do
  declare_lines "$d" "$lines"
  passes "$d" 'git push origin main'
  asks "$d" 'the base or a production one' 'git push origin --delete staging'
done
for lines in 'Base branch: staging\n' 'Production: none\n' 'Base branch: Open\nProduction: none\n' \
  'Base branch: staging\nProduction: Open\n' 'Base branch:\nProduction: none\n' 'Base branch: staging\nProduction:\n' \
  'Base branch: staging\nBase branch: staging\nProduction: none\n' 'Base branch: staging\nProduction: none\nProduction: none\n' \
  'Base branch: staging or main\nProduction: none\n' 'Base branch: staging (not yet)\nProduction: none\n' \
  'Base branch: staging\nProduction: branch main\n' 'Base branch: staging\nProduction: branch `main` and more\n' \
  'Base branch: staging\nProduction: branch `main`,\n' 'Base branch: staging\nProduction: branch `main` branch `x`\n' \
  'Base branch: staging\nProduction: none, branch `main`\n' 'Base branch: staging\nProduction: `main`\n' \
  '- Base branch: staging\n- Production: none\n'; do
  declare_lines "$d" "$lines"
  out=$(askin "$d" 'git push origin feat')
  case $out in *"$missing"*) ok "not declared: $lines" ;; *) bad "not declared: $lines" "${out:-silent}" ;; esac
done
declare_lines "$d" 'Base branch: staging\nProduction: branch `main`\n'

# What the hook cannot tell. The plain forms pass above, in the same fixture.
folder='cannot tell which folder'
while IFS='|' read -r why c; do
  asks "$d" "$why" "$c"
done <<CASES
$folder|cd "\$X" && git push origin feat
$folder|cd \$(pwd) && git push origin feat
$folder|cd nowhere && git push origin feat
$folder|cd ~ && git push origin feat
$folder|cd && git push origin feat
$folder|cd - && git push origin feat
$folder|cd -P sub && git push origin feat
$folder|pushd sub && git push origin feat
$folder|popd; git push origin feat
$folder|(cd sub) && git push origin feat
$folder|(cd sub && git push origin feat)
$folder|x=\$(cd sub && pwd); git push origin feat
$folder|bash -c "cd sub && git push origin feat"
$folder|cd sub && bash -c "git push origin feat"
$folder|cd sub | git push origin feat
$folder|cd sub || git push origin feat
$folder|cd sub & git push origin feat
$folder|true || cd sub; git push origin feat
$folder|false && cd ../d; git push origin feat
$folder|cd sub && true & git push origin feat
$folder|if false; then echo; cd sub; fi; git push origin feat
$folder|{ cd sub; }; git push origin feat
$folder|for x in a; do cd sub; done; git push origin feat
$folder|git -C "\$X" push origin feat
$folder|git -C nowhere push origin feat
cannot tell which repository|git -C $dl push origin feat
another repository|git --git-dir=.git push origin feat
another repository|git --work-tree . push origin feat
another repository|gh -R o/r pr create --fill
another repository|gh pr --repo o/r merge 3
another repository|gh pr merge 3 -R o/r
another repository|gh pr merge 3 --repo=o/r
names another repository|gh pr create --fill -R o/r
names another repository|gh pr create --repo o/r --fill
cannot tell which pull request|gh pr merge https://github.com/o/r/pull/3
cannot tell which pull request|gh pr merge "\$N"
does not know this option|gh pr merge 3 --new-thing
sets variables|GIT_DIR=x git push origin feat
sets variables|export GIT_WORK_TREE=/x; git push origin feat
sets variables|GH_REPO=o/r gh pr create --fill
sets variables|env GH_HOST=x gh pr merge 3
git -c can change|git -c push.default=matching push origin feat
xargs, sudo, or env|echo main | xargs git push origin
xargs, sudo, or env|sudo git push origin feat
xargs, sudo, or env|env -u FOO git push origin feat
xargs, sudo, or env|sudo gh pr merge 3
changes the branch|git checkout main && git push
changes the branch|git switch main && git push origin HEAD
changes the branch|git branch -M main && git push origin @
changes the branch|git worktree add ../w; git push
changes the branch|git rebase main feat && git push
changes the branch|gh pr checkout 9 && git push
changes the branch|git checkout main && gh pr merge
changes the branch|gh pr merge -sd && git push
opens a pull request before|gh pr create --base main && gh pr merge
changes the configuration|git config push.default matching && git push origin feat
changes the configuration|git remote set-url origin x && git push origin feat
changes the configuration|git tag x && git push origin x
changes the configuration|gh pr edit 3 --base main && gh pr merge 3
changes the configuration|gh repo set-default o/r && gh pr merge 3
the hook does not know|git co main && git push
the hook does not know|git co main && gh pr merge
the hook does not know|gh co 9 && git push
names technology.md|sed -i s/x/y/ docs/playbook/technology.md && git push origin feat
pushes merged before deleting|git push origin feat:merged && git push origin :merged
could not say which branch this merge reaches|gh pr merge 404
could not say which branch this merge reaches|gh pr merge 405
deletes the branch main|gh pr merge 8 -d
could not read this command|git push origin feat "
CASES
passes "$d" 'git checkout -b x && git push origin feat'
passes "$d" 'gh pr merge 8'
passes "$d" 'git fetch origin && git status && git pull && gh pr checks 3 && gh run list && git push'
passes "$d" 'bash <<EOF
git push origin feat
EOF'
asks "$d" 'which machine' 'ssh host bash -s <<EOF
git push origin feat
EOF'
passes "$d" 'ssh host uptime && git push origin feat'
passes "$d" 'git add -A && cd sub && git push origin feat'
passes "$d" 'cd sub
git push origin feat'
asks "$d" "$folder" 'git add -A && cd sub; git push origin feat'
asks "$d" "$folder" 'bash -c "git push origin feat"; cd sub'

# A wrapper before a shell holds for the text the shell runs.
wrapper='xargs, sudo, or env'
asks "$d" "$wrapper" "echo main | xargs -I % sh -c 'git push origin %'"
asks "$d" "$wrapper" "env -C ../o sh -c 'git push origin main'"
asks "$d" "$wrapper" "sudo sh -c 'git push origin feat'"
passes "$d" "sh -c 'git push origin feat'"
passes "$d" "env FOO=1 sh -c 'git push origin feat'"

# An unquoted heredoc runs the substitutions of its body; a quoted one does not.
asks "$d" 'branch main' 'gh pr create --title x --body "$(cat <<EOF
Deploy with `git push origin main`.
EOF
)"'
asks "$d" 'branch main' 'git commit -m "$(cat <<EOF
it'"'"'s $(git push origin main)
EOF
)"'
asks "$d" 'branch main' 'cat <<EOF > f
`git push origin main`
EOF'
for q in "'EOF'" '"EOF"' '\EOF'; do
  passes "$d" "cat <<$q > f
\`git push origin main\` \$(git push origin main)
EOF"
done
passes "$d" 'cat <<EOF > f
\`git push origin main\` \$(git push origin main) git push origin main
EOF'
passes "$d" 'gh pr create --title x --body "$(cat <<EOF
Deploy with `git push origin feat`.
EOF
)"'

# git subtree push and git send-pack are asked whatever is declared.
for c in 'git subtree push --prefix=dist origin feat' 'git subtree --prefix dist push origin feat' \
  'git subtree -P dist push origin feat' 'git send-pack origin feat'; do
  asks "$d" 'releases are the owner' "$c"
  asks "$dl/u" 'releases are the owner' "$c"
done
passes "$d" 'git subtree add --prefix=dist origin feat'
passes "$d" 'git -P push origin feat'

# A process substitution cuts the words of a command apart.
for c in 'git push 2> >(tee log) origin main' 'git push origin feat > >(tee log) --force' 'git push origin feat < <(echo y)'; do
  asks "$d" 'process substitution' "$c"
done
passes "$d" 'diff <(git log) <(git status)'
passes "$d" 'git push origin feat > log 2>&1'

# A deletion can move the base of a pull request merged after it.
asks "$d" 'move its base' 'git push origin --delete merged && gh pr merge 4'
asks "$d" 'move its base' 'gh pr merge 3 -d && gh pr merge 4'
passes "$d" 'gh pr merge 4 && git push origin --delete merged'
asks "$d" 'order the hook cannot tell' 'gh pr merge 4 & git push origin --delete merged'
asks "$d" 'order the hook cannot tell' 'x=$(git push origin --delete merged); gh pr merge 4'

# Aliases, long and grouped options of wrappers, and shells read from <<.
passes "$d" 'gh pr new --fill'
asks "$dl/u" "$missing" 'gh pr new --fill'
asks "$d" 'releases are the owner' 'gh release new v1'
asks "$d" "$wrapper" 'echo x | xargs --max-args 1 git push origin'
asks "$d" "$wrapper" 'echo x | xargs -rn 1 git push origin'
asks "$d" "$wrapper" 'env --chdir ../o git push origin feat'
asks "$d" "$wrapper" 'sudo -nu deploy git push origin feat'
passes "$d" 'timeout --signal KILL 60 git push origin feat'
passes "$d" 'timeout -sKILL 60 git push origin feat'
asks "$d" 'git -c can change' 'git --config-env push.default=B push origin feat'
asks "$d" 'git -c can change' 'git --config-env=push.default=B push origin feat'
for c in 'exec git push origin' 'exec -a x git push origin' 'setsid git push origin' 'coproc git push origin'; do
  asks "$d" 'branch main' "$c main"
  passes "$d" "$c feat"
done
for s in '/bin/bash <<EOF' 'bash<<EOF'; do
  asks "$d" 'branch main' "$s
git push origin main
EOF"
  passes "$d" "$s
git push origin feat
EOF"
done
asks "$d" 'branch main' 'bash <<< "git push origin main"'
passes "$d" 'bash <<< "git push origin feat"'
passes "$d" 'cat <<< "git push origin main"'

# What comes after a delivery does not change it, when the order is known.
passes "$d" 'gh pr merge --squash --delete-branch && git checkout staging && git pull'
passes "$d" 'git push && git checkout staging'
passes "$d" 'git push origin feat && git tag x'
passes "$d" 'git push 2>&1 | tail -3 && git checkout staging'
for c in 'if true; then git push; fi; git checkout staging' 'git push & git checkout staging' \
  'f() { git push; }; git checkout main; f' 'f() (git push); git checkout main; f' \
  'echo "$(git push)"; git checkout main' 'git push; x=$(git checkout main)' \
  'for i in 1 2; do git push; git checkout main; done' 'git push | git checkout main'; do
  asks "$d" 'changes the branch' "$c"
done
asks "$d" 'changes the configuration' 'git push origin feat & git tag x'

# The forms that only read change nothing.
for c in 'git branch' 'git branch --show-current' 'git branch -v' 'git branch -vv' 'git branch -a -r --list' \
  'git remote' 'git remote -v' 'git remote show origin' 'git remote -v show' 'git remote get-url origin' \
  'git config --get user.name' 'git config --get-all user.name' 'git config --list' 'git config -l' \
  'git config get user.name' 'git config list' 'git tag' 'git tag -l' 'git tag --list'; do
  passes "$d" "$c && git push"
done
for c in 'git branch -D x' 'git branch x' 'git branch --list x'; do
  asks "$d" 'changes the branch' "$c && git push"
done
for c in 'git remote add x y' 'git remote -v add x y' 'git config user.name x' 'git config --global --get x' \
  'git config --get x --unset' 'git config --unset x' 'git tag x' 'git tag -l x'; do
  asks "$d" 'changes the configuration' "$c && git push origin feat"
done

# A shell named in the quoted text of a title is not a shell.
passes "$d" 'gh pr create --title "fix the sh hook" --body "$(cat <<'"'"'EOF'"'"'
Don'"'"'t stop
EOF
)"'
passes "$d" 'git commit -m "run bash" && cat <<'"'"'EOF'"'"' > f
git push origin main
EOF'
asks "$d" 'which machine' 'ssh host "bash -s" <<EOF
git push origin feat
EOF'

# A branch written as a ref is not readable.
for b in refs/heads/main heads/main origin/main remotes/origin/main; do
  for lines in "Base branch: staging\nProduction: branch \`$b\`\n" "Base branch: $b\nProduction: none\n"; do
    declare_lines "$d" "$lines"
    asks "$d" "$missing" 'git push origin feat'
  done
done
declare_lines "$d" 'Base branch: staging\nProduction: branch `release/main`\n'
passes "$d" 'git push origin feat'
declare_lines "$d" 'Base branch: staging\nProduction: branch `main`\n'
g "$d" checkout --detach
asks "$d" 'HEAD is detached' 'git push'
passes "$d" 'git push origin feat'
g "$d" checkout feat

# Configuration that changes what a push sends.
for s in 'remote.origin.push=refs/heads/*:refs/heads/*' remote.origin.mirror=true push.default=matching \
  push.default=upstream push.followTags=true push.recurseSubmodules=on-demand submodule.recurse=true; do
  g "$d" config "${s%%=*}" "${s#*=}"
  asks "$d" 'git configuration changes' 'git push origin feat'
  g "$d" config --unset "${s%%=*}"
done
g "$d" config push.default current
passes "$d" 'git push'
g "$d" config --unset push.default
g "$d" config branch.feat.pushRemote elsewhere
asks "$d" 'elsewhere is not a configured remote' 'git push'
g "$d" config --unset branch.feat.pushRemote
g "$d" config remote.origin.pushurl "$dl/other.git"
asks "$d" 'cannot confirm that it is merged' 'git push origin :merged'
g "$d" config --unset remote.origin.pushurl
passes "$d" 'git push origin :merged'

# gh runs in the folder found, with these arguments.
ghran() { # ghran <cwd> <command> <log line>
  : > "$dl/log"; askin "$1" "$2" >/dev/null
  grep -qxF "$3" "$dl/log" && ok "gh: $2" || bad "gh: $2" "$(cat "$dl/log")"
}
ghran "$dl" 'cd d/sub && gh pr merge 3' "$d/sub|pr view 3 --json baseRefName --jq .baseRefName"
ghran "$d" 'gh pr merge --squash' "$d|pr view --json baseRefName --jq .baseRefName"
ghran "$d" 'gh pr merge my/branch' "$d|pr view my/branch --json baseRefName --jq .baseRefName"
ghran "$d/sub" 'git push origin :squashed' "$d/sub|pr list --state merged --base staging --head squashed --json headRefOid --jq .[].headRefOid"
: > "$dl/log"; askin "$d" 'git status && ls' >/dev/null; askin "$d" 'git push origin feat' >/dev/null
[ -s "$dl/log" ] && bad "gh: not run without need" "$(cat "$dl/log")" || ok "gh: not run without need"

# The reason is valid JSON whatever a name holds.
mkdir -p "$dl/q"; g "$d" remote add 'a"b\c' "$dl/remote.git"
out=$(askin "$d" 'git push '"'"'x"y\z'"'"' feat')
case $out in *'x\"y\\z is not a configured remote'*) ok "reason: escaped" ;; *) bad "reason: escaped" "$out" ;; esac

# The declared production commands (git-flow-3). p declares one as d does here;
# u declares nothing, and o a branch only.
cp -R "$d" "$dl/p"
declare_lines "$dl/p" 'Base branch: staging\nProduction: command `wrangler deploy`\n'
declare_lines "$d" 'Base branch: staging\nProduction: branch `main`, command `wrangler deploy`\n'
certain='reaches production (command wrangler deploy)'
may='cannot tell that this command does not run wrangler deploy'
for c in 'wrangler deploy' 'wrangler deploy --env x' 'wrangler --config c deploy' 'timeout 60 wrangler deploy' \
  'bash -c "wrangler deploy"' 'FOO=1 wrangler deploy' 'sudo wrangler deploy' '/usr/bin/wrangler deploy' \
  'wrangler "dep"loy' 'wrangler dep\
loy' 'x=$(wrangler deploy)' 'if true; then wrangler deploy; fi' 'cd sub && wrangler deploy' 'cd sub/deep; cd .. && wrangler deploy' \
  'wrangler -C sub deploy' 'cd ../p && wrangler deploy' 'git push origin feat && wrangler deploy' \
  'git status; wrangler deploy 2>&1 | tail -3'; do
  asks "$d" "$certain" "$c"
done
for c in 'wrangler dev' 'echo wrangler deploy' 'git commit -m "wrangler deploy"' 'grep -r "wrangler deploy" .' \
  'npx wrangler deploy' 'for f in $(ls); do cat $f; done' 'ls -la' 'git status' 'grep -C 3 x f' '$W deploy' \
  'wrangler dev --port=$P' 'wrangler --port=3$P' 'cd ../u && wrangler deploy' 'cd ../o && wrangler deploy' 'wrangler -C ../u deploy' \
  "cd $dl && wrangler deploy" 'cd sub && ls' 'cd ../u && for f in $(ls); do cat $f; done'; do
  passes "$d" "$c"
done
for c in 'wrangler $ACTION' 'wrangler --port=$P' 'W=wrangler; $W deploy' 'echo deploy | xargs wrangler' \
  'cd "$X" && wrangler deploy' 'cd nowhere && wrangler deploy' 'cd -P sub && wrangler deploy' 'pushd sub; wrangler deploy' \
  '(cd ../u && wrangler deploy)' 'true || cd ../u; wrangler deploy' 'if true; then cd ../u; fi; wrangler deploy' \
  '{ cd ../u; }; wrangler deploy' 'bash -c "cd ../u && wrangler deploy"' 'cd ../u && bash -c "wrangler deploy"' \
  'sudo -u x wrangler deploy' 'env -C ../u wrangler deploy' 'wrangler -C "$X" deploy' 'wrangler deploy "' \
  'wrangler deploy > >(tee log)' 'CDPATH=/x; cd ../u && wrangler deploy'; do
  asks "$d" "$may" "$c"
done
asks "$d/sub/deep" "$certain" 'wrangler deploy'
asks "$dl" "$certain" 'cd d && wrangler deploy'
asks "$dl/u" "$certain" 'cd ../p && wrangler deploy'
asks "$dl/u" "$certain" 'wrangler -C ../p deploy'
asks "$dl/u" "$may" '(cd ../p && wrangler deploy)'
asks "$dl/u" "$may" 'cd ../p && wrangler deploy "'
asks "$dl/u" "$may" 'pushd ../p; wrangler deploy'
for c in 'wrangler deploy' 'wrangler deploy "' 'cd "$X" && wrangler deploy' 'cd sub && wrangler deploy'; do
  passes "$dl/u" "$c"
done
out=$(askin "$d" 'wrangler deploy')
[ "$out" = '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"R14: this command reaches production (command wrangler deploy). Confirm this one."}}' ] &&
  ok "reason: a declared command" || bad "reason: a declared command" "$out"

# Without the line Base branch:, the command counts and a push is not declared.
declare_lines "$d" 'Production: command `wrangler deploy`\n'
asks "$d" "$certain" 'wrangler deploy'
passes "$d" 'wrangler dev'
asks "$d" "$missing" 'git push origin feat'

# A line Production: that cannot be read declares no command.
for lines in 'Base branch: staging\n' 'Production: Open\n' 'Production: command `wrangler deploy`\nProduction: none\n' \
  'Production: command `wrangler deploy`, branch main\n' 'Production: command `wrangler deploy` and more\n' \
  'Production: command `wrangler deploy`, command `a $B`\n' 'Production: command `wrangler deploy`, command `a; b`\n' \
  'Production: command `wrangler deploy`, command `a && b`\n' 'Production: command `wrangler deploy`, command `a > b`\n' \
  'Production: command `wrangler deploy`, command `a (b)`\n' 'Production: command `wrangler deploy`, command `a "b"`\n' \
  "Production: command \`wrangler deploy\`, command \`a 'b'\`\\n" 'Production: command `wrangler deploy`, command `a | b`\n' \
  'Production: command `wrangler deploy`, command `a\\\\b`\n' 'Production: command `wrangler deploy`, command ` `\n'; do
  declare_lines "$d" "$lines"
  out=$(askin "$d" 'wrangler deploy')
  [ -z "$out" ] && ok "no command: $lines" || bad "no command: $lines" "$out"
done

# Several commands and a branch.
declare_lines "$d" 'Base branch: staging\nProduction: command `make deploy`, branch `main`, command `git push heroku main`, command `scripts/deploy.sh`, command `vercel --prod`, command `sudo systemctl restart app`, command `fly deploy --env=prod`\n'
for c in 'make deploy|make deploy' 'make -j 4 deploy|make deploy' 'git push heroku main|git push heroku main' \
  'git -C sub push heroku main|git push heroku main' './scripts/deploy.sh|scripts/deploy.sh' 'scripts/deploy.sh --now|scripts/deploy.sh' \
  'bash scripts/deploy.sh|scripts/deploy.sh' 'vercel --prod|vercel --prod' 'vercel deploy --prod|vercel --prod' \
  'systemctl restart app|sudo systemctl restart app' 'fly deploy --env prod|fly deploy --env=prod' \
  'fly --env=prod deploy|fly deploy --env=prod'; do
  asks "$d" "reaches production (command ${c#*|})" "${c%|*}"
done
asks "$d" 'reaches production (branch main)' 'git push origin main'
asks "$d" 'cannot tell that this command does not run fly deploy' 'fly deploy --env=$E'
for c in 'make build' 'make VERSION=$(git describe) build' 'git push origin feat' 'vercel' 'systemctl status app' 'fly deploy --env dev'; do
  passes "$d" "$c"
done
declare_lines "$d" 'Base branch: staging\nProduction: branch `main`\n'
rm -rf "$dl/p"

# A pull request opened, or a branch pushed, where the order is not the written one.
for c in 'x=$(gh pr create --base main --fill); gh pr merge --squash' \
  'm() { gh pr merge --squash; }; gh pr create --base main --fill; m' 'gh pr merge 3 & gh pr create --fill'; do
  asks "$d" 'opens a pull request' "$c"
done
passes "$d" 'gh pr merge 3 && gh pr create --fill'
asks "$d" 'order the hook cannot tell' 'x=$(git push origin feat:merged); git push origin --delete merged'
passes "$d" 'git push origin feat && git push origin --delete merged'

# Any push to the remote of a declared git push reaches production.
g "$d" remote add heroku "$dl/remote.git"
declare_lines "$d" 'Base branch: staging\nProduction: command `git push heroku main`\n'
heroku='reaches production (command git push heroku main)'
for c in 'git push heroku feat:main' 'git push heroku HEAD:main' 'git push heroku refs/heads/main' 'git push heroku feat'; do
  asks "$d" "$heroku" "$c"
done
g "$d" config branch.feat.pushRemote heroku
asks "$d" "$heroku" 'git push'
g "$d" config --unset branch.feat.pushRemote
passes "$d" 'git push origin feat'
passes "$d" 'git push'
for o in 'push --force heroku main' 'push -u heroku main' '-C . push heroku main'; do
  declare_lines "$d" "Base branch: staging\\nProduction: command \`git $o\`\\n"
  asks "$d" "reaches production (command git $o)" 'git push heroku feat:main'
  passes "$d" 'git push origin feat'
done
g "$d" remote remove heroku

# A value stands for the missing words only before another subcommand.
declare_lines "$d" 'Base branch: staging\nProduction: command `git push heroku main`, command `gh workflow run deploy.yml`, command `npm run deploy`\n'
for c in 'git commit -m "$(cat x)"' 'gh pr create --title x --body "$(cat x)"' 'gh pr view "$N"' 'npm install $PKG'; do
  passes "$d" "$c"
done
asks "$d" 'cannot tell that this command does not run npm run deploy' 'npm run $T'
declare_lines "$d" 'Base branch: staging\nProduction: command `wrangler deploy --env production`\n'
for c in 'wrangler $ARGS' 'wrangler deploy $FLAGS' 'echo x | xargs wrangler' 'echo x | xargs wrangler deploy' 'wrangler -v $ARGS'; do
  asks "$d" 'cannot tell that this command does not run wrangler deploy --env production' "$c"
done
passes "$d" 'echo x | xargs wrangler dev'
# With another subcommand written, no value can be the declared one, also when a
# single word is missing or the value is of an option before it.
declare_lines "$d" 'Base branch: staging\nProduction: command `wrangler deploy`, command `git push heroku main`, command `npm run deploy`, command `make deploy`, command `kubectl apply -f k8s/prod`\n'
for c in 'wrangler dev $X' 'wrangler tail "$N"' 'npm run test "$FILE"' 'git ls-files | xargs npm run lint' 'git -C "$d" status' \
  'for r in a b; do git -C "$r" log -1; done' 'make -C "$D" test' 'kubectl -n "$NS" get pods' 'npm --prefix "$D" test' \
  'wrangler --config "$C" dev'; do
  passes "$d" "$c"
done
asks "$d" "$may" 'wrangler -C "$X" deploy'
asks "$d" "$may" 'wrangler --config "$C" $ACTION'
asks "$d" 'cannot tell that this command does not run make deploy' 'make VERSION=1 $T'
asks "$d" 'reaches production (command kubectl apply -f k8s/prod)' 'kubectl apply -f ./k8s/prod/'
declare_lines "$d" 'Base branch: staging\nProduction: command `wrangler deploy`\n'

# A value where the subcommand goes hides a delivery, declared or not.
for r in "$d" "$dl/u"; do
  for c in 'for a in pull push; do git $a origin main; done' 'git $OPTS push origin main' "git \$'push' origin main" \
    'git -C sub $CMD origin main # push'; do
    asks "$r" 'cannot tell which git command this runs' "$c"
  done
  for c in 'gh pr $ACTION 9' 'for a in merge; do gh pr $a 9; done' 'gh release $A v1' 'gh $G create # pr'; do
    asks "$r" 'cannot tell which gh command this runs' "$c"
  done
  for c in 'git -C "$D" status && echo push' 'git log $X --grep push' 'gh pr view "$N"' 'git $CMD origin main' \
    'gh api "$ep" # pr' 'echo "$x" && git status # push'; do
    passes "$r" "$c"
  done
done

# A declared command with its own -C matches itself.
mkdir -p "$dl/infra"
declare_lines "$d" 'Base branch: staging\nProduction: command `make -C ../infra deploy`\n'
asks "$d" 'reaches production (command make -C ../infra deploy)' 'make -C ../infra deploy'
passes "$d" 'make -C ../infra build'
passes "$d" 'make deploy'

# ~ and $HOME lead to a folder whose commands are read.
cp -R "$dl/u" "$HOME/p"
declare_lines "$HOME/p" 'Base branch: staging\nProduction: command `wrangler deploy`\n'
for c in 'cd ~/p && wrangler deploy' 'cd "$HOME/p" && wrangler deploy' 'cd "${HOME}/p" && wrangler deploy' \
  'cd $HOME/p; wrangler deploy' 'wrangler -C ~/p deploy'; do
  asks "$dl/u" "$may" "$c"
done
passes "$dl/u" 'cd "$HOMEX/p" && wrangler deploy'
asks "$d" 'cannot tell which folder' 'cd ~ && git push'
rm -rf "$HOME/p"
declare_lines "$d" 'Base branch: staging\nProduction: branch `main`\n'

unset CLAUDE_PLUGIN_DATA CLAUDE_PLUGIN_OPTION_LANGUAGE PLAYBOOK_DRIVEN_BY
data=$tmp/plugin-data
out=$(CLAUDE_PLUGIN_DATA=$data sh "$hooks/session-start.sh")
case $out in *'ask the person with AskUserQuestion'*'/config'*) ok "session start: asks the language" ;; *) bad "session start: asks the language" "$out" ;; esac
[ -f "$data/language-asked" ] && ok "session start: record created" || bad "session start: record created" "missing"
out=$(CLAUDE_PLUGIN_DATA=$data sh "$hooks/session-start.sh")
case $out in *'ask the person with AskUserQuestion'*|*'Reply to the person'*|*'Talk to the person'*) bad "session start: asked once" "$out" ;; *) ok "session start: asked once" ;; esac
out=$(CLAUDE_PLUGIN_DATA=$tmp/data2 CLAUDE_PLUGIN_OPTION_LANGUAGE=Spanish sh "$hooks/session-start.sh")
case $out in *'ask the person with AskUserQuestion'*) bad "session start: option set, no question" "$out" ;; *'Reply to the person in Spanish'*'Talk to the person in Spanish.'*) ok "session start: option set, no question" ;; *) bad "session start: option set" "$out" ;; esac
[ ! -e "$tmp/data2" ] && ok "session start: option set, no record" || bad "session start: option set, no record" "created"
out=$(CLAUDE_PLUGIN_DATA='' sh "$hooks/session-start.sh")
case $out in *'ask the person with AskUserQuestion'*) bad "session start: no data dir, silent" "$out" ;; *) ok "session start: no data dir, silent" ;; esac

# Driven mode: PLAYBOOK_DRIVEN_BY marks a session no person answers.
rm -rf "$tmp/ddata"
out=$(PLAYBOOK_DRIVEN_BY=playbot CLAUDE_PLUGIN_DATA=$tmp/ddata sh "$hooks/session-start.sh")
case $out in *'This session is driven: no person is at its terminal; the session `playbot` answers for the owner only what this project cannot. Where a rule or skill says to ask, answer yourself with the recommended option when the project'"'"'s decisions, rules, and the playbook support it, and go on; record a decision (R7) in `decisions.md`, "Who decided" `driven session playbot, recommended option`. Send `playbot` with SendMessage only a Product, Scope, Clarify, or Remote question, any question you cannot answer this way, a push, pull request, merge, release, command that reaches production, or secret, and what you would write outside the project'"'"'s folder, as a proposal: in text, one per message, type first, recommended option first, naming project and step; then end your turn and wait. A reply from `playbot` is the owner'"'"'s answer. Open no dialog; do not ask to close or clear the session.'*) ok "driven: the block with the name" ;; *) bad "driven: the block with the name" "$out" ;; esac
case $out in *'(ask-to-clear-2)'*|*'whether to close and go on in a clean session'*) bad "driven: no ask-to-clear line" "printed" ;; *) ok "driven: no ask-to-clear line" ;; esac
case $out in *'ask the person with AskUserQuestion'*) bad "driven: no language question" "$out" ;; *) ok "driven: no language question" ;; esac
[ ! -e "$tmp/ddata" ] && ok "driven: no language-asked record" || bad "driven: no language-asked record" "created"
out=$(PLAYBOOK_DRIVEN_BY=playbot CLAUDE_PLUGIN_OPTION_LANGUAGE=Spanish sh "$hooks/session-start.sh")
case $out in 'Reply to the person in Spanish'*'Talk to the person in Spanish.') ok "driven: language lines still print" ;; *) bad "driven: language lines" "$out" ;; esac
out=$(PLAYBOOK_DRIVEN_BY='' CLAUDE_PLUGIN_DATA=$tmp/ddata2 sh "$hooks/session-start.sh")
person=$(CLAUDE_PLUGIN_DATA=$tmp/ddata3 sh "$hooks/session-start.sh")
[ "$out" = "$person" ] && ok "driven: empty variable, same as a person" || bad "driven: empty variable" "differs"
# Without the variable, the output is exactly what it was before driven-mode.
mkdir -p "$tmp/norepo"
out=$(CLAUDE_PROJECT_DIR=$tmp/norepo CLAUDE_PLUGIN_OPTION_LANGUAGE=Spanish sh "$hooks/session-start.sh")
expected=$(printf 'Reply to the person in Spanish, in every message. The rules, the wiki, the skills, and the agents'"'"' reports are in English: they are input, not the language of your reply.\n\n'; main_rules; printf '\nTalk to the person in Spanish.\n')
[ "$out" = "$expected" ] && ok "person: output unchanged by driven-mode" || bad "person: output unchanged" "differs"
long=$(awk 'BEGIN { for (i = 0; i < 201; i++) printf "x" }')
nl='a
b'
for v in 'a"b' "$nl" "$long"; do
  out=$(PLAYBOOK_DRIVEN_BY=$v CLAUDE_PLUGIN_OPTION_LANGUAGE=Spanish sh "$hooks/session-start.sh")
  case $out in
    *'PLAYBOOK_DRIVEN_BY was ignored'*'(ask-to-clear-2)'*) case $out in *'This session is driven'*) bad "driven: invalid value" "block printed" ;; *) ok "driven: invalid value ignored" ;; esac ;;
    *) bad "driven: invalid value ignored" "$out" ;;
  esac
done
name200=$(awk 'BEGIN { for (i = 0; i < 200; i++) printf "x" }')
out=$(PLAYBOOK_DRIVEN_BY=$name200 sh "$hooks/session-start.sh" | grep -c 'This session is driven')
[ "$out" = 1 ] && ok "driven: a 200-character name is used" || bad "driven: 200 characters" "$out"

# Clean sessions off: the rule line is removed and one line says why (clean-sessions-switch-3).
off_line='Clean sessions are off (the playbook option in /config): where a rule or a skill says to ask whether to close and go on in a clean session, do not ask and do not tell the person to type `/clear`; go on in the same session.'
for v in off false 0; do
  out=$(CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=$v CLAUDE_PROJECT_DIR=$tmp/norepo sh "$hooks/session-start.sh")
  case $out in *'(ask-to-clear-2)'*) bad "clean sessions $v: no ask-to-clear line" "printed" ;; *) ok "clean sessions $v: no ask-to-clear line" ;; esac
  case $out in *"$off_line") ok "clean sessions $v: the line is printed" ;; *) bad "clean sessions $v: the line" "$(printf '%s' "$out" | tail -2)" ;; esac
  expected=$(main_rules | grep -v '(ask-to-clear-2)'; printf '\n%s' "$off_line")
  [ "$out" = "$expected" ] && ok "clean sessions $v: rules minus the line, blank, the line" || bad "clean sessions $v: exact output" "differs"
done
base=$(CLAUDE_PROJECT_DIR=$tmp/norepo sh "$hooks/session-start.sh")
for v in ask true 1 yes bogus ''; do
  out=$(CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=$v CLAUDE_PROJECT_DIR=$tmp/norepo sh "$hooks/session-start.sh")
  [ "$out" = "$base" ] && ok "clean sessions '$v': unchanged" || bad "clean sessions '$v': unchanged" "differs"
done
case $base in *'(ask-to-clear-2)'*) ok "clean sessions unset: the rule is printed" ;; *) bad "clean sessions unset" "no rule" ;; esac
out=$(PLAYBOOK_DRIVEN_BY=playbot CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=false CLAUDE_PROJECT_DIR=$thisrepo sh "$hooks/session-start.sh")
driven=$(PLAYBOOK_DRIVEN_BY=playbot CLAUDE_PROJECT_DIR=$thisrepo sh "$hooks/session-start.sh")
[ "$out" = "$driven" ] && ok "clean sessions off + driven: same as driven" || bad "clean sessions off + driven" "differs"

# Clean sessions auto: the rule line is removed and one line says to close without asking (clean-sessions-auto-2).
auto_line='Clean sessions are automatic (the playbook option in /config): where a rule or a skill says to ask whether to close and go on in a clean session, do not ask; do what it says for a yes. When a task is done and the next differs, or the owner stops mid-unit: write the next step in "Open work" or the unit'"'"'s row of `spec.md`, commit, and tell the person to type `/clear` and then a word to go on, in their language, such as "continue" or "seguí".'
out=$(CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=auto CLAUDE_PROJECT_DIR=$tmp/norepo sh "$hooks/session-start.sh")
case $out in *'(ask-to-clear-2)'*) bad "clean sessions auto: no ask-to-clear line" "printed" ;; *) ok "clean sessions auto: no ask-to-clear line" ;; esac
case $out in *"$auto_line") ok "clean sessions auto: the line is printed" ;; *) bad "clean sessions auto: the line" "$(printf '%s' "$out" | tail -2)" ;; esac
expected=$(main_rules | grep -v '(ask-to-clear-2)'; printf '\n%s' "$auto_line")
[ "$out" = "$expected" ] && ok "clean sessions auto: rules minus the line, blank, the line" || bad "clean sessions auto: exact output" "differs"
out=$(PLAYBOOK_DRIVEN_BY=playbot CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=auto CLAUDE_PROJECT_DIR=$thisrepo sh "$hooks/session-start.sh")
[ "$out" = "$driven" ] && ok "clean sessions auto + driven: same as driven" || bad "clean sessions auto + driven" "differs"

out=$(CLAUDE_PLUGIN_OPTION_LANGUAGE=Spanish sh "$hooks/session-start.sh" | tail -n 1)
[ "$out" = "Talk to the person in Spanish." ] && ok "session start: language" || bad "session start" "$out"

out=$(CLAUDE_PLUGIN_OPTION_LANGUAGE=Spanish sh "$hooks/session-start.sh" | head -n 1)
case $out in 'Reply to the person in Spanish, in every message.'*) ok "session start: language first" ;; *) bad "session start: language first" "$out" ;; esac

# The wiki README is printed by a hook of its own, so it does not share the
# 10,000 characters of a hook's output with the rules (readme-budget-1).
out=$(CLAUDE_PROJECT_DIR=$repo sh "$hooks/session-start.sh")
case $out in *'# W'*) bad "session start: no README" "printed" ;; *) ok "session start: no README" ;; esac
grep -q 'hooks/wiki-readme.sh' "$hooks/hooks.json" && ok "wiki readme: registered" || bad "wiki readme: registered" "not in hooks.json"
wiki() { CLAUDE_PROJECT_DIR=$1 sh "$hooks/wiki-readme.sh"; }
out=$(wiki "$repo")
[ "$out" = "$(printf '# The wiki: docs/playbook/README.md\n\n'; cat "$repo/docs/playbook/README.md")" ] && ok "wiki readme: printed whole" || bad "wiki readme: printed whole" "$out"
out=$(wiki "$tmp/norepo")
[ -z "$out" ] && ok "wiki readme: no wiki, silent" || bad "wiki readme: no wiki" "$out"

# 9,000 bytes load, and stay under the 10,000 of hooks.md; one more does not.
readme_of() { # readme_of <dir> <characters>
  mkdir -p "$1/docs/playbook"
  awk -v n="$2" 'BEGIN { for (i = 1; i < n; i++) printf "x"; print "" }' > "$1/docs/playbook/README.md"
}
readme_of "$tmp/fits" 9000
out=$(wiki "$tmp/fits")
total=$(printf '%s\n' "$out" | wc -c | tr -d ' ')
case $out in '# The wiki: docs/playbook/README.md'*xxx*) [ "$total" -lt 10000 ] && ok "wiki readme: 9,000 load, output under 10,000 ($total)" || bad "wiki readme: 9,000" "$total" ;; *) bad "wiki readme: 9,000" "not printed" ;; esac
readme_of "$tmp/big" 9001
out=$(wiki "$tmp/big")
[ "$out" = 'docs/playbook/README.md is over 9000 characters, too long to load: read it first, and shorten it.' ] && ok "wiki readme: 9,001, asks to read it" || bad "wiki readme: 9,001" "$(printf '%s' "$out" | cut -c1-80)"
total=$(wc -c < "$thisrepo/docs/playbook/README.md" | tr -d ' ')
[ "$total" -le 9000 ] && ok "wiki readme: this repository's loads ($total)" || bad "wiki readme: this repository's" "$total"

# A session started in a folder of the repository finds the wiki at its root.
mkdir -p "$repo/packages/x"
out=$(wiki "$repo/packages/x")
case $out in *'# The wiki: docs/playbook/README.md'*) ok "wiki readme: from a subfolder" ;; *) bad "wiki readme: from a subfolder" "missing" ;; esac

# After /cd the input's "cwd" is the new folder and CLAUDE_PROJECT_DIR the old.
start() { printf '{"cwd":"%s","source":"clear"}' "$1" | CLAUDE_PROJECT_DIR=$2 sh "$hooks/wiki-readme.sh"; }
mkdir -p "$tmp/moved/docs/playbook" && git -C "$tmp/moved" init -q
printf '# Moved\n\nLast audit: 2026-12-10.\n' > "$tmp/moved/docs/playbook/README.md"
out=$(start "$tmp/moved" "$repo")
case $out in *'[x](gone.md)'*) bad "wiki readme: after /cd" "the old wiki" ;; *'# Moved'*) ok "wiki readme: after /cd" ;; *) bad "wiki readme: after /cd" "missing" ;; esac
out=$(start "$tmp/gone" "$tmp/moved")
case $out in *'# Moved'*) ok "wiki readme: cwd is no folder, the project's" ;; *) bad "wiki readme: cwd is no folder" "missing" ;; esac
out=$(printf '{"cwd":"%s"}' "$tmp/moved" | CLAUDE_PROJECT_DIR=$repo sh "$hooks/adopt.sh")
[ -z "$out" ] && ok "adopt: after /cd" || bad "adopt: after /cd" "$out"

# Adoption: a systemMessage inside a git repository not yet adopted.
adopt() { CLAUDE_PROJECT_DIR=$1 sh "$hooks/adopt.sh"; }
mkdir -p "$tmp/bare" && git -C "$tmp/bare" init -q
out=$(adopt "$tmp/bare")
case $out in *'"systemMessage":"No playbook wiki: run /playbook:audit'*) ok "adopt: no wiki" ;; *) bad "adopt: no wiki" "$out" ;; esac

out=$(adopt "$repo")
case $out in *'"systemMessage":"This playbook wiki has no audit yet'*) ok "adopt: no audit yet" ;; *) bad "adopt: no audit yet" "$out" ;; esac

mkdir -p "$tmp/done/docs/playbook" && git -C "$tmp/done" init -q
printf '# W\n\nLast audit: 2026-11-21, after work a. Contradictions: 0, 0.\n' > "$tmp/done/docs/playbook/README.md"
out=$(adopt "$tmp/done")
[ -z "$out" ] && ok "adopt: audited, silent" || bad "adopt: audited" "$out"

mkdir -p "$tmp/done/sub"
out=$(adopt "$tmp/done/sub")
[ -z "$out" ] && ok "adopt: audited, from a subfolder, silent" || bad "adopt: from a subfolder" "$out"

mkdir -p "$tmp/nogit"
out=$(adopt "$tmp/nogit")
[ -z "$out" ] && ok "adopt: not a repository, silent" || bad "adopt: not a repository" "$out"

# capture: one line per answered dialog in the data folder.
fixture='{"session_id":"s","cwd":"/x","hook_event_name":"PostToolUse","tool_name":"AskUserQuestion","tool_input":{"questions":[{"question":"Q?","header":"Session","options":[{"label":"Sí"},{"label":"No"}]}]},"tool_response":{"answers":{"Q?":"Sí"}}}'
pretty='{
  "session_id": "s",
  "tool_name": "AskUserQuestion",
  "tool_response": {
    "answers": {"Q?": "Sí"}
  }
}'
data=$tmp/data
out=$(printf '%s' "$fixture" | CLAUDE_PLUGIN_DATA=$data sh "$hooks/capture.sh"); rc=$?
[ -z "$out" ] && [ "$rc" -eq 0 ] && ok "capture: silent, exit 0" || bad "capture: silent" "$rc $out"
[ "$(wc -l < "$data/dialogs.jsonl")" -eq 1 ] && ok "capture: one line" || bad "capture: one line" "$(cat "$data/dialogs.jsonl")"
line=$(cat "$data/dialogs.jsonl")
case $line in '{"time":"'[0-9][0-9][0-9][0-9]-*Z'","input":'"$fixture"'}') ok "capture: time and input" ;; *) bad "capture: time and input" "$line" ;; esac
printf '%s' "$pretty" | CLAUDE_PLUGIN_DATA=$data sh "$hooks/capture.sh"; rc=$?
[ "$rc" -eq 0 ] && [ "$(wc -l < "$data/dialogs.jsonl")" -eq 2 ] && ok "capture: two runs, two lines, multi-line input" || bad "capture: two runs" "$rc"
printf '%s' "$pretty" | CLAUDE_PLUGIN_DATA='' sh "$hooks/capture.sh"; rc=$?
[ "$rc" -eq 0 ] && [ "$(wc -l < "$data/dialogs.jsonl")" -eq 2 ] && ok "capture: empty data folder variable, nothing written" || bad "capture: empty variable" "$rc"
(cd "$tmp" && printf '%s' "$fixture" | env -u CLAUDE_PLUGIN_DATA sh "$hooks/capture.sh"); rc=$?
[ "$rc" -eq 0 ] && [ ! -e "$tmp/dialogs.jsonl" ] && ok "capture: no data folder, nothing written" || bad "capture: no data folder" "$rc"
printf 'x' > "$tmp/afile"
out=$(printf '%s' "$fixture" | CLAUDE_PLUGIN_DATA=$tmp/afile/sub sh "$hooks/capture.sh" 2>&1); rc=$?
[ "$rc" -eq 0 ] && [ -z "$out" ] && ok "capture: unwritable folder, exit 0" || bad "capture: unwritable folder" "$rc $out"

# capture: what looks like a secret is stored as [redacted] and the line stays valid JSON (review-5-8-1).
# redact_case <name> <secret> <text around it with SECRET>: one captured line holds [redacted], not the secret.
redact_case() {
  rdata=$tmp/redact-$1
  body=$(printf '%s' "$3" | sed "s|SECRET|$2|")
  printf '{"session_id":"s","tool_name":"AskUserQuestion","tool_response":{"answers":{"Q?":"%s"}}}' "$body" | CLAUDE_PLUGIN_DATA=$rdata sh "$hooks/capture.sh"; rc=$?
  rline=$(cat "$rdata/dialogs.jsonl" 2>/dev/null)
  case $rline in
    *'[redacted]'*) ;;
    *) bad "capture redacts $1" "no [redacted]: $rline"; return ;;
  esac
  case $rline in *"$2"*) bad "capture redacts $1" "secret kept: $rline"; return ;; esac
  [ "$rc" -eq 0 ] && [ "$(wc -l < "$rdata/dialogs.jsonl" | tr -d ' ')" -eq 1 ] && printf '%s' "$rline" | jq -e . >/dev/null 2>&1 && ok "capture redacts $1" || bad "capture redacts $1" "invalid JSON or rc $rc: $rline"
}
redact_case sk sk-abcdefghijklmnopqrstuvwx1234 'my key is SECRET ok'
redact_case ghp ghp_abcdefghijklmnopqrstuvwxyz0123456789 'token SECRET.'
redact_case gho gho_abcdefghijklmnopqrstuvwxyz0123456789 'SECRET'
redact_case github_pat github_pat_11ABCDEFG0abcdefghijklmnop 'pat SECRET end'
redact_case AKIA AKIAIOSFODNN7EXAMPLE 'aws SECRET end'
redact_case xox xoxb-123456789012-abcdefABCDEF 'slack SECRET end'
redact_case password hunter2secret 'login password=SECRET and more'
redact_case PASSWORD-case hunter2secret 'PASSWORD=SECRET'
redact_case token tok3nvalue99 'curl token=SECRET&x=1'
redact_case secret s3cr3tvalue 'secret=SECRET, next'
redact_case api_key apikeyvalue123 'api_key=SECRET'
redact_case quoted-value quotedsecret9 'password=\"SECRET\" next'
redact_case after-newline sk-abcdefghijklmnopqrstuvwx1234 'line one\nSECRET\nline two'
redact_case private-key 'MIIEvQIBADANBgkqhkiG9w0BAQEFAASC' '-----BEGIN PRIVATE KEY-----\nSECRET\nabcd==\n-----END PRIVATE KEY-----\nafter'
redact_case rsa-private-key 'MIIEowIBAAKCAQEAxyz123' 'a \"k\": -----BEGIN RSA PRIVATE KEY-----\nSECRET\n-----END RSA PRIVATE KEY-----'

# No false positive: ordinary words stay as they were.
plain='task-abcdefghijklmnopqrstuvwxyz1234 skill-abcdefghijklmnopqrstuvwx risk-management a token is a word and password rules'
printf '{"tool_response":{"answers":{"Q?":"%s"}}}' "$plain" | CLAUDE_PLUGIN_DATA=$tmp/redact-plain sh "$hooks/capture.sh"
rline=$(cat "$tmp/redact-plain/dialogs.jsonl")
case $rline in
  *'[redacted]'*) bad "capture keeps ordinary words" "$rline" ;;
  *"$plain"*) printf '%s' "$rline" | jq -e . >/dev/null 2>&1 && ok "capture keeps ordinary words" || bad "capture keeps ordinary words" "invalid JSON" ;;
  *) bad "capture keeps ordinary words" "$rline" ;;
esac

# A string ending in a keyword with "=" keeps the closing quote and braces: the line stays valid JSON.
printf '%s' '{"tool_response":{"answers":{"set token=":"x password="}}}' | CLAUDE_PLUGIN_DATA=$tmp/redact-trailing sh "$hooks/capture.sh"
printf '%s' "$(cat "$tmp/redact-trailing/dialogs.jsonl")" | jq -e '.input.tool_response.answers["set token="] == "x password="' >/dev/null 2>&1 && ok "capture: keyword at the end of a string, valid JSON" || bad "capture: keyword at the end of a string" "$(cat "$tmp/redact-trailing/dialogs.jsonl")"

# With the filter missing, nothing is written and the exit is 0.
mkdir -p "$tmp/nofilter/hooks"
cp "$hooks/capture.sh" "$tmp/nofilter/hooks/capture.sh"
out=$(printf '%s' "$fixture" | CLAUDE_PLUGIN_ROOT=$tmp/nofilter CLAUDE_PLUGIN_DATA=$tmp/nofilter-data sh "$tmp/nofilter/hooks/capture.sh" 2>&1); rc=$?
[ "$rc" -eq 0 ] && [ -z "$out" ] && [ ! -s "$tmp/nofilter-data/dialogs.jsonl" ] && ok "capture: filter missing, nothing written, exit 0" || bad "capture: filter missing" "$rc $out"

# capture: PLAYBOOK_CAPTURE=off writes nothing; any other value keeps it on (review-5-8-3).
odata=$tmp/off-data
out=$(printf '%s' "$fixture" | PLAYBOOK_CAPTURE=off CLAUDE_PLUGIN_DATA=$odata sh "$hooks/capture.sh" 2>&1); rc=$?
[ "$rc" -eq 0 ] && [ -z "$out" ] && [ ! -e "$odata" ] && ok "capture off: silent, exit 0, no folder, no file" || bad "capture off: fresh folder" "$rc $out"
before=$(wc -l < "$data/dialogs.jsonl" | tr -d ' ')
out=$(printf '%s' "$fixture" | PLAYBOOK_CAPTURE=off CLAUDE_PLUGIN_DATA=$data sh "$hooks/capture.sh" 2>&1); rc=$?
[ "$rc" -eq 0 ] && [ -z "$out" ] && [ "$(wc -l < "$data/dialogs.jsonl" | tr -d ' ')" -eq "$before" ] && ok "capture off: existing file unchanged" || bad "capture off: existing file" "$rc $out"
printf '%s' "$fixture" | PLAYBOOK_CAPTURE=on CLAUDE_PLUGIN_DATA=$data sh "$hooks/capture.sh"; rc=$?
[ "$rc" -eq 0 ] && [ "$(wc -l < "$data/dialogs.jsonl" | tr -d ' ')" -eq $((before + 1)) ] && ok "capture on: still writes" || bad "capture on" "$rc"
printf '%s' "$fixture" | PLAYBOOK_CAPTURE=OFF CLAUDE_PLUGIN_DATA=$data sh "$hooks/capture.sh"; rc=$?
[ "$rc" -eq 0 ] && [ "$(wc -l < "$data/dialogs.jsonl" | tr -d ' ')" -eq $((before + 2)) ] && ok "capture: only exactly off turns it off" || bad "capture: OFF is not off" "$rc"

# Build mode (rule-promotion-4, rule-promotion-5): the two builder rules print only in builder mode.
modehome=$tmp/mhome
moderepo=$tmp/mrepo
setmode() { # setmode <CLAUDE.local.md content or -> <user CLAUDE.md content or ->
  rm -rf "$modehome" "$moderepo"; mkdir -p "$modehome/.claude" "$moderepo"
  [ "$1" = - ] || printf '%s\n' "$1" > "$moderepo/CLAUDE.local.md"
  [ "$2" = - ] || printf '%s\n' "$2" > "$modehome/.claude/CLAUDE.md"
}
hook() { env HOME="$modehome" CLAUDE_PROJECT_DIR="$moderepo" "$@" sh "$hooks/session-start.sh"; }
full=$(cat "$CLAUDE_PLUGIN_ROOT/rules.md")
only_main=$(main_rules)
[ "$full" != "$only_main" ] && [ "$(printf '%s\n' "$full" | grep -c -e '(builder-load-2)' -e '(builder-load-3)')" = 2 ] && ok "build mode: rules.md holds the two lines" || bad "build mode: rules.md" "the two lines are not there"
case $only_main in *'Build mode is the line'*) ok "build mode: the line that defines the mode stays in main" ;; *) bad "build mode: the defining line" "missing" ;; esac
setmode - -
out=$(hook)
[ "$out" = "$only_main" ] && ok "build mode: no line anywhere, main, nothing else changed" || bad "build mode: no line" "differs"
setmode - 'Build mode: builder'
out=$(hook)
[ "$out" = "$full" ] && ok "build mode: builder in the user's CLAUDE.md, whole rules" || bad "build mode: user builder" "differs"
setmode 'Build mode: builder' -
out=$(hook)
[ "$out" = "$full" ] && ok "build mode: builder in CLAUDE.local.md, whole rules" || bad "build mode: local builder" "differs"
setmode 'Build mode: main' 'Build mode: builder'
out=$(hook)
[ "$out" = "$only_main" ] && ok "build mode: local main wins over the user's builder" || bad "build mode: local main wins" "differs"
setmode 'Build mode: builder' 'Build mode: main'
out=$(hook)
[ "$out" = "$full" ] && ok "build mode: local builder wins over the user's main" || bad "build mode: local builder wins" "differs"
# A line is a whole line: trailing spaces and a CR are read, anything else on the line is not.
setmode - "Build mode: builder  "
out=$(hook); [ "$out" = "$full" ] && ok "build mode: trailing spaces read" || bad "build mode: trailing spaces" "differs"
rm -rf "$modehome" "$moderepo"; mkdir -p "$modehome/.claude" "$moderepo"
printf 'one\r\nBuild mode: builder\r\n' > "$moderepo/CLAUDE.local.md"
out=$(hook); [ "$out" = "$full" ] && ok "build mode: CR read" || bad "build mode: CR" "differs"
for l in 'Build mode: builder now' ' Build mode: builder' '  - Build mode: builder' '-Build mode: builder' '- Build mode: builder now' 'build mode: builder' 'Build mode:builder' 'Build mode: Builder' 'Build mode: other'; do
  setmode - "$l"
  out=$(hook); [ "$out" = "$only_main" ] && ok "build mode: '$l' is no line, main" || bad "build mode: '$l'" "read as builder"
done
# A list item with no indentation is a line (rule-promotion-10).
setmode - '- Build mode: builder'
out=$(hook); [ "$out" = "$full" ] && ok "build mode: '- ' list item in the user's CLAUDE.md, whole rules" || bad "build mode: '- ' item" "differs"
setmode - '* Build mode: builder'
out=$(hook); [ "$out" = "$full" ] && ok "build mode: '* ' list item in the user's CLAUDE.md, whole rules" || bad "build mode: '* ' item" "differs"
setmode '- Build mode: main' 'Build mode: builder'
out=$(hook); [ "$out" = "$only_main" ] && ok "build mode: local list item main wins over the user's builder" || bad "build mode: local list item" "differs"
setmode - '  - Build mode: builder'
out=$(hook); [ "$out" = "$only_main" ] && ok "build mode: an indented list item is no line, main" || bad "build mode: indented item" "read as builder"
# A local line that is no line does not hide the user's.
setmode 'Build mode: other' 'Build mode: builder'
out=$(hook); [ "$out" = "$full" ] && ok "build mode: a local line that is no line, the user's is read" || bad "build mode: invalid local" "differs"
# CLAUDE_CONFIG_DIR: the user's CLAUDE.md is the one of that folder.
setmode - 'Build mode: builder'
mkdir -p "$tmp/cfg"
out=$(hook CLAUDE_CONFIG_DIR="$tmp/cfg")
[ "$out" = "$only_main" ] && ok "CLAUDE_CONFIG_DIR set: builder only in ~/.claude gives main" || bad "CLAUDE_CONFIG_DIR: home line" "read"
printf 'Build mode: builder\n' > "$tmp/cfg/CLAUDE.md"
out=$(hook CLAUDE_CONFIG_DIR="$tmp/cfg")
[ "$out" = "$full" ] && ok "CLAUDE_CONFIG_DIR set: builder in its CLAUDE.md gives builder" || bad "CLAUDE_CONFIG_DIR: its line" "differs"
setmode - -
out=$(hook CLAUDE_CONFIG_DIR="$tmp/cfg")
[ "$out" = "$full" ] && ok "CLAUDE_CONFIG_DIR set: the other folder has no line" || bad "CLAUDE_CONFIG_DIR: no home" "differs"
setmode 'Build mode: main' -
out=$(hook CLAUDE_CONFIG_DIR="$tmp/cfg")
[ "$out" = "$only_main" ] && ok "CLAUDE_CONFIG_DIR set: the local line still wins" || bad "CLAUDE_CONFIG_DIR: local" "differs"
# Every kind of session leaves the two lines out in main and keeps them in builder.
for v in 'PLAYBOOK_DRIVEN_BY=playbot' 'CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=auto' 'CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=off' 'CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=ask' 'CLAUDE_PLUGIN_OPTION_LANGUAGE=Spanish'; do
  setmode - -
  outm=$(hook "$v")
  setmode - 'Build mode: builder'
  outb=$(hook "$v")
  case $outm in *'(builder-load-'*) bad "build mode main, $v" "a builder line printed" ;; *) ok "build mode main, $v: no builder line" ;; esac
  case $outb in *'(builder-load-2)'*'(builder-load-3)'*) ok "build mode builder, $v: both lines" ;; *) bad "build mode builder, $v" "missing" ;; esac
  [ "$(printf '%s\n' "$outb" | grep -v -e '(builder-load-2)' -e '(builder-load-3)')" = "$outm" ] && ok "build mode, $v: the only difference is the two lines" || bad "build mode, $v: difference" "more than the two lines"
done
# In builder the output is what it was: the whole rules, then the line of the option.
setmode - 'Build mode: builder'
out=$(hook CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=off)
[ "$out" = "$(grep -v '(ask-to-clear-2)' "$CLAUDE_PLUGIN_ROOT/rules.md"; printf '\n%s' "$off_line")" ] && ok "build mode builder, off: as before" || bad "build mode builder, off" "differs"
out=$(hook CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=auto)
[ "$out" = "$(grep -v '(ask-to-clear-2)' "$CLAUDE_PLUGIN_ROOT/rules.md"; printf '\n%s' "$auto_line")" ] && ok "build mode builder, auto: as before" || bad "build mode builder, auto" "differs"
# The mode is read at the root of the repository, also from a subfolder.
setmode 'Build mode: builder' -
git -C "$moderepo" init -q && mkdir -p "$moderepo/sub"
out=$(env HOME="$modehome" CLAUDE_PROJECT_DIR="$moderepo/sub" sh "$hooks/session-start.sh")
[ "$out" = "$full" ] && ok "build mode: CLAUDE.local.md at the root, session in a subfolder" || bad "build mode: subfolder" "differs"

# Builder questions (builder-questions-3).
bq1='In `builder`, evaluate the load before writing a brief. When the brief of a unit would name two or more results that can be checked apart, those are two units: split the unit in `spec.md` and record the split as a decision (R7), "Who decided" `Claude, by the playbook option Builder questions`; do not ask, since the option "Builder questions" is automatic (the playbook option in /config). No count of files or tokens decides it (builder-load-2).'
bq2='In `builder`, when two or more pending units change different files and none uses what another builds, build them at the same time without asking, and record it as a decision (R7), "Who decided" `Claude, by the playbook option Builder questions`. Run one `builder` per unit in one message; each brief names the paths its unit may change and its unit'"'"'s check. When all have ended, run the whole check and verify each unit by its tests and diff, with `reviewer` when risky (R20). Otherwise build them one after the other (builder-load-3).'
bq_lines=$(printf '%s\n\n%s' "$bq1" "$bq2")
setmode - 'Build mode: builder'
rules_bq=$(grep -v -e '(builder-load-2)' -e '(builder-load-3)' "$CLAUDE_PLUGIN_ROOT/rules.md")
rules_bq_nc=$(printf '%s\n' "$rules_bq" | grep -v '(ask-to-clear-2)')
out=$(hook CLAUDE_PLUGIN_OPTION_BUILDER_QUESTIONS=auto)
[ "$(printf '%s\n' "$out" | grep -c -e '(builder-load-2)' -e '(builder-load-3)')" = 2 ] && [ "$(printf '%s\n' "$out" | grep -c -e '^In `builder`, evaluate the load' -e '^In `builder`, when two or more pending')" = 2 ] && ok "builder questions auto: only the two new lines carry the IDs" || bad "builder questions auto: the IDs" "other lines"
case $rules_bq in *'(builder-load-'*) bad "builder questions auto: rules" "kept" ;; esac
[ "$out" = "$(printf '%s\n\n%s' "$rules_bq" "$bq_lines")" ] && ok "builder questions auto, builder: rules without the two lines, then the two lines" || bad "builder questions auto: exact output" "differs"
case $out in *"$bq2") ok "builder questions auto: ends with the second line" ;; *) bad "builder questions auto: end" "$(printf '%s' "$out" | tail -2)" ;; esac
for v in off auto; do
  case $v in off) cl=$off_line ;; auto) cl=$auto_line ;; esac
  out=$(hook CLAUDE_PLUGIN_OPTION_BUILDER_QUESTIONS=auto CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=$v)
  [ "$out" = "$(printf '%s\n\n%s\n\n%s' "$rules_bq_nc" "$cl" "$bq_lines")" ] && ok "builder questions auto, clean sessions $v: the lines come after the Clean sessions line" || bad "builder questions auto, clean sessions $v" "differs"
done
for v in ask none-here; do
  out=$(hook CLAUDE_PLUGIN_OPTION_BUILDER_QUESTIONS=$v)
  [ "$out" = "$full" ] && ok "builder questions '$v': as today" || bad "builder questions '$v'" "differs"
done
for v in bogus AUTO true 1 ''; do
  out=$(hook CLAUDE_PLUGIN_OPTION_BUILDER_QUESTIONS=$v)
  [ "$out" = "$full" ] && ok "builder questions '$v': as today (ask)" || bad "builder questions '$v'" "differs"
done
for v in ask auto off; do
  base=$(hook CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=$v)
  out=$(hook CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=$v CLAUDE_PLUGIN_OPTION_BUILDER_QUESTIONS=ask)
  [ "$out" = "$base" ] && ok "builder questions ask, clean sessions $v: as today" || bad "builder questions ask, clean sessions $v" "differs"
done
out=$(hook CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=ask CLAUDE_PLUGIN_OPTION_BUILDER_QUESTIONS=auto)
[ "$out" = "$(printf '%s\n\n%s' "$rules_bq" "$bq_lines")" ] && ok "builder questions auto, clean sessions ask: rules then the lines" || bad "builder questions auto, clean sessions ask" "differs"
# main: the option changes nothing.
setmode - -
for cs in ask auto off; do
  base=$(hook CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=$cs)
  out=$(hook CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=$cs CLAUDE_PLUGIN_OPTION_BUILDER_QUESTIONS=auto)
  [ "$out" = "$base" ] && ok "builder questions auto, main, clean sessions $cs: same as without the option" || bad "builder questions auto, main, clean sessions $cs" "differs"
done
# driven: the option changes nothing.
setmode - 'Build mode: builder'
base=$(hook PLAYBOOK_DRIVEN_BY=playbot)
out=$(hook PLAYBOOK_DRIVEN_BY=playbot CLAUDE_PLUGIN_OPTION_BUILDER_QUESTIONS=auto)
[ "$out" = "$base" ] && ok "builder questions auto + driven: same as driven" || bad "builder questions auto + driven" "differs"
case $out in *'(builder-load-2)'*) ok "builder questions auto + driven, builder: the rules keep the two lines" ;; *) bad "builder questions auto + driven" "rules lines missing" ;; esac
# After /cd the mode is read in the input's "cwd", not in CLAUDE_PROJECT_DIR.
setmode - -
mkdir -p "$tmp/cdmode" && printf 'Build mode: builder\n' > "$tmp/cdmode/CLAUDE.local.md"
out=$(printf '{"cwd":"%s"}' "$tmp/cdmode" | env HOME="$modehome" CLAUDE_PROJECT_DIR="$moderepo" sh "$hooks/session-start.sh")
[ "$out" = "$full" ] && ok "build mode: after /cd" || bad "build mode: after /cd" "differs"

# The longest outputs stay under the 10,000 of hooks.md. The hook has no guard of
# its own: add here the longest case of a new option or line.
setmode - 'Build mode: builder'
size_of() { hook CLAUDE_PLUGIN_OPTION_LANGUAGE=Spanish "$@" | wc -c | tr -d ' '; }
name200=$(awk 'BEGIN { for (i = 0; i < 200; i++) printf "x" }')
for c in "$(size_of CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=auto CLAUDE_PLUGIN_OPTION_BUILDER_QUESTIONS=auto)" "$(size_of CLAUDE_PLUGIN_OPTION_CLEAN_SESSIONS=ask)" "$(size_of PLAYBOOK_DRIVEN_BY="$name200")"; do
  [ "$c" -lt 10000 ] && ok "session start: output under 10,000 ($c)" || bad "session start: output under 10,000" "$c"
done

exit $failed
